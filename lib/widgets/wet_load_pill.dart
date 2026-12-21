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
import 'package:flauncher/models/wet_load.dart';
import 'package:flauncher/quiet_failure.dart';
import 'package:flauncher/widgets/time_left.dart';
import 'package:flauncher/widgets/title_pill.dart';
import 'package:flutter/material.dart';

/// "Washer done · 40 min" in the home's top bar while a wet load waits in the washer (Home Assistant's
/// input_boolean.washer_wet_load), gone once it's moved. Quiet: no focus stop, no sound, no pop-up, and only on Hearth's
/// own home, so it never shows over what's playing. Read with the Home Assistant panel's token once a minute while the
/// home is on screen; without a sign-in, or with Home Assistant away for [keepFor], it isn't shown, and it comes back
/// by itself.
class WetLoadPill extends StatefulWidget {
  final FLauncherChannel channel;

  /// How often Home Assistant is asked again while the home is on screen.
  final Duration refreshEvery;

  /// How long the last answer stands while Home Assistant can't be read.
  final Duration keepFor;

  /// Now, for tests.
  final DateTime Function() clock;

  const WetLoadPill({
    super.key,
    required this.channel,
    this.refreshEvery = const Duration(minutes: 1),
    this.keepFor = const Duration(minutes: 5),
    this.clock = DateTime.now,
  });

  @override
  State<WetLoadPill> createState() => _WetLoadPillState();
}

class _WetLoadPillState extends State<WetLoadPill> with WidgetsBindingObserver {
  WetLoad? _load;
  DateTime? _readAt;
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
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Asked only while the home is in front: nothing goes to Home Assistant while an app plays
    if (state == AppLifecycleState.resumed) {
      _start();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(widget.refreshEvery, (_) => _read());
    _read();
  }

  Future<void> _read() async {
    final read = ++_reads;
    String? json;
    try {
      json = await widget.channel.getHaStates(WetLoad.entities);
    } catch (err) {
      noteFailure('wet_load', err);
    }
    if (!mounted || read != _reads) return;
    final now = widget.clock();
    if (json == null) {
      // Not signed in, or Home Assistant away: the last word stands a while, then the pill goes
      if (_readAt == null || now.difference(_readAt!) > widget.keepFor) {
        setState(() => _load = null);
      } else {
        setState(() {});
      }
      return;
    }
    WetLoad? load;
    try {
      load = WetLoad.fromStates(json, now);
    } on FormatException catch (err) {
      noteFailure('wet_load', err);
    }
    setState(() {
      _load = load;
      _readAt = now;
    });
  }

  @override
  Widget build(BuildContext context) {
    final load = _load;
    if (load == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final minutes = load.minutesWaiting(widget.clock());
    final line = minutes == null || minutes < 1
        ? l10n.wetLoadWaiting
        : l10n.wetLoadWaitingFor(timeLength(l10n, minutes));
    return Padding(
      key: const Key("statusbar_wet_load"),
      padding: const EdgeInsets.only(right: 12),
      child: StatusPill(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.local_laundry_service, size: 20, color: Color(0xFFFFC46B)),
            const SizedBox(width: 8),
            Text(line, key: const Key("wet_load_line"), style: _textStyle),
          ],
        ),
      ),
    );
  }
}
