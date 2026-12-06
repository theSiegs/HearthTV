import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/time_up_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

import '../mocks.mocks.dart';

const _channel = MethodChannel('me.efesser.flauncher/method');

void main() {
  final now = DateTime(2026, 10, 26, 18, 30);
  int ms(DateTime t) => t.millisecondsSinceEpoch;

  late Map<String, Object?> state;
  late Map<String, Object?> askAnswer;
  late List<Map<dynamic, dynamic>> asks;
  late int refreshes;

  setUp(() {
    state = {
      "paired": true,
      "kids": true,
      "timeUp": [
        {"id": "games", "name": "Games"}
      ],
    };
    askAnswer = {
      "ok": true,
      "request": {"id": "r1", "status": "pending", "minutes": 30, "askedMinutes": 30, "expires": ms(now.add(const Duration(minutes: 30)))},
    };
    asks = [];
    refreshes = 0;
  });

  Future<void> pump(WidgetTester tester, {String? heldGroup, String? fallback}) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_channel, (call) async {
      switch (call.method) {
        case "getHaLockState":
          return state;
        case "askForMoreTime":
          asks.add(call.arguments as Map);
          return askAnswer;
        case "refreshHaStatus":
          refreshes++;
          return null;
      }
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
        home: Scaffold(
          backgroundColor: Colors.black,
          body: TimeUpCard(channel: FLauncherChannel(), heldGroup: heldGroup, fallback: fallback, clock: () => now),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets("time up: asks for bonus time (no category) and says it's waiting for an adult", (tester) async {
    await pump(tester, heldGroup: "Games");
    expect(find.text("Time's up for Games today"), findsOneWidget);
    expect(find.text("Ask for bonus time"), findsOneWidget);
    for (final minutes in [15, 30, 45, 60]) {
      expect(find.text("$minutes min"), findsOneWidget);
    }
    await tester.tap(find.text("30 min"));
    await tester.pumpAndSettle();
    expect(asks, [
      {"minutes": 30, "group": "all"}
    ]);
    expect(find.text("Asked for 30 min bonus; waiting for an adult"), findsOneWidget);
    // Waiting: the buttons don't ask again
    await tester.tap(find.text("15 min"));
    await tester.pumpAndSettle();
    expect(asks, hasLength(1));
    // And it asks Home Assistant for a fresh answer meanwhile
    await tester.pump(const Duration(seconds: 20));
    expect(refreshes, 1);
  });

  testWidgets("the answer shows once Home Assistant's state carries it", (tester) async {
    state["request"] = {"id": "r1", "status": "approved", "minutes": 45, "askedMinutes": 30, "answered": ms(now)};
    await pump(tester);
    expect(find.text("An adult gave you 45 min bonus"), findsOneWidget);
    state["request"] = {"id": "r1", "status": "expired", "minutes": 30, "askedMinutes": 30, "answered": ms(now)};
    FLauncherChannel.haStateVersion.value++;
    await tester.pumpAndSettle();
    expect(find.text("No adult answered in time. You can ask again."), findsOneWidget);
  });

  testWidgets("not now: the kid waits out the cooldown", (tester) async {
    state["request"] = {
      "id": "r1",
      "status": "denied",
      "minutes": 30,
      "answered": ms(now.subtract(const Duration(minutes: 3))),
    };
    await pump(tester);
    expect(find.text("You can ask again in 7 min"), findsOneWidget);
    await tester.tap(find.text("15 min"));
    await tester.pumpAndSettle();
    expect(asks, isEmpty);
  });

  testWidgets("the server's cooldown and errors are said", (tester) async {
    askAnswer = {"ok": false, "error": "cooldown", "retryIn": 300};
    await pump(tester, heldGroup: "Games");
    await tester.tap(find.text("15 min"));
    await tester.pumpAndSettle();
    expect(find.text("You can ask again in 5 min"), findsOneWidget);
  });

  testWidgets("a profile Home Assistant doesn't know can't ask", (tester) async {
    askAnswer = {"ok": false, "error": "no_person"};
    await pump(tester, heldGroup: "Games");
    await tester.tap(find.text("15 min"));
    await tester.pumpAndSettle();
    expect(find.textContaining("isn't set up in Home Assistant"), findsOneWidget);
  });

  testWidgets("not paired: no button, and the home's own words", (tester) async {
    state = {"paired": false, "kids": true, "timeUp": []};
    await pump(tester, fallback: "Nothing to watch right now");
    expect(find.text("Nothing to watch right now"), findsOneWidget);
    expect(find.text("Ask for bonus time"), findsNothing);
  });

  testWidgets("a pause says why and until when, with no asking", (tester) async {
    state["pause"] = {"reason": "Dinner", "until": ms(DateTime(2026, 10, 26, 19))};
    await pump(tester, heldGroup: "Games");
    expect(find.text("Screens paused: Dinner"), findsOneWidget);
    expect(find.text("Until 7:00 PM"), findsOneWidget);
    expect(find.text("Ask for bonus time"), findsNothing);
  });

  testWidgets("an adult's pause of the held group says so, with no asking", (tester) async {
    state = {
      "paired": true,
      "kids": true,
      "timeUp": [
        {
          "id": "pause:group:youtube",
          "name": "YouTube (paused: Homework)",
          "paused": {"name": "YouTube", "reason": "Homework", "until": ms(now.add(const Duration(minutes: 30)))},
        }
      ],
    };
    await pump(tester, heldGroup: "YouTube (paused: Homework)");
    expect(find.text("YouTube is paused: Homework"), findsOneWidget);
    expect(find.text("Ask for bonus time"), findsNothing);
  });

  testWidgets("a category at its limit says how much of today's time is left for other things", (tester) async {
    state["dayLeft"] = 40;
    await pump(tester, heldGroup: "Games");
    expect(find.text("Games are done for today · 40 min left for other things"), findsOneWidget);
    expect(find.text("Ask for bonus time"), findsOneWidget);
  });

  testWidgets("hours read as h and min", (tester) async {
    state["dayLeft"] = 70;
    await pump(tester, heldGroup: "Games");
    expect(find.text("Games are done for today · 1 h 10 min left for other things"), findsOneWidget);
  });

  testWidgets("today's time out too: time's up, not a category", (tester) async {
    state["dayLeft"] = 0;
    await pump(tester, heldGroup: "Games");
    expect(find.text("Time's up for Games today"), findsOneWidget);
  });

  testWidgets("bonus time can still be asked for beside a pause of another group", (tester) async {
    state["timeUp"] = <Object>[
      {"id": "games", "name": "Games"},
      {
        "id": "pause:app:com.example.video",
        "name": "Video (paused)",
        "paused": {"name": "Video"},
      },
    ];
    await pump(tester, heldGroup: "Games");
    expect(find.text("Ask for bonus time"), findsOneWidget);
    await tester.tap(find.text("15 min"));
    await tester.pumpAndSettle();
    expect(asks.single["group"], "all");
  });

  testWidgets("bedtime says so, with no asking", (tester) async {
    state["lock"] = {"kind": "bedtime", "until": ms(DateTime(2026, 10, 27, 7))};
    await pump(tester);
    expect(find.text("It's bedtime"), findsOneWidget);
    expect(find.text("Until 7:00 AM"), findsOneWidget);
    expect(find.text("Ask for bonus time"), findsNothing);
  });

  testWidgets("an app's own daily limit says so, not a pause, and opens again tomorrow", (tester) async {
    state = {
      "paired": true,
      "kids": true,
      "timeUp": [
        {
          "id": "app_limit:chat",
          "name": "Chat (daily limit reached)",
          "paused": {"name": "Chat", "reason": "Daily limit reached", "until": ms(DateTime(2026, 10, 27))},
        }
      ],
    };
    await pump(tester, heldGroup: "Chat (daily limit reached)");
    expect(find.text("Chat: daily limit reached"), findsOneWidget);
    expect(find.text("It opens again tomorrow"), findsOneWidget);
    expect(find.textContaining("paused"), findsNothing);
    expect(find.text("Ask for bonus time"), findsNothing);
  });

  testWidgets("an app limit Home Assistant marks askable offers the ask", (tester) async {
    state = {
      "paired": true,
      "kids": true,
      "timeUp": [
        {
          "id": "app_limit:chat",
          "name": "Chat (daily limit reached)",
          "paused": {"name": "Chat", "reason": "Daily limit reached", "askable": true},
        }
      ],
    };
    await pump(tester, heldGroup: "Chat (daily limit reached)");
    expect(find.text("Chat: daily limit reached"), findsOneWidget);
    expect(find.text("Ask for bonus time"), findsOneWidget);
  });

  testWidgets("a blocked app says it's blocked, with no asking", (tester) async {
    state = {
      "paired": true,
      "kids": true,
      "timeUp": [
        {
          "id": "block:com.example.chat",
          "name": "Chat (blocked)",
          "paused": {"name": "Chat", "reason": "Blocked", "until": null},
        }
      ],
    };
    await pump(tester, heldGroup: "Chat (blocked)");
    expect(find.text("Chat is blocked"), findsOneWidget);
    expect(find.text("An adult blocked this app"), findsOneWidget);
    expect(find.textContaining("paused"), findsNothing);
    expect(find.text("Ask for bonus time"), findsNothing);
  });

  testWidgets("a lock says what else holds the kid and what an adult allowed past it", (tester) async {
    state["lock"] = {"kind": "bedtime", "kinds": ["bedtime", "pause"], "until": ms(DateTime(2026, 10, 27, 7))};
    state["allowEnds"] = [
      {"app": null, "group": "messaging", "text": "ends when you get home"}
    ];
    state["allowedUntil"] = [
      {"group": "video", "name": "Video", "until": ms(DateTime(2026, 10, 26, 19))}
    ];
    await pump(tester);
    expect(find.text("It's bedtime"), findsOneWidget);
    expect(find.text("Also: screens paused"), findsOneWidget);
    expect(find.text("Video allowed until 7:00 PM"), findsOneWidget);
    expect(find.text("Allowed · ends when you get home"), findsOneWidget);
  });
}
