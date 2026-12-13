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

import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/ha_entities.dart';
import 'package:flauncher/providers/shelf_home.dart';
import 'package:flauncher/widgets/shelf/shelf_layout.dart';

/// One thing a row can do: a service on its one entity, with at most one value. What's sent is only a wish: Java's
/// ShelfGate decides and builds the call.
class ShelfAction {
  final String label;
  final String domain;
  final String service;
  final String entityId;
  final Object? value;

  const ShelfAction(this.label, this.domain, this.service, this.entityId, [this.value]);

  @override
  String toString() => "$domain.$service($entityId${value == null ? "" : ", $value"})";
}

/// One entity in a stack's view: its name, what it is now, and what may be done (nothing: read only).
class ShelfRow {
  final HaEntity entity;
  final String state;
  final List<ShelfAction> actions;

  /// A kid may not act on it (Hearth's rule): drawn read only, with a lock.
  final bool refused;

  /// A dimmable light that's on and may be acted on: its brightness now, 1–100 (drawn as a bar). Null: no bar.
  final int? brightness;

  const ShelfRow(this.entity, this.state, this.actions, {this.refused = false, this.brightness});
}

/// What a Home Assistant tile shows: its face and its rows.
class ShelfTileView {
  final ShelfKind kind;
  final String? value;
  final String label;
  final bool lit;

  /// Unavailable: greyed with no value (never the last one), and it acts on nothing.
  final bool faint;
  final List<ShelfRow> rows;

  const ShelfTileView(this.kind, {this.value, required this.label, this.lit = false, this.faint = false,
      this.rows = const []});
}

/// The Home Assistant tiles for a profile (design v2 §3), from what [ShelfHome] has read. Pure: the widgets draw it.
///
/// - No connection set up, or a kid whose profile Hearth hasn't mapped to a person: no tiles at all.
/// - A tile shows only when what it needs exists (not installed: not drawn); it greys when all of it is
///   unavailable, or the connection is lost.
/// - For a kid, a row acts only when Hearth's rule allowed its entity ([kidAllowed]); anything else is read only.
///   Kids never get scene/script/lock actions Hearth didn't allow, and the people tile is read only for everyone.
abstract final class ShelfHomeTiles {
  /// A light that's on and reports a brightness: that brightness in percent, 1–100. Anything else: null.
  static int? brightnessOf(HaEntity e) {
    if (e.domain != "light" || e.state != "on") return null;
    final b = e.attributes["brightness"];
    return b is num ? (b / 255 * 100).round().clamp(1, 100) : null;
  }

  static List<ShelfTileView> build(
    AppLocalizations l10n,
    ShelfHome home, {
    required bool kid,
    required bool kidMapped,
    required Set<String> kidAllowed,
    DateTime? now,
  }) {
    if (home.status == ShelfHomeStatus.notSetUp) return const [];
    if (kid && !kidMapped) return const [];
    final bool lost = home.status == ShelfHomeStatus.failed;
    final area = home.areaName.toLowerCase();

    bool may(HaEntity e) => !kid || kidAllowed.contains(e.entityId);
    ShelfRow row(HaEntity e, List<ShelfAction> actions) {
      final readable = !ShelfHome.unavailable(e) && !lost;
      final allowed = may(e);
      final acts = readable && allowed;
      return ShelfRow(e, _state(l10n, e), acts ? actions : const [],
          refused: !allowed, brightness: acts ? brightnessOf(e) : null);
    }

    List<ShelfRow> rowsOf(List<HaEntity> entities) => [for (final e in entities) row(e, _actions(l10n, e))];

    ShelfTileView tile(ShelfKind kind, List<HaEntity> entities, String label,
        ({String? value, bool lit}) Function(List<HaEntity> readable) face) {
      final readable = lost ? <HaEntity>[] : entities.where((e) => !ShelfHome.unavailable(e)).toList();
      if (readable.isEmpty) return ShelfTileView(kind, label: label, faint: true, rows: rowsOf(entities));
      final f = face(readable);
      return ShelfTileView(kind, value: f.value, label: label, lit: f.lit, rows: rowsOf(entities));
    }

    final tiles = <ShelfTileView>[];

    final players = home.roomIn(const {"media_player"});
    if (players.isNotEmpty) {
      tiles.add(tile(ShelfKind.media, players, l10n.shelfMedia, (readable) {
        final active = readable.where((e) => e.state == "playing" || e.state == "paused").toList();
        if (active.isEmpty) return (value: l10n.shelfNothingPlaying, lit: false);
        final playing = active.firstWhere((e) => e.state == "playing", orElse: () => active.first);
        final title = playing.attributes["media_title"];
        return (value: title is String && title.isNotEmpty ? title : playing.name, lit: playing.state == "playing");
      }));
    }

    final lights = [...home.roomIn(const {"light", "switch", "fan"}), ...home.blinds];
    if (lights.isNotEmpty) {
      tiles.add(tile(ShelfKind.lights, lights, area.isEmpty ? l10n.shelfLights : "${l10n.shelfLights} · $area",
          (readable) {
        final on = readable.where((e) => e.state == "on" || e.state == "open").length;
        return (value: on == 0 ? l10n.shelfAllOff : l10n.shelfOnOf(on, readable.length), lit: on > 0);
      }));
    }

    final thermostats = home.roomIn(const {"climate"});
    if (thermostats.isNotEmpty) {
      tiles.add(tile(ShelfKind.climate, thermostats, l10n.shelfClimate, (readable) {
        final t = readable.first;
        final now = t.attributes["current_temperature"];
        final target = t.attributes["temperature"];
        return (
          value: now is num ? "${_number(now)}°" : (target is num ? "${_number(target)}°" : t.state),
          lit: t.state != "off",
        );
      }));
    }

    final routines = home.roomIn(const {"scene", "script"});
    if (routines.isNotEmpty) {
      tiles.add(tile(ShelfKind.routines, routines, l10n.shelfRoutines,
          (readable) => (value: "${readable.length}", lit: false)));
    }

    final doors = home.doors;
    if (doors.isNotEmpty) {
      tiles.add(tile(ShelfKind.doors, doors, l10n.shelfDoors, (readable) {
        final open = readable.where((e) => e.state == "unlocked" || e.state == "open" || e.state == "opening").toList();
        if (open.isEmpty) return (value: l10n.shelfAllShut, lit: false);
        return (value: open.length == 1 ? l10n.shelfOneOpen(open.first.name.toLowerCase()) : l10n.shelfOpenCount(open.length),
            lit: true);
      }));
    }

    final people = home.people;
    if (people.isNotEmpty) {
      final family = tile(kid ? ShelfKind.familyKid : ShelfKind.family, people, l10n.shelfFamily, (readable) {
        final atHome = readable.where((e) => e.state == "home").length;
        return (value: l10n.shelfHomeCount(atHome), lit: atHome > 0);
      });
      // Who's home is never acted on, and never a place: only home or away
      tiles.add(ShelfTileView(family.kind,
          value: family.value,
          label: family.label,
          lit: family.lit,
          faint: family.faint,
          rows: [for (final p in people) ShelfRow(p, _state(l10n, p), const [])]));
    }

    if (home.person != null) tiles.addAll(_personTiles(l10n, home, lost, now ?? DateTime.now(), kid: kid));
    return tiles;
  }

  /// The profile's person's own tiles, all read only (design §3): messages, lists, calendar. Each shows only when its
  /// provider has something of theirs; greyed with no value when it can't be read.
  /// A kid's faces show counts and times only, never a list's name or an event's title (design §3.2).
  static List<ShelfTileView> _personTiles(AppLocalizations l10n, ShelfHome home, bool lost, DateTime now,
      {required bool kid}) {
    final tiles = <ShelfTileView>[];

    final waiting = home.waiting;
    if (waiting != null) {
      final count = int.tryParse(waiting.state);
      if (lost || ShelfHome.unavailable(waiting) || count == null) {
        tiles.add(ShelfTileView(ShelfKind.messages, label: l10n.shelfMessages, faint: true));
      } else {
        final messages = waiting.attributes["messages"];
        tiles.add(ShelfTileView(ShelfKind.messages,
            value: count == 0 ? l10n.shelfNoneNew : l10n.shelfNewCount(count),
            label: l10n.shelfMessages,
            lit: count > 0,
            rows: [
              // Who, and what kind of message: Pigeon never puts the words in its sensor
              if (messages is List)
                for (final (i, m) in messages.whereType<Map>().indexed)
                  ShelfRow(
                      HaEntity("${waiting.entityId}#$i", "${m["status"] ?? ""}",
                          attributes: {"friendly_name": "${m["from"] ?? ""}"}),
                      "${m["verb"] ?? ""}",
                      const []),
            ]));
      }
    }

    if (home.listsStatus != ShelfListsStatus.missing) {
      final lists = home.personLists;
      if (lost || home.listsStatus == ShelfListsStatus.unavailable) {
        tiles.add(ShelfTileView(ShelfKind.lists, label: l10n.shelfLists, faint: true));
      } else if (lists.isNotEmpty) {
        final readable = [
          for (final l in lists)
            if (l.entity != null && !ShelfHome.unavailable(l.entity!) && int.tryParse(l.entity!.state) != null) l
        ];
        final rows = [
          for (final l in lists)
            ShelfRow(HaEntity(l.entityId, l.entity?.state ?? "unavailable", attributes: {"friendly_name": l.name}),
                l.entity == null || ShelfHome.unavailable(l.entity!)
                    ? l10n.shelfUnavailable
                    : l10n.shelfOpenItems(int.tryParse(l.entity!.state) ?? 0),
                const [])
        ];
        if (readable.isEmpty) {
          tiles.add(ShelfTileView(ShelfKind.lists, label: l10n.shelfLists, faint: true, rows: rows));
        } else {
          // The face: the list with the most open, by its own name
          readable.sort((a, b) => int.parse(b.entity!.state).compareTo(int.parse(a.entity!.state)));
          final top = readable.first;
          tiles.add(ShelfTileView(ShelfKind.lists,
              value: top.entity!.state,
              label: kid ? l10n.shelfLists : top.name.toLowerCase(),
              lit: int.parse(top.entity!.state) > 0,
              rows: rows));
        }
      }
    }

    final calendars = home.calendars;
    if (calendars.isNotEmpty) {
      final readable = lost ? <HaEntity>[] : calendars.where((e) => !ShelfHome.unavailable(e)).toList();
      final rows = [for (final c in calendars) ShelfRow(c, _eventLine(l10n, c, now), const [])];
      if (readable.isEmpty) {
        tiles.add(ShelfTileView(ShelfKind.calendar, label: l10n.shelfCalendar, faint: true, rows: rows));
      } else {
        final next = nextEvent(readable, now);
        tiles.add(next == null
            ? ShelfTileView(ShelfKind.calendar, value: l10n.shelfNothingComing, label: l10n.shelfCalendar, rows: rows)
            : ShelfTileView(ShelfKind.calendar,
                value: next.start.isAfter(now) ? _clock(next.start, next.allDay, l10n) : l10n.shelfNow,
                label: kid ? "${l10n.shelfCalendar} · ${_when(l10n, next, now)}" : "${next.title} · ${_when(l10n, next, now)}",
                lit: !next.start.isAfter(now),
                rows: rows));
      }
    }
    return tiles;
  }

  /// A calendar's next or current event, from its own attributes (Home Assistant keeps one per calendar).
  static ({String title, DateTime start, DateTime end, bool allDay})? eventOf(HaEntity calendar) {
    final start = DateTime.tryParse("${calendar.attributes["start_time"] ?? ""}");
    final end = DateTime.tryParse("${calendar.attributes["end_time"] ?? ""}");
    final title = calendar.attributes["message"];
    if (start == null || title is! String || title.isEmpty) return null;
    return (title: title, start: start, end: end ?? start, allDay: calendar.attributes["all_day"] == true);
  }

  /// The soonest of [calendars]' events that hasn't ended at [now] (one going on now first).
  static ({String title, DateTime start, DateTime end, bool allDay})? nextEvent(List<HaEntity> calendars, DateTime now) {
    final events = [
      for (final c in calendars)
        if (eventOf(c) case final e? when e.end.isAfter(now) || e.end == e.start && !e.start.isBefore(now)) e
    ]..sort((a, b) => a.start.compareTo(b.start));
    return events.firstOrNull;
  }

  static String _clock(DateTime t, bool allDay, AppLocalizations l10n) {
    if (allDay) return l10n.shelfAllDay;
    final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return "$hour:${t.minute.toString().padLeft(2, "0")}";
  }

  /// When an event is, said shortly: "now", "in 25 min", "today", "tomorrow", or its weekday.
  static String _when(AppLocalizations l10n, ({String title, DateTime start, DateTime end, bool allDay}) e,
      DateTime now) {
    if (!e.start.isAfter(now)) return l10n.shelfNow;
    final minutes = e.start.difference(now).inMinutes;
    if (!e.allDay && minutes < 60) return l10n.shelfInMinutes(minutes < 1 ? 1 : minutes);
    final day = DateTime(e.start.year, e.start.month, e.start.day);
    final today = DateTime(now.year, now.month, now.day);
    final days = day.difference(today).inDays;
    if (days == 0) return l10n.shelfToday;
    if (days == 1) return l10n.shelfTomorrow;
    return const ["mon", "tue", "wed", "thu", "fri", "sat", "sun"][e.start.weekday - 1];
  }

  /// A calendar's row: its next event, or that nothing is coming.
  static String _eventLine(AppLocalizations l10n, HaEntity calendar, DateTime now) {
    if (ShelfHome.unavailable(calendar)) return l10n.shelfUnavailable;
    final e = eventOf(calendar);
    if (e == null || !(e.end.isAfter(now) || !e.start.isBefore(now))) return l10n.shelfNothingComing;
    final soon = !e.allDay && e.start.isAfter(now) && e.start.difference(now).inMinutes < 60;
    final at = !e.start.isAfter(now)
        ? l10n.shelfNow
        : soon
            ? _when(l10n, e, now)
            : "${_when(l10n, e, now)} ${_clock(e.start, e.allDay, l10n)}";
    return "$at · ${e.title}";
  }

  static String _number(num n) => n == n.roundToDouble() ? "${n.round()}" : n.toStringAsFixed(1);

  /// What an entity is now, in words: a person is only home or away, never a place.
  static String _state(AppLocalizations l10n, HaEntity e) {
    if (ShelfHome.unavailable(e)) return l10n.shelfUnavailable;
    switch (e.domain) {
      case "person":
        return e.state == "home" ? l10n.shelfHome : l10n.shelfAway;
      case "climate":
        final target = e.attributes["temperature"];
        return target is num ? l10n.shelfClimateTo(e.state, "${_number(target)}°") : e.state;
      case "media_player":
        final title = e.attributes["media_title"];
        return title is String && title.isNotEmpty ? "${e.state} · $title" : e.state;
      case "scene":
      case "script":
        return "";
      default:
        return e.state;
    }
  }

  /// What may be offered for [e] (the TV-side wish; Java's whitelist is the rule).
  static List<ShelfAction> _actions(AppLocalizations l10n, HaEntity e) {
    final id = e.entityId;
    switch (e.domain) {
      case "light":
      case "switch":
      case "fan":
        return [
          e.state == "on"
              ? ShelfAction(l10n.shelfTurnOff, e.domain, "turn_off", id)
              : ShelfAction(l10n.shelfTurnOn, e.domain, "turn_on", id),
        ];
      case "cover":
        return [
          ShelfAction(l10n.shelfOpen, "cover", "open_cover", id),
          ShelfAction(l10n.shelfClose, "cover", "close_cover", id),
          ShelfAction(l10n.shelfStop, "cover", "stop_cover", id),
        ];
      case "lock":
        return [
          e.state == "locked"
              ? ShelfAction(l10n.shelfUnlock, "lock", "unlock", id)
              : ShelfAction(l10n.shelfLock, "lock", "lock", id)
        ];
      case "climate":
        final target = e.attributes["temperature"];
        final modes = e.attributes["hvac_modes"];
        return [
          if (target is num) ...[
            ShelfAction(l10n.shelfCooler, "climate", "set_temperature", id, target - 1),
            ShelfAction(l10n.shelfWarmer, "climate", "set_temperature", id, target + 1),
          ],
          if (modes is List)
            for (final m in modes.whereType<String>())
              if (m != e.state) ShelfAction(m, "climate", "set_hvac_mode", id, m),
        ];
      case "media_player":
        if (e.state != "playing" && e.state != "paused") return const [];
        final volume = e.attributes["volume_level"];
        return [
          ShelfAction(e.state == "playing" ? l10n.shelfPause : l10n.shelfPlay, "media_player", "media_play_pause", id),
          ShelfAction(l10n.shelfNext, "media_player", "media_next_track", id),
          if (volume is num) ...[
            ShelfAction(l10n.shelfQuieter, "media_player", "volume_set", id, _volume(volume - 0.1)),
            ShelfAction(l10n.shelfLouder, "media_player", "volume_set", id, _volume(volume + 0.1)),
          ],
        ];
      case "scene":
      case "script":
        return [ShelfAction(l10n.shelfRun, e.domain, "turn_on", id)];
      default:
        return const [];
    }
  }

  static double _volume(num v) => (v.clamp(0, 1) * 100).roundToDouble() / 100;
}
