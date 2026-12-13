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

import 'package:flauncher/models/parent_channel.dart';
import 'package:flauncher/models/data_usage.dart';
import 'package:flauncher/models/ha_lock_state.dart';
import 'package:flauncher/quiet_failure.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// A channel call that failed and was answered with a default: its name and the error's type go to the log, so a
/// feature that quietly stays off leaves a trace.
void _failed(String method, Object error) => noteFailure('channel $method', error);

class FLauncherChannel {
  static const _methodChannel = MethodChannel('me.efesser.flauncher/method');
  static const _appsEventChannel = EventChannel('me.efesser.flauncher/event_apps');
  static const _networkChannel = EventChannel('com.thesiegs.hearth/network');
  static const _notificationsEventChannel = EventChannel('me.efesser.flauncher/event_notifications');
  static const _weatherEventChannel = EventChannel('me.efesser.flauncher/event_weather');
  static const _watchNextEventChannel = EventChannel('me.efesser.flauncher/event_watch_next');

  Future<List<Map<dynamic, dynamic>>> getApplications() async {
    try {
      List<Map<dynamic, dynamic>>? applications = await _methodChannel.invokeListMethod("getApplications");
      return applications ?? const [];
    } catch (e) {
      _failed("getApplications", e);
      return const [];
    }
  }

  Future<Uint8List> getApplicationBanner(String packageName) async {
    try {
      final Uint8List? bytes = await _methodChannel.invokeMethod("getApplicationBanner", packageName);
      return bytes ?? Uint8List(0);
    } catch (e) {
      _failed("getApplicationBanner", e);
      return Uint8List(0);
    }
  }

  Future<Uint8List> getApplicationIcon(String packageName) async {
    try {
      final Uint8List? bytes = await _methodChannel.invokeMethod("getApplicationIcon", packageName);
      return bytes ?? Uint8List(0);
    } catch (e) {
      _failed("getApplicationIcon", e);
      return Uint8List(0);
    }
  }

  Future<void> launchActivityFromAction(String action) async => await _methodChannel.invokeMethod('launchActivityFromAction', action);

  Future<void> launchApp(String packageName) async => await _methodChannel.invokeMethod('launchApp', packageName);

  Future<bool> openUrl(String url) async {
    try {
      final bool? success = await _methodChannel.invokeMethod("openUrl", url);
      return success ?? false;
    } catch (e) {
      _failed("openUrl", e);
      return false;
    }
  }

  Future<void> openSettings() async => await _methodChannel.invokeMethod('openSettings');

  Future<void> openAppInfo(String packageName) async => await _methodChannel.invokeMethod('openAppInfo', packageName);

  Future<void> uninstallApp(String packageName) async => await _methodChannel.invokeMethod('uninstallApp', packageName);

  Future<bool> isDefaultLauncher() async => await _methodChannel.invokeMethod('isDefaultLauncher');

  Future<bool> checkForGetContentAvailability() async =>
      await _methodChannel.invokeMethod("checkForGetContentAvailability");

  /// The TV's connection now: {type: "wifi" | "wired" | "cellular" | "none", vpn: bool, internet: bool}.
  Future<Map<String, dynamic>> getNetworkStatus() async =>
      ((await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("getNetworkStatus")) ?? {}).cast<String, dynamic>();

  Future<int> getDailyDataUsage() async {
    try {
      final int usage = await _methodChannel.invokeMethod("getDailyDataUsage");
      return usage;
    } on PlatformException catch (e) {
      _failed("getDailyDataUsage", e);
      return -1;
    }
  }

  Future<int> getWeeklyDataUsage() async {
    try {
      final int usage = await _methodChannel.invokeMethod("getWeeklyDataUsage");
      return usage;
    } on PlatformException catch (e) {
      _failed("getWeeklyDataUsage", e);
      return -1;
    }
  }

  Future<int> getMonthlyDataUsage() async {
    try {
      final int usage = await _methodChannel.invokeMethod("getMonthlyDataUsage");
      return usage;
    } on PlatformException catch (e) {
      _failed("getMonthlyDataUsage", e);
      return -1;
    }
  }

  /// The TV's data this period ("daily", "weekly" or "monthly"), app by app; null without usage access.
  Future<DataUsageBreakdown?> getDataUsageByApp(String period) async {
    try {
      final Map<dynamic, dynamic>? map = await _methodChannel.invokeMethod("getDataUsageByApp", period);
      return map == null ? null : DataUsageBreakdown.fromMap(map);
    } on PlatformException catch (e) {
      _failed("getDataUsageByApp", e);
      return null;
    }
  }

  Future<bool> checkUsageStatsPermission() async =>
      await _methodChannel.invokeMethod("checkUsageStatsPermission");

  Future<void> requestUsageStatsPermission() async =>
      await _methodChannel.invokeMethod("requestUsageStatsPermission");


  Future<void> openDefaultLauncherSettings() async =>
      await _methodChannel.invokeMethod("openDefaultLauncherSettings");

  Future<void> openProfileChooser() async => await _methodChannel.invokeMethod("openProfileChooser");

  Future<String?> getActiveProfileName() async => await _methodChannel.invokeMethod<String>("getActiveProfileName");

  /// What this TV is called (Google TV's Settings > System > About > Device name), else its model.
  Future<String?> getTvName() async => await _methodChannel.invokeMethod<String>("getTvName");

  /// The active Google TV profile's lasting key ("user:11"), known before its name and unchanged by renames;
  /// per-profile things are saved under it. Null when Hearth can't tell.
  Future<String?> getActiveProfileKey() async => await _methodChannel.invokeMethod<String>("getActiveProfileKey");

  /// Hearth is the app's installer of record, so Android lets Hearth update it without asking.
  Future<bool> isInstalledByHearth(String packageName) async =>
      await _methodChannel.invokeMethod<bool>("isInstalledByHearth", packageName) ?? false;

  /// The app whose window is in front (as Hearth's accessibility service last saw it), or null.
  Future<String?> getForegroundPackage() async => await _methodChannel.invokeMethod<String>("getForegroundPackage");

  /// Whether the TV's screen is on (someone may be watching); true when Android won't say.
  Future<bool> isScreenOn() async => await _methodChannel.invokeMethod<bool>("isScreenOn") ?? true;

  /// Whether this Hearth runs in the TV's owner user (not a kids profile's).
  Future<bool> isOwnerUser() async => await _methodChannel.invokeMethod<bool>("isOwnerUser") ?? false;

  /// Whether a Google TV kids profile's user is running (Hearth's automatic updates wait then); true when Android
  /// won't say.
  Future<bool> isKidsUserRunning() async => await _methodChannel.invokeMethod<bool>("isKidsUserRunning") ?? true;

  /// The companion update setting changed (HearthTube reads it from Hearth's provider).
  Future<void> companionSettingsChanged() async => await _methodChannel.invokeMethod("companionSettingsChanged");

  /// After a profile change: what only Hearth's native side knows is in (another profile's agent has reported its
  /// Continue Watching, or that profile can't have an agent).
  Future<bool> isProfileDataReady() async => await _methodChannel.invokeMethod<bool>("isProfileDataReady") ?? true;

  /// Hearth's home is complete for this profile (shared with HearthTube as profile_ready).
  Future<void> setProfileReady(String key) async => await _methodChannel.invokeMethod("setProfileReady", key);

  /// A Google TV profile's photo (PNG, cropped from its chooser) and when it last changed (0: no photo).
  Future<({Uint8List? png, int modified})> getProfileAvatar(String name) async {
    final map = await _methodChannel.invokeMapMethod<String, dynamic>("getProfileAvatar", name);
    return (png: map?["png"] as Uint8List?, modified: (map?["modified"] as int?) ?? 0);
  }

  Future<bool> isKidsProfile() async => await _methodChannel.invokeMethod<bool>("isKidsProfile") ?? false;

  /// The TV's kids profiles (Family Link-supervised profile users) and whether Hearth is on each, as Android lists
  /// it: {kids: [{userId, profileKey, name, running, hearth, hearthKept, hearthTube, hearthTubeKept}], hearthTubeOnOwner, keep
  /// (new kids profiles get Hearth by themselves), trusted (the TV trusts Hearth's adb key), adbEnabled,
  /// protectionRead}. The *Kept columns are null unless [checkProtection] read them over Hearth's own adb, which
  /// happens only over a key the TV trusts already, so looking never asks "Allow debugging?". See
  /// [KidsProfilesState].
  /// The phones paired with the remote API (docs/tv-remote-api.md): {phones: [{fingerprint, name, role (none, kid or
  /// parent), profileKey (a kid's phone's kid), pairedAt, lastUsed}], kids: [{profileKey, name}], canBind} (false in a
  /// kids profile, where a phone can't be bound).
  Future<Map<dynamic, dynamic>> getRemotePhones() async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("getRemotePhones") ?? {};

  /// Binds a phone (V2.4): "none" (not this one), "parent" (an adult's phone) or "kid" with the kid's [profileKey].
  Future<bool> setRemotePhoneRole(String fingerprint, String role, {String? profileKey}) async =>
      await _methodChannel.invokeMethod<bool>(
          "setRemotePhoneRole", {"fingerprint": fingerprint, "role": role, "profileKey": profileKey}) ??
      false;

  /// Forgets the phone now; its open session closes.
  Future<bool> removeRemotePhone(String fingerprint) async =>
      await _methodChannel.invokeMethod<bool>("removeRemotePhone", fingerprint) ?? false;

  Future<Map<dynamic, dynamic>> getKidsProfilesState({bool checkProtection = false}) async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("getKidsProfilesState", checkProtection) ?? {};

  /// A parent's Fix: puts Hearth, and HearthTube when the owner has it, on every kids profile where one is missing
  /// or Google TV could remove it, and from then on Hearth puts itself on new kids profiles too. Only ever touches
  /// Hearth's own two apps; each kids profile an app is added to sends Family Link's "app added" notice. The first
  /// time, the TV asks "Allow debugging?"; until the parent allows it this throws a PlatformException ("SELF_ADB").
  /// Returns a short log of what was done. [userId]: only that kids profile (one kid's page, once HearthTube is
  /// on the TV).
  Future<List<String>> fixKidsProfiles({int? userId}) async =>
      await _methodChannel.invokeListMethod<String>("fixKidsProfiles", userId) ?? [];

  /// Opens HearthTube's settings for the kids profile on now, in that kid's own copy (at [section]: general, player,
  /// accounts, blocked_words...), or HearthTube's main screen when its settings screen can't be opened directly.
  /// False when no kids profile is on, or it doesn't have HearthTube.
  Future<bool> openHearthTubeSettings({String? section}) async =>
      await _methodChannel.invokeMethod<bool>("openHearthTubeSettings", section) ?? false;

  /// A parent's Remove: takes Hearth and HearthTube off the kids profiles (and any other profile they're on), and
  /// Hearth stops putting itself on new ones. What must run before Hearth itself is uninstalled.
  Future<List<String>> removeHearthFromKidsProfiles() async =>
      await _methodChannel.invokeListMethod<String>("removeHearthFromKidsProfiles") ?? [];

  /// Opens Android's uninstall screen for Hearth itself. Call [removeHearthFromKidsProfiles] first so the kids'
  /// copies are taken off before Hearth goes (otherwise they'd be left behind).
  Future<void> uninstallHearth() async => await _methodChannel.invokeMethod("uninstallHearth");

  /// Hands control to Google TV's own home so the parent can use the native interface for a bit. Hearth stops
  /// bouncing back on its own until they press the Home button (or a short window passes). False if it couldn't open.
  Future<bool> openGoogleTvHome() async =>
      await _methodChannel.invokeMethod<bool>("openGoogleTvHome") ?? false;

  /// Whether Google TV's own home is on (Hearth stays out of its way; the Home button still opens Hearth).
  Future<bool> getGoogleTvHome() async => await _methodChannel.invokeMethod<bool>("getGoogleTvHome") ?? false;

  /// Turns Google TV's home on (showing it) or off.
  Future<void> setGoogleTvHome(bool on) async => await _methodChannel.invokeMethod("setGoogleTvHome", on);

  /// Profile Pairing's state: {enabled, voiceDefault}.
  Future<Map<dynamic, dynamic>> getProfilePairingStatus() async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("getProfilePairingStatus") ?? {};

  /// For each app, the Google TV profile that last had it in front on the TV.
  Future<Map<dynamic, dynamic>> getAppLastProfiles() async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("getAppLastProfiles") ?? {};

  /// Listens with the TV's speech recognizer; what was said, or null when cancelled or nothing was heard.
  Future<String?> voiceSearch() async => await _methodChannel.invokeMethod<String>("voiceSearch");

  /// The TV's keyboard for Hearth's text fields: {current, kind ("onscreen", "phone", "voice" or "none"), phone (a
  /// phone remote is there now), canSwitch (Hearth may change the TV's keyboard), onScreen (the one it would use)}.
  Future<Map<dynamic, dynamic>> getKeyboardStatus() async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("getKeyboardStatus") ?? {};

  /// Puts the TV's on-screen keyboard back when its keyboard is a phone's with no phone there (needs the keyboard
  /// setup fix). True when it switched.
  Future<bool> useOnScreenKeyboard() async => await _methodChannel.invokeMethod<bool>("useOnScreenKeyboard") ?? false;

  /// Android's keyboard chooser, which changes the TV's keyboard for every app. False when it couldn't be shown.
  Future<bool> showKeyboardPicker() async => await _methodChannel.invokeMethod<bool>("showKeyboardPicker") ?? false;

  /// A search the remote asked for before Flutter was listening: "voice", "text" or null.
  Future<String?> takePendingSearch() async => await _methodChannel.invokeMethod<String>("takePendingSearch");

  /// The app whose profile PINs Profile Pairing's "Change PIN" asked for before Flutter was listening, or null.
  Future<String?> takePendingProfilePins() async =>
      await _methodChannel.invokeMethod<String>("takePendingProfilePins");

  /// Calls [onOpen] with the app's package when Profile Pairing's "Change PIN" asks for its PINs in Settings.
  static void listenForProfilePins(void Function(String packageName) onOpen) {
    _onOpenProfilePins = onOpen;
    _listen();
  }

  static void Function(String packageName)? _onOpenProfilePins;

  /// A Hearth integration notice's button pressed while Hearth wasn't running yet: {person, item, index, title, button,
  /// phone}, or null.
  Future<Map<dynamic, dynamic>?> takePendingNoticePress() async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("takePendingNoticePress");

  /// Calls [onPress] when one of the Hearth integration's notice buttons is pressed (in the Bell or its pop-up): the
  /// Parent PIN pad opens for it.
  static void listenForNoticePress(void Function(Map<dynamic, dynamic> press) onPress) {
    _onNoticePress = onPress;
    _listen();
  }

  static void Function(Map<dynamic, dynamic> press)? _onNoticePress;

  /// Asks the Hearth integration to run a notice's button: with the Parent PIN, or (no [pin]) by the adults' phones.
  /// {"result": "done" | "pending" | "gone" | "wrong_pin" | "too_many" | "bad_request" | "unsupported" |
  /// "unreachable" | "failed", "retryAfter": seconds}.
  Future<Map<dynamic, dynamic>> pressIntegrationNotice(String person, String item, int index, {String? pin}) async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
          "pressIntegrationNotice", {"person": person, "item": item, "index": index, "pin": pin}) ??
      {"result": "failed"};

  /// Whether Hearth can type profile PINs in the app yet (it has a recipe for the app's PIN screen).
  Future<bool> profilePinEntrySupported(String packageName) async =>
      await _methodChannel.invokeMethod<bool>("profilePinEntrySupported", packageName) ?? false;

  /// A saved streaming-app profile PIN's state, never the PIN: {status ("none", "saved", "rejected"),
  /// length, savedAt, rejections, paused}.
  /// A PIN belongs to the Google TV profile that saved it: [profileKey]'s, or the profile on now's.
  Future<Map<dynamic, dynamic>> getProfilePinStatus(String packageName, String appProfile,
          {String? profileKey}) async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("getProfilePinStatus",
          {"packageName": packageName, "appProfile": appProfile, "profileKey": profileKey}) ??
      {};

  /// Hands the PIN to the Android side, which encrypts it at once (Keystore); false when it couldn't be saved.
  Future<bool> saveProfilePin(String packageName, String appProfile, String pin) async =>
      await _methodChannel.invokeMethod<bool>(
          "saveProfilePin", {"packageName": packageName, "appProfile": appProfile, "pin": pin}) ??
      false;

  /// Approving switches from a phone, for the profile on now: {haConfigured, on, notify, pin (as a PIN's status)}.
  Future<Map<dynamic, dynamic>> getPhoneApproval() async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("getPhoneApproval") ?? {};

  Future<void> setPhoneApprovalOn(bool on) async => await _methodChannel.invokeMethod("setPhoneApprovalOn", on);

  /// The Home Assistant companion app's notify service ("mobile_app_…") that reaches this profile's owner.
  Future<void> setPhoneApprovalNotify(String? service) async =>
      await _methodChannel.invokeMethod("setPhoneApprovalNotify", service);

  Future<List<String>> getHaNotifyServices() async =>
      (await _methodChannel.invokeListMethod<String>("getHaNotifyServices")) ?? [];

  Future<bool> testPhoneApproval() async => await _methodChannel.invokeMethod<bool>("testPhoneApproval") ?? false;

  /// The profile on now's Google TV PIN, typed into Google TV's PIN screen once its owner allowed a switch.
  Future<bool> saveGoogleTvPin(String pin) async =>
      await _methodChannel.invokeMethod<bool>("saveGoogleTvPin", pin) ?? false;

  Future<void> removeGoogleTvPin() async => await _methodChannel.invokeMethod("removeGoogleTvPin");

  /// Whether Hearth types saved streaming PINs at all on this TV (one switch for every app and profile).
  Future<bool> isPinTypingOn() async => await _methodChannel.invokeMethod<bool>("isPinTypingOn") ?? true;

  Future<void> setPinTypingOn(bool on) async => await _methodChannel.invokeMethod("setPinTypingOn", on);

  /// The last PIN entries on this TV, newest first: {package, versionCode, content, result, at}. No names or PINs.
  Future<List<Map<dynamic, dynamic>>> getPinEntryLog() async =>
      (await _methodChannel.invokeListMethod<Map<dynamic, dynamic>>("getPinEntryLog")) ?? [];

  Future<void> removeProfilePin(String packageName, String appProfile, {String? profileKey}) async =>
      await _methodChannel.invokeMethod(
          "removeProfilePin", {"packageName": packageName, "appProfile": appProfile, "profileKey": profileKey});

  /// The account-wide content PIN an app asks for when a title starts (Paramount+), never the PIN: as
  /// [getProfilePinStatus]. Empty for an app without one.
  Future<Map<dynamic, dynamic>> getContentPinStatus(String packageName) async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("getContentPinStatus", {"packageName": packageName}) ??
      {};

  /// Hands the content PIN to the Android side, which encrypts it at once; false when it couldn't be saved.
  Future<bool> saveContentPin(String packageName, String pin) async =>
      await _methodChannel.invokeMethod<bool>("saveContentPin", {"packageName": packageName, "pin": pin}) ?? false;

  Future<void> removeContentPin(String packageName) async =>
      await _methodChannel.invokeMethod("removeContentPin", {"packageName": packageName});

  /// Locks the current adult profile with Google TV's own profile lock (its PIN screen). False in a kids profile
  /// or when it couldn't be opened.
  Future<bool> lockProfile() async => await _methodChannel.invokeMethod<bool>("lockProfile") ?? false;

  /// "Lock when the TV sleeps": minutes the TV must sleep before it locks on waking (0 for any sleep), or -1 for off.
  Future<int> getLockOnSleepMinutes() async => await _methodChannel.invokeMethod<int>("getLockOnSleepMinutes") ?? -1;

  Future<void> setLockOnSleepMinutes(int minutes) async =>
      await _methodChannel.invokeMethod("setLockOnSleepMinutes", minutes);

  /// The videos a kid's HearthTube started, newest first (provider contract 8). [profileKey]: the kid's ("user:11").
  Future<List<StartedVideo>> getStartedLog(String profileKey) async {
    final rows = await _methodChannel.invokeMethod<List<dynamic>>("getStartedLog", profileKey) ?? [];
    final videos = <StartedVideo>[];
    for (final row in rows) {
      final video = row is Map ? StartedVideo.fromMap(row) : null;
      if (video != null) videos.add(video);
    }
    return videos;
  }

  /// What a parent blocked in the kid's HearthTube: "own" (set in Hearth) and "ha" (from Home Assistant), each with
  /// "videos" and "channels" (id and label) and "words".
  Future<Map<dynamic, dynamic>> getParentBlocks(String profileKey) async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("getParentBlocks", profileKey) ?? {};

  /// Blocks ([on]) or unblocks one thing in the kid's HearthTube, in what is set in Hearth. [kind]: "video",
  /// "channel" or "word"; [id] is the video or channel id, or the word. False when it isn't valid.
  Future<bool> setParentBlock({
    required String profileKey,
    required String kind,
    required String id,
    String? label,
    required bool on,
  }) async =>
      await _methodChannel.invokeMethod<bool>(
          "setParentBlock", {"profileKey": profileKey, "kind": kind, "id": id, "label": label, "on": on}) ??
      false;

  /// What the kid hid or blocked themselves in HearthTube (provider contract 10): "videos" and "channels" (id and
  /// label) and "words", less what a parent is taking back.
  Future<Map<dynamic, dynamic>> getKidOwnBlocks(String profileKey) async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("getKidOwnBlocks", profileKey) ?? {};

  /// Takes back one of the kid's own hides or blocks ([kind]: "video", "channel" or "word"); HearthTube takes it back
  /// the next time it hears from Hearth. False when the kid's list doesn't have it.
  Future<bool> undoKidOwnBlock({required String profileKey, required String kind, required String id}) async =>
      await _methodChannel.invokeMethod<bool>("undoKidOwnBlock", {"profileKey": profileKey, "kind": kind, "id": id}) ??
      false;

  /// A profile's daily YouTube limit in HearthTube, in minutes; 0 for none. [profileKey]: a kids profile's
  /// ("user:11", from [getKidsProfilesState]); without it, the profile on now.
  /// A kid's own screen-time rules ([ScreenTimeRules] JSON, null: none), whether Home Assistant decides instead
  /// (then they aren't used), and the kid's older YouTube limit in minutes (0: none), to start the rules from.
  Future<({String? rules, bool homeAssistant, int youtubeMinutes})> getLocalRules(String profileKey) async {
    final map = await _methodChannel.invokeMapMethod<String, dynamic>("getLocalRules", profileKey) ?? {};
    return (
      rules: map["rules"] as String?,
      homeAssistant: map["homeAssistant"] as bool? ?? false,
      youtubeMinutes: map["youtubeMinutes"] as int? ?? 0,
    );
  }

  /// Sets a kid's own rules (null: none); they take the place of the older YouTube limit, and reach the household.
  Future<void> setLocalRules(String profileKey, String? rules) async =>
      await _methodChannel.invokeMethod("setLocalRules", {"profileKey": profileKey, "rules": rules});

  Future<int> getYouTubeDailyMinutes({String? profileKey}) async =>
      await _methodChannel.invokeMethod<int>("getYouTubeDailyMinutes", profileKey) ?? 0;

  Future<void> setYouTubeDailyMinutes(int minutes, {String? profileKey}) async =>
      await _methodChannel.invokeMethod("setYouTubeDailyMinutes", {"minutes": minutes, "profileKey": profileKey});

  /// Every saved profile PIN (when the parent PIN that guards them is removed).
  Future<void> removeAllProfilePins() async => await _methodChannel.invokeMethod("removeAllProfilePins");

  /// Calls [onOpenSearch] ("voice" or "text") when the remote's mapped search button is pressed.
  static void listenForSearch(void Function(String mode) onOpenSearch) {
    _onOpenSearch = onOpenSearch;
    _listen();
  }

  /// Calls [onProfileChanged] when the accessibility service sees the active Google TV profile change.
  static void listenForProfileChanges(void Function() onProfileChanged) {
    _onProfileChanged = onProfileChanged;
    _listen();
  }

  static void Function(String mode)? _onOpenSearch;
  static void Function()? _onProfileChanged;
  static void Function(String name)? _onProfileSwitching;

  /// [onSwitching] hears of a switch to the named profile as soon as it's picked in Google TV's chooser, before
  /// it's confirmed.
  static void listenForProfileSwitching(void Function(String name) onSwitching, {void Function()? onCancelled}) {
    _onProfileSwitching = onSwitching;
    _onProfileSwitchCancelled = onCancelled;
    _listen();
  }

  static void Function()? _onProfileSwitchCancelled;

  static bool _listening = false;

  /// Installs the handler for the calls the Android side makes into Flutter (once; the listeners above share it).
  static void _listen() {
    if (_listening) return;
    _listening = true;
    _methodChannel.setMethodCallHandler((call) async {
      if (call.method == "openSearch") _onOpenSearch?.call(call.arguments as String? ?? "text");
      if (call.method == "profileChanged") _onProfileChanged?.call();
      if (call.method == "profileSwitching") _onProfileSwitching?.call(call.arguments as String);
      if (call.method == "profileSwitchCancelled") _onProfileSwitchCancelled?.call();
      if (call.method == "openProfilePins") _onOpenProfilePins?.call(call.arguments as String);
      if (call.method == "openNoticePress") _onNoticePress?.call(call.arguments as Map<dynamic, dynamic>);
      if (call.method == "resumeSetup") _onResumeSetup?.call(call.arguments as String? ?? "");
      if (call.method == "homePressed") _onHomePressed?.call();
      if (call.method == "timeUp") _onTimeUp?.call(call.arguments as String?);
      if (call.method == "haStateChanged") haStateVersion.value++;
      return null;
    });
  }

  /// Opens a link in a specific app (a search result's title page). False when the app can't open it.
  Future<bool> openLinkInApp(String packageName, String link) async =>
      await _methodChannel.invokeMethod<bool>("openLinkInApp", {"packageName": packageName, "link": link}) ?? false;

  /// Opens an app's own search for the text. False when the app has no search to open.
  Future<bool> searchInApp(String packageName, String query) async =>
      await _methodChannel.invokeMethod<bool>("searchInApp", {"packageName": packageName, "query": query}) ?? false;

  /// Google TV's page for a title ([link]), or Google TV's search for [query].
  Future<bool> openGoogleTv({String? link, String? query}) async =>
      await _methodChannel.invokeMethod<bool>("openGoogleTv", {"link": link, "query": query}) ?? false;

  Future<void> setProfilePairingAppEnabled(String packageName, bool enabled) async =>
      await _methodChannel.invokeMethod("setProfilePairingAppEnabled", {"packageName": packageName, "enabled": enabled});

  /// The streaming apps Profile Pairing handles: [{packageName, label, installed, seenProfiles, enabled}].
  Future<List<Map<dynamic, dynamic>>> getProfilePairingApps() async =>
      await _methodChannel.invokeListMethod<Map<dynamic, dynamic>>("getProfilePairingApps") ?? [];

  /// Where this TV stands in its household: {joined, lost, removed, enabled, tvId, peers: [{tvId}], lastSyncAt,
  /// lastResult, members: [{tvId, name, self, online, lastSeen}], nearby: [[name, …], …],
  /// join: {state, code, via}}. `members` is the household's TVs (this one first); `removed` says another TV removed
  /// this one; `nearby` is the other households heard on the network, each as its TVs' names (a name may be null).
  /// `join` is this TV's own request ([requestHouseholdJoin]): state none, connecting, waiting (`via` is the TV to
  /// answer on), joined, denied or failed. Another TV's request to join this one is in the notification Bell.
  /// `review` ({ready}) is there while this TV, just joined, holds the household's settings until someone has seen what
  /// they change (ready once they came); `joinBackupAt` is when the copy from before joining was made (0: none).
  Future<Map<dynamic, dynamic>> getHouseholdStatus() async =>
      (await _methodChannel.invokeMapMethod<dynamic, dynamic>("getHouseholdStatus")) ?? {};

  /// Looks for households on the network (for `nearby`) while this TV is in none, until [stopLookingForHouseholds].
  Future<void> lookForHouseholds() async => await _methodChannel.invokeMethod("lookForHouseholds");

  Future<void> stopLookingForHouseholds() async => await _methodChannel.invokeMethod("stopLookingForHouseholds");

  /// Starts a household on this TV; false if it is already in one.
  Future<bool> createHousehold() async => await _methodChannel.invokeMethod<bool>("createHousehold") ?? false;

  /// The one switch: whether this TV syncs with the other TVs of its household.
  Future<void> setHouseholdEnabled(bool on) async => await _methodChannel.invokeMethod("setHouseholdEnabled", on);

  /// Asks a TV of the household heard on the network (the first of `nearby`) to let this one join; someone allows it
  /// in that TV's notification Bell, on an adult's profile. False when none answered or a request is already under way. Follow it in `join`.
  Future<bool> requestHouseholdJoin() async => await _methodChannel.invokeMethod<bool>("requestHouseholdJoin") ?? false;

  /// Stops this TV's request to join.
  Future<void> cancelHouseholdJoin() async => await _methodChannel.invokeMethod("cancelHouseholdJoin");

  /// While this TV, having just joined, holds the household's settings (status `review`): what they'd change in its
  /// pairings and PINs, {profiles: [{key, name, kids, pairings, pins}], tvPins}; null when it holds none.
  Future<Map<dynamic, dynamic>?> getHouseholdJoinPreview() async =>
      await _methodChannel.invokeMapMethod<dynamic, dynamic>("getHouseholdJoinPreview");

  /// Someone saw what joining changes and went on: this TV's pairings and PINs are kept as a copy and the household's
  /// go in. False when the copy couldn't be kept (nothing changed then).
  Future<bool> finishHouseholdJoin() async => await _methodChannel.invokeMethod<bool>("finishHouseholdJoin") ?? false;

  /// Puts back this TV's pairings and PINs from before it joined (status `joinBackupAt` says while there's a copy).
  Future<bool> restoreHouseholdJoinBackup() async =>
      await _methodChannel.invokeMethod<bool>("restoreHouseholdJoinBackup") ?? false;

  /// The household's looks, layouts and wallpapers for this TV's profiles (kids' too) when they changed since [since] (a
  /// version this gave before; 0: all): {version, profiles: {profileKey: {look, layout, wallpapers: {slot: {hash, path}
  /// or null}}}}, only {version} when nothing changed, and null outside a household.
  Future<Map<dynamic, dynamic>?> getHouseholdLooks(int since) async =>
      await _methodChannel.invokeMapMethod<dynamic, dynamic>("getHouseholdLooks", since);

  /// A profile's look or layout ([kind]: "look" or "layout") as this TV has it, for the household; false when it isn't
  /// taken (not in a household, or not a profile whose look the household keeps).
  Future<bool> publishHouseholdLook(String profileKey, String kind, String value) async =>
      await _methodChannel.invokeMethod<bool>(
          "publishHouseholdLook", {"profile": profileKey, "kind": kind, "value": value}) ??
      false;

  /// One of a profile's wallpaper pictures for the household ([jpeg] null: that slot has none now). The picture's
  /// hash ("" for none), or null when it isn't taken.
  Future<String?> publishHouseholdPicture(String profileKey, String slot, Uint8List? jpeg) async =>
      await _methodChannel
          .invokeMethod<String>("publishHouseholdPicture", {"profile": profileKey, "slot": slot, "jpeg": jpeg});

  /// The household's Parent PIN: {state: "live" (with `hash`, the salted hash), "removed" or "none"}; null outside a
  /// household.
  Future<Map<dynamic, dynamic>?> getHouseholdParentPin() async =>
      await _methodChannel.invokeMapMethod<dynamic, dynamic>("getHouseholdParentPin");

  /// The adults' parent PINs from the Hearth integration (HaParentPins.java): {kept: bool, managed: bool}.
  Future<Map<dynamic, dynamic>?> getHaParentPins() async =>
      await _methodChannel.invokeMapMethod<dynamic, dynamic>("getHaParentPins");

  /// Whether [pin] is a Parent PIN, checked on the Java side (Home Assistant's answer when it's reachable).
  Future<bool> verifyParentPin(String pin) async =>
      await _methodChannel.invokeMethod<bool>("verifyParentPin", pin) ?? false;

  /// A Parent PIN of this TV's own was set: the kept Home Assistant ones go.
  Future<void> forgetHaParentPins() async => await _methodChannel.invokeMethod("forgetHaParentPins");

  /// The TV's one count of wrong Parent PINs (ParentPinPolicy): when a pad opens again (ms since the epoch, 0: open),
  /// a wrong PIN (answers the same), a right one.
  Future<int> parentPinLockedUntil() async => await _methodChannel.invokeMethod<int>("parentPinLockedUntil") ?? 0;

  Future<int> parentPinMiss() async => await _methodChannel.invokeMethod<int>("parentPinMiss") ?? 0;

  Future<void> parentPinClear() async => await _methodChannel.invokeMethod("parentPinClear");

  /// A parent let a computer connect for two minutes (AdbPromptGuard): until when (ms since the epoch).
  Future<int> allowAdbComputer() async => await _methodChannel.invokeMethod<int>("allowAdbComputer") ?? 0;

  Future<int> adbComputerAllowedUntil() async =>
      await _methodChannel.invokeMethod<int>("adbComputerAllowedUntil") ?? 0;

  /// A Parent PIN pad here locked out wrong guesses (counted for the integration).
  Future<void> noteParentPinLockout() async => await _methodChannel.invokeMethod("noteParentPinLockout");

  /// This TV's Parent PIN as it keeps it (a hash; null: removed) for the household; false when it isn't taken.
  Future<bool> publishHouseholdParentPin(String? hash) async =>
      await _methodChannel.invokeMethod<bool>("publishHouseholdParentPin", hash) ?? false;

  /// Removes another TV of the household (by its tvId from `members`); false if it couldn't be.
  Future<bool> removeHouseholdTv(String tvId) async =>
      await _methodChannel.invokeMethod<bool>("removeHouseholdTv", tvId) ?? false;

  /// Leaves the household: this TV tells the others it's gone, then forgets its key and the entries.
  Future<void> leaveHousehold() async => await _methodChannel.invokeMethod("leaveHousehold");

  /// Trades entries with the other TVs now.
  Future<void> syncHouseholdNow() async => await _methodChannel.invokeMethod("syncHouseholdNow");

  /// A wallpaper picture of this app as the screen shows it (a JPEG of at most 1920x1080); null when it can't be made.
  Future<Uint8List?> getShareWallpaper(String path) async =>
      await _methodChannel.invokeMethod<Uint8List>("getShareWallpaper", path);

  /// Each known Hearth profile's choice for one app: [{hearthProfile (its key), displayName, kids, mode, chosenProfile,
  /// autoMatch}], where mode is "auto", "profile" or "picker".
  Future<List<Map<dynamic, dynamic>>> getProfilePairingChoices(String packageName) async =>
      await _methodChannel.invokeListMethod<Map<dynamic, dynamic>>("getProfilePairingChoices", packageName) ?? [];

  Future<void> setProfilePairingChoice(String packageName, String hearthProfile, String mode, String? appProfile) async =>
      await _methodChannel.invokeMethod("setProfilePairingChoice", {
        "packageName": packageName,
        "hearthProfile": hearthProfile,
        "mode": mode,
        "appProfile": appProfile,
      });

  /// The setup flow is about to send the owner to Android's screen for a switch ("home_button_fix",
  /// "profile_pairing" or "notification_access"): when that switch's service starts, Hearth comes back to the front
  /// by itself. Null: no longer waiting.
  Future<void> setSetupWaitingFor(String? what) async => await _methodChannel.invokeMethod("setSetupWaitingFor", what);

  /// Calls [onResume] when a switch the setup flow was waiting for came on and brought Hearth back.
  static void listenForSetupResume(void Function(String what) onResume) {
    _onResumeSetup = onResume;
    _listen();
  }

  static void Function(String what)? _onResumeSetup;

  /// Calls [onHome] when the Home button is pressed for Hearth, so whatever is open over the home closes.
  static void listenForHomePressed(void Function() onHome) {
    _onHomePressed = onHome;
    _listen();
  }

  static void Function()? _onHomePressed;

  /// Calls [onTimeUp] when an app picked on Hearth's home was held: its group's time is up today (the group's name),
  /// or a family pause holds every app (null).
  static void listenForTimeUp(void Function(String? group) onTimeUp) {
    _onTimeUp = onTimeUp;
    _listen();
  }

  static void Function(String? group)? _onTimeUp;

  /// Goes up with every new answer from the Hearth integration (a pause, a lock, a request's answer), so what shows
  /// them reads [getHaLockState] again. Heard once anything has listened ([listenForTimeUp] and the others).
  static final ValueNotifier<int> haStateVersion = ValueNotifier(0);

  /// What the Hearth integration last said about the active profile: a pause, the lock on now, the next bedtime,
  /// the latest request for more time, the groups out of time ([HaLockState]). Nothing from it without Home Assistant.
  /// The home shelf's one way to act on Home Assistant: Java re-reads the profile's tier, checks the service against
  /// its domain's whitelist and (for a kid) Hearth's rule, and builds the call itself. "ok", or why not (ShelfGate's
  /// Refusal: TIER, NOT_ALLOWED, BAD_VALUE, NOT_MAPPED, KID_RULE, NO_ANSWER).
  Future<String> shelfCall(String? profileKey, String domain, String service, String entityId, {Object? value}) async {
    try {
      return await _methodChannel.invokeMethod<String>("shelfCall", {
            "profileKey": profileKey,
            "domain": domain,
            "service": service,
            "entityId": entityId,
            "value": value,
          }) ??
          "NO_ANSWER";
    } on PlatformException {
      return "NO_ANSWER";
    } on MissingPluginException {
      return "NO_ANSWER";
    }
  }

  /// For a kid's shelf: whether the profile is in Hearth's people map, and which of [entityIds] Hearth's rule lets
  /// the kid act on now. Fails closed: anything unreadable is not mapped and nothing allowed.
  /// [answered] is false when Hearth didn't answer (asked again later), not "nothing is allowed".
  Future<({bool mapped, bool answered, Set<String> allowed})> shelfKidMay(
      String? profileKey, List<String> entityIds) async {
    try {
      final answer = await _methodChannel.invokeMapMethod<String, dynamic>(
          "shelfKidMay", {"profileKey": profileKey, "entityIds": entityIds});
      final allowed = answer?["allowed"];
      return (
        mapped: answer?["mapped"] == true,
        answered: answer?["answered"] == true,
        allowed: allowed is Map ? {for (final e in allowed.entries) if (e.value == true) e.key as String} : <String>{},
      );
    } on PlatformException {
      return (mapped: false, answered: false, allowed: <String>{});
    } on MissingPluginException {
      return (mapped: false, answered: false, allowed: <String>{});
    }
  }

  /// Whose the person tiles are for [profileKey]: its person entity id, only while Java's tier is ADULT or KID for that
  /// exact key (null otherwise, and on any failure).
  Future<String?> shelfPerson(String? profileKey) async {
    try {
      final person = await _methodChannel.invokeMethod<String>("shelfPerson", {"profileKey": profileKey});
      return person != null && RegExp(r"^person\.[a-z0-9_]+$").hasMatch(person) ? person : null;
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// [profileKey]'s person's own lists from Docket, through Java (which passes on no one else's). [missing]: Docket
  /// isn't installed; [answered] false: it didn't answer.
  Future<({bool missing, bool answered, List<({String entityId, String name})> lists})> shelfLists(
      String? profileKey) async {
    try {
      final answer =
          await _methodChannel.invokeMapMethod<String, dynamic>("shelfLists", {"profileKey": profileKey});
      final lists = answer?["lists"];
      return (
        missing: answer?["missing"] == true,
        answered: answer?["answered"] == true,
        lists: [
          if (lists is List)
            for (final l in lists.whereType<Map>())
              if (l["entity_id"] is String) (entityId: l["entity_id"] as String, name: "${l["name"] ?? l["entity_id"]}")
        ],
      );
    } on PlatformException {
      return (missing: false, answered: false, lists: <({String entityId, String name})>[]);
    } on MissingPluginException {
      return (missing: true, answered: false, lists: <({String entityId, String name})>[]);
    }
  }

  /// The tier Java's gate gives [profileKey] now: "ADULT", "KID" or "UNKNOWN" (also on any failure).
  Future<String> shelfTier(String? profileKey) async {
    try {
      final tier = await _methodChannel.invokeMethod<String>("shelfTier", {"profileKey": profileKey});
      return const {"ADULT", "KID"}.contains(tier) ? tier! : "UNKNOWN";
    } on PlatformException {
      return "UNKNOWN";
    } on MissingPluginException {
      return "UNKNOWN";
    }
  }

  /// The Home Assistant area this TV is in, as Home Assistant said; "" for none.
  Future<String> shelfArea() async {
    try {
      return await _methodChannel.invokeMethod<String>("shelfArea") ?? "";
    } on PlatformException {
      return "";
    } on MissingPluginException {
      return "";
    }
  }

  Future<HaLockState> getHaLockState() async =>
      HaLockState.fromMap(await _methodChannel.invokeMapMethod<dynamic, dynamic>("getHaLockState"));

  /// Of these apps, the ones the active profile can't open now: package -> the group whose time is up, or "" while a
  /// family pause or a lock holds every app. Empty in an adult's profile.
  Future<Map<String, String>> getHeldApps(List<String> packages) async =>
      (await _methodChannel.invokeMapMethod<String, String>("getHeldApps", packages)) ?? const {};

  /// Asks the adults for [minutes] more of [group] (an id; "all" by default) for the active kids profile:
  /// {ok, request?, error?, retryIn?}. Errors: already_open (with the open request), cooldown (retryIn seconds),
  /// no_person, not_paired, too_often, unreachable, failed.
  Future<Map<dynamic, dynamic>> askForMoreTime(int minutes, {String? group}) async =>
      await _methodChannel.invokeMapMethod<dynamic, dynamic>("askForMoreTime", {"minutes": minutes, "group": group}) ??
      {"ok": false, "error": "failed"};

  /// Posts the TV's status now, for a fresh answer from the Hearth integration (a request waiting for its answer).
  Future<void> refreshHaStatus() async => await _methodChannel.invokeMethod("refreshHaStatus");

  /// Whether the TV's debugging switch (Developer options) is on: Hearth's own fixes ([runSetupFixes]) need it.
  Future<bool> isAdbEnabled() async => await _methodChannel.invokeMethod<bool>("isAdbEnabled") ?? false;

  /// What the setup flow's family card needs, read without Hearth's own adb: {googleTv, kidsProfiles (how many
  /// Family Link-supervised profiles Android lists), kidsReady (how many have Hearth, and HearthTube when the owner
  /// has it), netflix}.
  Future<Map<dynamic, dynamic>> getSetupFamilyState() async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("getSetupFamilyState") ?? {};

  /// Whether Developer options are unlocked. Debugging ([isAdbEnabled]) can still be off then: only Wireless
  /// debugging was turned on.
  Future<bool> isDeveloperOptionsOn() async =>
      await _methodChannel.invokeMethod<bool>("isDeveloperOptionsOn") ?? false;

  /// Opens Android's Developer options, where the USB debugging switch is.
  Future<bool> openDeveloperSettings() async =>
      await _methodChannel.invokeMethod<bool>("openDeveloperSettings") ?? false;

  /// Opens Android's About screen, where tapping the build number turns on Developer options (and so debugging).
  Future<bool> openDeviceInfoSettings() async =>
      await _methodChannel.invokeMethod<bool>("openDeviceInfoSettings") ?? false;

  /// The shell commands one of the setup flow's named fixes runs, to show the parent before it does: "restricted_settings",
  /// "home_button_fix", "profile_pairing", "watch_next", "notification_access" or "keyboard". Null for another name,
  /// or when the fix can't be run safely as things are.
  Future<List<String>?> getSetupFixCommands(String fix) async =>
      await _methodChannel.invokeListMethod<String>("getSetupFixCommands", fix);

  /// Parent-confirmed: runs the named fixes through Hearth's own loopback adb, and returns what the TV's shell said.
  /// The first time, the TV asks "Allow debugging?"; until the parent allows it this throws a PlatformException
  /// (code "SELF_ADB"). They only ever change Hearth's own permissions.
  Future<List<String>> runSetupFixes(List<String> fixes) async =>
      await _methodChannel.invokeListMethod<String>("runSetupFixes", fixes) ?? [];

  /// "Keep Google's ad sandbox off" (AdSandbox.java): {"keptOff": bool, "installed": [package], "on": [package]}.
  Future<Map<dynamic, dynamic>> getAdSandbox() async =>
      await _methodChannel.invokeMapMethod<dynamic, dynamic>("getAdSandbox") ?? const {};

  /// The shell commands turning the switch on ([keepOff]) or off would run now, for the parent to see first.
  Future<List<String>> getAdSandboxCommands(bool keepOff) async =>
      await _methodChannel.invokeListMethod<String>("getAdSandboxCommands", keepOff) ?? [];

  /// Runs them over Hearth's own adb and remembers the choice. Throws a PlatformException ("SELF_ADB") when the TV's
  /// debugging doesn't answer or isn't allowed yet.
  Future<List<String>> setAdSandboxKeptOff(bool keepOff) async =>
      await _methodChannel.invokeListMethod<String>("setAdSandboxKeptOff", keepOff) ?? [];

  Future<bool> openTextToSpeechSettings() async =>
      await _methodChannel.invokeMethod<bool>("openTextToSpeechSettings") ?? false;

  /// Google TV's screensaver settings, or the nearest screen this TV has to them. False when none would open.
  Future<bool> openScreensaverSettings() async =>
      await _methodChannel.invokeMethod<bool>("openScreensaverSettings") ?? false;

  /// The TV's network settings (Wi-Fi and Ethernet), or Android's main settings. False when none would open.
  Future<bool> openNetworkSettings() async => await _methodChannel.invokeMethod<bool>("openNetworkSettings") ?? false;

  Future<int> getIdleStandbyMinutes() async => await _methodChannel.invokeMethod<int>("getIdleStandbyMinutes") ?? 0;

  Future<void> setIdleStandbyMinutes(int minutes) async =>
      await _methodChannel.invokeMethod("setIdleStandbyMinutes", minutes);

  Future<String> getButtonMappings() async => await _methodChannel.invokeMethod<String>("getButtonMappings") ?? "{}";

  Future<void> setButtonMappings(String json) async => await _methodChannel.invokeMethod("setButtonMappings", json);

  /// Resolves with the next remote button pressed ({keyCode, name, remappable}).
  Future<Map<dynamic, dynamic>?> captureButton() async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("captureButton");

  Future<void> cancelButtonCapture() async => await _methodChannel.invokeMethod("cancelButtonCapture");

  Future<bool> getHaNotificationsEnabled() async =>
      await _methodChannel.invokeMethod<bool>("getHaNotificationsEnabled") ?? false;

  Future<void> setHaNotificationsEnabled(bool enabled) async =>
      await _methodChannel.invokeMethod("setHaNotificationsEnabled", enabled);

  /// False when Home Button Fix (the accessibility service) isn't running.
  Future<bool> sendHaTestNotification() async =>
      await _methodChannel.invokeMethod<bool>("sendHaTestNotification") ?? false;

  /// {hasToken, dashboard}: the Home Assistant panel's sign-in and dashboard path (the token itself stays native).
  Future<Map<dynamic, dynamic>> getHaPanelConfig() async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("getHaPanelConfig") ?? {};

  /// Null leaves a value unchanged; an empty token removes it.
  Future<void> setHaPanelConfig({String? token, String? dashboard}) async =>
      await _methodChannel.invokeMethod("setHaPanelConfig", {"token": token, "dashboard": dashboard});

  Future<void> openHaPanel() async => await _methodChannel.invokeMethod("openHaPanel");

  /// Closes Home Assistant's web page panel if it's open (a kids profile came on).
  Future<void> closeHaPanel() async => await _methodChannel.invokeMethod("closeHaPanel");

  /// An adult is at the remote: their profile came on (or they entered the parent PIN) and the remote hasn't gone
  /// untouched for five minutes since. False when Hearth can't tell.
  Future<bool> isParentPresent() async {
    try {
      return await _methodChannel.invokeMethod<bool>("isParentPresent") ?? false;
    } catch (e) {
      _failed("isParentPresent", e);
      return false;
    }
  }

  /// Asks the phones of the adults who allow it to approve the Parent PIN prompt now open. Returns how many it asked
  /// (0 when Home Assistant isn't set up or no phone is chosen).
  Future<int> startParentApproval() async {
    try {
      return await _methodChannel.invokeMethod<int>("startParentApproval") ?? 0;
    } catch (e) {
      _failed("startParentApproval", e);
      return 0;
    }
  }

  /// Where that request stands: "none", "pending", "allowed" (said once), "denied" or "expired".
  Future<String> pollParentApproval() async {
    try {
      return await _methodChannel.invokeMethod<String>("pollParentApproval") ?? "none";
    } catch (e) {
      _failed("pollParentApproval", e);
      return "none";
    }
  }

  /// The Parent PIN prompt closed: the request ends and its notification goes from the phones.
  Future<void> cancelParentApproval() async {
    try {
      await _methodChannel.invokeMethod("cancelParentApproval");
    } catch (e) {
      _failed("cancelParentApproval", e);
    }
  }

  /// The parent PIN was just entered in an adult's profile.
  Future<void> parentConfirmed() async {
    try {
      await _methodChannel.invokeMethod("parentConfirmed");
    } catch (e) {
      _failed("parentConfirmed", e);
    }
  }

  /// Home Assistant's address and the panel's token ({url, token}), for asking it which dashboards it has; null when
  /// it isn't set up.
  Future<({String url, String token})?> getHaConnection() async {
    final map = await _methodChannel.invokeMapMethod<String, dynamic>("getHaConnection");
    final url = map?["url"], token = map?["token"];
    return url is String && token is String ? (url: url, token: token) : null;
  }

  /// JSON list of {entity_id, name, domain} a remote button can run; empty without a Home Assistant sign-in.
  Future<String> getHaEntities() async => await _methodChannel.invokeMethod<String>("getHaEntities") ?? "[]";

  /// Starts the phone setup page and returns its one-time link (for the QR code), or null without a network.
  Future<String?> startHaSetup() async => await _methodChannel.invokeMethod<String>("startHaSetup");

  Future<void> stopHaSetup() async => await _methodChannel.invokeMethod("stopHaSetup");

  /// Whether HearthTube may tell Home Assistant what's playing (video title and channel); null when never asked.
  Future<bool?> getHaShareNowPlaying() async => await _methodChannel.invokeMethod<bool>("getHaShareNowPlaying");

  Future<void> setHaShareNowPlaying(bool share) async =>
      await _methodChannel.invokeMethod("setHaShareNowPlaying", share);

  /// "Share Bluetooth with Home Assistant" on this TV: `{on, state, missing}`. `state` is off, running,
  /// needs_permission, bluetooth_off, location_off or stopped.
  Future<Map<dynamic, dynamic>> getBtProxy() async =>
      await _methodChannel.invokeMapMethod<dynamic, dynamic>("getBtProxy") ?? const {};

  /// Turns it on or off here; turning it on asks for Android's permissions first. Answers what it comes to.
  Future<Map<dynamic, dynamic>> setBtProxyOn(bool on) async =>
      await _methodChannel.invokeMapMethod<dynamic, dynamic>("setBtProxyOn", on) ?? const {};

  /// Starts the phone page for the streaming PINs of the profile on now and returns its one-time link (with the key
  /// in its #fragment, for the QR code); null without a network.
  Future<String?> startPinSetup() async => await _methodChannel.invokeMethod<String>("startPinSetup");

  Future<void> stopPinSetup() async => await _methodChannel.invokeMethod("stopPinSetup");

  /// How many PINs the phone saved through the page; -1 before it has.
  Future<int> getPinSetupSaved() async => await _methodChannel.invokeMethod<int>("getPinSetupSaved") ?? -1;

  /// True once a phone has sent the address and token through the setup page.
  Future<bool> getHaSetupReceived() async => await _methodChannel.invokeMethod<bool>("getHaSetupReceived") ?? false;

  /// The Hearth integration for Home Assistant: {paired: bool, url: the address or null}.
  Future<Map<dynamic, dynamic>> getHaIntegration() async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("getHaIntegration") ?? {};

  /// When Hearth last saw Google TV's own Kids daily limit (its time's up screen, not bedtime's); null: never.
  Future<DateTime?> getGoogleTvLimitSeenAt() async {
    final at = await _methodChannel.invokeMethod<int>("getGoogleTvLimitSeenAt");
    return at == null ? null : DateTime.fromMillisecondsSinceEpoch(at);
  }

  /// Asks Home Assistant (at [url]; kept as its address only once paired) to pair this TV: {pairing_id, code, expires_in, nonce} to
  /// show and poll with, or {error: no_address | not_set_up | no_integration | try_later | not_local | unreachable |
  /// failed, nonce}.
  Future<Map<dynamic, dynamic>> startHaPairing(String? url) async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("startHaPairing", {"url": url}) ?? {};

  /// How a pairing stands: pending | paired | denied | ended | unreachable.
  Future<String> pollHaPairing(String url, String pairingId, String nonce) async =>
      await _methodChannel.invokeMethod<String>("pollHaPairing", {"url": url, "pairingId": pairingId, "nonce": nonce}) ??
      "ended";

  Future<void> unpairHaIntegration() async => await _methodChannel.invokeMethod("unpairHaIntegration");

  /// "Stop using Home Assistant?" (HaUnpairAsk.java) answered Unpair, after the Parent PIN: whether it unpaired (not
  /// in a kids profile, nor once nothing is asked any more).
  Future<bool> answerHaUnpairAsk() async => await _methodChannel.invokeMethod<bool>("answerHaUnpairAsk") ?? false;

  Future<String?> getLocalIpAddress() async => await _methodChannel.invokeMethod<String>("getLocalIpAddress");

  /// Device ABIs in preference order (Build.SUPPORTED_ABIS).
  Future<List<String>> getSupportedAbis() async =>
      (await _methodChannel.invokeListMethod<String>("getSupportedAbis")) ?? const [];

  Future<void> playClickSound() async {
    try {
      await _methodChannel.invokeMethod("playClickSound");
    } catch (e) {
      _failed("playClickSound", e);
      // Ignore error in non-Android or test environments
    }
  }

  Future<void> startAmbientMode() async => await _methodChannel.invokeMethod("startAmbientMode");

  StreamSubscription addAppsChangedListener(void Function(Map<String, dynamic>) listener) =>
      _appsEventChannel.receiveBroadcastStream().listen((event) {
        Map<dynamic, dynamic> eventMap = event;
        listener(eventMap.cast<String, dynamic>());
      });

  /// The TV's connection as [getNetworkStatus] gives it, now and whenever it changes.
  Stream<Map<String, dynamic>> networkStatusChanges() => _networkChannel
      .receiveBroadcastStream()
      .map((event) => (event as Map<dynamic, dynamic>).cast<String, dynamic>());

  Future<List<Map<dynamic, dynamic>>> getTvInputs() async {
    try {
      final List<dynamic> inputs = await _methodChannel.invokeMethod("getTvInputs");
      return inputs.cast<Map<dynamic, dynamic>>();
    } catch (e) {
      _failed("getTvInputs", e);
      return [];
    }
  }

  Future<bool> launchTvInput(String inputId) async {
    try {
      final bool success = await _methodChannel.invokeMethod("launchTvInput", inputId);
      return success;
    } catch (e) {
      _failed("launchTvInput", e);
      return false;
    }
  }

  Future<bool> checkNotificationListenerPermission() async =>
      await _methodChannel.invokeMethod("checkNotificationListenerPermission");

  Future<bool> requestNotificationListenerPermission() async {
    final bool? success = await _methodChannel.invokeMethod<bool>("requestNotificationListenerPermission");
    return success ?? false;
  }

  Future<bool> openAppNotificationSettings() async {
    final bool? success = await _methodChannel.invokeMethod<bool>("openAppNotificationSettings");
    return success ?? false;
  }

  Future<bool> checkOverlayPermission() async =>
      await _methodChannel.invokeMethod("checkOverlayPermission");

  Future<bool> requestOverlayPermission() async {
    final bool? success = await _methodChannel.invokeMethod<bool>("requestOverlayPermission");
    return success ?? false;
  }

  /// {enabled, listedButStopped, seenBefore, restricted}: whether Home Button Fix is on, whether Android lists it as
  /// on while it isn't running, whether it has ever been on here, and whether Android may block turning it on
  /// (installed from an APK file, and Hearth hasn't lifted the block itself since: apps can't read the block).
  Future<Map<dynamic, dynamic>> getHomeButtonFixStatus() async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("getHomeButtonFixStatus") ?? {};

  Future<bool> requestAccessibilityPermission() async {
    final bool? success = await _methodChannel.invokeMethod<bool>("requestAccessibilityPermission");
    return success ?? false;
  }

  Future<List<Map<dynamic, dynamic>>> getActiveNotifications() async {
    try {
      final List<dynamic> list = await _methodChannel.invokeMethod("getActiveNotifications");
      return list.cast<Map<dynamic, dynamic>>();
    } catch (e) {
      _failed("getActiveNotifications", e);
      return [];
    }
  }

  StreamSubscription addNotificationsChangedListener(void Function(List<Map<dynamic, dynamic>>) listener) =>
      _notificationsEventChannel.receiveBroadcastStream().listen((event) {
        final List<dynamic> eventList = event;
        listener(eventList.cast<Map<dynamic, dynamic>>());
      });

  Future<bool> dismissNotification(String key) async {
    try {
      final bool success = await _methodChannel.invokeMethod("dismissNotification", {"key": key});
      return success;
    } catch (e) {
      _failed("dismissNotification", e);
      return false;
    }
  }

  /// Sends the notification's tap action, or button [action] (its index); whether it was sent.
  Future<bool> openNotification(String key, {int action = -1}) async {
    try {
      return await _methodChannel.invokeMethod<bool>("openNotification", {"key": key, "action": action}) ?? false;
    } catch (e) {
      _failed("openNotification", e);
      return false;
    }
  }

  Future<bool> dismissAllNotifications() async {
    try {
      final bool success = await _methodChannel.invokeMethod("dismissAllNotifications");
      return success;
    } catch (e) {
      _failed("dismissAllNotifications", e);
      return false;
    }
  }

  Future<List<Map<dynamic, dynamic>>> getWatchNextPrograms() async {
    try {
      final List<dynamic>? list = await _methodChannel.invokeMethod("getWatchNextPrograms");
      return list?.cast<Map<dynamic, dynamic>>() ?? [];
    } catch (e) {
      _failed("getWatchNextPrograms", e);
      return [];
    }
  }

  Future<bool> launchWatchNextProgram(String intentUri) async {
    try {
      final bool success = await _methodChannel.invokeMethod("launchWatchNextProgram", {"intentUri": intentUri});
      return success;
    } catch (e) {
      _failed("launchWatchNextProgram", e);
      return false;
    }
  }

  /// Poster art for a Watch Next entry, downscaled; null when it can't be loaded.
  Future<Uint8List?> getWatchNextPoster(String posterArtUri) async {
    try {
      return await _methodChannel.invokeMethod<Uint8List>("getWatchNextPoster", {"posterArtUri": posterArtUri});
    } catch (e) {
      _failed("getWatchNextPoster", e);
      return null;
    }
  }

  Future<bool> deleteWatchNextProgram(int id) async {
    try {
      final bool? success = await _methodChannel.invokeMethod<bool>("deleteWatchNextProgram", {"id": id});
      return success ?? false;
    } catch (e) {
      _failed("deleteWatchNextProgram", e);
      return false;
    }
  }

  /// Whether Hearth may read the active profile's calendars on the TV: "granted", "denied", or "waiting" (a kids'
  /// profile whose Hearth hasn't reported yet).
  Future<String> getCalendarAccess() async =>
      await _methodChannel.invokeMethod<String>("getCalendarAccess") ?? "denied";

  /// Asks to read the active profile's calendars: Android's permission dialog for an adult; for a kids profile,
  /// Hearth grants it there over its own adb when the TV trusts it already. Whether it may.
  Future<bool> requestCalendarPermission() async =>
      await _methodChannel.invokeMethod<bool>("requestCalendarPermission") ?? false;

  /// The active profile's Google calendars on the TV: [{id, name, color, account, primary}].
  Future<List<dynamic>> getCalendars() async =>
      await _methodChannel.invokeMethod<List<dynamic>>("getCalendars") ?? const [];

  /// The active profile's calendar events between [start] and [end]: [{calendarId, calendarName, color, title,
  /// location, start, end, allDay}], times in milliseconds (an all-day event's are midnights in UTC).
  Future<List<dynamic>> getCalendarEvents(DateTime start, DateTime end) async =>
      await _methodChannel.invokeMethod<List<dynamic>>("getCalendarEvents", {
        "start": start.millisecondsSinceEpoch,
        "end": end.millisecondsSinceEpoch,
      }) ??
      const [];

  Future<bool> checkWatchNextPermission() async {
    try {
      final bool? allowed = await _methodChannel.invokeMethod<bool>("checkWatchNextPermission");
      return allowed ?? false;
    } catch (e) {
      _failed("checkWatchNextPermission", e);
      return false;
    }
  }

  Future<bool> requestWatchNextPermission() async {
    try {
      final bool? allowed = await _methodChannel.invokeMethod<bool>("requestWatchNextPermission");
      return allowed ?? false;
    } catch (e) {
      _failed("requestWatchNextPermission", e);
      return false;
    }
  }

  Future<String?> getLatestWeatherData() async {
    try {
      final String? json = await _methodChannel.invokeMethod("getLatestWeatherData");
      return json;
    } catch (e) {
      _failed("getLatestWeatherData", e);
      return null;
    }
  }

  Future<bool> isBreezyWeatherInstalled() async {
    try {
      final bool? installed = await _methodChannel.invokeMethod<bool>("isBreezyWeatherInstalled");
      return installed ?? false;
    } catch (e) {
      _failed("isBreezyWeatherInstalled", e);
      return false;
    }
  }

  Future<bool> openBreezyWeather() async {
    try {
      final bool? opened = await _methodChannel.invokeMethod<bool>("openBreezyWeather");
      return opened ?? false;
    } catch (e) {
      _failed("openBreezyWeather", e);
      return false;
    }
  }

  StreamSubscription<dynamic> addWeatherChangedListener(void Function(dynamic) onEvent) =>
      _weatherEventChannel.receiveBroadcastStream().listen(onEvent);

  StreamSubscription<dynamic> addWatchNextChangedListener(void Function(dynamic) onEvent) =>
      _watchNextEventChannel.receiveBroadcastStream().listen(onEvent);

  Future<bool> checkInstallPermission() async {
    try {
      final bool? allowed = await _methodChannel.invokeMethod<bool>("checkInstallPermission");
      return allowed ?? false;
    } catch (e) {
      _failed("checkInstallPermission", e);
      return false;
    }
  }

  Future<bool> requestInstallPermission() async {
    try {
      final bool? success = await _methodChannel.invokeMethod<bool>("requestInstallPermission");
      return success ?? false;
    } catch (e) {
      _failed("requestInstallPermission", e);
      return false;
    }
  }

  Future<bool> installApk(String path) async {
    try {
      final bool? success = await _methodChannel.invokeMethod<bool>("installApk", {"path": path});
      return success ?? false;
    } catch (e) {
      _failed("installApk", e);
      return false;
    }
  }

  /// {versionName, versionCode} of an installed app, or null when it isn't installed.
  Future<Map<dynamic, dynamic>?> getPackageVersion(String packageName) async =>
      await _methodChannel.invokeMethod<Map<dynamic, dynamic>>("getPackageVersion", packageName);

  /// The package an APK file installs, or null when it can't be read.
  Future<String?> getApkPackageName(String path) async =>
      await _methodChannel.invokeMethod<String>("getApkPackageName", path);

  /// Hands Hearth's current wallpaper (WallpaperService.providerState) to the provider HearthTube reads.
  Future<void> setWallpaperState(Map<String, Object?> state) async {
    try {
      await _methodChannel.invokeMethod("setWallpaperState", state);
    } catch (e) {
      _failed("setWallpaperState", e);
      // No Android side (tests): nobody to tell
    }
  }
}
