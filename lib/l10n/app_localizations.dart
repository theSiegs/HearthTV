import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @aboutFlauncher.
  ///
  /// In en, this message translates to:
  /// **'About Hearth TV'**
  String get aboutFlauncher;

  /// No description provided for @addSection.
  ///
  /// In en, this message translates to:
  /// **'Add section'**
  String get addSection;

  /// No description provided for @alphabetical.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get alphabetical;

  /// No description provided for @appCardHighlightAnimation.
  ///
  /// In en, this message translates to:
  /// **'App card highlight animation'**
  String get appCardHighlightAnimation;

  /// No description provided for @appInfo.
  ///
  /// In en, this message translates to:
  /// **'Application info'**
  String get appInfo;

  /// No description provided for @appKeyClick.
  ///
  /// In en, this message translates to:
  /// **'Click sound on key press'**
  String get appKeyClick;

  /// No description provided for @applications.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get applications;

  /// No description provided for @autoHideAppBar.
  ///
  /// In en, this message translates to:
  /// **'Automatically hide status bar'**
  String get autoHideAppBar;

  /// No description provided for @backButtonAction.
  ///
  /// In en, this message translates to:
  /// **'Back button action'**
  String get backButtonAction;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @columnCount.
  ///
  /// In en, this message translates to:
  /// **'Column count'**
  String get columnCount;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @dateAndTimeFormat.
  ///
  /// In en, this message translates to:
  /// **'Date and time format'**
  String get dateAndTimeFormat;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @dialogOptionBackButtonActionDoNothing.
  ///
  /// In en, this message translates to:
  /// **'Do nothing'**
  String get dialogOptionBackButtonActionDoNothing;

  /// No description provided for @dialogOptionBackButtonActionShowScreensaver.
  ///
  /// In en, this message translates to:
  /// **'Show screensaver'**
  String get dialogOptionBackButtonActionShowScreensaver;

  /// No description provided for @dialogOptionBackButtonActionShowClock.
  ///
  /// In en, this message translates to:
  /// **'Show clock'**
  String get dialogOptionBackButtonActionShowClock;

  /// No description provided for @dialogTextNoFileExplorer.
  ///
  /// In en, this message translates to:
  /// **'Please install a file explorer in order to pick a picture.'**
  String get dialogTextNoFileExplorer;

  /// No description provided for @disambiguateCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} (Category)'**
  String disambiguateCategoryTitle(String title);

  /// No description provided for @gradient.
  ///
  /// In en, this message translates to:
  /// **'Gradient'**
  String get gradient;

  /// No description provided for @favoriteApps.
  ///
  /// In en, this message translates to:
  /// **'Favorite Apps'**
  String get favoriteApps;

  /// No description provided for @grid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get grid;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @hiddenApplications.
  ///
  /// In en, this message translates to:
  /// **'Hidden Apps'**
  String get hiddenApplications;

  /// No description provided for @launcherSections.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get launcherSections;

  /// No description provided for @layout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get layout;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @manual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get manual;

  /// No description provided for @modifySection.
  ///
  /// In en, this message translates to:
  /// **'Modify section'**
  String get modifySection;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @newSection.
  ///
  /// In en, this message translates to:
  /// **'New section'**
  String get newSection;

  /// No description provided for @nonTvApplications.
  ///
  /// In en, this message translates to:
  /// **'Non-TV Apps'**
  String get nonTvApplications;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @picture.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get picture;

  /// No description provided for @removeFrom.
  ///
  /// In en, this message translates to:
  /// **'Remove from {name}'**
  String removeFrom(String name);

  /// No description provided for @reorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get reorder;

  /// No description provided for @row.
  ///
  /// In en, this message translates to:
  /// **'Row'**
  String get row;

  /// No description provided for @rowHeight.
  ///
  /// In en, this message translates to:
  /// **'Row height'**
  String get rowHeight;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @spacer.
  ///
  /// In en, this message translates to:
  /// **'Spacer'**
  String get spacer;

  /// No description provided for @statusBar.
  ///
  /// In en, this message translates to:
  /// **'Status bar'**
  String get statusBar;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @showCategoryTitles.
  ///
  /// In en, this message translates to:
  /// **'Show category titles'**
  String get showCategoryTitles;

  /// No description provided for @showCategoryAppCount.
  ///
  /// In en, this message translates to:
  /// **'Show app count in categories'**
  String get showCategoryAppCount;

  /// No description provided for @hideHighlightOutlineOnHomescreen.
  ///
  /// In en, this message translates to:
  /// **'Hide highlight outline on homescreen'**
  String get hideHighlightOutlineOnHomescreen;

  /// No description provided for @appSelectorTransitionAnimation.
  ///
  /// In en, this message translates to:
  /// **'App selector transition animation'**
  String get appSelectorTransitionAnimation;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @systemSettings.
  ///
  /// In en, this message translates to:
  /// **'Google TV settings'**
  String get systemSettings;

  /// No description provided for @textEmptyCategory.
  ///
  /// In en, this message translates to:
  /// **'This category is empty.'**
  String get textEmptyCategory;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @tvApplications.
  ///
  /// In en, this message translates to:
  /// **'TV Apps'**
  String get tvApplications;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @uninstall.
  ///
  /// In en, this message translates to:
  /// **'Uninstall'**
  String get uninstall;

  /// No description provided for @wallpaper.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper'**
  String get wallpaper;

  /// No description provided for @withEllipsisAddTo.
  ///
  /// In en, this message translates to:
  /// **'Add to...'**
  String get withEllipsisAddTo;

  /// No description provided for @timeBasedWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Time based wallpaper'**
  String get timeBasedWallpaper;

  /// No description provided for @pickDayWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Pick day wallpaper'**
  String get pickDayWallpaper;

  /// No description provided for @pickNightWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Pick night wallpaper'**
  String get pickNightWallpaper;

  /// No description provided for @inputs.
  ///
  /// In en, this message translates to:
  /// **'Inputs'**
  String get inputs;

  /// No description provided for @inputSources.
  ///
  /// In en, this message translates to:
  /// **'Input Sources'**
  String get inputSources;

  /// Settings: page for syncing between TVs
  ///
  /// In en, this message translates to:
  /// **'Household sync'**
  String get householdTitle;

  /// Household page: what it is
  ///
  /// In en, this message translates to:
  /// **'TVs in a household keep every profile in step over your home network: its look, home layout, wallpaper, Profile Pairing and saved PINs. The latest change wins, whichever TV it was made on.'**
  String get householdIntro;

  /// Household page: not in one
  ///
  /// In en, this message translates to:
  /// **'This TV isn\'t in a household.'**
  String get householdNone;

  /// Household page: button
  ///
  /// In en, this message translates to:
  /// **'Start a household on this TV'**
  String get householdStart;

  /// Household page: the one on/off switch
  ///
  /// In en, this message translates to:
  /// **'Sync with my other TVs'**
  String get householdSwitch;

  /// Household page: button
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get householdSyncNow;

  /// Household page: button
  ///
  /// In en, this message translates to:
  /// **'Leave the household'**
  String get householdLeave;

  /// Household page: the key is gone
  ///
  /// In en, this message translates to:
  /// **'This TV was in a household but can\'t open its key any more. Join again from another TV.'**
  String get householdLost;

  /// Household page: another TV removed this one from the household
  ///
  /// In en, this message translates to:
  /// **'This TV was removed from the household on another TV. Join again to keep it in step.'**
  String get householdRemoved;

  /// Household page: asking before removing another TV from the household; {name} is that TV's name
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String householdRemoveTitle(String name);

  /// Household page: what removing a TV does
  ///
  /// In en, this message translates to:
  /// **'It stops syncing with your other TVs. To bring it back, join the household again from that TV.'**
  String get householdRemoveBody;

  /// Household page: removing a TV didn't work
  ///
  /// In en, this message translates to:
  /// **'That TV couldn\'t be removed. Try again.'**
  String get householdRemoveFailed;

  /// Household page: how to add a TV
  ///
  /// In en, this message translates to:
  /// **'To add a TV: on that TV, open Settings > Family > Household sync and choose Join the household.'**
  String get householdAddHint;

  /// Household page: heading over the list of the household's TVs
  ///
  /// In en, this message translates to:
  /// **'TVs in this household'**
  String get householdMembers;

  /// Household page: the list's row for the TV you're using
  ///
  /// In en, this message translates to:
  /// **'This TV'**
  String get householdThisTv;

  /// Household page: a TV of the household is on the network right now
  ///
  /// In en, this message translates to:
  /// **'On now'**
  String get householdOnNow;

  /// Household page: a TV of the household this TV hasn't been on with yet
  ///
  /// In en, this message translates to:
  /// **'Not seen yet'**
  String get householdNotSeen;

  /// Household page: when a TV of the household was last on
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Last on today} =1{Last on yesterday} other{Last on {days} days ago}}'**
  String householdLastOn(int days);

  /// Household page: a TV that didn't say its name (an older Hearth)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{a Hearth TV} other{{count} Hearth TVs}}'**
  String householdUnnamedTvs(int count);

  /// Household page, on a TV in no household: a household was found on the network; its TVs are listed under it
  ///
  /// In en, this message translates to:
  /// **'Your other TVs have a household. Join it so this TV keeps in step with them.'**
  String get householdFound;

  /// Household page, on a TV in no household: heading over the found household's TVs
  ///
  /// In en, this message translates to:
  /// **'Household on your network'**
  String get householdNearby;

  /// Household page: in the list of TVs, a TV waiting to be let into the household
  ///
  /// In en, this message translates to:
  /// **'Asking to join'**
  String get householdAsking;

  /// Household page: under a TV asking to join; it is answered only in the Bell
  ///
  /// In en, this message translates to:
  /// **'Allow it or not from the notification Bell'**
  String get householdAskingHint;

  /// Household page: a TV's card, the button that takes it out of the household
  ///
  /// In en, this message translates to:
  /// **'Remove from household'**
  String get householdRemoveTv;

  /// Settings > Family: beside Household sync, how many TVs the household has
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 TV} other{{count} TVs}}'**
  String householdSummaryTvs(int count);

  /// Settings > Family: beside Household sync, in a household with syncing turned off
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get householdSummaryOff;

  /// Settings > Family: beside Household sync, in no household
  ///
  /// In en, this message translates to:
  /// **'Not set up'**
  String get householdSummaryNone;

  /// Settings > Family: beside Household sync, in no household but the other TVs have one to join
  ///
  /// In en, this message translates to:
  /// **'Household found'**
  String get householdSummaryFound;

  /// Button: join the household found on the network
  ///
  /// In en, this message translates to:
  /// **'Join the household'**
  String get householdJoin;

  /// Household page: how joining works (a parent allows it on a phone or on a TV of the household)
  ///
  /// In en, this message translates to:
  /// **'Choose Join, then allow it in the notification Bell on one of those TVs, on an adult\'s profile.'**
  String get householdJoinHint;

  /// Join dialog: waiting for someone to allow this TV on another TV of the household, by its name
  ///
  /// In en, this message translates to:
  /// **'Allow it on {tv}'**
  String householdJoinWaitTitle(String tv);

  /// Join dialog: what to do while waiting; {tv} is the TV of the household that was asked
  ///
  /// In en, this message translates to:
  /// **'On {tv}, open the notification Bell on an adult\'s profile and choose Allow. This TV waits up to 5 minutes.'**
  String householdJoinWaitBody(String tv);

  /// Join dialog, while waiting: label over the six-digit code, which the request in the other TV's Bell shows too
  ///
  /// In en, this message translates to:
  /// **'Join code'**
  String get householdJoinCode;

  /// Join dialog, while waiting: under the six-digit code; the adult compares it with the code in the Bell before choosing Allow
  ///
  /// In en, this message translates to:
  /// **'The request in the Bell shows a code too. Choose Allow only when it\'s this one.'**
  String get householdJoinCodeHint;

  /// Join dialog: stands in for the TV's name in the two texts above when it isn't known
  ///
  /// In en, this message translates to:
  /// **'one of your other TVs'**
  String get householdJoinViaAny;

  /// Join dialog: connecting to a TV of the household
  ///
  /// In en, this message translates to:
  /// **'Asking your other TVs…'**
  String get householdJoinFinding;

  /// No description provided for @householdLooking.
  ///
  /// In en, this message translates to:
  /// **'Looking for your other TVs…'**
  String get householdLooking;

  /// Join dialog: joined
  ///
  /// In en, this message translates to:
  /// **'This TV is in the household now.'**
  String get householdJoinDone;

  /// Join dialog: the parent said no or the request ran out
  ///
  /// In en, this message translates to:
  /// **'It wasn\'t allowed, or no one answered in time.'**
  String get householdJoinDenied;

  /// Join dialog: the connection failed
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Check that one of your other TVs is on, then try again.'**
  String get householdJoinFailed;

  /// Join dialog, once allowed: title over what joining changes on this TV
  ///
  /// In en, this message translates to:
  /// **'Before this TV joins'**
  String get householdReviewTitle;

  /// Join dialog, once allowed: waiting for the household's settings to arrive
  ///
  /// In en, this message translates to:
  /// **'Getting your other TVs\' settings…'**
  String get householdReviewWaiting;

  /// Join dialog, once allowed: the household's settings haven't come after a while
  ///
  /// In en, this message translates to:
  /// **'Your other TVs\' settings haven\'t arrived yet. Keep the TV that let this one in turned on, or finish later in Household sync.'**
  String get householdReviewNotYet;

  /// Join dialog: heading over the list of what joining changes
  ///
  /// In en, this message translates to:
  /// **'These will change on this TV:'**
  String get householdReviewChanges;

  /// Join dialog: one profile's line in the list of what changes
  ///
  /// In en, this message translates to:
  /// **'{name}: {changes}'**
  String householdReviewProfile(String name, String changes);

  /// Join dialog: a profile's look (wallpaper, theme, top bar) changes; part of a list
  ///
  /// In en, this message translates to:
  /// **'look'**
  String get householdReviewLook;

  /// Join dialog: a profile's home layout (dock, rows, hidden apps) changes; part of a list
  ///
  /// In en, this message translates to:
  /// **'home layout'**
  String get householdReviewLayout;

  /// Join dialog: how many of a profile's wallpaper pictures change; part of a list
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 wallpaper picture} other{{count} wallpaper pictures}}'**
  String householdReviewPictures(int count);

  /// Join dialog: how many streaming apps get a different app profile for this person; part of a list
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{the profile picked in 1 streaming app} other{the profiles picked in {count} streaming apps}}'**
  String householdReviewPairings(int count);

  /// Join dialog: how many of a profile's saved streaming PINs change; part of a list
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 saved PIN} other{{count} saved PINs}}'**
  String householdReviewPins(int count);

  /// Join dialog: saved PINs that belong to no profile change
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 saved PIN for the whole TV} other{{count} saved PINs for the whole TV}}'**
  String householdReviewTvPins(int count);

  /// Join dialog: this TV takes the household's Parent PIN (it had none)
  ///
  /// In en, this message translates to:
  /// **'The Parent PIN'**
  String get householdReviewParentPin;

  /// Join dialog: under the list of what changes
  ///
  /// In en, this message translates to:
  /// **'A copy of this TV\'s settings is kept for 14 days. You can put them back in Settings > Family > Household sync.'**
  String get householdReviewKept;

  /// Join dialog: go on joining, taking the household's settings
  ///
  /// In en, this message translates to:
  /// **'Join and use these'**
  String get householdReviewUse;

  /// Join dialog: leave the household again; nothing on this TV changes
  ///
  /// In en, this message translates to:
  /// **'Don\'t join'**
  String get householdReviewCancel;

  /// Join dialog: decide later; the TV keeps its own settings until then
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get householdReviewLater;

  /// Join dialog: keeping the copy before joining failed
  ///
  /// In en, this message translates to:
  /// **'This TV\'s settings couldn\'t be copied, so nothing was changed. Try again.'**
  String get householdReviewFailed;

  /// Household page: this TV joined but hasn't taken the household's settings yet
  ///
  /// In en, this message translates to:
  /// **'Finish joining'**
  String get householdReviewPending;

  /// Household page: under Finish joining
  ///
  /// In en, this message translates to:
  /// **'See what changes on this TV before it takes your other TVs\' settings'**
  String get householdReviewPendingHint;

  /// Household page: restore the copy kept when this TV joined
  ///
  /// In en, this message translates to:
  /// **'Put back this TV\'s settings from before it joined'**
  String get householdRestore;

  /// Household page: under the restore button, until when the copy is kept
  ///
  /// In en, this message translates to:
  /// **'Kept until {date}'**
  String householdRestoreHint(String date);

  /// Household page: what restoring the copy from before joining does
  ///
  /// In en, this message translates to:
  /// **'The looks, home layouts, wallpapers, streaming profiles and saved PINs this TV had before it joined come back. They\'re the newest now, so your other TVs take them too, for the same people.'**
  String get householdRestoreBody;

  /// Household page: confirm putting back the settings from before joining
  ///
  /// In en, this message translates to:
  /// **'Put back'**
  String get householdRestoreConfirm;

  /// Household page: the copy was put back
  ///
  /// In en, this message translates to:
  /// **'This TV\'s settings from before it joined are back'**
  String get householdRestoreDone;

  /// Household page: putting back the copy failed
  ///
  /// In en, this message translates to:
  /// **'The settings couldn\'t be put back'**
  String get householdRestoreFailed;

  /// Household page: start a new household although one was found
  ///
  /// In en, this message translates to:
  /// **'Start a separate household instead'**
  String get householdStartAnyway;

  /// Household page: what the last sync did
  ///
  /// In en, this message translates to:
  /// **'Last sync: {result}'**
  String householdLast(String result);

  /// No description provided for @backupAndRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backupAndRestore;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export Backup'**
  String get exportBackup;

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Import Backup'**
  String get importBackup;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup exported successfully to {path}'**
  String exportSuccess(String path);

  /// No description provided for @importSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup imported successfully'**
  String get importSuccess;

  /// No description provided for @importConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to import the backup? This will overwrite your current settings and layout.'**
  String get importConfirm;

  /// No description provided for @importError.
  ///
  /// In en, this message translates to:
  /// **'Failed to import backup: {error}'**
  String importError(String error);

  /// No description provided for @exportError.
  ///
  /// In en, this message translates to:
  /// **'Failed to export backup: {error}'**
  String exportError(String error);

  /// No description provided for @shareBackup.
  ///
  /// In en, this message translates to:
  /// **'Share Backup'**
  String get shareBackup;

  /// No description provided for @notificationBell.
  ///
  /// In en, this message translates to:
  /// **'Notification Bell'**
  String get notificationBell;

  /// No description provided for @autoHideNotificationBell.
  ///
  /// In en, this message translates to:
  /// **'Auto-hide Notification Bell'**
  String get autoHideNotificationBell;

  /// No description provided for @continueWatching.
  ///
  /// In en, this message translates to:
  /// **'Continue Watching'**
  String get continueWatching;

  /// The shelf's tile for the room's players (lowercase)
  ///
  /// In en, this message translates to:
  /// **'media'**
  String get shelfMedia;

  /// The shelf's tile for the room's lights, switches, fans and blinds (lowercase)
  ///
  /// In en, this message translates to:
  /// **'lights'**
  String get shelfLights;

  /// The shelf's thermostat tile (lowercase)
  ///
  /// In en, this message translates to:
  /// **'climate'**
  String get shelfClimate;

  /// The shelf's tile for the room's scenes and scripts (lowercase)
  ///
  /// In en, this message translates to:
  /// **'routines'**
  String get shelfRoutines;

  /// The shelf's tile for the house's locks and garage doors (lowercase)
  ///
  /// In en, this message translates to:
  /// **'doors'**
  String get shelfDoors;

  /// The shelf's who's-home tile (lowercase)
  ///
  /// In en, this message translates to:
  /// **'family'**
  String get shelfFamily;

  /// The media tile when no player in the room plays or is paused
  ///
  /// In en, this message translates to:
  /// **'nothing playing'**
  String get shelfNothingPlaying;

  /// The lights tile when none is on
  ///
  /// In en, this message translates to:
  /// **'all off'**
  String get shelfAllOff;

  /// The doors tile when every lock is locked and every garage door shut
  ///
  /// In en, this message translates to:
  /// **'all locked'**
  String get shelfAllShut;

  /// A row in a shelf tile's view whose entity Home Assistant can't read now
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get shelfUnavailable;

  /// A person at home, on the family tile
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get shelfHome;

  /// A person not at home, on the family tile (never a place)
  ///
  /// In en, this message translates to:
  /// **'Away'**
  String get shelfAway;

  /// No description provided for @shelfTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get shelfTurnOn;

  /// No description provided for @shelfTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get shelfTurnOff;

  /// No description provided for @shelfOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get shelfOpen;

  /// No description provided for @shelfClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get shelfClose;

  /// No description provided for @shelfStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get shelfStop;

  /// No description provided for @shelfLock.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get shelfLock;

  /// No description provided for @shelfUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get shelfUnlock;

  /// No description provided for @shelfCooler.
  ///
  /// In en, this message translates to:
  /// **'Cooler'**
  String get shelfCooler;

  /// No description provided for @shelfWarmer.
  ///
  /// In en, this message translates to:
  /// **'Warmer'**
  String get shelfWarmer;

  /// No description provided for @shelfPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get shelfPlay;

  /// No description provided for @shelfPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get shelfPause;

  /// No description provided for @shelfNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get shelfNext;

  /// No description provided for @shelfQuieter.
  ///
  /// In en, this message translates to:
  /// **'Quieter'**
  String get shelfQuieter;

  /// No description provided for @shelfLouder.
  ///
  /// In en, this message translates to:
  /// **'Louder'**
  String get shelfLouder;

  /// No description provided for @shelfRun.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get shelfRun;

  /// No description provided for @shelfMessages.
  ///
  /// In en, this message translates to:
  /// **'messages'**
  String get shelfMessages;

  /// No description provided for @shelfLists.
  ///
  /// In en, this message translates to:
  /// **'lists'**
  String get shelfLists;

  /// No description provided for @shelfCalendar.
  ///
  /// In en, this message translates to:
  /// **'calendar'**
  String get shelfCalendar;

  /// No description provided for @shelfNoneNew.
  ///
  /// In en, this message translates to:
  /// **'none new'**
  String get shelfNoneNew;

  /// No description provided for @shelfNewCount.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String shelfNewCount(int count);

  /// No description provided for @shelfOpenItems.
  ///
  /// In en, this message translates to:
  /// **'{count} open'**
  String shelfOpenItems(int count);

  /// No description provided for @shelfNothingComing.
  ///
  /// In en, this message translates to:
  /// **'nothing coming up'**
  String get shelfNothingComing;

  /// No description provided for @shelfNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get shelfNow;

  /// No description provided for @shelfInMinutes.
  ///
  /// In en, this message translates to:
  /// **'in {minutes} min'**
  String shelfInMinutes(int minutes);

  /// No description provided for @shelfToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get shelfToday;

  /// No description provided for @shelfTomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get shelfTomorrow;

  /// No description provided for @shelfAllDay.
  ///
  /// In en, this message translates to:
  /// **'all day'**
  String get shelfAllDay;

  /// No description provided for @shelfBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness {pct}%'**
  String shelfBrightness(int pct);

  /// Said once when a shelf action didn't reach Home Assistant
  ///
  /// In en, this message translates to:
  /// **'That didn\'t go through.'**
  String get shelfDidntGoThrough;

  /// Said when Hearth's rule or the TV refused a shelf action
  ///
  /// In en, this message translates to:
  /// **'That isn\'t allowed.'**
  String get shelfNotAllowed;

  /// Under a row a kid may see but not act on
  ///
  /// In en, this message translates to:
  /// **'Look only'**
  String get shelfReadOnly;

  /// The lights tile: how many are on
  ///
  /// In en, this message translates to:
  /// **'{on} of {total} on'**
  String shelfOnOf(int on, int total);

  /// The doors tile: how many are unlocked or open
  ///
  /// In en, this message translates to:
  /// **'{count} open'**
  String shelfOpenCount(int count);

  /// The doors tile: the one door unlocked or open
  ///
  /// In en, this message translates to:
  /// **'{name} open'**
  String shelfOneOpen(String name);

  /// The family tile: how many are home
  ///
  /// In en, this message translates to:
  /// **'{count} home'**
  String shelfHomeCount(int count);

  /// A thermostat's row: its mode and target
  ///
  /// In en, this message translates to:
  /// **'{mode} · to {temp}'**
  String shelfClimateTo(String mode, String temp);

  /// OK on a greyed shelf tile
  ///
  /// In en, this message translates to:
  /// **'{what} isn\'t available right now.'**
  String shelfNotAvailableNow(String what);

  /// The shelf's tile below the dock that opens every app, and that page's heading (shown lowercase on the tile)
  ///
  /// In en, this message translates to:
  /// **'All apps'**
  String get shelfAllApps;

  /// A kid's tile on the shelf below the dock: today's screen time (shown lowercase)
  ///
  /// In en, this message translates to:
  /// **'My time'**
  String get shelfMyTime;

  /// Said once when a kid presses OK on the my time tile while Home Assistant hasn't said their time
  ///
  /// In en, this message translates to:
  /// **'Your time isn\'t available right now.'**
  String get shelfMyTimeAway;

  /// Heading of the row above the dock that shows the focused favourite app's own Continue Watching titles
  ///
  /// In en, this message translates to:
  /// **'Recently in {app}'**
  String cwRowRecentlyIn(String app);

  /// No description provided for @showContinueWatchingOnHome.
  ///
  /// In en, this message translates to:
  /// **'Show Continue Watching on Home'**
  String get showContinueWatchingOnHome;

  /// No description provided for @permissionDeniedContinueWatching.
  ///
  /// In en, this message translates to:
  /// **'Permission required to show Continue Watching'**
  String get permissionDeniedContinueWatching;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @accentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent Color'**
  String get accentColor;

  /// No description provided for @dataUsagePeriod.
  ///
  /// In en, this message translates to:
  /// **'Data Usage Period'**
  String get dataUsagePeriod;

  /// No description provided for @notificationAccess.
  ///
  /// In en, this message translates to:
  /// **'Notification Access'**
  String get notificationAccess;

  /// Continue Watching settings: the row that opens the Watch Next permission (the Android TV feature name stays untranslated)
  ///
  /// In en, this message translates to:
  /// **'Watch Next Access'**
  String get watchNextAccess;

  /// No description provided for @granted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get granted;

  /// No description provided for @permissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Permission Required'**
  String get permissionRequired;

  /// No description provided for @systemWidePopupAlert.
  ///
  /// In en, this message translates to:
  /// **'System-wide Popup Alert'**
  String get systemWidePopupAlert;

  /// No description provided for @overlayPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Overlay Permission Required'**
  String get overlayPermissionRequired;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @showAppNamesBelowIcons.
  ///
  /// In en, this message translates to:
  /// **'Show App Names Below Icons'**
  String get showAppNamesBelowIcons;

  /// No description provided for @dataUsage.
  ///
  /// In en, this message translates to:
  /// **'Data Usage'**
  String get dataUsage;

  /// No description provided for @startOnBoot.
  ///
  /// In en, this message translates to:
  /// **'Start on boot (Google TV / Fire TV)'**
  String get startOnBoot;

  /// No description provided for @hidePersistentNotifications.
  ///
  /// In en, this message translates to:
  /// **'Hide Persistent Notifications'**
  String get hidePersistentNotifications;

  /// No description provided for @blockedNotificationApps.
  ///
  /// In en, this message translates to:
  /// **'Blocked Apps'**
  String get blockedNotificationApps;

  /// No description provided for @unblockAppNotifications.
  ///
  /// In en, this message translates to:
  /// **'Unblock Notifications'**
  String get unblockAppNotifications;

  /// No description provided for @noBlockedApps.
  ///
  /// In en, this message translates to:
  /// **'No blocked apps'**
  String get noBlockedApps;

  /// No description provided for @persistentNotification.
  ///
  /// In en, this message translates to:
  /// **'Persistent'**
  String get persistentNotification;

  /// No description provided for @unblockAll.
  ///
  /// In en, this message translates to:
  /// **'Unblock All'**
  String get unblockAll;

  /// No description provided for @weather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get weather;

  /// No description provided for @showWeatherWarnings.
  ///
  /// In en, this message translates to:
  /// **'Show Weather & Rain Warnings'**
  String get showWeatherWarnings;

  /// No description provided for @celsius.
  ///
  /// In en, this message translates to:
  /// **'Celsius (°C)'**
  String get celsius;

  /// No description provided for @fahrenheit.
  ///
  /// In en, this message translates to:
  /// **'Fahrenheit (°F)'**
  String get fahrenheit;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @continueWatchingDescription.
  ///
  /// In en, this message translates to:
  /// **'Show recently watched movies and TV shows from supported apps on your home screen'**
  String get continueWatchingDescription;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @noBlockedAppsDesc.
  ///
  /// In en, this message translates to:
  /// **'All applications are currently allowed to show notifications'**
  String get noBlockedAppsDesc;

  /// No description provided for @notificationsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Notifications Allowed'**
  String get notificationsAllowed;

  /// No description provided for @notificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications Blocked'**
  String get notificationsBlocked;

  /// No description provided for @dpadDismissHint.
  ///
  /// In en, this message translates to:
  /// **'Left: Dismiss • OK: Options'**
  String get dpadDismissHint;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get profilesTitle;

  /// Settings: the group (and its page) for the whole TV's parent settings: parent PIN, kids profiles, Profile Pairing, Household sync
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get familyTitle;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'Home screen'**
  String get homeScreenTitle;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get remoteAndSearchTitle;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'Parent settings'**
  String get parentSettingsTitle;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'TV & power'**
  String get tvPowerTitle;

  /// Settings > TV & power: the row that opens the TV's Wi-Fi and Ethernet settings; how it's connected shows beside it
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get networkTitle;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updatesTitle;

  /// Settings > Family: the page (and its row) about Hearth on the TV's kids profiles
  ///
  /// In en, this message translates to:
  /// **'Kids profiles'**
  String get kidsProfilesTitle;

  /// Kids profiles page: a kids profile whose name Hearth doesn't know yet
  ///
  /// In en, this message translates to:
  /// **'A kids profile'**
  String get kidsProfilesUnnamed;

  /// Kids profiles page: status word for a kids profile that has all of Hearth's apps
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get kidsProfilesReady;

  /// Kids profiles page: status word for a kids profile missing one of Hearth's apps
  ///
  /// In en, this message translates to:
  /// **'Needs a fix'**
  String get kidsProfilesNeedsFix;

  /// Profiles page: beside Kids profiles, how many need a fix (short)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 needs a fix} other{{count} need a fix}}'**
  String kidsProfilesNeedFixCount(int count);

  /// Kids profiles page: under a profile's name when Hearth is on it
  ///
  /// In en, this message translates to:
  /// **'Hearth is on it'**
  String get kidsProfilesHearthOn;

  /// Kids profiles page: under a profile's name when Hearth and HearthTube are on it
  ///
  /// In en, this message translates to:
  /// **'Hearth and HearthTube are on it'**
  String get kidsProfilesBothOn;

  /// Kids profiles page: under a profile's name when Hearth isn't on it
  ///
  /// In en, this message translates to:
  /// **'Hearth isn\'t on it'**
  String get kidsProfilesHearthMissing;

  /// Kids profiles page: under a profile's name when HearthTube isn't on it
  ///
  /// In en, this message translates to:
  /// **'HearthTube isn\'t on it'**
  String get kidsProfilesHearthTubeMissing;

  /// Kids profiles page: under a profile's name when Google TV could remove Hearth's apps
  ///
  /// In en, this message translates to:
  /// **'Not protected: Google TV will remove Hearth\'s apps when this profile next starts'**
  String get kidsProfilesNotKept;

  /// Kids profiles page: the button that puts Hearth back on the profiles that need it
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get kidsProfilesFix;

  /// Kids profiles page: under the Fix button
  ///
  /// In en, this message translates to:
  /// **'Puts Hearth and HearthTube back where they\'re missing.'**
  String get kidsProfilesFixBody;

  /// Kids profiles page: when the TV has no kids profiles
  ///
  /// In en, this message translates to:
  /// **'There are no kids profiles on this TV.'**
  String get kidsProfilesNone;

  /// Kids profiles page: note that new kids profiles get Hearth by themselves
  ///
  /// In en, this message translates to:
  /// **'Hearth also puts itself on new kids profiles.'**
  String get kidsProfilesAutoOn;

  /// Kids profiles page: note before the first Fix; quotes Android's debugging prompt and its Always allow button
  ///
  /// In en, this message translates to:
  /// **'The first time, the TV asks \"Allow debugging?\" — choose Always allow; that\'s what lets Hearth do the setup.'**
  String get kidsProfilesApproval;

  /// Kids profiles page: button and dialog title
  ///
  /// In en, this message translates to:
  /// **'Remove Hearth TV from kids profiles'**
  String get kidsProfilesRemoveTitle;

  /// Kids profiles page: Remove dialog text
  ///
  /// In en, this message translates to:
  /// **'This takes Hearth and HearthTube off your kids profiles, and Hearth stops adding itself to new ones. Hearth stays on your profile.'**
  String get kidsProfilesRemoveBody;

  /// Settings > System: the last row, and its dialog's title; Hearth off the whole TV
  ///
  /// In en, this message translates to:
  /// **'Uninstall Hearth TV'**
  String get uninstallHearthTitle;

  /// Uninstall Hearth dialog, first paragraph
  ///
  /// In en, this message translates to:
  /// **'This uninstalls Hearth from this TV. It first takes Hearth and HearthTube off your kids profiles.'**
  String get uninstallHearthBody;

  /// Uninstall Hearth dialog, second paragraph
  ///
  /// In en, this message translates to:
  /// **'Uninstalling here — rather than from Android\'s settings — makes sure nothing is left behind on the kids profiles.'**
  String get uninstallHearthWhyHere;

  /// Dialog title when Uninstall Hearth couldn't take Hearth off the kids profiles
  ///
  /// In en, this message translates to:
  /// **'Finish the one-time approval first'**
  String get uninstallHearthApprovalFirstTitle;

  /// That dialog's first paragraph; quotes Android's debugging prompt
  ///
  /// In en, this message translates to:
  /// **'Hearth couldn\'t take itself off the kids profiles yet: it needs the one-time \"Allow debugging?\" approval on the TV.'**
  String get uninstallHearthApprovalFirstBody;

  /// That dialog's second paragraph
  ///
  /// In en, this message translates to:
  /// **'Approve it, then try Uninstall again, so nothing is left on the kids profiles.'**
  String get uninstallHearthApprovalFirstRetry;

  /// Kids profiles page and setup flow: dialog title when Fix or Remove couldn't run
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the kids profiles'**
  String get kidsProfilesFailedTitle;

  /// That dialog's first paragraph
  ///
  /// In en, this message translates to:
  /// **'Hearth needs a one-time approval on the TV before it can change the kids profiles.'**
  String get kidsProfilesFailedBody;

  /// That dialog's second paragraph; quotes Android's debugging prompt and its Always allow button
  ///
  /// In en, this message translates to:
  /// **'On the TV, choose Always allow when it asks to \"Allow debugging?\", then try again.'**
  String get kidsProfilesFailedRetry;

  /// One kid's page (from Kids profiles): footer
  ///
  /// In en, this message translates to:
  /// **'Everything here is this kid\'s own. You can change it from here without switching to their profile.'**
  String get kidProfileHint;

  /// One kid's page: the log of videos the kid started in HearthTube, for a parent
  ///
  /// In en, this message translates to:
  /// **'Videos started'**
  String get kidWatchLog;

  /// Under the log's title
  ///
  /// In en, this message translates to:
  /// **'What this kid opened in HearthTube, newest first. Choose one to block it or its channel.'**
  String get kidWatchLogBody;

  /// The log is empty
  ///
  /// In en, this message translates to:
  /// **'Nothing started yet.'**
  String get kidWatchLogEmpty;

  /// Log row's choice: HearthTube won't show or play it for this kid
  ///
  /// In en, this message translates to:
  /// **'Block this video'**
  String get kidBlockVideo;

  /// Log row's choice when the channel's name isn't known
  ///
  /// In en, this message translates to:
  /// **'Block this channel'**
  String get kidBlockChannel;

  /// Log row's choice: HearthTube won't show or play anything from that channel for this kid
  ///
  /// In en, this message translates to:
  /// **'Block the channel {channel}'**
  String kidBlockChannelNamed(String channel);

  /// Next to a log row whose video or channel is blocked
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get kidBlocksBlocked;

  /// One kid's page: the videos, channels and words a parent blocked in the kid's HearthTube
  ///
  /// In en, this message translates to:
  /// **'Blocked on YouTube'**
  String get kidBlocks;

  /// Under the blocked list's title
  ///
  /// In en, this message translates to:
  /// **'HearthTube won\'t show or play these for this kid, and the kid can\'t undo them.'**
  String get kidBlocksBody;

  /// Adds a word that keeps a video out when it is in its title or channel name
  ///
  /// In en, this message translates to:
  /// **'Block a word'**
  String get kidBlocksAddWord;

  /// The field for a word to block
  ///
  /// In en, this message translates to:
  /// **'Word or phrase'**
  String get kidBlocksWordLabel;

  /// Heading of the blocked words
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get kidBlocksWords;

  /// Heading of the blocked channels
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get kidBlocksChannels;

  /// Heading of the blocked videos
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get kidBlocksVideos;

  /// Next to a block that Home Assistant set; it is taken back there
  ///
  /// In en, this message translates to:
  /// **'Home Assistant'**
  String get kidBlocksFromHa;

  /// Heading of what the kid hid or blocked themselves in HearthTube (Not interested, Don't show this creator, their own words)
  ///
  /// In en, this message translates to:
  /// **'Hidden by them'**
  String get kidOwnBlocks;

  /// Under the heading of what the kid hid themselves
  ///
  /// In en, this message translates to:
  /// **'What they hid or blocked themselves in HearthTube. Select one to show it to them again.'**
  String get kidOwnBlocksBody;

  /// Nothing a parent blocked for this kid
  ///
  /// In en, this message translates to:
  /// **'Nothing is blocked.'**
  String get kidBlocksNone;

  /// Asks before taking a block back
  ///
  /// In en, this message translates to:
  /// **'Show \"{label}\" again?'**
  String kidBlocksRemove(String label);

  /// One kid's page: installs HearthTube when the TV doesn't have it
  ///
  /// In en, this message translates to:
  /// **'Get HearthTube'**
  String get kidProfileGetHearthTube;

  /// One kid's page: under Get HearthTube
  ///
  /// In en, this message translates to:
  /// **'Installs it on this TV, then on this profile.'**
  String get kidProfileGetHearthTubeBody;

  /// One kid's page: opens HearthTube's settings for that kid (only while their profile is on)
  ///
  /// In en, this message translates to:
  /// **'HearthTube settings'**
  String get kidProfileHearthTubeSettings;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'Card style'**
  String get cardStyleTitle;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'Dock & labels'**
  String get dockLabelsTitle;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'Animations & sound'**
  String get animationsSoundTitle;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'Dashboard panel'**
  String get haPanelTitle;

  /// Short message when something tries to open the Home Assistant dashboard panel in a kids profile, where it never opens
  ///
  /// In en, this message translates to:
  /// **'The dashboard is for adults. Ask an adult.'**
  String get haPanelKidsAskAdult;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get lookTitle;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'Remote buttons'**
  String get remoteButtonsTitle;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'Profile Pairing'**
  String get profilePairingTitle;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'TV status'**
  String get haTvStatusTitle;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'Continue Watching Apps'**
  String get continueWatchingAppsTitle;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'Card Size'**
  String get cardSizeTitle;

  /// Settings page title, also its row in the page that opens it
  ///
  /// In en, this message translates to:
  /// **'Maximum Items'**
  String get maxItemsTitle;

  /// Shared button or action label
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// Shared button or action label
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Shared button or action label
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Shared button or action label
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// Shared button or action label
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// Shared button or action label
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Shared button or action label
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// Home screen card when the profile can open no apps at all (a kids profile at bedtime, or before apps are approved)
  ///
  /// In en, this message translates to:
  /// **'Nothing to watch right now'**
  String get homeNothingToWatch;

  /// Heading shown in place of a part of the screen that failed to draw; the error's own text follows in English
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorScreenTitle;

  /// App options panel (long press on an app): opens the list of sections to add the app to
  ///
  /// In en, this message translates to:
  /// **'Add to Category'**
  String get appInfoAddToCategory;

  /// App options panel: adds the app to Favorites (the dock)
  ///
  /// In en, this message translates to:
  /// **'Add to Favorites'**
  String get appInfoAddToFavorites;

  /// App options panel: takes the app out of Favorites (the dock)
  ///
  /// In en, this message translates to:
  /// **'Remove from Favorites'**
  String get appInfoRemoveFromFavorites;

  /// App options panel: picks a picture to show on the app's card instead of its own banner
  ///
  /// In en, this message translates to:
  /// **'Set Custom Banner'**
  String get appInfoSetCustomBanner;

  /// App options panel: goes back to the app's own banner
  ///
  /// In en, this message translates to:
  /// **'Clear Custom Banner'**
  String get appInfoClearCustomBanner;

  /// Snackbar when the custom banner couldn't be saved; error is the system's reason
  ///
  /// In en, this message translates to:
  /// **'Failed to set banner: {error}'**
  String appInfoSetBannerFailed(String error);

  /// Snackbar when the custom banner couldn't be removed; error is the system's reason
  ///
  /// In en, this message translates to:
  /// **'Failed to clear banner: {error}'**
  String appInfoClearBannerFailed(String error);

  /// Continue Watching's See all page: the first pill, which shows programs from every app
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get cwGridAll;

  /// Card at the end of the Continue Watching row that opens every program in a grid
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get cwRowSeeAll;

  /// Under See all at the end of the Continue Watching row: how many programs are part-watched
  ///
  /// In en, this message translates to:
  /// **'{count} in progress'**
  String cwRowInProgress(int count);

  /// Continue Watching, under the focused program's name: time left to watch, an hour or more
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min left'**
  String cwRowHoursMinutesLeft(int hours, int minutes);

  /// Continue Watching, under the focused program's name: time left to watch, under an hour
  ///
  /// In en, this message translates to:
  /// **'{minutes} min left'**
  String cwRowMinutesLeft(int minutes);

  /// Options panel of a Continue Watching program (long press): hides this program from the row
  ///
  /// In en, this message translates to:
  /// **'Remove from Continue Watching'**
  String get watchNextInfoRemove;

  /// Options panel of a Continue Watching program: hides every program from that app
  ///
  /// In en, this message translates to:
  /// **'Hide all from {appName}'**
  String watchNextInfoHideAllFrom(String appName);

  /// Options panel of a Continue Watching program: plays it from where it was left
  ///
  /// In en, this message translates to:
  /// **'Play / Resume'**
  String get watchNextInfoPlayResume;

  /// Options panel of a Continue Watching program: opens the app it's from
  ///
  /// In en, this message translates to:
  /// **'Open {appName}'**
  String watchNextInfoOpenApp(String appName);

  /// Options panel of a Continue Watching program: opens Android's info page for the app it's from
  ///
  /// In en, this message translates to:
  /// **'App Info'**
  String get watchNextInfoAppInfo;

  /// Top bar's data usage button when Hearth may not read usage stats yet
  ///
  /// In en, this message translates to:
  /// **'Grant Usage Permission'**
  String get dataWidgetGrantPermission;

  /// Top bar: data used today; usage is an amount like 5.00 MB, shown in bold
  ///
  /// In en, this message translates to:
  /// **'Daily: {usage}'**
  String dataWidgetDaily(String usage);

  /// Top bar: data used this week; usage is an amount like 5.00 MB, shown in bold
  ///
  /// In en, this message translates to:
  /// **'Weekly: {usage}'**
  String dataWidgetWeekly(String usage);

  /// Top bar: data used this month; usage is an amount like 5.00 MB, shown in bold
  ///
  /// In en, this message translates to:
  /// **'Monthly: {usage}'**
  String dataWidgetMonthly(String usage);

  /// Top bar weather: the temperature (like 27°C) and the coming rain, snow or storm (like 80% Rain today)
  ///
  /// In en, this message translates to:
  /// **'{temperature} • {warning}'**
  String weatherWidgetTemperatureWithWarning(
    String temperature,
    String warning,
  );

  /// Top bar weather warning: rain expected. when is today, tomorrow or other; for other, day is the weekday's short name (Mon, Tue...)
  ///
  /// In en, this message translates to:
  /// **'{when, select, today{Rain today} tomorrow{Rain tomorrow} other{Rain on {day}}}'**
  String weatherTextRain(String when, String day);

  /// Top bar weather warning: snow expected. when is today, tomorrow or other; for other, day is the weekday's short name (Mon, Tue...)
  ///
  /// In en, this message translates to:
  /// **'{when, select, today{Snow today} tomorrow{Snow tomorrow} other{Snow on {day}}}'**
  String weatherTextSnow(String when, String day);

  /// Top bar weather warning: a thunderstorm expected. when is today, tomorrow or other; for other, day is the weekday's short name (Mon, Tue...)
  ///
  /// In en, this message translates to:
  /// **'{when, select, today{Storm today} tomorrow{Storm tomorrow} other{Storm on {day}}}'**
  String weatherTextStorm(String when, String day);

  /// Top bar weather warning with its chance: percent is a number, forecast is one of the weatherText warnings
  ///
  /// In en, this message translates to:
  /// **'{percent}% {forecast}'**
  String weatherTextChance(int percent, String forecast);

  /// Search: button in the choice of apps for a title, and the detail line under the focused result; apps is one app name, or several joined by searchAppsOr
  ///
  /// In en, this message translates to:
  /// **'Watch on {apps}'**
  String searchWatchOn(String apps);

  /// Search: button in the choice of stores for a title that can only be rented or bought
  ///
  /// In en, this message translates to:
  /// **'Rent or buy on {app}'**
  String searchRentOrBuyOn(String app);

  /// Search: last button in the choice of apps for a title; opens the title's Google TV page
  ///
  /// In en, this message translates to:
  /// **'More ways to watch (Google TV)'**
  String get searchMoreWaysToWatch;

  /// Search box hint while the microphone is listening
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get searchListening;

  /// Search box hint
  ///
  /// In en, this message translates to:
  /// **'Search films and shows'**
  String get searchHint;

  /// Search: help line under the search box
  ///
  /// In en, this message translates to:
  /// **'Type, or press the mic and say it.'**
  String get searchEntryHelp;

  /// Search: added to the help line only while a phone remote is known to be connected
  ///
  /// In en, this message translates to:
  /// **'Your phone\'s remote is open: you can type there too.'**
  String get searchEntryPhoneHelp;

  /// Search: the mic button next to the search box (tooltip and screen reader label)
  ///
  /// In en, this message translates to:
  /// **'Say what to find'**
  String get searchMic;

  /// Hearth's on-screen keyboard: the space bar
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get keyboardSpace;

  /// Hearth's on-screen keyboard: deletes the letter before the cursor (screen reader label)
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get keyboardDelete;

  /// Hearth's on-screen keyboard: makes the next letter a capital (screen reader label)
  ///
  /// In en, this message translates to:
  /// **'Capital letter'**
  String get keyboardShift;

  /// Hearth's on-screen keyboard: switches to numbers and symbols
  ///
  /// In en, this message translates to:
  /// **'?123'**
  String get keyboardSymbols;

  /// Hearth's on-screen keyboard: switches back to letters
  ///
  /// In en, this message translates to:
  /// **'ABC'**
  String get keyboardLetters;

  /// Hearth's on-screen keyboard: the mic key (screen reader label)
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get keyboardMic;

  /// Hearth's on-screen keyboard: hands typing to the phone remote; shown only while one is connected
  ///
  /// In en, this message translates to:
  /// **'Type on your phone'**
  String get keyboardPhone;

  /// Hearth's on-screen keyboard: opens Android's keyboard chooser (screen reader label)
  ///
  /// In en, this message translates to:
  /// **'TV keyboards'**
  String get keyboardTvKeyboards;

  /// Hearth's on-screen keyboard: the action key in a search box
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get keyboardSearch;

  /// Hearth's on-screen keyboard: the action key when another field follows
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get keyboardNext;

  /// Hearth's on-screen keyboard: note when the TV's own keyboard is Google TV's phone keyboard
  ///
  /// In en, this message translates to:
  /// **'The TV\'s keyboard is set to type on a phone, so this is Hearth\'s own.'**
  String get keyboardPhoneStuck;

  /// Settings > Set up Hearth: heading over the keyboard item
  ///
  /// In en, this message translates to:
  /// **'Typing'**
  String get keyboardSetupHeading;

  /// Settings > Set up Hearth: the item that lets Hearth put the TV's on-screen keyboard back
  ///
  /// In en, this message translates to:
  /// **'On-screen keyboard first'**
  String get keyboardSetupTitle;

  /// Settings > Set up Hearth > On-screen keyboard first: why
  ///
  /// In en, this message translates to:
  /// **'A phone with the Google TV app can leave the TV\'s keyboard set to the phone after it goes away, and then text boxes wait for a phone that isn\'t there. Hearth always shows an on-screen keyboard and the mic in its own boxes. With this, it also puts the TV\'s on-screen keyboard back when no phone is there, for every app.'**
  String get keyboardSetupWhy;

  /// Settings > Set up Hearth > On-screen keyboard first: already allowed
  ///
  /// In en, this message translates to:
  /// **'Hearth may put the TV\'s on-screen keyboard back.'**
  String get keyboardSetupDone;

  /// Search results page: pill for titles included in an app on this TV
  ///
  /// In en, this message translates to:
  /// **'Watch now'**
  String get searchTabWatchNow;

  /// Search results page: pill for titles that can be rented or bought in a store on this TV
  ///
  /// In en, this message translates to:
  /// **'Rent or buy'**
  String get searchTabRentOrBuy;

  /// Search results page: pill for titles only on apps that aren't on this TV
  ///
  /// In en, this message translates to:
  /// **'Other apps'**
  String get searchTabOtherApps;

  /// Search results page, Rent or buy pill: a card's detail line; apps is a list of store names
  ///
  /// In en, this message translates to:
  /// **'Rent or buy · {apps}'**
  String searchGridRentOrBuyApps(String apps);

  /// Search results page, Other apps pill: a card's detail line when no service is known
  ///
  /// In en, this message translates to:
  /// **'Where to watch: Google TV'**
  String get searchGridWhereToWatchGoogleTv;

  /// Search results page, Other apps pill: a card's detail line; services is one or two streaming service names
  ///
  /// In en, this message translates to:
  /// **'On {services} (not on this TV)'**
  String searchGridElsewhere(String services);

  /// Search results page: how many titles were found, beside the search
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{count} results}}'**
  String searchGridResults(int count);

  /// Search results page: the selected pill has no titles; query is what was searched
  ///
  /// In en, this message translates to:
  /// **'Nothing here for “{query}”.'**
  String searchGridNothingHere(String query);

  /// Search results page: attribution at the bottom, which TMDB's terms ask for
  ///
  /// In en, this message translates to:
  /// **'Where to watch from TMDB (via JustWatch). This product uses the TMDB API but is not endorsed or certified by TMDB.'**
  String get searchGridTmdbNotice;

  /// Search: the last of several app names; apps is the others, joined by searchListSeparator (A, B or C)
  ///
  /// In en, this message translates to:
  /// **'{apps} or {last}'**
  String searchAppsOr(String apps, String last);

  /// Search: what goes between names in a list of apps or services (Netflix, Disney+)
  ///
  /// In en, this message translates to:
  /// **', '**
  String get searchListSeparator;

  /// Search results row, heading while Ask Google is focused; query is what was searched
  ///
  /// In en, this message translates to:
  /// **'Ask Google “{query}”'**
  String searchAskGoogleQuery(String query);

  /// Search results row, under the heading while Ask Google is focused
  ///
  /// In en, this message translates to:
  /// **'For questions, the weather and anything else that isn\'t a show'**
  String get searchAskGoogleDetail;

  /// Search results row heading while the search runs; query is what was searched
  ///
  /// In en, this message translates to:
  /// **'Searching for “{query}”…'**
  String searchSearchingFor(String query);

  /// Search results row heading when the search couldn't be done
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search right now. Check the internet connection.'**
  String get searchFailed;

  /// Search results row heading when the search found no titles; query is what was searched
  ///
  /// In en, this message translates to:
  /// **'Nothing found for “{query}”'**
  String searchNothingFound(String query);

  /// Search results row heading when titles were found but none is watchable in this TV's apps
  ///
  /// In en, this message translates to:
  /// **'Nothing for “{query}” in your apps right now'**
  String searchNothingInYourApps(String query);

  /// Search results row, under searchNothingInYourApps; More results is the searchMoreResults card
  ///
  /// In en, this message translates to:
  /// **'See where else it\'s available in More results.'**
  String get searchSeeMoreResults;

  /// Search results row: card that opens every result in a grid
  ///
  /// In en, this message translates to:
  /// **'More results'**
  String get searchMoreResults;

  /// Search results row, under More results: how many titles were found
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title} other{{count} titles}}'**
  String searchTitles(int count);

  /// Search results row: last card, which hands the same words to Google TV's own search
  ///
  /// In en, this message translates to:
  /// **'Ask Google'**
  String get searchAskGoogle;

  /// Search results row, under Ask Google: what was searched, in the language's quotation marks
  ///
  /// In en, this message translates to:
  /// **'“{query}”'**
  String searchQuoted(String query);

  /// Search: kind of title on a result card, after its year (2014 · Film)
  ///
  /// In en, this message translates to:
  /// **'Film'**
  String get searchKindFilm;

  /// Search: kind of title on a result card, after its year (2022 · Series)
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get searchKindSeries;

  /// Name of a background gradient, under its swatch in the gradient wallpaper picker
  ///
  /// In en, this message translates to:
  /// **'Pitch Black'**
  String get gradientNamePitchBlack;

  /// Name of a background gradient, under its swatch in the gradient wallpaper picker
  ///
  /// In en, this message translates to:
  /// **'Great Whale'**
  String get gradientNameGreatWhale;

  /// Name of a background gradient, under its swatch in the gradient wallpaper picker
  ///
  /// In en, this message translates to:
  /// **'Vicious Stance'**
  String get gradientNameViciousStance;

  /// Name of a background gradient, under its swatch in the gradient wallpaper picker
  ///
  /// In en, this message translates to:
  /// **'Teen Notebook'**
  String get gradientNameTeenNotebook;

  /// Name of a background gradient, under its swatch in the gradient wallpaper picker
  ///
  /// In en, this message translates to:
  /// **'Old Hat'**
  String get gradientNameOldHat;

  /// Name of a background gradient, under its swatch in the gradient wallpaper picker
  ///
  /// In en, this message translates to:
  /// **'Burning Spring'**
  String get gradientNameBurningSpring;

  /// Name of a background gradient, under its swatch in the gradient wallpaper picker
  ///
  /// In en, this message translates to:
  /// **'Desert Hump'**
  String get gradientNameDesertHump;

  /// Name of a background gradient, under its swatch in the gradient wallpaper picker
  ///
  /// In en, this message translates to:
  /// **'Faraway River'**
  String get gradientNameFarawayRiver;

  /// Name of a background gradient, under its swatch in the gradient wallpaper picker
  ///
  /// In en, this message translates to:
  /// **'Saint Petersburg'**
  String get gradientNameSaintPetersburg;

  /// Name of a background gradient, under its swatch in the gradient wallpaper picker
  ///
  /// In en, this message translates to:
  /// **'African Field'**
  String get gradientNameAfricanField;

  /// Name of a background gradient, under its swatch in the gradient wallpaper picker
  ///
  /// In en, this message translates to:
  /// **'Grass Shampoo'**
  String get gradientNameGrassShampoo;

  /// Hearth update dialog: the update check found no release built for this TV
  ///
  /// In en, this message translates to:
  /// **'No release has an APK for this device'**
  String get updateErrorNoApk;

  /// Hearth update dialog: GitHub couldn't be reached or answered with an error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check for updates'**
  String get updateErrorCheckFailed;

  /// Hearth update dialog: the new version's APK couldn't be downloaded
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download the update'**
  String get updateErrorDownloadFailed;

  /// Updates page: the line under HearthTube, a companion app
  ///
  /// In en, this message translates to:
  /// **'YouTube for Hearth; follows your Hearth profile'**
  String get serviceHearthTubeDescription;

  /// Home Assistant page: shown next to Notifications or Dashboard panel when it is on
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get haSummaryOn;

  /// Home Assistant page: shown next to a feature that is off
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get haSummaryOff;

  /// Home Assistant page: shown next to TV status while the TV reports to Home Assistant
  ///
  /// In en, this message translates to:
  /// **'Reporting'**
  String get haSummaryReporting;

  /// Home Assistant notifications page: the test pop-up could not show; {path} is where Setup & permissions is
  ///
  /// In en, this message translates to:
  /// **'Turn on Home Button Fix ({path}); it shows the pop-ups.'**
  String haNotificationsNeedsFix(String path);

  /// Home Assistant notifications page: the on/off switch
  ///
  /// In en, this message translates to:
  /// **'Show Home Assistant notifications'**
  String get haNotificationsShow;

  /// Home Assistant notifications page: row that shows a test pop-up
  ///
  /// In en, this message translates to:
  /// **'Send a test notification'**
  String get haNotificationsSendTest;

  /// Home Assistant notifications page: how to set it up; {host} is the TV's IP address, {path} is where Setup & permissions is. The integration's name stays in English, as Home Assistant shows it
  ///
  /// In en, this message translates to:
  /// **'In Home Assistant, add the \"Notifications for Android TV / Fire TV\" integration with host {host}. Then send notifications to it from automations, for example for the doorbell or when the laundry is done.\n\nOnly devices on your home network can send them (port 7676). Pop-ups appear over any app and need Home Button Fix ({path}) to be on.'**
  String haNotificationsHelp(String host, String path);

  /// Home Assistant notifications page: stands in for the host while the TV's IP address is unknown
  ///
  /// In en, this message translates to:
  /// **'(this TV\'s IP address)'**
  String get haNotificationsThisTvIp;

  /// Dashboard panel page: shown after Save
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get haPanelSaved;

  /// Dashboard panel page: shown after Save while no token is saved
  ///
  /// In en, this message translates to:
  /// **'Saved. Add an access token to sign in.'**
  String get haPanelSavedNoToken;

  /// Dashboard panel page: shown after the phone sent its setup
  ///
  /// In en, this message translates to:
  /// **'Received the address and token from your phone'**
  String get haPanelReceived;

  /// Dashboard panel page: switch; pressing Right on the remote at the screen's right edge slides the panel in
  ///
  /// In en, this message translates to:
  /// **'Right at the right edge opens the panel'**
  String get haPanelRightEdge;

  /// Dashboard panel page: row that opens the QR code dialog, and that dialog's title
  ///
  /// In en, this message translates to:
  /// **'Set up from your phone'**
  String get haSetUpFromPhone;

  /// Dashboard panel page: text field label (Home Assistant's name for the token)
  ///
  /// In en, this message translates to:
  /// **'Long-lived access token'**
  String get haPanelTokenLabel;

  /// Dashboard panel page: hint in the token field once a token is saved
  ///
  /// In en, this message translates to:
  /// **'Saved (type a new one to replace it)'**
  String get haPanelTokenSavedHint;

  /// Dashboard panel page: text field label for the Home Assistant dashboard path
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get haPanelDashboardLabel;

  /// Dashboard panel page: note at the bottom; {tvStatus} is the TV status page's title
  ///
  /// In en, this message translates to:
  /// **'On for this profile only. The panel shows a dashboard from the address under {tvStatus}, signed in with the token. Create the token in Home Assistant while logged in as a non-admin user made for this TV (profile page, Security tab).'**
  String haPanelHelp(String tvStatus);

  /// TV status page: shown after Save with the address or webhook empty
  ///
  /// In en, this message translates to:
  /// **'Status reporting is off'**
  String get haStatusReportingOff;

  /// TV status page: shown after Save with an address and webhook
  ///
  /// In en, this message translates to:
  /// **'Saved: reporting to Home Assistant'**
  String get haStatusSaved;

  /// TV status page: text field label
  ///
  /// In en, this message translates to:
  /// **'Home Assistant address'**
  String get haStatusAddressLabel;

  /// TV status page: text field label
  ///
  /// In en, this message translates to:
  /// **'Webhook ID'**
  String get haStatusWebhookLabel;

  /// TV status page: row when notification access lets the TV report what's playing
  ///
  /// In en, this message translates to:
  /// **'Now playing: on'**
  String get haStatusNowPlayingOn;

  /// TV status page: row that opens the notification access screen
  ///
  /// In en, this message translates to:
  /// **'Now playing: turn on notification access'**
  String get haStatusNowPlayingOff;

  /// TV status page: note at the bottom
  ///
  /// In en, this message translates to:
  /// **'The TV sends Home Assistant what\'s on: the app, what\'s playing, the Google TV profile, and kids screen time. It only sends to the address above, as changes happen. The create button needs an administrator\'s token (send it from your phone: Dashboard panel, Set up from your phone); it is only used for that, so delete the token in Home Assistant afterward.'**
  String get haStatusHelp;

  /// Set up from your phone dialog: shown when the TV has no local network address
  ///
  /// In en, this message translates to:
  /// **'This TV isn\'t on the home network, so the phone can\'t reach it.'**
  String get haPhoneSetupNoNetwork;

  /// Set up from your phone dialog: under the QR code. Send is the button on the phone's page, which is in English
  ///
  /// In en, this message translates to:
  /// **'Scan with a phone on the same Wi-Fi, paste the Home Assistant address and access token, and tap Send. The page only works while this is open.'**
  String get haPhoneSetupScan;

  /// Profiles page: row that opens Google TV's profile chooser; also a remote button action
  ///
  /// In en, this message translates to:
  /// **'Switch profile'**
  String get profilesSwitchProfile;

  /// Profiles page row, and the title of the parent PIN screens and of the remove/change dialog
  ///
  /// In en, this message translates to:
  /// **'Parent PIN'**
  String get parentPinTitle;

  /// Profiles page: shown next to Parent PIN when a PIN is set
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get parentPinOn;

  /// Profiles page: shown next to Parent PIN when no PIN is set
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get parentPinOff;

  /// PIN screen title: asks for the PIN before changing or removing it
  ///
  /// In en, this message translates to:
  /// **'Current parent PIN'**
  String get parentPinCurrent;

  /// Parent PIN dialog: button
  ///
  /// In en, this message translates to:
  /// **'Remove PIN'**
  String get parentPinRemove;

  /// Parent PIN dialog: button
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get parentPinChange;

  /// PIN screen title: choosing a new parent PIN
  ///
  /// In en, this message translates to:
  /// **'New parent PIN'**
  String get parentPinNew;

  /// PIN screen: under New parent PIN
  ///
  /// In en, this message translates to:
  /// **'Needed to change the launcher in Google TV kids profiles'**
  String get parentPinNewSubtitle;

  /// Family settings: shown when this TV had its own Parent PIN before joining the household and the other TVs use a different one
  ///
  /// In en, this message translates to:
  /// **'Use your other TVs\' Parent PIN'**
  String get parentPinHouseholdUse;

  /// PIN screen title: entering the household's Parent PIN to use it on this TV too
  ///
  /// In en, this message translates to:
  /// **'Your other TVs\' Parent PIN'**
  String get parentPinHouseholdTitle;

  /// PIN screen: under Your other TVs' Parent PIN
  ///
  /// In en, this message translates to:
  /// **'Enter the Parent PIN your other TVs use, and this TV uses it too'**
  String get parentPinHouseholdSubtitle;

  /// Settings > Family > Parent PIN, when the Hearth integration in Home Assistant sets the parent PINs
  ///
  /// In en, this message translates to:
  /// **'Set in Home Assistant'**
  String get parentPinFromHa;

  /// Shown when the Parent PIN is opened on a TV whose parent PINs come from Home Assistant
  ///
  /// In en, this message translates to:
  /// **'Each adult\'s parent PIN is set in Home Assistant (Hearth > Configure > Parent PINs), and any of them works here. To change one, change it there.'**
  String get parentPinFromHaBody;

  /// PIN screen title: confirming the new parent PIN
  ///
  /// In en, this message translates to:
  /// **'Enter the PIN again'**
  String get parentPinConfirm;

  /// Dialog title in a kids profile when no parent PIN is set
  ///
  /// In en, this message translates to:
  /// **'Ask a parent'**
  String get parentPinAskTitle;

  /// Ask a parent dialog: {settings}, {profiles} and {parentPin} are the Settings, Profiles and Parent PIN titles
  ///
  /// In en, this message translates to:
  /// **'Launcher settings are locked in kids profiles. A parent can set a PIN in {settings} → {profiles} → {parentPin} from their own profile.'**
  String parentPinAskBody(String settings, String profiles, String parentPin);

  /// PIN screen in a kids profile: under Parent PIN
  ///
  /// In en, this message translates to:
  /// **'Kids profile: enter the parent PIN to change the launcher'**
  String get parentPinKidsSubtitle;

  /// TV status: button that makes the helpers and the automation in Home Assistant and turns reporting on
  ///
  /// In en, this message translates to:
  /// **'Create it in Home Assistant for me'**
  String get haStatusCreate;

  /// TV status: while Hearth makes the helpers and the automation
  ///
  /// In en, this message translates to:
  /// **'Setting up Home Assistant…'**
  String get haStatusCreating;

  /// TV status: Hearth made it; {automation} is the automation's name
  ///
  /// In en, this message translates to:
  /// **'Done. Home Assistant has the automation \"{automation}\" and its helpers, and this TV is reporting to it.'**
  String haStatusCreated(String automation);

  /// TV status: the token isn't an administrator's
  ///
  /// In en, this message translates to:
  /// **'Home Assistant wouldn\'t let this TV\'s token make them. Use an administrator\'s token (Home Assistant address and token), or make the automation yourself and enter its webhook ID.'**
  String get haStatusNotAdmin;

  /// TV status: Home Assistant isn't set up on this TV yet
  ///
  /// In en, this message translates to:
  /// **'Add Home Assistant\'s address and token first (Set up from phone), then try again.'**
  String get haStatusNotSetUp;

  /// TV status: something went wrong making it in Home Assistant
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t set it up in Home Assistant. Check its address and token, or enter a webhook ID by hand.'**
  String get haStatusCreateFailed;

  /// PIN screen: a parent's phone was sent a request to allow this instead of the PIN
  ///
  /// In en, this message translates to:
  /// **'Asked a parent\'s phone. Allow it there, or enter the PIN here.'**
  String get parentPinPhoneAsked;

  /// PIN screen for a Hearth notice's button: the adults' phones were asked too
  ///
  /// In en, this message translates to:
  /// **'Sent to your phone. Answer there, or enter the PIN here.'**
  String get noticeSentToPhone;

  /// Brief message: a Hearth notice's button ran after the Parent PIN
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get noticeDone;

  /// Brief message: a Hearth notice's button waits for an adult's answer on their phone
  ///
  /// In en, this message translates to:
  /// **'Sent to your phone'**
  String get noticeSent;

  /// Brief message: the Hearth notice whose button was pressed no longer exists
  ///
  /// In en, this message translates to:
  /// **'That\'s already been answered'**
  String get noticeGone;

  /// Brief message: this Home Assistant can't take a notice's button from the TV
  ///
  /// In en, this message translates to:
  /// **'Answer this on your phone'**
  String get noticeUsePhone;

  /// Brief message: Home Assistant refused a notice's button because of too many tries
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Try again later.'**
  String get noticeTooMany;

  /// Brief message: a notice's button didn't get through, or Home Assistant couldn't run it
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Try again.'**
  String get noticeFailed;

  /// PIN screen: the parent's phone answered Deny
  ///
  /// In en, this message translates to:
  /// **'Not allowed from the phone. Enter the PIN here.'**
  String get parentPinPhoneDenied;

  /// PIN pad: too many wrong PINs in a row, so it waits; {seconds} is how long is left
  ///
  /// In en, this message translates to:
  /// **'TOO MANY TRIES. WAIT {seconds} s'**
  String parentPinLocked(int seconds);

  /// PIN screen: small capitals above the digits after a wrong PIN
  ///
  /// In en, this message translates to:
  /// **'WRONG PIN'**
  String get parentPinWrong;

  /// PIN screen: small capitals above the digits
  ///
  /// In en, this message translates to:
  /// **'ENTER PIN'**
  String get parentPinEnter;

  /// Profile switch card: greets the profile Hearth is switching to
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String profileSwitchGreeting(String name);

  /// Profile switch card: before Hearth knows the profile's name
  ///
  /// In en, this message translates to:
  /// **'Setting up this profile…'**
  String get profileSwitchSettingUp;

  /// A Google TV profile's name, marked as a kids profile (Profile Pairing and Hearth on other profiles)
  ///
  /// In en, this message translates to:
  /// **'{name} (kids)'**
  String profilesKidsName(String name);

  /// Profile Pairing: summary when the chosen app profile is unknown; the app's own profile picker shows
  ///
  /// In en, this message translates to:
  /// **'Show the picker'**
  String get pairingShowPicker;

  /// Profile Pairing: option and summary; the app always asks who's watching
  ///
  /// In en, this message translates to:
  /// **'Always show the picker'**
  String get pairingAlwaysShowPicker;

  /// Profile Pairing: summary; {profile} is the app profile Hearth matched by name
  ///
  /// In en, this message translates to:
  /// **'{profile} (matched by name)'**
  String pairingMatchedByName(String profile);

  /// Profile Pairing: summary when no app profile matches by name
  ///
  /// In en, this message translates to:
  /// **'No match yet: shows the picker'**
  String get pairingNoMatchYet;

  /// Profile Pairing page: warning row that opens Setup & permissions
  ///
  /// In en, this message translates to:
  /// **'Profile Pairing is off. Set it up'**
  String get pairingOffSetUp;

  /// Profile Pairing page: note at the bottom; {shortName} and {fullName} are example names
  ///
  /// In en, this message translates to:
  /// **'When Hearth opens one of these apps, it picks the app profile paired with the Google TV profile. Hearth matches names by itself (\"{shortName}\" goes with \"{fullName}\"); change any pairing here. Without a match, the app\'s own picker shows.'**
  String pairingFooter(String shortName, String fullName);

  /// Profile Pairing page: under an app that isn't installed
  ///
  /// In en, this message translates to:
  /// **'Not installed'**
  String get pairingAppNotInstalled;

  /// Profile Pairing page: under an app with pairing turned off
  ///
  /// In en, this message translates to:
  /// **'Off: the app\'s own picker shows'**
  String get pairingAppOff;

  /// Profile Pairing page: under an app whose profiles Hearth hasn't seen
  ///
  /// In en, this message translates to:
  /// **'Open it once from Hearth so Hearth can learn its profiles'**
  String get pairingAppNotSeen;

  /// Profile Pairing page: under an app, how many of its profiles Hearth has seen
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 profile found} other{{count} profiles found}}'**
  String pairingAppProfilesFound(int count);

  /// Profile Pairing app page: option; {profile} is the app profile that matches
  ///
  /// In en, this message translates to:
  /// **'Match by name ({profile})'**
  String pairingMatchByName(String profile);

  /// Profile Pairing app page: option when no app profile matches yet
  ///
  /// In en, this message translates to:
  /// **'Match by name (no match yet)'**
  String get pairingMatchByNameNone;

  /// Profile Pairing app page: dialog title; {profile} is a Google TV profile, {app} a streaming app
  ///
  /// In en, this message translates to:
  /// **'{profile} in {app}'**
  String pairingProfileInApp(String profile, String app);

  /// Profile Pairing app page: switch; {app} is the streaming app
  ///
  /// In en, this message translates to:
  /// **'Pair profiles in {app}'**
  String pairingPairIn(String app);

  /// Profile Pairing app page: note when Hearth hasn't seen the app's profiles
  ///
  /// In en, this message translates to:
  /// **'Hearth hasn\'t seen this app\'s profiles yet. Open it once from Hearth, then come back.'**
  String get pairingAppNotSeenFooter;

  /// Profile Pairing app page: note; {profiles} lists the app's profile names
  ///
  /// In en, this message translates to:
  /// **'Profiles in this app: {profiles}. Google TV profiles appear here once Hearth has seen them.'**
  String pairingAppProfilesFooter(String profiles);

  /// Setup & permissions step: how to turn on an accessibility service in Android's settings; {service} is the service's name as Android shows it (in English)
  ///
  /// In en, this message translates to:
  /// **'On the next screen, scroll down to Services, select \"{service}\", then turn on Enable and confirm. Press Back until you\'re home again.'**
  String setupAccessibilityInstructions(String service);

  /// Setup & permissions step: warning under an accessibility step; {command} is an adb command
  ///
  /// In en, this message translates to:
  /// **'If Android says the setting is restricted, run this once from a computer:\n{command}'**
  String setupRestrictedWarning(String command);

  /// Setup & permissions step title: make Hearth the default launcher
  ///
  /// In en, this message translates to:
  /// **'Hearth TV as the home app'**
  String get setupDefaultLauncherTitle;

  /// Setup & permissions step: why it matters
  ///
  /// In en, this message translates to:
  /// **'Keeps kids profiles from blocking Hearth.'**
  String get setupDefaultLauncherWhy;

  /// Setup & permissions step: what to do in Android's settings
  ///
  /// In en, this message translates to:
  /// **'On the next screen, choose Hearth TV.'**
  String get setupDefaultLauncherInstructions;

  /// Setup & permissions step title: Hearth's accessibility service that makes Home open Hearth
  ///
  /// In en, this message translates to:
  /// **'Home Button Fix'**
  String get setupHomeFixTitle;

  /// Setup & permissions step: why it matters
  ///
  /// In en, this message translates to:
  /// **'The Home button opens Hearth instead of Google TV.'**
  String get setupHomeFixWhy;

  /// Setup & permissions step title
  ///
  /// In en, this message translates to:
  /// **'Notification access'**
  String get setupNotificationsTitle;

  /// Setup & permissions step: why it matters
  ///
  /// In en, this message translates to:
  /// **'Shows notifications and what\'s playing.'**
  String get setupNotificationsWhy;

  /// Setup & permissions step: what to do; {service} is the service's name as Android shows it (in English)
  ///
  /// In en, this message translates to:
  /// **'On the next screen, select \"{service}\" and allow it.'**
  String setupNotificationsInstructions(String service);

  /// Setup & permissions step title: permission to install apps
  ///
  /// In en, this message translates to:
  /// **'Installing updates'**
  String get setupInstallTitle;

  /// Setup & permissions step: why it matters
  ///
  /// In en, this message translates to:
  /// **'Lets Hearth update itself and install companion apps.'**
  String get setupInstallWhy;

  /// Setup & permissions step: what to do in Android's settings
  ///
  /// In en, this message translates to:
  /// **'On the next screen, turn on Hearth TV.'**
  String get setupInstallInstructions;

  /// Setup & permissions step: why Profile Pairing matters
  ///
  /// In en, this message translates to:
  /// **'Picks your profile in Netflix, Disney+, Apple TV, HBO Max and Paramount+.'**
  String get setupPairingWhy;

  /// Setup & permissions step title: Hearth's text-to-speech engine
  ///
  /// In en, this message translates to:
  /// **'Hearth voice'**
  String get setupVoiceTitle;

  /// Setup & permissions step: why Hearth voice matters
  ///
  /// In en, this message translates to:
  /// **'Lets Profile Pairing hear Netflix\'s profile screen. Other apps keep Google\'s voice.'**
  String get setupVoiceWhy;

  /// Setup & permissions step: what to do in Android's text-to-speech settings; {engine} is the engine's name as Android shows it (in English)
  ///
  /// In en, this message translates to:
  /// **'On the next screen, under Preferred engine, choose \"{engine}\", then OK on the warning (Hearth only listens to the streaming apps). Press Back to return.'**
  String setupVoiceInstructions(String engine);

  /// Setup & permissions step dialog: button that opens Android's settings screen
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get setupOpenSettings;

  /// Dialog when Android couldn't open a settings screen; an adb command follows
  ///
  /// In en, this message translates to:
  /// **'This TV wouldn\'t open that Settings screen. Run this once from a computer instead:'**
  String get setupAdbFallback;

  /// Setup & permissions page: under the title, how many required steps are done
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String setupProgress(int done, int total);

  /// Remote buttons page: row that starts remapping a button
  ///
  /// In en, this message translates to:
  /// **'Remap a button'**
  String get remoteButtonsRemapButton;

  /// Remote buttons page: name of a button Android gives no name; {keyCode} is its key code
  ///
  /// In en, this message translates to:
  /// **'Button {keyCode}'**
  String remoteButtonsButtonNumber(String keyCode);

  /// Remote buttons page: a press or hold that keeps the button's normal job
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get remoteButtonsNormal;

  /// Remote buttons page: dialog title while waiting for a button press
  ///
  /// In en, this message translates to:
  /// **'Press a remote button'**
  String get remoteButtonsCaptureTitle;

  /// Remote buttons page: dialog text while waiting for a button press
  ///
  /// In en, this message translates to:
  /// **'Press the button you want to remap. Press Back to cancel.'**
  String get remoteButtonsCaptureBody;

  /// Remote buttons page: dialog title when remapping can't start
  ///
  /// In en, this message translates to:
  /// **'Turn on Home Button Fix first'**
  String get remoteButtonsNeedsFixTitle;

  /// Remote buttons page: dialog text; {path} is where Setup & permissions is
  ///
  /// In en, this message translates to:
  /// **'Remapping needs Home Button Fix ({path}).'**
  String remoteButtonsNeedsFixBody(String path);

  /// Remote buttons page: dialog title for a button that can't be remapped
  ///
  /// In en, this message translates to:
  /// **'Can\'t remap that button'**
  String get remoteButtonsCantRemapTitle;

  /// Remote buttons page: dialog text for a button that can't be remapped
  ///
  /// In en, this message translates to:
  /// **'The arrows, OK, Back, Home and power keep their normal job.'**
  String get remoteButtonsCantRemapBody;

  /// Remote buttons page: option for what a short press does; {action} is the current action
  ///
  /// In en, this message translates to:
  /// **'Press: {action}'**
  String remoteButtonsPressOption(String action);

  /// Remote buttons page: option for what holding the button does; {action} is the current action
  ///
  /// In en, this message translates to:
  /// **'Hold: {action}'**
  String remoteButtonsHoldOption(String action);

  /// Settings > System: page and row for keeping Android's Privacy Sandbox (ad services) turned off; said simply for anyone
  ///
  /// In en, this message translates to:
  /// **'Ad tracking'**
  String get adSandboxTitle;

  /// Ad sandbox page: what the Privacy Sandbox is and what the switch does
  ///
  /// In en, this message translates to:
  /// **'Google can learn what you like from the apps you use on this TV and use it for ads. Hearth turns that off for everyone on this TV, kids profiles included, and keeps it off.'**
  String get adSandboxIntro;

  /// Ad sandbox page: the switch
  ///
  /// In en, this message translates to:
  /// **'Keep ad tracking off'**
  String get adSandboxKeepOff;

  /// Ad tracking page: under the switch, everything Hearth turns off is off
  ///
  /// In en, this message translates to:
  /// **'Off on this TV.'**
  String get adSandboxStatusOff;

  /// Ad tracking page: under the switch, kept off but something is still on (Hearth's debugging not set up yet)
  ///
  /// In en, this message translates to:
  /// **'Still on on this TV. Choose Turn it off now.'**
  String get adSandboxStatusOn;

  /// Ad tracking page: shown while ad tracking is still on; turns it off (the TV may ask to allow debugging once)
  ///
  /// In en, this message translates to:
  /// **'Turn it off now'**
  String get adSandboxTurnOffNow;

  /// Ad tracking page: under the switch, a parent let ad tracking stay on
  ///
  /// In en, this message translates to:
  /// **'On. Turn on Keep ad tracking off to stop it.'**
  String get adSandboxStatusAllowed;

  /// Ad sandbox page: none of the sandbox packages is on this TV
  ///
  /// In en, this message translates to:
  /// **'This TV doesn\'t have Google\'s ad tracking.'**
  String get adSandboxNone;

  /// Ad sandbox page: note under the switch
  ///
  /// In en, this message translates to:
  /// **'Your apps, the Play Store, voice search and casting all keep working.'**
  String get adSandboxNote;

  /// Ad sandbox page: note under the commands Hearth is about to run
  ///
  /// In en, this message translates to:
  /// **'The first time, the TV asks \"Allow debugging?\". Choose Always allow.'**
  String get adSandboxConfirmApproval;

  /// Remote buttons page: opt-in switch; the remote's YouTube button opens HearthTube instead of YouTube
  ///
  /// In en, this message translates to:
  /// **'YouTube button opens HearthTube'**
  String get remoteButtonsYouTubeOpensHearthTube;

  /// Remote buttons page: name of the remote's YouTube button (KEYCODE_BUTTON_3) in the list of remapped buttons
  ///
  /// In en, this message translates to:
  /// **'YouTube button'**
  String get remoteButtonsYouTubeButton;

  /// Remote buttons page: option that sets press to Hearth search and hold to Google's assistant
  ///
  /// In en, this message translates to:
  /// **'Tap for Hearth search, hold for Google'**
  String get remoteButtonsSearchPreset;

  /// Remote buttons page: option; the remap works only on Hearth's home screen
  ///
  /// In en, this message translates to:
  /// **'Only on Hearth\'s home screen: On'**
  String get remoteButtonsHomeOnlyOn;

  /// Remote buttons page: option; the remap works everywhere
  ///
  /// In en, this message translates to:
  /// **'Only on Hearth\'s home screen: Off'**
  String get remoteButtonsHomeOnlyOff;

  /// Remote buttons page: option that removes a button's remap
  ///
  /// In en, this message translates to:
  /// **'Restore normal button'**
  String get remoteButtonsRestore;

  /// Remote buttons page: title of the dialog that picks what a press or hold does
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get remoteButtonsActionTitle;

  /// Remote buttons page: action option
  ///
  /// In en, this message translates to:
  /// **'Open an app…'**
  String get remoteButtonsActionApp;

  /// Remote buttons page: action option
  ///
  /// In en, this message translates to:
  /// **'Switch to a TV input…'**
  String get remoteButtonsActionInput;

  /// Remote buttons page: action option
  ///
  /// In en, this message translates to:
  /// **'Switch profile (Google TV)'**
  String get remoteButtonsActionSwitchProfile;

  /// Remote buttons page: action option and its label
  ///
  /// In en, this message translates to:
  /// **'Hearth search (voice)'**
  String get remoteButtonsActionSearchVoice;

  /// Remote buttons page: action option and its label
  ///
  /// In en, this message translates to:
  /// **'Hearth search (keyboard)'**
  String get remoteButtonsActionSearchKeyboard;

  /// Remote buttons page: action option and its label; goes to Hearth's home screen
  ///
  /// In en, this message translates to:
  /// **'Hearth home'**
  String get remoteButtonsActionHome;

  /// Remote buttons page: action option and its label; puts the TV to sleep
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get remoteButtonsActionSleep;

  /// Remote buttons page: action option and its label; opens Android's settings
  ///
  /// In en, this message translates to:
  /// **'Android settings'**
  String get remoteButtonsActionAndroidSettings;

  /// Remote buttons page: title of the app list dialog
  ///
  /// In en, this message translates to:
  /// **'Open an app'**
  String get remoteButtonsPickAppTitle;

  /// Remote buttons page: title of the TV input list dialog
  ///
  /// In en, this message translates to:
  /// **'Switch to a TV input'**
  String get remoteButtonsPickInputTitle;

  /// Remote buttons page: dialog title when Home Assistant isn't set up
  ///
  /// In en, this message translates to:
  /// **'Connect Home Assistant first'**
  String get remoteButtonsHaConnectTitle;

  /// Remote buttons page: dialog text; {panel} is where the Dashboard panel page is, {row} its Set up from your phone row
  ///
  /// In en, this message translates to:
  /// **'Set up the Home Assistant panel ({panel} > {row}), then try again.'**
  String remoteButtonsHaConnectBody(String panel, String row);

  /// Remote buttons page: a Home Assistant scene to turn on; {name} is its name
  ///
  /// In en, this message translates to:
  /// **'Scene: {name}'**
  String remoteButtonsHaScene(String name);

  /// Remote buttons page: a Home Assistant script to run; {name} is its name
  ///
  /// In en, this message translates to:
  /// **'Run: {name}'**
  String remoteButtonsHaRun(String name);

  /// Remote buttons page: a Home Assistant button entity to press; {name} is its name
  ///
  /// In en, this message translates to:
  /// **'Press: {name}'**
  String remoteButtonsHaPress(String name);

  /// Remote buttons page: a Home Assistant light, switch or the like to toggle; {name} is its name
  ///
  /// In en, this message translates to:
  /// **'Toggle: {name}'**
  String remoteButtonsHaToggle(String name);

  /// Remote buttons page: a remapped button's row; {button} is its name, {press} and {hold} what a press and a hold do
  ///
  /// In en, this message translates to:
  /// **'{button}\nPress: {press}  ·  Hold: {hold}'**
  String remoteButtonsRowSummary(String button, String press, String hold);

  /// Remote buttons page: a remapped button's row when it only works on Hearth's home screen
  ///
  /// In en, this message translates to:
  /// **'{button}\nPress: {press}  ·  Hold: {hold}  ·  Home screen only'**
  String remoteButtonsRowSummaryHomeOnly(
    String button,
    String press,
    String hold,
  );

  /// Remote buttons page: note at the bottom; {path} is where Setup & permissions is
  ///
  /// In en, this message translates to:
  /// **'Needs Home Button Fix ({path}). A button with only a Hold action does that action on a press too. Hearth search opens HearthTube\'s own search while HearthTube is in front. Remaps pause while a kids screen time screen is showing.'**
  String remoteButtonsFooter(String path);

  /// TV & power page: row that opens Google TV's screensaver settings
  ///
  /// In en, this message translates to:
  /// **'Screensaver (Google Photos)'**
  String get tvPowerScreensaver;

  /// TV & power page: note under the screensaver row
  ///
  /// In en, this message translates to:
  /// **'Hearth uses Google TV\'s screensaver. Choose Google Photos (and which albums) or another source there.'**
  String get tvPowerScreensaverNote;

  /// TV & power page: row, and the title of its dialog
  ///
  /// In en, this message translates to:
  /// **'Sleep when idle'**
  String get tvPowerSleepWhenIdle;

  /// TV & power page: Sleep when idle is off
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get tvPowerSleepOff;

  /// TV & power page: Sleep when idle option in minutes
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String tvPowerMinutes(int minutes);

  /// TV & power page: Sleep when idle option in hours
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{1 hour} other{{hours} hours}}'**
  String tvPowerHours(int hours);

  /// Sleep when idle dialog: note; {path} is where Setup & permissions is
  ///
  /// In en, this message translates to:
  /// **'Playing video or music counts as activity. Needs Home Button Fix ({path}).'**
  String tvPowerSleepNote(String path);

  /// Accent colour swatch name on the Accent Color page
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get accentPurple;

  /// Accent colour swatch name on the Accent Color page
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get accentTeal;

  /// Accent colour swatch name on the Accent Color page
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get accentBlue;

  /// Accent colour swatch name on the Accent Color page
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get accentOrange;

  /// Accent colour swatch name on the Accent Color page (a deep pink)
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get accentPink;

  /// Accent colour swatch name on the Accent Color page
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get accentGreen;

  /// Accent colour swatch name on the Accent Color page
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get accentWhite;

  /// Accent colour swatch name on the Accent Color page
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get accentYellow;

  /// Accent colour swatch name on the Accent Color page
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get accentRed;

  /// Accent colour swatch name on the Accent Color page
  ///
  /// In en, this message translates to:
  /// **'Cyan'**
  String get accentCyan;

  /// Accent colour swatch name on the Accent Color page
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get accentIndigo;

  /// Accent colour swatch name on the Accent Color page
  ///
  /// In en, this message translates to:
  /// **'Lime'**
  String get accentLime;

  /// Accent colour swatch name on the Accent Color page
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get accentAmber;

  /// Accent colour swatch name on the Accent Color page (a lighter pink than Pink)
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get accentRose;

  /// Accent colour swatch name on the Accent Color page
  ///
  /// In en, this message translates to:
  /// **'Ice Blue'**
  String get accentIceBlue;

  /// Accent colour swatch name on the Accent Color page: Glint's warm orange accent
  ///
  /// In en, this message translates to:
  /// **'Ember'**
  String get accentEmber;

  /// Label next to the current colour's dot at the bottom of the Accent Color page
  ///
  /// In en, this message translates to:
  /// **'Selected Accent'**
  String get accentSelected;

  /// Card style choice on the Card style page, also shown next to Card style under Look
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get cardStyleDefault;

  /// Card style choice on the Card style page, also shown next to Card style under Look
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get cardStylePremium;

  /// Card style choice on the Card style page, also shown next to Card style under Look
  ///
  /// In en, this message translates to:
  /// **'Glow'**
  String get cardStyleGlow;

  /// Card style choice on the Card style page (a rounded square shape), also shown next to Card style under Look
  ///
  /// In en, this message translates to:
  /// **'Squircle'**
  String get cardStyleSquircle;

  /// Card style choice on the Card style page, also shown next to Card style under Look
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get cardStyleClassic;

  /// Card style choice on the Card style page, also shown next to Card style under Look
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get cardStyleMinimal;

  /// Card style choice on the Card style page, also shown next to Card style under Look
  ///
  /// In en, this message translates to:
  /// **'Capsule'**
  String get cardStyleCapsule;

  /// Card style choice on the Card style page: the look of the Glint apps (glass tiles, a warm accent ring). Glint is a name, not translated
  ///
  /// In en, this message translates to:
  /// **'Glint'**
  String get cardStyleGlint;

  /// Switch on the Dock & labels page
  ///
  /// In en, this message translates to:
  /// **'Favorites dock'**
  String get dockFavoritesDock;

  /// Explanation under the Favorites dock switch on the Dock & labels page; "the theme" is the card style
  ///
  /// In en, this message translates to:
  /// **'Shows Favorites as a bar along the bottom of the home screen, with Continue Watching above it and your other sections below. Its corners follow the theme.'**
  String get dockFavoritesDockDescription;

  /// Switch on the Dock & labels page: a blurred, see-through dock
  ///
  /// In en, this message translates to:
  /// **'Frosted dock'**
  String get dockFrosted;

  /// Switch on the Dock & labels page
  ///
  /// In en, this message translates to:
  /// **'Dark dock'**
  String get dockDark;

  /// Switch on the Dock & labels page
  ///
  /// In en, this message translates to:
  /// **'Dock shadow'**
  String get dockShadow;

  /// Switch on the Dock & labels page
  ///
  /// In en, this message translates to:
  /// **'Blur wallpaper below the dock'**
  String get dockBlurWallpaperBelow;

  /// Switch on the Wallpaper page: the background follows the focused app
  ///
  /// In en, this message translates to:
  /// **'Match selected app'**
  String get wallpaperMatchSelectedApp;

  /// Switch on the Wallpaper page
  ///
  /// In en, this message translates to:
  /// **'Bing Photo of the Day'**
  String get wallpaperBingPhotoOfTheDay;

  /// Row on the Wallpaper page that fetches today's Bing photo again
  ///
  /// In en, this message translates to:
  /// **'Refresh Now'**
  String get wallpaperRefreshNow;

  /// Error under Refresh Now on the Wallpaper page
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach Bing. Check your network connection.'**
  String get wallpaperBingError;

  /// Row on the Weather settings page; pressing it switches the unit. {unit} is Celsius (°C) or Fahrenheit (°F)
  ///
  /// In en, this message translates to:
  /// **'Temperature Unit: {unit}'**
  String statusBarTemperatureUnitValue(String unit);

  /// Row on the Weather settings page that opens the location search, when no place is chosen
  ///
  /// In en, this message translates to:
  /// **'Weather location: not set'**
  String get weatherLocationNotSet;

  /// Row on the Weather settings page that opens the location search; {place} is the chosen city
  ///
  /// In en, this message translates to:
  /// **'Weather location: {place}'**
  String weatherLocationValue(String place);

  /// Hint on the Weather settings page when the built-in weather fails to load
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the weather. It will retry automatically.'**
  String get statusBarWeatherLoadFailed;

  /// Hint on the Weather settings page when no location is set and no weather is available. Open-Meteo, Breezy Weather and Gadgetbridge are names
  ///
  /// In en, this message translates to:
  /// **'Choose a weather location above (weather from Open-Meteo, free, no account). Without one, weather comes from the Breezy Weather app if it\'s installed with Gadgetbridge sharing on.'**
  String get statusBarWeatherSourceHint;

  /// Title of the dialog that searches for the weather's place
  ///
  /// In en, this message translates to:
  /// **'Weather location'**
  String get weatherLocationTitle;

  /// Hint in the search field of the Weather location dialog
  ///
  /// In en, this message translates to:
  /// **'City or town'**
  String get weatherLocationHint;

  /// Shown in the Weather location dialog when a search finds nothing
  ///
  /// In en, this message translates to:
  /// **'No places found'**
  String get weatherLocationNoResults;

  /// Error in the Weather location dialog when the search fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the weather service. Check the network connection.'**
  String get weatherLocationSearchError;

  /// Note at the bottom of the Weather location dialog; Open-Meteo.com is a name
  ///
  /// In en, this message translates to:
  /// **'Weather by Open-Meteo.com: free, no account. Only the chosen place\'s coordinates are sent.'**
  String get weatherLocationPrivacyNote;

  /// Button in the Weather location dialog that runs the search
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get weatherLocationSearch;

  /// Preview at the top of the Date and time format page when the saved pattern can't be used
  ///
  /// In en, this message translates to:
  /// **'Invalid format'**
  String get dateTimeInvalidFormat;

  /// Preview at the top of the Date and time format page when no format is chosen
  ///
  /// In en, this message translates to:
  /// **'Select formats below'**
  String get dateTimeSelectFormats;

  /// Choice on the Data Usage Period page: the status bar shows today's data usage
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get dataUsageDaily;

  /// Choice on the Data Usage Period page
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get dataUsageWeekly;

  /// Choice on the Data Usage Period page
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get dataUsageMonthly;

  /// Heading on the Continue Watching Apps page; {count} is how many apps are blocked
  ///
  /// In en, this message translates to:
  /// **'Blocked from Continue Watching ({count})'**
  String cwAppsBlockedHeading(int count);

  /// Status under a blocked app's name on the Continue Watching Apps page
  ///
  /// In en, this message translates to:
  /// **'Blocked from Continue Watching'**
  String get cwAppsBlockedFromContinueWatching;

  /// Small button on a blocked app's row on the Continue Watching Apps page
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get cwAppsUnblock;

  /// Row on the Continue Watching Apps page that unblocks every app
  ///
  /// In en, this message translates to:
  /// **'Unblock All Apps'**
  String get cwAppsUnblockAllApps;

  /// Card title on the Continue Watching Apps page when no app is blocked
  ///
  /// In en, this message translates to:
  /// **'No Blocked Apps'**
  String get cwAppsNoBlockedApps;

  /// Card text on the Continue Watching Apps page when no app is blocked
  ///
  /// In en, this message translates to:
  /// **'All supported apps can show items in Continue Watching.'**
  String get cwAppsNoBlockedAppsMessage;

  /// Heading on the Continue Watching Apps page, and the row on the Continue Watching page that opens it
  ///
  /// In en, this message translates to:
  /// **'Apps with Continue Watching'**
  String get cwAppsWithContinueWatching;

  /// Line under the Apps with Continue Watching heading; Watch Next is Android's name for the feature
  ///
  /// In en, this message translates to:
  /// **'Apps currently providing Watch Next items on your home screen'**
  String get cwAppsWithContinueWatchingHint;

  /// Card on the Continue Watching Apps page when no app provides items; SmartTube is an app name
  ///
  /// In en, this message translates to:
  /// **'No apps are currently providing Continue Watching items.\nWhen supported apps (such as SmartTube or streaming services) add items, they will appear here.'**
  String get cwAppsNoActiveApps;

  /// Under an app's name on the Continue Watching Apps page: how many items it shows in Continue Watching
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active item} other{{count} active items}}'**
  String cwAppsActiveItems(int count);

  /// Heading on the Continue Watching Apps page above every installed app's switch
  ///
  /// In en, this message translates to:
  /// **'All Installed Apps'**
  String get cwAppsAllInstalledApps;

  /// Line under the All Installed Apps heading on the Continue Watching Apps page
  ///
  /// In en, this message translates to:
  /// **'Toggle off to block any app from adding items to Continue Watching'**
  String get cwAppsAllInstalledAppsHint;

  /// Under an app's name in All Installed Apps on the Continue Watching Apps page
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get cwAppsBlocked;

  /// Under an app's name in All Installed Apps on the Continue Watching Apps page
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get cwAppsAllowed;

  /// A choice on the Card Size page: the card height in dp and the size's name
  ///
  /// In en, this message translates to:
  /// **'{height} dp • {size}'**
  String cwCardSizeOption(int height, String size);

  /// Line under a choice on the Card Size page: the card's width and height in dp
  ///
  /// In en, this message translates to:
  /// **'{width} × {height} dp'**
  String cwCardSizeDimensions(int width, int height);

  /// Next to Card Size on the Continue Watching page: the chosen card height
  ///
  /// In en, this message translates to:
  /// **'{height} dp'**
  String cwCardSizeDp(int height);

  /// Next to Card Size on the Continue Watching page, for a height that has a name
  ///
  /// In en, this message translates to:
  /// **'{height} dp ({size})'**
  String cwCardSizeDpNamed(int height, String size);

  /// Card size name on the Card Size page
  ///
  /// In en, this message translates to:
  /// **'Extra Small'**
  String get cwCardSizeExtraSmall;

  /// Card size name on the Card Size page
  ///
  /// In en, this message translates to:
  /// **'Very Small'**
  String get cwCardSizeVerySmall;

  /// Card size name on the Card Size page
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get cwCardSizeSmall;

  /// Card size name on the Card Size page, also next to Card Size on the Continue Watching page
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get cwCardSizeCompact;

  /// Card size name on the Card Size page
  ///
  /// In en, this message translates to:
  /// **'Medium Small'**
  String get cwCardSizeMediumSmall;

  /// Card size name on the Card Size page
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get cwCardSizeMedium;

  /// Card size name on the Card Size page, for the default height
  ///
  /// In en, this message translates to:
  /// **'Standard (Default)'**
  String get cwCardSizeStandardDefault;

  /// Card size name next to Card Size on the Continue Watching page, for the default height
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get cwCardSizeStandard;

  /// Card size name on the Card Size page
  ///
  /// In en, this message translates to:
  /// **'Medium Large'**
  String get cwCardSizeMediumLarge;

  /// Card size name on the Card Size page, also next to Card Size on the Continue Watching page
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get cwCardSizeLarge;

  /// Card size name on the Card Size page
  ///
  /// In en, this message translates to:
  /// **'Very Large'**
  String get cwCardSizeVeryLarge;

  /// Card size name on the Card Size page
  ///
  /// In en, this message translates to:
  /// **'Extra Large'**
  String get cwCardSizeExtraLarge;

  /// Card size name on the Card Size page, the biggest
  ///
  /// In en, this message translates to:
  /// **'Huge'**
  String get cwCardSizeHuge;

  /// A choice on the Maximum Items page
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Item} other{{count} Items}}'**
  String cwMaxItemsCount(int count);

  /// Line under a choice on the Maximum Items page
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Display up to 1 recent item} other{Display up to {count} recent items}}'**
  String cwMaxItemsUpTo(int count);

  /// Line under the default choice on the Maximum Items page; {description} is that choice's line
  ///
  /// In en, this message translates to:
  /// **'{description} • Default'**
  String cwMaxItemsDefaultNote(String description);

  /// The no-limit choice on the Maximum Items page, also next to Maximum Items on the Continue Watching page
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get cwUnlimited;

  /// Line under the Unlimited choice on the Maximum Items page
  ///
  /// In en, this message translates to:
  /// **'Display all available items'**
  String get cwMaxItemsAll;

  /// Next to Maximum Items on the Continue Watching page: the chosen maximum
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String cwMaxItemsLabel(int count);

  /// Switch on the Continue Watching page
  ///
  /// In en, this message translates to:
  /// **'Playback Progress Bar'**
  String get cwPlaybackProgressBar;

  /// Switch on the Continue Watching page
  ///
  /// In en, this message translates to:
  /// **'Episode & Video Details'**
  String get cwEpisodeDetails;

  /// Switch on the Continue Watching page: this profile's Continue Watching goes to the household's other TVs
  ///
  /// In en, this message translates to:
  /// **'Share What I Watch With Our Other TVs'**
  String get cwShareWatchHistory;

  /// Subtitle of the share switch on the Continue Watching page
  ///
  /// In en, this message translates to:
  /// **'What you watch shows in Continue Watching on your other TVs. Off: it stays on the TV you watched it on.'**
  String get cwShareWatchHistoryDescription;

  /// Next to Apps with Continue Watching on the Continue Watching page: how many apps are blocked
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 blocked} other{{count} blocked}}'**
  String cwBlockedCount(int count);

  /// Next to Apps with Continue Watching on the Continue Watching page when no app is blocked
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get cwManage;

  /// Row on the Continue Watching page that brings back programs hidden from the row
  ///
  /// In en, this message translates to:
  /// **'Restore Hidden Programs'**
  String get cwRestoreHiddenPrograms;

  /// Next to Restore Hidden Programs on the Continue Watching page: how many programs are hidden
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hidden} other{{count} hidden}}'**
  String cwHiddenCount(int count);

  /// Snackbar after Restore Hidden Programs on the Continue Watching page
  ///
  /// In en, this message translates to:
  /// **'All hidden programs restored'**
  String get cwHiddenProgramsRestored;

  /// Title of the dialog explaining how to grant Watch Next access with ADB
  ///
  /// In en, this message translates to:
  /// **'Watch Next Access (ADB Required)'**
  String get cwWatchNextAdbTitle;

  /// Text of the Watch Next ADB dialog, shown above the command to run; keep READ_WRITE_WATCH_NEXT_PROGRAMS as is
  ///
  /// In en, this message translates to:
  /// **'Android TV requires the READ_WRITE_WATCH_NEXT_PROGRAMS permission for launchers to read and display Continue Watching rows from installed apps.\n\nTo grant this permission, connect your TV via ADB and run:'**
  String get cwWatchNextAdbMessage;

  /// Shown on a tab of the Applications page that has no apps
  ///
  /// In en, this message translates to:
  /// **'No applications found'**
  String get appsNoApplicationsFound;

  /// Row on an app's details page in Settings that adds it to Favorites
  ///
  /// In en, this message translates to:
  /// **'Add to Favorites'**
  String get appDetailsAddToFavorites;

  /// Row on an app's details page in Settings that takes it out of Favorites
  ///
  /// In en, this message translates to:
  /// **'Remove from Favorites'**
  String get appDetailsRemoveFromFavorites;

  /// Row on an app's details page in Settings that opens the category picker
  ///
  /// In en, this message translates to:
  /// **'Add to Category'**
  String get appDetailsAddToCategory;

  /// Last choice in the section name list on the New section page; picking it lets you type a name
  ///
  /// In en, this message translates to:
  /// **'Custom...'**
  String get sectionsCustomOption;

  /// Hint in the section name list on the New section page before a name is picked
  ///
  /// In en, this message translates to:
  /// **'Select a name'**
  String get sectionsSelectName;

  /// Label of the text field for a typed section name on the section page
  ///
  /// In en, this message translates to:
  /// **'Custom Name'**
  String get sectionsCustomName;

  /// Sort choice on the section page: most recently opened apps first
  ///
  /// In en, this message translates to:
  /// **'Last Used'**
  String get sectionsSortLastUsed;

  /// Hint at the bottom of the Sections page; the arrows are the remote's D-pad
  ///
  /// In en, this message translates to:
  /// **'Select with ◄ / ► then use ▲ / ▼ to reorder'**
  String get sectionsReorderHint;

  /// Shown in the Input Sources panel when the TV reports no inputs
  ///
  /// In en, this message translates to:
  /// **'No inputs detected'**
  String get inputsNoneDetected;

  /// Button at the top of the Notifications panel that dismisses every clearable notification
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get notifClearAll;

  /// Shown in the Notifications panel when there are no notifications
  ///
  /// In en, this message translates to:
  /// **'All caught up!'**
  String get notifAllCaughtUp;

  /// Tooltip of a notification's block button, and a row in its options dialog; {app} is the app's name
  ///
  /// In en, this message translates to:
  /// **'Block Notifications ({app})'**
  String notifBlockAppNotifications(String app);

  /// Row in a notification's options dialog that opens the app it came from
  ///
  /// In en, this message translates to:
  /// **'Open {app}'**
  String notifOpenApp(String app);

  /// Title of the dialog explaining how to grant notification access with ADB
  ///
  /// In en, this message translates to:
  /// **'Notification Access (ADB Required)'**
  String get notifAccessAdbTitle;

  /// Text of the notification access ADB dialog, shown above the command to run
  ///
  /// In en, this message translates to:
  /// **'Android TV does not provide a system settings screen for \"Notification Access\" (listening to notifications from other apps).\n\nNote: Enabling \"Show notifications\" in TV App Settings only controls outgoing notifications from this app, not Notification Access.\n\nTo grant Notification Access, connect your TV via ADB and run:'**
  String get notifAccessAdbMessage;

  /// Button in the notification access ADB dialog that opens Hearth's app info screen
  ///
  /// In en, this message translates to:
  /// **'Open App Info'**
  String get notifOpenAppInfo;

  /// Title of the dialog explaining how to allow popups over other apps with ADB
  ///
  /// In en, this message translates to:
  /// **'Overlay Permission'**
  String get notifOverlayPermissionTitle;

  /// Text of the overlay permission ADB dialog, shown above the command to run
  ///
  /// In en, this message translates to:
  /// **'On this device, the Overlay Permission settings screen could not be opened automatically.\n\nTo enable overlay popups, grant permission manually via ADB from a computer connected to the TV:'**
  String get notifOverlayAdbMessage;

  /// Heading on the Blocked Apps (notifications) page; {count} is how many apps are blocked
  ///
  /// In en, this message translates to:
  /// **'Blocked Apps ({count})'**
  String blockedNotificationsHeading(int count);

  /// Text sent along with the backup file when it's shared from the Backup & Restore page
  ///
  /// In en, this message translates to:
  /// **'Hearth Backup'**
  String get backupShareText;

  /// Title of the message when sharing a backup fails
  ///
  /// In en, this message translates to:
  /// **'Share Failed'**
  String get backupShareFailedTitle;

  /// Message when sharing a backup fails; {error} is the reason
  ///
  /// In en, this message translates to:
  /// **'Failed to share backup: {error}'**
  String backupShareFailed(String error);

  /// Title of the message after a backup is exported
  ///
  /// In en, this message translates to:
  /// **'Export Success'**
  String get backupExportSuccessTitle;

  /// Title of the message when exporting a backup fails
  ///
  /// In en, this message translates to:
  /// **'Export Failed'**
  String get backupExportFailedTitle;

  /// Title of the message after a backup is imported
  ///
  /// In en, this message translates to:
  /// **'Import Success'**
  String get backupImportSuccessTitle;

  /// Title of the message when importing a backup fails
  ///
  /// In en, this message translates to:
  /// **'Import Failed'**
  String get backupImportFailedTitle;

  /// Button that confirms importing the chosen backup
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get backupImport;

  /// Shown in the Import Backup dialog when the list of backups can't be read; {error} is the reason
  ///
  /// In en, this message translates to:
  /// **'Error loading backups: {error}'**
  String backupLoadError(String error);

  /// Shown in the Import Backup dialog when there are no backups
  ///
  /// In en, this message translates to:
  /// **'No backup files found.'**
  String get backupNoFiles;

  /// Line under a backup's file name in the Import Backup dialog: when it was saved and its size
  ///
  /// In en, this message translates to:
  /// **'{date} ({size})'**
  String backupFileDetails(String date, String size);

  /// A backup file's size in bytes, in the Import Backup dialog
  ///
  /// In en, this message translates to:
  /// **'{size} B'**
  String backupSizeBytes(String size);

  /// A backup file's size in kilobytes, in the Import Backup dialog
  ///
  /// In en, this message translates to:
  /// **'{size} KB'**
  String backupSizeKilobytes(String size);

  /// A backup file's size in megabytes, in the Import Backup dialog
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String backupSizeMegabytes(String size);

  /// Title of Hearth's update dialog
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get updateCheckForUpdatesTitle;

  /// Under the title of the update dialog
  ///
  /// In en, this message translates to:
  /// **'Current version: {version}'**
  String updateCurrentVersion(String version);

  /// Shown in the update dialog while it checks
  ///
  /// In en, this message translates to:
  /// **'Checking GitHub for a new release…'**
  String get updateChecking;

  /// Shown in the update dialog when there's nothing newer
  ///
  /// In en, this message translates to:
  /// **'You\'re on the latest version.'**
  String get updateUpToDate;

  /// Shown in the update dialog when a newer release exists; {version} is its tag
  ///
  /// In en, this message translates to:
  /// **'Version {version} is available'**
  String updateVersionAvailable(String version);

  /// Under the progress bar in the update dialog
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent}%'**
  String updateDownloading(String percent);

  /// Shown in the update dialog after the download; "Install unknown apps" is the Android setting's name
  ///
  /// In en, this message translates to:
  /// **'Downloaded. If the installer didn\'t open, your device may need\n\"Install unknown apps\" permission granted for Hearth.'**
  String get updateDownloadedHint;

  /// Shown in the update dialog when an error has no message of its own
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get updateSomethingWentWrong;

  /// Button in the update dialog
  ///
  /// In en, this message translates to:
  /// **'Download & Install'**
  String get updateDownloadAndInstall;

  /// Button in the update dialog after the download, to open the installer again
  ///
  /// In en, this message translates to:
  /// **'Retry Install'**
  String get updateRetryInstall;

  /// Button in the update dialog after a check
  ///
  /// In en, this message translates to:
  /// **'Check Again'**
  String get updateCheckAgain;

  /// Title of the dialog on the Updates page before opening the "Install unknown apps" setting
  ///
  /// In en, this message translates to:
  /// **'Allow Hearth to install apps'**
  String get updatesInstallPermissionTitle;

  /// Text of the dialog on the Updates page before opening the "Install unknown apps" setting
  ///
  /// In en, this message translates to:
  /// **'On the next screen, find Hearth and turn it on, then press Back. The install continues when you\'re back here.'**
  String get updatesInstallPermissionMessage;

  /// Button in the install permission dialog on the Updates page
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get updatesOpenSettings;

  /// Next to a companion app on the Updates page when checking for its updates fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check for updates'**
  String get updatesCheckFailed;

  /// Next to a companion app on the Updates page when Android's installer doesn't open
  ///
  /// In en, this message translates to:
  /// **'The installer didn\'t start'**
  String get updatesInstallerNotStarted;

  /// Next to Hearth on the Updates page; pressing the row opens the update dialog
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get updatesCheckForUpdates;

  /// Switch on the Updates page
  ///
  /// In en, this message translates to:
  /// **'Update automatically'**
  String get updatesAutoUpdate;

  /// Line under the Update automatically switch on the Updates page
  ///
  /// In en, this message translates to:
  /// **'Hearth checks daily and installs updates to apps it installed, when they\'re not in use, and to itself while the TV is off. They wait while a kids profile is in use (a week at most); an update you install from this page doesn\'t wait'**
  String get updatesAutoUpdateDescription;

  /// Switch on the Updates page: Hearth's and HearthTube's updates also offer pre-release (early test) builds
  ///
  /// In en, this message translates to:
  /// **'Include pre-releases'**
  String get updatesIncludePrereleases;

  /// Line under the Include pre-releases switch on the Updates page
  ///
  /// In en, this message translates to:
  /// **'Early test builds of Hearth and HearthTube. They may be unfinished.'**
  String get updatesIncludePrereleasesDescription;

  /// Note at the bottom of the Updates page
  ///
  /// In en, this message translates to:
  /// **'Installed from each app\'s GitHub releases. After Hearth installs or updates an app once, its updates install without asking, and the app leaves updating to Hearth.'**
  String get updatesFooter;

  /// Next to a companion app on the Updates page while it checks
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get updatesChecking;

  /// Next to a companion app on the Updates page that isn't installed; pressing the row installs it
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get updatesInstall;

  /// Next to a companion app on the Updates page when a newer version exists
  ///
  /// In en, this message translates to:
  /// **'Update to {version}'**
  String updatesUpdateTo(String version);

  /// Next to a companion app on the Updates page when it has the latest version
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get updatesUpToDate;

  /// Next to a companion app on the Updates page while its update downloads
  ///
  /// In en, this message translates to:
  /// **'Downloading {percent}%'**
  String updatesDownloadingPercent(int percent);

  /// Next to a companion app on the Updates page while it installs
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get updatesInstalling;

  /// Next to a companion app on the Updates page when something failed without a message
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get updatesError;

  /// Line under a companion app on the Updates page when it's installed: its description and installed version
  ///
  /// In en, this message translates to:
  /// **'{description} · {version}'**
  String updatesDescriptionWithVersion(String description, String version);

  /// Description card in the About dialog
  ///
  /// In en, this message translates to:
  /// **'A private, family-friendly launcher for Google TV, with Google TV profiles and Home Assistant built in. Ad-free and tracker-free.'**
  String get aboutDescription;

  /// Button in the About dialog that opens Hearth's GitHub page
  ///
  /// In en, this message translates to:
  /// **'Hearth on GitHub'**
  String get aboutHearthOnGitHub;

  /// Small print at the bottom of the About dialog
  ///
  /// In en, this message translates to:
  /// **'Free software under the GNU GPL v3, like the projects it builds on.'**
  String get aboutLicense;

  /// About: the GPL notice for the projects whose code Hearth includes
  ///
  /// In en, this message translates to:
  /// **'Includes code from {projects}.'**
  String aboutIncludesCode(String projects);

  /// Profile Pairing: the row for a streaming app profile's saved PIN
  ///
  /// In en, this message translates to:
  /// **'Profile PIN'**
  String get profilePinRow;

  /// Profile Pairing: streaming app profile PIN
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get profilePinNone;

  /// Profile Pairing: streaming app profile PIN
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get profilePinSaved;

  /// Profile Pairing: streaming app profile PIN
  ///
  /// In en, this message translates to:
  /// **'Saved — not accepted last time'**
  String get profilePinRejected;

  /// Profile Pairing: streaming app profile PIN
  ///
  /// In en, this message translates to:
  /// **'Saved — paused (the app changed)'**
  String get profilePinPaused;

  /// Profile Pairing: streaming app profile PIN
  ///
  /// In en, this message translates to:
  /// **'Saved — not accepted twice; save it again'**
  String get profilePinGaveUp;

  /// Profile Pairing: streaming app profile PIN
  ///
  /// In en, this message translates to:
  /// **'Before Hearth types PINs for you'**
  String get pinConsentTitle;

  /// Profile Pairing: streaming app profile PIN
  ///
  /// In en, this message translates to:
  /// **'Hearth will operate {app} for you: it reads the app’s profile screen and types this PIN on its keypad, behind a card. The PIN stays on this TV, encrypted, and you can remove it here at any time; turning Profile Pairing off stops all of it. In an adult’s profile, Hearth types it only once that profile has its own Google TV PIN. Streaming services’ terms may not allow an app to do this for you.'**
  String pinConsentBody(String app);

  /// Profile Pairing: streaming app profile PIN
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get pinConsentAgree;

  /// Streaming app PINs: typing switch and recent entries
  ///
  /// In en, this message translates to:
  /// **'Type saved PINs'**
  String get pinTypingSwitch;

  /// Streaming app PINs: typing switch and recent entries
  ///
  /// In en, this message translates to:
  /// **'Off: the apps ask for their PINs as usual'**
  String get pinTypingSwitchOff;

  /// Streaming app PINs: typing switch and recent entries
  ///
  /// In en, this message translates to:
  /// **'Recent PIN entries'**
  String get pinLogTitle;

  /// Streaming app PINs: typing switch and recent entries
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get pinLogEmpty;

  /// Streaming app PINs: typing switch and recent entries
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get pinLogAccepted;

  /// Streaming app PINs: typing switch and recent entries
  ///
  /// In en, this message translates to:
  /// **'Not accepted'**
  String get pinLogRejected;

  /// Streaming app PINs: typing switch and recent entries
  ///
  /// In en, this message translates to:
  /// **'The app locked the profile'**
  String get pinLogLockedOut;

  /// Streaming app PINs: typing switch and recent entries
  ///
  /// In en, this message translates to:
  /// **'Its PIN screen changed: paused'**
  String get pinLogScreenChanged;

  /// Streaming app PINs: typing switch and recent entries
  ///
  /// In en, this message translates to:
  /// **'Stopped partway'**
  String get pinLogBroken;

  /// Streaming app PINs: typing switch and recent entries
  ///
  /// In en, this message translates to:
  /// **'No PIN asked'**
  String get pinLogNoScreen;

  /// Streaming app PINs: typing switch and recent entries
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get pinLogCancelled;

  /// Streaming app PINs: set up from a phone (QR code)
  ///
  /// In en, this message translates to:
  /// **'Set up PINs on your phone'**
  String get pinPhoneSetupRow;

  /// Streaming app PINs: set up from a phone (QR code)
  ///
  /// In en, this message translates to:
  /// **'Scan with a phone on the same Wi-Fi and type the PINs there. They’re encrypted on the phone; the page only works while this is open.'**
  String get pinPhoneSetupScan;

  /// Profiles: approving switches into a PIN-locked profile from a phone
  ///
  /// In en, this message translates to:
  /// **'Unlock from my phone'**
  String get approvalTitle;

  /// Profiles: approving switches into a PIN-locked profile from a phone
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get approvalOn;

  /// Profiles: approving switches into a PIN-locked profile from a phone
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get approvalOff;

  /// Profiles: approving switches into a PIN-locked profile from a phone
  ///
  /// In en, this message translates to:
  /// **'Needs Home Assistant'**
  String get approvalNeedsHa;

  /// Profiles: approving switches into a PIN-locked profile from a phone
  ///
  /// In en, this message translates to:
  /// **'Your phone asks you to allow a switch to your profile through Home Assistant’s phone app. Set up Home Assistant in Settings first, with its phone app on your phone.'**
  String get approvalNeedsHaBody;

  /// Profiles: approving switches into a PIN-locked profile from a phone
  ///
  /// In en, this message translates to:
  /// **'Ask my phone when someone switches to my profile'**
  String get approvalSwitch;

  /// Profiles: approving switches into a PIN-locked profile from a phone
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get approvalPhone;

  /// Profiles: approving switches into a PIN-locked profile from a phone
  ///
  /// In en, this message translates to:
  /// **'Not chosen'**
  String get approvalPhoneNone;

  /// Profiles: approving switches from a phone; no phone chosen, so the person's phones in Home Assistant are asked
  ///
  /// In en, this message translates to:
  /// **'{phones} (from Home Assistant)'**
  String approvalPhoneFromHa(String phones);

  /// Profiles: approving switches from a phone; the choice that goes back to the person's phones in Home Assistant
  ///
  /// In en, this message translates to:
  /// **'My phones in Home Assistant ({phones})'**
  String approvalPhoneUseHa(String phones);

  /// Profiles: approving switches into a PIN-locked profile from a phone
  ///
  /// In en, this message translates to:
  /// **'Which phone asks?'**
  String get approvalPhonePick;

  /// Profiles: approving switches into a PIN-locked profile from a phone
  ///
  /// In en, this message translates to:
  /// **'Home Assistant has no phone with its app signed in yet.'**
  String get approvalNoPhones;

  /// Profiles: approving switches into a PIN-locked profile from a phone
  ///
  /// In en, this message translates to:
  /// **'My Google TV PIN'**
  String get approvalPin;

  /// Profiles: approving switches into a PIN-locked profile from a phone
  ///
  /// In en, this message translates to:
  /// **'Hearth enters it on Google TV’s PIN screen once you allow it on your phone. It stays on this TV, encrypted.'**
  String get approvalPinSubtitle;

  /// Profiles: approving switches into a PIN-locked profile from a phone
  ///
  /// In en, this message translates to:
  /// **'Send a test notification'**
  String get approvalTest;

  /// Profiles: approving switches into a PIN-locked profile from a phone
  ///
  /// In en, this message translates to:
  /// **'Sent. Check the phone.'**
  String get approvalTestSent;

  /// Profiles: approving switches into a PIN-locked profile from a phone
  ///
  /// In en, this message translates to:
  /// **'Couldn’t send it: check that Home Assistant is reachable.'**
  String get approvalTestFailed;

  /// Profiles: approving switches into a PIN-locked profile from a phone
  ///
  /// In en, this message translates to:
  /// **'When Google TV asks for your PIN to open your profile, your phone gets Allow and Deny. Allow, and Hearth enters the PIN; the PIN can always be typed with the remote too. Turn the Google TV PIN on for your profile first. These choices follow you to the household’s other TVs.'**
  String get approvalFooter;

  /// Profile Pairing: streaming app profile PIN
  ///
  /// In en, this message translates to:
  /// **'Hearth can’t type PINs in {app} yet'**
  String profilePinUnsupported(String app);

  /// Title of the pad for a streaming app profile's PIN
  ///
  /// In en, this message translates to:
  /// **'{profile}’s PIN in {app}'**
  String profilePinEnterTitle(String profile, String app);

  /// Profile Pairing: streaming app profile PIN
  ///
  /// In en, this message translates to:
  /// **'Hearth types it behind the “logging in as” card when {app} asks. It stays on this TV, encrypted, and is never shown.'**
  String profilePinEnterSubtitle(String app);

  /// Profile Pairing: streaming app profile PIN
  ///
  /// In en, this message translates to:
  /// **'Set a parent PIN first ({settings} → {profiles} → {parentPin}): saving a profile’s PIN needs it.'**
  String profilePinNeedsParentPin(
    String settings,
    String profiles,
    String parentPin,
  );

  /// Profile Pairing: streaming app profile PIN
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the PIN.'**
  String get profilePinSaveFailed;

  /// Settings > Profiles: the page (and its row) with each streaming app's profile PINs
  ///
  /// In en, this message translates to:
  /// **'Streaming app PINs'**
  String get streamingPinsTitle;

  /// Streaming app PINs page: when none of the apps it supports is installed
  ///
  /// In en, this message translates to:
  /// **'None of the apps Hearth can type PINs in is installed.'**
  String get streamingPinsNone;

  /// Settings > Profiles: locking an adult profile with Google TV's profile lock
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get profileLockNow;

  /// Settings > Profiles: locking an adult profile with Google TV's profile lock
  ///
  /// In en, this message translates to:
  /// **'Log out when the TV sleeps'**
  String get profileLockOnSleep;

  /// Settings > Profiles: locking an adult profile with Google TV's profile lock
  ///
  /// In en, this message translates to:
  /// **'Every time'**
  String get profileLockEveryTime;

  /// Settings > Profiles: locking an adult profile with Google TV's profile lock
  ///
  /// In en, this message translates to:
  /// **'After {minutes} min asleep'**
  String profileLockAfterMinutes(int minutes);

  /// Settings > Profiles: locking an adult profile with Google TV's profile lock
  ///
  /// In en, this message translates to:
  /// **'Opens Google TV\'s profile chooser as the TV goes to sleep, kids profiles too, so whoever turns it on next picks who\'s watching and a profile with a PIN asks for it. Leaving a kids profile is still up to Google TV\'s kids lock.'**
  String get profileLockNeedsGoogleLock;

  /// About: the TV's own name (Google TV's device name), under Hearth's version
  ///
  /// In en, this message translates to:
  /// **'This TV: {name}'**
  String aboutTvName(String name);

  /// About: heading over the Bing photo of the day's title and credit (shown only while it is the wallpaper)
  ///
  /// In en, this message translates to:
  /// **'WALLPAPER PHOTO'**
  String get aboutWallpaperPhoto;

  /// Hearth update dialog: the downloaded APK is another app
  ///
  /// In en, this message translates to:
  /// **'This download isn\'t an update for this Hearth'**
  String get updateErrorWrongApp;

  /// Notifications panel: open a notification, as a tap on it would
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get notifOpen;

  /// Notifications panel: remote keys under a notification that can be opened
  ///
  /// In en, this message translates to:
  /// **'OK: Open · Left: Dismiss · Right: More'**
  String get notifOpenHint;

  /// TV & power: switch that leaves Google TV's own home in front instead of Hearth
  ///
  /// In en, this message translates to:
  /// **'Use Google TV\'s home'**
  String get tvPowerGoogleTvHome;

  /// TV & power: explanation under the Use Google TV's home switch
  ///
  /// In en, this message translates to:
  /// **'Hearth stays out of the way until you press the Home button, which opens Hearth and turns this off, or you turn it off here.'**
  String get tvPowerGoogleTvHomeNote;

  /// Setup flow: top-right button that closes the flow; the home-screen chip offers to carry on
  ///
  /// In en, this message translates to:
  /// **'Finish later'**
  String get setupFlowFinishLater;

  /// Setup flow: progress strip label for the first, essential steps (the Home button and the home app)
  ///
  /// In en, this message translates to:
  /// **'Essentials'**
  String get setupFlowStripEssentials;

  /// Setup flow: first screen's title
  ///
  /// In en, this message translates to:
  /// **'Welcome to Hearth TV'**
  String get setupFlowWelcomeTitle;

  /// Setup flow: first screen, what Hearth is in one line
  ///
  /// In en, this message translates to:
  /// **'A home screen for the whole family: your apps, what you were watching, and the right profile in every streaming app.'**
  String get setupFlowWelcomeBody;

  /// Setup flow: first screen, small line at the bottom
  ///
  /// In en, this message translates to:
  /// **'Takes about 5 minutes. Skip anything.'**
  String get setupFlowWelcomeTime;

  /// Setup flow: first screen's main button
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get setupFlowGetStarted;

  /// Setup flow: first screen's button that closes the flow; the home-screen chip offers to carry on
  ///
  /// In en, this message translates to:
  /// **'Set up later'**
  String get setupFlowSetUpLater;

  /// Setup flow: first screen, link that opens Backup & restore
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup'**
  String get setupFlowRestoreLink;

  /// Setup flow: the Home Button Fix step's title
  ///
  /// In en, this message translates to:
  /// **'Make the Home button open Hearth'**
  String get setupFlowHomeButtonTitle;

  /// Setup flow: the Home Button Fix step, before two bullet points of what else it gives
  ///
  /// In en, this message translates to:
  /// **'Google TV keeps its own home on the Home button. One switch in Android\'s settings fixes that, and also lets Hearth:'**
  String get setupFlowHomeButtonBody;

  /// Setup flow: the Home Button Fix step, first bullet of what else it gives
  ///
  /// In en, this message translates to:
  /// **'follow profile switches and kids\' bedtime'**
  String get setupFlowHomeButtonPoint1;

  /// Setup flow: the Home Button Fix step, second bullet of what else it gives
  ///
  /// In en, this message translates to:
  /// **'show pop-ups and turn the TV off when idle'**
  String get setupFlowHomeButtonPoint2;

  /// Setup flow: heading over the numbered steps to follow on Android's settings screen
  ///
  /// In en, this message translates to:
  /// **'On the next screen:'**
  String get setupFlowOnNextScreen;

  /// Setup flow: first step on Android's Accessibility screen; Services is Android's own heading there
  ///
  /// In en, this message translates to:
  /// **'Scroll down to Services'**
  String get setupFlowStepServices;

  /// Setup flow: second step on Android's Accessibility screen; {name} is the service's name as Android shows it (in English)
  ///
  /// In en, this message translates to:
  /// **'Select \"{name}\"'**
  String setupFlowStepSelect(String name);

  /// Setup flow: last step on Android's Accessibility screen; Enable and OK are Android's own labels
  ///
  /// In en, this message translates to:
  /// **'Turn on Enable, then OK'**
  String get setupFlowStepEnable;

  /// Setup flow: note under the Accessibility steps
  ///
  /// In en, this message translates to:
  /// **'Hearth comes back by itself when it\'s on. If Google TV asks who\'s watching, choose yourself.'**
  String get setupFlowComesBack;

  /// Setup flow: button that opens Android's Accessibility settings
  ///
  /// In en, this message translates to:
  /// **'Open Accessibility'**
  String get setupFlowOpenAccessibility;

  /// Setup flow: Home Button Fix is on; also a line in the final summary
  ///
  /// In en, this message translates to:
  /// **'The Home button now opens Hearth'**
  String get setupFlowHomeButtonDone;

  /// Setup flow: back from Android's settings, the switch still isn't on
  ///
  /// In en, this message translates to:
  /// **'It\'s not on yet'**
  String get setupFlowNotOnYetTitle;

  /// Setup flow: under "It's not on yet"
  ///
  /// In en, this message translates to:
  /// **'Try again, or skip and do it later in Settings.'**
  String get setupFlowNotOnYetBody;

  /// Setup flow: Android lists Home Button Fix as on, but the service isn't running
  ///
  /// In en, this message translates to:
  /// **'It\'s on but not running'**
  String get setupFlowStuckTitle;

  /// Setup flow: under "It's on but not running"
  ///
  /// In en, this message translates to:
  /// **'Android lists it as on, but it isn\'t running. Turn it off and on again.'**
  String get setupFlowStuckBody;

  /// Setup flow: asked once before skipping the Home Button Fix step
  ///
  /// In en, this message translates to:
  /// **'Skip the Home button?'**
  String get setupFlowSkipHomeButtonTitle;

  /// Setup flow: under "Skip the Home button?"
  ///
  /// In en, this message translates to:
  /// **'Without it, the Home button opens Google TV, and Hearth can\'t tell when a kids profile is in use.'**
  String get setupFlowSkipHomeButtonBody;

  /// Setup flow: button under "Skip the Home button?"
  ///
  /// In en, this message translates to:
  /// **'Skip anyway'**
  String get setupFlowSkipAnyway;

  /// Setup flow: button that skips a step
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get setupFlowSkip;

  /// Setup flow: button that goes on to the next screen
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get setupFlowNext;

  /// Setup flow: shown after an update switched Home Button Fix off
  ///
  /// In en, this message translates to:
  /// **'The update turned the Home button off'**
  String get setupFlowLostTitle;

  /// Setup flow: under "The update turned the Home button off"
  ///
  /// In en, this message translates to:
  /// **'Android switches it off after some updates. Turn it back on in one step.'**
  String get setupFlowLostBody;

  /// Setup flow: Android restricts Hearth's accessibility switch (installed from a downloaded file)
  ///
  /// In en, this message translates to:
  /// **'Android blocked this switch'**
  String get setupFlowBlockedTitle;

  /// Setup flow: under "Android blocked this switch"
  ///
  /// In en, this message translates to:
  /// **'If the switch was grey, it\'s because Hearth was installed from a downloaded file. The TV has no setting to allow it.'**
  String get setupFlowBlockedBody;

  /// Setup flow: heading over the adb commands to run from a computer
  ///
  /// In en, this message translates to:
  /// **'With a computer:'**
  String get setupFlowBlockedComputer;

  /// Setup flow: under the adb commands
  ///
  /// In en, this message translates to:
  /// **'Then turn the switch on. Hearth notices on its own.'**
  String get setupFlowBlockedComputerThen;

  /// Setup flow: Android blocked the switch and the TV's debugging is on; explains Hearth's own fix. "Allow debugging?" and Always allow are Android's own labels
  ///
  /// In en, this message translates to:
  /// **'Debugging is on, so Hearth can fix it itself. The TV will ask \"Allow debugging?\": choose Always allow, and Hearth will unblock its switch and turn it on.'**
  String get setupFlowBlockedSelfFixBody;

  /// Setup flow: button that skips the blocked switch for now
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get setupFlowSkipForNow;

  /// Setup flow: under the blocked switch's buttons, what still works without it
  ///
  /// In en, this message translates to:
  /// **'Apps, search and Continue Watching still work. The Home button, profiles, pop-ups and the sleep timer don\'t.'**
  String get setupFlowBlockedSkipLine;

  /// Setup flow: button (and dialog title) for Hearth running the fix itself over the TV's debugging
  ///
  /// In en, this message translates to:
  /// **'Let Hearth fix it'**
  String get setupFlowLetHearthFix;

  /// Setup flow: before Hearth runs a fix, shows the exact commands below this line
  ///
  /// In en, this message translates to:
  /// **'Hearth will run this on the TV, through its own debugging connection:'**
  String get setupFlowFixConfirmBody;

  /// Setup flow: under the commands of a fix; "Allow debugging?" and Always allow are Android's own labels
  ///
  /// In en, this message translates to:
  /// **'The first time, the TV asks \"Allow debugging?\". Choose Always allow. It only changes Hearth\'s own permissions.'**
  String get setupFlowFixConfirmApproval;

  /// Setup flow: button that runs the fix shown above it
  ///
  /// In en, this message translates to:
  /// **'Run it'**
  String get setupFlowFixRun;

  /// Setup flow: while Hearth runs a fix; "Allow debugging?" and Always allow are Android's own labels
  ///
  /// In en, this message translates to:
  /// **'Working on it. If the TV asks \"Allow debugging?\", choose Always allow.'**
  String get setupFlowFixWaiting;

  /// Setup flow: Hearth's own fix didn't run
  ///
  /// In en, this message translates to:
  /// **'Hearth couldn\'t do it'**
  String get setupFlowFixFailedTitle;

  /// Setup flow: why Hearth's own fix didn't run; "Allow debugging?", Always allow and Developer options are Android's own labels
  ///
  /// In en, this message translates to:
  /// **'Hearth couldn\'t reach the TV\'s debugging. If the TV asked \"Allow debugging?\", choose Always allow and try again. Debugging must stay on in Developer options.'**
  String get setupFlowFixFailedBody;

  /// Setup flow: the default home app step's title
  ///
  /// In en, this message translates to:
  /// **'Make Hearth TV your home app'**
  String get setupFlowHomeAppTitle;

  /// Setup flow: the default home app step
  ///
  /// In en, this message translates to:
  /// **'Android will show a list of home apps. Choose Hearth TV. It keeps kids profiles from blocking Hearth TV.'**
  String get setupFlowHomeAppBody;

  /// Setup flow: button that opens Android's home app choice
  ///
  /// In en, this message translates to:
  /// **'Choose Hearth TV'**
  String get setupFlowChooseHearth;

  /// Setup flow: Hearth is the default home app; also a line in the final summary
  ///
  /// In en, this message translates to:
  /// **'Hearth TV is your home app'**
  String get setupFlowHomeAppDone;

  /// Setup flow: back from Android's home app choice, Hearth isn't the home app
  ///
  /// In en, this message translates to:
  /// **'Not chosen yet'**
  String get setupFlowNotChosenTitle;

  /// Setup flow: last screen's title
  ///
  /// In en, this message translates to:
  /// **'Hearth TV is ready'**
  String get setupFlowFinishTitle;

  /// Setup flow: last screen; {where} is where the setup page is in Settings ("Settings > System > Set up Hearth")
  ///
  /// In en, this message translates to:
  /// **'Anything you skipped is in Settings, and you can run this again from {where}.'**
  String setupFlowFinishBody(String where);

  /// Setup flow: last screen, heading over what's on
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get setupFlowFinishOn;

  /// Setup flow: last screen, heading over what was skipped
  ///
  /// In en, this message translates to:
  /// **'Set up later, in Settings'**
  String get setupFlowFinishLaterHeading;

  /// Setup flow: last screen, what else Settings has
  ///
  /// In en, this message translates to:
  /// **'More in Settings: remote buttons, sections, notifications and backup.'**
  String get setupFlowFinishMore;

  /// Setup flow: last screen's main button
  ///
  /// In en, this message translates to:
  /// **'Go to my home'**
  String get setupFlowGoHome;

  /// Settings > System: the page that runs the setup flow again and lists what Hearth needs from Android
  ///
  /// In en, this message translates to:
  /// **'Set up Hearth TV'**
  String get setupHearthTitle;

  /// Set up Hearth page: first row, opens the setup flow
  ///
  /// In en, this message translates to:
  /// **'Run setup again'**
  String get setupRunAgain;

  /// Setup: the group for the parent PIN, Profile Pairing and kids profiles (a card in the setup flow, a heading on the Set up Hearth page)
  ///
  /// In en, this message translates to:
  /// **'Your family'**
  String get setupCardFamily;

  /// Setup: the group for Continue Watching and notifications (a card in the setup flow, a heading on the Set up Hearth page)
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get setupCardWatching;

  /// Home screen top bar: chip that opens the setup flow; {count} is how many steps or cards are left (1 or more)
  ///
  /// In en, this message translates to:
  /// **'Finish setting up · {count} left'**
  String setupChipLeft(int count);

  /// Home screen top bar: chip shown when Home Button Fix is off (skipped, or switched off by an update)
  ///
  /// In en, this message translates to:
  /// **'Home button needs a fix'**
  String get setupChipFix;

  /// Home screen: asked when OK is held on the setup chip
  ///
  /// In en, this message translates to:
  /// **'Hide this reminder?'**
  String get setupChipHideTitle;

  /// Home screen: under "Hide this reminder?"; {where} is where the setup page is in Settings
  ///
  /// In en, this message translates to:
  /// **'You can still run setup from {where}.'**
  String setupChipHideBody(String where);

  /// Home screen: button that hides the setup chip for good
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get setupChipHide;

  /// Setup flow: a feature card's heading over what the feature gives
  ///
  /// In en, this message translates to:
  /// **'What\'s included'**
  String get setupFlowCardIncluded;

  /// Setup flow: a feature card's heading over what turning it on takes (Android switches, time)
  ///
  /// In en, this message translates to:
  /// **'What it needs'**
  String get setupFlowCardNeeds;

  /// Setup flow: main button of a feature card or step
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get setupFlowTurnOn;

  /// Setup flow: what a feature card needs: Android asks one question (a permission dialog)
  ///
  /// In en, this message translates to:
  /// **'One question from Android'**
  String get setupFlowNeedsQuestion;

  /// Setup flow: what a feature card needs: one switch to turn on in Android's settings
  ///
  /// In en, this message translates to:
  /// **'One switch in Android\'s settings'**
  String get setupFlowNeedsOneSwitch;

  /// Setup flow: what a feature card needs: about one minute of the owner's time
  ///
  /// In en, this message translates to:
  /// **'About a minute'**
  String get setupFlowNeedsAboutAMinute;

  /// Setup flow: the Watching card's one-line benefit
  ///
  /// In en, this message translates to:
  /// **'Pick up where you left off, and see what\'s playing.'**
  String get setupFlowWatchingBenefit;

  /// Setup flow: Watching card, first thing it includes
  ///
  /// In en, this message translates to:
  /// **'Continue Watching on the home screen'**
  String get setupFlowWatchingIncluded1;

  /// Setup flow: Watching card, second thing it includes
  ///
  /// In en, this message translates to:
  /// **'Notifications and what\'s playing'**
  String get setupFlowWatchingIncluded2;

  /// Setup flow: info line on the Watching card; search needs no setup
  ///
  /// In en, this message translates to:
  /// **'Search already works: press Search on the home screen.'**
  String get setupFlowSearchWorks;

  /// Setup flow: Continue Watching step; Android then shows its permission dialog
  ///
  /// In en, this message translates to:
  /// **'Show what you were watching in your apps on the home screen. Android will ask once; choose Allow.'**
  String get setupFlowContinueBody;

  /// Setup flow: Continue Watching step, after Android allowed it
  ///
  /// In en, this message translates to:
  /// **'Continue Watching is on'**
  String get setupFlowContinueDone;

  /// Setup flow: Continue Watching step, after Android's dialog was declined
  ///
  /// In en, this message translates to:
  /// **'Android didn\'t allow it'**
  String get setupFlowContinueDeniedTitle;

  /// Setup flow: Continue Watching step, declined; {where} is where it is in Settings ("Settings > Home screen > Continue Watching")
  ///
  /// In en, this message translates to:
  /// **'You can turn it on later in {where}.'**
  String setupFlowContinueDeniedBody(String where);

  /// Setup flow: notification access step's title
  ///
  /// In en, this message translates to:
  /// **'What\'s playing and notifications'**
  String get setupFlowNotificationsTitle;

  /// Setup flow: notification access step; {name} is the service's name as Android shows it (in English)
  ///
  /// In en, this message translates to:
  /// **'See your notifications and what\'s playing. On the next screen, select \"{name}\" and allow it.'**
  String setupFlowNotificationsBody(String name);

  /// Setup flow: notification access step, once it's on
  ///
  /// In en, this message translates to:
  /// **'Notifications are on'**
  String get setupFlowNotificationsDone;

  /// Setup flow: TV & power screen's question (sleep when idle)
  ///
  /// In en, this message translates to:
  /// **'Turn the TV off when nobody\'s watching?'**
  String get setupFlowTvTitle;

  /// Setup flow: TV & power screen, how sleep when idle works
  ///
  /// In en, this message translates to:
  /// **'After this long with no remote presses. Playing video or music counts as watching.'**
  String get setupFlowTvBody;

  /// Setup flow: TV & power screen, shown when Home Button Fix is off (the sleep choices are greyed out)
  ///
  /// In en, this message translates to:
  /// **'This needs the Home button switch from the first steps: without it Hearth can\'t tell when the remote is used.'**
  String get setupFlowTvNeedsHomeButton;

  /// Setup flow: TV & power screen, switch that starts Hearth after the TV restarts
  ///
  /// In en, this message translates to:
  /// **'Start Hearth when the TV starts'**
  String get setupFlowStartOnBoot;

  /// Setup flow: TV & power screen, link to Google TV's screensaver settings
  ///
  /// In en, this message translates to:
  /// **'Choose screensaver photos'**
  String get setupFlowScreensaver;

  /// Setup flow: the Updates card's one-line benefit
  ///
  /// In en, this message translates to:
  /// **'Hearth keeps itself and its companion apps up to date.'**
  String get setupFlowUpdatesBenefit;

  /// Setup flow: Updates card, first thing it includes
  ///
  /// In en, this message translates to:
  /// **'Hearth updates itself'**
  String get setupFlowUpdatesIncluded1;

  /// Setup flow: Updates card, second thing it includes
  ///
  /// In en, this message translates to:
  /// **'HearthTube, a YouTube app made for Hearth'**
  String get setupFlowUpdatesIncluded2;

  /// Setup flow: Updates card, the step that opens Android's Install unknown apps screen
  ///
  /// In en, this message translates to:
  /// **'Allow Hearth TV to install updates'**
  String get setupFlowInstallTitle;

  /// Setup flow: Updates card, what to do on Android's Install unknown apps screen
  ///
  /// In en, this message translates to:
  /// **'On the next screen, find Hearth TV and turn it on, then press Back.'**
  String get setupFlowInstallBody;

  /// Setup flow: Updates card, once Hearth may install apps
  ///
  /// In en, this message translates to:
  /// **'Hearth can install updates'**
  String get setupFlowInstallDone;

  /// Setup flow: Updates card, the step that offers HearthTube
  ///
  /// In en, this message translates to:
  /// **'Install HearthTube?'**
  String get setupFlowTubeTitle;

  /// Setup flow: Updates card, what HearthTube is
  ///
  /// In en, this message translates to:
  /// **'A YouTube app made for Hearth: it follows your profiles, the clock style and kids\' bedtime.'**
  String get setupFlowTubeBody;

  /// Setup flow: Updates card, once HearthTube is installed
  ///
  /// In en, this message translates to:
  /// **'HearthTube is installed'**
  String get setupFlowTubeInstalled;

  /// Setup flow: the look card's name in the progress strip and on the last screen
  ///
  /// In en, this message translates to:
  /// **'Your home'**
  String get setupCardHome;

  /// Setup flow: the look screen's title
  ///
  /// In en, this message translates to:
  /// **'Pick a look'**
  String get setupFlowLookTitle;

  /// Setup flow: the look screen; {where} is where the look settings are ("Settings > Home screen > Look")
  ///
  /// In en, this message translates to:
  /// **'Each one shows behind this card as you move to it. You can change any part later in {where}.'**
  String setupFlowLookBody(String where);

  /// Look screen shown on an adult's first visit to their own profile, after the setup flow ran
  ///
  /// In en, this message translates to:
  /// **'Pick a look for your home'**
  String get setupFlowLookOtherTitle;

  /// Look screen on an adult's first visit to their own profile
  ///
  /// In en, this message translates to:
  /// **'Each profile has its own home. Choose how yours looks.'**
  String get setupFlowLookOtherBody;

  /// Look screen: Hearth's own look (purple, a purple-teal gradient); "Hearth" is the app's name
  ///
  /// In en, this message translates to:
  /// **'Hearth TV'**
  String get setupLookHearth;

  /// Look screen: the look with Bing's photo of the day as the wallpaper
  ///
  /// In en, this message translates to:
  /// **'Photo of the day'**
  String get setupLookPhoto;

  /// Look screen: the all-black, quiet look
  ///
  /// In en, this message translates to:
  /// **'Calm dark'**
  String get setupLookCalmDark;

  /// Look screen: the bright pink look with glowing cards
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get setupLookBold;

  /// Look screen: note under the look the home has now
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get setupFlowLookNow;

  /// Look screen: button that keeps the focused look
  ///
  /// In en, this message translates to:
  /// **'Use this look'**
  String get setupFlowLookUse;

  /// Look screen: button that leaves the home as it was
  ///
  /// In en, this message translates to:
  /// **'Keep current'**
  String get setupFlowLookKeep;

  /// Look screen: button that opens Settings' Look page
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get setupFlowLookCustomize;

  /// Setup flow: weather step's title
  ///
  /// In en, this message translates to:
  /// **'Show the weather?'**
  String get setupFlowWeatherTitle;

  /// Setup flow: weather step; Open-Meteo is the weather service's name
  ///
  /// In en, this message translates to:
  /// **'Choose your town. Only its location is sent, to Open-Meteo; no account.'**
  String get setupFlowWeatherBody;

  /// Setup flow: weather step's button that opens the town search
  ///
  /// In en, this message translates to:
  /// **'Choose town'**
  String get setupFlowWeatherChoose;

  /// Setup flow: weather step, once a town is chosen
  ///
  /// In en, this message translates to:
  /// **'The weather shows in the top bar'**
  String get setupFlowWeatherDone;

  /// Setup flow: the Your family card's one-line benefit
  ///
  /// In en, this message translates to:
  /// **'Streaming apps open on the right person, and kids can\'t change Hearth.'**
  String get setupFlowFamilyBenefit;

  /// Setup flow: Your family card, first thing it includes
  ///
  /// In en, this message translates to:
  /// **'A parent PIN, so kids can\'t change Hearth'**
  String get setupFlowFamilyIncluded1;

  /// Setup flow: Your family card, second thing it includes (Profile Pairing); app names stay as they are
  ///
  /// In en, this message translates to:
  /// **'The right profile in Netflix, Disney+, Apple TV, Max and Paramount+'**
  String get setupFlowFamilyIncluded2;

  /// Setup flow: Your family card, third thing it includes (shown when the TV has kids profiles)
  ///
  /// In en, this message translates to:
  /// **'Hearth kept on your kids profiles'**
  String get setupFlowFamilyIncluded3;

  /// Setup flow: what the Your family card needs: a four-digit PIN the parent picks
  ///
  /// In en, this message translates to:
  /// **'Four digits you choose'**
  String get setupFlowNeedsPin;

  /// Setup flow: what a feature card needs: about two minutes
  ///
  /// In en, this message translates to:
  /// **'About 2 minutes'**
  String get setupFlowNeedsTwoMinutes;

  /// Setup flow: parent PIN step's title
  ///
  /// In en, this message translates to:
  /// **'Choose a parent PIN'**
  String get setupFlowPinTitle;

  /// Setup flow: parent PIN step
  ///
  /// In en, this message translates to:
  /// **'Kids need it to change Hearth. Pick four digits a child won\'t guess.'**
  String get setupFlowPinBody;

  /// Setup flow: parent PIN step's button that opens the PIN pad
  ///
  /// In en, this message translates to:
  /// **'Choose PIN'**
  String get setupFlowPinChoose;

  /// Setup flow: parent PIN step, once set
  ///
  /// In en, this message translates to:
  /// **'The parent PIN is set'**
  String get setupFlowPinDone;

  /// Setup flow: Profile Pairing step's title
  ///
  /// In en, this message translates to:
  /// **'Pick the right profile in streaming apps'**
  String get setupFlowPairingTitle;

  /// Setup flow: Profile Pairing step; {name} is the service's name as Android shows it (in English); app names stay as they are
  ///
  /// In en, this message translates to:
  /// **'Hearth chooses each person\'s profile in Netflix, Disney+, Apple TV, Max and Paramount+. It needs one more switch on the same Android screen: \"{name}\".'**
  String setupFlowPairingBody(String name);

  /// Setup flow: Profile Pairing step, once on
  ///
  /// In en, this message translates to:
  /// **'Profile Pairing is on'**
  String get setupFlowPairingDone;

  /// Setup flow: Profile Pairing step, once on; "Alex" and "Alex Morgan" are example names (keep or adapt), "Who's watching?" is the apps' profile screen
  ///
  /// In en, this message translates to:
  /// **'Hearth matches names by itself: \"Alex\" goes with \"Alex Morgan\". Each app\'s profiles appear after its \"Who\'s watching?\" screen has shown once.'**
  String get setupFlowPairingDoneBody;

  /// Setup flow: Profile Pairing step, button that opens Settings' Profile Pairing page
  ///
  /// In en, this message translates to:
  /// **'Check pairings'**
  String get setupFlowCheckPairings;

  /// Setup flow: Hearth voice step's title (shown when Netflix is installed)
  ///
  /// In en, this message translates to:
  /// **'One more step for Netflix'**
  String get setupFlowVoiceTitle;

  /// Setup flow: Hearth voice step; {name} is the voice engine's name as Android shows it (in English); "Preferred engine" is Android's label
  ///
  /// In en, this message translates to:
  /// **'Netflix reads its profile screen aloud, so Hearth listens through its own voice. On the next screen, under Preferred engine, choose \"{name}\", then OK. Other apps keep Google\'s voice.'**
  String setupFlowVoiceBody(String name);

  /// Setup flow: Hearth voice step, once it's the preferred engine
  ///
  /// In en, this message translates to:
  /// **'Hearth voice is on'**
  String get setupFlowVoiceDone;

  /// Setup flow: household sync step's title
  ///
  /// In en, this message translates to:
  /// **'Sync with your other TVs'**
  String get setupFlowHouseholdTitle;

  /// Setup flow: household sync step's explanation
  ///
  /// In en, this message translates to:
  /// **'TVs in a household keep everyone\'s looks, home layouts, streaming profiles and saved PINs in step, so anyone who switches TVs picks up where they left off. They talk over your home network, encrypted. Start one here; each TV you set up later offers to join it.'**
  String get setupFlowHouseholdBody;

  /// Setup flow: household sync step's button
  ///
  /// In en, this message translates to:
  /// **'Start a household'**
  String get setupFlowHouseholdStart;

  /// Setup flow: household sync step, once started
  ///
  /// In en, this message translates to:
  /// **'This TV has a household. Each TV you set up later offers to join it, or on one you have already, open Settings > Family > Household sync and choose Join the household.'**
  String get setupFlowHouseholdDone;

  /// Setup flow: the join screen (and the household step) when another TV's household was found on the network
  ///
  /// In en, this message translates to:
  /// **'Your other TVs are in a household: {names}. Join it, and everyone\'s looks, home layouts, streaming profiles and saved PINs come to this TV. Someone allows it in the notification Bell on one of those TVs.'**
  String setupFlowHouseholdFound(String names);

  /// Setup flow: the join screen while it waits a few seconds for other TVs' households to answer
  ///
  /// In en, this message translates to:
  /// **'Looking for your other TVs…'**
  String get setupFlowHouseholdLooking;

  /// Setup flow: Finish screen item when this TV is in a household
  ///
  /// In en, this message translates to:
  /// **'In step with your other TVs'**
  String get setupFlowFinishHousehold;

  /// Setup flow: ad tracking step when the TV's debugging (and Developer options) is off
  ///
  /// In en, this message translates to:
  /// **'Hearth needs the TV\'s debugging switch to do it. On the next screen, select \"Android TV OS build\" seven times. Then in Settings > System > Developer options, turn on USB debugging, and come back. Leave it on, so Hearth can keep ad tracking off.'**
  String get setupFlowAdSandboxDebug;

  /// Setup flow: ad tracking step when Developer options are on but USB debugging is off
  ///
  /// In en, this message translates to:
  /// **'Hearth needs the TV\'s USB debugging switch to do it. On the next screen, turn on USB debugging, and come back. Leave it on, so Hearth can keep ad tracking off.'**
  String get setupFlowAdSandboxDebugUsb;

  /// Setup flow: title of the screen after the essentials that offers to join the household heard on the network
  ///
  /// In en, this message translates to:
  /// **'Join your other TVs'**
  String get setupFlowHouseholdJoinTitle;

  /// Setup flow: household sync step, once joined
  ///
  /// In en, this message translates to:
  /// **'This TV is in the household now. Everyone\'s looks and settings arrive from your other TVs in a moment.'**
  String get setupFlowHouseholdJoined;

  /// Setup flow: ad sandbox step, above the commands it runs
  ///
  /// In en, this message translates to:
  /// **'Google can learn what you like from the apps you use on this TV and use it for ads. Hearth turns that off for everyone on this TV and keeps it off. You can change this in Settings > System.'**
  String get setupFlowAdSandboxBody;

  /// Setup flow: ad sandbox step, once done
  ///
  /// In en, this message translates to:
  /// **'Ad tracking is off, and Hearth keeps it off.'**
  String get setupFlowAdSandboxDone;

  /// Setup flow: kids profiles step's title
  ///
  /// In en, this message translates to:
  /// **'Keep Hearth on your kids profiles'**
  String get setupFlowKidsTitle;

  /// Setup flow: kids profiles step; Family Link and its "app added" notice are Google's
  ///
  /// In en, this message translates to:
  /// **'Google TV removes apps it didn\'t install from kids profiles each time they start. Hearth can protect itself and HearthTube there. Each child gets one Family Link \"app added\" notice; undo anytime in Settings.'**
  String get setupFlowKidsBody;

  /// Setup flow: kids profiles step, what the TV will ask; "Allow debugging?", Always allow and Allow are Android's labels
  ///
  /// In en, this message translates to:
  /// **'The TV will ask \"Allow debugging?\". Tick Always allow, then Allow. You only do this once.'**
  String get setupFlowKidsApprove;

  /// Setup flow: kids profiles step's main button
  ///
  /// In en, this message translates to:
  /// **'Add to their profiles'**
  String get setupFlowKidsAdd;

  /// Setup flow: kids profiles step, once Hearth was added
  ///
  /// In en, this message translates to:
  /// **'Hearth is on your kids profiles'**
  String get setupFlowKidsDone;

  /// Setup flow: kids profiles step, once done: debugging stays on
  ///
  /// In en, this message translates to:
  /// **'Leave debugging on: Hearth needs it again for a new kids profile, and to take itself off them later.'**
  String get setupFlowKidsKeepDebugging;

  /// Setup flow: kids profiles step when the TV's debugging switch is off
  ///
  /// In en, this message translates to:
  /// **'Turn on debugging first'**
  String get setupFlowDebugTitle;

  /// Setup flow: how to turn on debugging; "Android TV OS build", Developer options and USB debugging are Android's labels
  ///
  /// In en, this message translates to:
  /// **'Hearth needs the TV\'s debugging switch to set up the kids profiles. On the next screen, select \"Android TV OS build\" seven times. Then in Settings > System > Developer options, turn on USB debugging, and come back. Leave it on: Hearth needs it again for a new kids profile.'**
  String get setupFlowDebugBody;

  /// Setup flow: button that opens Android's About screen
  ///
  /// In en, this message translates to:
  /// **'Open About'**
  String get setupFlowDebugOpen;

  /// Setup flow and Kids profiles: USB debugging is off though Developer options are on; Developer options and USB debugging are Android's labels
  ///
  /// In en, this message translates to:
  /// **'Developer options are on, but the USB debugging switch is off. Hearth needs it to set up the kids profiles, and Wireless debugging alone isn\'t enough. On the next screen, turn on USB debugging, and come back. Leave it on: Hearth needs it again for a new kids profile.'**
  String get setupFlowDebugUsbBody;

  /// Setup flow and Kids profiles: button that opens Android's Developer options
  ///
  /// In en, this message translates to:
  /// **'Open Developer options'**
  String get setupFlowDebugUsbOpen;

  /// Setup flow: the Home Assistant card's name
  ///
  /// In en, this message translates to:
  /// **'Smart home'**
  String get setupCardSmartHome;

  /// Setup flow: the Smart home card's one-line benefit
  ///
  /// In en, this message translates to:
  /// **'Doorbell and other alerts on the TV, and your Home Assistant dashboard one press away.'**
  String get setupFlowHaBenefit;

  /// Setup flow: Smart home card, first thing it includes
  ///
  /// In en, this message translates to:
  /// **'Doorbell and other alerts over any app'**
  String get setupFlowHaIncluded1;

  /// Setup flow: Smart home card, second thing it includes
  ///
  /// In en, this message translates to:
  /// **'Your dashboard, one press away'**
  String get setupFlowHaIncluded2;

  /// Setup flow: Smart home card, third thing it includes (TV status reporting)
  ///
  /// In en, this message translates to:
  /// **'What\'s on, sent to Home Assistant'**
  String get setupFlowHaIncluded3;

  /// Setup flow: what the Smart home card needs: a phone on the home Wi-Fi
  ///
  /// In en, this message translates to:
  /// **'A phone on the same Wi-Fi'**
  String get setupFlowNeedsPhone;

  /// Setup flow: what a feature card needs: a few minutes
  ///
  /// In en, this message translates to:
  /// **'A few minutes'**
  String get setupFlowNeedsFewMinutes;

  /// Setup flow: Smart home card's main button
  ///
  /// In en, this message translates to:
  /// **'I use Home Assistant'**
  String get setupFlowHaUse;

  /// Setup flow: Home Assistant pop-ups step's title
  ///
  /// In en, this message translates to:
  /// **'Home Assistant alerts'**
  String get setupFlowHaAlertsTitle;

  /// Setup flow: Home Assistant pop-ups step; the integration's name stays in English as Home Assistant shows it; {ip} is this TV's address
  ///
  /// In en, this message translates to:
  /// **'In Home Assistant, add \"Notifications for Android TV / Fire TV\" with this TV\'s address: {ip}. Then send a test.'**
  String setupFlowHaAlertsBody(String ip);

  /// Setup flow: Home Assistant pop-ups step, once on
  ///
  /// In en, this message translates to:
  /// **'Alerts are on'**
  String get setupFlowHaAlertsDone;

  /// Setup flow: Home Assistant dashboard step's title
  ///
  /// In en, this message translates to:
  /// **'Your dashboard on the TV'**
  String get setupFlowHaDashboardTitle;

  /// Setup flow: Home Assistant dashboard step
  ///
  /// In en, this message translates to:
  /// **'Scan with your phone, paste your Home Assistant address and a token, then Send. Use a Home Assistant user made for the TV, not an admin.'**
  String get setupFlowHaDashboardBody;

  /// Setup flow: Home Assistant dashboard step, once the phone sent the sign-in
  ///
  /// In en, this message translates to:
  /// **'Your dashboard is set up'**
  String get setupFlowHaDashboardDone;

  /// Setup flow: Home Assistant TV status step's title
  ///
  /// In en, this message translates to:
  /// **'Tell Home Assistant what\'s on'**
  String get setupFlowHaStatusTitle;

  /// Setup flow: Home Assistant TV status step
  ///
  /// In en, this message translates to:
  /// **'Pair the TV with Hearth in Home Assistant: it tells Home Assistant what\'s playing and the active profile, and takes each kid\'s limits from there. Pairing one TV pairs the others in your household too.'**
  String get setupFlowHaStatusBody;

  /// Setup flow: Home Assistant TV status step, when the phone sent no webhook ID
  ///
  /// In en, this message translates to:
  /// **'The phone didn\'t send a webhook ID. Fill in the last box on the page.'**
  String get setupFlowHaStatusNoWebhook;

  /// Setup flow: Home Assistant TV status step, once set up
  ///
  /// In en, this message translates to:
  /// **'The TV tells Home Assistant what\'s on'**
  String get setupFlowHaStatusDone;

  /// Home screen top bar: chip after an update added one setup card; {feature} is the card's name ("Smart home")
  ///
  /// In en, this message translates to:
  /// **'New in Hearth: {feature}'**
  String setupChipNewOne(String feature);

  /// Home screen top bar: chip after an update added several setup cards; {count} is how many (2 or more)
  ///
  /// In en, this message translates to:
  /// **'New in Hearth · {count}'**
  String setupChipNewMany(int count);

  /// Setup flow: kids profiles step, when Hearth couldn't be kept on every kids profile; the rows below say which
  ///
  /// In en, this message translates to:
  /// **'Hearth isn\'t on every kids profile yet'**
  String get setupFlowKidsNotAll;

  /// Setup flow: a card button that goes on to the next card without changing anything
  ///
  /// In en, this message translates to:
  /// **'Leave it as it is'**
  String get setupFlowLeaveAsIs;

  /// Setup flow: a card button that goes through the card's steps that aren't on yet
  ///
  /// In en, this message translates to:
  /// **'Set up what\'s missing'**
  String get setupFlowSetUpMissing;

  /// Setup flow: on a card that is a choice (the look, TV & power), choose it again
  ///
  /// In en, this message translates to:
  /// **'Choose again'**
  String get setupFlowChooseAgain;

  /// Weather forecast over the home: heading while it shows the coming hours, hour by hour
  ///
  /// In en, this message translates to:
  /// **'Hourly'**
  String get weatherForecastHourly;

  /// Weather forecast over the home: heading while it shows the coming days, day by day
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get weatherForecastDaily;

  /// Weather forecast: what OK on the weather does while the hours show (switch to daily)
  ///
  /// In en, this message translates to:
  /// **'OK: daily'**
  String get weatherForecastShowDaily;

  /// Weather forecast: what OK on the weather does while the days show (switch to hourly)
  ///
  /// In en, this message translates to:
  /// **'OK: hourly'**
  String get weatherForecastShowHourly;

  /// Weather forecast: the current hour's tile
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get weatherForecastNow;

  /// Weather forecast: today's tile among the days
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get weatherForecastToday;

  /// Weather forecast over the home: shown before the source has sent hours or days
  ///
  /// In en, this message translates to:
  /// **'The forecast isn\'t in yet'**
  String get weatherForecastNone;

  /// Settings > Profiles: how long HearthTube may play a day for this profile
  ///
  /// In en, this message translates to:
  /// **'YouTube time per day'**
  String get youTubeLimitTitle;

  /// YouTube time per day: no limit set
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get youTubeLimitNone;

  /// YouTube time per day: a limit in minutes
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute} other{{minutes} minutes}}'**
  String youTubeLimitMinutes(int minutes);

  /// YouTube time per day: what it applies to, under the choices
  ///
  /// In en, this message translates to:
  /// **'For this profile, in HearthTube. With Home Assistant set up, a limit it shares with your other devices counts too.'**
  String get youTubeLimitHint;

  /// Dashboard panel page: button that picks this profile's own Home Assistant dashboard
  ///
  /// In en, this message translates to:
  /// **'Dashboard for this profile'**
  String get haPanelProfileDashboard;

  /// Dashboard panel page: this profile uses the TV's dashboard (the one typed below), not one of its own
  ///
  /// In en, this message translates to:
  /// **'Same as the TV\'s'**
  String get haPanelProfileDashboardTv;

  /// Dashboard picker: title while listing Home Assistant's dashboards
  ///
  /// In en, this message translates to:
  /// **'Choose a dashboard'**
  String get haPanelChooseDashboard;

  /// Dashboard picker: title while listing the chosen dashboard's views; {dashboard} is its title
  ///
  /// In en, this message translates to:
  /// **'Which view of {dashboard}?'**
  String haPanelChooseView(String dashboard);

  /// Dashboard picker: the dashboard without picking a view (it opens on its first)
  ///
  /// In en, this message translates to:
  /// **'Its first view'**
  String get haPanelFirstView;

  /// Dashboard picker: Home Assistant couldn't be asked for its dashboards
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get the dashboards from Home Assistant. Check the address and token below.'**
  String get haPanelDashboardsError;

  /// Calendar over the home (by the top bar's date and time): its title pill and the full week's title
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// Calendar over the home: heading while the date and time have focus (today's events that haven't ended)
  ///
  /// In en, this message translates to:
  /// **'Rest of today'**
  String get calendarRestOfToday;

  /// Calendar over the home: what OK on the date and time does (opens the next 7 days)
  ///
  /// In en, this message translates to:
  /// **'OK: next 7 days'**
  String get calendarShowWeek;

  /// Calendar over the home: shown when today has no more events
  ///
  /// In en, this message translates to:
  /// **'Nothing else today'**
  String get calendarNothingToday;

  /// Calendar: an event without a title
  ///
  /// In en, this message translates to:
  /// **'(No title)'**
  String get calendarNoTitle;

  /// Calendar: an all-day event's time
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get calendarAllDay;

  /// Calendar: an event that's on right now
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get calendarNow;

  /// Calendar: when an event ends ('until 8:00 PM')
  ///
  /// In en, this message translates to:
  /// **'until {time}'**
  String calendarUntil(String time);

  /// Calendar week: tomorrow's heading
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get calendarTomorrow;

  /// Calendar over the home: last tile, how many more events today than shown
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String calendarMore(int count);

  /// Calendar week (opened with OK on the date and time): its heading
  ///
  /// In en, this message translates to:
  /// **'Next {days} days'**
  String calendarNextDays(int days);

  /// Calendar week: shown when no calendar has anything in the coming days
  ///
  /// In en, this message translates to:
  /// **'Nothing on in the next {days} days'**
  String calendarNothingWeek(int days);

  /// Settings > Home screen > Status bar: the page that picks which of the profile's Google calendars on the TV show by the date and time
  ///
  /// In en, this message translates to:
  /// **'Calendars'**
  String get calendarsTitle;

  /// Calendars settings page: what the switches do
  ///
  /// In en, this message translates to:
  /// **'The calendars turned on here show when the date and time at the top right have focus: what\'s left of today, and OK for the next 7 days. Each profile chooses its own.'**
  String get calendarsHelp;

  /// Calendars settings page: while the TV's calendars are being read
  ///
  /// In en, this message translates to:
  /// **'Reading the calendars…'**
  String get calendarsLoading;

  /// Calendars settings page: button that asks to read the profile's calendars on the TV (Android's permission dialog)
  ///
  /// In en, this message translates to:
  /// **'Allow calendar access'**
  String get calendarsAllow;

  /// Calendars settings page: why Hearth asks for calendar access, before it has it
  ///
  /// In en, this message translates to:
  /// **'Hearth can show this profile\'s Google calendars that are synced to the TV. It only reads them, and nothing leaves the TV.'**
  String get calendarsAccessHelp;

  /// Calendars settings page, on a kids profile whose Hearth may not read its calendars; {place} is the settings breadcrumb to the kids profiles page
  ///
  /// In en, this message translates to:
  /// **'Hearth can\'t read this profile\'s calendars yet. A parent can allow it with Fix in {place}.'**
  String calendarsKidsAccess(String place);

  /// Calendars settings page: calendar access was turned down
  ///
  /// In en, this message translates to:
  /// **'Calendar access is turned off. Allow it in Android\'s settings: Apps > Hearth > Permissions.'**
  String get calendarsDenied;

  /// Calendars settings page, on a kids profile: its Hearth hasn't reported its calendars yet
  ///
  /// In en, this message translates to:
  /// **'Waiting for this profile\'s calendars…'**
  String get calendarsWaiting;

  /// Calendars settings page: the profile has no Google calendars on the TV
  ///
  /// In en, this message translates to:
  /// **'This profile has no Google calendars synced to the TV.'**
  String get calendarsNone;

  /// Settings > Home Assistant: the page that picks which Home Assistant calendars show by the date and time
  ///
  /// In en, this message translates to:
  /// **'Calendars'**
  String get haCalendarsTitle;

  /// Calendars settings page: while Home Assistant is being asked
  ///
  /// In en, this message translates to:
  /// **'Asking Home Assistant for its calendars…'**
  String get haCalendarsLoading;

  /// Calendars settings page: Home Assistant isn't set up; {place} is where to set it up (a settings breadcrumb)
  ///
  /// In en, this message translates to:
  /// **'Home Assistant isn\'t set up on this TV yet. Add its address and token in {place}.'**
  String haCalendarsNotSetUp(String place);

  /// Calendars settings page: Home Assistant couldn't be reached
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get the calendars from Home Assistant. Check its address and token.'**
  String get haCalendarsError;

  /// Calendars settings page: Home Assistant answered but has no calendars
  ///
  /// In en, this message translates to:
  /// **'Home Assistant has no calendars.'**
  String get haCalendarsNone;

  /// Calendars settings page: what the switches do
  ///
  /// In en, this message translates to:
  /// **'The calendars turned on here show when the date and time at the top right have focus: what\'s left of today, and OK for the next 7 days. Each profile chooses its own.'**
  String get haCalendarsHelp;

  /// Data usage over the home: its period, today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dataUsageToday;

  /// Data usage over the home: its period, this week so far
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get dataUsageThisWeek;

  /// Data usage over the home: its period, this month so far
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get dataUsageThisMonth;

  /// Data usage over the home: what OK on the top bar's data usage does next (show today)
  ///
  /// In en, this message translates to:
  /// **'OK: today'**
  String get dataUsageShowToday;

  /// Data usage over the home: what OK on the top bar's data usage does next (show this week)
  ///
  /// In en, this message translates to:
  /// **'OK: this week'**
  String get dataUsageShowWeek;

  /// Data usage over the home: what OK on the top bar's data usage does next (show this month)
  ///
  /// In en, this message translates to:
  /// **'OK: this month'**
  String get dataUsageShowMonth;

  /// Data usage over the home: the heading; amount is like 4.2 GB
  ///
  /// In en, this message translates to:
  /// **'{amount} on this TV'**
  String dataUsageOnThisTv(String amount);

  /// Data usage over the home: the tile for Android's own data (system services, updates)
  ///
  /// In en, this message translates to:
  /// **'Android system'**
  String get dataUsageAndroid;

  /// Data usage over the home: the last tile, smaller apps and other profiles together
  ///
  /// In en, this message translates to:
  /// **'Everything else'**
  String get dataUsageEverythingElse;

  /// Data usage over the home: nothing used yet this period
  ///
  /// In en, this message translates to:
  /// **'No data used yet'**
  String get dataUsageNone;

  /// Top bar data usage and data usage over the home: the TV has had no internet for a while
  ///
  /// In en, this message translates to:
  /// **'No internet'**
  String get dataUsageNoInternet;

  /// Data usage over the home: the TV is on Wi-Fi
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get dataUsageWifi;

  /// Data usage over the home: the TV is on a network cable
  ///
  /// In en, this message translates to:
  /// **'Ethernet'**
  String get dataUsageEthernet;

  /// Data usage over the home: the TV is on mobile data
  ///
  /// In en, this message translates to:
  /// **'Mobile data'**
  String get dataUsageMobile;

  /// Data usage over the home: the TV is on no network
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get dataUsageNotConnected;

  /// Data usage over the home: a VPN app is on
  ///
  /// In en, this message translates to:
  /// **'VPN on'**
  String get dataUsageVpnOn;

  /// Data usage over the home: on a network cable, the amounts stay near zero
  ///
  /// In en, this message translates to:
  /// **'Android doesn\'t count data over Ethernet'**
  String get dataUsageEthernetNotCounted;

  /// Home Assistant panel (Hearth's own): Home Assistant isn't set up on this TV
  ///
  /// In en, this message translates to:
  /// **'Home Assistant panel isn\'t set up'**
  String get haNativeNotSetUp;

  /// Home Assistant panel: how to set it up; {place} is where (a settings breadcrumb)
  ///
  /// In en, this message translates to:
  /// **'Add the Home Assistant address and an access token in {place}.'**
  String haNativeNotSetUpDetail(String place);

  /// Home Assistant panel: a quiet row when Home Assistant can't be reached (it's tried again on its own)
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach Home Assistant'**
  String get haNativeUnreachable;

  /// Home Assistant panel: while the dashboard is read
  ///
  /// In en, this message translates to:
  /// **'Loading the dashboard…'**
  String get haNativeLoading;

  /// Home Assistant panel: the dashboard has nothing the panel can draw
  ///
  /// In en, this message translates to:
  /// **'Nothing on this dashboard can be shown here'**
  String get haNativeEmpty;

  /// Home Assistant panel: a time that is now (a sensor's timestamp)
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get haTimeNow;

  /// Home Assistant panel: a time to come; {span} is how long until then ("40 min", "2 h 5 min")
  ///
  /// In en, this message translates to:
  /// **'in {span}'**
  String haTimeIn(String span);

  /// Home Assistant panel: a time gone by; {span} is how long ago ("40 min")
  ///
  /// In en, this message translates to:
  /// **'{span} ago'**
  String haTimeAgo(String span);

  /// Home Assistant panel: a number of minutes, short
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String haSpanMinutes(int count);

  /// Home Assistant panel: a number of hours, short
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String haSpanHours(int count);

  /// Home Assistant panel: a number of days, short
  ///
  /// In en, this message translates to:
  /// **'{count} d'**
  String haSpanDays(int count);

  /// Home Assistant panel: the − button that lowers a thermostat's target (read out by the screen reader)
  ///
  /// In en, this message translates to:
  /// **'Lower'**
  String get haControlLower;

  /// Home Assistant panel: the + button that raises a thermostat's target (read out by the screen reader)
  ///
  /// In en, this message translates to:
  /// **'Raise'**
  String get haControlRaise;

  /// Home Assistant panel: over a thermostat range's lower target
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get haControlLow;

  /// Home Assistant panel: over a thermostat range's upper target
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get haControlHigh;

  /// Home Assistant panel: a player's volume slider (read out by the screen reader)
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get haControlVolume;

  /// Home Assistant panel: a light's brightness slider (read out by the screen reader)
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get haControlBrightness;

  /// Home Assistant panel: a player's previous-track button
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get haControlPrevious;

  /// Home Assistant panel: a player's play button
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get haControlPlay;

  /// Home Assistant panel: a player's pause button
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get haControlPause;

  /// Home Assistant panel: a player's stop button
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get haControlStop;

  /// Home Assistant panel: a player's next-track button
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get haControlNext;

  /// Home Assistant panel: the button that turns a player on
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get haControlTurnOn;

  /// Dashboard panel settings: switch; the panel shows Home Assistant's own web page instead of Hearth's remote-friendly drawing of it
  ///
  /// In en, this message translates to:
  /// **'Show the full dashboard instead'**
  String get haPanelFullDashboard;

  /// Dashboard panel settings: under the full-dashboard switch
  ///
  /// In en, this message translates to:
  /// **'Home Assistant\'s own page. The remote can\'t reach its controls.'**
  String get haPanelFullDashboardDetail;

  /// Weather summary heading in the evening and night
  ///
  /// In en, this message translates to:
  /// **'Tonight'**
  String get weatherSummaryTonight;

  /// Weather forecast: hint that OK goes back to the summary
  ///
  /// In en, this message translates to:
  /// **'OK: summary'**
  String get weatherForecastShowSummary;

  /// Weather summary: today's high and low, already formatted with degrees
  ///
  /// In en, this message translates to:
  /// **'High {high} · Low {low}'**
  String weatherSummaryHighLow(String high, String low);

  /// Weather summary: tonight's low, already formatted with degrees
  ///
  /// In en, this message translates to:
  /// **'Low {low}'**
  String weatherSummaryLow(String low);

  /// Weather summary: highest chance of rain or snow, in percent
  ///
  /// In en, this message translates to:
  /// **'{percent}% chance of rain or snow'**
  String weatherSummaryPrecip(String percent);

  /// Weather summary: the temperature now, already formatted
  ///
  /// In en, this message translates to:
  /// **'Now {temp}'**
  String weatherSummaryNow(String temp);

  /// Weather summary tonight: tomorrow's high, already formatted
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: high {high}'**
  String weatherSummaryTomorrowHigh(String high);

  /// Weather condition name in the weather summary
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get weatherConditionClear;

  /// Weather condition name in the weather summary
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get weatherConditionPartlyCloudy;

  /// Weather condition name in the weather summary
  ///
  /// In en, this message translates to:
  /// **'Cloudy'**
  String get weatherConditionCloudy;

  /// Weather condition name in the weather summary
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get weatherConditionRain;

  /// Weather condition name in the weather summary
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get weatherConditionSnow;

  /// Weather condition name in the weather summary
  ///
  /// In en, this message translates to:
  /// **'Thunderstorms'**
  String get weatherConditionStorm;

  /// Weather condition name in the weather summary
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get weatherConditionFog;

  /// Weather condition name in the weather summary
  ///
  /// In en, this message translates to:
  /// **'Windy'**
  String get weatherConditionWind;

  /// Streaming app PINs: the row (and the pad's title) for an app's account-wide content PIN (Paramount+), asked for when a title starts
  ///
  /// In en, this message translates to:
  /// **'{app} content PIN'**
  String contentPinRow(String app);

  /// Streaming app PINs: under the content PIN row, which profiles it's typed in
  ///
  /// In en, this message translates to:
  /// **'Typed only in adults’ profiles that have a Google TV PIN lock'**
  String get contentPinRowHint;

  /// Streaming app PINs: under the pad for the content PIN
  ///
  /// In en, this message translates to:
  /// **'The PIN {app} asks for when a title starts. Hearth types it only in an adult’s profile that has its own Google TV PIN lock, never in a kids profile. It stays on this TV, encrypted, and is never shown.'**
  String contentPinEnterSubtitle(String app);

  /// Home Assistant: whether HearthTube shares what's playing
  ///
  /// In en, this message translates to:
  /// **'Share what\'s playing in HearthTube?'**
  String get setupFlowHaNowPlayingTitle;

  /// Home Assistant: whether HearthTube shares what's playing
  ///
  /// In en, this message translates to:
  /// **'HearthTube can tell Home Assistant the title and channel of the video playing, for your automations and dashboards. Without it, Home Assistant still knows that YouTube is playing, not what.'**
  String get setupFlowHaNowPlayingBody;

  /// Home Assistant: whether HearthTube shares what's playing
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get setupFlowHaNowPlayingYes;

  /// Home Assistant: whether HearthTube shares what's playing
  ///
  /// In en, this message translates to:
  /// **'Don\'t share'**
  String get setupFlowHaNowPlayingNo;

  /// Home Assistant: whether HearthTube shares what's playing
  ///
  /// In en, this message translates to:
  /// **'Share what\'s playing in HearthTube'**
  String get haShareNowPlaying;

  /// Home Assistant: whether HearthTube shares what's playing
  ///
  /// In en, this message translates to:
  /// **'The video\'s title and channel, to Home Assistant'**
  String get haShareNowPlayingDetail;

  /// Home Assistant: this TV as a Bluetooth proxy for Home Assistant (off by default)
  ///
  /// In en, this message translates to:
  /// **'Share Bluetooth with Home Assistant'**
  String get haShareBluetooth;

  /// Home Assistant: why the TV shares its Bluetooth (said once when turning it on asks for permissions)
  ///
  /// In en, this message translates to:
  /// **'Home Assistant hears nearby phones and watches through this TV, to know who\'s in the room'**
  String get haShareBluetoothDetail;

  /// Home Assistant: Bluetooth sharing is on but Android's permissions aren't given
  ///
  /// In en, this message translates to:
  /// **'Needs permission on this TV: location and Bluetooth scanning'**
  String get haShareBluetoothNeedsPermission;

  /// Home Assistant: asks for Android's permissions Bluetooth sharing needs
  ///
  /// In en, this message translates to:
  /// **'Allow Bluetooth sharing'**
  String get haShareBluetoothAllow;

  /// Home Assistant: Bluetooth sharing is on but the TV's Bluetooth is off
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off on this TV'**
  String get haShareBluetoothBluetoothOff;

  /// Home Assistant: Bluetooth sharing is on but the TV's location setting is off
  ///
  /// In en, this message translates to:
  /// **'Location is off on this TV: Android finds no Bluetooth devices without it'**
  String get haShareBluetoothLocationOff;

  /// Home Assistant: Bluetooth sharing is on but Android hasn't let it start
  ///
  /// In en, this message translates to:
  /// **'Not running yet: it starts when Hearth TV is next on screen'**
  String get haShareBluetoothStopped;

  /// Home Assistant: the Hearth integration's pairing page and tile
  ///
  /// In en, this message translates to:
  /// **'Pair with Home Assistant'**
  String get haPairTitle;

  /// Home Assistant: summary of the pairing tile when paired
  ///
  /// In en, this message translates to:
  /// **'Paired'**
  String get haPairPaired;

  /// Home Assistant: summary of the pairing tile when not paired
  ///
  /// In en, this message translates to:
  /// **'Not paired'**
  String get haPairNotPaired;

  /// Home Assistant pairing: what pairing does and what it needs
  ///
  /// In en, this message translates to:
  /// **'With the Hearth integration in Home Assistant, this TV reports what it\'s doing and gets each profile\'s time limits, with no token or webhook. Install the integration and add it in Home Assistant first (Settings > Devices & services > Add integration > Hearth).'**
  String get haPairIntro;

  /// Home Assistant pairing: start pairing
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get haPairStart;

  /// Home Assistant pairing: what to do while the code is shown
  ///
  /// In en, this message translates to:
  /// **'In Home Assistant, open Settings > Devices & services. Under Discovered, open this TV, check it shows the same code, and confirm.'**
  String get haPairCode;

  /// Home Assistant pairing: it worked
  ///
  /// In en, this message translates to:
  /// **'Paired. This TV reports to Home Assistant\'s Hearth integration now, and gets its time limits from it.'**
  String get haPairDone;

  /// Home Assistant pairing: already paired; {url} is the address
  ///
  /// In en, this message translates to:
  /// **'This TV is paired with Home Assistant at {url}.'**
  String haPairIsPaired(String url);

  /// Home Assistant pairing: forget the pairing on this TV
  ///
  /// In en, this message translates to:
  /// **'Unpair'**
  String get haPairUnpair;

  /// Home Assistant pairing: after unpairing
  ///
  /// In en, this message translates to:
  /// **'Unpaired. To remove the TV from Home Assistant too, delete its device there.'**
  String get haPairUnpaired;

  /// Home Assistant pairing: no address
  ///
  /// In en, this message translates to:
  /// **'Enter Home Assistant\'s address first.'**
  String get haPairNoAddress;

  /// Home Assistant pairing: the integration is installed but not set up
  ///
  /// In en, this message translates to:
  /// **'Home Assistant has the Hearth integration but no household yet. Add it there first (Settings > Devices & services > Add integration > Hearth).'**
  String get haPairNotSetUp;

  /// Home Assistant pairing: the integration isn't installed
  ///
  /// In en, this message translates to:
  /// **'Home Assistant answered, but the Hearth integration isn\'t installed there.'**
  String get haPairNoIntegration;

  /// Home Assistant pairing: no answer
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach Home Assistant at that address.'**
  String get haPairUnreachable;

  /// Home Assistant pairing: asked too often
  ///
  /// In en, this message translates to:
  /// **'Home Assistant has other requests waiting. Try again in a minute.'**
  String get haPairTryLater;

  /// Home Assistant pairing: the TV isn't on the home network
  ///
  /// In en, this message translates to:
  /// **'Home Assistant only pairs TVs on the home network.'**
  String get haPairNotLocal;

  /// Home Assistant pairing: something else went wrong
  ///
  /// In en, this message translates to:
  /// **'Pairing didn\'t work. Try again.'**
  String get haPairFailed;

  /// Home Assistant pairing: refused
  ///
  /// In en, this message translates to:
  /// **'Home Assistant turned the request down.'**
  String get haPairDenied;

  /// Home Assistant pairing: expired
  ///
  /// In en, this message translates to:
  /// **'The request ended before it was confirmed. Try again.'**
  String get haPairEnded;

  /// Small badge on an app's card on the home (a kids profile): the app's group has no time left today
  ///
  /// In en, this message translates to:
  /// **'0 left'**
  String get appOutOfTimeBadge;

  /// Screen reader label of an app's card on the home when the kid can't open it now (time up, a pause or bedtime); {app} is the app's name
  ///
  /// In en, this message translates to:
  /// **'{app}, out of time'**
  String appOutOfTimeLabel(String app);

  /// Time's up card: an adult paused this app or group (hearth.pause with an app or group).
  ///
  /// In en, this message translates to:
  /// **'{group} is paused'**
  String timeUpGroupPaused(String group);

  /// Time's up card: an adult paused this app or group, with the reason they gave.
  ///
  /// In en, this message translates to:
  /// **'{group} is paused: {reason}'**
  String timeUpGroupPausedReason(String group, String reason);

  /// Time's up card: a category (such as Games) reached its cap for today but today's time isn't used up; {group} is the category's name, {left} the time left for other apps (timeUpMinutes, timeUpHours or timeUpHoursMinutes)
  ///
  /// In en, this message translates to:
  /// **'{group} are done for today · {left} left for other things'**
  String timeUpCategoryDone(String group, String left);

  /// Time's up card: a length of time under an hour, such as 40 min
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String timeUpMinutes(int minutes);

  /// Time's up card: a whole number of hours, such as 1 h
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String timeUpHours(int hours);

  /// Time's up card: hours and minutes, such as 1 h 10 min
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String timeUpHoursMinutes(int hours, int minutes);

  /// Time's up card (a kids profile, Home Assistant's Hearth integration): an app's group has no time left today; {group} is the group's name, such as Games
  ///
  /// In en, this message translates to:
  /// **'Time\'s up for {group} today'**
  String timeUpForGroup(String group);

  /// Time's up card: a family pause from Home Assistant holds the apps; {reason} is the reason an adult gave, such as Dinner
  ///
  /// In en, this message translates to:
  /// **'Screens paused: {reason}'**
  String timeUpPaused(String reason);

  /// Time's up card: a family pause from Home Assistant, with no reason given
  ///
  /// In en, this message translates to:
  /// **'Screens paused for now'**
  String get timeUpPausedNoReason;

  /// Time's up card: the kid's bedtime lock is on
  ///
  /// In en, this message translates to:
  /// **'It\'s bedtime'**
  String get timeUpBedtime;

  /// Time's up card: the kid's school time lock is on
  ///
  /// In en, this message translates to:
  /// **'It\'s school time'**
  String get timeUpSchoolTime;

  /// Time's up card: another lock from Home Assistant is on
  ///
  /// In en, this message translates to:
  /// **'Locked for now'**
  String get timeUpLocked;

  /// Time's up card: when the pause or lock ends; {time} is a time of day, such as 7:00 PM
  ///
  /// In en, this message translates to:
  /// **'Until {time}'**
  String timeUpUntil(String time);

  /// Time's up card: above the buttons a kid picks an amount of bonus time with (bonus time adds to today's time, for any app)
  ///
  /// In en, this message translates to:
  /// **'Ask for bonus time'**
  String get askForMoreTime;

  /// Time's up card: a button asking for this many more minutes
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String askMinutes(int minutes);

  /// Time's up card: the request for more time was sent and no adult has answered yet
  ///
  /// In en, this message translates to:
  /// **'Asked for {minutes} min bonus; waiting for an adult'**
  String askWaiting(int minutes);

  /// Time's up card: an adult said yes to the request for more time
  ///
  /// In en, this message translates to:
  /// **'An adult gave you {minutes} min bonus'**
  String askApproved(int minutes);

  /// Time's up card: an adult said no to the request for more time
  ///
  /// In en, this message translates to:
  /// **'An adult said not now'**
  String get askDenied;

  /// Time's up card: the request for more time expired without an answer
  ///
  /// In en, this message translates to:
  /// **'No adult answered in time. You can ask again.'**
  String get askExpired;

  /// Time's up card: after an adult said not now, the kid waits before asking again
  ///
  /// In en, this message translates to:
  /// **'You can ask again in {minutes} min'**
  String askCooldown(int minutes);

  /// Time's up card: Home Assistant doesn't know whose profile this is
  ///
  /// In en, this message translates to:
  /// **'This profile isn\'t set up in Home Assistant yet, so it can\'t ask.'**
  String get askNoPerson;

  /// Time's up card: the request couldn't be sent
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach Home Assistant. Try again in a moment.'**
  String get askUnreachable;

  /// Home screen top bar and time detail (a kids profile, Home Assistant's Hearth integration): today's time left when Home Assistant gave no line of its own; {left} is a length (timeUpMinutes, timeUpHours or timeUpHoursMinutes)
  ///
  /// In en, this message translates to:
  /// **'{left} left today'**
  String timeLeftToday(String left);

  /// Home screen top bar and time detail: today's time is used up
  ///
  /// In en, this message translates to:
  /// **'No time left today'**
  String get timeLeftNone;

  /// Kid's time pill in the top bar during bedtime (instead of the minutes left)
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get timeLeftHeldBedtime;

  /// Kid's time pill in the top bar during school time
  ///
  /// In en, this message translates to:
  /// **'School time'**
  String get timeLeftHeldSchoolTime;

  /// Kid's time pill in the top bar while screens are paused
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get timeLeftHeldPaused;

  /// Kid's time pill in the top bar while something else locks the screens
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get timeLeftHeldLocked;

  /// Kid's time pill: what holds the kid and when it ends, e.g. 'Bedtime until 7:00 AM'
  ///
  /// In en, this message translates to:
  /// **'{what} until {time}'**
  String timeLeftHeldUntil(String what, String time);

  /// Home screen top bar and time detail: only bonus time is left today; {left} is a length
  ///
  /// In en, this message translates to:
  /// **'{left} bonus left'**
  String timeLeftBonusOnly(String left);

  /// Home screen top bar and time detail: an adult made today's time unlimited (no end given)
  ///
  /// In en, this message translates to:
  /// **'Unlimited today'**
  String get timeLeftUnlimited;

  /// Home screen top bar and time detail: an adult made time unlimited until then; {time} is a time of day, such as 6:00 PM
  ///
  /// In en, this message translates to:
  /// **'Unlimited until {time}'**
  String timeLeftUnlimitedUntil(String time);

  /// Time detail dialog title (opened from the time left on the home screen's top bar)
  ///
  /// In en, this message translates to:
  /// **'Your time today'**
  String get timeLeftTitle;

  /// Time detail: bonus time an adult gave today; {left} and {total} are lengths
  ///
  /// In en, this message translates to:
  /// **'Bonus time: {left} left of {total}'**
  String timeLeftBonus(String left, String total);

  /// Time detail: a category's time left when Home Assistant gave no line; {group} is its name, such as Games; {left} a length
  ///
  /// In en, this message translates to:
  /// **'{group}: {left} left'**
  String timeLeftCategory(String group, String left);

  /// Time detail: an adult raised a category's limit until a time; {group} is its name, {time} a time of day
  ///
  /// In en, this message translates to:
  /// **'{group}: extra time until {time}'**
  String timeLeftCategoryRaisedUntil(String group, String time);

  /// Time detail: an adult raised a category's limit for today; {group} is its name
  ///
  /// In en, this message translates to:
  /// **'{group}: extra time today'**
  String timeLeftCategoryRaised(String group);

  /// Time detail: a category's own bonus time left when Home Assistant gave no line; {group} is its name, {left} a length
  ///
  /// In en, this message translates to:
  /// **'{group}: {left} bonus left'**
  String timeLeftCategoryBonus(String group, String left);

  /// Time detail and time's up card: an adult allowed a category (or app) until a time; {group} is its name, {time} a time of day
  ///
  /// In en, this message translates to:
  /// **'{group} allowed until {time}'**
  String timeLeftAllowedUntil(String group, String time);

  /// Time detail and time's up card: an adult allowed an app or category until the kid gets somewhere; {what} is its name, {ends} Home Assistant's words, such as ends when you get home
  ///
  /// In en, this message translates to:
  /// **'{what} allowed · {ends}'**
  String timeLeftAllowEnds(String what, String ends);

  /// As timeLeftAllowEnds when the app's name isn't known; {ends} is Home Assistant's words, such as ends when you get home
  ///
  /// In en, this message translates to:
  /// **'Allowed · {ends}'**
  String timeLeftAllowEndsUnnamed(String ends);

  /// Time detail: an adult took today's School time off
  ///
  /// In en, this message translates to:
  /// **'No School time today'**
  String get timeLeftSchoolOff;

  /// Time detail: heading above where today's bonus time and other extra time came from
  ///
  /// In en, this message translates to:
  /// **'Where extra time came from'**
  String get timeLeftWhereFrom;

  /// Time's up card: an app's own daily limit (set in Hearth) is used up for today; {app} is the app's name
  ///
  /// In en, this message translates to:
  /// **'{app}: daily limit reached'**
  String timeUpAppLimit(String app);

  /// Time's up card: under timeUpAppLimit
  ///
  /// In en, this message translates to:
  /// **'It opens again tomorrow'**
  String get timeUpAppLimitBack;

  /// Time's up card: an adult blocked this app; {app} is the app's name
  ///
  /// In en, this message translates to:
  /// **'{app} is blocked'**
  String timeUpAppBlocked(String app);

  /// Time's up card: under timeUpAppBlocked
  ///
  /// In en, this message translates to:
  /// **'An adult blocked this app'**
  String get timeUpAppBlockedHint;

  /// Time's up card: other things holding the kid besides the first one; {what} is a list such as screens paused, School time
  ///
  /// In en, this message translates to:
  /// **'Also: {what}'**
  String timeUpAlso(String what);

  /// Time's up card: in timeUpAlso's list, the bedtime lock
  ///
  /// In en, this message translates to:
  /// **'bedtime'**
  String get timeUpAlsoBedtime;

  /// Time's up card: in timeUpAlso's list, the School time lock
  ///
  /// In en, this message translates to:
  /// **'School time'**
  String get timeUpAlsoSchoolTime;

  /// Time's up card: in timeUpAlso's list, a family pause
  ///
  /// In en, this message translates to:
  /// **'screens paused'**
  String get timeUpAlsoPause;

  /// Time's up card: in timeUpAlso's list, any other lock
  ///
  /// In en, this message translates to:
  /// **'another lock'**
  String get timeUpAlsoOther;

  /// Time's up card: Home Assistant refused the request for another reason
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t ask just now. Try again in a moment.'**
  String get askFailed;

  /// Setup flow: Your family card's note, under what it includes
  ///
  /// In en, this message translates to:
  /// **'Hearth follows Google TV\'s profiles. Add everyone in Google TV first: Settings → Accounts & profiles.'**
  String get setupFlowFamilyProfilesNote;

  /// Setup flow: the step that says profiles are made in Google TV, not in Hearth
  ///
  /// In en, this message translates to:
  /// **'Add everyone in Google TV'**
  String get setupFlowProfilesTitle;

  /// Setup flow: profiles step, under its title
  ///
  /// In en, this message translates to:
  /// **'Hearth doesn\'t make profiles. It follows the ones on Google TV, and shows each person their own home.'**
  String get setupFlowProfilesBody;

  /// Setup flow: profiles step, first point; Accounts & profiles is Google TV's own wording
  ///
  /// In en, this message translates to:
  /// **'Add every adult and every child as a profile in Google TV: Settings → Accounts & profiles.'**
  String get setupFlowProfilesStep1;

  /// Setup flow: profiles step, second point (Google TV's app choice for a kids profile)
  ///
  /// In en, this message translates to:
  /// **'Kids\' profiles get their apps from Google TV. For each kid, pick their apps in Google TV: Settings → Accounts & profiles → the kid\'s profile → Apps.'**
  String get setupFlowProfilesStep2;

  /// Setup flow: profiles step, third point
  ///
  /// In en, this message translates to:
  /// **'Hearth can\'t show an app that a kid\'s profile doesn\'t have.'**
  String get setupFlowProfilesStep3;

  /// Setup flow: profiles step, small print
  ///
  /// In en, this message translates to:
  /// **'Someone new later? Add them in Google TV the same way.'**
  String get setupFlowProfilesLater;

  /// Setup flow: the step for a TV paired with Hearth on Home Assistant: don't use Google TV's or Family Link's own limits on kids' TV profiles
  ///
  /// In en, this message translates to:
  /// **'Leave Google\'s time limits off'**
  String get setupFlowGoogleLimitsTitle;

  /// Setup flow: Google's time limits step, under its title
  ///
  /// In en, this message translates to:
  /// **'Hearth on Home Assistant runs your kids\' screen time. Don\'t turn on a daily time limit or bedtime for a kid\'s TV profile in Google TV or in Family Link.'**
  String get setupFlowGoogleLimitsBody;

  /// Setup flow: Google's time limits step, why
  ///
  /// In en, this message translates to:
  /// **'Google\'s own limit wins over Hearth. Extra time and approvals can\'t get past it, and Hearth shows \"Google TV\'s own limit\".'**
  String get setupFlowGoogleLimitsWhy;

  /// Setup flow: Google's time limits step, what to do when one is on
  ///
  /// In en, this message translates to:
  /// **'If one is on, turn it off in Family Link, or in Google TV for that kid\'s profile. Set limits and bedtime in Home Assistant instead.'**
  String get setupFlowGoogleLimitsFix;

  /// Setup flow and Set up Hearth: shown when Hearth saw Google TV's own time's up screen (a kid's daily limit) in the last week
  ///
  /// In en, this message translates to:
  /// **'Hearth saw Google TV\'s own time\'s up screen on this TV lately, so one of these limits is on.'**
  String get setupFlowGoogleLimitsSeen;

  /// Set up Hearth (Settings): heading over the things set in Google TV itself
  ///
  /// In en, this message translates to:
  /// **'Google TV\'s own settings'**
  String get setupChecklistGoogleTv;

  /// Set up Hearth: the tile that explains profiles and kids' apps are set in Google TV
  ///
  /// In en, this message translates to:
  /// **'Profiles and kids\' apps'**
  String get setupChecklistProfilesTitle;

  /// Set up Hearth: the Google's time limits tile when Hearth saw Google TV's own time's up screen lately
  ///
  /// In en, this message translates to:
  /// **'Google TV\'s own limit is on'**
  String get setupChecklistGoogleLimitsOn;

  /// A kid's own screen-time rules (a TV without Home Assistant): the tile and page title
  ///
  /// In en, this message translates to:
  /// **'Screen time'**
  String get screenTimeTitle;

  /// Screen time tile: the kid has no rules
  ///
  /// In en, this message translates to:
  /// **'No limits'**
  String get screenTimeNone;

  /// Screen time tile: the kid has rules
  ///
  /// In en, this message translates to:
  /// **'Limits set'**
  String get screenTimeSet;

  /// Screen time tile when Home Assistant decides the kid's limits
  ///
  /// In en, this message translates to:
  /// **'Set in Home Assistant'**
  String get screenTimeInHomeAssistant;

  /// Screen time page: what the limits cover
  ///
  /// In en, this message translates to:
  /// **'For this kid on every TV in your household. Time in any app counts, except Hearth itself.'**
  String get screenTimeHint;

  /// Screen time: the daily total, time in every app
  ///
  /// In en, this message translates to:
  /// **'Daily time'**
  String get screenTimeAll;

  /// Screen time: the group of games
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get screenTimeGames;

  /// Screen time: the group of YouTube and HearthTube
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get screenTimeYouTube;

  /// Screen time: minutes on Monday to Friday
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get screenTimeWeekdays;

  /// Screen time: minutes on Saturday and Sunday
  ///
  /// In en, this message translates to:
  /// **'Weekends'**
  String get screenTimeWeekends;

  /// Screen time: a limit of 0 minutes
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get screenTimeNoneAllowed;

  /// Screen time page: the bedtime section and its start
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get bedtimeTitle;

  /// Bedtime: none
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get bedtimeOff;

  /// Bedtime: when it ends in the morning
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get bedtimeUntil;

  /// Bedtime: which nights it holds
  ///
  /// In en, this message translates to:
  /// **'Nights'**
  String get bedtimeNights;

  /// Bedtime nights: all
  ///
  /// In en, this message translates to:
  /// **'Every night'**
  String get bedtimeNightsAll;

  /// Bedtime nights: before a weekday
  ///
  /// In en, this message translates to:
  /// **'School nights (Sunday to Thursday)'**
  String get bedtimeNightsWeekdays;

  /// Bedtime nights: before a weekend day
  ///
  /// In en, this message translates to:
  /// **'Friday and Saturday'**
  String get bedtimeNightsWeekends;

  /// Settings > Family: let a computer on the network debug the TV for two minutes (Hearth answers others Cancel)
  ///
  /// In en, this message translates to:
  /// **'Allow a computer to connect'**
  String get adbAllowTitle;

  /// After the Parent PIN: what allowing a computer does; quotes Android's debugging prompt
  ///
  /// In en, this message translates to:
  /// **'For the next 2 minutes, when the TV asks \"Allow debugging?\", it\'s yours to answer. After that, Hearth says no to any computer but its own again.'**
  String get adbAllowBody;

  /// Settings > Family row and page title: phones paired with Hearth TV's remote API
  ///
  /// In en, this message translates to:
  /// **'Phones that control this TV'**
  String get remotePhonesTitle;

  /// Phones that control this TV: shown when none is paired
  ///
  /// In en, this message translates to:
  /// **'No phone is paired. A phone app such as Glint pairs with a code this TV shows.'**
  String get remotePhonesNone;

  /// Phones that control this TV: a phone marked as an adult's
  ///
  /// In en, this message translates to:
  /// **'An adult\'s phone'**
  String get remotePhonesAdult;

  /// Phones that control this TV: a phone that is neither a kid's nor an adult's (every new pairing); it follows kid rules and gets no minutes
  ///
  /// In en, this message translates to:
  /// **'Not this one'**
  String get remotePhonesNotThisOne;

  /// Phones that control this TV: a phone bound to one kid (their minutes, their asks), and the action that binds it
  ///
  /// In en, this message translates to:
  /// **'{name}\'s phone'**
  String remotePhonesKid(String name);

  /// Phones that control this TV: action, forgets the phone
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remotePhonesRemove;

  /// Phones that control this TV: shown in a kids profile
  ///
  /// In en, this message translates to:
  /// **'Only an adult\'s profile can set whose phone it is.'**
  String get remotePhonesAdultOnly;

  /// Phones that control this TV: explanation under the list
  ///
  /// In en, this message translates to:
  /// **'A kid\'s phone sees that kid\'s minutes and can ask for more. A phone that\'s not an adult\'s can\'t open apps the profile on the TV can\'t open now. Keys and power go through the TV\'s own remote, not Hearth.'**
  String get remotePhonesAbout;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
