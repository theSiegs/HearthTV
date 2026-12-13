import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/l10n/app_localizations_en.dart';
import 'package:flauncher/models/ha_lock_state.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/time_left.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

import '../mocks.mocks.dart';

const _channel = MethodChannel('me.efesser.flauncher/method');

void main() {
  final l10n = AppLocalizationsEn();
  String clock(DateTime at) => "${at.hour % 12 == 0 ? 12 : at.hour % 12}:${at.minute.toString().padLeft(2, "0")} "
      "${at.hour < 12 ? "AM" : "PM"}";
  int ms(DateTime t) => t.millisecondsSinceEpoch;

  group("the pill's line: what holds the kid comes before the minutes", () {
    const time = HaTimeView(text: "1 h 10 min left today", todayLeft: 70);
    final until = DateTime(2026, 12, 13, 7, 0);

    test("bedtime, not the minutes left", () {
      final line = pillLine(l10n, HaLockState(paired: true, kids: true, lockKind: HaLockKind.bedtime, lockUntil: until,
          time: time), clock)!;
      expect(line.text, "Bedtime until 7:00 AM");
      expect(line.icon, Icons.nightlight_round);
      expect(pillLine(l10n, const HaLockState(paired: true, kids: true, lockKind: HaLockKind.bedtime, time: time), clock)!
          .text, "Bedtime");
    });

    test("school time, a lock, and a pause (which comes first)", () {
      expect(pillLine(l10n, const HaLockState(lockKind: HaLockKind.schoolTime, time: time), clock)!.text, "School time");
      expect(pillLine(l10n, const HaLockState(lockKind: HaLockKind.other, time: time), clock)!.text, "Locked");
      expect(
          pillLine(l10n, HaLockState(paused: true, pauseUntil: until, lockKind: HaLockKind.bedtime, time: time), clock)!
              .text,
          "Paused until 7:00 AM");
    });

    test("nothing holding: today's time, as before", () {
      final line = pillLine(l10n, const HaLockState(paired: true, kids: true, time: time), clock)!;
      expect(line.text, "1 h 10 min left today");
      expect(line.icon, Icons.hourglass_bottom);
      expect(pillLine(l10n, const HaLockState(paired: true, kids: true), clock), isNull);
    });
  });

  group("today's line", () {
    test("Home Assistant's own words come first", () {
      expect(timeLeftLine(l10n, const HaTimeView(text: "1 h 10 min left today", todayLeft: 5), clock),
          "1 h 10 min left today");
    });

    test("an older Home Assistant's minutes are said the same way", () {
      expect(timeLeftLine(l10n, const HaTimeView(todayLeft: 70), clock), "1 h 10 min left today");
      expect(timeLeftLine(l10n, const HaTimeView(todayLeft: 40), clock), "40 min left today");
      expect(timeLeftLine(l10n, const HaTimeView(todayLeft: 0), clock), "No time left today");
      expect(timeLeftLine(l10n, const HaTimeView(todayLeft: 20, bonus: 30, bonusLeft: 25), clock), "20 min bonus left");
      expect(timeLeftLine(l10n, HaTimeView(unlimited: true, unlimitedUntil: DateTime(2026, 11, 17, 18)), clock),
          "Unlimited until 6:00 PM");
      expect(timeLeftLine(l10n, const HaTimeView(unlimited: true), clock), "Unlimited today");
    });

    test("no daily time but a category limit: the category that ends first", () {
      expect(
          timeLeftLine(
              l10n,
              const HaTimeView(categories: [
                HaCategoryTime("Video", left: 50),
                HaCategoryTime("Games", left: 20),
              ]),
              clock),
          "Games: 20 min left");
      expect(timeLeftLine(l10n, const HaTimeView(), clock), isNull);
    });
  });

  test("the detail says bonus time, categories, raised limits, allows and School time off", () {
    final state = HaLockState(
      paired: true,
      kids: true,
      time: HaTimeView(
        text: "1 h 10 min left today",
        todayLeft: 70,
        bonus: 60,
        bonusLeft: 40,
        categories: [
          HaCategoryTime("Games", id: "games", left: 25, text: "Games: 25 min left", raised: true,
              raisedUntil: DateTime(2026, 11, 17, 17)),
          const HaCategoryTime("Video", id: "video", left: 30),
        ],
        categoryBonuses: const [HaCategoryBonus("Messaging", bonus: 15, bonusLeft: 10)],
      ),
      allowedUntil: [HaAllowedUntil(DateTime(2026, 11, 17, 19), group: "video", name: "Video")],
      allowEnds: const [
        HaAllowEnd("ends when you get home", app: "com.example.chat"),
        HaAllowEnd("ends when you get home", group: "games"),
        HaAllowEnd("ends when you get home", app: "com.example.unknown"),
        // Home Assistant's own name wins over the TV's app list
        HaAllowEnd("ends when you leave school", app: "com.example.unknown", name: "Sketchbook"),
      ],
      schoolTimeOff: true,
    );
    expect(timeDetailLines(l10n, state, clock, appName: (p) => p == "com.example.chat" ? "Chat" : null), [
      "1 h 10 min left today",
      "Bonus time: 40 min left of 1 h",
      "Games: 25 min left",
      "Games: extra time until 5:00 PM",
      "Video: 30 min left",
      "Messaging: 10 min bonus left",
      "Video allowed until 7:00 PM",
      "Chat allowed · ends when you get home",
      "Games allowed · ends when you get home",
      "Allowed · ends when you get home",
      "Sketchbook allowed · ends when you leave school",
      "No School time today",
    ]);
  });

  test("Unlimited from an allow of today's time is said once", () {
    final until = DateTime(2026, 11, 17, 18);
    final lifted = HaLockState(allowedUntil: [HaAllowedUntil(until, group: "all", name: "Daily time")]);
    expect(allowLines(l10n, lifted, clock), ["Unlimited until 6:00 PM"]);
    final unlimited = HaLockState(
        time: HaTimeView(unlimited: true, unlimitedText: "Unlimited until 6 PM", unlimitedUntil: until),
        allowedUntil: [HaAllowedUntil(until, group: "all", name: "Daily time")]);
    expect(timeDetailLines(l10n, unlimited, clock), ["Unlimited until 6 PM"]);
  });

  group("the top bar", () {
    late Map<String, Object?> state;

    Future<void> pump(WidgetTester tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_channel, (call) async {
        if (call.method == "getHaLockState") return state;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_channel, null));
      final settings = MockSettingsService();
      when(settings.accentColor).thenReturn(Colors.orange);
      await tester.pumpWidget(ChangeNotifierProvider<SettingsService>.value(
        value: settings,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(backgroundColor: Colors.black, body: Center(child: TimeLeftPill(key: UniqueKey(), channel: FLauncherChannel()))),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets("a kid sees today's time left, and OK opens where extra time came from", (tester) async {
      state = {
        "paired": true,
        "kids": true,
        "time": {
          "text": "1 h 10 min left today",
          "todayLeft": 70,
          "bonus": 60,
          "bonusLeft": 40,
          "origins": [
            {"kind": "bonus", "text": "Bonus +60 · added by Alex in Hearth · 3:21 PM", "at": ms(DateTime(2026, 11, 17, 15, 21))}
          ],
        },
      };
      await pump(tester);
      expect(find.text("1 h 10 min left today"), findsOneWidget);
      expect(find.byKey(const Key("time_left_extra")), findsOneWidget);
      await tester.tap(find.byKey(const Key("statusbar_time_left")));
      await tester.pumpAndSettle();
      expect(find.text("Your time today"), findsOneWidget);
      expect(find.text("Bonus time: 40 min left of 1 h"), findsOneWidget);
      expect(find.text("Where extra time came from"), findsOneWidget);
      expect(find.text("Bonus +60 · added by Alex in Hearth · 3:21 PM"), findsOneWidget);
    });

    testWidgets("nothing in an adult's profile, unpaired, or without Home Assistant's time", (tester) async {
      state = {"paired": true, "kids": false, "time": {"todayLeft": 40}};
      await pump(tester);
      expect(find.byKey(const Key("statusbar_time_left")), findsNothing);
      state = {"paired": false, "kids": true, "time": {"todayLeft": 40}};
      await pump(tester);
      expect(find.byKey(const Key("statusbar_time_left")), findsNothing);
      state = {"paired": true, "kids": true};
      await pump(tester);
      expect(find.byKey(const Key("statusbar_time_left")), findsNothing);
    });

    testWidgets("at bedtime the pill says bedtime, never the minutes, and no plus", (tester) async {
      state = {
        "paired": true,
        "kids": true,
        "lock": {"kind": "bedtime", "until": ms(DateTime(2026, 12, 13, 7, 0))},
        "time": {"text": "1 h 10 min left today", "todayLeft": 70, "bonus": 60, "bonusLeft": 40},
      };
      await pump(tester);
      expect(find.text("Bedtime until 7:00 AM"), findsOneWidget);
      expect(find.textContaining("left today"), findsNothing);
      expect(find.byKey(const Key("time_left_extra")), findsNothing);
    });

    testWidgets("a bedtime shows even without today's time", (tester) async {
      state = {"paired": true, "kids": true, "lock": {"kind": "bedtime"}};
      await pump(tester);
      expect(find.text("Bedtime"), findsOneWidget);
    });

    testWidgets("no extra time: no plus", (tester) async {
      state = {"paired": true, "kids": true, "time": {"todayLeft": 40}};
      await pump(tester);
      expect(find.text("40 min left today"), findsOneWidget);
      expect(find.byKey(const Key("time_left_extra")), findsNothing);
    });
  });
}
