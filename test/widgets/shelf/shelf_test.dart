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

import '../../helpers.dart';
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

  group("moving a tile", () {
    testWidgets("an adult holds OK, moves it with the arrows and OK drops it: the order is saved", (tester) async {
      when(channel.getHaLockState()).thenAnswer((_) async => _kid);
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
