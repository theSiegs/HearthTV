import 'dart:convert';

import 'package:flauncher/models/wet_load.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 21, 15, 40);
  int seconds(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;

  String states({String flag = "on", Object? since}) => jsonEncode({
        WetLoad.flag: {"state": flag, "attributes": {"friendly_name": "Washer Wet Load"}},
        if (since != null)
          WetLoad.since: {
            "state": "2026-12-21 15:00:00",
            "attributes": {"has_date": true, "has_time": true, "timestamp": since},
          },
      });

  test("a wet load waits since the input_datetime's moment", () {
    final load = WetLoad.fromStates(states(since: seconds(DateTime(2026, 12, 21, 15))), now)!;
    expect(load.finishedAt, DateTime(2026, 12, 21, 15));
    expect(load.minutesWaiting(now), 40);
    // Home Assistant sends whole seconds, sometimes as a double
    expect(WetLoad.fromStates(states(since: seconds(DateTime(2026, 12, 21, 15)).toDouble()), now)!.minutesWaiting(now),
        40);
  });

  test("off, unknown or unreadable: nothing waits", () {
    expect(WetLoad.fromStates(states(flag: "off", since: seconds(DateTime(2026, 12, 21, 15))), now), isNull);
    expect(WetLoad.fromStates(states(flag: "unavailable"), now), isNull);
    expect(WetLoad.fromStates(states(flag: "unknown"), now), isNull);
    expect(WetLoad.fromStates(null, now), isNull);
    expect(WetLoad.fromStates("{}", now), isNull);
    expect(WetLoad.fromStates("[]", now), isNull);
    expect(WetLoad.fromStates(jsonEncode({WetLoad.flag: "on"}), now), isNull);
    expect(() => WetLoad.fromStates("not json", now), throwsFormatException);
  });

  test("on without a believable time: it waits, for an unknown time", () {
    // No since entity, or one without a timestamp
    expect(WetLoad.fromStates(states(), now)!.finishedAt, isNull);
    expect(WetLoad.fromStates(states(since: "15:00"), now)!.finishedAt, isNull);
    // Later than now (a clock off by more than a minute), or more than a week old (an old placeholder)
    expect(WetLoad.fromStates(states(since: seconds(now.add(const Duration(minutes: 5)))), now)!.finishedAt, isNull);
    expect(WetLoad.fromStates(states(since: seconds(now.subtract(const Duration(days: 8)))), now)!.finishedAt, isNull);
    // A few seconds ahead is fine
    expect(WetLoad.fromStates(states(since: seconds(now.add(const Duration(seconds: 30)))), now)!.finishedAt,
        isNotNull);
    expect(const WetLoad(null).minutesWaiting(now), isNull);
  });
}
