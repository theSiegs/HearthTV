// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get aboutFlauncher => 'About Hearth TV';

  @override
  String get addSection => 'Add section';

  @override
  String get alphabetical => 'Alphabetical';

  @override
  String get appCardHighlightAnimation => 'App card highlight animation';

  @override
  String get appInfo => 'Application info';

  @override
  String get appKeyClick => 'Click sound on key press';

  @override
  String get applications => 'Applications';

  @override
  String get autoHideAppBar => 'Automatically hide status bar';

  @override
  String get backButtonAction => 'Back button action';

  @override
  String get category => 'Category';

  @override
  String get columnCount => 'Column count';

  @override
  String get date => 'Date';

  @override
  String get dateAndTimeFormat => 'Date and time format';

  @override
  String get delete => 'Delete';

  @override
  String get dialogOptionBackButtonActionDoNothing => 'Do nothing';

  @override
  String get dialogOptionBackButtonActionShowScreensaver => 'Show screensaver';

  @override
  String get dialogOptionBackButtonActionShowClock => 'Show clock';

  @override
  String get dialogTextNoFileExplorer =>
      'Please install a file explorer in order to pick a picture.';

  @override
  String disambiguateCategoryTitle(String title) {
    return '$title (Category)';
  }

  @override
  String get gradient => 'Gradient';

  @override
  String get favoriteApps => 'Favorite Apps';

  @override
  String get grid => 'Grid';

  @override
  String get height => 'Height';

  @override
  String get hide => 'Hide';

  @override
  String get hiddenApplications => 'Hidden Apps';

  @override
  String get launcherSections => 'Sections';

  @override
  String get layout => 'Layout';

  @override
  String get loading => 'Loading';

  @override
  String get manual => 'Manual';

  @override
  String get modifySection => 'Modify section';

  @override
  String get name => 'Name';

  @override
  String get newSection => 'New section';

  @override
  String get nonTvApplications => 'Non-TV Apps';

  @override
  String get open => 'Open';

  @override
  String get picture => 'Picture';

  @override
  String removeFrom(String name) {
    return 'Remove from $name';
  }

  @override
  String get reorder => 'Reorder';

  @override
  String get row => 'Row';

  @override
  String get rowHeight => 'Row height';

  @override
  String get save => 'Save';

  @override
  String get spacer => 'Spacer';

  @override
  String get statusBar => 'Status bar';

  @override
  String get show => 'Show';

  @override
  String get showCategoryTitles => 'Show category titles';

  @override
  String get showCategoryAppCount => 'Show app count in categories';

  @override
  String get hideHighlightOutlineOnHomescreen =>
      'Hide highlight outline on homescreen';

  @override
  String get appSelectorTransitionAnimation =>
      'App selector transition animation';

  @override
  String get sort => 'Sort';

  @override
  String get systemSettings => 'Google TV settings';

  @override
  String get textEmptyCategory => 'This category is empty.';

  @override
  String get time => 'Time';

  @override
  String get tvApplications => 'TV Apps';

  @override
  String get type => 'Type';

  @override
  String get uninstall => 'Uninstall';

  @override
  String get wallpaper => 'Wallpaper';

  @override
  String get withEllipsisAddTo => 'Add to...';

  @override
  String get timeBasedWallpaper => 'Time based wallpaper';

  @override
  String get pickDayWallpaper => 'Pick day wallpaper';

  @override
  String get pickNightWallpaper => 'Pick night wallpaper';

  @override
  String get inputs => 'Inputs';

  @override
  String get inputSources => 'Input Sources';

  @override
  String get householdTitle => 'Household sync';

  @override
  String get householdIntro =>
      'TVs in a household keep every profile in step over your home network: its look, home layout, wallpaper, Profile Pairing and saved PINs. The latest change wins, whichever TV it was made on.';

  @override
  String get householdNone => 'This TV isn\'t in a household.';

  @override
  String get householdStart => 'Start a household on this TV';

  @override
  String get householdSwitch => 'Sync with my other TVs';

  @override
  String get householdSyncNow => 'Sync now';

  @override
  String get householdLeave => 'Leave the household';

  @override
  String get householdLost =>
      'This TV was in a household but can\'t open its key any more. Join again from another TV.';

  @override
  String get householdRemoved =>
      'This TV was removed from the household on another TV. Join again to keep it in step.';

  @override
  String householdRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get householdRemoveBody =>
      'It stops syncing with your other TVs. To bring it back, join the household again from that TV.';

  @override
  String get householdRemoveFailed =>
      'That TV couldn\'t be removed. Try again.';

  @override
  String get householdAddHint =>
      'To add a TV: on that TV, open Settings > Family > Household sync and choose Join the household.';

  @override
  String get householdMembers => 'TVs in this household';

  @override
  String get householdThisTv => 'This TV';

  @override
  String get householdOnNow => 'On now';

  @override
  String get householdNotSeen => 'Not seen yet';

  @override
  String householdLastOn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last on $days days ago',
      one: 'Last on yesterday',
      zero: 'Last on today',
    );
    return '$_temp0';
  }

  @override
  String householdUnnamedTvs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Hearth TVs',
      one: 'a Hearth TV',
    );
    return '$_temp0';
  }

  @override
  String get householdFound =>
      'Your other TVs have a household. Join it so this TV keeps in step with them.';

  @override
  String get householdNearby => 'Household on your network';

  @override
  String get householdAsking => 'Asking to join';

  @override
  String get householdAskingHint =>
      'Allow it or not from the notification Bell';

  @override
  String get householdRemoveTv => 'Remove from household';

  @override
  String householdSummaryTvs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count TVs',
      one: '1 TV',
    );
    return '$_temp0';
  }

  @override
  String get householdSummaryOff => 'Off';

  @override
  String get householdSummaryNone => 'Not set up';

  @override
  String get householdSummaryFound => 'Household found';

  @override
  String get householdJoin => 'Join the household';

  @override
  String get householdJoinHint =>
      'Choose Join, then allow it in the notification Bell on one of those TVs, on an adult\'s profile.';

  @override
  String householdJoinWaitTitle(String tv) {
    return 'Allow it on $tv';
  }

  @override
  String householdJoinWaitBody(String tv) {
    return 'On $tv, open the notification Bell on an adult\'s profile and choose Allow. This TV waits up to 5 minutes.';
  }

  @override
  String get householdJoinCode => 'Join code';

  @override
  String get householdJoinCodeHint =>
      'The request in the Bell shows a code too. Choose Allow only when it\'s this one.';

  @override
  String get householdJoinViaAny => 'one of your other TVs';

  @override
  String get householdJoinFinding => 'Asking your other TVs…';

  @override
  String get householdLooking => 'Looking for your other TVs…';

  @override
  String get householdJoinDone => 'This TV is in the household now.';

  @override
  String get householdJoinDenied =>
      'It wasn\'t allowed, or no one answered in time.';

  @override
  String get householdJoinFailed =>
      'That didn\'t work. Check that one of your other TVs is on, then try again.';

  @override
  String get householdReviewTitle => 'Before this TV joins';

  @override
  String get householdReviewWaiting => 'Getting your other TVs\' settings…';

  @override
  String get householdReviewNotYet =>
      'Your other TVs\' settings haven\'t arrived yet. Keep the TV that let this one in turned on, or finish later in Household sync.';

  @override
  String get householdReviewChanges => 'These will change on this TV:';

  @override
  String householdReviewProfile(String name, String changes) {
    return '$name: $changes';
  }

  @override
  String get householdReviewLook => 'look';

  @override
  String get householdReviewLayout => 'home layout';

  @override
  String householdReviewPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wallpaper pictures',
      one: '1 wallpaper picture',
    );
    return '$_temp0';
  }

  @override
  String householdReviewPairings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'the profiles picked in $count streaming apps',
      one: 'the profile picked in 1 streaming app',
    );
    return '$_temp0';
  }

  @override
  String householdReviewPins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved PINs',
      one: '1 saved PIN',
    );
    return '$_temp0';
  }

  @override
  String householdReviewTvPins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved PINs for the whole TV',
      one: '1 saved PIN for the whole TV',
    );
    return '$_temp0';
  }

  @override
  String get householdReviewParentPin => 'The Parent PIN';

  @override
  String get householdReviewKept =>
      'A copy of this TV\'s settings is kept for 14 days. You can put them back in Settings > Family > Household sync.';

  @override
  String get householdReviewUse => 'Join and use these';

  @override
  String get householdReviewCancel => 'Don\'t join';

  @override
  String get householdReviewLater => 'Later';

  @override
  String get householdReviewFailed =>
      'This TV\'s settings couldn\'t be copied, so nothing was changed. Try again.';

  @override
  String get householdReviewPending => 'Finish joining';

  @override
  String get householdReviewPendingHint =>
      'See what changes on this TV before it takes your other TVs\' settings';

  @override
  String get householdRestore =>
      'Put back this TV\'s settings from before it joined';

  @override
  String householdRestoreHint(String date) {
    return 'Kept until $date';
  }

  @override
  String get householdRestoreBody =>
      'The looks, home layouts, wallpapers, streaming profiles and saved PINs this TV had before it joined come back. They\'re the newest now, so your other TVs take them too, for the same people.';

  @override
  String get householdRestoreConfirm => 'Put back';

  @override
  String get householdRestoreDone =>
      'This TV\'s settings from before it joined are back';

  @override
  String get householdRestoreFailed => 'The settings couldn\'t be put back';

  @override
  String get householdStartAnyway => 'Start a separate household instead';

  @override
  String householdLast(String result) {
    return 'Last sync: $result';
  }

  @override
  String get backupAndRestore => 'Backup & Restore';

  @override
  String get exportBackup => 'Export Backup';

  @override
  String get importBackup => 'Import Backup';

  @override
  String exportSuccess(String path) {
    return 'Backup exported successfully to $path';
  }

  @override
  String get importSuccess => 'Backup imported successfully';

  @override
  String get importConfirm =>
      'Are you sure you want to import the backup? This will overwrite your current settings and layout.';

  @override
  String importError(String error) {
    return 'Failed to import backup: $error';
  }

  @override
  String exportError(String error) {
    return 'Failed to export backup: $error';
  }

  @override
  String get shareBackup => 'Share Backup';

  @override
  String get notificationBell => 'Notification Bell';

  @override
  String get autoHideNotificationBell => 'Auto-hide Notification Bell';

  @override
  String get continueWatching => 'Continue Watching';

  @override
  String get shelfMedia => 'media';

  @override
  String get shelfLights => 'lights';

  @override
  String get shelfClimate => 'climate';

  @override
  String get shelfRoutines => 'routines';

  @override
  String get shelfDoors => 'doors';

  @override
  String get shelfFamily => 'family';

  @override
  String get shelfNothingPlaying => 'nothing playing';

  @override
  String get shelfAllOff => 'all off';

  @override
  String get shelfAllShut => 'all locked';

  @override
  String get shelfUnavailable => 'Not available';

  @override
  String get shelfHome => 'Home';

  @override
  String get shelfAway => 'Away';

  @override
  String get shelfTurnOn => 'Turn on';

  @override
  String get shelfTurnOff => 'Turn off';

  @override
  String get shelfOpen => 'Open';

  @override
  String get shelfClose => 'Close';

  @override
  String get shelfStop => 'Stop';

  @override
  String get shelfLock => 'Lock';

  @override
  String get shelfUnlock => 'Unlock';

  @override
  String get shelfCooler => 'Cooler';

  @override
  String get shelfWarmer => 'Warmer';

  @override
  String get shelfPlay => 'Play';

  @override
  String get shelfPause => 'Pause';

  @override
  String get shelfNext => 'Next';

  @override
  String get shelfQuieter => 'Quieter';

  @override
  String get shelfLouder => 'Louder';

  @override
  String get shelfRun => 'Run';

  @override
  String get shelfMessages => 'messages';

  @override
  String get shelfLists => 'lists';

  @override
  String get shelfCalendar => 'calendar';

  @override
  String get shelfNoneNew => 'none new';

  @override
  String shelfNewCount(int count) {
    return '$count new';
  }

  @override
  String shelfOpenItems(int count) {
    return '$count open';
  }

  @override
  String get shelfNothingComing => 'nothing coming up';

  @override
  String get shelfNow => 'now';

  @override
  String shelfInMinutes(int minutes) {
    return 'in $minutes min';
  }

  @override
  String get shelfToday => 'today';

  @override
  String get shelfTomorrow => 'tomorrow';

  @override
  String get shelfAllDay => 'all day';

  @override
  String shelfBrightness(int pct) {
    return 'Brightness $pct%';
  }

  @override
  String get shelfDidntGoThrough => 'That didn\'t go through.';

  @override
  String get shelfNotAllowed => 'That isn\'t allowed.';

  @override
  String get shelfReadOnly => 'Look only';

  @override
  String shelfOnOf(int on, int total) {
    return '$on of $total on';
  }

  @override
  String shelfOpenCount(int count) {
    return '$count open';
  }

  @override
  String shelfOneOpen(String name) {
    return '$name open';
  }

  @override
  String shelfHomeCount(int count) {
    return '$count home';
  }

  @override
  String shelfClimateTo(String mode, String temp) {
    return '$mode · to $temp';
  }

  @override
  String shelfNotAvailableNow(String what) {
    return '$what isn\'t available right now.';
  }

  @override
  String get shelfAllApps => 'All apps';

  @override
  String get shelfMyTime => 'My time';

  @override
  String get shelfMyTimeAway => 'Your time isn\'t available right now.';

  @override
  String cwRowRecentlyIn(String app) {
    return 'Recently in $app';
  }

  @override
  String get showContinueWatchingOnHome => 'Show Continue Watching on Home';

  @override
  String get permissionDeniedContinueWatching =>
      'Permission required to show Continue Watching';

  @override
  String get system => 'System';

  @override
  String get accentColor => 'Accent Color';

  @override
  String get dataUsagePeriod => 'Data Usage Period';

  @override
  String get notificationAccess => 'Notification Access';

  @override
  String get watchNextAccess => 'Watch Next Access';

  @override
  String get granted => 'Granted';

  @override
  String get permissionRequired => 'Permission Required';

  @override
  String get systemWidePopupAlert => 'System-wide Popup Alert';

  @override
  String get overlayPermissionRequired => 'Overlay Permission Required';

  @override
  String get enabled => 'Enabled';

  @override
  String get disabled => 'Disabled';

  @override
  String get showAppNamesBelowIcons => 'Show App Names Below Icons';

  @override
  String get dataUsage => 'Data Usage';

  @override
  String get startOnBoot => 'Start on boot (Google TV / Fire TV)';

  @override
  String get hidePersistentNotifications => 'Hide Persistent Notifications';

  @override
  String get blockedNotificationApps => 'Blocked Apps';

  @override
  String get unblockAppNotifications => 'Unblock Notifications';

  @override
  String get noBlockedApps => 'No blocked apps';

  @override
  String get persistentNotification => 'Persistent';

  @override
  String get unblockAll => 'Unblock All';

  @override
  String get weather => 'Weather';

  @override
  String get showWeatherWarnings => 'Show Weather & Rain Warnings';

  @override
  String get celsius => 'Celsius (°C)';

  @override
  String get fahrenheit => 'Fahrenheit (°F)';

  @override
  String get notifications => 'Notifications';

  @override
  String get continueWatchingDescription =>
      'Show recently watched movies and TV shows from supported apps on your home screen';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get noBlockedAppsDesc =>
      'All applications are currently allowed to show notifications';

  @override
  String get notificationsAllowed => 'Notifications Allowed';

  @override
  String get notificationsBlocked => 'Notifications Blocked';

  @override
  String get dpadDismissHint => 'Left: Dismiss • OK: Options';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get profilesTitle => 'Profiles';

  @override
  String get familyTitle => 'Family';

  @override
  String get homeScreenTitle => 'Home screen';

  @override
  String get remoteAndSearchTitle => 'Remote';

  @override
  String get parentSettingsTitle => 'Parent settings';

  @override
  String get tvPowerTitle => 'TV & power';

  @override
  String get networkTitle => 'Network';

  @override
  String get updatesTitle => 'Updates';

  @override
  String get kidsProfilesTitle => 'Kids profiles';

  @override
  String get kidsProfilesUnnamed => 'A kids profile';

  @override
  String get kidsProfilesReady => 'Ready';

  @override
  String get kidsProfilesNeedsFix => 'Needs a fix';

  @override
  String kidsProfilesNeedFixCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count need a fix',
      one: '1 needs a fix',
    );
    return '$_temp0';
  }

  @override
  String get kidsProfilesHearthOn => 'Hearth is on it';

  @override
  String get kidsProfilesBothOn => 'Hearth and HearthTube are on it';

  @override
  String get kidsProfilesHearthMissing => 'Hearth isn\'t on it';

  @override
  String get kidsProfilesHearthTubeMissing => 'HearthTube isn\'t on it';

  @override
  String get kidsProfilesNotKept =>
      'Not protected: Google TV will remove Hearth\'s apps when this profile next starts';

  @override
  String get kidsProfilesFix => 'Fix';

  @override
  String get kidsProfilesFixBody =>
      'Puts Hearth and HearthTube back where they\'re missing.';

  @override
  String get kidsProfilesNone => 'There are no kids profiles on this TV.';

  @override
  String get kidsProfilesAutoOn =>
      'Hearth also puts itself on new kids profiles.';

  @override
  String get kidsProfilesApproval =>
      'The first time, the TV asks \"Allow debugging?\" — choose Always allow; that\'s what lets Hearth do the setup.';

  @override
  String get kidsProfilesRemoveTitle => 'Remove Hearth TV from kids profiles';

  @override
  String get kidsProfilesRemoveBody =>
      'This takes Hearth and HearthTube off your kids profiles, and Hearth stops adding itself to new ones. Hearth stays on your profile.';

  @override
  String get uninstallHearthTitle => 'Uninstall Hearth TV';

  @override
  String get uninstallHearthBody =>
      'This uninstalls Hearth from this TV. It first takes Hearth and HearthTube off your kids profiles.';

  @override
  String get uninstallHearthWhyHere =>
      'Uninstalling here — rather than from Android\'s settings — makes sure nothing is left behind on the kids profiles.';

  @override
  String get uninstallHearthApprovalFirstTitle =>
      'Finish the one-time approval first';

  @override
  String get uninstallHearthApprovalFirstBody =>
      'Hearth couldn\'t take itself off the kids profiles yet: it needs the one-time \"Allow debugging?\" approval on the TV.';

  @override
  String get uninstallHearthApprovalFirstRetry =>
      'Approve it, then try Uninstall again, so nothing is left on the kids profiles.';

  @override
  String get kidsProfilesFailedTitle => 'Couldn\'t change the kids profiles';

  @override
  String get kidsProfilesFailedBody =>
      'Hearth needs a one-time approval on the TV before it can change the kids profiles.';

  @override
  String get kidsProfilesFailedRetry =>
      'On the TV, choose Always allow when it asks to \"Allow debugging?\", then try again.';

  @override
  String get kidProfileHint =>
      'Everything here is this kid\'s own. You can change it from here without switching to their profile.';

  @override
  String get kidWatchLog => 'Videos started';

  @override
  String get kidWatchLogBody =>
      'What this kid opened in HearthTube, newest first. Choose one to block it or its channel.';

  @override
  String get kidWatchLogEmpty => 'Nothing started yet.';

  @override
  String get kidBlockVideo => 'Block this video';

  @override
  String get kidBlockChannel => 'Block this channel';

  @override
  String kidBlockChannelNamed(String channel) {
    return 'Block the channel $channel';
  }

  @override
  String get kidBlocksBlocked => 'Blocked';

  @override
  String get kidBlocks => 'Blocked on YouTube';

  @override
  String get kidBlocksBody =>
      'HearthTube won\'t show or play these for this kid, and the kid can\'t undo them.';

  @override
  String get kidBlocksAddWord => 'Block a word';

  @override
  String get kidBlocksWordLabel => 'Word or phrase';

  @override
  String get kidBlocksWords => 'Words';

  @override
  String get kidBlocksChannels => 'Channels';

  @override
  String get kidBlocksVideos => 'Videos';

  @override
  String get kidBlocksFromHa => 'Home Assistant';

  @override
  String get kidOwnBlocks => 'Hidden by them';

  @override
  String get kidOwnBlocksBody =>
      'What they hid or blocked themselves in HearthTube. Select one to show it to them again.';

  @override
  String get kidBlocksNone => 'Nothing is blocked.';

  @override
  String kidBlocksRemove(String label) {
    return 'Show \"$label\" again?';
  }

  @override
  String get kidProfileGetHearthTube => 'Get HearthTube';

  @override
  String get kidProfileGetHearthTubeBody =>
      'Installs it on this TV, then on this profile.';

  @override
  String get kidProfileHearthTubeSettings => 'HearthTube settings';

  @override
  String get cardStyleTitle => 'Card style';

  @override
  String get dockLabelsTitle => 'Dock & labels';

  @override
  String get animationsSoundTitle => 'Animations & sound';

  @override
  String get haPanelTitle => 'Dashboard panel';

  @override
  String get haPanelKidsAskAdult =>
      'The dashboard is for adults. Ask an adult.';

  @override
  String get lookTitle => 'Look';

  @override
  String get remoteButtonsTitle => 'Remote buttons';

  @override
  String get profilePairingTitle => 'Profile Pairing';

  @override
  String get haTvStatusTitle => 'TV status';

  @override
  String get continueWatchingAppsTitle => 'Continue Watching Apps';

  @override
  String get cardSizeTitle => 'Card Size';

  @override
  String get maxItemsTitle => 'Maximum Items';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get tryAgain => 'Try again';

  @override
  String get notNow => 'Not now';

  @override
  String get done => 'Done';

  @override
  String get remove => 'Remove';

  @override
  String get homeNothingToWatch => 'Nothing to watch right now';

  @override
  String get errorScreenTitle => 'Something went wrong';

  @override
  String get appInfoAddToCategory => 'Add to Category';

  @override
  String get appInfoAddToFavorites => 'Add to Favorites';

  @override
  String get appInfoRemoveFromFavorites => 'Remove from Favorites';

  @override
  String get appInfoSetCustomBanner => 'Set Custom Banner';

  @override
  String get appInfoClearCustomBanner => 'Clear Custom Banner';

  @override
  String appInfoSetBannerFailed(String error) {
    return 'Failed to set banner: $error';
  }

  @override
  String appInfoClearBannerFailed(String error) {
    return 'Failed to clear banner: $error';
  }

  @override
  String get cwGridAll => 'All';

  @override
  String get cwRowSeeAll => 'See all';

  @override
  String cwRowInProgress(int count) {
    return '$count in progress';
  }

  @override
  String cwRowHoursMinutesLeft(int hours, int minutes) {
    return '$hours h $minutes min left';
  }

  @override
  String cwRowMinutesLeft(int minutes) {
    return '$minutes min left';
  }

  @override
  String get watchNextInfoRemove => 'Remove from Continue Watching';

  @override
  String watchNextInfoHideAllFrom(String appName) {
    return 'Hide all from $appName';
  }

  @override
  String get watchNextInfoPlayResume => 'Play / Resume';

  @override
  String watchNextInfoOpenApp(String appName) {
    return 'Open $appName';
  }

  @override
  String get watchNextInfoAppInfo => 'App Info';

  @override
  String get dataWidgetGrantPermission => 'Grant Usage Permission';

  @override
  String dataWidgetDaily(String usage) {
    return 'Daily: $usage';
  }

  @override
  String dataWidgetWeekly(String usage) {
    return 'Weekly: $usage';
  }

  @override
  String dataWidgetMonthly(String usage) {
    return 'Monthly: $usage';
  }

  @override
  String weatherWidgetTemperatureWithWarning(
    String temperature,
    String warning,
  ) {
    return '$temperature • $warning';
  }

  @override
  String weatherTextRain(String when, String day) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'today': 'Rain today',
      'tomorrow': 'Rain tomorrow',
      'other': 'Rain on $day',
    });
    return '$_temp0';
  }

  @override
  String weatherTextSnow(String when, String day) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'today': 'Snow today',
      'tomorrow': 'Snow tomorrow',
      'other': 'Snow on $day',
    });
    return '$_temp0';
  }

  @override
  String weatherTextStorm(String when, String day) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'today': 'Storm today',
      'tomorrow': 'Storm tomorrow',
      'other': 'Storm on $day',
    });
    return '$_temp0';
  }

  @override
  String weatherTextChance(int percent, String forecast) {
    return '$percent% $forecast';
  }

  @override
  String searchWatchOn(String apps) {
    return 'Watch on $apps';
  }

  @override
  String searchRentOrBuyOn(String app) {
    return 'Rent or buy on $app';
  }

  @override
  String get searchMoreWaysToWatch => 'More ways to watch (Google TV)';

  @override
  String get searchListening => 'Listening…';

  @override
  String get searchHint => 'Search films and shows';

  @override
  String get searchEntryHelp => 'Type, or press the mic and say it.';

  @override
  String get searchEntryPhoneHelp =>
      'Your phone\'s remote is open: you can type there too.';

  @override
  String get searchMic => 'Say what to find';

  @override
  String get keyboardSpace => 'Space';

  @override
  String get keyboardDelete => 'Delete';

  @override
  String get keyboardShift => 'Capital letter';

  @override
  String get keyboardSymbols => '?123';

  @override
  String get keyboardLetters => 'ABC';

  @override
  String get keyboardMic => 'Speak';

  @override
  String get keyboardPhone => 'Type on your phone';

  @override
  String get keyboardTvKeyboards => 'TV keyboards';

  @override
  String get keyboardSearch => 'Search';

  @override
  String get keyboardNext => 'Next';

  @override
  String get keyboardPhoneStuck =>
      'The TV\'s keyboard is set to type on a phone, so this is Hearth\'s own.';

  @override
  String get keyboardSetupHeading => 'Typing';

  @override
  String get keyboardSetupTitle => 'On-screen keyboard first';

  @override
  String get keyboardSetupWhy =>
      'A phone with the Google TV app can leave the TV\'s keyboard set to the phone after it goes away, and then text boxes wait for a phone that isn\'t there. Hearth always shows an on-screen keyboard and the mic in its own boxes. With this, it also puts the TV\'s on-screen keyboard back when no phone is there, for every app.';

  @override
  String get keyboardSetupDone =>
      'Hearth may put the TV\'s on-screen keyboard back.';

  @override
  String get searchTabWatchNow => 'Watch now';

  @override
  String get searchTabRentOrBuy => 'Rent or buy';

  @override
  String get searchTabOtherApps => 'Other apps';

  @override
  String searchGridRentOrBuyApps(String apps) {
    return 'Rent or buy · $apps';
  }

  @override
  String get searchGridWhereToWatchGoogleTv => 'Where to watch: Google TV';

  @override
  String searchGridElsewhere(String services) {
    return 'On $services (not on this TV)';
  }

  @override
  String searchGridResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String searchGridNothingHere(String query) {
    return 'Nothing here for “$query”.';
  }

  @override
  String get searchGridTmdbNotice =>
      'Where to watch from TMDB (via JustWatch). This product uses the TMDB API but is not endorsed or certified by TMDB.';

  @override
  String searchAppsOr(String apps, String last) {
    return '$apps or $last';
  }

  @override
  String get searchListSeparator => ', ';

  @override
  String searchAskGoogleQuery(String query) {
    return 'Ask Google “$query”';
  }

  @override
  String get searchAskGoogleDetail =>
      'For questions, the weather and anything else that isn\'t a show';

  @override
  String searchSearchingFor(String query) {
    return 'Searching for “$query”…';
  }

  @override
  String get searchFailed =>
      'Couldn\'t search right now. Check the internet connection.';

  @override
  String searchNothingFound(String query) {
    return 'Nothing found for “$query”';
  }

  @override
  String searchNothingInYourApps(String query) {
    return 'Nothing for “$query” in your apps right now';
  }

  @override
  String get searchSeeMoreResults =>
      'See where else it\'s available in More results.';

  @override
  String get searchMoreResults => 'More results';

  @override
  String searchTitles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles',
      one: '1 title',
    );
    return '$_temp0';
  }

  @override
  String get searchAskGoogle => 'Ask Google';

  @override
  String searchQuoted(String query) {
    return '“$query”';
  }

  @override
  String get searchKindFilm => 'Film';

  @override
  String get searchKindSeries => 'Series';

  @override
  String get gradientNamePitchBlack => 'Pitch Black';

  @override
  String get gradientNameGreatWhale => 'Great Whale';

  @override
  String get gradientNameViciousStance => 'Vicious Stance';

  @override
  String get gradientNameTeenNotebook => 'Teen Notebook';

  @override
  String get gradientNameOldHat => 'Old Hat';

  @override
  String get gradientNameBurningSpring => 'Burning Spring';

  @override
  String get gradientNameDesertHump => 'Desert Hump';

  @override
  String get gradientNameFarawayRiver => 'Faraway River';

  @override
  String get gradientNameSaintPetersburg => 'Saint Petersburg';

  @override
  String get gradientNameAfricanField => 'African Field';

  @override
  String get gradientNameGrassShampoo => 'Grass Shampoo';

  @override
  String get updateErrorNoApk => 'No release has an APK for this device';

  @override
  String get updateErrorCheckFailed => 'Couldn\'t check for updates';

  @override
  String get updateErrorDownloadFailed => 'Couldn\'t download the update';

  @override
  String get serviceHearthTubeDescription =>
      'YouTube for Hearth; follows your Hearth profile';

  @override
  String get haSummaryOn => 'On';

  @override
  String get haSummaryOff => 'Off';

  @override
  String get haSummaryReporting => 'Reporting';

  @override
  String haNotificationsNeedsFix(String path) {
    return 'Turn on Home Button Fix ($path); it shows the pop-ups.';
  }

  @override
  String get haNotificationsShow => 'Show Home Assistant notifications';

  @override
  String get haNotificationsSendTest => 'Send a test notification';

  @override
  String haNotificationsHelp(String host, String path) {
    return 'In Home Assistant, add the \"Notifications for Android TV / Fire TV\" integration with host $host. Then send notifications to it from automations, for example for the doorbell or when the laundry is done.\n\nOnly devices on your home network can send them (port 7676). Pop-ups appear over any app and need Home Button Fix ($path) to be on.';
  }

  @override
  String get haNotificationsThisTvIp => '(this TV\'s IP address)';

  @override
  String get haPanelSaved => 'Saved';

  @override
  String get haPanelSavedNoToken => 'Saved. Add an access token to sign in.';

  @override
  String get haPanelReceived =>
      'Received the address and token from your phone';

  @override
  String get haPanelRightEdge => 'Right at the right edge opens the panel';

  @override
  String get haSetUpFromPhone => 'Set up from your phone';

  @override
  String get haPanelTokenLabel => 'Long-lived access token';

  @override
  String get haPanelTokenSavedHint => 'Saved (type a new one to replace it)';

  @override
  String get haPanelDashboardLabel => 'Dashboard';

  @override
  String haPanelHelp(String tvStatus) {
    return 'On for this profile only. The panel shows a dashboard from the address under $tvStatus, signed in with the token. Create the token in Home Assistant while logged in as a non-admin user made for this TV (profile page, Security tab).';
  }

  @override
  String get haStatusReportingOff => 'Status reporting is off';

  @override
  String get haStatusSaved => 'Saved: reporting to Home Assistant';

  @override
  String get haStatusAddressLabel => 'Home Assistant address';

  @override
  String get haStatusWebhookLabel => 'Webhook ID';

  @override
  String get haStatusNowPlayingOn => 'Now playing: on';

  @override
  String get haStatusNowPlayingOff =>
      'Now playing: turn on notification access';

  @override
  String get haStatusHelp =>
      'The TV sends Home Assistant what\'s on: the app, what\'s playing, the Google TV profile, and kids screen time. It only sends to the address above, as changes happen. The create button needs an administrator\'s token (send it from your phone: Dashboard panel, Set up from your phone); it is only used for that, so delete the token in Home Assistant afterward.';

  @override
  String get haPhoneSetupNoNetwork =>
      'This TV isn\'t on the home network, so the phone can\'t reach it.';

  @override
  String get haPhoneSetupScan =>
      'Scan with a phone on the same Wi-Fi, paste the Home Assistant address and access token, and tap Send. The page only works while this is open.';

  @override
  String get profilesSwitchProfile => 'Switch profile';

  @override
  String get parentPinTitle => 'Parent PIN';

  @override
  String get parentPinOn => 'On';

  @override
  String get parentPinOff => 'Off';

  @override
  String get parentPinCurrent => 'Current parent PIN';

  @override
  String get parentPinRemove => 'Remove PIN';

  @override
  String get parentPinChange => 'Change PIN';

  @override
  String get parentPinNew => 'New parent PIN';

  @override
  String get parentPinNewSubtitle =>
      'Needed to change the launcher in Google TV kids profiles';

  @override
  String get parentPinHouseholdUse => 'Use your other TVs\' Parent PIN';

  @override
  String get parentPinHouseholdTitle => 'Your other TVs\' Parent PIN';

  @override
  String get parentPinHouseholdSubtitle =>
      'Enter the Parent PIN your other TVs use, and this TV uses it too';

  @override
  String get parentPinFromHa => 'Set in Home Assistant';

  @override
  String get parentPinFromHaBody =>
      'Each adult\'s parent PIN is set in Home Assistant (Hearth > Configure > Parent PINs), and any of them works here. To change one, change it there.';

  @override
  String get parentPinConfirm => 'Enter the PIN again';

  @override
  String get parentPinAskTitle => 'Ask a parent';

  @override
  String parentPinAskBody(String settings, String profiles, String parentPin) {
    return 'Launcher settings are locked in kids profiles. A parent can set a PIN in $settings → $profiles → $parentPin from their own profile.';
  }

  @override
  String get parentPinKidsSubtitle =>
      'Kids profile: enter the parent PIN to change the launcher';

  @override
  String get haStatusCreate => 'Create it in Home Assistant for me';

  @override
  String get haStatusCreating => 'Setting up Home Assistant…';

  @override
  String haStatusCreated(String automation) {
    return 'Done. Home Assistant has the automation \"$automation\" and its helpers, and this TV is reporting to it.';
  }

  @override
  String get haStatusNotAdmin =>
      'Home Assistant wouldn\'t let this TV\'s token make them. Use an administrator\'s token (Home Assistant address and token), or make the automation yourself and enter its webhook ID.';

  @override
  String get haStatusNotSetUp =>
      'Add Home Assistant\'s address and token first (Set up from phone), then try again.';

  @override
  String get haStatusCreateFailed =>
      'Couldn\'t set it up in Home Assistant. Check its address and token, or enter a webhook ID by hand.';

  @override
  String get parentPinPhoneAsked =>
      'Asked a parent\'s phone. Allow it there, or enter the PIN here.';

  @override
  String get noticeSentToPhone =>
      'Sent to your phone. Answer there, or enter the PIN here.';

  @override
  String get noticeDone => 'Done';

  @override
  String get noticeSent => 'Sent to your phone';

  @override
  String get noticeGone => 'That\'s already been answered';

  @override
  String get noticeUsePhone => 'Answer this on your phone';

  @override
  String get noticeTooMany => 'Too many tries. Try again later.';

  @override
  String get noticeFailed => 'That didn\'t work. Try again.';

  @override
  String get parentPinPhoneDenied =>
      'Not allowed from the phone. Enter the PIN here.';

  @override
  String parentPinLocked(int seconds) {
    return 'TOO MANY TRIES. WAIT $seconds s';
  }

  @override
  String get parentPinWrong => 'WRONG PIN';

  @override
  String get parentPinEnter => 'ENTER PIN';

  @override
  String profileSwitchGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get profileSwitchSettingUp => 'Setting up this profile…';

  @override
  String profilesKidsName(String name) {
    return '$name (kids)';
  }

  @override
  String get pairingShowPicker => 'Show the picker';

  @override
  String get pairingAlwaysShowPicker => 'Always show the picker';

  @override
  String pairingMatchedByName(String profile) {
    return '$profile (matched by name)';
  }

  @override
  String get pairingNoMatchYet => 'No match yet: shows the picker';

  @override
  String get pairingOffSetUp => 'Profile Pairing is off. Set it up';

  @override
  String pairingFooter(String shortName, String fullName) {
    return 'When Hearth opens one of these apps, it picks the app profile paired with the Google TV profile. Hearth matches names by itself (\"$shortName\" goes with \"$fullName\"); change any pairing here. Without a match, the app\'s own picker shows.';
  }

  @override
  String get pairingAppNotInstalled => 'Not installed';

  @override
  String get pairingAppOff => 'Off: the app\'s own picker shows';

  @override
  String get pairingAppNotSeen =>
      'Open it once from Hearth so Hearth can learn its profiles';

  @override
  String pairingAppProfilesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count profiles found',
      one: '1 profile found',
    );
    return '$_temp0';
  }

  @override
  String pairingMatchByName(String profile) {
    return 'Match by name ($profile)';
  }

  @override
  String get pairingMatchByNameNone => 'Match by name (no match yet)';

  @override
  String pairingProfileInApp(String profile, String app) {
    return '$profile in $app';
  }

  @override
  String pairingPairIn(String app) {
    return 'Pair profiles in $app';
  }

  @override
  String get pairingAppNotSeenFooter =>
      'Hearth hasn\'t seen this app\'s profiles yet. Open it once from Hearth, then come back.';

  @override
  String pairingAppProfilesFooter(String profiles) {
    return 'Profiles in this app: $profiles. Google TV profiles appear here once Hearth has seen them.';
  }

  @override
  String setupAccessibilityInstructions(String service) {
    return 'On the next screen, scroll down to Services, select \"$service\", then turn on Enable and confirm. Press Back until you\'re home again.';
  }

  @override
  String setupRestrictedWarning(String command) {
    return 'If Android says the setting is restricted, run this once from a computer:\n$command';
  }

  @override
  String get setupDefaultLauncherTitle => 'Hearth TV as the home app';

  @override
  String get setupDefaultLauncherWhy =>
      'Keeps kids profiles from blocking Hearth.';

  @override
  String get setupDefaultLauncherInstructions =>
      'On the next screen, choose Hearth TV.';

  @override
  String get setupHomeFixTitle => 'Home Button Fix';

  @override
  String get setupHomeFixWhy =>
      'The Home button opens Hearth instead of Google TV.';

  @override
  String get setupNotificationsTitle => 'Notification access';

  @override
  String get setupNotificationsWhy =>
      'Shows notifications and what\'s playing.';

  @override
  String setupNotificationsInstructions(String service) {
    return 'On the next screen, select \"$service\" and allow it.';
  }

  @override
  String get setupInstallTitle => 'Installing updates';

  @override
  String get setupInstallWhy =>
      'Lets Hearth update itself and install companion apps.';

  @override
  String get setupInstallInstructions =>
      'On the next screen, turn on Hearth TV.';

  @override
  String get setupPairingWhy =>
      'Picks your profile in Netflix, Disney+, Apple TV, HBO Max and Paramount+.';

  @override
  String get setupVoiceTitle => 'Hearth voice';

  @override
  String get setupVoiceWhy =>
      'Lets Profile Pairing hear Netflix\'s profile screen. Other apps keep Google\'s voice.';

  @override
  String setupVoiceInstructions(String engine) {
    return 'On the next screen, under Preferred engine, choose \"$engine\", then OK on the warning (Hearth only listens to the streaming apps). Press Back to return.';
  }

  @override
  String get setupOpenSettings => 'Open Settings';

  @override
  String get setupAdbFallback =>
      'This TV wouldn\'t open that Settings screen. Run this once from a computer instead:';

  @override
  String setupProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get remoteButtonsRemapButton => 'Remap a button';

  @override
  String remoteButtonsButtonNumber(String keyCode) {
    return 'Button $keyCode';
  }

  @override
  String get remoteButtonsNormal => 'Normal';

  @override
  String get remoteButtonsCaptureTitle => 'Press a remote button';

  @override
  String get remoteButtonsCaptureBody =>
      'Press the button you want to remap. Press Back to cancel.';

  @override
  String get remoteButtonsNeedsFixTitle => 'Turn on Home Button Fix first';

  @override
  String remoteButtonsNeedsFixBody(String path) {
    return 'Remapping needs Home Button Fix ($path).';
  }

  @override
  String get remoteButtonsCantRemapTitle => 'Can\'t remap that button';

  @override
  String get remoteButtonsCantRemapBody =>
      'The arrows, OK, Back, Home and power keep their normal job.';

  @override
  String remoteButtonsPressOption(String action) {
    return 'Press: $action';
  }

  @override
  String remoteButtonsHoldOption(String action) {
    return 'Hold: $action';
  }

  @override
  String get adSandboxTitle => 'Ad tracking';

  @override
  String get adSandboxIntro =>
      'Google can learn what you like from the apps you use on this TV and use it for ads. Hearth turns that off for everyone on this TV, kids profiles included, and keeps it off.';

  @override
  String get adSandboxKeepOff => 'Keep ad tracking off';

  @override
  String get adSandboxStatusOff => 'Off on this TV.';

  @override
  String get adSandboxStatusOn =>
      'Still on on this TV. Choose Turn it off now.';

  @override
  String get adSandboxTurnOffNow => 'Turn it off now';

  @override
  String get adSandboxStatusAllowed =>
      'On. Turn on Keep ad tracking off to stop it.';

  @override
  String get adSandboxNone => 'This TV doesn\'t have Google\'s ad tracking.';

  @override
  String get adSandboxNote =>
      'Your apps, the Play Store, voice search and casting all keep working.';

  @override
  String get adSandboxConfirmApproval =>
      'The first time, the TV asks \"Allow debugging?\". Choose Always allow.';

  @override
  String get remoteButtonsYouTubeOpensHearthTube =>
      'YouTube button opens HearthTube';

  @override
  String get remoteButtonsYouTubeButton => 'YouTube button';

  @override
  String get remoteButtonsSearchPreset =>
      'Tap for Hearth search, hold for Google';

  @override
  String get remoteButtonsHomeOnlyOn => 'Only on Hearth\'s home screen: On';

  @override
  String get remoteButtonsHomeOnlyOff => 'Only on Hearth\'s home screen: Off';

  @override
  String get remoteButtonsRestore => 'Restore normal button';

  @override
  String get remoteButtonsActionTitle => 'Action';

  @override
  String get remoteButtonsActionApp => 'Open an app…';

  @override
  String get remoteButtonsActionInput => 'Switch to a TV input…';

  @override
  String get remoteButtonsActionSwitchProfile => 'Switch profile (Google TV)';

  @override
  String get remoteButtonsActionSearchVoice => 'Hearth search (voice)';

  @override
  String get remoteButtonsActionSearchKeyboard => 'Hearth search (keyboard)';

  @override
  String get remoteButtonsActionHome => 'Hearth home';

  @override
  String get remoteButtonsActionSleep => 'Sleep';

  @override
  String get remoteButtonsActionAndroidSettings => 'Android settings';

  @override
  String get remoteButtonsPickAppTitle => 'Open an app';

  @override
  String get remoteButtonsPickInputTitle => 'Switch to a TV input';

  @override
  String get remoteButtonsHaConnectTitle => 'Connect Home Assistant first';

  @override
  String remoteButtonsHaConnectBody(String panel, String row) {
    return 'Set up the Home Assistant panel ($panel > $row), then try again.';
  }

  @override
  String remoteButtonsHaScene(String name) {
    return 'Scene: $name';
  }

  @override
  String remoteButtonsHaRun(String name) {
    return 'Run: $name';
  }

  @override
  String remoteButtonsHaPress(String name) {
    return 'Press: $name';
  }

  @override
  String remoteButtonsHaToggle(String name) {
    return 'Toggle: $name';
  }

  @override
  String remoteButtonsRowSummary(String button, String press, String hold) {
    return '$button\nPress: $press  ·  Hold: $hold';
  }

  @override
  String remoteButtonsRowSummaryHomeOnly(
    String button,
    String press,
    String hold,
  ) {
    return '$button\nPress: $press  ·  Hold: $hold  ·  Home screen only';
  }

  @override
  String remoteButtonsFooter(String path) {
    return 'Needs Home Button Fix ($path). A button with only a Hold action does that action on a press too. Hearth search opens HearthTube\'s own search while HearthTube is in front. Remaps pause while a kids screen time screen is showing.';
  }

  @override
  String get tvPowerScreensaver => 'Screensaver (Google Photos)';

  @override
  String get tvPowerScreensaverNote =>
      'Hearth uses Google TV\'s screensaver. Choose Google Photos (and which albums) or another source there.';

  @override
  String get tvPowerSleepWhenIdle => 'Sleep when idle';

  @override
  String get tvPowerSleepOff => 'Off';

  @override
  String tvPowerMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String tvPowerHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String tvPowerSleepNote(String path) {
    return 'Playing video or music counts as activity. Needs Home Button Fix ($path).';
  }

  @override
  String get accentPurple => 'Purple';

  @override
  String get accentTeal => 'Teal';

  @override
  String get accentBlue => 'Blue';

  @override
  String get accentOrange => 'Orange';

  @override
  String get accentPink => 'Pink';

  @override
  String get accentGreen => 'Green';

  @override
  String get accentWhite => 'White';

  @override
  String get accentYellow => 'Yellow';

  @override
  String get accentRed => 'Red';

  @override
  String get accentCyan => 'Cyan';

  @override
  String get accentIndigo => 'Indigo';

  @override
  String get accentLime => 'Lime';

  @override
  String get accentAmber => 'Amber';

  @override
  String get accentRose => 'Rose';

  @override
  String get accentIceBlue => 'Ice Blue';

  @override
  String get accentEmber => 'Ember';

  @override
  String get accentSelected => 'Selected Accent';

  @override
  String get cardStyleDefault => 'Default';

  @override
  String get cardStylePremium => 'Premium';

  @override
  String get cardStyleGlow => 'Glow';

  @override
  String get cardStyleSquircle => 'Squircle';

  @override
  String get cardStyleClassic => 'Classic';

  @override
  String get cardStyleMinimal => 'Minimal';

  @override
  String get cardStyleCapsule => 'Capsule';

  @override
  String get cardStyleGlint => 'Glint';

  @override
  String get dockFavoritesDock => 'Favorites dock';

  @override
  String get dockFavoritesDockDescription =>
      'Shows Favorites as a bar along the bottom of the home screen, with Continue Watching above it and your other sections below. Its corners follow the theme.';

  @override
  String get dockFrosted => 'Frosted dock';

  @override
  String get dockDark => 'Dark dock';

  @override
  String get dockShadow => 'Dock shadow';

  @override
  String get dockBlurWallpaperBelow => 'Blur wallpaper below the dock';

  @override
  String get wallpaperMatchSelectedApp => 'Match selected app';

  @override
  String get wallpaperBingPhotoOfTheDay => 'Bing Photo of the Day';

  @override
  String get wallpaperRefreshNow => 'Refresh Now';

  @override
  String get wallpaperBingError =>
      'Couldn\'t reach Bing. Check your network connection.';

  @override
  String statusBarTemperatureUnitValue(String unit) {
    return 'Temperature Unit: $unit';
  }

  @override
  String get weatherLocationNotSet => 'Weather location: not set';

  @override
  String weatherLocationValue(String place) {
    return 'Weather location: $place';
  }

  @override
  String get statusBarWeatherLoadFailed =>
      'Couldn\'t load the weather. It will retry automatically.';

  @override
  String get statusBarWeatherSourceHint =>
      'Choose a weather location above (weather from Open-Meteo, free, no account). Without one, weather comes from the Breezy Weather app if it\'s installed with Gadgetbridge sharing on.';

  @override
  String get weatherLocationTitle => 'Weather location';

  @override
  String get weatherLocationHint => 'City or town';

  @override
  String get weatherLocationNoResults => 'No places found';

  @override
  String get weatherLocationSearchError =>
      'Couldn\'t reach the weather service. Check the network connection.';

  @override
  String get weatherLocationPrivacyNote =>
      'Weather by Open-Meteo.com: free, no account. Only the chosen place\'s coordinates are sent.';

  @override
  String get weatherLocationSearch => 'Search';

  @override
  String get dateTimeInvalidFormat => 'Invalid format';

  @override
  String get dateTimeSelectFormats => 'Select formats below';

  @override
  String get dataUsageDaily => 'Daily';

  @override
  String get dataUsageWeekly => 'Weekly';

  @override
  String get dataUsageMonthly => 'Monthly';

  @override
  String cwAppsBlockedHeading(int count) {
    return 'Blocked from Continue Watching ($count)';
  }

  @override
  String get cwAppsBlockedFromContinueWatching =>
      'Blocked from Continue Watching';

  @override
  String get cwAppsUnblock => 'Unblock';

  @override
  String get cwAppsUnblockAllApps => 'Unblock All Apps';

  @override
  String get cwAppsNoBlockedApps => 'No Blocked Apps';

  @override
  String get cwAppsNoBlockedAppsMessage =>
      'All supported apps can show items in Continue Watching.';

  @override
  String get cwAppsWithContinueWatching => 'Apps with Continue Watching';

  @override
  String get cwAppsWithContinueWatchingHint =>
      'Apps currently providing Watch Next items on your home screen';

  @override
  String get cwAppsNoActiveApps =>
      'No apps are currently providing Continue Watching items.\nWhen supported apps (such as SmartTube or streaming services) add items, they will appear here.';

  @override
  String cwAppsActiveItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active items',
      one: '1 active item',
    );
    return '$_temp0';
  }

  @override
  String get cwAppsAllInstalledApps => 'All Installed Apps';

  @override
  String get cwAppsAllInstalledAppsHint =>
      'Toggle off to block any app from adding items to Continue Watching';

  @override
  String get cwAppsBlocked => 'Blocked';

  @override
  String get cwAppsAllowed => 'Allowed';

  @override
  String cwCardSizeOption(int height, String size) {
    return '$height dp • $size';
  }

  @override
  String cwCardSizeDimensions(int width, int height) {
    return '$width × $height dp';
  }

  @override
  String cwCardSizeDp(int height) {
    return '$height dp';
  }

  @override
  String cwCardSizeDpNamed(int height, String size) {
    return '$height dp ($size)';
  }

  @override
  String get cwCardSizeExtraSmall => 'Extra Small';

  @override
  String get cwCardSizeVerySmall => 'Very Small';

  @override
  String get cwCardSizeSmall => 'Small';

  @override
  String get cwCardSizeCompact => 'Compact';

  @override
  String get cwCardSizeMediumSmall => 'Medium Small';

  @override
  String get cwCardSizeMedium => 'Medium';

  @override
  String get cwCardSizeStandardDefault => 'Standard (Default)';

  @override
  String get cwCardSizeStandard => 'Standard';

  @override
  String get cwCardSizeMediumLarge => 'Medium Large';

  @override
  String get cwCardSizeLarge => 'Large';

  @override
  String get cwCardSizeVeryLarge => 'Very Large';

  @override
  String get cwCardSizeExtraLarge => 'Extra Large';

  @override
  String get cwCardSizeHuge => 'Huge';

  @override
  String cwMaxItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Items',
      one: '1 Item',
    );
    return '$_temp0';
  }

  @override
  String cwMaxItemsUpTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Display up to $count recent items',
      one: 'Display up to 1 recent item',
    );
    return '$_temp0';
  }

  @override
  String cwMaxItemsDefaultNote(String description) {
    return '$description • Default';
  }

  @override
  String get cwUnlimited => 'Unlimited';

  @override
  String get cwMaxItemsAll => 'Display all available items';

  @override
  String cwMaxItemsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get cwPlaybackProgressBar => 'Playback Progress Bar';

  @override
  String get cwEpisodeDetails => 'Episode & Video Details';

  @override
  String get cwShareWatchHistory => 'Share What I Watch With Our Other TVs';

  @override
  String get cwShareWatchHistoryDescription =>
      'What you watch shows in Continue Watching on your other TVs. Off: it stays on the TV you watched it on.';

  @override
  String cwBlockedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blocked',
      one: '1 blocked',
    );
    return '$_temp0';
  }

  @override
  String get cwManage => 'Manage';

  @override
  String get cwRestoreHiddenPrograms => 'Restore Hidden Programs';

  @override
  String cwHiddenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hidden',
      one: '1 hidden',
    );
    return '$_temp0';
  }

  @override
  String get cwHiddenProgramsRestored => 'All hidden programs restored';

  @override
  String get cwWatchNextAdbTitle => 'Watch Next Access (ADB Required)';

  @override
  String get cwWatchNextAdbMessage =>
      'Android TV requires the READ_WRITE_WATCH_NEXT_PROGRAMS permission for launchers to read and display Continue Watching rows from installed apps.\n\nTo grant this permission, connect your TV via ADB and run:';

  @override
  String get appsNoApplicationsFound => 'No applications found';

  @override
  String get appDetailsAddToFavorites => 'Add to Favorites';

  @override
  String get appDetailsRemoveFromFavorites => 'Remove from Favorites';

  @override
  String get appDetailsAddToCategory => 'Add to Category';

  @override
  String get sectionsCustomOption => 'Custom...';

  @override
  String get sectionsSelectName => 'Select a name';

  @override
  String get sectionsCustomName => 'Custom Name';

  @override
  String get sectionsSortLastUsed => 'Last Used';

  @override
  String get sectionsReorderHint =>
      'Select with ◄ / ► then use ▲ / ▼ to reorder';

  @override
  String get inputsNoneDetected => 'No inputs detected';

  @override
  String get notifClearAll => 'Clear All';

  @override
  String get notifAllCaughtUp => 'All caught up!';

  @override
  String notifBlockAppNotifications(String app) {
    return 'Block Notifications ($app)';
  }

  @override
  String notifOpenApp(String app) {
    return 'Open $app';
  }

  @override
  String get notifAccessAdbTitle => 'Notification Access (ADB Required)';

  @override
  String get notifAccessAdbMessage =>
      'Android TV does not provide a system settings screen for \"Notification Access\" (listening to notifications from other apps).\n\nNote: Enabling \"Show notifications\" in TV App Settings only controls outgoing notifications from this app, not Notification Access.\n\nTo grant Notification Access, connect your TV via ADB and run:';

  @override
  String get notifOpenAppInfo => 'Open App Info';

  @override
  String get notifOverlayPermissionTitle => 'Overlay Permission';

  @override
  String get notifOverlayAdbMessage =>
      'On this device, the Overlay Permission settings screen could not be opened automatically.\n\nTo enable overlay popups, grant permission manually via ADB from a computer connected to the TV:';

  @override
  String blockedNotificationsHeading(int count) {
    return 'Blocked Apps ($count)';
  }

  @override
  String get backupShareText => 'Hearth Backup';

  @override
  String get backupShareFailedTitle => 'Share Failed';

  @override
  String backupShareFailed(String error) {
    return 'Failed to share backup: $error';
  }

  @override
  String get backupExportSuccessTitle => 'Export Success';

  @override
  String get backupExportFailedTitle => 'Export Failed';

  @override
  String get backupImportSuccessTitle => 'Import Success';

  @override
  String get backupImportFailedTitle => 'Import Failed';

  @override
  String get backupImport => 'Import';

  @override
  String backupLoadError(String error) {
    return 'Error loading backups: $error';
  }

  @override
  String get backupNoFiles => 'No backup files found.';

  @override
  String backupFileDetails(String date, String size) {
    return '$date ($size)';
  }

  @override
  String backupSizeBytes(String size) {
    return '$size B';
  }

  @override
  String backupSizeKilobytes(String size) {
    return '$size KB';
  }

  @override
  String backupSizeMegabytes(String size) {
    return '$size MB';
  }

  @override
  String get updateCheckForUpdatesTitle => 'Check for Updates';

  @override
  String updateCurrentVersion(String version) {
    return 'Current version: $version';
  }

  @override
  String get updateChecking => 'Checking GitHub for a new release…';

  @override
  String get updateUpToDate => 'You\'re on the latest version.';

  @override
  String updateVersionAvailable(String version) {
    return 'Version $version is available';
  }

  @override
  String updateDownloading(String percent) {
    return 'Downloading… $percent%';
  }

  @override
  String get updateDownloadedHint =>
      'Downloaded. If the installer didn\'t open, your device may need\n\"Install unknown apps\" permission granted for Hearth.';

  @override
  String get updateSomethingWentWrong => 'Something went wrong';

  @override
  String get updateDownloadAndInstall => 'Download & Install';

  @override
  String get updateRetryInstall => 'Retry Install';

  @override
  String get updateCheckAgain => 'Check Again';

  @override
  String get updatesInstallPermissionTitle => 'Allow Hearth to install apps';

  @override
  String get updatesInstallPermissionMessage =>
      'On the next screen, find Hearth and turn it on, then press Back. The install continues when you\'re back here.';

  @override
  String get updatesOpenSettings => 'Open Settings';

  @override
  String get updatesCheckFailed => 'Couldn\'t check for updates';

  @override
  String get updatesInstallerNotStarted => 'The installer didn\'t start';

  @override
  String get updatesCheckForUpdates => 'Check for updates';

  @override
  String get updatesAutoUpdate => 'Update automatically';

  @override
  String get updatesAutoUpdateDescription =>
      'Hearth checks daily and installs updates to apps it installed, when they\'re not in use, and to itself while the TV is off. They wait while a kids profile is in use (a week at most); an update you install from this page doesn\'t wait';

  @override
  String get updatesIncludePrereleases => 'Include pre-releases';

  @override
  String get updatesIncludePrereleasesDescription =>
      'Early test builds of Hearth and HearthTube. They may be unfinished.';

  @override
  String get updatesFooter =>
      'Installed from each app\'s GitHub releases. After Hearth installs or updates an app once, its updates install without asking, and the app leaves updating to Hearth.';

  @override
  String get updatesChecking => 'Checking…';

  @override
  String get updatesInstall => 'Install';

  @override
  String updatesUpdateTo(String version) {
    return 'Update to $version';
  }

  @override
  String get updatesUpToDate => 'Up to date';

  @override
  String updatesDownloadingPercent(int percent) {
    return 'Downloading $percent%';
  }

  @override
  String get updatesInstalling => 'Installing…';

  @override
  String get updatesError => 'Error';

  @override
  String updatesDescriptionWithVersion(String description, String version) {
    return '$description · $version';
  }

  @override
  String get aboutDescription =>
      'A private, family-friendly launcher for Google TV, with Google TV profiles and Home Assistant built in. Ad-free and tracker-free.';

  @override
  String get aboutHearthOnGitHub => 'Hearth on GitHub';

  @override
  String get aboutLicense =>
      'Free software under the GNU GPL v3, like the projects it builds on.';

  @override
  String aboutIncludesCode(String projects) {
    return 'Includes code from $projects.';
  }

  @override
  String get profilePinRow => 'Profile PIN';

  @override
  String get profilePinNone => 'None';

  @override
  String get profilePinSaved => 'Saved';

  @override
  String get profilePinRejected => 'Saved — not accepted last time';

  @override
  String get profilePinPaused => 'Saved — paused (the app changed)';

  @override
  String get profilePinGaveUp => 'Saved — not accepted twice; save it again';

  @override
  String get pinConsentTitle => 'Before Hearth types PINs for you';

  @override
  String pinConsentBody(String app) {
    return 'Hearth will operate $app for you: it reads the app’s profile screen and types this PIN on its keypad, behind a card. The PIN stays on this TV, encrypted, and you can remove it here at any time; turning Profile Pairing off stops all of it. In an adult’s profile, Hearth types it only once that profile has its own Google TV PIN. Streaming services’ terms may not allow an app to do this for you.';
  }

  @override
  String get pinConsentAgree => 'Continue';

  @override
  String get pinTypingSwitch => 'Type saved PINs';

  @override
  String get pinTypingSwitchOff => 'Off: the apps ask for their PINs as usual';

  @override
  String get pinLogTitle => 'Recent PIN entries';

  @override
  String get pinLogEmpty => 'None yet';

  @override
  String get pinLogAccepted => 'Accepted';

  @override
  String get pinLogRejected => 'Not accepted';

  @override
  String get pinLogLockedOut => 'The app locked the profile';

  @override
  String get pinLogScreenChanged => 'Its PIN screen changed: paused';

  @override
  String get pinLogBroken => 'Stopped partway';

  @override
  String get pinLogNoScreen => 'No PIN asked';

  @override
  String get pinLogCancelled => 'Cancelled';

  @override
  String get pinPhoneSetupRow => 'Set up PINs on your phone';

  @override
  String get pinPhoneSetupScan =>
      'Scan with a phone on the same Wi-Fi and type the PINs there. They’re encrypted on the phone; the page only works while this is open.';

  @override
  String get approvalTitle => 'Unlock from my phone';

  @override
  String get approvalOn => 'On';

  @override
  String get approvalOff => 'Off';

  @override
  String get approvalNeedsHa => 'Needs Home Assistant';

  @override
  String get approvalNeedsHaBody =>
      'Your phone asks you to allow a switch to your profile through Home Assistant’s phone app. Set up Home Assistant in Settings first, with its phone app on your phone.';

  @override
  String get approvalSwitch =>
      'Ask my phone when someone switches to my profile';

  @override
  String get approvalPhone => 'Phone';

  @override
  String get approvalPhoneNone => 'Not chosen';

  @override
  String approvalPhoneFromHa(String phones) {
    return '$phones (from Home Assistant)';
  }

  @override
  String approvalPhoneUseHa(String phones) {
    return 'My phones in Home Assistant ($phones)';
  }

  @override
  String get approvalPhonePick => 'Which phone asks?';

  @override
  String get approvalNoPhones =>
      'Home Assistant has no phone with its app signed in yet.';

  @override
  String get approvalPin => 'My Google TV PIN';

  @override
  String get approvalPinSubtitle =>
      'Hearth enters it on Google TV’s PIN screen once you allow it on your phone. It stays on this TV, encrypted.';

  @override
  String get approvalTest => 'Send a test notification';

  @override
  String get approvalTestSent => 'Sent. Check the phone.';

  @override
  String get approvalTestFailed =>
      'Couldn’t send it: check that Home Assistant is reachable.';

  @override
  String get approvalFooter =>
      'When Google TV asks for your PIN to open your profile, your phone gets Allow and Deny. Allow, and Hearth enters the PIN; the PIN can always be typed with the remote too. Turn the Google TV PIN on for your profile first. These choices follow you to the household’s other TVs.';

  @override
  String profilePinUnsupported(String app) {
    return 'Hearth can’t type PINs in $app yet';
  }

  @override
  String profilePinEnterTitle(String profile, String app) {
    return '$profile’s PIN in $app';
  }

  @override
  String profilePinEnterSubtitle(String app) {
    return 'Hearth types it behind the “logging in as” card when $app asks. It stays on this TV, encrypted, and is never shown.';
  }

  @override
  String profilePinNeedsParentPin(
    String settings,
    String profiles,
    String parentPin,
  ) {
    return 'Set a parent PIN first ($settings → $profiles → $parentPin): saving a profile’s PIN needs it.';
  }

  @override
  String get profilePinSaveFailed => 'Couldn’t save the PIN.';

  @override
  String get streamingPinsTitle => 'Streaming app PINs';

  @override
  String get streamingPinsNone =>
      'None of the apps Hearth can type PINs in is installed.';

  @override
  String get profileLockNow => 'Lock now';

  @override
  String get profileLockOnSleep => 'Log out when the TV sleeps';

  @override
  String get profileLockEveryTime => 'Every time';

  @override
  String profileLockAfterMinutes(int minutes) {
    return 'After $minutes min asleep';
  }

  @override
  String get profileLockNeedsGoogleLock =>
      'Opens Google TV\'s profile chooser as the TV goes to sleep, kids profiles too, so whoever turns it on next picks who\'s watching and a profile with a PIN asks for it. Leaving a kids profile is still up to Google TV\'s kids lock.';

  @override
  String aboutTvName(String name) {
    return 'This TV: $name';
  }

  @override
  String get aboutWallpaperPhoto => 'WALLPAPER PHOTO';

  @override
  String get updateErrorWrongApp =>
      'This download isn\'t an update for this Hearth';

  @override
  String get notifOpen => 'Open';

  @override
  String get notifOpenHint => 'OK: Open · Left: Dismiss · Right: More';

  @override
  String get tvPowerGoogleTvHome => 'Use Google TV\'s home';

  @override
  String get tvPowerGoogleTvHomeNote =>
      'Hearth stays out of the way until you press the Home button, which opens Hearth and turns this off, or you turn it off here.';

  @override
  String get setupFlowFinishLater => 'Finish later';

  @override
  String get setupFlowStripEssentials => 'Essentials';

  @override
  String get setupFlowWelcomeTitle => 'Welcome to Hearth TV';

  @override
  String get setupFlowWelcomeBody =>
      'A home screen for the whole family: your apps, what you were watching, and the right profile in every streaming app.';

  @override
  String get setupFlowWelcomeTime => 'Takes about 5 minutes. Skip anything.';

  @override
  String get setupFlowGetStarted => 'Get started';

  @override
  String get setupFlowSetUpLater => 'Set up later';

  @override
  String get setupFlowRestoreLink => 'Restore from a backup';

  @override
  String get setupFlowHomeButtonTitle => 'Make the Home button open Hearth';

  @override
  String get setupFlowHomeButtonBody =>
      'Google TV keeps its own home on the Home button. One switch in Android\'s settings fixes that, and also lets Hearth:';

  @override
  String get setupFlowHomeButtonPoint1 =>
      'follow profile switches and kids\' bedtime';

  @override
  String get setupFlowHomeButtonPoint2 =>
      'show pop-ups and turn the TV off when idle';

  @override
  String get setupFlowOnNextScreen => 'On the next screen:';

  @override
  String get setupFlowStepServices => 'Scroll down to Services';

  @override
  String setupFlowStepSelect(String name) {
    return 'Select \"$name\"';
  }

  @override
  String get setupFlowStepEnable => 'Turn on Enable, then OK';

  @override
  String get setupFlowComesBack =>
      'Hearth comes back by itself when it\'s on. If Google TV asks who\'s watching, choose yourself.';

  @override
  String get setupFlowOpenAccessibility => 'Open Accessibility';

  @override
  String get setupFlowHomeButtonDone => 'The Home button now opens Hearth';

  @override
  String get setupFlowNotOnYetTitle => 'It\'s not on yet';

  @override
  String get setupFlowNotOnYetBody =>
      'Try again, or skip and do it later in Settings.';

  @override
  String get setupFlowStuckTitle => 'It\'s on but not running';

  @override
  String get setupFlowStuckBody =>
      'Android lists it as on, but it isn\'t running. Turn it off and on again.';

  @override
  String get setupFlowSkipHomeButtonTitle => 'Skip the Home button?';

  @override
  String get setupFlowSkipHomeButtonBody =>
      'Without it, the Home button opens Google TV, and Hearth can\'t tell when a kids profile is in use.';

  @override
  String get setupFlowSkipAnyway => 'Skip anyway';

  @override
  String get setupFlowSkip => 'Skip';

  @override
  String get setupFlowNext => 'Next';

  @override
  String get setupFlowLostTitle => 'The update turned the Home button off';

  @override
  String get setupFlowLostBody =>
      'Android switches it off after some updates. Turn it back on in one step.';

  @override
  String get setupFlowBlockedTitle => 'Android blocked this switch';

  @override
  String get setupFlowBlockedBody =>
      'If the switch was grey, it\'s because Hearth was installed from a downloaded file. The TV has no setting to allow it.';

  @override
  String get setupFlowBlockedComputer => 'With a computer:';

  @override
  String get setupFlowBlockedComputerThen =>
      'Then turn the switch on. Hearth notices on its own.';

  @override
  String get setupFlowBlockedSelfFixBody =>
      'Debugging is on, so Hearth can fix it itself. The TV will ask \"Allow debugging?\": choose Always allow, and Hearth will unblock its switch and turn it on.';

  @override
  String get setupFlowSkipForNow => 'Skip for now';

  @override
  String get setupFlowBlockedSkipLine =>
      'Apps, search and Continue Watching still work. The Home button, profiles, pop-ups and the sleep timer don\'t.';

  @override
  String get setupFlowLetHearthFix => 'Let Hearth fix it';

  @override
  String get setupFlowFixConfirmBody =>
      'Hearth will run this on the TV, through its own debugging connection:';

  @override
  String get setupFlowFixConfirmApproval =>
      'The first time, the TV asks \"Allow debugging?\". Choose Always allow. It only changes Hearth\'s own permissions.';

  @override
  String get setupFlowFixRun => 'Run it';

  @override
  String get setupFlowFixWaiting =>
      'Working on it. If the TV asks \"Allow debugging?\", choose Always allow.';

  @override
  String get setupFlowFixFailedTitle => 'Hearth couldn\'t do it';

  @override
  String get setupFlowFixFailedBody =>
      'Hearth couldn\'t reach the TV\'s debugging. If the TV asked \"Allow debugging?\", choose Always allow and try again. Debugging must stay on in Developer options.';

  @override
  String get setupFlowHomeAppTitle => 'Make Hearth TV your home app';

  @override
  String get setupFlowHomeAppBody =>
      'Android will show a list of home apps. Choose Hearth TV. It keeps kids profiles from blocking Hearth TV.';

  @override
  String get setupFlowChooseHearth => 'Choose Hearth TV';

  @override
  String get setupFlowHomeAppDone => 'Hearth TV is your home app';

  @override
  String get setupFlowNotChosenTitle => 'Not chosen yet';

  @override
  String get setupFlowFinishTitle => 'Hearth TV is ready';

  @override
  String setupFlowFinishBody(String where) {
    return 'Anything you skipped is in Settings, and you can run this again from $where.';
  }

  @override
  String get setupFlowFinishOn => 'On';

  @override
  String get setupFlowFinishLaterHeading => 'Set up later, in Settings';

  @override
  String get setupFlowFinishMore =>
      'More in Settings: remote buttons, sections, notifications and backup.';

  @override
  String get setupFlowGoHome => 'Go to my home';

  @override
  String get setupHearthTitle => 'Set up Hearth TV';

  @override
  String get setupRunAgain => 'Run setup again';

  @override
  String get setupCardFamily => 'Your family';

  @override
  String get setupCardWatching => 'Watching';

  @override
  String setupChipLeft(int count) {
    return 'Finish setting up · $count left';
  }

  @override
  String get setupChipFix => 'Home button needs a fix';

  @override
  String get setupChipHideTitle => 'Hide this reminder?';

  @override
  String setupChipHideBody(String where) {
    return 'You can still run setup from $where.';
  }

  @override
  String get setupChipHide => 'Hide';

  @override
  String get setupFlowCardIncluded => 'What\'s included';

  @override
  String get setupFlowCardNeeds => 'What it needs';

  @override
  String get setupFlowTurnOn => 'Turn on';

  @override
  String get setupFlowNeedsQuestion => 'One question from Android';

  @override
  String get setupFlowNeedsOneSwitch => 'One switch in Android\'s settings';

  @override
  String get setupFlowNeedsAboutAMinute => 'About a minute';

  @override
  String get setupFlowWatchingBenefit =>
      'Pick up where you left off, and see what\'s playing.';

  @override
  String get setupFlowWatchingIncluded1 =>
      'Continue Watching on the home screen';

  @override
  String get setupFlowWatchingIncluded2 => 'Notifications and what\'s playing';

  @override
  String get setupFlowSearchWorks =>
      'Search already works: press Search on the home screen.';

  @override
  String get setupFlowContinueBody =>
      'Show what you were watching in your apps on the home screen. Android will ask once; choose Allow.';

  @override
  String get setupFlowContinueDone => 'Continue Watching is on';

  @override
  String get setupFlowContinueDeniedTitle => 'Android didn\'t allow it';

  @override
  String setupFlowContinueDeniedBody(String where) {
    return 'You can turn it on later in $where.';
  }

  @override
  String get setupFlowNotificationsTitle => 'What\'s playing and notifications';

  @override
  String setupFlowNotificationsBody(String name) {
    return 'See your notifications and what\'s playing. On the next screen, select \"$name\" and allow it.';
  }

  @override
  String get setupFlowNotificationsDone => 'Notifications are on';

  @override
  String get setupFlowTvTitle => 'Turn the TV off when nobody\'s watching?';

  @override
  String get setupFlowTvBody =>
      'After this long with no remote presses. Playing video or music counts as watching.';

  @override
  String get setupFlowTvNeedsHomeButton =>
      'This needs the Home button switch from the first steps: without it Hearth can\'t tell when the remote is used.';

  @override
  String get setupFlowStartOnBoot => 'Start Hearth when the TV starts';

  @override
  String get setupFlowScreensaver => 'Choose screensaver photos';

  @override
  String get setupFlowUpdatesBenefit =>
      'Hearth keeps itself and its companion apps up to date.';

  @override
  String get setupFlowUpdatesIncluded1 => 'Hearth updates itself';

  @override
  String get setupFlowUpdatesIncluded2 =>
      'HearthTube, a YouTube app made for Hearth';

  @override
  String get setupFlowInstallTitle => 'Allow Hearth TV to install updates';

  @override
  String get setupFlowInstallBody =>
      'On the next screen, find Hearth TV and turn it on, then press Back.';

  @override
  String get setupFlowInstallDone => 'Hearth can install updates';

  @override
  String get setupFlowTubeTitle => 'Install HearthTube?';

  @override
  String get setupFlowTubeBody =>
      'A YouTube app made for Hearth: it follows your profiles, the clock style and kids\' bedtime.';

  @override
  String get setupFlowTubeInstalled => 'HearthTube is installed';

  @override
  String get setupCardHome => 'Your home';

  @override
  String get setupFlowLookTitle => 'Pick a look';

  @override
  String setupFlowLookBody(String where) {
    return 'Each one shows behind this card as you move to it. You can change any part later in $where.';
  }

  @override
  String get setupFlowLookOtherTitle => 'Pick a look for your home';

  @override
  String get setupFlowLookOtherBody =>
      'Each profile has its own home. Choose how yours looks.';

  @override
  String get setupLookHearth => 'Hearth TV';

  @override
  String get setupLookPhoto => 'Photo of the day';

  @override
  String get setupLookCalmDark => 'Calm dark';

  @override
  String get setupLookBold => 'Bold';

  @override
  String get setupFlowLookNow => 'Now';

  @override
  String get setupFlowLookUse => 'Use this look';

  @override
  String get setupFlowLookKeep => 'Keep current';

  @override
  String get setupFlowLookCustomize => 'Customize';

  @override
  String get setupFlowWeatherTitle => 'Show the weather?';

  @override
  String get setupFlowWeatherBody =>
      'Choose your town. Only its location is sent, to Open-Meteo; no account.';

  @override
  String get setupFlowWeatherChoose => 'Choose town';

  @override
  String get setupFlowWeatherDone => 'The weather shows in the top bar';

  @override
  String get setupFlowFamilyBenefit =>
      'Streaming apps open on the right person, and kids can\'t change Hearth.';

  @override
  String get setupFlowFamilyIncluded1 =>
      'A parent PIN, so kids can\'t change Hearth';

  @override
  String get setupFlowFamilyIncluded2 =>
      'The right profile in Netflix, Disney+, Apple TV, Max and Paramount+';

  @override
  String get setupFlowFamilyIncluded3 => 'Hearth kept on your kids profiles';

  @override
  String get setupFlowNeedsPin => 'Four digits you choose';

  @override
  String get setupFlowNeedsTwoMinutes => 'About 2 minutes';

  @override
  String get setupFlowPinTitle => 'Choose a parent PIN';

  @override
  String get setupFlowPinBody =>
      'Kids need it to change Hearth. Pick four digits a child won\'t guess.';

  @override
  String get setupFlowPinChoose => 'Choose PIN';

  @override
  String get setupFlowPinDone => 'The parent PIN is set';

  @override
  String get setupFlowPairingTitle =>
      'Pick the right profile in streaming apps';

  @override
  String setupFlowPairingBody(String name) {
    return 'Hearth chooses each person\'s profile in Netflix, Disney+, Apple TV, Max and Paramount+. It needs one more switch on the same Android screen: \"$name\".';
  }

  @override
  String get setupFlowPairingDone => 'Profile Pairing is on';

  @override
  String get setupFlowPairingDoneBody =>
      'Hearth matches names by itself: \"Alex\" goes with \"Alex Morgan\". Each app\'s profiles appear after its \"Who\'s watching?\" screen has shown once.';

  @override
  String get setupFlowCheckPairings => 'Check pairings';

  @override
  String get setupFlowVoiceTitle => 'One more step for Netflix';

  @override
  String setupFlowVoiceBody(String name) {
    return 'Netflix reads its profile screen aloud, so Hearth listens through its own voice. On the next screen, under Preferred engine, choose \"$name\", then OK. Other apps keep Google\'s voice.';
  }

  @override
  String get setupFlowVoiceDone => 'Hearth voice is on';

  @override
  String get setupFlowHouseholdTitle => 'Sync with your other TVs';

  @override
  String get setupFlowHouseholdBody =>
      'TVs in a household keep everyone\'s looks, home layouts, streaming profiles and saved PINs in step, so anyone who switches TVs picks up where they left off. They talk over your home network, encrypted. Start one here; each TV you set up later offers to join it.';

  @override
  String get setupFlowHouseholdStart => 'Start a household';

  @override
  String get setupFlowHouseholdDone =>
      'This TV has a household. Each TV you set up later offers to join it, or on one you have already, open Settings > Family > Household sync and choose Join the household.';

  @override
  String setupFlowHouseholdFound(String names) {
    return 'Your other TVs are in a household: $names. Join it, and everyone\'s looks, home layouts, streaming profiles and saved PINs come to this TV. Someone allows it in the notification Bell on one of those TVs.';
  }

  @override
  String get setupFlowHouseholdLooking => 'Looking for your other TVs…';

  @override
  String get setupFlowFinishHousehold => 'In step with your other TVs';

  @override
  String get setupFlowAdSandboxDebug =>
      'Hearth needs the TV\'s debugging switch to do it. On the next screen, select \"Android TV OS build\" seven times. Then in Settings > System > Developer options, turn on USB debugging, and come back. Leave it on, so Hearth can keep ad tracking off.';

  @override
  String get setupFlowAdSandboxDebugUsb =>
      'Hearth needs the TV\'s USB debugging switch to do it. On the next screen, turn on USB debugging, and come back. Leave it on, so Hearth can keep ad tracking off.';

  @override
  String get setupFlowHouseholdJoinTitle => 'Join your other TVs';

  @override
  String get setupFlowHouseholdJoined =>
      'This TV is in the household now. Everyone\'s looks and settings arrive from your other TVs in a moment.';

  @override
  String get setupFlowAdSandboxBody =>
      'Google can learn what you like from the apps you use on this TV and use it for ads. Hearth turns that off for everyone on this TV and keeps it off. You can change this in Settings > System.';

  @override
  String get setupFlowAdSandboxDone =>
      'Ad tracking is off, and Hearth keeps it off.';

  @override
  String get setupFlowKidsTitle => 'Keep Hearth on your kids profiles';

  @override
  String get setupFlowKidsBody =>
      'Google TV removes apps it didn\'t install from kids profiles each time they start. Hearth can protect itself and HearthTube there. Each child gets one Family Link \"app added\" notice; undo anytime in Settings.';

  @override
  String get setupFlowKidsApprove =>
      'The TV will ask \"Allow debugging?\". Tick Always allow, then Allow. You only do this once.';

  @override
  String get setupFlowKidsAdd => 'Add to their profiles';

  @override
  String get setupFlowKidsDone => 'Hearth is on your kids profiles';

  @override
  String get setupFlowKidsKeepDebugging =>
      'Leave debugging on: Hearth needs it again for a new kids profile, and to take itself off them later.';

  @override
  String get setupFlowDebugTitle => 'Turn on debugging first';

  @override
  String get setupFlowDebugBody =>
      'Hearth needs the TV\'s debugging switch to set up the kids profiles. On the next screen, select \"Android TV OS build\" seven times. Then in Settings > System > Developer options, turn on USB debugging, and come back. Leave it on: Hearth needs it again for a new kids profile.';

  @override
  String get setupFlowDebugOpen => 'Open About';

  @override
  String get setupFlowDebugUsbBody =>
      'Developer options are on, but the USB debugging switch is off. Hearth needs it to set up the kids profiles, and Wireless debugging alone isn\'t enough. On the next screen, turn on USB debugging, and come back. Leave it on: Hearth needs it again for a new kids profile.';

  @override
  String get setupFlowDebugUsbOpen => 'Open Developer options';

  @override
  String get setupCardSmartHome => 'Smart home';

  @override
  String get setupFlowHaBenefit =>
      'Doorbell and other alerts on the TV, and your Home Assistant dashboard one press away.';

  @override
  String get setupFlowHaIncluded1 => 'Doorbell and other alerts over any app';

  @override
  String get setupFlowHaIncluded2 => 'Your dashboard, one press away';

  @override
  String get setupFlowHaIncluded3 => 'What\'s on, sent to Home Assistant';

  @override
  String get setupFlowNeedsPhone => 'A phone on the same Wi-Fi';

  @override
  String get setupFlowNeedsFewMinutes => 'A few minutes';

  @override
  String get setupFlowHaUse => 'I use Home Assistant';

  @override
  String get setupFlowHaAlertsTitle => 'Home Assistant alerts';

  @override
  String setupFlowHaAlertsBody(String ip) {
    return 'In Home Assistant, add \"Notifications for Android TV / Fire TV\" with this TV\'s address: $ip. Then send a test.';
  }

  @override
  String get setupFlowHaAlertsDone => 'Alerts are on';

  @override
  String get setupFlowHaDashboardTitle => 'Your dashboard on the TV';

  @override
  String get setupFlowHaDashboardBody =>
      'Scan with your phone, paste your Home Assistant address and a token, then Send. Use a Home Assistant user made for the TV, not an admin.';

  @override
  String get setupFlowHaDashboardDone => 'Your dashboard is set up';

  @override
  String get setupFlowHaStatusTitle => 'Tell Home Assistant what\'s on';

  @override
  String get setupFlowHaStatusBody =>
      'Pair the TV with Hearth in Home Assistant: it tells Home Assistant what\'s playing and the active profile, and takes each kid\'s limits from there. Pairing one TV pairs the others in your household too.';

  @override
  String get setupFlowHaStatusNoWebhook =>
      'The phone didn\'t send a webhook ID. Fill in the last box on the page.';

  @override
  String get setupFlowHaStatusDone => 'The TV tells Home Assistant what\'s on';

  @override
  String setupChipNewOne(String feature) {
    return 'New in Hearth: $feature';
  }

  @override
  String setupChipNewMany(int count) {
    return 'New in Hearth · $count';
  }

  @override
  String get setupFlowKidsNotAll => 'Hearth isn\'t on every kids profile yet';

  @override
  String get setupFlowLeaveAsIs => 'Leave it as it is';

  @override
  String get setupFlowSetUpMissing => 'Set up what\'s missing';

  @override
  String get setupFlowChooseAgain => 'Choose again';

  @override
  String get weatherForecastHourly => 'Hourly';

  @override
  String get weatherForecastDaily => 'Daily';

  @override
  String get weatherForecastShowDaily => 'OK: daily';

  @override
  String get weatherForecastShowHourly => 'OK: hourly';

  @override
  String get weatherForecastNow => 'Now';

  @override
  String get weatherForecastToday => 'Today';

  @override
  String get weatherForecastNone => 'The forecast isn\'t in yet';

  @override
  String get youTubeLimitTitle => 'YouTube time per day';

  @override
  String get youTubeLimitNone => 'No limit';

  @override
  String youTubeLimitMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get youTubeLimitHint =>
      'For this profile, in HearthTube. With Home Assistant set up, a limit it shares with your other devices counts too.';

  @override
  String get haPanelProfileDashboard => 'Dashboard for this profile';

  @override
  String get haPanelProfileDashboardTv => 'Same as the TV\'s';

  @override
  String get haPanelChooseDashboard => 'Choose a dashboard';

  @override
  String haPanelChooseView(String dashboard) {
    return 'Which view of $dashboard?';
  }

  @override
  String get haPanelFirstView => 'Its first view';

  @override
  String get haPanelDashboardsError =>
      'Couldn\'t get the dashboards from Home Assistant. Check the address and token below.';

  @override
  String get calendar => 'Calendar';

  @override
  String get calendarRestOfToday => 'Rest of today';

  @override
  String get calendarShowWeek => 'OK: next 7 days';

  @override
  String get calendarNothingToday => 'Nothing else today';

  @override
  String get calendarNoTitle => '(No title)';

  @override
  String get calendarAllDay => 'All day';

  @override
  String get calendarNow => 'Now';

  @override
  String calendarUntil(String time) {
    return 'until $time';
  }

  @override
  String get calendarTomorrow => 'Tomorrow';

  @override
  String calendarMore(int count) {
    return '+$count more';
  }

  @override
  String calendarNextDays(int days) {
    return 'Next $days days';
  }

  @override
  String calendarNothingWeek(int days) {
    return 'Nothing on in the next $days days';
  }

  @override
  String get calendarsTitle => 'Calendars';

  @override
  String get calendarsHelp =>
      'The calendars turned on here show when the date and time at the top right have focus: what\'s left of today, and OK for the next 7 days. Each profile chooses its own.';

  @override
  String get calendarsLoading => 'Reading the calendars…';

  @override
  String get calendarsAllow => 'Allow calendar access';

  @override
  String get calendarsAccessHelp =>
      'Hearth can show this profile\'s Google calendars that are synced to the TV. It only reads them, and nothing leaves the TV.';

  @override
  String calendarsKidsAccess(String place) {
    return 'Hearth can\'t read this profile\'s calendars yet. A parent can allow it with Fix in $place.';
  }

  @override
  String get calendarsDenied =>
      'Calendar access is turned off. Allow it in Android\'s settings: Apps > Hearth > Permissions.';

  @override
  String get calendarsWaiting => 'Waiting for this profile\'s calendars…';

  @override
  String get calendarsNone =>
      'This profile has no Google calendars synced to the TV.';

  @override
  String get haCalendarsTitle => 'Calendars';

  @override
  String get haCalendarsLoading => 'Asking Home Assistant for its calendars…';

  @override
  String haCalendarsNotSetUp(String place) {
    return 'Home Assistant isn\'t set up on this TV yet. Add its address and token in $place.';
  }

  @override
  String get haCalendarsError =>
      'Couldn\'t get the calendars from Home Assistant. Check its address and token.';

  @override
  String get haCalendarsNone => 'Home Assistant has no calendars.';

  @override
  String get haCalendarsHelp =>
      'The calendars turned on here show when the date and time at the top right have focus: what\'s left of today, and OK for the next 7 days. Each profile chooses its own.';

  @override
  String get dataUsageToday => 'Today';

  @override
  String get dataUsageThisWeek => 'This week';

  @override
  String get dataUsageThisMonth => 'This month';

  @override
  String get dataUsageShowToday => 'OK: today';

  @override
  String get dataUsageShowWeek => 'OK: this week';

  @override
  String get dataUsageShowMonth => 'OK: this month';

  @override
  String dataUsageOnThisTv(String amount) {
    return '$amount on this TV';
  }

  @override
  String get dataUsageAndroid => 'Android system';

  @override
  String get dataUsageEverythingElse => 'Everything else';

  @override
  String get dataUsageNone => 'No data used yet';

  @override
  String get dataUsageNoInternet => 'No internet';

  @override
  String get dataUsageWifi => 'Wi-Fi';

  @override
  String get dataUsageEthernet => 'Ethernet';

  @override
  String get dataUsageMobile => 'Mobile data';

  @override
  String get dataUsageNotConnected => 'Not connected';

  @override
  String get dataUsageVpnOn => 'VPN on';

  @override
  String get dataUsageEthernetNotCounted =>
      'Android doesn\'t count data over Ethernet';

  @override
  String get haNativeNotSetUp => 'Home Assistant panel isn\'t set up';

  @override
  String haNativeNotSetUpDetail(String place) {
    return 'Add the Home Assistant address and an access token in $place.';
  }

  @override
  String get haNativeUnreachable => 'Can\'t reach Home Assistant';

  @override
  String get haNativeLoading => 'Loading the dashboard…';

  @override
  String get haNativeEmpty => 'Nothing on this dashboard can be shown here';

  @override
  String get haTimeNow => 'now';

  @override
  String haTimeIn(String span) {
    return 'in $span';
  }

  @override
  String haTimeAgo(String span) {
    return '$span ago';
  }

  @override
  String haSpanMinutes(int count) {
    return '$count min';
  }

  @override
  String haSpanHours(int count) {
    return '$count h';
  }

  @override
  String haSpanDays(int count) {
    return '$count d';
  }

  @override
  String get haControlLower => 'Lower';

  @override
  String get haControlRaise => 'Raise';

  @override
  String get haControlLow => 'Low';

  @override
  String get haControlHigh => 'High';

  @override
  String get haControlVolume => 'Volume';

  @override
  String get haControlBrightness => 'Brightness';

  @override
  String get haControlPrevious => 'Previous';

  @override
  String get haControlPlay => 'Play';

  @override
  String get haControlPause => 'Pause';

  @override
  String get haControlStop => 'Stop';

  @override
  String get haControlNext => 'Next';

  @override
  String get haControlTurnOn => 'Turn on';

  @override
  String get haPanelFullDashboard => 'Show the full dashboard instead';

  @override
  String get haPanelFullDashboardDetail =>
      'Home Assistant\'s own page. The remote can\'t reach its controls.';

  @override
  String get weatherSummaryTonight => 'Tonight';

  @override
  String get weatherForecastShowSummary => 'OK: summary';

  @override
  String weatherSummaryHighLow(String high, String low) {
    return 'High $high · Low $low';
  }

  @override
  String weatherSummaryLow(String low) {
    return 'Low $low';
  }

  @override
  String weatherSummaryPrecip(String percent) {
    return '$percent% chance of rain or snow';
  }

  @override
  String weatherSummaryNow(String temp) {
    return 'Now $temp';
  }

  @override
  String weatherSummaryTomorrowHigh(String high) {
    return 'Tomorrow: high $high';
  }

  @override
  String get weatherConditionClear => 'Clear';

  @override
  String get weatherConditionPartlyCloudy => 'Partly cloudy';

  @override
  String get weatherConditionCloudy => 'Cloudy';

  @override
  String get weatherConditionRain => 'Rain';

  @override
  String get weatherConditionSnow => 'Snow';

  @override
  String get weatherConditionStorm => 'Thunderstorms';

  @override
  String get weatherConditionFog => 'Fog';

  @override
  String get weatherConditionWind => 'Windy';

  @override
  String contentPinRow(String app) {
    return '$app content PIN';
  }

  @override
  String get contentPinRowHint =>
      'Typed only in adults’ profiles that have a Google TV PIN lock';

  @override
  String contentPinEnterSubtitle(String app) {
    return 'The PIN $app asks for when a title starts. Hearth types it only in an adult’s profile that has its own Google TV PIN lock, never in a kids profile. It stays on this TV, encrypted, and is never shown.';
  }

  @override
  String get setupFlowHaNowPlayingTitle =>
      'Share what\'s playing in HearthTube?';

  @override
  String get setupFlowHaNowPlayingBody =>
      'HearthTube can tell Home Assistant the title and channel of the video playing, for your automations and dashboards. Without it, Home Assistant still knows that YouTube is playing, not what.';

  @override
  String get setupFlowHaNowPlayingYes => 'Share';

  @override
  String get setupFlowHaNowPlayingNo => 'Don\'t share';

  @override
  String get haShareNowPlaying => 'Share what\'s playing in HearthTube';

  @override
  String get haShareNowPlayingDetail =>
      'The video\'s title and channel, to Home Assistant';

  @override
  String get haShareBluetooth => 'Share Bluetooth with Home Assistant';

  @override
  String get haShareBluetoothDetail =>
      'Home Assistant hears nearby phones and watches through this TV, to know who\'s in the room';

  @override
  String get haShareBluetoothNeedsPermission =>
      'Needs permission on this TV: location and Bluetooth scanning';

  @override
  String get haShareBluetoothAllow => 'Allow Bluetooth sharing';

  @override
  String get haShareBluetoothBluetoothOff => 'Bluetooth is off on this TV';

  @override
  String get haShareBluetoothLocationOff =>
      'Location is off on this TV: Android finds no Bluetooth devices without it';

  @override
  String get haShareBluetoothStopped =>
      'Not running yet: it starts when Hearth TV is next on screen';

  @override
  String get haPairTitle => 'Pair with Home Assistant';

  @override
  String get haPairPaired => 'Paired';

  @override
  String get haPairNotPaired => 'Not paired';

  @override
  String get haPairIntro =>
      'With the Hearth integration in Home Assistant, this TV reports what it\'s doing and gets each profile\'s time limits, with no token or webhook. Install the integration and add it in Home Assistant first (Settings > Devices & services > Add integration > Hearth).';

  @override
  String get haPairStart => 'Pair';

  @override
  String get haPairCode =>
      'In Home Assistant, open Settings > Devices & services. Under Discovered, open this TV, check it shows the same code, and confirm.';

  @override
  String get haPairDone =>
      'Paired. This TV reports to Home Assistant\'s Hearth integration now, and gets its time limits from it.';

  @override
  String haPairIsPaired(String url) {
    return 'This TV is paired with Home Assistant at $url.';
  }

  @override
  String get haPairUnpair => 'Unpair';

  @override
  String get haPairUnpaired =>
      'Unpaired. To remove the TV from Home Assistant too, delete its device there.';

  @override
  String get haPairNoAddress => 'Enter Home Assistant\'s address first.';

  @override
  String get haPairNotSetUp =>
      'Home Assistant has the Hearth integration but no household yet. Add it there first (Settings > Devices & services > Add integration > Hearth).';

  @override
  String get haPairNoIntegration =>
      'Home Assistant answered, but the Hearth integration isn\'t installed there.';

  @override
  String get haPairUnreachable =>
      'Couldn\'t reach Home Assistant at that address.';

  @override
  String get haPairTryLater =>
      'Home Assistant has other requests waiting. Try again in a minute.';

  @override
  String get haPairNotLocal =>
      'Home Assistant only pairs TVs on the home network.';

  @override
  String get haPairFailed => 'Pairing didn\'t work. Try again.';

  @override
  String get haPairDenied => 'Home Assistant turned the request down.';

  @override
  String get haPairEnded =>
      'The request ended before it was confirmed. Try again.';

  @override
  String get appOutOfTimeBadge => '0 left';

  @override
  String appOutOfTimeLabel(String app) {
    return '$app, out of time';
  }

  @override
  String timeUpGroupPaused(String group) {
    return '$group is paused';
  }

  @override
  String timeUpGroupPausedReason(String group, String reason) {
    return '$group is paused: $reason';
  }

  @override
  String timeUpCategoryDone(String group, String left) {
    return '$group are done for today · $left left for other things';
  }

  @override
  String timeUpMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String timeUpHours(int hours) {
    return '$hours h';
  }

  @override
  String timeUpHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String timeUpForGroup(String group) {
    return 'Time\'s up for $group today';
  }

  @override
  String timeUpPaused(String reason) {
    return 'Screens paused: $reason';
  }

  @override
  String get timeUpPausedNoReason => 'Screens paused for now';

  @override
  String get timeUpBedtime => 'It\'s bedtime';

  @override
  String get timeUpSchoolTime => 'It\'s school time';

  @override
  String get timeUpLocked => 'Locked for now';

  @override
  String timeUpUntil(String time) {
    return 'Until $time';
  }

  @override
  String get askForMoreTime => 'Ask for bonus time';

  @override
  String askMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String askWaiting(int minutes) {
    return 'Asked for $minutes min bonus; waiting for an adult';
  }

  @override
  String askApproved(int minutes) {
    return 'An adult gave you $minutes min bonus';
  }

  @override
  String get askDenied => 'An adult said not now';

  @override
  String get askExpired => 'No adult answered in time. You can ask again.';

  @override
  String askCooldown(int minutes) {
    return 'You can ask again in $minutes min';
  }

  @override
  String get askNoPerson =>
      'This profile isn\'t set up in Home Assistant yet, so it can\'t ask.';

  @override
  String get askUnreachable =>
      'Couldn\'t reach Home Assistant. Try again in a moment.';

  @override
  String timeLeftToday(String left) {
    return '$left left today';
  }

  @override
  String get timeLeftNone => 'No time left today';

  @override
  String get timeLeftHeldBedtime => 'Bedtime';

  @override
  String get timeLeftHeldSchoolTime => 'School time';

  @override
  String get timeLeftHeldPaused => 'Paused';

  @override
  String get timeLeftHeldLocked => 'Locked';

  @override
  String timeLeftHeldUntil(String what, String time) {
    return '$what until $time';
  }

  @override
  String timeLeftBonusOnly(String left) {
    return '$left bonus left';
  }

  @override
  String get timeLeftUnlimited => 'Unlimited today';

  @override
  String timeLeftUnlimitedUntil(String time) {
    return 'Unlimited until $time';
  }

  @override
  String get timeLeftTitle => 'Your time today';

  @override
  String timeLeftBonus(String left, String total) {
    return 'Bonus time: $left left of $total';
  }

  @override
  String timeLeftCategory(String group, String left) {
    return '$group: $left left';
  }

  @override
  String timeLeftCategoryRaisedUntil(String group, String time) {
    return '$group: extra time until $time';
  }

  @override
  String timeLeftCategoryRaised(String group) {
    return '$group: extra time today';
  }

  @override
  String timeLeftCategoryBonus(String group, String left) {
    return '$group: $left bonus left';
  }

  @override
  String timeLeftAllowedUntil(String group, String time) {
    return '$group allowed until $time';
  }

  @override
  String timeLeftAllowEnds(String what, String ends) {
    return '$what allowed · $ends';
  }

  @override
  String timeLeftAllowEndsUnnamed(String ends) {
    return 'Allowed · $ends';
  }

  @override
  String get timeLeftSchoolOff => 'No School time today';

  @override
  String get timeLeftWhereFrom => 'Where extra time came from';

  @override
  String timeUpAppLimit(String app) {
    return '$app: daily limit reached';
  }

  @override
  String get timeUpAppLimitBack => 'It opens again tomorrow';

  @override
  String timeUpAppBlocked(String app) {
    return '$app is blocked';
  }

  @override
  String get timeUpAppBlockedHint => 'An adult blocked this app';

  @override
  String timeUpAlso(String what) {
    return 'Also: $what';
  }

  @override
  String get timeUpAlsoBedtime => 'bedtime';

  @override
  String get timeUpAlsoSchoolTime => 'School time';

  @override
  String get timeUpAlsoPause => 'screens paused';

  @override
  String get timeUpAlsoOther => 'another lock';

  @override
  String get askFailed => 'Couldn\'t ask just now. Try again in a moment.';

  @override
  String get setupFlowFamilyProfilesNote =>
      'Hearth follows Google TV\'s profiles. Add everyone in Google TV first: Settings → Accounts & profiles.';

  @override
  String get setupFlowProfilesTitle => 'Add everyone in Google TV';

  @override
  String get setupFlowProfilesBody =>
      'Hearth doesn\'t make profiles. It follows the ones on Google TV, and shows each person their own home.';

  @override
  String get setupFlowProfilesStep1 =>
      'Add every adult and every child as a profile in Google TV: Settings → Accounts & profiles.';

  @override
  String get setupFlowProfilesStep2 =>
      'Kids\' profiles get their apps from Google TV. For each kid, pick their apps in Google TV: Settings → Accounts & profiles → the kid\'s profile → Apps.';

  @override
  String get setupFlowProfilesStep3 =>
      'Hearth can\'t show an app that a kid\'s profile doesn\'t have.';

  @override
  String get setupFlowProfilesLater =>
      'Someone new later? Add them in Google TV the same way.';

  @override
  String get setupFlowGoogleLimitsTitle => 'Leave Google\'s time limits off';

  @override
  String get setupFlowGoogleLimitsBody =>
      'Hearth on Home Assistant runs your kids\' screen time. Don\'t turn on a daily time limit or bedtime for a kid\'s TV profile in Google TV or in Family Link.';

  @override
  String get setupFlowGoogleLimitsWhy =>
      'Google\'s own limit wins over Hearth. Extra time and approvals can\'t get past it, and Hearth shows \"Google TV\'s own limit\".';

  @override
  String get setupFlowGoogleLimitsFix =>
      'If one is on, turn it off in Family Link, or in Google TV for that kid\'s profile. Set limits and bedtime in Home Assistant instead.';

  @override
  String get setupFlowGoogleLimitsSeen =>
      'Hearth saw Google TV\'s own time\'s up screen on this TV lately, so one of these limits is on.';

  @override
  String get setupChecklistGoogleTv => 'Google TV\'s own settings';

  @override
  String get setupChecklistProfilesTitle => 'Profiles and kids\' apps';

  @override
  String get setupChecklistGoogleLimitsOn => 'Google TV\'s own limit is on';

  @override
  String get screenTimeTitle => 'Screen time';

  @override
  String get screenTimeNone => 'No limits';

  @override
  String get screenTimeSet => 'Limits set';

  @override
  String get screenTimeInHomeAssistant => 'Set in Home Assistant';

  @override
  String get screenTimeHint =>
      'For this kid on every TV in your household. Time in any app counts, except Hearth itself.';

  @override
  String get screenTimeAll => 'Daily time';

  @override
  String get screenTimeGames => 'Games';

  @override
  String get screenTimeYouTube => 'YouTube';

  @override
  String get screenTimeWeekdays => 'Weekdays';

  @override
  String get screenTimeWeekends => 'Weekends';

  @override
  String get screenTimeNoneAllowed => 'None';

  @override
  String get bedtimeTitle => 'Bedtime';

  @override
  String get bedtimeOff => 'Off';

  @override
  String get bedtimeUntil => 'Until';

  @override
  String get bedtimeNights => 'Nights';

  @override
  String get bedtimeNightsAll => 'Every night';

  @override
  String get bedtimeNightsWeekdays => 'School nights (Sunday to Thursday)';

  @override
  String get bedtimeNightsWeekends => 'Friday and Saturday';

  @override
  String get adbAllowTitle => 'Allow a computer to connect';

  @override
  String get adbAllowBody =>
      'For the next 2 minutes, when the TV asks \"Allow debugging?\", it\'s yours to answer. After that, Hearth says no to any computer but its own again.';

  @override
  String get remotePhonesTitle => 'Phones that control this TV';

  @override
  String get remotePhonesNone =>
      'No phone is paired. A phone app such as Glint pairs with a code this TV shows.';

  @override
  String get remotePhonesAdult => 'An adult\'s phone';

  @override
  String get remotePhonesNotThisOne => 'Not this one';

  @override
  String remotePhonesKid(String name) {
    return '$name\'s phone';
  }

  @override
  String get remotePhonesRemove => 'Remove';

  @override
  String get remotePhonesAdultOnly =>
      'Only an adult\'s profile can set whose phone it is.';

  @override
  String get remotePhonesAbout =>
      'A kid\'s phone sees that kid\'s minutes and can ask for more. A phone that\'s not an adult\'s can\'t open apps the profile on the TV can\'t open now. Keys and power go through the TV\'s own remote, not Hearth.';
}
