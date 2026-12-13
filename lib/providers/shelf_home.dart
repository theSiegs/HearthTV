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

import 'dart:async';

import 'package:flauncher/providers/ha_entities.dart';
import 'package:flauncher/providers/ha_socket.dart';
import 'package:flauncher/quiet_failure.dart';
import 'package:flutter/foundation.dart';

/// How far the shelf's connection has got.
enum ShelfHomeStatus {
  /// No Home Assistant address or token on the TV: no Home Assistant tiles at all.
  notSetUp,

  /// Not connected yet (or waiting to): what was known stays on show.
  connecting,

  ready,

  /// Lost, and trying again: every Home Assistant tile greys.
  failed,
}

/// What the home shelf shows of Home Assistant (design v2 §2): the **room** (the non-hidden entities of the TV's area,
/// as Home Assistant's own frontend lists them for a non-admin user) and the **house** (locks, garage/door/gate
/// covers, people). It only reads: every action goes through Java's `shelfCall` (ShelfGate), never this socket.
///
/// The area's name comes from the TV's state document (`bluetooth_proxy.area`). No area, or a registry it can't read:
/// no room. It connects while the shelf is in use and stays [keepWarmFor] after; a drop is retried with backoff, and
/// [reset] (a new profile) clears everything before connecting again.
class ShelfHome extends ChangeNotifier {
  static const Duration keepWarmFor = Duration(minutes: 5);
  static const List<Duration> retryDelays = [
    Duration(seconds: 2),
    Duration(seconds: 5),
    Duration(seconds: 15),
    Duration(seconds: 30),
  ];

  /// The domains a room tile draws.
  static const Set<String> roomDomains = {
    "light",
    "switch",
    "fan",
    "cover",
    "climate",
    "media_player",
    "scene",
    "script",
  };

  /// Cover classes the doors tile shows (the rest are blinds, in the room's lights stack).
  static const Set<String> doorClasses = {"garage", "door", "gate"};

  final Future<({String url, String token})?> Function() _connection;
  final Future<String> Function() _area;
  final Future<HaSocket> Function(String url, String token) _connect;

  ShelfHome({
    required Future<({String url, String token})?> Function() connection,
    required Future<String> Function() area,
    Future<HaSocket> Function(String url, String token)? connect,
  })  : _connection = connection,
        _area = area,
        _connect = connect ?? ((url, token) => HaSocket.connect(url, token));

  ShelfHomeStatus _status = ShelfHomeStatus.connecting;
  Set<String> _room = const {};
  String _areaName = "";
  Map<String, HaEntity> _entities = const {};
  HaSocket? _socket;
  Future<void> Function()? _unsubscribe;
  int _attached = 0;
  Timer? _idleTimer;
  Timer? _retryTimer;
  int _failures = 0;
  Future<void>? _starting;
  bool _disposed = false;
  int _generation = 0;
  int _kidRules = 0;
  Future<void> Function()? _unsubscribeKidRules;

  ShelfHomeStatus get status => _status;

  /// Goes up each time Hearth says its kid rule's answers may have changed (hearth_kid_controls_changed), and on
  /// every new connection: a kid's shelf asks again whenever it moves.
  int get kidRules => _kidRules;

  /// The entity ids in the TV's area.
  Set<String> get room => _room;

  /// The area's name as Home Assistant has it ("" for none).
  String get areaName => _areaName;

  Map<String, HaEntity> get entities => _entities;

  /// The room's entities in [domains], by name.
  List<HaEntity> roomIn(Set<String> domains) => _sorted(_room.map((id) => _entities[id]).whereType<HaEntity>()
      .where((e) => domains.contains(e.domain)));

  /// Blinds: the room's covers that aren't doors.
  List<HaEntity> get blinds =>
      roomIn(const {"cover"}).where((e) => !doorClasses.contains(e.deviceClass)).toList();

  /// The house's locks and its garage, door and gate covers, wherever they are.
  List<HaEntity> get doors => _sorted(_entities.values.where((e) =>
      e.domain == "lock" || (e.domain == "cover" && doorClasses.contains(e.deviceClass))));

  /// The people Home Assistant knows.
  List<HaEntity> get people => _sorted(_entities.values.where((e) => e.domain == "person"));

  static List<HaEntity> _sorted(Iterable<HaEntity> entities) =>
      entities.toList()..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  /// Whether [entity] can't be read now (it exists, but `unavailable` or `unknown`).
  /// A scene, script or button is `unknown` until first used, which is normal: only `unavailable` counts for those.
  static bool unavailable(HaEntity entity) =>
      entity.state == "unavailable" ||
      (entity.state == "unknown" && !const {"scene", "script", "button"}.contains(entity.domain));

  /// The shelf is in use: connect (once) and stay until [detach].
  void attach() {
    if (_disposed) return;
    _attached++;
    _idleTimer?.cancel();
    _idleTimer = null;
    unawaited(_ensureStarted());
  }

  /// The shelf is out of use: the connection goes after [keepWarmFor]. What was read stays on show.
  void detach() {
    // Focus leaving as the home goes away comes after dispose: nothing to wait for then
    if (_disposed) return;
    if (_attached > 0) _attached--;
    if (_attached > 0) return;
    _idleTimer?.cancel();
    _idleTimer = Timer(keepWarmFor, () => unawaited(_drop()));
  }

  /// Another profile: nothing of the last one's stays, and it connects again (if in use).
  Future<void> reset() async {
    if (_disposed) return;
    _generation++;
    // Cleared at once: nothing of the last profile's is drawn while the old connection closes
    _room = const {};
    _areaName = "";
    _entities = const {};
    _failures = 0;
    _set(ShelfHomeStatus.connecting);
    await _drop();
    if (_attached > 0) unawaited(_ensureStarted());
  }

  Future<void> _ensureStarted() {
    if (_socket != null && !_socket!.isClosed) return Future.value();
    return _starting ??= _start().whenComplete(() => _starting = null);
  }

  Future<void> _start() async {
    _retryTimer?.cancel();
    _retryTimer = null;
    final generation = _generation;
    ({String url, String token})? connection;
    try {
      connection = await _connection();
    } catch (err) {
      noteFailure('shelf_home', err);
    }
    if (_disposed || generation != _generation) return;
    if (connection == null || connection.url.trim().isEmpty || connection.token.isEmpty) {
      _room = const {};
      _entities = const {};
      _set(ShelfHomeStatus.notSetUp);
      return;
    }
    String area = "";
    try {
      area = (await _area()).trim();
    } catch (err) {
      noteFailure('shelf_home', err);
    }
    try {
      final s = await _connect(connection.url, connection.token);
      if (_disposed || generation != _generation) {
        unawaited(s.close());
        return;
      }
      _socket = s;
      unawaited(s.done.then((_) => _onDropped(s)));
      final room = await _readRoom(s, area);
      final ids = await _houseIds(s);
      if (_socket != s) return;
      _room = room.ids;
      _areaName = room.name;
      await _follow(s, {...room.ids, ...ids});
      await _followKidRules(s);
      if (_socket != s) return;
      _kidRules++;
      _failures = 0;
      _set(ShelfHomeStatus.ready);
    } catch (err) {
      if (_disposed || generation != _generation) return;
      noteFailure('shelf_home', err);
      _failed();
    }
  }

  /// The TV's area's entities, as the frontend lists them: not hidden, not config or diagnostic, in a room domain.
  /// An entity's own area wins over its device's. Nothing on any failure.
  static Future<({Set<String> ids, String name})> _readRoom(HaSocket s, String area) async {
    const none = (ids: <String>{}, name: "");
    if (area.isEmpty) return none;
    try {
      final areas = await s.command({"type": "config/area_registry/list"});
      if (areas is! List) return none;
      final wanted = area.toLowerCase();
      final match = areas.whereType<Map>().where((a) =>
          (a["name"] is String && (a["name"] as String).toLowerCase() == wanted) ||
          (a["area_id"] is String && (a["area_id"] as String).toLowerCase() == wanted));
      if (match.isEmpty) return none;
      final areaId = match.first["area_id"] as String;
      final name = (match.first["name"] as String?) ?? area;
      final devices = await s.command({"type": "config/device_registry/list"});
      final deviceArea = <String, String?>{
        if (devices is List)
          for (final d in devices.whereType<Map>())
            if (d["id"] is String) d["id"] as String: d["area_id"] as String?
      };
      final display = await s.command({"type": "config/entity_registry/list_for_display"});
      final entities = display is Map ? display["entities"] : null;
      if (entities is! List) return none;
      final ids = <String>{};
      for (final e in entities.whereType<Map>()) {
        final id = e["ei"];
        if (id is! String) continue;
        if (e["hb"] == true || e["ec"] != null) continue;
        if (!roomDomains.contains(HaEntity.domainOf(id))) continue;
        final own = e["ai"] as String?;
        final device = e["di"] as String?;
        final inArea = own ?? (device == null ? null : deviceArea[device]);
        if (inArea == areaId) ids.add(id);
      }
      return (ids: ids, name: name);
    } catch (err) {
      noteFailure('shelf_home', err);
      return none;
    }
  }

  /// The house scope's entities: every lock, cover (the doors among them are known by their state's class) and
  /// person, not hidden.
  static Future<Set<String>> _houseIds(HaSocket s) async {
    try {
      final display = await s.command({"type": "config/entity_registry/list_for_display"});
      final entities = display is Map ? display["entities"] : null;
      if (entities is! List) return {};
      return {
        for (final e in entities.whereType<Map>())
          if (e["ei"] is String &&
              e["hb"] != true &&
              const {"lock", "cover", "person"}.contains(HaEntity.domainOf(e["ei"] as String)))
            e["ei"] as String
      };
    } catch (err) {
      noteFailure('shelf_home', err);
      return {};
    }
  }

  Future<void> _follow(HaSocket s, Set<String> ids) async {
    final previous = _unsubscribe;
    _unsubscribe = null;
    if (previous != null) unawaited(previous().catchError((_) {}));
    if (ids.isEmpty) {
      _entities = const {};
      return;
    }
    var first = true;
    _unsubscribe = await s.subscribe({"type": "subscribe_entities", "entity_ids": ids.toList()..sort()}, (event) {
      if (_socket != s || _disposed) return;
      _entities = HaEntityDiff.apply(first ? const {} : _entities, event);
      first = false;
      notifyListeners();
    });
  }

  /// Hearth's word that its kid answers may have changed. Without it (a token that may not subscribe to it, an older
  /// Hearth) the shelf still asks again on each new connection, as the contract says for a surface that can't listen.
  Future<void> _followKidRules(HaSocket s) async {
    final previous = _unsubscribeKidRules;
    _unsubscribeKidRules = null;
    if (previous != null) unawaited(previous().catchError((_) {}));
    try {
      _unsubscribeKidRules =
          await s.subscribe({"type": "subscribe_events", "event_type": "hearth_kid_controls_changed"}, (event) {
        if (_socket != s || _disposed) return;
        _kidRules++;
        notifyListeners();
      });
    } catch (err) {
      noteFailure('shelf_home', err);
    }
  }

  void _onDropped(HaSocket s) {
    if (_socket != s || _disposed) return;
    _socket = null;
    _unsubscribe = null;
    _unsubscribeKidRules = null;
    _failed();
  }

  void _failed() {
    _set(ShelfHomeStatus.failed);
    if (_attached == 0 || _disposed) return;
    final delay = retryDelays[_failures.clamp(0, retryDelays.length - 1)];
    _failures++;
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, () => unawaited(_ensureStarted()));
  }

  Future<void> _drop() async {
    _idleTimer?.cancel();
    _idleTimer = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    final s = _socket;
    _socket = null;
    _unsubscribe = null;
    _unsubscribeKidRules = null;
    if (s != null) await s.close();
  }

  void _set(ShelfHomeStatus status) {
    // A start still in flight when the home goes away ends here quietly
    if (_disposed) return;
    if (_status == status) {
      notifyListeners();
      return;
    }
    _status = status;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_drop());
    super.dispose();
  }
}
