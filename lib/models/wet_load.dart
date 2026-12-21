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

import 'dart:convert';

/// A wet load waiting in the washer, as Home Assistant keeps it: input_boolean.washer_wet_load is on while one waits,
/// and input_datetime.washer_wet_load_since says since when (not the boolean's last_changed, which a restart of Home
/// Assistant resets).
class WetLoad {
  static const flag = "input_boolean.washer_wet_load";
  static const since = "input_datetime.washer_wet_load_since";
  static const entities = [flag, since];

  /// When the load finished; null when Home Assistant doesn't say, or says something that can't be right (later than
  /// now, or more than a week ago).
  final DateTime? finishedAt;

  const WetLoad(this.finishedAt);

  /// Whole minutes it has waited at [now]; null without a time.
  int? minutesWaiting(DateTime now) => finishedAt == null ? null : now.difference(finishedAt!).inMinutes;

  /// From the channel's getHaStates answer: a [WetLoad] while the flag is on, null when it's off, unknown or
  /// unreadable. Throws [FormatException] for an answer that isn't JSON.
  static WetLoad? fromStates(String? json, DateTime now) {
    if (json == null) return null;
    final states = jsonDecode(json);
    if (states is! Map) return null;
    final flagState = states[flag];
    if (flagState is! Map || flagState["state"] != "on") return null;
    return WetLoad(_since(states[since], now));
  }

  static DateTime? _since(Object? entity, DateTime now) {
    if (entity is! Map) return null;
    final attributes = entity["attributes"];
    // input_datetime with a date and a time carries its moment as epoch seconds
    final timestamp = attributes is Map ? attributes["timestamp"] : null;
    if (timestamp is! num) return null;
    final at = DateTime.fromMillisecondsSinceEpoch((timestamp * 1000).round());
    // A minute of clock difference is fine; later than that, or a week old, isn't this load's time
    if (at.isAfter(now.add(const Duration(minutes: 1)))) return null;
    if (now.difference(at) > const Duration(days: 7)) return null;
    return at;
  }
}
