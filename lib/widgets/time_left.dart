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

import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/models/ha_lock_state.dart';
import 'package:flauncher/quiet_failure.dart';
import 'package:flauncher/widgets/focusable_tap.dart';
import 'package:flauncher/widgets/settings/hearth_dialog.dart';
import 'package:flauncher/widgets/title_pill.dart';
import 'package:flutter/material.dart';

/// "40 min", "1 h", "1 h 10 min" (as Home Assistant says lengths).
String timeLength(AppLocalizations l10n, int minutes) {
  final hours = minutes ~/ 60, rest = minutes % 60;
  if (hours == 0) return l10n.timeUpMinutes(rest);
  return rest == 0 ? l10n.timeUpHours(hours) : l10n.timeUpHoursMinutes(hours, rest);
}

/// A time of day as the TV shows it (7:00 PM, or 19:00).
String clockTime(BuildContext context, DateTime at) => MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay.fromDateTime(at),
    alwaysUse24HourFormat: MediaQuery.maybeAlwaysUse24HourFormatOf(context) ?? false);

/// Today's line for a kid: Home Assistant's own ("1 h 10 min left today", "30 min bonus left", "Unlimited until 6 PM"),
/// else one made from its minutes the same way; for a kid with no daily time but a category limit, the category with
/// the fewest minutes left. Null when there's nothing to say.
String? timeLeftLine(AppLocalizations l10n, HaTimeView time, String Function(DateTime) clock) {
  if (time.text != null) return time.text;
  if (time.unlimited) {
    return time.unlimitedText ??
        (time.unlimitedUntil != null ? l10n.timeLeftUnlimitedUntil(clock(time.unlimitedUntil!)) : l10n.timeLeftUnlimited);
  }
  final left = time.todayLeft;
  if (left != null) {
    if (left <= 0) return l10n.timeLeftNone;
    if (time.bonusLeft > 0 && left <= time.bonusLeft) return l10n.timeLeftBonusOnly(timeLength(l10n, left));
    return l10n.timeLeftToday(timeLength(l10n, left));
  }
  final limited = time.categories.where((c) => c.left != null).toList()
    ..sort((a, b) => a.left!.compareTo(b.left!));
  return limited.isEmpty ? null : _categoryLine(l10n, limited.first);
}

/// The pill's line: what holds the kid now, when something does (a pause first, then bedtime, school time or a lock,
/// as the time's up card orders them), else today's time ([timeLeftLine]). Minutes left mean nothing during bedtime,
/// so they never show then. Null when there's nothing to say.
({IconData icon, String text})? pillLine(AppLocalizations l10n, HaLockState state, String Function(DateTime) clock) {
  String withUntil(String what, DateTime? until) => until == null ? what : l10n.timeLeftHeldUntil(what, clock(until));
  if (state.paused) {
    return (icon: Icons.pause_circle_outline, text: withUntil(l10n.timeLeftHeldPaused, state.pauseUntil));
  }
  final kind = state.lockKind;
  if (kind != null) {
    final (IconData icon, String what) = switch (kind) {
      HaLockKind.bedtime => (Icons.nightlight_round, l10n.timeLeftHeldBedtime),
      HaLockKind.schoolTime => (Icons.school_outlined, l10n.timeLeftHeldSchoolTime),
      HaLockKind.pause => (Icons.pause_circle_outline, l10n.timeLeftHeldPaused),
      HaLockKind.other => (Icons.lock_outline, l10n.timeLeftHeldLocked),
    };
    return (icon: icon, text: withUntil(what, state.lockUntil));
  }
  final time = state.time;
  final line = time == null ? null : timeLeftLine(l10n, time, clock);
  return line == null ? null : (icon: Icons.hourglass_bottom, text: line);
}

String _categoryLine(AppLocalizations l10n, HaCategoryTime category) =>
    category.text ?? l10n.timeLeftCategory(category.name, timeLength(l10n, category.left ?? 0));

/// What an adult allowed past the usual limits now: "Video allowed until 5:00 PM", "Unlimited until 6:00 PM" (today's
/// time), "Chat allowed · ends when you get home". [appName] names an app by its package (null: not known).
List<String> allowLines(AppLocalizations l10n, HaLockState state, String Function(DateTime) clock,
    {String? Function(String package)? appName}) {
  final unlimited = state.time?.unlimited ?? false;
  return [
    for (final a in state.allowedUntil)
      if (a.group != "all")
        l10n.timeLeftAllowedUntil(a.name ?? a.group ?? "", clock(a.until))
      // Today's time lifted: Unlimited says its own end in today's line
      else if (!unlimited)
        l10n.timeLeftUnlimitedUntil(clock(a.until)),
    for (final e in state.allowEnds)
      if (_allowedName(e, state, appName) case final name?)
        l10n.timeLeftAllowEnds(name, e.text)
      else
        l10n.timeLeftAllowEndsUnnamed(e.text),
  ];
}

String? _allowedName(HaAllowEnd end, HaLockState state, String? Function(String package)? appName) {
  if (end.name != null) return end.name;
  if (end.app != null) return appName?.call(end.app!);
  final group = end.group;
  if (group == null || group == "all") return null;
  for (final c in state.time?.categories ?? const <HaCategoryTime>[]) {
    if (c.id == group) return c.name;
  }
  for (final a in state.allowedUntil) {
    if (a.group == group && a.name != null) return a.name;
  }
  return null;
}

/// The time detail's lines, in order: today's line, bonus time, each category (and a raised limit), each category's
/// own bonus, what's allowed past the limits, School time off. Where extra time came from is [HaTimeView.origins].
List<String> timeDetailLines(AppLocalizations l10n, HaLockState state, String Function(DateTime) clock,
    {String? Function(String package)? appName}) {
  final time = state.time;
  final lines = <String>[];
  if (time != null) {
    final today = timeLeftLine(l10n, time, clock);
    if (today != null && (time.todayLeft != null || time.unlimited || time.text != null)) lines.add(today);
    if (time.bonus > 0 && time.bonusLeft > 0 && !time.unlimited) {
      lines.add(l10n.timeLeftBonus(timeLength(l10n, time.bonusLeft), timeLength(l10n, time.bonus)));
    }
    for (final c in time.categories) {
      if (c.left != null || c.text != null) lines.add(_categoryLine(l10n, c));
      if (c.raised) {
        lines.add(c.raisedUntil != null
            ? l10n.timeLeftCategoryRaisedUntil(c.name, clock(c.raisedUntil!))
            : l10n.timeLeftCategoryRaised(c.name));
      }
    }
    for (final b in time.categoryBonuses) {
      final line = b.text ?? l10n.timeLeftCategoryBonus(b.name, timeLength(l10n, b.bonusLeft));
      if (!lines.contains(line)) lines.add(line);
    }
  }
  lines.addAll(allowLines(l10n, state, clock, appName: appName));
  if (state.schoolTimeOff) lines.add(l10n.timeLeftSchoolOff);
  return lines;
}

/// The home's top bar: a kid's time left today, as Home Assistant says it ("1 h 10 min left today"), with a small plus
/// when there's extra time today. OK opens the detail: bonus time and where it came from, categories, allows. Shows
/// only in a kids profile on a TV paired with Home Assistant, while its word is fresh.
class TimeLeftPill extends StatefulWidget {
  final FLauncherChannel channel;
  final FocusNode? focusNode;

  /// Read again when it changes (the profile in front).
  final Listenable? profile;

  /// An app's name by its package, for "Chat allowed · ends when you get home".
  final String? Function(String package)? appName;

  /// How often it's read again anyway (minutes go by without a new word now and then).
  final Duration refreshEvery;

  /// Set to whether the pill shows, so the top bar can make room for it.
  final ValueNotifier<bool>? showing;

  const TimeLeftPill({
    super.key,
    required this.channel,
    this.focusNode,
    this.profile,
    this.appName,
    this.refreshEvery = const Duration(minutes: 1),
    this.showing,
  });

  @override
  State<TimeLeftPill> createState() => _TimeLeftPillState();
}

class _TimeLeftPillState extends State<TimeLeftPill> {
  HaLockState _state = HaLockState.none;
  Timer? _timer;
  int _reads = 0;

  static const TextStyle _textStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    color: Colors.white,
    shadows: [Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 4)],
  );

  @override
  void initState() {
    super.initState();
    FLauncherChannel.haStateVersion.addListener(_load);
    widget.profile?.addListener(_load);
    _timer = Timer.periodic(widget.refreshEvery, (_) => _load());
    _load();
  }

  @override
  void dispose() {
    FLauncherChannel.haStateVersion.removeListener(_load);
    widget.profile?.removeListener(_load);
    _timer?.cancel();
    super.dispose();
  }

  void _tellShowing(bool shows) {
    final showing = widget.showing;
    if (showing == null || showing.value == shows) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => showing.value = shows);
  }

  Future<void> _load() async {
    final read = ++_reads;
    try {
      final state = await widget.channel.getHaLockState();
      if (mounted && read == _reads) setState(() => _state = state);
    } catch (err) {
      noteFailure('time_left', err);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final time = _state.time;
    final line = pillLine(l10n, _state, (at) => clockTime(context, at));
    final bool shows = _state.paired && _state.kids && line != null;
    _tellShowing(shows);
    if (!shows) return const SizedBox.shrink();
    final bool held = line.icon != Icons.hourglass_bottom;
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: FocusableTap(
        key: const Key("statusbar_time_left"),
        focusNode: widget.focusNode,
        onPressed: () => showTimeDetailDialog(context, _state, appName: widget.appName),
        splashShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        builder: (context, focused) => StatusPill(
          focused: focused,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(line.icon, key: const Key("time_left_icon"), size: 20, color: Colors.white),
              const SizedBox(width: 8),
              Text(line.text, key: const Key("time_left_line"), style: _textStyle),
              if (!held &&
                  ((time?.hasExtra ?? false) || _state.allowedUntil.isNotEmpty || _state.allowEnds.isNotEmpty)) ...[
                const SizedBox(width: 6),
                const Icon(Icons.add_circle_outline, key: Key("time_left_extra"), size: 18, color: Colors.white70),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The time detail over the home: today's time, bonus time, categories, allows, School time off, and where today's
/// extra time came from ("Bonus +60 · added by Alex in Hearth · 3:21 PM").
Future<void> showTimeDetailDialog(BuildContext context, HaLockState state,
    {String? Function(String package)? appName}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext)!;
      String clock(DateTime at) => clockTime(dialogContext, at);
      final lines = timeDetailLines(l10n, state, clock, appName: appName);
      final origins = state.time?.origins ?? const <HaOrigin>[];
      return HearthDialogFrame(
        width: 560,
        padding: const EdgeInsets.fromLTRB(28, 28, 28, 20),
        child: SingleChildScrollView(
          child: Column(
            key: const Key("time_detail"),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.timeLeftTitle, style: const TextStyle(color: Colors.white, fontSize: 24)),
              const SizedBox(height: 14),
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(line, style: const TextStyle(color: Colors.white, fontSize: 18)),
                ),
              if (origins.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(l10n.timeLeftWhereFrom, style: const TextStyle(color: Colors.white70, fontSize: 15)),
                const SizedBox(height: 6),
                for (final origin in origins)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(origin.text, style: const TextStyle(color: Colors.white70, fontSize: 16)),
                  ),
              ],
              const SizedBox(height: 16),
              Center(
                child: FocusableDialogButton(
                  key: const Key("time_detail_close"),
                  icon: Icons.close,
                  label: l10n.close,
                  autofocus: true,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
