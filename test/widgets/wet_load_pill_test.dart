import 'dart:convert';

import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/models/wet_load.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/wet_load_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

import '../mocks.mocks.dart';

const _channel = MethodChannel('me.efesser.flauncher/method');

void main() {
  late DateTime now;
  late Object? answer;
  late List<Object?> asked;

  String states(String flag, DateTime since) => jsonEncode({
        WetLoad.flag: {"state": flag},
        WetLoad.since: {
          "state": "x",
          "attributes": {"timestamp": since.millisecondsSinceEpoch ~/ 1000}
        },
      });

  Future<void> pump(WidgetTester tester) async {
    asked = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_channel, (call) async {
      if (call.method != "getHaStates") return null;
      asked.add(call.arguments);
      if (answer is Exception) throw answer as Exception;
      return answer;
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
          body: Center(child: WetLoadPill(key: UniqueKey(), channel: FLauncherChannel(), clock: () => now)),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  setUp(() => now = DateTime(2026, 12, 21, 15, 40));

  testWidgets("a waiting load shows how long, asking only for the two entities", (tester) async {
    answer = states("on", DateTime(2026, 12, 21, 15));
    await pump(tester);
    expect(find.text("Washer done · 40 min"), findsOneWidget);
    expect(asked.single, [WetLoad.flag, WetLoad.since]);
    // Quiet: nothing on it takes focus
    expect(find.descendant(of: find.byKey(const Key("statusbar_wet_load")), matching: find.byType(Focus)),
        findsNothing);
  });

  testWidgets("it counts on, and goes once the load is moved", (tester) async {
    answer = states("on", DateTime(2026, 12, 21, 14, 20));
    await pump(tester);
    expect(find.text("Washer done · 1 h 20 min"), findsOneWidget);
    now = now.add(const Duration(minutes: 10));
    await tester.pump(const Duration(minutes: 1));
    expect(find.text("Washer done · 1 h 30 min"), findsOneWidget);
    answer = states("off", DateTime(2026, 12, 21, 14, 20));
    await tester.pump(const Duration(minutes: 1));
    expect(find.byKey(const Key("statusbar_wet_load")), findsNothing);
  });

  testWidgets("just finished, or no time known: it says only that the washer is done", (tester) async {
    answer = states("on", now);
    await pump(tester);
    expect(find.text("Washer done"), findsOneWidget);
    answer = jsonEncode({WetLoad.flag: {"state": "on"}});
    await pump(tester);
    expect(find.text("Washer done"), findsOneWidget);
  });

  testWidgets("off, no sign-in, or Home Assistant away from the start: nothing", (tester) async {
    answer = states("off", DateTime(2026, 12, 21, 15));
    await pump(tester);
    expect(find.byKey(const Key("statusbar_wet_load")), findsNothing);
    answer = null;
    await pump(tester);
    expect(find.byKey(const Key("statusbar_wet_load")), findsNothing);
    answer = PlatformException(code: "FAILED");
    await pump(tester);
    expect(find.byKey(const Key("statusbar_wet_load")), findsNothing);
  });

  testWidgets("Home Assistant away a while: the last word stands five minutes, then it comes back by itself",
      (tester) async {
    answer = states("on", DateTime(2026, 12, 21, 15));
    await pump(tester);
    answer = null;
    now = now.add(const Duration(minutes: 3));
    await tester.pump(const Duration(minutes: 1));
    expect(find.text("Washer done · 43 min"), findsOneWidget);
    now = now.add(const Duration(minutes: 3));
    await tester.pump(const Duration(minutes: 1));
    expect(find.byKey(const Key("statusbar_wet_load")), findsNothing);
    answer = states("on", DateTime(2026, 12, 21, 15));
    await tester.pump(const Duration(minutes: 1));
    expect(find.text("Washer done · 46 min"), findsOneWidget);
  });

  testWidgets("nothing is asked while an app is in front", (tester) async {
    answer = states("on", DateTime(2026, 12, 21, 15));
    await pump(tester);
    expect(asked.length, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(minutes: 5));
    expect(asked.length, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(asked.length, 2);
  });
}
