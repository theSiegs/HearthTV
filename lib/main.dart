/*
 * FLauncher
 * Copyright (C) 2021  Étienne Fesser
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
import 'dart:ui';

import 'package:flauncher/database.dart';
import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/home_forecast.dart';
import 'package:flauncher/providers/household_parent_pin.dart';
import 'package:flauncher/widgets/parent_pin_dialog.dart' show ChannelPinLockoutStore, PinLockout;
import 'package:flauncher/providers/home_agenda.dart';
import 'package:flauncher/providers/calendars.dart';
import 'package:flauncher/providers/home_data_usage.dart';
import 'package:flauncher/providers/home_search.dart';
import 'package:flauncher/providers/search_service.dart';
import 'package:flauncher/providers/poster_lookup.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/companion_updater.dart';
import 'package:flauncher/providers/launcher_state.dart';
import 'package:flauncher/providers/network_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/setup_flow_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/providers/tv_inputs_service.dart';
import 'package:flauncher/providers/notifications_service.dart';
import 'package:flauncher/providers/watch_next_service.dart';
import 'package:flauncher/providers/weather_service.dart';
import 'package:flauncher/providers/backup_service.dart';
import 'package:flauncher/providers/household_looks_service.dart';
import 'package:flauncher/share/household_join.dart';
import 'package:flauncher/share/share_wallpapers.dart';
import 'package:flauncher/providers/update_deferral.dart';
import 'package:flauncher/providers/update_service.dart';
import 'package:flauncher/providers/held_apps.dart';
import 'package:flauncher/providers/profile_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'flauncher_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // A TV is driven by its remote: show what has focus from the start. Flutter otherwise hides focus highlights
  // until the first key press, so a dialog that opens as Hearth starts showed no selected button.
  FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
  await initializeDateFormatting();
  // Glint's faces are Selawik's: its licence goes with them into About → licences
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(["Selawik (Glint Sans)"], await rootBundle.loadString("assets/glint/SELAWIK-OFL.txt"));
  });

  // Configure LRU Image Cache bounds to preserve RAM on Android TV devices
  PaintingBinding.instance.imageCache.maximumSizeBytes = 50 * 1024 * 1024; // 50MB max RAM
  PaintingBinding.instance.imageCache.maximumSize = 100; // max 100 images

  // Global Error Boundary & Crash Protection
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Hearth error boundary: ${details.exception}');
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint('Hearth uncaught error: $error\n$stack');
    return true; // handled, don't crash process
  };

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: const Color(0xFF0F0F0F),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 48),
              const SizedBox(height: 12),
              // Drawn where the failed widget was: usually inside the app's localizations, but not always
              Builder(
                builder: (context) => Text(
                  Localizations.of<AppLocalizations>(context, AppLocalizations)?.errorScreenTitle ??
                      'Something went wrong',
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                details.exceptionAsString(),
                style: const TextStyle(color: Colors.white70, fontSize: 11),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  };

  final sharedPreferences = await SharedPreferences.getInstance();
  final fLauncherChannel = FLauncherChannel();
  // Wrong Parent PINs count in the TV's one count (ParentPinPolicy), which also tells Home Assistant of each lockout
  PinLockout.shared.store = ChannelPinLockoutStore(fLauncherChannel);
  final fLauncherDatabase = FLauncherDatabase(connect());

  runApp(MultiProvider(
      providers: [
        Provider<FLauncherChannel>.value(value: fLauncherChannel),
        ChangeNotifierProvider(
            // Home Assistant's parent PINs are checked on the Java side (it asks the integration first)
            create: (_) => SettingsService(sharedPreferences)..haPinChecker = fLauncherChannel.verifyParentPin,
            lazy: false),
        // Made before the first profile check, which saves a layout: it tells a first start from an existing install
        ChangeNotifierProvider(create: (_) => SetupFlowService(sharedPreferences), lazy: false),
        Provider<BackupService>(
            create: (context) =>
                BackupService(fLauncherDatabase, sharedPreferences)..start(context.read<SettingsService>()),
            dispose: (_, backupService) => backupService.dispose(),
            lazy: false),
        ChangeNotifierProvider(create: (_) => AppsService(fLauncherChannel, fLauncherDatabase, sharedPreferences)),
        ChangeNotifierProvider(create: (context) => LauncherState()..refresh(context.read<AppsService>())),
        ChangeNotifierProvider(create: (_) => NetworkService(fLauncherChannel)),
        ChangeNotifierProvider(
            create: (context) {
              SettingsService settingsService = Provider.of(context, listen: false);
              return WallpaperService(fLauncherChannel, settingsService);
            }
        ),
        ChangeNotifierProvider(create: (_) => TvInputsService(fLauncherChannel)),
        ChangeNotifierProvider(create: (_) => NotificationsService(fLauncherChannel, sharedPreferences)),
        // Cards without a readable poster get their title's from TMDB (with the release's key; off without one)
        ChangeNotifierProvider(
            create: (_) => WatchNextService(fLauncherChannel, sharedPreferences,
                posterLookup: PosterLookup(SearchService(), TmdbClient(), sharedPreferences))),
        ChangeNotifierProvider(create: (_) => WeatherService(fLauncherChannel, sharedPreferences: sharedPreferences)),
        ChangeNotifierProvider(create: (context) {
          final settings = context.read<SettingsService>();
          return UpdateService(fLauncherChannel,
              includePrereleases: () => settings.updatesIncludePrereleases,
              deferral: UpdateDeferral(sharedPreferences, fLauncherChannel.isKidsUserRunning));
        }),
        // The weather forecast over the home (the top bar's weather shows it)
        ChangeNotifierProvider(create: (_) => HomeForecast()),
        // The active profile's Google calendars on the TV, by the top bar's date and time
        ChangeNotifierProvider(create: (_) => HomeAgenda()),
        // The TV's data app by app over the home (the top bar's data usage shows it)
        ChangeNotifierProvider(create: (_) => HomeDataUsage()),
        ChangeNotifierProvider(
            create: (context) {
              final settings = context.read<SettingsService>();
              return CalendarService(
                read: (from, to) => CalendarService.readChannel(fLauncherChannel, from, to),
                requestAccess: fLauncherChannel.requestCalendarPermission,
                hiddenCalendars: () => settings.hiddenCalendars,
                rekeyHiddenCalendars: settings.rekeyHiddenCalendars,
                profileKey: () => settings.layoutOwner,
                settings: settings,
              )..start();
            },
            lazy: false),
        // The home's search (top bar, results row, results grid)
        ChangeNotifierProvider(create: (context) {
          final apps = Provider.of<AppsService>(context, listen: false);
          // TMDB with the key built into this release (the TMDB_API_KEY secret); off without one
          final tmdb = TmdbClient();
          return HomeSearch(tmdb: () => tmdb, installed: (pkg) => apps.getApp(pkg) != null);
        }),
        // Hearth is the TV's updater for its companion apps (checks in the background)
        Provider<CompanionUpdater>(
            create: (context) {
              final settings = context.read<SettingsService>();
              return CompanionUpdater(fLauncherChannel, sharedPreferences,
                  includePrereleases: () => settings.updatesIncludePrereleases,
                  selfUpdate: () => context.read<UpdateService>().updateQuietly())
                ..start();
            },
            dispose: (_, updater) => updater.dispose(),
            lazy: false),
        ChangeNotifierProvider(
            create: (context) => ProfileService(fLauncherChannel, sharedPreferences, context.read<BackupService>(),
                context.read<SettingsService>(), context.read<AppsService>(),
                wallpaperService: context.read<WallpaperService>()),
            lazy: false),
        // The apps a kids profile can't open now, shown out of time on the home
        ChangeNotifierProvider(
            create: (context) {
              final apps = context.read<AppsService>();
              return HeldApps(fLauncherChannel, () => apps.applications.map((a) => a.packageName),
                  profile: Listenable.merge([context.read<ProfileService>(), apps]));
            },
            lazy: false),
        // Household sync: each profile's look, layout and wallpaper pictures in step across the TVs
        Provider<HouseholdLooksService>(
            create: (context) {
              final apps = context.read<AppsService>();
              final wallpaper = context.read<WallpaperService>();
              final profiles = context.read<ProfileService>();
              final settings = context.read<SettingsService>();
              return HouseholdLooksService(fLauncherChannel, sharedPreferences, context.read<BackupService>(),
                  settings, const ShareWallpapers(),
                  onLiveChanged: () async {
                    // What a profile hides by default stays hidden (a kid's YouTube, where HearthTube is), as on a switch
                    final key = settings.layoutOwner;
                    if (key != null) await apps.hideDefaultHiddenApps(key, kids: profiles.isKidsProfile);
                    await apps.refreshState();
                  },
                  onPicturesCopied: (key) => wallpaper.picturesCopied(key),
                  parentPin: HouseholdParentPin(fLauncherChannel, sharedPreferences, settings))
                ..start();
            },
            dispose: (_, looks) => looks.dispose(),
            lazy: false),
        // Joining: what the household's settings change here, and putting this TV's back (the same service)
        Provider<HouseholdJoinReviewer>(create: (context) => context.read<HouseholdLooksService>()),
      ],
      child: FLauncherApp()
    )
  );
}