import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/models/ha_lock_state.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/profile_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/shelf/all_apps_page.dart';
import 'package:flauncher/widgets/shelf/shelf.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../ha_fake_server.dart';
import '../../helpers.dart';
import 'dart:io';
import '../../mocks.mocks.dart';

const _kid = HaLockState(paired: true, kids: true, time: HaTimeView(text: "1 h 10 min left today", todayLeft: 70));

void main() {
  late SettingsService settings;
  late MockAppsService apps;
  late MockFLauncherChannel channel;
  late FakeProfileService profiles;
  late int upFromTop;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = SettingsService(await SharedPreferences.getInstance());
    apps = MockAppsService();
    when(apps.launcherSections).thenReturn([]);
    when(apps.applications).thenReturn([]);
    channel = MockFLauncherChannel();
    when(channel.getHaLockState()).thenAnswer((_) async => HaLockState.none);
    when(channel.shelfTier(any)).thenAnswer((_) async => "UNKNOWN");
    when(channel.shelfPerson(any)).thenAnswer((_) async => null);
    when(channel.shelfLists(any))
        .thenAnswer((_) async => (missing: true, answered: false, lists: <({String entityId, String name})>[]));
    profiles = FakeProfileService(activeKey: "user:0", activeName: "Alex");
    upFromTop = 0;
  });

  Future<void> pumpShelf(WidgetTester tester, {FLauncherChannel? withChannel, bool noChannel = false}) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsService>.value(value: settings),
        ChangeNotifierProvider<AppsService>.value(value: apps),
        ChangeNotifierProvider<ProfileService?>.value(value: profiles),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(children: [
              Focus(autofocus: true, child: const SizedBox(height: 40)),
              HomeShelf(channel: noChannel ? null : (withChannel ?? channel), onUpFromTop: () => upFromTop++),
            ]),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Finder tile(String id) => find.byKey(Key("shelf_tile_$id"));
  FocusNode node(WidgetTester tester, String id) =>
      tester.widget<Focus>(find.descendant(of: tile(id), matching: find.byType(Focus)).first).focusNode!;

  testWidgets("an adult's shelf: the all-apps tile alone, and no my time", (tester) async {
    await pumpShelf(tester);
    expect(tile("all_apps"), findsOneWidget);
    expect(tile("my_time"), findsNothing);
    expect(find.text("all apps"), findsOneWidget);
  });

  testWidgets("a kid's shelf: my time beside all apps, saying what the pill says", (tester) async {
    when(channel.getHaLockState()).thenAnswer((_) async => _kid);
    await pumpShelf(tester);
    expect(tile("my_time"), findsOneWidget);
    expect(find.text("1 h 10 min left today"), findsOneWidget);
    expect(find.text("my time"), findsOneWidget);
    // All apps first, my time to its right on the same row
    expect(tester.getTopLeft(tile("my_time")).dx, greaterThan(tester.getTopRight(tile("all_apps")).dx));
    expect(tester.getTopLeft(tile("my_time")).dy, tester.getTopLeft(tile("all_apps")).dy);
  });

  testWidgets("at bedtime my time says bedtime, not the time left", (tester) async {
    when(channel.getHaLockState()).thenAnswer((_) async => const HaLockState(
        paired: true, kids: true, lockKind: HaLockKind.bedtime, time: HaTimeView(todayLeft: 70)));
    await pumpShelf(tester);
    expect(find.text("Bedtime"), findsOneWidget);
    expect(find.textContaining("left today"), findsNothing);
  });

  group("when what it reads is missing", () {
    testWidgets("Hearth not paired: no my time, all apps still there", (tester) async {
      when(channel.getHaLockState()).thenAnswer((_) async => const HaLockState(kids: true));
      await pumpShelf(tester);
      expect(tile("my_time"), findsNothing);
      expect(tile("all_apps"), findsOneWidget);
    });

    testWidgets("Hearth's word can't be read: the shelf steps down to all apps, quietly", (tester) async {
      when(channel.getHaLockState()).thenAnswer((_) async => throw PlatformException(code: "gone"));
      await pumpShelf(tester);
      expect(tile("my_time"), findsNothing);
      expect(tile("all_apps"), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets("no channel at all (Hearth not installed): all apps only", (tester) async {
      await pumpShelf(tester, noChannel: true);
      expect(tile("my_time"), findsNothing);
      expect(tile("all_apps"), findsOneWidget);
    });

    testWidgets("paired and a kid, but nothing said about time yet: greyed, with no value", (tester) async {
      when(channel.getHaLockState()).thenAnswer((_) async => const HaLockState(paired: true, kids: true));
      await pumpShelf(tester);
      expect(tile("my_time"), findsOneWidget);
      expect(find.descendant(of: tile("my_time"), matching: find.byKey(const Key("shelf_value"))), findsNothing);
    });

    testWidgets("and it comes back by itself when Hearth speaks again", (tester) async {
      when(channel.getHaLockState()).thenAnswer((_) async => throw PlatformException(code: "gone"));
      await pumpShelf(tester);
      expect(tile("my_time"), findsNothing);
      when(channel.getHaLockState()).thenAnswer((_) async => _kid);
      FLauncherChannel.haStateVersion.value++;
      await tester.pumpAndSettle();
      expect(tile("my_time"), findsOneWidget);
    });
  });

  testWidgets("during a profile switch only all apps shows: nothing of the last person's", (tester) async {
    when(channel.getHaLockState()).thenAnswer((_) async => _kid);
    await pumpShelf(tester);
    expect(tile("my_time"), findsOneWidget);
    profiles.switchTo("user:10", "Sam");
    await tester.pumpAndSettle();
    expect(tile("my_time"), findsNothing);
    expect(tile("all_apps"), findsOneWidget);
  });

  testWidgets("the profile's own order: my time first when it was moved there", (tester) async {
    when(channel.getHaLockState()).thenAnswer((_) async => _kid);
    await settings.setShelfOrder(["my_time", "all_apps"]);
    await pumpShelf(tester);
    expect(tester.getTopLeft(tile("my_time")).dx, lessThan(tester.getTopLeft(tile("all_apps")).dx));
  });

  testWidgets("Up from the top row goes back to the dock", (tester) async {
    await pumpShelf(tester);
    node(tester, "all_apps").requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(upFromTop, 1);
  });

  testWidgets("OK on all apps opens its page; another profile closes it", (tester) async {
    await pumpShelf(tester);
    node(tester, "all_apps").requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(AllAppsPage), findsOneWidget);

    profiles.switchTo("user:10", "Sam");
    await tester.pumpAndSettle();
    expect(find.byType(AllAppsPage), findsNothing);
  });

  group("Home Assistant tiles", () {
    late HaFakeServer server;

    setUp(() async {
      server = await HaFakeServer.start(states: {
        "light.den_lamp": {"s": "off", "a": {"friendly_name": "Den lamp"}},
        "switch.fireplace": {"s": "off", "a": {"friendly_name": "Fireplace"}},
        "lock.front_door": {"s": "locked", "a": {"friendly_name": "Front door"}},
        "sensor.alex_waiting": {"s": "2", "a": {"messages": []}},
        "sensor.sam_waiting": {"s": "5", "a": {"messages": []}},
      });
      server.areas = [
        {"area_id": "den", "name": "Den"}
      ];
      server.entityRegistry = [
        {"ei": "light.den_lamp", "ai": "den"},
        {"ei": "switch.fireplace", "ai": "den"},
        {"ei": "lock.front_door"},
        {"ei": "sensor.alex_waiting"},
        {"ei": "sensor.sam_waiting"},
      ];
      when(channel.getHaConnection()).thenAnswer((_) async => (url: server.url, token: server.token));
      when(channel.shelfArea()).thenAnswer((_) async => "Den");
      when(channel.shelfTier(any)).thenAnswer((_) async => "ADULT");
      when(channel.shelfCall(any, any, any, any, value: anyNamed("value"))).thenAnswer((_) async => "ok");
    });

    tearDown(() => server.close());

    /// Unmounts the shelf and lets the socket's close time-out pass (it runs on the test's fake clock).
    Future<void> finish(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
    }

    Future<void> waitFor(WidgetTester tester, Finder finder) async {
      for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
      expect(finder, findsWidgets);
    }

    testWidgets("an adult's room and house tiles come from Home Assistant, after all apps", (tester) async {
      await pumpShelf(tester);
      await waitFor(tester, tile("lights"));
      expect(tile("doors"), findsOneWidget);
      expect(find.text("all off"), findsOneWidget);
      expect(tester.getTopLeft(tile("lights")).dx, greaterThan(tester.getTopLeft(tile("all_apps")).dx));
      await finish(tester);
    });

    testWidgets("arrows move between tiles; OK opens the stack; an action goes to Java's shelfCall", (tester) async {
      await pumpShelf(tester);
      await waitFor(tester, tile("doors"));
      node(tester, "all_apps").requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(node(tester, "lights").hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(node(tester, "all_apps").hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key("shelf_stack_page")), findsOneWidget);
      await tester.tap(find.byKey(const Key("shelf_action_light.den_lamp_turn_on_")));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pumpAndSettle();
      verify(channel.shelfCall("user:0", "light", "turn_on", "light.den_lamp", value: null)).called(1);
      await finish(tester);
    });

    testWidgets("a refusal from Java says so once", (tester) async {
      when(channel.shelfCall(any, any, any, any, value: anyNamed("value"))).thenAnswer((_) async => "KID_RULE");
      await pumpShelf(tester);
      await waitFor(tester, tile("lights"));
      await tester.tap(tile("lights"));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key("shelf_action_light.den_lamp_turn_on_")));
      await tester.pumpAndSettle();
      expect(find.text("That isn't allowed."), findsWidgets);
      await finish(tester);
    });

    testWidgets("the brightness bar: arrows move it, and the light is set once, after they rest", (tester) async {
      server.states["light.den_lamp"] = {
        "s": "on",
        "a": {"friendly_name": "Den lamp", "brightness": 128}
      };
      await pumpShelf(tester);
      await waitFor(tester, tile("lights"));
      await tester.tap(tile("lights"));
      await tester.pumpAndSettle();
      final bar = find.byKey(const Key("shelf_brightness_light.den_lamp"));
      expect(bar, findsOneWidget);
      expect(find.text("50%"), findsOneWidget);
      // From Turn off, Right reaches the bar; two more presses there go to 70 %
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text("70%"), findsOneWidget);
      verifyNever(channel.shelfCall(any, "light", "turn_on", any, value: anyNamed("value")));
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump();
      verify(channel.shelfCall("user:0", "light", "turn_on", "light.den_lamp", value: 70)).called(1);
      await finish(tester);
    });

    testWidgets("a kid sees what Hearth refused read only, with no actions to press", (tester) async {
      when(channel.getHaLockState()).thenAnswer((_) async => _kid);
      when(channel.shelfTier(any)).thenAnswer((_) async => "KID");
      when(channel.shelfKidMay(any, any))
          .thenAnswer((_) async => (mapped: true, answered: true, allowed: {"light.den_lamp", "lock.front_door"}));
      profiles.setKids(true);
      await pumpShelf(tester);
      await waitFor(tester, tile("lights"));
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
      await tester.tap(tile("lights"));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key("shelf_action_light.den_lamp_turn_on_")), findsOneWidget);
      expect(find.byKey(const Key("shelf_action_switch.fireplace_turn_on_")), findsNothing);
      expect(find.textContaining("Look only"), findsOneWidget);
      await finish(tester);
    });

    testWidgets("Hearth saying its kid answers changed drops the old answer and asks again", (tester) async {
      when(channel.getHaLockState()).thenAnswer((_) async => _kid);
      when(channel.shelfTier(any)).thenAnswer((_) async => "KID");
      var asks = 0;
      when(channel.shelfKidMay(any, any)).thenAnswer((_) async {
        asks++;
        return asks == 1
            ? (mapped: true, answered: true, allowed: {"light.den_lamp"})
            : (mapped: true, answered: true, allowed: <String>{});
      });
      profiles.setKids(true);
      await pumpShelf(tester);
      await waitFor(tester, tile("lights"));
      Future<void> settle() async {
        for (var i = 0; i < 10; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
          await tester.pump();
        }
      }

      await settle();
      expect(asks, 1);
      server.fire("hearth_kid_controls_changed", {"version": 2});
      await settle();
      expect(asks, 2);
      await tester.tap(tile("lights"));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key("shelf_action_light.den_lamp_turn_on_")), findsNothing);
      await finish(tester);
    });

    testWidgets("a kid's ask Hearth didn't answer is asked again by itself, and the rows come back", (tester) async {
      when(channel.getHaLockState()).thenAnswer((_) async => _kid);
      when(channel.shelfTier(any)).thenAnswer((_) async => "KID");
      var asks = 0;
      when(channel.shelfKidMay(any, any)).thenAnswer((_) async {
        asks++;
        return asks == 1
            ? (mapped: true, answered: false, allowed: <String>{})
            : (mapped: true, answered: true, allowed: {"light.den_lamp"});
      });
      profiles.setKids(true);
      await pumpShelf(tester);
      await waitFor(tester, tile("lights"));
      Future<void> settle() async {
        for (var i = 0; i < 10; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
          await tester.pump();
        }
      }

      await settle();
      expect(asks, 1);
      // The first retry is 2 s later, with no profile switch
      await tester.pump(const Duration(seconds: 3));
      await settle();
      expect(asks, 2);
      await tester.tap(tile("lights"));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key("shelf_action_light.den_lamp_turn_on_")), findsOneWidget);
      await finish(tester);
    });

    testWidgets("a profile Java's gate calls UNKNOWN draws all apps only", (tester) async {
      when(channel.shelfTier(any)).thenAnswer((_) async => "UNKNOWN");
      await pumpShelf(tester);
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
      expect(tile("all_apps"), findsOneWidget);
      expect(tile("lights"), findsNothing);
      expect(tile("family"), findsNothing);
      await finish(tester);
    });

    testWidgets("a kid Hearth hasn't mapped gets no Home Assistant tiles", (tester) async {
      when(channel.getHaLockState()).thenAnswer((_) async => _kid);
      when(channel.shelfTier(any)).thenAnswer((_) async => "KID");
      when(channel.shelfKidMay(any, any)).thenAnswer((_) async => (mapped: false, answered: true, allowed: <String>{}));
      profiles.setKids(true);
      await pumpShelf(tester);
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
      expect(tile("lights"), findsNothing);
      expect(tile("my_time"), findsOneWidget);
      await finish(tester);
    });

    testWidgets("person tiles follow the Google TV profile key: two adults each see only their own", (tester) async {
      when(channel.shelfTier(any)).thenAnswer((_) async => "ADULT");
      when(channel.shelfPerson("user:0")).thenAnswer((_) async => "person.alex");
      when(channel.shelfPerson("user:10")).thenAnswer((_) async => "person.sam");
      await pumpShelf(tester);
      Future<void> settle() async {
        for (var i = 0; i < 15; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
          await tester.pump();
        }
      }

      await waitFor(tester, tile("messages"));
      await settle();
      expect(find.text("2 new"), findsOneWidget);
      final transition = profiles.switchTo("user:10", "Sam");
      await tester.pump();
      // At once: nothing of Alex's while Sam's are read
      expect(find.text("2 new"), findsNothing);
      profiles
        ..layoutReady()
        ..endTransition(transition);
      await waitFor(tester, find.text("5 new"));
      expect(find.text("2 new"), findsNothing);
      await finish(tester);
    });

    testWidgets("another profile closes an open stack", (tester) async {
      await pumpShelf(tester);
      await waitFor(tester, tile("lights"));
      await tester.tap(tile("lights"));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key("shelf_stack_page")), findsOneWidget);
      profiles.switchTo("user:10", "Sam");
      await tester.pumpAndSettle();
      expect(find.byKey(const Key("shelf_stack_page")), findsNothing);
      await finish(tester);
    });
  });

  test("the shelf never acts on Home Assistant from Dart: only through Java's shelfCall", () {
    for (final file in Directory("lib/widgets/shelf").listSync().whereType<File>()) {
      final source = file.readAsStringSync();
      for (final forbidden in ["HaPanelService", ".callService(", ".perform(", "call_service"]) {
        expect(source.contains(forbidden), isFalse, reason: "${file.path} has $forbidden");
      }
    }
    final home = File("lib/providers/shelf_home.dart").readAsStringSync();
    expect(home.contains("callService"), isFalse);
    expect(home.contains("call_service"), isFalse);
  });

  group("moving a tile", () {
    testWidgets("an adult holds OK, moves it with the arrows and OK drops it: the order is saved", (tester) async {
      when(channel.getHaLockState()).thenAnswer((_) async => _kid);
      when(channel.shelfTier(any)).thenAnswer((_) async => "KID");
      await pumpShelf(tester);
      node(tester, "all_apps").requestFocus();
      await tester.pumpAndSettle();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(settings.shelfOrder, ["my_time", "all_apps"]);
      expect(node(tester, "all_apps").hasFocus, isTrue);
      expect(tester.getTopLeft(tile("all_apps")).dx, greaterThan(tester.getTopLeft(tile("my_time")).dx));

      // OK drops it; OK again opens the page as ever
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(AllAppsPage), findsOneWidget);
    });

    testWidgets("in a kids profile it needs the parent PIN: none set, nothing moves", (tester) async {
      when(channel.getHaLockState()).thenAnswer((_) async => _kid);
      when(channel.shelfTier(any)).thenAnswer((_) async => "KID");
      profiles.setKids(true);
      await pumpShelf(tester);
      node(tester, "all_apps").requestFocus();
      await tester.pumpAndSettle();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      // The ask-an-adult message, not a moving tile
      expect(find.byType(Dialog), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(settings.shelfOrder, isEmpty);
    });
  });
}
