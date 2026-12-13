/*
 * Hearth
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

// A pretend Home Assistant for the panel's tests: its WebSocket API with a dashboard config and entity states.
// Plain Dart (dart:io only), so a script can run it for the emulator too.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

class HaFakeServer {
  final HttpServer _server;
  final String token;

  /// lovelace/config's answer, by url_path (null for the default dashboard).
  final Map<String?, Object?> dashboards;

  /// entity_id → {"s": state, "a": attributes}.
  final Map<String, Map<String, Object?>> states;

  /// render_template's answer for a template.
  String Function(String template) renderTemplate = (t) => t;

  /// weather/subscribe_forecast's forecast for an entity.
  List<Map<String, Object?>> Function(String entityId, String type) forecast = (_, _) => const [];

  /// The REST API's answer for a request (as JSON), or null for {}.
  Object? Function(String method, Uri uri)? rest;

  /// Every command received (after sign-in).
  final List<Map<String, dynamic>> received = [];
  final List<WebSocket> _sockets = [];

  /// The subscribe_entities subscriptions: socket and id.
  final List<(WebSocket, int, List<String>?)> _entitySubs = [];

  /// Service calls answer with an error while this is set.
  bool failServices = false;

  /// subscribe_events is refused (a user that may not listen to that event).
  bool refuseEvents = false;
  final List<(WebSocket, int, String?)> _eventSubs = [];

  /// The area registry ({area_id, name}), the device registry ({id, area_id}) and list_for_display's entities
  /// ({ei, di?, ai?, hb?, ec?}). Null: the command fails, as for a user who may not read it.
  List<Map<String, Object?>>? areas = const [];
  List<Map<String, Object?>>? devices = const [];
  List<Map<String, Object?>>? entityRegistry = const [];

  HaFakeServer._(this._server, this.token, this.dashboards, this.states) {
    _server.listen((request) async {
      if (WebSocketTransformer.isUpgradeRequest(request)) {
        _onSocket(await WebSocketTransformer.upgrade(request));
        return;
      }
      // Anything else (a webhook post from the TV's status): taken and forgotten
      final rest = this.rest?.call(request.method, request.uri);
      request.response.headers.contentType = ContentType.json;
      request.response.write(jsonEncode(rest ?? {}));
      await request.response.close();
    });
  }

  static Future<HaFakeServer> start({
    String token = "t0ken",
    Map<String?, Object?>? dashboards,
    Map<String, Map<String, Object?>>? states,
    int port = 0,
    Object? address,
  }) async {
    final server = await HttpServer.bind(address ?? InternetAddress.loopbackIPv4, port);
    return HaFakeServer._(server, token, dashboards ?? {}, states ?? {});
  }

  String get url => "http://${_server.address.address}:${_server.port}";

  int get port => _server.port;

  /// The commands of [type] received.
  List<Map<String, dynamic>> commands(String type) => received.where((m) => m["type"] == type).toList();

  void _onSocket(WebSocket socket) {
    _sockets.add(socket);
    socket.add(jsonEncode({"type": "auth_required", "ha_version": "2026.10.0"}));
    var signedIn = false;
    socket.listen((message) {
      final msg = jsonDecode(message as String) as Map<String, dynamic>;
      if (!signedIn) {
        if (msg["type"] == "auth" && msg["access_token"] == token) {
          signedIn = true;
          socket.add(jsonEncode({"type": "auth_ok"}));
        } else {
          socket.add(jsonEncode({"type": "auth_invalid", "message": "Invalid access token"}));
          socket.close();
        }
        return;
      }
      received.add(msg);
      _answer(socket, msg);
    }, onDone: () {
      _sockets.remove(socket);
      _entitySubs.removeWhere((s) => s.$1 == socket);
      _eventSubs.removeWhere((s) => s.$1 == socket);
    });
  }

  /// A client that already hung up gets nothing, as from a real server.
  void _send(WebSocket socket, Object? message) {
    if (socket.closeCode != null) return;
    try {
      socket.add(jsonEncode(message));
    } on StateError {
      // closed between the check and the write
    }
  }

  void _result(WebSocket socket, int id, Object? result) =>
      _send(socket, {"id": id, "type": "result", "success": true, "result": result});

  void _error(WebSocket socket, int id, String code) => _send(socket, {
        "id": id,
        "type": "result",
        "success": false,
        "error": {"code": code, "message": code}
      });

  void _event(WebSocket socket, int id, Object? event) =>
      _send(socket, {"id": id, "type": "event", "event": event});

  void _answer(WebSocket socket, Map<String, dynamic> msg) {
    final id = msg["id"] as int;
    switch (msg["type"]) {
      case "auth/current_user":
        _result(socket, id, {"id": "user-1", "name": "TV", "is_admin": false});
      case "get_config":
        _result(socket, id, {
          "unit_system": {"temperature": "°F"}
        });
      case "frontend/get_translations":
        _result(socket, id, {
          "resources": {
            "component.person.entity_component._.state.home": "Home",
            "component.person.entity_component._.state.not_home": "Away",
            "component.media_player.entity_component._.state.playing": "Playing",
            "component.media_player.entity_component._.state.paused": "Paused",
            "component.light.entity_component._.state.on": "On",
            "component.light.entity_component._.state.off": "Off",
            "component.climate.entity_component._.state.heat": "Heat",
            "component.climate.entity_component._.state.off": "Off",
            "component.weather.entity_component._.state.sunny": "Sunny",
          }
        });
      case "lovelace/config":
        final path = msg["url_path"] as String?;
        if (!dashboards.containsKey(path)) {
          _error(socket, id, "config_not_found");
        } else {
          _result(socket, id, dashboards[path]);
        }
      case "lovelace/dashboards/list":
        _result(socket, id, [
          for (final path in dashboards.keys)
            if (path != null) {"url_path": path, "title": path, "mode": "storage"}
        ]);
      case "config/area_registry/list":
        areas == null ? _error(socket, id, "unauthorized") : _result(socket, id, areas);
      case "config/device_registry/list":
        devices == null ? _error(socket, id, "unauthorized") : _result(socket, id, devices);
      case "config/entity_registry/list_for_display":
        entityRegistry == null
            ? _error(socket, id, "unauthorized")
            : _result(socket, id, {"entity_categories": {"0": "config", "1": "diagnostic"}, "entities": entityRegistry});
      case "subscribe_events":
        if (refuseEvents) {
          _error(socket, id, "unauthorized");
        } else {
          _eventSubs.add((socket, id, msg["event_type"] as String?));
          _result(socket, id, null);
        }
      case "unsubscribe_events":
        _result(socket, id, null);
      case "subscribe_entities":
        final ids = (msg["entity_ids"] as List?)?.cast<String>();
        _entitySubs.add((socket, id, ids));
        _result(socket, id, null);
        _event(socket, id, {
          "a": {
            for (final e in states.entries)
              if (ids == null || ids.contains(e.key)) e.key: {...e.value, "lc": 1760000000.0}
          }
        });
      case "call_service":
        if (failServices) {
          _error(socket, id, "home_assistant_error");
        } else {
          _result(socket, id, {
            "context": {"id": "c"}
          });
        }
      case "render_template":
        _result(socket, id, null);
        _event(socket, id, {"result": renderTemplate(msg["template"] as String), "listeners": {}});
      case "weather/subscribe_forecast":
        _result(socket, id, null);
        _event(socket, id, {
          "type": msg["forecast_type"],
          "forecast": forecast(msg["entity_id"] as String, msg["forecast_type"] as String),
        });
      default:
        _error(socket, id, "unknown_command");
    }
  }

  /// [entityId]'s state becomes [state] (attributes [attributes] added), as a subscribe_entities change.
  void change(String entityId, String state, [Map<String, Object?> attributes = const {}]) {
    final old = states[entityId];
    final added = old == null;
    states[entityId] = {
      "s": state,
      "a": {...?(old?["a"] as Map<String, Object?>?), ...attributes}
    };
    for (final (socket, id, ids) in _entitySubs) {
      if (ids != null && !ids.contains(entityId)) continue;
      _event(
          socket,
          id,
          added
              ? {
                  "a": {entityId: states[entityId]}
                }
              : {
                  "c": {
                    entityId: {
                      "+": {"s": state, if (attributes.isNotEmpty) "a": attributes, "lc": 1760000100.0}
                    }
                  }
                });
    }
  }

  /// Fires [eventType] to whoever subscribed to it (or to every event).
  void fire(String eventType, [Map<String, Object?> data = const {}]) {
    for (final (socket, id, type) in _eventSubs) {
      if (type != null && type != eventType) continue;
      _event(socket, id, {"event_type": eventType, "data": data, "origin": "LOCAL"});
    }
  }

  /// [entityId] goes away, as a subscribe_entities removal.
  void remove(String entityId) {
    states.remove(entityId);
    for (final (socket, id, ids) in _entitySubs) {
      if (ids != null && !ids.contains(entityId)) continue;
      _event(socket, id, {
        "r": [entityId]
      });
    }
  }

  /// Drops every connection, as a restarting Home Assistant does.
  Future<void> dropAll() async {
    for (final s in List.of(_sockets)) {
      await s.close();
    }
  }

  Future<void> close() async {
    await dropAll();
    await _server.close(force: true);
  }
}
