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

import 'package:flauncher/providers/held_apps.dart';
import 'package:flauncher/providers/home_forecast.dart';
import 'package:flauncher/providers/home_agenda.dart';
import 'package:flauncher/providers/home_data_usage.dart';
import 'package:flauncher/widgets/calendar_agenda.dart';
import 'package:flauncher/widgets/data_usage_row.dart';
import 'package:flauncher/widgets/weather_forecast_row.dart';
import 'package:flauncher/widgets/profile_transition_overlay.dart';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flauncher/actions.dart';
import 'package:flauncher/custom_traversal_policy.dart';
import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/launcher_state.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/widgets/apps_grid.dart';
import 'package:flauncher/widgets/frosted_glass.dart';
import 'package:flauncher/widgets/painted_once.dart';
import 'package:flauncher/widgets/category_container_common.dart';
import 'package:flauncher/widgets/category_row.dart';
import 'package:flauncher/widgets/home_dock.dart';
import 'package:flauncher/widgets/launcher_alternative_view.dart';
import 'package:flauncher/widgets/focus_aware_app_bar.dart';
import 'package:flauncher/providers/home_search.dart';
import 'package:flauncher/widgets/search/search_entry.dart';
import 'package:flauncher/widgets/search/search_grid_page.dart';
import 'package:flauncher/widgets/search/search_results_row.dart';
import 'package:flauncher/widgets/settings/settings_panel.dart';
import 'package:flauncher/providers/ha_panel_service.dart';
import 'package:flauncher/widgets/ha_panel/ha_panel.dart';
import 'package:flauncher/widgets/ha_panel/ha_panel_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/widgets/app_card.dart';
import 'package:flauncher/widgets/continue_watching_row.dart';
import 'package:flauncher/widgets/shelf/shelf.dart';
import 'package:flauncher/providers/watch_next_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/profile_service.dart';

import 'models/category.dart';
import 'package:flauncher/widgets/title_pill.dart';
import 'package:flauncher/widgets/time_up_card.dart';
import 'package:flauncher/widgets/notice_press.dart';
import 'package:flauncher/quiet_failure.dart';

class FLauncher extends StatefulWidget {
  const FLauncher({super.key});

  @override
  State<FLauncher> createState() => _FLauncherState();
}

class _FLauncherState extends State<FLauncher> {
  final GlobalKey<FocusAwareAppBarState> _appBarKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  /// Whether the fade behind Continue Watching's or the search's details shows. It's drawn full width, behind the
  /// home's side padding, so the home sets it after each build.
  final ValueNotifier<bool> _detailsScrimVisible = ValueNotifier(false);

  /// Wraps the dock layout's first screen (Continue Watching + dock).
  final FocusNode _firstScreenFocusNode = FocusNode(canRequestFocus: false, skipTraversal: true);

  /// Wraps the sections below the dock.
  final FocusNode _belowDockFocusNode = FocusNode(canRequestFocus: false, skipTraversal: true);

  /// Focus is in the sections below the dock, so the wallpaper is blurred behind them.
  bool _browsingBelowDock = false;

  /// Focus is in the top bar: the dock and Continue Watching are hidden.
  bool _topBarFocused = false;

  /// On the dock layout's first screen, the dock and Continue Watching take turns: Up from the dock
  /// slides the dock away and shows Continue Watching; Down from there brings the dock back.
  bool _showingRecents = false;
  final FocusNode _dockFocusNode = FocusNode(canRequestFocus: false, skipTraversal: true);
  final FocusNode _recentsFocusNode = FocusNode(canRequestFocus: false, skipTraversal: true);
  FocusNode? _lastDockFocus;

  /// Continue Watching has something to show (set as the home builds).
  bool _recentsAvailable = false;

  /// The focused favourite's own recently-played row, above the dock (design §3). Landing leaves the wallpaper open:
  /// the row only follows the dock's selection after the first Left or Right there ([_followArmed]), and shows once
  /// the selection has rested on a favourite for [_followDelay]. Up goes into it; Down comes back to that favourite.
  bool _followArmed = false;
  String? _focusedFavourite;
  String? _followPackage;
  Timer? _followTimer;
  bool _inFollowRow = false;
  static const Duration _followDelay = Duration(milliseconds: 400);
  final FocusNode _followRowFocusNode = FocusNode(canRequestFocus: false, skipTraversal: true);

  /// The followed favourite's row has titles (set as the home builds).
  bool _followAvailable = false;

  /// The shelf below the dock, for Down from the dock (its first tile).
  final GlobalKey<HomeShelfState> _shelfKey = GlobalKey();

  /// A search's results are in the dock's spot (Continue Watching's place), as Continue Watching takes it.
  bool _showingSearch = false;
  final FocusNode _searchRowFocusNode = FocusNode(canRequestFocus: false, skipTraversal: true);

  /// The search box is open over the home (typing, or listening when [_searchVoice]).
  bool _searchTyping = false;
  bool _searchVoice = false;
  HomeSearch? _homeSearch;
  bool _awaitingResults = false;

  /// Wraps the home's apps when there's no dock: the single grid, or the sections with the dock switched off.
  final FocusNode _appsGridFocusNode = FocusNode(canRequestFocus: false, skipTraversal: true);

  ProfileService? _profileService;
  String? _lastProfile;

  /// A profile just switched to, until the selection has landed on its home.
  String? _landingProfile;
  // Whether the welcome card was up (a profile picked or switching) at the last profile change
  bool _cardWasUp = false;

  /// The home's layout as last built: the dock, one grid without it, or the plain list of sections.
  _HomeLayout? _layout;

  /// The layout changed under the selection (the first app added to Favorites brings in the dock, the last one
  /// removed takes it away): the card that had focus went with the old layout, so the selection lands on the home
  /// again once nothing is open over it. Otherwise it would fall back to the top bar.
  bool _relandOnHome = false;

  /// Hearth's own Home Assistant panel's connection, made the first time it opens and kept with the home.
  HaPanelService? _haPanel;

  /// Hearth's own Home Assistant panel while it's open: a switch to a kids profile closes it.
  Route<void>? _haPanelRoute;

  // Whether a kids profile was on at the last profile change
  bool _kidsProfileOn = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_onFocusMoved);
    // The remote's mapped search button: open search, by voice or keyboard.
    FLauncherChannel.listenForSearch(_openSearch);
    // Profile Pairing's "Change PIN": Settings on that app's profile PINs.
    FLauncherChannel.listenForProfilePins(_openProfilePins);
    // A Hearth integration notice's button: the Parent PIN pad for it
    FLauncherChannel.listenForNoticePress(_openNoticePress);
    // Home means the home: whatever is open over it closes
    FLauncherChannel.listenForHomePressed(_onHomePressed);
    // An app picked here was held (its group's time is up, a family pause): the time's up card says why
    FLauncherChannel.listenForTimeUp(_showTimeUp);
    final channel = context.read<FLauncherChannel>();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final pending = await channel.takePendingSearch();
        if (pending != null) _openSearch(pending);
      } catch (err) { noteFailure('flauncher', err); }
      try {
        final pins = await channel.takePendingProfilePins();
        if (pins != null) _openProfilePins(pins);
      } catch (err) { noteFailure('flauncher', err); }
      try {
        final press = await channel.takePendingNoticePress();
        if (press != null) _openNoticePress(press);
      } catch (err) { noteFailure('flauncher', err); }
    });
    _homeSearch = context.read<HomeSearch?>();
    _homeSearch?.addListener(_onSearchChanged);
    _homeSearch?.backHandler = _searchBack;
    _profileService = context.read<ProfileService?>();
    _lastProfile = _profileService?.activeProfileKey;
    _profileService?.addListener(_onProfileChanged);
    _appsService = context.read<AppsService?>();
    _appsService?.addListener(_onAppsChanged);
  }

  AppsService? _appsService;
  DateTime? _landedAt;

  /// After a profile switch the profile's apps can arrive well after the welcome card (a kids profile's user is
  /// still unlocking), and the card that had focus can be rebuilt away: while nothing on the home has focus, the
  /// selection lands on the dock again as the apps come in. Only for a few minutes after a switch.
  void _onAppsChanged() {
    final at = _landedAt;
    if (at == null || DateTime.now().difference(at) > const Duration(minutes: 3)) return;
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null || focus.context == null || focus is FocusScopeNode) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _landOnHome());
    }
  }

  /// Arriving in a profile, the selection starts on the first dock app, or the first app when there's no dock.
  void _onProfileChanged() {
    final profiles = _profileService;
    if (profiles == null) return;
    // The Home Assistant panel is for adults: a kids profile coming on closes it, Hearth's own and the full dashboard
    if (profiles.isKidsProfile && !_kidsProfileOn) _closeHaPanel();
    _kidsProfileOn = profiles.isKidsProfile;
    final key = profiles.activeProfileKey;
    if (key != null && key != _lastProfile) {
      _lastProfile = key;
      _landingProfile = key;
      if (_showingRecents) setState(() => _showingRecents = false);
      // Another person: the wallpaper open again, no favourite's row until they move along the dock
      _resetFollow();
      // Continue Watching is this profile's from now on, not the last one's
      context.read<WatchNextService?>()?.profileChanged(key);
      // Another profile, another person: their search isn't this one's
      if (_homeSearch?.active ?? false) _endSearch(focusDock: false);
    }
    // The welcome card held focus and went without a new profile landing (a switch Google TV cancelled, or one to
    // the profile already on): the selection goes back to the dock, not wherever Flutter would put it (the top bar)
    final cardUp = profiles.incomingName != null || profiles.transition != null;
    final cardWent = _cardWasUp && !cardUp;
    _cardWasUp = cardUp;
    if (cardWent && _landingProfile == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _landOnHome());
      WidgetsBinding.instance.ensureVisualUpdate();
    }
    // Once, when the welcome card is gone and the profile's layout (its own dock) is in; the card holds focus till then.
    final landing = _landingProfile;
    if (landing == null || profiles.transition != null || !profiles.layoutReadyFor(landing)) return;
    _landingProfile = null;
    _landedAt = DateTime.now();
    WidgetsBinding.instance.addPostFrameCallback((_) => _landOnHome());
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _landOnHome() {
    // Not while another page is open over the home (search, settings): it keeps its focus
    if (!mounted || _searchTyping || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    _resetFollow();
    (_firstFocusable(_dockFocusNode) ?? _topLeftFocusable(_appsGridFocusNode) ?? _topLeftFocusable(_belowDockFocusNode))
        ?.requestFocus();
  }

  /// The card at the top left of [parent] on screen: the first app of the top row. Focus order isn't screen order (a
  /// row's cards are built as it lays out, after an empty section's card below it), and an empty section's "This
  /// category is empty" card only counts when there's nothing else.
  static FocusNode? _topLeftFocusable(FocusNode parent) {
    FocusNode? best;
    bool bestEmpty = true;
    for (final node in parent.descendants) {
      if (!node.canRequestFocus || node.skipTraversal || node.context == null) continue;
      final bool empty = node.context!.findAncestorWidgetOfExactType<EmptyCategoryCard>() != null;
      if (best == null || (bestEmpty && !empty) || (empty == bestEmpty && _isBefore(node.rect, best.rect))) {
        best = node;
        bestEmpty = empty;
      }
    }
    return best;
  }

  /// Reading order: [a] is on a row above [b], or on the same row (centres level: a selected card is zoomed) and left.
  static bool _isBefore(Rect a, Rect b) {
    final double rowTolerance = math.min(a.height, b.height) / 2;
    if ((a.center.dy - b.center.dy).abs() > rowTolerance) return a.center.dy < b.center.dy;
    return a.left < b.left;
  }

  /// Notes the layout the home is built with; see [_relandOnHome].
  void _layoutBuilt(_HomeLayout layout) {
    final previous = _layout;
    _layout = layout;
    if (previous == null || previous == layout) return;
    // A profile switch lands on its own (_onProfileChanged), after its welcome card
    if (_landingProfile != null || _profileService?.transition != null) return;
    _relandOnHome = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _relandIfOnTop());
  }

  /// Lands on the home after a layout change, once the home is on top again (a panel over it has closed).
  void _relandIfOnTop() {
    if (!mounted || !_relandOnHome || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    _relandOnHome = false;
    if (_showingRecents) setState(() => _showingRecents = false);
    _focusHome();
  }

  /// Opens the search box over the home: the keyboard, or listening right away for [mode] "voice" (the remote's
  /// voice search). It starts from the current search, to edit it.
  void _openProfilePins(String packageName) {
    if (!mounted) return;
    // Whatever was open (Settings included) closes first, so the panel opens on the app's page
    Navigator.of(context).popUntil((route) => route.isFirst);
    showDialog(context: context, barrierColor: Colors.transparent, builder: (_) => SettingsPanel(openProfilePinsFor: packageName));
  }

  /// One of the Hearth integration's notice buttons was pressed: the Parent PIN pad for it, over the home.
  void _openNoticePress(Map<dynamic, dynamic> map) {
    if (isUnpairAsk(map)) {
      if (mounted) answerUnpairAsk(context, context.read<FLauncherChannel>());
      return;
    }
    final press = NoticePress.from(map);
    if (!mounted || press == null) return;
    answerNotice(context, context.read<FLauncherChannel>(), press);
  }

  /// The Home Assistant panel along the right edge: Hearth's own, drawn from the profile's dashboard (or Home
  /// Assistant's web page, if the profile chose that).
  void _openHaPanel() {
    final channel = context.read<FLauncherChannel>();
    final settings = context.read<SettingsService>();
    // Never in a kids profile, whatever opened it (the edges don't offer it there; see haPanelAllowed)
    if (isKidsProfileOn(context)) {
      final l = AppLocalizations.of(context);
      if (l != null) ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(l.haPanelKidsAskAdult)));
      return;
    }
    if (settings.haPanelFullDashboard) {
      channel.openHaPanel();
      return;
    }
    final service = _haPanel ??= HaPanelService(
      connection: channel.getHaConnection,
      // The profile's own dashboard, else the TV's
      dashboard: () async {
        final own = settings.haPanelDashboard.trim();
        if (own.isNotEmpty) return own;
        final dashboard = (await channel.getHaPanelConfig())["dashboard"];
        return dashboard is String && dashboard.isNotEmpty ? dashboard : "lovelace";
      },
      language: () => mounted ? Localizations.localeOf(context).languageCode : "en",
    );
    final route = HaPanel.open(context, service);
    _haPanelRoute = route;
    route.popped.whenComplete(() {
      if (_haPanelRoute == route) _haPanelRoute = null;
    });
  }

  /// Closes the Home Assistant panel if it's open: Hearth's own, and Home Assistant's web page.
  void _closeHaPanel() {
    final route = _haPanelRoute;
    _haPanelRoute = null;
    if (route != null && route.isActive) route.navigator?.removeRoute(route);
    context.read<FLauncherChannel>().closeHaPanel().catchError((Object e) => noteFailure('flauncher', e));
  }

  void _openSearch(String mode) {
    if (!mounted) return;
    setState(() {
      _searchTyping = true;
      _searchVoice = mode == "voice";
    });
  }

  void _submitSearch(String text) {
    setState(() {
      _searchTyping = false;
      // The row shows right away (its "Searching…" heading and placeholder cards) where there's a row to show
      if (_showingSearch || _firstFocusable(_dockFocusNode) != null) {
        _showingSearch = true;
        _showingRecents = false;
      }
    });
    _awaitingResults = true;
    // Focus waits on the search button until the results are in, then moves to them (_onSearchChanged)
    _appBarKey.currentState?.focusSearch();
    _homeSearch?.search(text);
  }

  /// The Home button, pressed while Hearth is up: Settings, a panel, a dialog or the search box over the home close,
  /// a search ends, and the home goes back to its start: the dock (Continue Watching put away), or the first app at
  /// the top of the page without one.
  bool _timeUpShowing = false;

  /// The time's up card over the home, once at a time (an app held again while it's up changes nothing).
  Future<void> _showTimeUp(String? group) async {
    if (!mounted || _timeUpShowing) return;
    _timeUpShowing = true;
    try {
      await showTimeUpDialog(context, context.read<FLauncherChannel>(), group);
    } finally {
      _timeUpShowing = false;
    }
  }

  void _onHomePressed() {
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
    if (_searchTyping) setState(() => _searchTyping = false);
    if (_homeSearch?.active ?? false) _endSearch(focusDock: false);
    if (_showingRecents) setState(() => _showingRecents = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focusHome();
      if (_scrollController.hasClients) {
        _scrollController.animateTo(0, duration: const Duration(milliseconds: 150), curve: Curves.easeInOut);
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _cancelSearchEntry() {
    setState(() => _searchTyping = false);
    _appBarKey.currentState?.focusSearch();
    // A search that finished while the box was open shows now
    _onSearchChanged();
  }

  void _onSearchChanged() {
    final search = _homeSearch;
    if (!mounted || search == null || !_awaitingResults || search.loading || !search.active) return;
    // The box is open again for a new search: the old one's results mustn't take focus (or the keys) from it
    if (_searchTyping) return;
    _awaitingResults = false;
    // No dock on this layout: no row to show them in, so the grid. (While the row or Continue Watching shows, the
    // dock is out of the focus tree, so it only counts when neither is up.)
    if (!_showingSearch && !_showingRecents && _firstFocusable(_dockFocusNode) == null) {
      SearchGridPage.open(context).then((openedTitle) {
        if (!mounted) return;
        // Back from the results ends the search, as it does on the row; either way the selection goes back to the
        // home, not to the search button it left from
        if (openedTitle == true) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _landOnHome());
        } else {
          _endSearch();
        }
      });
      return;
    }
    _setShowingSearch(true);
  }

  /// Results in the dock's spot (true), or the dock back (false); focus goes with them.
  void _setShowingSearch(bool show) {
    setState(() {
      _showingSearch = show;
      if (show) _showingRecents = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _searchTyping) return;
      if (show) {
        (_firstFocusable(_searchRowFocusNode) ?? _firstFocusable(_dockFocusNode))?.requestFocus();
      } else {
        _focusDock();
      }
    });
  }

  /// Android's Back while searching: closes the search box, else ends the search. False when there's no search.
  bool _searchBack() {
    if (_searchTyping) {
      _cancelSearchEntry();
      return true;
    }
    if (_homeSearch?.active ?? false) {
      _endSearch();
      return true;
    }
    return false;
  }

  /// Back from the results: the search ends and the home is as it was.
  void _endSearch({bool focusDock = true}) {
    _awaitingResults = false;
    _homeSearch?.clear();
    setState(() => _showingSearch = false);
    if (focusDock) WidgetsBinding.instance.addPostFrameCallback((_) => _focusHome());
  }

  /// The home's start: the dock where it was last, or the first app at the top without one.
  void _focusHome() {
    // Not while the search box is open: it keeps the selection
    if (!mounted || _searchTyping) return;
    if (_firstFocusable(_dockFocusNode) != null) {
      _focusDock();
    } else {
      _landOnHome();
    }
  }

  /// Keys on the results row besides Back and Up: Down brings the dock back (the search stays, a press of Up away).
  KeyEventResult _searchRowKey(FocusNode node, KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.arrowDown || event is KeyUpEvent) return KeyEventResult.ignored;
    if (event is KeyDownEvent) _setShowingSearch(false);
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onFocusMoved);
    _haPanel?.dispose();
    _profileService?.removeListener(_onProfileChanged);
    _appsService?.removeListener(_onAppsChanged);
    _homeSearch?.removeListener(_onSearchChanged);
    if (_homeSearch?.backHandler == _searchBack) _homeSearch?.backHandler = null;
    _detailsScrimVisible.dispose();
    _searchRowFocusNode.dispose();
    _appsGridFocusNode.dispose();
    _firstScreenFocusNode.dispose();
    _belowDockFocusNode.dispose();
    _dockFocusNode.dispose();
    _followTimer?.cancel();
    _followRowFocusNode.dispose();
    _recentsFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onFocusMoved() {
    if (_dockFocusNode.hasFocus) {
      _lastDockFocus = FocusManager.instance.primaryFocus;
    }
    _followDockFocus();
    _noticeSelectionGone();
    _followTopBarFocus();
    _followBelowDockFocus();
    _keepFirstScreenAtTop();
  }

  /// The dock's selection moved: once armed, the row follows the favourite after [_followDelay]. Focus leaving both
  /// the dock and the row puts the row away.
  void _followDockFocus() {
    if (_dockFocusNode.hasFocus) {
      final String? package =
          FocusManager.instance.primaryFocus?.context?.findAncestorWidgetOfExactType<AppCard>()?.application.packageName;
      if (package == _focusedFavourite) return;
      _focusedFavourite = package;
      _followTimer?.cancel();
      if (!_followArmed) return;
      _followTimer = Timer(_followDelay, () {
        if (mounted && _followPackage != _focusedFavourite) setState(() => _followPackage = _focusedFavourite);
      });
    } else if (!_followRowFocusNode.hasFocus) {
      _followTimer?.cancel();
      _focusedFavourite = null;
      if (_followPackage != null || _inFollowRow) {
        setState(() {
          _followPackage = null;
          _inFollowRow = false;
        });
      }
    }
  }

  /// Back to the open wallpaper: nothing follows until the next Left or Right on the dock.
  void _resetFollow() {
    _followTimer?.cancel();
    _followArmed = false;
    _focusedFavourite = null;
    if (_followPackage != null || _inFollowRow) {
      setState(() {
        _followPackage = null;
        _inFollowRow = false;
      });
    }
  }

  /// Up from the dock into the favourite's row (its first card); false when it has nothing to go into.
  bool _enterFollowRow() {
    if (_followPackage == null || !_followAvailable || _followPackage != _focusedFavourite) return false;
    setState(() => _inFollowRow = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = _firstFocusable(_followRowFocusNode);
      if (target == null) {
        setState(() => _inFollowRow = false);
        _focusDock();
        return;
      }
      target.requestFocus();
    });
    return true;
  }

  /// Down from the favourite's row: back to the favourite it belongs to.
  void _leaveFollowRow() {
    setState(() => _inFollowRow = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusDock();
    });
  }

  /// Keys in the favourite's row: Down goes back to the dock's favourite; anything else is the cards'.
  KeyEventResult _followRowKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || event.logicalKey != LogicalKeyboardKey.arrowDown) return KeyEventResult.ignored;
    if (event is KeyDownEvent) _leaveFollowRow();
    return KeyEventResult.handled;
  }

  /// Keys on the dock: Left and Right arm the favourite's row; Up goes into it when it has titles, else to the
  /// search's results or Continue Watching as before.
  KeyEventResult _dockKey(FocusNode node, KeyEvent event, {required bool searchActive, required bool recents}) {
    final key = event.logicalKey;
    if (event is KeyDownEvent && (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.arrowRight)) {
      if (!_followArmed) {
        _followArmed = true;
        // The favourite focused before this key counts too: the row follows it once the selection rests
        _focusedFavourite = null;
      }
      return KeyEventResult.ignored;
    }
    // Down: the shelf's first tile (all apps unless the profile moved it), never whatever is nearest on screen
    if (key == LogicalKeyboardKey.arrowDown) {
      final first = _shelfKey.currentState?.firstTile;
      if (first == null || first.context == null) return KeyEventResult.ignored;
      if (event is KeyDownEvent) first.requestFocus();
      return KeyEventResult.handled;
    }
    if (key != LogicalKeyboardKey.arrowUp) return KeyEventResult.ignored;
    if (searchActive) return _searchUpFromDock(node, event);
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (_followPackage != null && _followAvailable && _followPackage == _focusedFavourite) {
      if (event is KeyDownEvent) _enterFollowRow();
      return KeyEventResult.handled;
    }
    return recents ? _recentsUpFromDock(node, event) : KeyEventResult.ignored;
  }

  /// What had the selection on the home last (Settings or a panel over it leave it as it was), and whether it was one
  /// of the home's apps or programs rather than the top bar.
  FocusNode? _lastHomeFocus;
  bool _lastHomeFocusOnApps = false;

  /// The app that had the selection went (removed from Favorites or a section, hidden, uninstalled): Flutter would
  /// hand it to whatever had it before, anywhere on the home or the top bar. It lands on the home's start instead:
  /// the dock, or the first app at the top without one (once nothing is open over the home).
  void _noticeSelectionGone() {
    final FocusNode? focus = FocusManager.instance.primaryFocus;
    final FocusNode? previous = _lastHomeFocus;
    final bool gone = previous != null && previous != focus && _lastHomeFocusOnApps && !(previous.context?.mounted ?? false);
    final focusContext = focus?.context;
    if (focus != null && focusContext != null && focusContext.mounted &&
        focusContext.findAncestorStateOfType<_FLauncherState>() == this) {
      _lastHomeFocus = focus;
      _lastHomeFocusOnApps = focus.ancestors
          .any((n) => n == _appsGridFocusNode || n == _firstScreenFocusNode || n == _belowDockFocusNode);
    } else if (gone) {
      _lastHomeFocus = null;
    }
    // Not while a profile's welcome card has the selection: the profile lands on its own
    final profiles = _profileService;
    if (!gone || _landingProfile != null || profiles?.transition != null || profiles?.incomingName != null) return;
    _relandOnHome = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _relandIfOnTop());
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// With the top bar focused, the first screen is just the wallpaper: dock and Continue Watching slide away and
  /// come back when focus comes down again. Focus leaving the home screen (Settings, a dialog, the Home Assistant
  /// panel) leaves it as it was.
  void _followTopBarFocus() {
    final focusContext = FocusManager.instance.primaryFocus?.context;
    final bool inHome = focusContext != null &&
        focusContext.mounted &&
        focusContext.findAncestorStateOfType<_FLauncherState>() == this;
    final bool inTopBar = inHome && focusContext.findAncestorWidgetOfExactType<FocusAwareAppBar>() != null;
    if (inHome && inTopBar != _topBarFocused) {
      setState(() {
        _topBarFocused = inTopBar;
        if (inTopBar) _showingRecents = false;
      });
      // The page goes back to the top with it: scrolled, the dock would slide away over the apps below the first
      // screen instead of off the bottom
      if (inTopBar && _firstScreenFocusNode.context != null && _scrollController.hasClients) {
        _scrollController.animateTo(0, duration: const Duration(milliseconds: 150), curve: Curves.easeInOut);
      }
    }
  }

  /// The wallpaper blurs while focus is below the dock. Focus moving into a settings panel or the app bar leaves
  /// the blur as it was, unless the dock layout itself has gone (dock switched off, or Favorites emptied).
  void _followBelowDockFocus() {
    final bool dockLayoutGone = _belowDockFocusNode.context == null;
    if (_belowDockFocusNode.hasFocus != _browsingBelowDock &&
        (_belowDockFocusNode.hasFocus || _firstScreenFocusNode.hasFocus || dockLayoutGone)) {
      setState(() => _browsingBelowDock = _belowDockFocusNode.hasFocus);
    }
  }

  /// Cards centre themselves vertically when focused, which would scroll the dock layout's
  /// first screen partway off the top. While focus is on that screen, keep the page at the top.
  void _keepFirstScreenAtTop() {
    if (!_firstScreenFocusNode.hasFocus) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Unconditional: the card's own scroll animation has only just started, and this replaces it.
      if (mounted && _firstScreenFocusNode.hasFocus && _scrollController.hasClients) {
        _scrollController.animateTo(0, duration: const Duration(milliseconds: 150), curve: Curves.easeInOut);
      }
    });
  }

  void _setShowingRecents(bool show) {
    if (show == _showingRecents) return;
    setState(() => _showingRecents = show);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      FocusNode? target;
      if (show) {
        target = _firstFocusable(_recentsFocusNode);
        if (target == null) {
          // The row emptied in the meantime: the dock instead.
          setState(() => _showingRecents = false);
          _focusDock();
          return;
        }
        target.requestFocus();
      } else {
        _focusDock();
      }
    });
  }

  /// Down from the top bar lands on Continue Watching when it has something, else on the dock where it was last.
  /// The dock is slid away (not unfocusable) while the top bar has focus, so plain Down would pick whatever is
  /// nearest on screen: the grid below, scrolling the page down. True when it handled the key.
  bool _leaveTopBar() {
    if (_firstFocusable(_dockFocusNode) == null) return false; // no dock: normal navigation
    if (_homeSearch?.active ?? false) {
      _setShowingSearch(true);
    } else if (_recentsAvailable) {
      _setShowingRecents(true);
    } else {
      _focusDock();
    }
    return true;
  }

  /// Continue Watching's selected program is going with nothing to take its place (see LeaveContinueWatchingIntent):
  /// the dock comes back and takes the selection, and the page goes back to the top with it. Without a dock the row is
  /// one of the sections and the card keeps the selection in it (false).
  bool _leaveRecents() {
    if (_dockFocusNode.context == null) return false;
    if (_inFollowRow) {
      _leaveFollowRow();
      return true;
    }
    if (_showingRecents) {
      _setShowingRecents(false);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusDock();
      });
    }
    return true;
  }

  void _focusDock() {
    final last = _lastDockFocus;
    final target = last != null && last.context != null && _dockFocusNode.descendants.contains(last)
        ? last
        : _firstFocusable(_dockFocusNode);
    target?.requestFocus();
  }

  KeyEventResult _searchUpFromDock(FocusNode node, KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.arrowUp || event is KeyUpEvent) return KeyEventResult.ignored;
    if (event is KeyDownEvent) _setShowingSearch(true);
    return KeyEventResult.handled;
  }

  static FocusNode? _firstFocusable(FocusNode parent) =>
      parent.descendants.firstWhereOrNull((n) => n.canRequestFocus && !n.skipTraversal && n.context != null);

  /// Up from the dock swaps in Continue Watching; any other key is left for normal navigation.
  KeyEventResult _recentsUpFromDock(FocusNode node, KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.arrowUp || event is KeyUpEvent) return KeyEventResult.ignored;
    if (event is KeyDownEvent) _setShowingRecents(true);
    return KeyEventResult.handled;
  }

  /// From Continue Watching: Down swaps the dock back in; Up goes to the top bar and puts the dock back in place
  /// behind it, so Continue Watching only shows while it's being browsed.
  KeyEventResult _recentsKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      if (event is KeyDownEvent) _setShowingRecents(false);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      if (event is KeyDownEvent) {
        _appBarKey.currentState?.focusTopBar();
        setState(() => _showingRecents = false);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => Actions(
        actions: <Type, Action<Intent>>{
          MoveFocusToTopBarIntent: CallbackAction<MoveFocusToTopBarIntent>(
            onInvoke: (_) {
              _appBarKey.currentState?.focusTopBar();
              // Continue Watching only shows while it's being browsed; the dock comes back behind the top bar.
              if (_showingRecents) setState(() => _showingRecents = false);
              if (_inFollowRow) setState(() => _inFollowRow = false);
              return null;
            },
          ),
          StartSearchIntent: CallbackAction<StartSearchIntent>(onInvoke: (_) => _openSearch("text")),
          OpenSettingsIntent: CallbackAction<OpenSettingsIntent>(
            onInvoke: (_) => _appBarKey.currentState?.openSettings(),
          ),
          LeaveTopBarIntent: CallbackAction<LeaveTopBarIntent>(onInvoke: (_) => _leaveTopBar()),
          LeaveContinueWatchingIntent:
              CallbackAction<LeaveContinueWatchingIntent>(onInvoke: (_) => _leaveRecents()),
          OpenHaPanelIntent: CallbackAction<OpenHaPanelIntent>(
            onInvoke: (_) => _openHaPanel(),
          ),
        },
        child: FocusTraversalGroup(
            policy: RowByRowTraversalPolicy(),
            child: Stack(children: [
              RepaintBoundary(
                child: Consumer<WallpaperService>(
                    builder: (_, wallpaperService, _) => _wallpaper(context, wallpaperService)),
              ),
              // Below the dock, the wallpaper blurs so the rows of apps stand out.
              Selector2<SettingsService, WallpaperService, bool>(
                selector: (_, settings, wallpaper) =>
                    settings.blurWallpaperBelowDock && wallpaper.focusedAppColor == null,
                builder: (_, blurEnabled, _) => Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      key: const Key("below_dock_blur"),
                      opacity: blurEnabled && _browsingBelowDock ? 1 : 0,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      child: const FrostedGlass(sigma: 10, child: SizedBox.expand()),
                    ),
                  ),
                ),
              ),
              // Behind Continue Watching's or the search's title and details, edge to edge
              Positioned.fill(
                child: ValueListenableBuilder<bool>(
                  valueListenable: _detailsScrimVisible,
                  builder: (_, visible, _) => DetailsScrim(visible: visible),
                ),
              ),
              Consumer<LauncherState>(
                  builder: (_, state, child) => Visibility(
                      visible: state.launcherVisible,
                      replacement: const Center(child: AlternativeLauncherView()),
                      child: child!),
                  child: Scaffold(
                      backgroundColor: Colors.transparent,
                      appBar: FocusAwareAppBar(key: _appBarKey),
                      body: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                          child: Consumer<AppsService>(
                              builder: (context, appsService, _) => _homeBody(context, appsService))))),
              // Typing or saying a search, over the home
              if (_searchTyping)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.55),
                    child: SearchEntry(
                      key: ValueKey(_searchVoice),
                      initialText: _homeSearch?.query ?? "",
                      voice: _searchVoice,
                      onSubmit: _submitSearch,
                      onCancel: _cancelSearchEntry,
                    ),
                  ),
                ),
              // A profile switch: the welcome card until this profile's home is complete
              Positioned.fill(child: ProfileTransitionOverlay(channel: context.read<FLauncherChannel>())),
              // Hears the home coming back on top (a panel over it closing), for _relandOnHome
              Builder(builder: (context) {
                if ((ModalRoute.isCurrentOf(context) ?? true) && _relandOnHome) {
                  WidgetsBinding.instance.addPostFrameCallback((_) => _relandIfOnTop());
                }
                return const SizedBox.shrink();
              }),
            ])),
      );

  /// The scrolling home, once the apps and the profile are in.
  Widget _homeBody(BuildContext context, AppsService appsService) {
    // Starting up: placeholders until both the apps and the profile (its layout) are in,
    // so the home doesn't reshuffle in front of anyone
    final bool profileSettled = context.select<ProfileService?, bool>((p) => p?.settledOnce ?? true);
    if (!appsService.initialized || !profileSettled) {
      return _emptyState(context);
    }
    return Selector3<SettingsService, WatchNextService, AppsService, ({bool continueWatching, int order, bool dock})>(
      selector: (_, settings, watchNext, apps) => (
        // The row's own list, so the home never keeps a spot (or Up) for a row with nothing in it
        continueWatching: settings.showContinueWatching &&
            watchNext.hasPermission &&
            watchNext.visiblePrograms(settings, apps).isNotEmpty,
        order: settings.continueWatchingOrder,
        dock: settings.dockEnabled,
      ),
      builder: (context, home, _) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          controller: _scrollController,
          physics: const ClampingScrollPhysics(),
          child: _home(appsService.launcherSections,
              viewportHeight: constraints.maxHeight,
              dockEnabled: home.dock,
              continueWatchingActive: home.continueWatching,
              continueWatchingOrder: home.order),
        ),
      ),
    );
  }

  /// With the dock on and something in Favorites, the first screen shows the wallpaper with
  /// Continue Watching and the Favorites dock along the bottom; the other sections follow below.
  /// Otherwise it's the classic list of sections.
  /// Shows or hides the details fade once this frame is built (it sits outside the home's own build).
  void _showDetailsScrim(bool visible) {
    if (_detailsScrimVisible.value == visible) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _detailsScrimVisible.value = visible;
    });
  }

  Widget _home(
    List<LauncherSection> sections, {
    required double viewportHeight,
    required bool dockEnabled,
    required bool continueWatchingActive,
    required int continueWatchingOrder,
  }) {
    final Category? favorites = dockEnabled
        ? sections
            .whereType<Category>()
            .firstWhereOrNull((c) => c.name == AppsService.favoritesName && c.applications.isNotEmpty)
        : null;
    _layoutBuilt(favorites != null
        ? _HomeLayout.dock
        : (dockEnabled ? _HomeLayout.grid : _HomeLayout.sections));
    if (favorites == null) _showDetailsScrim(false);
    if (favorites == null && !dockEnabled) {
      // Marked like the grid below, so a profile landing or Home finds the top row
      return Focus(
        focusNode: _appsGridFocusNode,
        child: _sections(sections,
            continueWatchingActive: continueWatchingActive, continueWatchingOrder: continueWatchingOrder),
      );
    }
    if (favorites == null) {
      // No dock (nothing in Favorites this profile can open): one untitled grid of the apps it can open, never the
      // TV Apps / Non-TV Apps / Favorites split, or a friendly card when there's nothing at all.
      final usable = sections
          .where((s) => !(s is Category && (s.applications.isEmpty || s.name == AppsService.favoritesName)))
          .toList();
      if (usable.isEmpty && !continueWatchingActive) return _nothingToWatch(viewportHeight);
      return Focus(
        focusNode: _appsGridFocusNode,
        child: _sections(usable,
            continueWatchingActive: continueWatchingActive,
            continueWatchingOrder: continueWatchingOrder,
            showTitles: false,
            allGrids: true),
      );
    }

    // Empty sections (often "Non-TV Apps") are left out below the dock; they'd only say "This category is empty".
    // With a single section left, its heading is dropped too. Everything below the dock wraps as a grid,
    // so a "row" section doesn't become one long sideways-scrolling strip.
    final search = context.watch<HomeSearch?>();
    final bool showSearch = (search?.active ?? false) && _showingSearch;
    final bool showRecents = continueWatchingActive && _showingRecents && !showSearch;
    // The weather forecast, while the top bar's weather has focus: over whatever the spot showed
    final bool showForecast = context.watch<HomeForecast?>()?.showing ?? false;
    // Today's events, while the top bar's date and time have focus (with the profile's calendars on the TV)
    final bool showAgenda = (context.watch<HomeAgenda?>()?.showing ?? false) && !showForecast;
    // The TV's data app by app, while the top bar's data usage has focus
    final bool showDataUsage = (context.watch<HomeDataUsage?>()?.showing ?? false) && !showForecast && !showAgenda;
    final bool showOverlay = showForecast || showAgenda || showDataUsage;
    _showDetailsScrim(showRecents || showSearch || showOverlay);
    _recentsAvailable = continueWatchingActive;
    final String? followPackage = showSearch || showOverlay ? null : _followPackage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          constraints: BoxConstraints(minHeight: viewportHeight),
          width: double.infinity,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Focus(
            focusNode: _firstScreenFocusNode,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                if (continueWatchingActive)
                  ExcludeFocus(
                    excluding: !showRecents,
                    child: Focus(
                      focusNode: _recentsFocusNode,
                      onKeyEvent: _recentsKey,
                      child: _swapAnimation(
                        visible: showRecents && !showOverlay,
                        hiddenOffset: const Offset(0, 0.25),
                        child: const Padding(
                          padding: EdgeInsets.only(bottom: 24),
                          child: ContinueWatchingRow(key: Key("home_recents"), isFirstSection: true),
                        ),
                      ),
                    ),
                  ),
                // A search's results, in Continue Watching's place (they stay up while the top bar has focus)
                if (search?.active ?? false)
                  ExcludeFocus(
                    excluding: !showSearch,
                    child: Focus(
                      focusNode: _searchRowFocusNode,
                      onKeyEvent: _searchRowKey,
                      child: _swapAnimation(
                        visible: showSearch && !showOverlay,
                        hiddenOffset: const Offset(0, 0.25),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: SearchResultsRow(
                            onUp: () => _appBarKey.currentState?.focusSearch(),
                          ),
                        ),
                      ),
                    ),
                  ),
                // The forecast (nothing in it takes focus: the weather keeps it)
                ExcludeFocus(
                  child: _swapAnimation(
                    visible: showForecast,
                    hiddenOffset: const Offset(0, 0.25),
                    child: const Padding(
                      padding: EdgeInsets.only(bottom: 32),
                      child: WeatherForecastRow(key: Key("home_forecast")),
                    ),
                  ),
                ),
                // What's left of today on the calendars (nothing in it takes focus: the date and time keep it)
                ExcludeFocus(
                  child: _swapAnimation(
                    visible: showAgenda,
                    hiddenOffset: const Offset(0, 0.25),
                    child: const Padding(
                      padding: EdgeInsets.only(bottom: 32),
                      child: CalendarTodayRow(key: Key("home_agenda")),
                    ),
                  ),
                ),
                // The TV's data app by app (nothing in it takes focus: the data usage keeps it)
                ExcludeFocus(
                  child: _swapAnimation(
                    visible: showDataUsage,
                    hiddenOffset: const Offset(0, 0.25),
                    child: const Padding(
                      padding: EdgeInsets.only(bottom: 32),
                      child: DataUsageRow(key: Key("home_data_usage")),
                    ),
                  ),
                ),
                ExcludeFocus(
                  excluding: showRecents || showSearch,
                  child: _swapAnimation(
                    visible: !showRecents && !showSearch && !_topBarFocused,
                    // Slide fully off-screen without fading: a fade would freeze the frosted backdrop's
                    // off-screen sample.
                    hiddenOffset: const Offset(0, 1.6),
                    fade: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // The focused favourite's own titles, just above the dock
                        ExcludeFocus(
                          excluding: !_inFollowRow,
                          child: Focus(
                            focusNode: _followRowFocusNode,
                            onKeyEvent: _followRowKey,
                            child: Builder(builder: (context) {
                              final watchNext = context.watch<WatchNextService>();
                              final settings = context.watch<SettingsService>();
                              _followAvailable = followPackage != null &&
                                  settings.showContinueWatching &&
                                  watchNext.hasPermission &&
                                  ContinueWatchingRow.forApp(
                                          watchNext.visiblePrograms(settings, context.watch<AppsService>()),
                                          followPackage)
                                      .isNotEmpty;
                              // A kid's held favourite: its row shows dimmed, as the app's card does
                              final bool held = followPackage != null &&
                                  context.select<HeldApps?, bool>((h) => h?.holdOf(followPackage) != null);
                              return AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                child: _followAvailable
                                    ? Opacity(
                                        key: ValueKey("follow_$followPackage"),
                                        opacity: held ? 0.45 : 1,
                                        child: ContinueWatchingRow(
                                            key: const Key("home_app_recents"), packageName: followPackage),
                                      )
                                    : const SizedBox(key: ValueKey("follow_none"), width: double.infinity),
                              );
                            }),
                          ),
                        ),
                        Focus(
                          focusNode: _dockFocusNode,
                          // Up from the dock: the favourite's row, the search's results, else Continue Watching
                          onKeyEvent: (node, event) => _dockKey(node, event,
                              searchActive: search?.active ?? false, recents: continueWatchingActive),
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 24),
                            child: HomeDock(
                              key: Key(favorites.id.toString()),
                              category: favorites,
                              // (A favourite's row needs titles, so Continue Watching is active whenever it is)
                              isFirstSection: !continueWatchingActive,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
            ],
          ),
        ),
        // The shelf: Glint tiles, all apps first by default (its tile opens every app on a page of its own)
        Focus(
          focusNode: _belowDockFocusNode,
          child: HomeShelf(
            key: _shelfKey,
            channel: context.read<FLauncherChannel?>(),
            onUpFromTop: () {
              _focusDock();
              _scrollController.animateTo(0, duration: const Duration(milliseconds: 150), curve: Curves.easeInOut);
            },
          ),
        ),
      ],
    );
  }

  /// Shown when the profile can open nothing at all (a kids profile at bedtime, or before apps are approved). With
  /// Home Assistant it says why (a pause, a bedtime, time up) and until when, and lets a kid ask for more time.
  Widget _nothingToWatch(double viewportHeight) => Container(
        key: const Key("nothing_to_watch"),
        height: viewportHeight,
        alignment: Alignment.center,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 28),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(20),
          ),
          child: TimeUpCard(
            channel: context.read<FLauncherChannel>(),
            fallback: AppLocalizations.of(context)!.homeNothingToWatch,
            // Nothing else on the home takes the selection
            autofocus: true,
          ),
        ),
      );

  Widget _swapAnimation(
          {required bool visible, required Offset hiddenOffset, required Widget child, bool fade = true}) =>
      AnimatedSlide(
        offset: visible ? Offset.zero : hiddenOffset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        child: fade
            ? AnimatedOpacity(
                opacity: visible ? 1 : 0,
                duration: const Duration(milliseconds: 250),
                child: child,
              )
            : child,
      );

  Widget _sections(
    List<LauncherSection> sections, {
    bool continueWatchingActive = false,
    int continueWatchingOrder = 0,
    bool firstCategoryAlreadyFound = false,
    bool showTitles = true,
    bool allGrids = false,
  }) {
    List<Widget> children = [];
    bool firstCategoryFound = firstCategoryAlreadyFound;
    bool cwInserted = false;

    int sectionIdx = 0;
    for (var section in sections) {
      if (continueWatchingActive && !cwInserted && sectionIdx == continueWatchingOrder) {
        final bool isFirstSection = !firstCategoryFound;
        children.add(ContinueWatchingRow(isFirstSection: isFirstSection));
        cwInserted = true;
        firstCategoryFound = true;
      }

      final Key sectionKey = Key(section.id.toString());

      if (section is LauncherSpacer) {
        children.add(SizedBox(key: sectionKey, height: section.height.toDouble()));
        sectionIdx++;
        continue;
      }

      Category category = section as Category;
      Widget categoryWidget;

      bool isFirstSection = !firstCategoryFound;
      if (isFirstSection) firstCategoryFound = true;

      switch (allGrids ? CategoryType.grid : category.type) {
        case CategoryType.row:
          categoryWidget = CategoryRow(
              key: sectionKey,
              category: category,
              isFirstSection: isFirstSection,
              showTitle: showTitles);
          break;
        case CategoryType.grid:
          categoryWidget = AppsGrid(
              key: sectionKey,
              category: category,
              isFirstSection: isFirstSection,
              showTitle: showTitles);
          break;
      }

      children.add(Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: categoryWidget));
      sectionIdx++;
    }

    if (continueWatchingActive && !cwInserted) {
      children.add(ContinueWatchingRow(isFirstSection: !firstCategoryFound));
    }

    return Column(children: children);
  }

  Widget _wallpaper(BuildContext context, WallpaperService wallpaperService) {
    Widget background;
    if (wallpaperService.wallpaper != null) {
      final physicalSize = MediaQuery.sizeOf(context);
      background = Image(
          image: wallpaperService.wallpaper!,
          key: Key("background_${wallpaperService.version}"),
          fit: BoxFit.cover,
          height: physicalSize.height,
          width: physicalSize.width);
    } else {
      background =
          PaintedOnce.gradient(wallpaperService.gradient.gradient, key: const Key("background"));
    }

    final Color? appColor = wallpaperService.focusedAppColor;
    if (appColor != null) {
      background = AnimatedContainer(
        key: const Key("background_app_color"),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [appColor, Color.lerp(appColor, Colors.black, 0.7)!],
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        background,
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: kWallpaperShadeColors,
            ),
          ),
        ),
      ],
    );
  }

  /// Starting up: empty dock-shaped tiles where the dock will appear.
  Widget _emptyState(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 32),
        child: Container(
          key: const Key("home_placeholder"),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white10, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              4,
              (i) => Container(
                width: 160,
                height: 90,
                margin: EdgeInsets.only(left: i == 0 ? 0 : 12),
                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How the home is laid out: Favorites as a dock over the other apps, one grid (dock on but nothing in Favorites),
/// or the plain list of sections (dock off).
enum _HomeLayout { dock, grid, sections }

