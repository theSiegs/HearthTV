/*
 * FLauncher
 * Copyright (C) 2021  Oscar Rojas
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

package com.thesiegs.hearth;

import android.Manifest;
import android.app.AppOpsManager;
import android.app.Notification;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.SearchManager;
import android.app.role.RoleManager;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.*;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.media.tv.TvContract;
import android.media.tv.TvInputInfo;
import android.media.tv.TvInputManager;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.Process;
import android.os.SystemClock;
import android.os.UserHandle;
import android.provider.Settings;
import android.service.notification.StatusBarNotification;
import android.speech.RecognizerIntent;
import android.util.Log;
import android.view.SoundEffectConstants;

import androidx.annotation.NonNull;
import androidx.annotation.RequiresApi;
import androidx.core.content.FileProvider;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.Serializable;
import java.lang.ref.WeakReference;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Calendar;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.Callable;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.Executor;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    /** Intent extra asking Hearth to open its search: "voice" to start listening right away. */
    static final String EXTRA_OPEN_SEARCH = "hearth_open_search";
    /** Opens Settings on an app's profile PINs (the "Change PIN" button when a saved PIN wasn't taken). */
    static final String EXTRA_OPEN_PROFILE_PINS = "hearth_open_profile_pins";
    /** Opens the Parent PIN pad for a Hearth integration notice's button (the press itself is kept here, not in it). */
    static final String EXTRA_NOTICE_PRESS = "hearth_notice_press";
    private static final String TAG = "HearthMain";
    private static final String METHOD_CHANNEL = "me.efesser.flauncher/method";
    private static final String APPS_EVENT_CHANNEL = "me.efesser.flauncher/event_apps";
    private static final String NOTIFICATIONS_EVENT_CHANNEL = "me.efesser.flauncher/event_notifications";
    private static final String WEATHER_EVENT_CHANNEL = "me.efesser.flauncher/event_weather";
    private static final String WATCH_NEXT_EVENT_CHANNEL = "me.efesser.flauncher/event_watch_next";
    private static final int VOICE_REQUEST = 4242;
    private static final int WATCH_NEXT_PERMISSION_REQUEST = 1002;
    private static final int CALENDAR_PERMISSION_REQUEST = 1003;
    private static final int BT_PROXY_PERMISSION_REQUEST = 1004;
    private MethodChannel.Result mPendingBtProxyResult;

    /**
     * "Share Bluetooth with Home Assistant" turned on or off here. Turning it on asks for what scanning needs (location,
     * Bluetooth scanning, the notification) with Android's own prompts, and answers once they're answered.
     */
    private void setBtProxyOn(boolean on, MethodChannel.Result result) {
        BtProxy.setOnTv(this, on);
        if (!on || BtProxy.missingPermissions(this).isEmpty()) {
            result.success(BtProxy.describe(this));
        } else if (mPendingBtProxyResult != null) {
            result.error("ALREADY_REQUESTING", "A permission request is already in progress", null);
        } else {
            mPendingBtProxyResult = result;
            requestPermissions(BtProxy.requiredPermissions(), BT_PROXY_PERMISSION_REQUEST);
        }
    }
    // Drawn app images are capped at this many pixels a side.
    private static final int MAX_ICON_PX = 512;
    private static final ExecutorService sIoExecutor = Executors.newFixedThreadPool(4);
    // Builds one app list at a time, so overlapping requests are answered in the order they came.
    private static final ExecutorService sAppsLoader = Executors.newSingleThreadExecutor();
    // The app list's PackageManager lookups, in parallel. Separate from sAppsLoader, which waits on them.
    private static final ExecutorService sAppsExecutor = Executors.newFixedThreadPool(4);

    /** The engine's channel, for the notify* calls (some come off the main thread). Set in configureFlutterEngine. */
    private static volatile WeakReference<MethodChannel> sMethodChannel;
    /** Whether Hearth is the screen in front (between onResume and onPause). */
    private static volatile boolean sInFront;

    private MethodChannel mMethodChannel;
    private MethodChannel.Result mPendingPermissionResult;
    private MethodChannel.Result mPendingVoiceResult;
    /** A search request from the remote ("voice" or "text") not yet picked up by Flutter. */
    private String mPendingSearch;
    private String mPendingProfilePins;
    /** A Hearth integration notice's button pressed (Household.openIntegrationPress), for Flutter's Parent PIN pad. */
    private static Map<String, Object> sNoticePress;
    private Map<String, Object> mPendingNoticePress;

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        sIoExecutor.execute(() -> WatchNextPosters.pruneCache(getApplicationContext()));

        BinaryMessenger messenger = flutterEngine.getDartExecutor().getBinaryMessenger();

        // Opened by the remote's search button. Handled before the channel exists: Flutter isn't running yet, so it
        // picks the search up with takePendingSearch rather than hearing openSearch.
        handleSearchIntent(getIntent());
        handleProfilePinsIntent(getIntent());
        handleNoticePressIntent(getIntent());
        mMethodChannel = new MethodChannel(messenger, METHOD_CHANNEL);
        sMethodChannel = new WeakReference<>(mMethodChannel);
        mMethodChannel.setMethodCallHandler(this::onMethodCall);

        new EventChannel(messenger, APPS_EVENT_CHANNEL).setStreamHandler(new LauncherAppsEventStreamHandler(this));
        new EventChannel(messenger, NetworkStatus.CHANNEL).setStreamHandler(new NetworkStatus(this));
        new EventChannel(messenger, NOTIFICATIONS_EVENT_CHANNEL).setStreamHandler(
                new NotificationsEventStreamHandler(this));
        new EventChannel(messenger, WEATHER_EVENT_CHANNEL).setStreamHandler(new WeatherEventStreamHandler(this));
        new EventChannel(messenger, WATCH_NEXT_EVENT_CHANNEL).setStreamHandler(new WatchNextEventStreamHandler(this));
    }

    /** Whose streaming-app PIN a call is about: the Google TV profile it names, else the one on now (PinVault.id). */
    private String pinOwner(MethodCall call) {
        String key = call.argument("profileKey");
        return key != null ? key : LauncherAccessibilityService.getActiveProfileKey(this);
    }

    private Map<String, Object> remotePhones() {
        List<Map<String, Object>> phones = new ArrayList<>();
        for (RemotePhones.Phone phone : new RemotePhones(this).list()) {
            Map<String, Object> one = new HashMap<>();
            one.put("fingerprint", phone.fingerprint);
            one.put("name", phone.name);
            one.put("role", phone.role);
            one.put("profileKey", phone.profileKey);
            one.put("pairedAt", phone.pairedAt);
            one.put("lastUsed", phone.lastUsed);
            phones.add(one);
        }
        // The kids a phone can be bound to
        List<Map<String, Object>> kids = new ArrayList<>();
        for (KidsProfiles.Kid kid : KidsProfiles.list(this)) {
            String key = ProfileUsers.key(kid.serial);
            if (key == null) continue;
            Map<String, Object> one = new HashMap<>();
            one.put("profileKey", key);
            one.put("name", kid.name != null ? kid.name : ProfileUsers.displayName(this, key));
            kids.add(one);
        }
        Map<String, Object> answer = new HashMap<>();
        answer.put("phones", phones);
        answer.put("kids", kids);
        answer.put("canBind", !ProfileUsers.isKids(this));
        return answer;
    }

    private void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        switch (call.method) {
            case "getApplications" -> answerFrom(sAppsLoader, result, this::getApplications);
            case "getApplicationBanner" -> answerFrom(sAppsExecutor, result, () -> appImage(call.arguments(), true));
            case "getApplicationIcon" -> answerFrom(sAppsExecutor, result, () -> appImage(call.arguments(), false));
            case "launchActivityFromAction" -> result.success(launchActivityFromAction(call.arguments()));
            case "launchApp" -> result.success(launchApp(call.arguments()));
            case "openUrl" -> result.success(openUrl(call.arguments()));
            case "openSettings" -> result.success(openSettings());
            // The phones paired with the remote API (Settings > Family > Phones that control this TV)
            case "getRemotePhones" -> result.success(remotePhones());
            case "setRemotePhoneRole" -> {
                // Only from an adult's profile: a kid can't make their own phone an adult's, or bind it at all
                String role = call.argument("role");
                String kidKey = call.argument("profileKey");
                boolean knownKid = false;
                for (KidsProfiles.Kid kid : KidsProfiles.list(this)) {
                    knownKid |= kidKey != null && kidKey.equals(ProfileUsers.key(kid.serial));
                }
                boolean ok = !ProfileUsers.isKids(this) && (!RemoteSession.ROLE_KID.equals(role) || knownKid)
                        && new RemotePhones(this).setRole(call.argument("fingerprint"), role, kidKey);
                result.success(ok);
            }
            case "removeRemotePhone" -> {
                String fingerprint = call.arguments();
                boolean removed = fingerprint != null && new RemotePhones(this).remove(fingerprint);
                if (removed) RemoteApiService.phoneRemoved(fingerprint);
                result.success(removed);
            }
            // When Google TV's own Kids daily limit was last seen (epoch ms), or null: never
            case "getGoogleTvLimitSeenAt" -> {
                long at = ScreenTimeScreen.googleLimitSeenAt(this);
                result.success(at > 0 ? at : null);
            }
            case "openScreensaverSettings" -> result.success(openScreensaverSettings());
            // Google TV's Network & Internet (Wi-Fi, Ethernet, proxy); it has no VPN screen of its own, a VPN is an app
            case "openNetworkSettings" -> result.success(startFirst(
                    new Intent(Settings.ACTION_WIFI_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                    new Intent(Settings.ACTION_WIRELESS_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                    new Intent(Settings.ACTION_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)));
            case "openAppInfo" -> result.success(openAppInfo(call.arguments()));
            case "uninstallApp" -> result.success(uninstallApp(call.arguments()));
            case "isDefaultLauncher" -> result.success(isDefaultLauncher());
            case "checkForGetContentAvailability" -> result.success(checkForGetContentAvailability());
            case "startAmbientMode" -> result.success(startAmbientMode());
            case "getNetworkStatus" -> answerFrom(sAppsExecutor, result, () -> NetworkStatus.read(this));
            case "getDailyDataUsage", "getWeeklyDataUsage", "getMonthlyDataUsage" -> answerDataUsage(call.method, result);
            case "getDataUsageByApp" -> {
                String period = call.arguments();
                answerFrom(sIoExecutor, result, () -> checkUsageStatsPermission()
                        ? DataUsage.byApp(this, DataUsage.periodStart(period, Calendar.getInstance()),
                                System.currentTimeMillis())
                        : null);
            }
            case "checkUsageStatsPermission" -> result.success(checkUsageStatsPermission());
            case "requestUsageStatsPermission" -> {
                requestUsageStatsPermission();
                result.success(null);
            }
            case "openDefaultLauncherSettings" -> result.success(openDefaultLauncherSettings());
            case "openProfileChooser" -> result.success(openProfileChooser());
            case "getSupportedAbis" -> result.success(Arrays.asList(Build.SUPPORTED_ABIS));
            case "isKidsProfile" -> {
                boolean kids = ProfileUsers.isKids(this);
                ProfilePairing.rememberHearthProfile(
                        this, LauncherAccessibilityService.getActiveProfileKey(this), kids);
                result.success(kids);
            }
            // Hearth on the kids profiles (Settings > Profiles > Kids profiles, and the setup flow's kids' step):
            // how each stands, a parent's Fix, and a parent's Remove before uninstalling. The work, and the one-time
            // "Allow debugging?" consent, live in KidsProfiles / ProfileAppAccess / SelfAdb. Off the main thread:
            // adb I/O. getKidsProfilesState's argument: also read whether the copies are kept (only over a key the TV
            // trusts already, so looking never asks "Allow debugging?").
            case "getKidsProfilesState" -> {
                boolean checkProtection = Boolean.TRUE.equals(call.arguments());
                answerFrom(sIoExecutor, result, () -> KidsProfiles.state(this, checkProtection));
            }
            case "fixKidsProfiles" -> {
                Integer onlyUser = call.arguments();
                runSelfAdb(result, () -> KidsProfiles.fix(this, onlyUser));
            }
            case "openHearthTubeSettings" -> result.success(KidsProfiles.openHearthTubeSettings(this, call.arguments()));
            // The parent channel (provider contract 8): a kid's started videos, and what the parent blocked for them
            case "getStartedLog" -> {
                String profile = call.arguments();
                answerFrom(sIoExecutor, result, () -> ParentChannelApi.startedLog(this, profile));
            }
            case "getParentBlocks" -> {
                String profile = call.arguments();
                answerFrom(sIoExecutor, result, () -> ParentChannelApi.parentBlocks(this, profile));
            }
            case "setParentBlock" -> answerFrom(sIoExecutor, result, () -> ParentChannelApi.setBlock(this,
                    call.argument("profileKey"), call.argument("kind"), call.argument("id"), call.argument("label"),
                    Boolean.TRUE.equals(call.argument("on"))));
            // What the kid hid or blocked itself (contract 10), and a parent taking one back
            case "getKidOwnBlocks" -> {
                String profile = call.arguments();
                answerFrom(sIoExecutor, result, () -> ParentChannelApi.kidBlocks(this, profile));
            }
            case "undoKidOwnBlock" -> answerFrom(sIoExecutor, result, () -> ParentChannelApi.undoKidBlock(this,
                    call.argument("profileKey"), call.argument("kind"), call.argument("id")));
            case "removeHearthFromKidsProfiles" -> runSelfAdb(result, () -> KidsProfiles.remove(this));
            case "uninstallHearth" -> result.success(uninstallSelf());
            case "openGoogleTvHome" -> result.success(openGoogleTvHome());
            case "getGoogleTvHome" -> result.success(LauncherAccessibilityService.isGoogleTvHome(this));
            case "setGoogleTvHome" -> {
                boolean on = Boolean.TRUE.equals(call.arguments());
                LauncherAccessibilityService.setGoogleTvHome(this, on);
                // Turned on: show Google TV's home now
                result.success(!on || openGoogleTvHome());
            }
            case "voiceSearch" -> startVoiceSearch(result);
            // The TV's keyboard for Hearth's text fields (Keyboards): on-screen and voice first, a phone only when there
            case "getKeyboardStatus" -> result.success(Keyboards.status(this));
            case "useOnScreenKeyboard" -> result.success(Keyboards.useOnScreen(this));
            case "showKeyboardPicker" -> result.success(Keyboards.showPicker(this));
            case "getAppLastProfiles" -> {
                Map<String, Object> users = new HashMap<>(LauncherAccessibilityService.getAppLastProfiles(this));
                result.success(users);
            }
            case "takePendingNoticePress" -> {
                Map<String, Object> pending = mPendingNoticePress;
                mPendingNoticePress = null;
                result.success(pending);
            }
            // A Hearth integration notice's button: the Parent PIN (or null: the adults' phones) goes to the integration
            case "pressIntegrationNotice" -> {
                String person = call.argument("person");
                String item = call.argument("item");
                Integer index = call.argument("index");
                String pin = call.argument("pin");
                answerFrom(sIoExecutor, result, () -> Household.pressIntegrationNotice(this, person, item,
                        index == null ? -1 : index, pin));
            }
            case "takePendingProfilePins" -> {
                String pending = mPendingProfilePins;
                mPendingProfilePins = null;
                result.success(pending);
            }
            case "profilePinEntrySupported" -> result.success(PinRecipes.supports(this, call.arguments()));
            // A profile PIN is the Google TV profile's that saved it: the one on now, unless Settings names another
            case "getProfilePinStatus" -> result.success(PinVault.status(this, pinOwner(call),
                    call.argument("packageName"), call.argument("appProfile")));
            case "saveProfilePin" -> {
                String pkg = call.argument("packageName");
                String pin = call.argument("pin");
                char[] digits = pin != null ? pin.toCharArray() : new char[0];
                boolean saved = digits.length > 0
                        && PinVault.save(this, pinOwner(call), pkg, call.argument("appProfile"), digits);
                java.util.Arrays.fill(digits, '\0');
                if (saved) {
                    // A new PIN gets a fresh start: entry resumes if it was paused for the app
                    PinVault.setPaused(this, pkg, false);
                    PinVault.resetBreaks(this, pkg);
                }
                result.success(saved);
            }
            // PhoneApproval, for the profile on now: its owner allows a switch into it from their phone
            case "getPhoneApproval" -> {
                String key = LauncherAccessibilityService.getActiveProfileKey(this);
                Map<String, Object> state = new HashMap<>();
                // Home Assistant to ask through: the Hearth integration, or the TV's own address and token
                state.put("haConfigured", PhoneApproval.canAsk(this));
                // Choosing a phone and the test notification need the TV's own token
                state.put("canTest", HaConfig.isConfigured(this));
                state.put("on", PhoneApproval.isOn(this, key));
                state.put("notify", PhoneApproval.notifyService(this, key));
                // With none chosen, the phones Home Assistant has for the profile's person (the Hearth integration)
                state.put("haPhones", PhoneApproval.haPhones(this, key));
                state.put("pin", PinVault.status(this, key, LauncherAccessibilityService.GOOGLE_TV_PACKAGE,
                        GooglePinRecipe.VAULT_NAME));
                result.success(state);
            }
            case "setPhoneApprovalOn" -> {
                PhoneApproval.setOn(this, LauncherAccessibilityService.getActiveProfileKey(this),
                        Boolean.TRUE.equals(call.arguments()));
                result.success(null);
            }
            case "setPhoneApprovalNotify" -> {
                PhoneApproval.setNotifyService(this, LauncherAccessibilityService.getActiveProfileKey(this),
                        call.arguments());
                result.success(null);
            }
            case "getHaNotifyServices" -> answerFrom(sIoExecutor, result, () -> PhoneApproval.notifyServices(this));
            case "testPhoneApproval" -> {
                String key = LauncherAccessibilityService.getActiveProfileKey(this);
                answerFrom(sIoExecutor, result, () -> PhoneApproval.sendTest(this, key));
            }
            case "saveGoogleTvPin" -> {
                String pin = call.arguments();
                char[] digits = pin != null ? pin.toCharArray() : new char[0];
                String owner = LauncherAccessibilityService.getActiveProfileKey(this);
                // A kids profile's way into Google TV is never saved: the PIN is the adults' to type
                result.success(digits.length == 4 && !ProfilePairing.isKids(this, owner) && PinVault.save(this, owner,
                        LauncherAccessibilityService.GOOGLE_TV_PACKAGE, GooglePinRecipe.VAULT_NAME, digits));
                java.util.Arrays.fill(digits, ' ');
            }
            case "removeGoogleTvPin" -> {
                PinVault.remove(this, LauncherAccessibilityService.getActiveProfileKey(this),
                        LauncherAccessibilityService.GOOGLE_TV_PACKAGE, GooglePinRecipe.VAULT_NAME);
                result.success(null);
            }
            // PinSafety: the switch for typing any streaming PIN on this TV, and the log of recent entries
            case "isPinTypingOn" -> result.success(PinSafety.isTypingOn(this));
            case "setPinTypingOn" -> {
                PinSafety.setTypingOn(this, Boolean.TRUE.equals(call.arguments()));
                result.success(null);
            }
            case "getPinEntryLog" -> result.success(PinSafety.entries(this));
            case "removeAllProfilePins" -> {
                PinVault.removeAll(this);
                result.success(null);
            }
            case "lockProfile" -> result.success(ProfileLock.lockNow(this));
            case "getLockOnSleepMinutes" -> result.success(ProfileLock.lockOnSleepMinutes(this));
            case "setLockOnSleepMinutes" -> {
                Integer minutes = call.arguments();
                ProfileLock.setLockOnSleepMinutes(this, minutes != null ? minutes : ProfileLock.OFF);
                result.success(null);
            }
            // The active profile's daily YouTube limit in HearthTube, in minutes (0: none)
            // A profile's daily YouTube limit: the profile on now's, or a kids profile's by its key (the parent
            // sets each kid's from Settings > Profiles > Kids profiles without switching to it)
            // A kid's own screen-time rules (LocalAllowance), set from Settings > Family > Kids profiles > the kid
            case "getLocalRules" -> {
                String key = call.arguments();
                org.json.JSONObject rules = LocalAllowance.rules(this, key);
                Map<String, Object> out = new HashMap<>();
                out.put("rules", rules != null ? rules.toString() : null);
                out.put("homeAssistant", LocalAllowance.homeAssistantDecides(this));
                out.put("youtubeMinutes", Allowance.dailyMinutes(this, key));
                result.success(out);
            }
            case "setLocalRules" -> {
                String key = call.argument("profileKey");
                String json = call.argument("rules");
                org.json.JSONObject rules = null;
                if (json != null) {
                    try {
                        rules = new org.json.JSONObject(json);
                    } catch (org.json.JSONException e) {
                        result.error("bad_rules", e.getMessage(), null);
                        return;
                    }
                }
                if (key != null) {
                    // The rules' YouTube group takes the place of the older YouTube limit
                    Allowance.setDailyMinutes(this, key, 0);
                    if (LocalAllowance.setRules(this, key, rules)) Household.onRulesChanged(this, key);
                    ProfileProvider.notifyChanged(this);
                }
                result.success(null);
            }
            case "getYouTubeDailyMinutes" -> {
                String key = call.arguments();
                result.success(Allowance.dailyMinutes(this,
                        key != null ? key : LauncherAccessibilityService.getActiveProfileKey(this)));
            }
            case "setYouTubeDailyMinutes" -> {
                Integer minutes = call.argument("minutes");
                String key = call.argument("profileKey");
                Allowance.setDailyMinutes(this, key != null ? key : LauncherAccessibilityService.getActiveProfileKey(this),
                        minutes != null ? minutes : 0);
                ProfileProvider.notifyChanged(this);
                result.success(null);
            }
            // Paramount+'s account-wide content PIN (ContentPin): its state, never the PIN; saved once, for every
            // adult's locked profile
            case "getContentPinStatus" -> result.success(ContentPin.PACKAGE.equals(call.argument("packageName"))
                    ? PinVault.status(this, PinVault.SHARED, ContentPin.PACKAGE, ContentPin.VAULT_PROFILE) : null);
            case "saveContentPin" -> {
                String pin = call.argument("pin");
                char[] digits = pin != null ? pin.toCharArray() : new char[0];
                boolean saved = ContentPin.PACKAGE.equals(call.argument("packageName"))
                        && digits.length == ContentPin.LENGTH
                        && PinVault.save(this, PinVault.SHARED, ContentPin.PACKAGE, ContentPin.VAULT_PROFILE, digits);
                java.util.Arrays.fill(digits, ' ');
                if (saved) {
                    PinVault.setPaused(this, ContentPin.PACKAGE, false);
                    PinVault.resetBreaks(this, ContentPin.PACKAGE);
                }
                result.success(saved);
            }
            case "removeContentPin" -> {
                if (ContentPin.PACKAGE.equals(call.argument("packageName"))) {
                    PinVault.remove(this, PinVault.SHARED, ContentPin.PACKAGE, ContentPin.VAULT_PROFILE);
                }
                result.success(null);
            }
            case "removeProfilePin" -> {
                PinVault.remove(this, pinOwner(call), call.argument("packageName"), call.argument("appProfile"));
                result.success(null);
            }
            case "takePendingSearch" -> {
                String pending = mPendingSearch;
                mPendingSearch = null;
                result.success(pending);
            }
            case "openLinkInApp" -> result.success(openLinkInApp(call.argument("packageName"), call.argument("link")));
            case "searchInApp" -> {
                String pkg = call.argument("packageName");
                Intent intent = new Intent(Intent.ACTION_SEARCH).setPackage(pkg)
                        .putExtra(android.app.SearchManager.QUERY, (String) call.argument("query"))
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                Boolean inProfile = ProfileApps.open(this, intent);
                if (inProfile != null) {
                    result.success(inProfile);
                    return;
                }
                boolean ok = intent.resolveActivity(getPackageManager()) != null;
                if (ok) {
                    ProfilePairingService.onAppLaunching(this, pkg);
                    ok = tryStartActivity(intent);
                }
                result.success(ok);
            }
            case "openGoogleTv" -> result.success(openGoogleTv(call.argument("link"), call.argument("query")));
            case "getProfilePairingApps" -> result.success(getProfilePairingApps());
            case "getProfilePairingChoices" -> result.success(getProfilePairingChoices(call.arguments()));
            // A picture of a profile's wallpaper as the screen shows it (at most 1920x1080, a JPEG), for the household
            case "getShareWallpaper" -> answerFrom(sIoExecutor, result, () -> shareWallpaper((String) call.arguments()));
            case "getHouseholdStatus" -> answerFrom(sIoExecutor, result, () -> Household.status(this));
            // Makes this TV's key in the Keystore: off the main thread
            case "createHousehold" -> answerFrom(sIoExecutor, result, () -> Household.create(this));
            case "setHouseholdEnabled" -> {
                Household.setEnabled(this, Boolean.TRUE.equals(call.arguments()));
                result.success(null);
            }
            case "leaveHousehold" -> answerFrom(sIoExecutor, result, () -> {
                Household.leave(this);
                return null;
            });
            case "removeHouseholdTv" -> answerFrom(sIoExecutor, result,
                    () -> Household.removeTv(this, (String) call.arguments()));
            // Joining from this TV: ask a TV of the household heard on the network; a parent answers on a phone or there
            case "requestHouseholdJoin" -> answerFrom(sIoExecutor, result, () -> Household.requestJoin(this));
            case "cancelHouseholdJoin" -> {
                HouseholdJoining.cancel();
                result.success(null);
            }
            // Just joined: what the household's settings change here, going on, and putting this TV's back later
            case "getHouseholdJoinPreview" -> answerFrom(sIoExecutor, result, () -> Household.joinPreview(this));
            case "finishHouseholdJoin" -> answerFrom(sIoExecutor, result, () -> Household.finishJoin(this));
            case "restoreHouseholdJoinBackup" -> answerFrom(sIoExecutor, result,
                    () -> Household.restoreJoinBackup(this));
            // A parent answered, on this TV, another TV's request to join
            // Looks, layouts and wallpapers: the household's for this TV's profiles, and the live profile's for it
            case "getHouseholdLooks" -> answerFrom(sIoExecutor, result, () -> {
                Number since = call.arguments();
                return Household.looks(this, since == null ? 0 : since.longValue());
            });
            case "publishHouseholdLook" -> answerFrom(sIoExecutor, result, () -> Household.publishLook(this,
                    call.argument("profile"), call.argument("kind"), call.argument("value")));
            case "publishHouseholdPicture" -> answerFrom(sIoExecutor, result, () -> Household.publishPicture(this,
                    call.argument("profile"), call.argument("slot"), call.argument("jpeg")));
            // The Parent PIN: the household's, and this TV's for it (HouseholdParentPin decides which way)
            case "getHouseholdParentPin" -> answerFrom(sIoExecutor, result, () -> Household.parentPin(this));
            case "getHaParentPins" -> answerFrom(sIoExecutor, result, () -> {
                java.util.Map<String, Object> pins = new java.util.HashMap<>();
                pins.put("kept", HaParentPins.kept(this));
                pins.put("managed", HaParentPins.managed(this));
                return pins;
            });
            case "verifyParentPin" -> answerFrom(sIoExecutor, result,
                    () -> HaParentPins.verify(this, (String) call.arguments()));
            case "forgetHaParentPins" -> {
                HaParentPins.forget(this);
                result.success(null);
            }
            // The one count of wrong Parent PINs (ParentPinPolicy), for Hearth's own PIN pad: when it opens again
            // (ms since the epoch, 0: open), a wrong PIN, a right one
            // A parent let a computer connect (after the Parent PIN, in Flutter): AdbPromptGuard leaves "Allow
            // debugging?" to them for two minutes; and until when that lasts (ms since the epoch)
            case "allowAdbComputer" -> {
                AdbPromptGuard.allow(this);
                result.success(AdbPromptGuard.allowedUntil(this));
            }
            case "adbComputerAllowedUntil" -> result.success(AdbPromptGuard.allowedUntil(this));
            case "parentPinLockedUntil" -> result.success(
                    pinWaitOnTheClock(ParentPinPolicy.lockedUntil(this, TvClock.now(this))));
            case "parentPinMiss" -> result.success(pinWaitOnTheClock(ParentPinPolicy.miss(this, TvClock.now(this))));
            case "parentPinClear" -> {
                ParentPinPolicy.clear(this);
                result.success(null);
            }
            case "noteParentPinLockout" -> {
                HaParentPins.noteLockout(this);
                result.success(null);
            }
            case "publishHouseholdParentPin" -> answerFrom(sIoExecutor, result,
                    () -> Household.publishParentPin(this, (String) call.arguments()));
            case "lookForHouseholds" -> {
                Household.lookAround(this);
                result.success(null);
            }
            case "stopLookingForHouseholds" -> {
                Household.stopLooking();
                result.success(null);
            }
            case "syncHouseholdNow" -> {
                Household.syncNowAsync(this);
                result.success(null);
            }
            case "setProfilePairingAppEnabled" -> {
                Boolean enabled = call.argument("enabled");
                ProfilePairing.setAppEnabled(this, call.argument("packageName"), enabled == null || enabled);
                result.success(null);
            }
            case "setProfilePairingChoice" -> {
                ProfilePairing.setChoice(this, call.argument("packageName"), call.argument("hearthProfile"),
                        call.argument("mode"), call.argument("appProfile"));
                result.success(null);
            }
            case "getHaNotificationsEnabled" -> result.success(LauncherAccessibilityService.isHaNotificationsEnabled(this));
            case "setHaNotificationsEnabled" -> {
                Boolean enabled = call.arguments();
                LauncherAccessibilityService.setHaNotificationsEnabled(this, enabled != null && enabled);
                result.success(null);
            }
            case "sendHaTestNotification" -> result.success(sendHaTestNotification());
            case "getLocalIpAddress" -> result.success(LocalNet.ipv4Address());
            case "getHaPanelConfig" -> result.success(getHaPanelConfig());
            case "setHaPanelConfig" -> {
                HaPanelActivity.setConfig(this, call.argument("token"), call.argument("dashboard"));
                result.success(null);
            }
            case "getHaEntities" -> answerFrom(HaApi.EXECUTOR, result, () -> HaApi.actionableEntities(this).toString());
            case "startHaSetup" -> result.success(HaSetupServer.start(this));
            // Home Assistant's setup question for HearthTube (ProfileProvider ha_share_now_playing); null: never asked
            case "getHaShareNowPlaying" -> result.success(ProfileProvider.shareNowPlaying(this));
            case "setHaShareNowPlaying" -> {
                ProfileProvider.setShareNowPlaying(this, Boolean.TRUE.equals(call.arguments()));
                result.success(null);
            }
            // The phone page for the streaming PINs of the profile on now (PinSetupServer)
            case "startPinSetup" -> result.success(
                    PinSetupServer.start(this, LauncherAccessibilityService.getActiveProfileKey(this)));
            case "stopPinSetup" -> {
                PinSetupServer.stop();
                result.success(null);
            }
            case "getPinSetupSaved" -> result.success(PinSetupServer.saved());
            case "stopHaSetup" -> {
                HaSetupServer.stop();
                result.success(null);
            }
            case "getHaSetupReceived" -> result.success(HaSetupServer.received());
            case "isParentPresent" -> result.success(ParentPresence.isPresent(SystemClock.elapsedRealtime()));
            // A parent allows what asks for the Parent PIN from their phone (ParentApproval)
            case "startParentApproval" -> result.success(ParentApproval.start(this));
            case "pollParentApproval" -> result.success(ParentApproval.poll());
            case "cancelParentApproval" -> {
                ParentApproval.cancel(this);
                result.success(null);
            }
            case "parentConfirmed" -> {
                ParentPresence.confirmed(SystemClock.elapsedRealtime());
                result.success(null);
            }
            case "shelfCall" -> {
                // The home shelf's only way to act on Home Assistant: ShelfGate decides and builds the call
                String profileKey = call.argument("profileKey");
                String domain = call.argument("domain");
                String service = call.argument("service");
                String entityId = call.argument("entityId");
                Object value = call.argument("value");
                // The press's time: a call still queued 5 s later is dropped, not run late
                long pressedAt = android.os.SystemClock.elapsedRealtime();
                answerFrom(HaApi.EXECUTOR, result, () -> {
                    ShelfGate.Refusal refusal = domain == null || service == null ? ShelfGate.Refusal.NOT_ALLOWED
                            : ShelfGate.call(this, profileKey, pressedAt, domain, service, entityId, value);
                    return refusal == null ? "ok" : refusal.name();
                });
            }
            case "shelfKidMay" -> {
                // Which of a kid shelf's entities Hearth's rule lets the kid act on now: the rest draw read-only
                String profileKey = call.argument("profileKey");
                List<String> ids = call.argument("entityIds");
                answerFrom(HaApi.EXECUTOR, result, () -> {
                    ShelfGate.Asked asked = ShelfGate.kidMay(this, profileKey, ids == null ? new ArrayList<>() : ids);
                    Map<String, Object> answer = new HashMap<>();
                    answer.put("mapped", ShelfGate.mapped(this, profileKey));
                    // False: Hearth didn't answer (asked again later), not "nothing is allowed"
                    answer.put("answered", asked.answered);
                    answer.put("allowed", new HashMap<>(asked.allowed));
                    return answer;
                });
            }
            case "shelfTier" -> {
                // What the shelf draws: ADULT, KID or UNKNOWN (all apps only), as the gate will judge it
                String profileKey = call.argument("profileKey");
                answerFrom(HaApi.EXECUTOR, result, () -> ProfileTier.of(this, profileKey).name());
            }
            case "shelfArea" -> result.success(BtProxy.area(this));
            case "shelfPerson" -> {
                // Whose the person tiles are: this exact profile key's person, only while its tier is ADULT or KID
                String profileKey = call.argument("profileKey");
                answerFrom(HaApi.EXECUTOR, result, () -> ShelfPerson.person(this, profileKey));
            }
            case "shelfLists" -> {
                // The person's own lists from Docket (never another's), read with the panel's token
                String profileKey = call.argument("profileKey");
                answerFrom(HaApi.EXECUTOR, result, () -> ShelfPerson.lists(this, profileKey).toMap());
            }
            case "getHaConnection" -> {
                // For Settings' dashboard picker, which asks Home Assistant for its dashboards with the panel's token
                if (!HaConfig.isConfigured(this)) {
                    result.success(null);
                } else {
                    Map<String, Object> connection = new HashMap<>();
                    connection.put("url", HaConfig.baseUrl(this));
                    connection.put("token", HaConfig.token(this));
                    result.success(connection);
                }
            }
            case "openHaPanel" -> {
                // The panel is for adults: never in a kids profile
                if (!ProfileUsers.isKids(this)) startActivity(new Intent(this, HaPanelActivity.class));
                result.success(null);
            }
            case "closeHaPanel" -> {
                HaPanelActivity.closeIfOpen();
                result.success(null);
            }
            // The Hearth integration for Home Assistant: pairing this TV (see HaIntegration)
            case "getHaIntegration" -> answerFrom(sIoExecutor, result, () -> {
                Map<String, Object> state = new HashMap<>();
                state.put("paired", HaIntegration.isPaired(this));
                state.put("url", HaConfig.baseUrl(this));
                return state;
            });
            // The Hearth integration's say about the active kids profile, for the time's up card: a pause, the lock
            // on now, the next bedtime, the latest request for more time, the groups out of time (HaLocks)
            // The apps on Hearth's home the active profile can't open now: {package: group name, "" for all}
            case "getHeldApps" -> {
                java.util.List<String> packages = call.arguments();
                result.success(Allowance.heldApps(this, packages != null ? packages : java.util.List.of()));
            }
            case "getHaLockState" -> {
                String key = LauncherAccessibilityService.getActiveProfileKey(this);
                long now = TvClock.now(this);
                result.success(HaLocks.forFlutter(HaAllowance.entryFor(this, key, now), HaIntegration.isPaired(this),
                        key != null && ProfileUsers.isKids(this), now));
            }
            // A kid asks the adults for more time (HaIntegration.ask): {ok, request} or {error, request?, retryIn?}
            case "askForMoreTime" -> {
                Integer minutes = call.argument("minutes");
                String group = call.argument("group");
                String key = LauncherAccessibilityService.getActiveProfileKey(this);
                answerFrom(sIoExecutor, result, () -> {
                    org.json.JSONObject asked = HaIntegration.ask(this, key, minutes != null ? minutes : 15, group);
                    Map<String, Object> answer = new HashMap<>();
                    answer.put("ok", asked.optBoolean("ok", false));
                    answer.put("error", asked.optString("error", null));
                    if (asked.has("retry_in")) answer.put("retryIn", asked.optInt("retry_in"));
                    org.json.JSONObject request = asked.optJSONObject("request");
                    if (request != null) answer.put("request", HaLocks.requestForFlutter(request));
                    // The answer shows in the next status answer: post soon
                    if (answer.get("ok") == Boolean.TRUE) runOnUiThread(HaBridgeService::refreshNow);
                    return answer;
                });
            }
            // A fresh status answer from the integration (a request waits for its answer)
            case "refreshHaStatus" -> {
                HaBridgeService.refreshNow();
                result.success(null);
            }
            case "startHaPairing" -> {
                String url = HaConfig.normalizeUrl(call.argument("url"));
                String nonce = HaIntegration.randomToken(32);
                answerFrom(sIoExecutor, result, () -> {
                    Map<String, Object> answer = new HashMap<>();
                    org.json.JSONObject started = HaIntegration.startPairing(this, url, nonce);
                    for (java.util.Iterator<String> keys = started.keys(); keys.hasNext(); ) {
                        String key = keys.next();
                        answer.put(key, started.opt(key));
                    }
                    answer.put("nonce", nonce);
                    return answer;
                });
            }
            case "pollHaPairing" -> answerFrom(sIoExecutor, result,
                    () -> HaIntegration.pollPairing(this, HaConfig.normalizeUrl(call.argument("url")),
                            call.argument("pairingId"), call.argument("nonce")));
            case "unpairHaIntegration" -> answerFrom(sIoExecutor, result, () -> {
                HaIntegration.unpair(this);
                return null;
            });
            // "Stop using Home Assistant?" answered Unpair, after the Parent PIN: refused in a kids profile, or when
            // nothing is asked any more (Hearth answered again)
            case "answerHaUnpairAsk" -> answerFrom(sIoExecutor, result,
                    () -> HaIntegration.answerUnpairAsk(this, true));
            case "getButtonMappings" -> result.success(ButtonMapper.getJson(this));
            case "setButtonMappings" -> setButtonMappings(call.arguments(), result);
            case "captureButton" -> captureButton(result);
            case "cancelButtonCapture" -> {
                LauncherAccessibilityService.cancelCapture();
                result.success(null);
            }
            case "getIdleStandbyMinutes" -> result.success(LauncherAccessibilityService.getIdleStandbyMinutes(this));
            case "setIdleStandbyMinutes" -> {
                Integer minutes = call.arguments();
                LauncherAccessibilityService.setIdleStandbyMinutes(this, minutes != null ? minutes : 0);
                result.success(null);
            }
            case "setWallpaperState" -> {
                HearthWallpaper.save(this, call.arguments());
                result.success(null);
            }
            case "getActiveProfileName" -> result.success(LauncherAccessibilityService.getActiveProfileName(this));
            case "getTvName" -> result.success(ShareDiscovery.deviceName(this));
            case "getBtProxy" -> result.success(BtProxy.describe(this));
            case "setBtProxyOn" -> setBtProxyOn(Boolean.TRUE.equals(call.arguments()), result);
            case "getActiveProfileKey" -> result.success(LauncherAccessibilityService.getActiveProfileKey(this));
            case "isProfileDataReady" -> answerFrom(sAppsExecutor, result, this::isProfileDataReady);
            case "setProfileReady" -> {
                LauncherAccessibilityService.setProfileReady(this, call.arguments());
                result.success(null);
            }
            case "getProfileAvatar" -> answerFrom(sAppsExecutor, result, () -> getProfileAvatar(call.arguments()));
            case "getTvInputs" -> answerFrom(sAppsExecutor, result, this::getTvInputs);
            case "launchTvInput" -> result.success(launchTvInput(call.arguments()));
            case "checkNotificationListenerPermission" -> result.success(checkNotificationListenerPermission());
            case "requestNotificationListenerPermission" -> result.success(requestNotificationListenerPermission());
            case "openAppNotificationSettings" -> result.success(openAppNotificationSettings());
            case "getActiveNotifications" -> result.success(NotificationsEventStreamHandler.activeNotifications());
            case "dismissNotification" -> result.success(dismissNotification(call.argument("key")));
            case "openNotification" -> result.success(NotificationsEventStreamHandler.open(this, call.argument("key"),
                    call.argument("action") == null ? -1 : call.<Integer>argument("action")));
            case "dismissAllNotifications" -> result.success(dismissAllNotifications());
            case "checkOverlayPermission" -> result.success(checkOverlayPermission());
            case "requestOverlayPermission" -> result.success(requestOverlayPermission());
            case "requestAccessibilityPermission" -> result.success(openAccessibilitySettings());
            case "getHomeButtonFixStatus" -> result.success(getHomeButtonFixStatus());
            case "getProfilePairingStatus" -> result.success(getProfilePairingStatus());
            // First-run setup: whether self-adb can work, and the named fixes it may run (SetupFixes), shown to the
            // parent before they run. Off the main thread: adb I/O, and the first time a wait for "Allow debugging?".
            case "isAdbEnabled" -> result.success(SetupFixes.isAdbEnabled(this));
            case "getSetupFamilyState" -> result.success(getSetupFamilyState());
            case "isDeveloperOptionsOn" -> result.success(SetupFixes.isDeveloperOptionsOn(this));
            case "openDeveloperSettings" -> result.success(
                    tryStartActivity(new Intent(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)));
            case "openDeviceInfoSettings" -> result.success(
                    tryStartActivity(new Intent(Settings.ACTION_DEVICE_INFO_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)));
            case "setSetupWaitingFor" -> {
                SetupReturn.setWaitingFor(this, call.arguments());
                result.success(null);
            }
            case "getSetupFixCommands" -> result.success(SetupFixes.commands(this, call.arguments()));
            case "runSetupFixes" -> {
                List<String> fixes = call.arguments();
                sIoExecutor.execute(() -> {
                    try {
                        List<String> log = SetupFixes.run(this, fixes);
                        runOnUiThread(() -> result.success(log));
                    } catch (Exception e) {
                        runOnUiThread(() -> result.error("SELF_ADB", e.getMessage(), null));
                    }
                });
            }
            case "getAdSandbox" -> {
                Map<String, Object> status = new HashMap<>();
                status.put("keptOff", AdSandbox.isKeptOff(this));
                status.put("installed", AdSandbox.installed(this));
                status.put("on", AdSandbox.stillOn(this));
                result.success(status);
            }
            case "getAdSandboxCommands" -> result.success(AdSandbox.commands(this, Boolean.TRUE.equals(call.arguments())));
            case "setAdSandboxKeptOff" -> {
                boolean keepOff = Boolean.TRUE.equals(call.arguments());
                sIoExecutor.execute(() -> {
                    try {
                        List<String> log = AdSandbox.setKeptOff(this, keepOff);
                        runOnUiThread(() -> result.success(log));
                    } catch (Exception e) {
                        runOnUiThread(() -> result.error("SELF_ADB", e.getMessage(), null));
                    }
                });
            }
            case "openTextToSpeechSettings" -> result.success(openTextToSpeechSettings());
            case "checkWatchNextPermission" -> result.success(checkWatchNextPermission());
            case "requestWatchNextPermission" -> requestWatchNextPermission(result);
            case "getWatchNextPrograms" -> answerFrom(sAppsExecutor, result, this::getWatchNextPrograms);
            // The Google calendars synced to the TV, the active profile's only (TvCalendars), for the date and time
            case "getCalendarAccess" -> result.success(TvCalendars.access(this));
            case "requestCalendarPermission" -> requestCalendarPermission(result);
            case "getCalendars" -> answerFrom(sIoExecutor, result, () -> TvCalendars.activeCalendars(this));
            case "getCalendarEvents" -> {
                Number start = call.argument("start");
                Number end = call.argument("end");
                if (start == null || end == null) {
                    result.error("INVALID_ARGUMENT", "start and end are needed", null);
                } else {
                    answerFrom(sIoExecutor, result,
                            () -> TvCalendars.activeEvents(this, start.longValue(), end.longValue()));
                }
            }
            case "getWatchNextPoster" -> {
                String posterArtUri = call.argument("posterArtUri");
                answerFrom(sIoExecutor, result, () -> WatchNextPosters.load(getApplicationContext(), posterArtUri));
            }
            case "deleteWatchNextProgram" -> deleteWatchNextProgram(call.argument("id"), result);
            case "launchWatchNextProgram" -> result.success(launchWatchNextProgram(call.argument("intentUri")));
            case "getLatestWeatherData" -> result.success(WeatherEventStreamHandler.latestWeather(this));
            case "isBreezyWeatherInstalled" -> result.success(isBreezyWeatherInstalled());
            case "openBreezyWeather" -> result.success(openBreezyWeather());
            case "checkInstallPermission" -> result.success(checkInstallPermission());
            case "requestInstallPermission" -> result.success(requestInstallPermission());
            case "installApk" -> result.success(installApk(call.argument("path")));
            case "isInstalledByHearth" -> result.success(CompanionApps.installedByHearth(this, call.arguments()));
            case "getForegroundPackage" -> result.success(LauncherAccessibilityService.foregroundPackage());
            case "isScreenOn" -> {
                android.os.PowerManager power = getSystemService(android.os.PowerManager.class);
                result.success(power == null || power.isInteractive());
            }
            case "isOwnerUser" -> result.success(android.os.Process.myUid() / 100000 == 0);
            case "isKidsUserRunning" -> result.success(ProfileUsers.kidsUserRunning(this));
            case "companionSettingsChanged" -> {
                ProfileProvider.notifyChanged(this);  // updates_hearthtube
                result.success(null);
            }
            case "getPackageVersion" -> result.success(getPackageVersion(call.arguments()));
            // The updater checks a downloaded APK is Hearth itself before installing it
            case "getApkPackageName" -> answerFrom(sIoExecutor, result, () -> {
                PackageInfo info = getPackageManager().getPackageArchiveInfo(call.<String>arguments(), 0);
                return info != null ? info.packageName : null;
            });
            case "playClickSound" -> {
                getWindow().getDecorView().playSoundEffect(SoundEffectConstants.CLICK);
                result.success(null);
            }
            default -> result.notImplemented();
        }
    }

    /** A channel call's answer, worked out off the main thread. */
    private interface Answer {
        Object get();
    }

    /**
     * Works the answer out on the executor and sends it from the main thread, where results must go. Anything that
     * reads a provider, decodes or encodes an image, or calls another process belongs here: Hearth's main thread is
     * also where its accessibility service sees every remote key on the TV, which waits for it.
     *
     * A call must always be answered: one that throws is answered with an error instead of leaving Flutter waiting
     * for good (the exception's class only; its message can quote what was asked).
     */
    private void answerFrom(Executor executor, MethodChannel.Result result, Answer answer) {
        executor.execute(() -> {
            Object value;
            try {
                value = answer.get();
            } catch (Throwable t) {
                String kind = t.getClass().getSimpleName();
                Log.w(TAG, "A channel call failed: " + kind);
                runOnUiThread(() -> result.error("FAILED", kind, null));
                return;
            }
            runOnUiThread(() -> result.success(value));
        });
    }

    /** The data used this period, worked out off the main thread (NetworkStatsManager can take a while). */
    /** When the PIN pad opens again, as the TV's clock shows it (Flutter counts down on that clock); 0: open. */
    private long pinWaitOnTheClock(long until) {
        return until > 0 ? TvClock.toWall(this, until) : 0;
    }

    private void answerDataUsage(String method, MethodChannel.Result result) {
        sIoExecutor.execute(() -> {
            long usage;
            try {
                usage = dataUsageSince(DataUsage.periodStart(DataUsage.periodOfMethod(method), Calendar.getInstance()));
            } catch (RuntimeException e) {
                // Still an answer: Flutter shows the data usage as unavailable
                String kind = e.getClass().getSimpleName();
                Log.w(TAG, "The data usage couldn't be read: " + kind);
                runOnUiThread(() -> result.error("FAILED", kind, null));
                return;
            }
            runOnUiThread(() -> {
                if (usage == -1) {
                    result.error("PERMISSION_DENIED", "Usage stats permission not granted", null);
                } else {
                    result.success(usage);
                }
            });
        });
    }

    /** A search result: the app's own link for the title, opened in that app (Profile Pairing first). */
    private boolean openLinkInApp(String pkg, String link) {
        return openInApp(new Intent(Intent.ACTION_VIEW, Uri.parse(link)).setPackage(pkg)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK), pkg);
    }

    /** Google TV's page for a title (by Knowledge Graph link), or its search for the text. */
    private boolean openGoogleTv(String link, String query) {
        Intent intent = link != null
                ? new Intent(Intent.ACTION_VIEW, Uri.parse(link))
                        .setPackage(LauncherAccessibilityService.GOOGLE_TV_PACKAGE)
                : new Intent("android.search.action.GLOBAL_SEARCH")
                        .putExtra(SearchManager.QUERY, query);
        return tryStartActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
    }

    /** A picture of Hearth's own (a wallpaper file of a profile) as the screen shows it, a JPEG; null when it can't be made. */
    private byte[] shareWallpaper(String path) {
        try {
            File file = new File(path).getCanonicalFile();
            // The path comes from Flutter, but nothing outside the app's own data is read
            if (!file.getPath().startsWith(getDataDir().getCanonicalPath() + File.separator)) return null;
            return AgentWallpaper.encode(file);
        } catch (java.io.IOException e) {
            return null;
        }
    }

    private List<Map<String, Object>> getProfilePairingApps() {
        List<Map<String, Object>> apps = new ArrayList<>();
        for (String pkg : ProfilePairing.APPS) {
            Map<String, Object> app = new HashMap<>();
            app.put("packageName", pkg);
            try {
                ApplicationInfo info = getPackageManager().getApplicationInfo(pkg, 0);
                app.put("label", getPackageManager().getApplicationLabel(info).toString());
                app.put("installed", true);
            } catch (PackageManager.NameNotFoundException e) {
                app.put("label", ProfilePairing.displayName(pkg));
                app.put("installed", false);
            }
            app.put("seenProfiles", ProfilePairing.getSeenNames(this, pkg));
            app.put("enabled", ProfilePairing.isAppEnabled(this, pkg));
            apps.add(app);
        }
        return apps;
    }

    private List<Map<String, Object>> getProfilePairingChoices(String pkg) {
        List<String> seen = ProfilePairing.getSeenNames(this, pkg);
        List<String> hearthProfiles = ProfilePairing.getHearthProfiles(this);
        String active = LauncherAccessibilityService.getActiveProfileKey(this);
        if (active != null && !hearthProfiles.contains(active)) hearthProfiles.add(active);
        List<Map<String, Object>> choices = new ArrayList<>();
        // hearthProfile is the key choices are saved under; displayName is what to show
        for (String hearth : hearthProfiles) {
            // Android's spare user for the next new profile isn't one (ShareData.listable)
            if (!ShareData.listable(hearth, ProfileUsers.getName(this, ProfileUsers.serialOfKey(hearth)))) continue;
            String name = ProfileUsers.displayName(this, hearth);
            Map<String, Object> choice = new HashMap<>();
            choice.put("hearthProfile", hearth);
            choice.put("displayName", name);
            choice.put("kids", ProfilePairing.isKids(this, hearth));
            choice.put("mode", ProfilePairing.getMode(this, pkg, hearth));
            choice.put("chosenProfile", ProfilePairing.getChosenProfile(this, pkg, hearth));
            choice.put("autoMatch", ProfilePairing.bestMatch(name, seen));
            choices.add(choice);
        }
        return choices;
    }

    private boolean sendHaTestNotification() {
        HaNotificationServer.Notification test = new HaNotificationServer.Notification();
        test.title = "Home Assistant";
        test.message = getString(R.string.ha_notification_test_message);
        return LauncherAccessibilityService.showHaNotification(test);
    }

    private Map<String, Object> getHaPanelConfig() {
        Map<String, Object> config = new HashMap<>();
        config.put("hasToken", HaPanelActivity.hasToken(this));
        config.put("dashboard", HaPanelActivity.getDashboard(this));
        return config;
    }

    private void setButtonMappings(Object json, MethodChannel.Result result) {
        try {
            ButtonMapper.setJson(this, (String) json);
            result.success(null);
        } catch (Exception e) {
            result.error("INVALID_ARGUMENT", e.getMessage(), null);
        }
    }

    /** Answers with the next key pressed, once the accessibility service hears it. */
    private void captureButton(MethodChannel.Result result) {
        boolean started = LauncherAccessibilityService.captureNextKey(keyCode -> {
            Map<String, Object> captured = new HashMap<>();
            captured.put("keyCode", keyCode);
            captured.put("name", ButtonMapper.keyName(keyCode));
            captured.put("remappable", ButtonMapper.isRemappable(keyCode));
            result.success(captured);
        });
        if (!started) {
            result.error("SERVICE_OFF", "Home Button Fix (accessibility service) is not running", null);
        }
    }

    /** What only Java knows for a profile change: another profile's agent has reported (or it can't have one). */
    private boolean isProfileDataReady() {
        UserHandle profileUser = ProfileApps.activeProfileUser(this);
        long serial = ProfileUsers.settledSerial(this);
        return profileUser == null || AgentHub.hasReported(serial) || !AgentHub.canHaveAgent(this, profileUser);
    }

    private Map<String, Object> getProfileAvatar(String name) {
        Map<String, Object> avatar = new HashMap<>();
        avatar.put("modified", ProfileAvatars.modified(this, name));
        avatar.put("png", ProfileAvatars.read(this, name));
        return avatar;
    }

    private Map<String, Object> getHomeButtonFixStatus() {
        Map<String, Object> status = new HashMap<>();
        boolean listed = isAccessibilityServiceEnabled();
        status.put("enabled", listed && LauncherAccessibilityService.isRunning());
        status.put("listedButStopped", listed && !LauncherAccessibilityService.isRunning());
        status.put("seenBefore", LauncherAccessibilityService.wasHomeButtonFixSeen(this));
        status.put("restricted", mayHaveRestrictedSettings());
        return status;
    }

    private Map<String, Object> getProfilePairingStatus() {
        Map<String, Object> status = new HashMap<>();
        status.put("enabled", ProfilePairingService.isRunning());
        status.put("voiceDefault", ProfilePairingService.isVoiceDefault(this));
        return status;
    }

    private boolean openTextToSpeechSettings() {
        return tryStartActivity(new Intent("android.settings.TTS_SETTINGS").addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                || openAccessibilitySettings();
    }

    /**
     * Lets Hearth read the active profile's calendars. An adult's (the owner's user): Android's permission dialog,
     * answered once the user has picked. A kids profile: its copy of Hearth can't show a dialog, so the parent's
     * Hearth grants it there over its own adb, only when the TV trusts Hearth's key already (this never brings up
     * "Allow debugging?"); then the agent reads them again. False when it couldn't.
     */
    private void requestCalendarPermission(MethodChannel.Result result) {
        long serial = ProfileUsers.settledSerial(this);
        UserHandle kid = ProfileUsers.otherUser(this, serial);
        if (kid != null) {
            if (!SelfAdb.isTrusted(this) || !SetupFixes.isAdbEnabled(this)) {
                result.success(false);
                return;
            }
            int userId = KidsProfiles.userIdOf(kid);
            answerFrom(sIoExecutor, result, () -> {
                try (SelfAdb shell = SelfAdb.open(this)) {
                    String out = shell.run(ProfileAppAccess.grantCalendarCommand(getPackageName(), userId));
                    if (out != null && !out.trim().isEmpty()) Log.i(TAG, "Calendar grant said: " + out.trim());
                    return AgentHub.refreshCalendars(serial);
                } catch (Exception e) {
                    Log.i(TAG, "Couldn't let Hearth read the calendars in user " + userId + ": " + e);
                    return false;
                }
            });
        } else if (TvCalendars.canRead(this)) {
            result.success(true);
        } else if (mPendingPermissionResult != null) {
            result.error("ALREADY_REQUESTING", "A permission request is already in progress", null);
        } else {
            mPendingPermissionResult = result;
            requestPermissions(new String[]{TvCalendars.READ_CALENDAR}, CALENDAR_PERMISSION_REQUEST);
        }
    }

    /** Answers once the user has picked, in onRequestPermissionsResult, unless it's already granted. */
    private void requestWatchNextPermission(MethodChannel.Result result) {
        if (checkWatchNextPermission()) {
            result.success(true);
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            if (mPendingPermissionResult != null) {
                result.error("ALREADY_REQUESTING", "A permission request is already in progress", null);
            } else {
                mPendingPermissionResult = result;
                requestPermissions(new String[]{"android.permission.READ_TV_LISTINGS"}, WATCH_NEXT_PERMISSION_REQUEST);
            }
        } else {
            result.success(true);
        }
    }

    /**
     * Every launchable app: the TV (leanback) ones, then the others not already listed, plus Settings when neither
     * list has it. The PackageManager lookups run in parallel on sAppsExecutor.
     */
    private List<Map<String, Serializable>> getApplications() {
        List<Map<String, Serializable>> applications = new ArrayList<>();
        try {
            List<Callable<List<ResolveInfo>>> queries = Arrays.asList(
                    () -> queryIntentActivities(false), () -> queryIntentActivities(true));
            List<Future<List<ResolveInfo>>> lists = sAppsExecutor.invokeAll(queries);
            List<ResolveInfo> tvActivitiesInfo = resultOr(lists.get(0), Collections.emptyList());
            List<ResolveInfo> nonTvActivitiesInfo = resultOr(lists.get(1), Collections.emptyList());

            boolean settingsPresent = false;
            boolean kids = ProfileUsers.isKids(this);
            Set<String> tvPackages = new HashSet<>();
            List<Callable<Map<String, Serializable>>> builds = new ArrayList<>();
            for (ResolveInfo tvActivityInfo : tvActivitiesInfo) {
                String packageName = tvActivityInfo.activityInfo.packageName;
                if (ProfileUsers.hiddenInKids(kids, packageName)) continue;
                settingsPresent |= packageName.equals("com.android.tv.settings");
                tvPackages.add(packageName);
                builds.add(() -> buildAppMap(tvActivityInfo.activityInfo, false, null));
            }
            for (ResolveInfo nonTvActivityInfo : nonTvActivitiesInfo) {
                String packageName = nonTvActivityInfo.activityInfo.packageName;
                if (ProfileUsers.hiddenInKids(kids, packageName)) continue;
                settingsPresent |= packageName.equals("com.android.settings");
                if (!tvPackages.contains(packageName)) {
                    builds.add(() -> buildAppMap(nonTvActivityInfo.activityInfo, true, null));
                }
            }
            for (Future<Map<String, Serializable>> app : sAppsExecutor.invokeAll(builds)) {
                Map<String, Serializable> appMap = resultOr(app, null);
                if (appMap != null) applications.add(appMap);
            }

            if (!settingsPresent) {
                ActivityInfo activityInfo = new Intent(Settings.ACTION_SETTINGS)
                        .resolveActivityInfo(getPackageManager(), 0);
                if (activityInfo != null) {
                    applications.add(buildAppMap(activityInfo, false, Settings.ACTION_SETTINGS));
                }
            }
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        return applications;
    }

    /** The finished task's result, or fallback when it threw. */
    private static <T> T resultOr(Future<T> future, T fallback) throws InterruptedException {
        try {
            return future.get();
        } catch (ExecutionException e) {
            Log.w(TAG, "App list lookup failed", e.getCause());
            return fallback;
        }
    }

    public Map<String, Serializable> getApplication(String packageName) {
        Map<String, Serializable> map = new HashMap<>();
        if (packageName.equals(getPackageName()) || ProfileUsers.hiddenInKids(ProfileUsers.isKids(this), packageName)) {
            return map;
        }
        PackageManager packageManager = getPackageManager();
        Intent intent = packageManager.getLeanbackLaunchIntentForPackage(packageName);

        if (intent == null) {
            intent = packageManager.getLaunchIntentForPackage(packageName);
        }

        if (intent != null) {
            ActivityInfo activityInfo = intent.resolveActivityInfo(getPackageManager(), 0);

            if (activityInfo != null) {
                map = buildAppMap(activityInfo, false, null);
            }
        }

        return map;
    }

    /** The app's banner or icon as PNG bytes; empty when it has none or isn't installed. */
    private byte[] appImage(String packageName, boolean banner) {
        PackageManager packageManager = getPackageManager();
        try {
            ApplicationInfo info = packageManager.getApplicationInfo(packageName, 0);
            Drawable drawable = banner ? info.loadBanner(packageManager) : info.loadIcon(packageManager);
            if (drawable != null) {
                return drawableToByteArray(drawable);
            }
        } catch (PackageManager.NameNotFoundException ignored) {
            // Uninstalled since it was listed: no image.
        }
        return new byte[0];
    }

    private List<ResolveInfo> queryIntentActivities(boolean sideloaded) {
        String category;
        if (sideloaded) {
            category = Intent.CATEGORY_LAUNCHER;
        } else {
            category = Intent.CATEGORY_LEANBACK_LAUNCHER;
        }

        // addCategory matches activities with all the given categories, so each category is queried on its own.
        Intent intent = new Intent(Intent.ACTION_MAIN)
                .addCategory(category);

        // Exclude ourselves: launching the launcher from its own grid is a no-op.
        String ownPackage = getPackageName();
        List<ResolveInfo> activities = new ArrayList<>(getPackageManager().queryIntentActivities(intent, 0));
        activities.removeIf(info -> info.activityInfo.packageName.equals(ownPackage));
        return activities;
    }

    private Map<String, Serializable> buildAppMap(ActivityInfo activityInfo, boolean sideloaded, String action) {
        PackageManager packageManager = getPackageManager();

        String applicationName = activityInfo.loadLabel(packageManager).toString(),
                applicationVersionName = "";
        boolean suspended = false;
        try {
            PackageInfo packageInfo = packageManager.getPackageInfo(activityInfo.packageName, 0);
            applicationVersionName = packageInfo.versionName;
            // Google TV suspends apps a kids profile hasn't approved
            suspended = packageInfo.applicationInfo != null
                    && (packageInfo.applicationInfo.flags & ApplicationInfo.FLAG_SUSPENDED) != 0;
        } catch (PackageManager.NameNotFoundException ignored) {
        }

        Map<String, Serializable> appMap = new HashMap<>();
        appMap.put("name", applicationName);
        appMap.put("packageName", activityInfo.packageName);
        appMap.put("version", applicationVersionName);
        appMap.put("sideloaded", sideloaded);
        // Another profile on: its own user's copies count (Google TV blocks the owner's while it's on). Approved =
        // that profile has the app (a kid's parent approved it); suspended = blocked there (screen time) or absent.
        int profileState = ProfileApps.state(this, activityInfo.packageName);
        if (profileState != ProfileApps.OWNER) suspended = profileState != ProfileApps.AVAILABLE;
        appMap.put("suspended", suspended);
        appMap.put("approved", profileState != ProfileApps.ABSENT);

        if (action != null) {
            appMap.put("action", action);
        }
        return appMap;
    }

    private boolean launchActivityFromAction(String action) {
        // Prevent Intent Action Injection by only allowing known actions
        if (Settings.ACTION_SETTINGS.equals(action)) {
            return tryStartActivity(new Intent(action));
        }
        return false;
    }

    private boolean launchApp(String packageName) {
        // Its group's time is up today for this kid (the Hearth integration)
        if (Allowance.holdForTime(this, packageName, true)) return false;
        // Another profile on: its own copy, in its user
        Boolean inProfile = ProfileApps.launch(this, packageName);
        if (inProfile != null) return inProfile;
        PackageManager packageManager = getPackageManager();
        Intent intent = packageManager.getLeanbackLaunchIntentForPackage(packageName);

        if (intent == null) {
            intent = packageManager.getLaunchIntentForPackage(packageName);
        }

        if (intent != null) ProfilePairingService.onAppLaunching(this, packageName);
        return tryStartActivity(intent);
    }

    private boolean openUrl(String url) {
        try {
            Uri uri = Uri.parse(url);
            String scheme = uri.getScheme();
            if (scheme != null && (scheme.equalsIgnoreCase("http") || scheme.equalsIgnoreCase("https"))) {
                Intent intent = new Intent(Intent.ACTION_VIEW, uri);
                return tryStartActivity(intent);
            }
            return false;
        } catch (Exception e) {
            return false;
        }
    }

    private boolean openSettings() {
        return launchActivityFromAction(Settings.ACTION_SETTINGS);
    }

    private boolean openAppInfo(String packageName) {
        Intent intent = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                .setData(Uri.fromParts("package", packageName, null));

        return tryStartActivity(intent);
    }

    private boolean uninstallApp(String packageName) {
        Intent intent = new Intent(Intent.ACTION_DELETE)
                .setData(Uri.fromParts("package", packageName, null));

        return tryStartActivity(intent);
    }

    private boolean checkForGetContentAvailability() {
        List<ResolveInfo> intentActivities = getPackageManager().queryIntentActivities(
                new Intent(Intent.ACTION_GET_CONTENT, null).setTypeAndNormalize("image/*"),
                0);

        return !intentActivities.isEmpty();
    }

    private boolean isDefaultLauncher() {
        // On Google TV the Home intent always resolves to Google TV's own home (higher priority), so check the
        // role the user picked instead: holding it also keeps kids profiles from suspending the launcher.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            RoleManager roleManager = getSystemService(RoleManager.class);
            if (roleManager != null && roleManager.isRoleAvailable(RoleManager.ROLE_HOME)) {
                return roleManager.isRoleHeld(RoleManager.ROLE_HOME);
            }
        }
        Intent intent = new Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME);
        ResolveInfo defaultLauncher = getPackageManager().resolveActivity(intent, 0);

        if (defaultLauncher != null && defaultLauncher.activityInfo != null) {
            return defaultLauncher.activityInfo.packageName.equals(getPackageName());
        }

        return false;
    }

    private boolean startAmbientMode() {
        Intent intent = new Intent(Intent.ACTION_MAIN)
                .setClassName("com.android.systemui", "com.android.systemui.Somnambulator");

        return tryStartActivity(intent);
    }

    private boolean tryStartActivity(Intent intent) {
        boolean success = true;

        try {
            startActivity(intent, shareIdentity());
        } catch (Exception ignored) {
            success = false;
        }

        return success;
    }

    /**
     * Launch options that let the opened app see Hearth (Android 14+): an app that can't see Hearth can't see Hearth
     * voice either, and speaks through Google's voice instead, out loud and past Profile Pairing (Hulu, which
     * declares no TTS queries). Null before Android 14.
     */
    static android.os.Bundle shareIdentity() {
        if (android.os.Build.VERSION.SDK_INT < android.os.Build.VERSION_CODES.UPSIDE_DOWN_CAKE) return null;
        return android.app.ActivityOptions.makeBasic().setShareIdentityEnabled(true).toBundle();
    }

    /** Starts the first of the intents that opens, skipping nulls; false when none does. */
    private boolean startFirst(Intent... intents) {
        for (Intent intent : intents) {
            if (intent != null && tryStartActivity(intent)) return true;
        }
        return false;
    }

    /** The intent, or null (skipped by startFirst) when no activity Hearth can see handles it. */
    private Intent ifResolves(Intent intent) {
        return intent.resolveActivity(getPackageManager()) != null ? intent : null;
    }

    private byte[] drawableToByteArray(Drawable drawable) {
        if (drawable.getIntrinsicWidth() <= 0 || drawable.getIntrinsicHeight() <= 0) {
            return new byte[0];
        }
        try {
            Bitmap bitmap;
            if (drawable instanceof BitmapDrawable bitmapDrawable && bitmapDrawable.getBitmap() != null) {
                bitmap = bitmapDrawable.getBitmap();
            } else {
                bitmap = drawableToBitmap(drawable);
            }
            ByteArrayOutputStream stream = new ByteArrayOutputStream();
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream);
            return stream.toByteArray();
        } catch (Exception e) {
            Log.w(TAG, "Couldn't encode an app image", e);
            return new byte[0];
        }
    }

    /** Draws a drawable with a positive intrinsic size at that size, capped at MAX_ICON_PX a side. */
    private static Bitmap drawableToBitmap(Drawable drawable) {
        int width = Math.min(drawable.getIntrinsicWidth(), MAX_ICON_PX);
        int height = Math.min(drawable.getIntrinsicHeight(), MAX_ICON_PX);
        Bitmap bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888);
        Canvas canvas = new Canvas(bitmap);
        drawable.setBounds(0, 0, width, height);
        drawable.draw(canvas);
        return bitmap;
    }

    /** Bytes sent and received over Wi-Fi and mobile since startTime; -1 without usage access. */
    private long dataUsageSince(long startTime) {
        if (!checkUsageStatsPermission()) {
            return -1;
        }
        return DataUsage.deviceTotal(this, startTime, System.currentTimeMillis());
    }

    private boolean checkUsageStatsPermission() {
        AppOpsManager appOps = (AppOpsManager) getSystemService(Context.APP_OPS_SERVICE);
        int mode;
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            mode = appOps.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS,
                    Process.myUid(), getPackageName());
        } else {
            mode = appOps.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS,
                    Process.myUid(), getPackageName());
        }

        if (mode == AppOpsManager.MODE_ALLOWED) {
            return true;
        }

        if (mode == AppOpsManager.MODE_DEFAULT) {
            // The app op was never set either way, so the permission's own grant decides.
            return checkPermission(Manifest.permission.PACKAGE_USAGE_STATS, Process.myPid(),
                    Process.myUid()) == PackageManager.PERMISSION_GRANTED;
        }

        return false;
    }

    private void requestUsageStatsPermission() {
        Intent intent = new Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS);
        tryStartActivity(intent);
    }

    private boolean openDefaultLauncherSettings() {
        return startFirst(new Intent(Settings.ACTION_HOME_SETTINGS),
                new Intent(Settings.ACTION_MANAGE_DEFAULT_APPS_SETTINGS),
                new Intent(Settings.ACTION_SETTINGS));
    }

    // Google TV's own profile switcher: switching here is what applies kids profile restrictions system-wide.
    // Not a public API, so fall back to the accounts settings page if Google TV changes it.
    private boolean openProfileChooser() {
        return startFirst(LauncherAccessibilityService.profileChooserIntent(), new Intent(Settings.ACTION_SYNC_SETTINGS));
    }

    /** Runs a self-adb job off the main thread and answers with its log, or SELF_ADB when it couldn't run. */
    private void runSelfAdb(MethodChannel.Result result, Callable<List<String>> job) {
        sIoExecutor.execute(() -> {
            try {
                List<String> log = job.call();
                runOnUiThread(() -> result.success(log));
            } catch (Exception e) {
                runOnUiThread(() -> result.error("SELF_ADB", e.getMessage(), null));
            }
        });
    }

    /**
     * Hands control to Google TV's own home for a while so the parent can use the native interface. Hearth's
     * accessibility service stops bouncing back automatically until the Home button is pressed (or a short window
     * passes); see {@link LauncherAccessibilityService#allowGoogleTvTemporarily()}.
     */
    private boolean openGoogleTvHome() {
        final String googleTv = LauncherAccessibilityService.GOOGLE_TV_PACKAGE;
        Intent intent = new Intent(Intent.ACTION_MAIN)
                .addCategory(Intent.CATEGORY_HOME)
                .setPackage(googleTv)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        if (intent.resolveActivity(getPackageManager()) == null) {
            Intent launch = getPackageManager().getLeanbackLaunchIntentForPackage(googleTv);
            if (launch == null) launch = getPackageManager().getLaunchIntentForPackage(googleTv);
            if (launch == null) return false;
            intent = launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        }
        return tryStartActivity(intent);
    }

    /** Opens Android's uninstall screen for Hearth itself. Settings takes Hearth off the kids profiles first. */
    private boolean uninstallSelf() {
        return tryStartActivity(new Intent(Intent.ACTION_DELETE, Uri.parse("package:" + getPackageName()))
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
    }

    private boolean openScreensaverSettings() {
        // Google TV's screensaver settings, then Ambient mode, then the stock dream / display / main settings.
        // The first two get their own task, so a Settings screen left open earlier doesn't come back up instead.
        return startFirst(
                ifResolves(new Intent("dreamx.two.panel.SETTINGS")
                        .setPackage("com.google.android.apps.tv.dreamx")
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TASK)),
                ifResolves(new Intent("com.google.android.tv.settings.ambient")
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TASK)),
                new Intent(Intent.ACTION_MAIN).setClassName("com.android.tv.settings",
                        "com.android.tv.settings.device.display.daydream.DaydreamActivity"),
                new Intent(Settings.ACTION_DREAM_SETTINGS),
                new Intent(Settings.ACTION_DISPLAY_SETTINGS),
                new Intent(Settings.ACTION_SETTINGS));
    }

    private List<Map<String, Object>> getTvInputs() {
        List<Map<String, Object>> result = new ArrayList<>();
        try {
            TvInputManager manager = (TvInputManager) getSystemService(Context.TV_INPUT_SERVICE);
            if (manager != null) {
                List<TvInputInfo> inputs = manager.getTvInputList();
                for (TvInputInfo input : inputs) {
                    if (input.isPassthroughInput()) {
                        Map<String, Object> map = new HashMap<>();
                        map.put("id", input.getId());
                        CharSequence label = input.loadLabel(this);
                        map.put("label", label != null ? label.toString() : input.getId());
                        map.put("type", input.getType());
                        result.add(map);
                    }
                }
            }
        } catch (Exception e) {
            // TIF might not be supported or initialized on emulator
            Log.i(TAG, "The TV inputs couldn't be listed: " + e.getClass().getSimpleName());
        }
        return result;
    }

    private boolean launchTvInput(String inputId) {
        try {
            Uri uri = TvContract.buildChannelUriForPassthroughInput(inputId);
            Intent intent = new Intent(Intent.ACTION_VIEW);
            intent.setData(uri);
            intent.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            return tryStartActivity(intent);
        } catch (Exception e) {
            return false;
        }
    }

    private boolean checkNotificationListenerPermission() {
        if (LauncherNotificationListenerService.getInstance() != null) {
            return true;
        }

        // This build's own listener only: the release and debug builds share a class name but not a package.
        ComponentName listener = new ComponentName(this, LauncherNotificationListenerService.class);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm != null && nm.isNotificationListenerAccessGranted(listener)) {
                return true;
            }
        }

        String flat = Settings.Secure.getString(getContentResolver(), "enabled_notification_listeners");
        if (flat != null) {
            for (String name : flat.split(":")) {
                if (listener.equals(ComponentName.unflattenFromString(name))) {
                    return true;
                }
            }
        }
        return false;
    }

    private boolean requestNotificationListenerPermission() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                Intent detailIntent = new Intent(Settings.ACTION_NOTIFICATION_LISTENER_DETAIL_SETTINGS);
                ComponentName cn = new ComponentName(this, LauncherNotificationListenerService.class);
                detailIntent.putExtra(Settings.EXTRA_NOTIFICATION_LISTENER_COMPONENT_NAME, cn.flattenToString());
                detailIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                if (detailIntent.resolveActivity(getPackageManager()) != null) {
                    startActivity(detailIntent);
                    return true;
                }
            }

            Intent intent = new Intent("android.settings.ACTION_NOTIFICATION_LISTENER_SETTINGS");
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (intent.resolveActivity(getPackageManager()) != null) {
                startActivity(intent);
                return true;
            }
        } catch (Exception e) {
            Log.w(TAG, "Couldn't open the notification access settings", e);
        }
        return false;
    }

    private boolean openAppNotificationSettings() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Intent intent = new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS);
                intent.putExtra(Settings.EXTRA_APP_PACKAGE, getPackageName());
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                if (intent.resolveActivity(getPackageManager()) != null) {
                    startActivity(intent);
                    return true;
                }
            }
            Intent intent = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS);
            intent.setData(Uri.parse("package:" + getPackageName()));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(intent);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    private boolean dismissNotification(String key) {
        LauncherNotificationListenerService service = LauncherNotificationListenerService.getInstance();
        if (HearthBellItems.owns(key)) return HearthBellItems.dismiss(this, key);
        if (service == null || key == null) {
            return false;
        }
        try {
            // Android tells the app through the notification's own delete intent; a TV app may listen on the one it
            // gave Google TV instead
            StatusBarNotification[] active = service.getActiveNotifications();
            if (active != null) {
                for (StatusBarNotification sbn : active) {
                    Notification notification = sbn.getNotification();
                    if (!key.equals(sbn.getKey()) || notification == null) continue;
                    PendingIntent tv = NotificationContent.deleteIntent(notification);
                    if (tv != null && tv != notification.deleteIntent) {
                        try {
                            tv.send();
                        } catch (PendingIntent.CanceledException ignored) {
                        }
                    }
                }
            }
            service.cancelNotification(key);
            return true;
        } catch (Exception e) {
            Log.w(TAG, "Couldn't dismiss a notification", e);
            return false;
        }
    }

    private boolean dismissAllNotifications() {
        // The household's notifications on screen go from every TV (a TV asking to join stays, to be answered)
        HearthBellItems.clearAll(this);
        LauncherNotificationListenerService service = LauncherNotificationListenerService.getInstance();
        if (service == null) {
            return false;
        }
        try {
            service.cancelAllNotifications();
            return true;
        } catch (Exception e) {
            Log.w(TAG, "Couldn't dismiss the notifications", e);
            return false;
        }
    }

    private boolean checkOverlayPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            return Settings.canDrawOverlays(this);
        }
        return true;
    }

    private boolean requestOverlayPermission() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
            return true;
        }
        return startFirst(
                new Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:" + getPackageName()))
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                new Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
    }

    private boolean checkInstallPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            return getPackageManager().canRequestPackageInstalls();
        }
        return true;
    }

    private boolean requestInstallPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            return tryStartActivity(new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:" + getPackageName())).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
        }
        return true;
    }

    /** Installs a downloaded APK: a store-style session first, else the system installer through FileProvider. */
    private boolean installApk(String path) {
        if (path == null) return false;
        try {
            File apkFile = new File(path);
            if (!apkFile.exists()) return false;
            if (SessionInstaller.install(this, apkFile)) return true;

            Uri apkUri = FileProvider.getUriForFile(
                    this, getPackageName() + ".fileprovider", apkFile);

            Intent intent = new Intent(Intent.ACTION_VIEW);
            intent.setDataAndType(apkUri, "application/vnd.android.package-archive");
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK
                    | Intent.FLAG_GRANT_READ_URI_PERMISSION);
            return tryStartActivity(intent);
        } catch (Exception e) {
            Log.w(TAG, "Couldn't install " + path, e);
            return false;
        }
    }

    private List<Map<String, Object>> getWatchNextPrograms() {
        // Another profile on: its user's Continue Watching, as its Hearth agent reported it (Android doesn't let
        // Hearth read another user's list); empty until the agent has reported. Even while that user isn't running
        // (it's starting, or stopping as the TV switches away): the owner's list is never another profile's
        long serial = ProfileUsers.settledSerial(this);
        if (ProfileUsers.otherUser(this, serial) != null) {
            // All of it that profile's own; kept so it goes to the household, with what the other TVs had for it
            return AgentHub.kidsContinueWatching(this, serial);
        }
        // This user's list is all its adults' profiles' (one per account): Hearth's own watch history says whose
        // each entry is, keeps the ones an app dropped for another profile, and adds what was played without one
        return WatchHistory.get(this).continueWatching(this, WatchNextRows.read(this), ProfileUsers.ownerSerial(this),
                System.currentTimeMillis());
    }

    private void deleteWatchNextProgram(Number id, MethodChannel.Result result) {
        if (id == null) {
            result.error("INVALID_ARGUMENT", "Missing id", null);
        } else if (id.longValue() < 0) {
            // One of Hearth's own (kept or played): only Hearth has it
            result.success(WatchHistory.get(this).forget(id.longValue()));
        } else {
            // A kids profile's (its agent's rows): its own copy goes, here and on the household's other TVs
            long serial = ProfileUsers.settledSerial(this);
            if (ProfileUsers.otherUser(this, serial) != null) {
                for (Map<String, Object> row : AgentHub.watchNext(serial)) {
                    if (row.get("id") instanceof Number && ((Number) row.get("id")).longValue() == id.longValue()) {
                        WatchHistory.get(this).forgetListedFor(ProfileUsers.profileKey(this, serial),
                                (String) row.get("packageName"), row);
                    }
                }
            }
            // Hearth's copy goes too, or it would come back as kept
            for (Map<String, Object> row : WatchNextRows.read(this)) {
                if (row.get("id") instanceof Number && ((Number) row.get("id")).longValue() == id.longValue()) {
                    WatchHistory.get(this).forgetListed((String) row.get("packageName"), row);
                }
            }
            result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && deleteWatchNextProgramApi26(id.longValue()));
        }
    }

    @RequiresApi(Build.VERSION_CODES.O)
    private boolean deleteWatchNextProgramApi26(long id) {
        try {
            Uri uri = TvContract.buildWatchNextProgramUri(id);
            int rowsDeleted = getContentResolver().delete(uri, null, null);
            return rowsDeleted > 0;
        } catch (Exception e) {
            Log.w(TAG, "Couldn't delete Watch Next program " + id, e);
            return false;
        }
    }

    private boolean launchWatchNextProgram(String intentUri) {
        if (intentUri == null || intentUri.isEmpty()) {
            return false;
        }
        try {
            Intent intent = Intent.parseUri(intentUri, Intent.URI_INTENT_SCHEME);
            intent.setSelector(null);
            // As AgentActivity.checked: no flags that would hand out Hearth's files, and never one of Hearth's screens
            intent.setFlags(AgentActivity.withoutGrants(intent.getFlags()) | Intent.FLAG_ACTIVITY_NEW_TASK);
            Set<String> household = WatchHistory.get(this).householdPackagesOf(intentUri);
            String explicit = intent.getComponent() != null ? intent.getComponent().getPackageName()
                    : intent.getPackage();
            if (!household.isEmpty()) {
                // A card from another TV opens in its own app: the link may only resolve there
                if (explicit != null && !household.contains(explicit)) return refuseProgram(intentUri);
                if (explicit == null && household.size() == 1) intent.setPackage(household.iterator().next());
            }
            if (explicit != null && !AgentActivity.isOtherApp(getPackageName(), explicit)) {
                return refuseProgram(intentUri);
            }
            ResolveInfo resolved = getPackageManager().resolveActivity(intent, 0);
            ActivityInfo activity = resolved != null ? resolved.activityInfo : null;
            // Not here (only in another profile's user): that profile's agent checks it the same way
            if (activity != null && !AgentActivity.mayOpenProgram(getPackageName(), activity.packageName,
                    activity.exported, household)) {
                return refuseProgram(intentUri);
            }
            boolean opened = openInApp(new Intent(intent), packageOf(intent));
            if (opened) {
                mProgramRetry = intent;
                mProgramRetryAt = SystemClock.elapsedRealtime();
            }
            return opened;
        } catch (Exception e) {
            Log.w(TAG, "Couldn't open Watch Next program " + intentUri, e);
        }
        return false;
    }

    private boolean refuseProgram(String intentUri) {
        Log.w(TAG, "Won't open Watch Next program " + intentUri + ": not another app's screen, or not its card's app");
        return false;
    }

    /** Tells Flutter the active profile changed (it also re-reads it whenever Hearth comes back). */
    /** The Home button, pressed for Hearth: Flutter closes whatever is open over the home (Settings, a panel). */
    static void notifyHomePressed() {
        MethodChannel channel = sMethodChannel != null ? sMethodChannel.get() : null;
        if (channel == null) return;
        new Handler(Looper.getMainLooper()).post(() -> channel.invokeMethod("homePressed", null));
    }

    /**
     * Tells Flutter an app was held because its group's time is up ([group]; null: a family pause holds every app),
     * so the time's up card shows. False when Flutter isn't there to hear it (the caller shows a toast instead).
     */
    static boolean notifyTimeUp(String group) {
        MethodChannel channel = sMethodChannel != null ? sMethodChannel.get() : null;
        if (channel == null) return false;
        new Handler(Looper.getMainLooper()).post(() -> channel.invokeMethod("timeUp", group));
        return true;
    }

    /** Tells Flutter a new answer from the Hearth integration came (a pause, a lock, a request's answer). */
    static void notifyHaStateChanged() {
        MethodChannel channel = sMethodChannel != null ? sMethodChannel.get() : null;
        if (channel == null) return;
        new Handler(Looper.getMainLooper()).post(() -> channel.invokeMethod("haStateChanged", null));
    }

    static void notifyProfileChanged() {
        MethodChannel channel = sMethodChannel != null ? sMethodChannel.get() : null;
        if (channel == null) return;
        new Handler(Looper.getMainLooper()).post(() -> channel.invokeMethod("profileChanged", null));
    }

    /**
     * Tells Flutter a switch to the named profile is under way (picked in Google TV's chooser): its welcome card
     * shows now, seconds before the profile user settles and the switch is confirmed.
     */
    static void notifyProfileSwitching(String name) {
        MethodChannel channel = sMethodChannel != null ? sMethodChannel.get() : null;
        if (channel == null || name == null) return;
        new Handler(Looper.getMainLooper()).post(() -> channel.invokeMethod("profileSwitching", name));
    }

    /** Tells Flutter the profile picked in Google TV's chooser isn't coming (Back out of a PIN prompt, say). */
    static void notifyProfileSwitchCancelled() {
        // No switch under way any more (ProfileTier), whether or not Flutter is there to hear it
        ProfileTier.switchEnded();
        MethodChannel channel = sMethodChannel != null ? sMethodChannel.get() : null;
        if (channel == null) return;
        new Handler(Looper.getMainLooper()).post(() -> channel.invokeMethod("profileSwitchCancelled", null));
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        RemoteApiService.sync(this);
        HaBridgeService.sync(this);
        BtProxy.sync(this);
        // In another Google TV profile's user Hearth is that profile's agent, not a home screen: the first time
        // it's started there it hides this screen from that profile's home and keeps a quiet connection instead.
        if (AgentService.isAgent(this)) {
            AgentService.rememberKey(this, getIntent().getSourceBounds());
            AgentService.hideFromHome(this);
            AgentService.start(this);
            finish();
        }
    }

    static boolean isInFront() {
        return sInFront;
    }

    /**
     * A Continue Watching program just opened, for one more try: an app that's already running can take the link in
     * a splash screen and hand it to its old screen without bringing that to the front (Paramount+ did, 2026-10-10:
     * back on Hearth two seconds later; the second press worked). Back on Hearth that soon with no button pressed
     * since (a person backing out presses Back), Hearth opens it again.
     */
    private Intent mProgramRetry;
    private long mProgramRetryAt;
    private static final long PROGRAM_BOUNCE_MS = 5_000;

    private void retryBouncedProgram() {
        Intent retry = mProgramRetry;
        long at = mProgramRetryAt;
        mProgramRetry = null;
        if (retry == null || SystemClock.elapsedRealtime() - at > PROGRAM_BOUNCE_MS) return;
        if (ParentPresence.lastKeyAt() > at) return;
        Log.i(TAG, "Back from " + packageOf(retry) + " right away: opening the program again");
        openInApp(retry, packageOf(retry));
    }

    @Override
    protected void onResume() {
        super.onResume();
        sInFront = true;
        retryBouncedProgram();
        // Another profile on: make sure its agent runs (starting it needs Hearth's window visible). Not at once: right
        // after a switch the agent connects by itself within seconds, and its screen would pop up over Hearth
        mHandler.removeCallbacks(mEnsureAgent);
        mHandler.postDelayed(mEnsureAgent, ENSURE_AGENT_DELAY_MS);
        // The Home Assistant panel's dashboard loads in the background once the home is drawn, so the panel opens at
        // once (or goes, if the panel was switched off)
        mHandler.removeCallbacks(mPreloadHaPanel);
        mHandler.postDelayed(mPreloadHaPanel, HA_PANEL_PRELOAD_DELAY_MS);
        // Bluetooth for Home Assistant: started (or started again with the location type Android allows only while
        // Hearth is in front) when it's on
        mHandler.removeCallbacks(mSyncBtProxy);
        mHandler.postDelayed(mSyncBtProxy, BT_PROXY_SYNC_DELAY_MS);
    }

    private static final long BT_PROXY_SYNC_DELAY_MS = 2_000;
    private final Runnable mSyncBtProxy = () -> {
        if (sInFront) BtProxy.sync(this);
    };

    private static final long HA_PANEL_PRELOAD_DELAY_MS = 3_000;
    private final Handler mHandler = new Handler(Looper.getMainLooper());
    private final Runnable mPreloadHaPanel = () -> HaPanelPage.preload(this);
    private static final long ENSURE_AGENT_DELAY_MS = 8_000;
    private final Runnable mEnsureAgent = () -> {
        if (!sInFront) return;
        UserHandle profileUser = ProfileApps.activeProfileUser(this);
        if (profileUser != null) AgentHub.ensureAgent(this, ProfileUsers.settledSerial(this), profileUser);
    };

    @Override
    public void onTrimMemory(int level) {
        super.onTrimMemory(level);
        HaPanelPage.onTrimMemory(level);
    }

    @Override
    protected void onPause() {
        sInFront = false;
        super.onPause();
    }

    /** Listens with the TV's speech recognizer (Google's on Google TV) and resolves with what was said, or null. */
    private void startVoiceSearch(MethodChannel.Result result) {
        if (mPendingVoiceResult != null) mPendingVoiceResult.success(null);
        Intent intent = new Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
                .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                        RecognizerIntent.LANGUAGE_MODEL_WEB_SEARCH)
                .putExtra(RecognizerIntent.EXTRA_PROMPT, getString(R.string.search_voice_prompt))
                .putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1);
        // Google TV has two answers to this (its own voice input and Google's speech engine), so Android would show
        // an "Open with" chooser instead of listening: ask Google TV's voice input directly when it's there
        Intent tvVoice = new Intent(intent).setPackage("com.google.android.katniss");
        if (tvVoice.resolveActivity(getPackageManager()) != null) intent = tvVoice;
        try {
            mPendingVoiceResult = result;
            startActivityForResult(intent, VOICE_REQUEST);
        } catch (Exception e) {
            mPendingVoiceResult = null;
            result.success(null);
        }
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        if (requestCode == VOICE_REQUEST) {
            MethodChannel.Result pending = mPendingVoiceResult;
            mPendingVoiceResult = null;
            String text = null;
            if (resultCode == RESULT_OK && data != null) {
                List<String> said = data.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS);
                if (said != null && !said.isEmpty()) text = said.get(0);
            }
            if (pending != null) pending.success(text);
            return;
        }
        super.onActivityResult(requestCode, resultCode, data);
    }

    @Override
    protected void onNewIntent(@NonNull Intent intent) {
        super.onNewIntent(intent);
        handleSearchIntent(intent);
        handleProfilePinsIntent(intent);
        handleNoticePressIntent(intent);
        handleResumeSetupIntent(intent);
    }

    /**
     * A switch the setup flow sent the owner for came on, and its service brought Hearth back: Flutter makes sure the
     * flow is showing (it checks the switch again as Hearth comes to the front). On a cold start the flow's own
     * resume point does the same.
     */
    private void handleResumeSetupIntent(Intent intent) {
        String what = intent != null ? intent.getStringExtra(SetupReturn.EXTRA_RESUME_SETUP) : null;
        if (what == null) return;
        intent.removeExtra(SetupReturn.EXTRA_RESUME_SETUP);
        if (mMethodChannel != null) mMethodChannel.invokeMethod("resumeSetup", what);
    }

    /** Profile Pairing's "Change PIN": Flutter opens Settings on the app's page (now, or with takePendingProfilePins). */
    private void handleProfilePinsIntent(Intent intent) {
        String pkg = intent != null ? intent.getStringExtra(EXTRA_OPEN_PROFILE_PINS) : null;
        if (pkg == null) return;
        intent.removeExtra(EXTRA_OPEN_PROFILE_PINS);
        mPendingProfilePins = pkg;
        if (mMethodChannel != null) mMethodChannel.invokeMethod("openProfilePins", pkg);
    }

    /**
     * A Hearth integration notice's button was pressed (in the Bell or its pop-up): Hearth comes to the front and Flutter
     * opens the Parent PIN pad for it ({@code press}: person, item, index, title, button, phone).
     */
    static void openNoticePress(Context context, Map<String, Object> press) {
        synchronized (MainActivity.class) {
            sNoticePress = press;
        }
        Intent open = new Intent(context, MainActivity.class)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP)
                .putExtra(EXTRA_NOTICE_PRESS, true);
        try {
            context.startActivity(open);
        } catch (Exception e) {
            Log.w(TAG, "Couldn't open Hearth for a notice's button", e);
        }
    }

    /** Flutter opens the Parent PIN pad for the notice's button (now, or with takePendingNoticePress). */
    private void handleNoticePressIntent(Intent intent) {
        if (intent == null || !intent.getBooleanExtra(EXTRA_NOTICE_PRESS, false)) return;
        intent.removeExtra(EXTRA_NOTICE_PRESS);
        Map<String, Object> press;
        synchronized (MainActivity.class) {
            press = sNoticePress;
            sNoticePress = null;
        }
        if (press == null) return;
        mPendingNoticePress = press;
        if (mMethodChannel != null) mMethodChannel.invokeMethod("openNoticePress", press);
    }

    /**
     * The remote's search/mic button (mapped in Remote buttons) opens Hearth's search: Flutter hears openSearch, or
     * picks it up with takePendingSearch when it starts.
     */
    private void handleSearchIntent(Intent intent) {
        String mode = intent != null ? intent.getStringExtra(EXTRA_OPEN_SEARCH) : null;
        if (mode == null) return;
        intent.removeExtra(EXTRA_OPEN_SEARCH);
        mPendingSearch = mode;
        if (mMethodChannel != null) mMethodChannel.invokeMethod("openSearch", mode);
    }

    /**
     * Opens the intent in its app: with another profile on, in that profile's copy of the app, in its user;
     * otherwise here, once something handles it, telling Profile Pairing first.
     */
    private boolean openInApp(Intent intent, String pkg) {
        if (Allowance.holdForTime(this, pkg != null ? pkg : packageOf(intent), true)) return false;
        Boolean inProfile = ProfileApps.open(this, intent);
        if (inProfile != null) return inProfile;
        if (intent.resolveActivity(getPackageManager()) == null) return false;
        ProfilePairingService.onAppLaunching(this, pkg);
        return tryStartActivity(intent);
    }

    /** The app an intent opens, for Profile Pairing. */
    private String packageOf(Intent intent) {
        if (intent.getPackage() != null) return intent.getPackage();
        if (intent.getComponent() != null) return intent.getComponent().getPackageName();
        ResolveInfo info = getPackageManager().resolveActivity(intent, 0);
        return info != null && info.activityInfo != null ? info.activityInfo.packageName : null;
    }

    private boolean isAccessibilityServiceEnabled() {
        String service = getPackageName() + "/" + LauncherAccessibilityService.class.getName();
        int accessibilityEnabled = 0;
        try {
            accessibilityEnabled = Settings.Secure.getInt(
                getContentResolver(),
                Settings.Secure.ACCESSIBILITY_ENABLED
            );
        } catch (Settings.SettingNotFoundException e) {
            Log.w(TAG, "No accessibility setting", e);
        }

        if (accessibilityEnabled == 1) {
            String settingValue = Settings.Secure.getString(
                getContentResolver(),
                Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
            );
            if (settingValue != null) {
                String[] services = settingValue.split(":");
                for (String s : services) {
                    if (s.equalsIgnoreCase(service)) {
                        return true;
                    }
                }
            }
        }
        return false;
    }

    /** Android 13+ blocks accessibility for apps installed from a file: the app-op, or a guess where it can't be read. */
    private boolean mayHaveRestrictedSettings() {
        return SetupFixes.mayHaveRestrictedSettings(this);
    }

    private boolean openAccessibilitySettings() {
        return startFirst(new Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                new Intent(Settings.ACTION_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
    }

    private boolean checkWatchNextPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            return checkSelfPermission("com.android.providers.tv.permission.READ_WRITE_WATCH_NEXT_PROGRAMS") == PackageManager.PERMISSION_GRANTED
                || checkSelfPermission("android.permission.READ_TV_LISTINGS") == PackageManager.PERMISSION_GRANTED;
        }
        return true;
    }

    /** {versionName, versionCode} of an installed app, or null when it isn't installed. */
    @SuppressWarnings("deprecation")
    /**
     * What the setup flow's family card needs to know, read without self-adb: whether this is Google TV (profiles,
     * Profile Pairing), how many Family Link-supervised kids profiles Android lists and how many have all Hearth
     * puts there, and whether Netflix is installed (its profile screen needs Hearth voice).
     */
    private Map<String, Object> getSetupFamilyState() {
        Map<String, Object> state = new HashMap<>();
        state.put("googleTv", getPackageVersion(LauncherAccessibilityService.GOOGLE_TV_PACKAGE) != null);
        // Installed there: Hearth's own adb isn't needed to see that, only to change it
        List<KidsProfiles.Kid> kids = KidsProfiles.list(this);
        state.put("kidsProfiles", kids.size());
        state.put("kidsReady", KidsProfiles.countReady(this, kids));
        state.put("netflix", getPackageVersion(ProfilePairing.NETFLIX) != null);
        return state;
    }

    private Map<String, Object> getPackageVersion(String packageName) {
        try {
            PackageInfo info = getPackageManager().getPackageInfo(packageName, 0);
            Map<String, Object> version = new HashMap<>();
            version.put("versionName", info.versionName);
            // getLongVersionCode is API 28+; older releases only have the int.
            version.put("versionCode", Build.VERSION.SDK_INT >= Build.VERSION_CODES.P
                    ? info.getLongVersionCode() : info.versionCode);
            return version;
        } catch (PackageManager.NameNotFoundException e) {
            return null;
        }
    }

    private boolean isBreezyWeatherInstalled() {
        try {
            getPackageManager().getPackageInfo("org.breezyweather", 0);
            return true;
        } catch (PackageManager.NameNotFoundException e) {
            return false;
        }
    }

    private boolean openBreezyWeather() {
        try {
            Intent launchIntent = getPackageManager().getLaunchIntentForPackage("org.breezyweather");
            if (launchIntent != null) {
                launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                startActivity(launchIntent);
                return true;
            }
        } catch (Exception e) {
            Log.w(TAG, "Couldn't open Breezy Weather", e);
        }
        return false;
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, @NonNull String[] permissions, @NonNull int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode == BT_PROXY_PERMISSION_REQUEST) {
            MethodChannel.Result pending = mPendingBtProxyResult;
            mPendingBtProxyResult = null;
            // Granted or not, the setting stays as the adult chose; without them it says it needs permission
            BtProxy.sync(this);
            BtProxy.reportSoon();
            if (pending != null) pending.success(BtProxy.describe(this));
            return;
        }
        if (requestCode == WATCH_NEXT_PERMISSION_REQUEST || requestCode == CALENDAR_PERMISSION_REQUEST) {
            if (mPendingPermissionResult != null) {
                boolean granted = grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED;
                mPendingPermissionResult.success(granted);
                mPendingPermissionResult = null;
            }
        }
    }
}
