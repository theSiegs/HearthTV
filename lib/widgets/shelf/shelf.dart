/*
 * Hearth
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

import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/glint_look.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/models/ha_lock_state.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/profile_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/quiet_failure.dart';
import 'package:flauncher/widgets/app_card_keys.dart';
import 'package:flauncher/widgets/focus_keyboard_listener.dart';
import 'package:flauncher/widgets/home_dock.dart' show GlintGlass;
import 'package:flauncher/widgets/parent_pin_dialog.dart';
import 'package:flauncher/providers/shelf_home.dart';
import 'package:flauncher/widgets/shelf/all_apps_page.dart';
import 'package:flauncher/widgets/shelf/home_tiles.dart';
import 'package:flauncher/widgets/shelf/shelf_stack_page.dart';
import 'package:flauncher/widgets/shelf/shelf_layout.dart';
import 'package:flauncher/widgets/time_left.dart';
import 'package:flauncher/widgets/time_up_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// The shelf below the dock (design v2): Glint tiles on one packed grid, in the profile's `shelf_order`. Today it holds
/// the all-apps tile (first by default; it opens the all-apps page) and, for a kid on a TV paired with Home Assistant,
/// my time. It only reads: the profile ([ProfileService]), Hearth's word on the kid's time (the pill's own source) and
/// the apps. The one thing it writes is `shelf_order`, when a tile is moved.
class HomeShelf extends StatefulWidget {
  final FLauncherChannel? channel;

  /// Up from a tile in the top row: back to the dock, on the favourite it came from.
  final VoidCallback onUpFromTop;

  /// How often Hearth's word is read again anyway (minutes go by without a new one now and then).
  final Duration refreshEvery;

  const HomeShelf({
    super.key,
    required this.channel,
    required this.onUpFromTop,
    this.refreshEvery = const Duration(minutes: 1),
  });

  @override
  State<HomeShelf> createState() => HomeShelfState();
}

class HomeShelfState extends State<HomeShelf> {
  HaLockState _state = HaLockState.none;
  Timer? _timer;
  int _reads = 0;
  ProfileService? _profiles;

  /// One focus node per kind, so a moved tile keeps the selection wherever the packer puts it.
  final Map<String, FocusNode> _nodes = {};

  /// The tile being moved (hold OK), or null.
  ShelfKind? _moving;

  /// Home Assistant's room and house, for the shelf's tiles (null without the channel: Hearth isn't there).
  ShelfHome? _home;

  /// For a kid: whether Hearth maps the profile to a person, and which entities its rule lets the kid act on.
  bool _kidMapped = false;
  Set<String> _kidAllowed = const {};
  String _kidAskedFor = "";
  String? _profileKey;

  /// Java's tier for this profile ("ADULT", "KID", "UNKNOWN"): the Home Assistant tiles are drawn by it, and an unknown
  /// one (not answered yet, mid-switch, a profile that is neither) draws none (design §6).
  String _tier = "UNKNOWN";
  int _tierAsks = 0;

  /// A kid's ask Hearth didn't answer is asked again after these, then every last one (§8: back by itself).
  static const kidRetryDelays = [Duration(seconds: 2), Duration(seconds: 5), Duration(seconds: 15), Duration(seconds: 30)];
  Timer? _kidRetry;
  int _kidFailures = 0;

  /// The cursor (row, column) the arrows keep inside the shelf (design §5).
  int _cursorRow = 0;
  int _cursorColumn = 0;

  @override
  void initState() {
    super.initState();
    FLauncherChannel.haStateVersion.addListener(_load);
    _profiles = context.read<ProfileService?>();
    _profileKey = _profiles?.activeProfileKey;
    _profiles?.addListener(_onProfile);
    _timer = Timer.periodic(widget.refreshEvery, (_) => _load());
    _load();
    _askTier();
    final channel = widget.channel;
    if (channel != null) {
      _home = ShelfHome(connection: channel.getHaConnection, area: channel.shelfArea)..addListener(_onHome);
      // Read once to know which tiles there are; the connection stays only while the shelf is in use
      _home!
        ..attach()
        ..detach();
    }
  }

  @override
  void dispose() {
    FLauncherChannel.haStateVersion.removeListener(_load);
    _profiles?.removeListener(_onProfile);
    _timer?.cancel();
    _kidRetry?.cancel();
    _home?.removeListener(_onHome);
    _home?.dispose();
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _onProfile() {
    // Another person: no tile stays in the middle of a move, and their own word is read
    if (_moving != null) setState(() => _moving = null);
    _load();
    final key = _profiles?.activeProfileKey;
    if (key != _profileKey) {
      // Nothing of the last person's stays: their tiles, their kid answer
      _profileKey = key;
      _kidMapped = false;
      _kidAllowed = const {};
      _kidAskedFor = "";
      _kidRetry?.cancel();
      _kidFailures = 0;
      _tier = "UNKNOWN";
      unawaited(_home?.reset());
      // The new person's tiles read once now, as at start; the connection stays only while the shelf is in use
      _home
        ?..attach()
        ..detach();
      if (mounted) setState(() {});
    }
    _askTier();
  }

  /// Java's tier for the profile now; a later answer for the same profile replaces an earlier one.
  Future<void> _askTier() async {
    final channel = widget.channel;
    if (channel == null) return;
    final key = _profileKey;
    final ask = ++_tierAsks;
    String tier;
    try {
      tier = await channel.shelfTier(key);
    } catch (err) {
      noteFailure('shelf', err);
      tier = "UNKNOWN";
    }
    if (!mounted || ask != _tierAsks || key != _profileKey) return;
    if (tier != _tier) {
      setState(() => _tier = tier);
      _askKid();
    }
    _askPerson();
  }

  int _personAsks = 0;

  /// Whose the person tiles are, and their own lists: asked of Java for this exact profile key. Nothing while the
  /// tier is UNKNOWN; a later answer for the same profile replaces an earlier one.
  Future<void> _askPerson() async {
    final channel = widget.channel;
    final home = _home;
    if (channel == null || home == null) return;
    final key = _profileKey;
    final ask = ++_personAsks;
    if (_tier != "ADULT" && _tier != "KID") {
      home.setPerson(null);
      return;
    }
    String? person;
    ({bool missing, bool answered, List<({String entityId, String name})> lists})? lists;
    try {
      person = await channel.shelfPerson(key);
      if (person != null) lists = await channel.shelfLists(key);
    } catch (err) {
      noteFailure('shelf', err);
      person = null;
    }
    if (!mounted || ask != _personAsks || key != _profileKey) return;
    home.setPerson(person,
        lists: lists?.lists ?? const [],
        listsStatus: lists == null || lists.missing
            ? ShelfListsStatus.missing
            : lists.answered
                ? ShelfListsStatus.ready
                : ShelfListsStatus.unavailable);
  }

  ShelfHomeStatus? _lastStatus;

  void _onHome() {
    if (!mounted) return;
    setState(() {});
    // A new connection: the tier read again too (a switch that settled meanwhile)
    final status = _home?.status;
    // (and the person's lists asked again)
    if (status != _lastStatus && status == ShelfHomeStatus.ready) _askTier();
    _lastStatus = status;
    _askKid();
  }

  /// A kid's shelf asks Hearth's rule about its entities whenever the set changes (and on every new connection).
  Future<void> _askKid() async {
    final home = _home;
    final channel = widget.channel;
    if (home == null || channel == null || _tier != "KID") return;
    if (home.status != ShelfHomeStatus.ready) return;
    final ids = {...home.room, ...home.doors.map((e) => e.entityId)}.toList()..sort();
    final key = _profileKey;
    // A new connection or Hearth's hearth_kid_controls_changed moves kidRules: the last answer is dropped
    final asked = "$key|${home.kidRules}|${ids.join(",")}";
    if (asked == _kidAskedFor) return;
    _kidAskedFor = asked;
    final answer = await channel.shelfKidMay(key, ids);
    if (!mounted || _kidAskedFor != asked) return;
    setState(() {
      _kidMapped = answer.mapped;
      _kidAllowed = answer.allowed;
    });
    _kidRetry?.cancel();
    if (answer.answered) {
      _kidFailures = 0;
      return;
    }
    // Hearth didn't answer: read only for now, asked again by itself
    final delay = kidRetryDelays[_kidFailures.clamp(0, kidRetryDelays.length - 1)];
    _kidFailures++;
    _kidRetry = Timer(delay, () {
      if (!mounted || _kidAskedFor != asked) return;
      _kidAskedFor = "";
      _askKid();
    });
  }

  /// The Home Assistant tiles now, for this profile.
  List<ShelfTileView> _homeTiles(BuildContext context) {
    final home = _home;
    if (home == null || (_tier != "ADULT" && _tier != "KID")) return const [];
    return ShelfHomeTiles.build(AppLocalizations.of(context)!, home,
        kid: _tier == "KID", kidMapped: _kidMapped, kidAllowed: _kidAllowed);
  }

  Future<void> _load() async {
    final channel = widget.channel;
    if (channel == null) return;
    final read = ++_reads;
    try {
      final state = await channel.getHaLockState();
      if (mounted && read == _reads) setState(() => _state = state);
    } catch (err) {
      noteFailure('shelf', err);
    }
  }

  /// The kinds on the shelf now. Until a switch's layout is in, only all apps (nothing of the last person's shows).
  /// My time only for a kid on a TV paired with Home Assistant: the pill's rule.
  List<ShelfKind> _shown({required bool switching, required List<ShelfTileView> homeTiles}) => [
        ShelfKind.allApps,
        if (!switching && _state.paired && _state.kids) ShelfKind.myTime,
        if (!switching) ...homeTiles.map((t) => t.kind),
      ];

  FocusNode _nodeFor(ShelfKind kind) => _nodes[kind.id] ??= FocusNode(debugLabel: "shelf_${kind.id}");

  /// The first tile in the shelf's order: where Down from the dock lands.
  FocusNode? get firstTile {
    final first = _lastPlaces.firstOrNull;
    return first == null ? null : _nodes[first.kind.id];
  }

  List<ShelfPlace> _lastPlaces = const [];

  @override
  Widget build(BuildContext context) {
    final saved = context.select<SettingsService, List<String>>((s) => s.shelfOrder);
    final bool switching = context.select<ProfileService?, bool>((p) => p != null && p.transition != null);
    context.select<ProfileService?, bool>((p) => p?.isKidsProfile ?? false);
    final homeTiles = switching ? const <ShelfTileView>[] : _homeTiles(context);
    final order = ShelfOrder.resolve(saved, _shown(switching: switching, homeTiles: homeTiles));
    final places = ShelfPacker.pack(order);
    _lastPlaces = places;
    final rows = ShelfPacker.rows(places);
    return LayoutBuilder(builder: (context, constraints) {
      // Eight columns of cells with Glint's gap, inside the overscan margins (design §4.2)
      const double margin = 44; // plus the home's own 16
      const double gap = GlintLook.tileGap;
      final double width = constraints.maxWidth - 2 * margin;
      final double cell = ((width - (ShelfPacker.columns - 1) * gap) / ShelfPacker.columns).floorToDouble();
      return Focus(
        canRequestFocus: false,
        skipTraversal: true,
        // In use: connected; out of use, the connection goes after a while
        onFocusChange: (focused) => focused ? _home?.attach() : _home?.detach(),
        child: Padding(
        key: const Key("home_shelf"),
        padding: const EdgeInsets.fromLTRB(margin, 8, margin, 32),
        child: SizedBox(
          height: rows * cell + (rows - 1).clamp(0, 99) * gap,
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final place in places)
                Positioned(
                  key: ValueKey(place.kind.id),
                  left: place.column * (cell + gap),
                  top: place.row * (cell + gap),
                  width: place.kind.width * cell + (place.kind.width - 1) * gap,
                  height: place.kind.height * cell + (place.kind.height - 1) * gap,
                  child: _tile(context, place, order, places,
                      homeTiles.where((t) => t.kind.id == place.kind.id).firstOrNull),
                ),
            ],
          ),
        ),
      ),
      );
    });
  }

  Widget _tile(BuildContext context, ShelfPlace place, List<ShelfKind> order, List<ShelfPlace> places,
      ShelfTileView? view) {
    final l10n = AppLocalizations.of(context)!;
    final kind = place.kind;
    final bool moving = _moving?.id == kind.id;
    KeyEventResult onKey(LogicalKeyboardKey key) {
      if (_moving != null) return _moveKey(key, order);
      final step = switch (key) {
        LogicalKeyboardKey.arrowLeft => ShelfStep.left,
        LogicalKeyboardKey.arrowRight => ShelfStep.right,
        LogicalKeyboardKey.arrowUp => ShelfStep.up,
        LogicalKeyboardKey.arrowDown => ShelfStep.down,
        _ => null,
      };
      if (step != null) {
        // The cursor belongs to this tile unless it's inside it already (a move across a 2×2 keeps its row)
        if (_cursorRow < place.row || _cursorRow >= place.bottom) _cursorRow = place.row;
        if (_cursorColumn < place.column || _cursorColumn >= place.right) _cursorColumn = place.column;
        final next = ShelfNav.move(places, place, step, _cursorRow, _cursorColumn);
        if (next == null) {
          // Up from the top row: the dock. The other edges: stay
          if (step == ShelfStep.up) widget.onUpFromTop();
          return KeyEventResult.handled;
        }
        _cursorRow = next.row;
        _cursorColumn = next.column;
        _nodes[next.to.kind.id]?.requestFocus();
        return KeyEventResult.handled;
      }
      if (AppCardKeys.validationKeys.contains(key)) {
        _open(context, kind, view);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    return FocusKeyboardListener(
      onPressed: onKey,
      onLongPress: (key) {
        if (_moving == null) unawaited(_startMove(context, kind));
        return KeyEventResult.handled;
      },
      builder: (context) => _ShelfTileFrame(
        key: Key("shelf_tile_${kind.id}"),
        focusNode: _nodeFor(kind),
        moving: moving,
        onTap: () => _open(context, kind, view),
        // Each face reads its providers from its own context, while it builds
        builder: (focused) => Builder(
          builder: (context) => view != null
              ? _Face(value: view.faint ? null : view.value, valueSize: kind.height > 1 ? 30 : 24,
                  label: view.label, focused: focused, lit: view.lit, faint: view.faint)
              : switch (kind) {
                  ShelfKind.myTime => _myTimeFace(context, l10n, focused),
                  _ => _allAppsFace(context, l10n, focused),
                },
        ),
      ),
    );
  }

  Widget _allAppsFace(BuildContext context, AppLocalizations l10n, bool focused) {
    final int count = context.select<AppsService, int>(AllAppsPage.countOf);
    return _Face(value: "$count", valueSize: 40, label: l10n.shelfAllApps, focused: focused);
  }

  Widget _myTimeFace(BuildContext context, AppLocalizations l10n, bool focused) {
    final line = pillLine(l10n, _state, (at) => clockTime(context, at));
    if (line == null) {
      // Paired, a kid, and nothing from Hearth to say: greyed, with no value (never an old one)
      return _Face(label: l10n.shelfMyTime, focused: focused, faint: true);
    }
    return _Face(
      icon: line.icon,
      value: line.text,
      valueSize: 26,
      label: l10n.shelfMyTime,
      focused: focused,
      lit: line.icon == Icons.hourglass_bottom,
    );
  }

  Future<void> _open(BuildContext context, ShelfKind kind, [ShelfTileView? view]) async {
    if (_moving != null) return;
    final home = _home;
    if (view != null && home != null) {
      final l10n = AppLocalizations.of(context)!;
      if (view.faint) {
        // Unavailable: one line, nothing else announces it
        ScaffoldMessenger.maybeOf(context)
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.shelfNotAvailableNow(view.label))));
        return;
      }
      home.attach();
      try {
        await ShelfStackPage.open(context,
            view: () =>
                _homeTiles(this.context).where((t) => t.kind.id == kind.id).firstOrNull ??
                ShelfTileView(kind, label: view.label, faint: true),
            changes: home,
            channel: widget.channel);
      } finally {
        home.detach();
      }
      return;
    }
    switch (kind) {
      case ShelfKind.myTime:
        final channel = widget.channel;
        final l10n = AppLocalizations.of(context)!;
        final line = pillLine(l10n, _state, (at) => clockTime(context, at));
        if (line == null) {
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(l10n.shelfMyTimeAway)));
          return;
        }
        final bool held = _state.paused || _state.lockKind != null || (_state.time?.todayLeft ?? 1) <= 0;
        // Held or out of time: the time's up card (with Ask for bonus time); else today's detail, as the pill opens
        if (held && channel != null) {
          await showTimeUpDialog(context, channel, null);
        } else {
          await showTimeDetailDialog(context, _state, appName: (package) {
            for (final app in context.read<AppsService>().applications) {
              if (app.packageName == package) return app.name;
            }
            return null;
          });
        }
      default:
        await AllAppsPage.open(context);
    }
  }

  /// Hold OK: move the tile. In a kids profile only behind the parent PIN, like the app menus.
  Future<void> _startMove(BuildContext context, ShelfKind kind) async {
    if (!await requireParent(context)) return;
    if (!mounted) return;
    setState(() => _moving = kind);
    _nodeFor(kind).requestFocus();
  }

  /// While moving: arrows move the tile one place in the order, OK or Back drops it.
  KeyEventResult _moveKey(LogicalKeyboardKey key, List<ShelfKind> order) {
    final kind = order.firstWhere((k) => k.id == _moving!.id, orElse: () => _moving!);
    final int step = switch (key) {
      LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.arrowUp => -1,
      LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.arrowDown => 1,
      _ => 0,
    };
    if (step != 0) {
      final settings = context.read<SettingsService>();
      settings.setShelfOrder(ShelfOrder.move(settings.shelfOrder, order, kind, step));
      WidgetsBinding.instance.addPostFrameCallback((_) => _nodes[kind.id]?.requestFocus());
      return KeyEventResult.handled;
    }
    if (AppCardKeys.validationKeys.contains(key) || AppCardKeys.cancelKeys.contains(key)) {
      setState(() => _moving = null);
      return KeyEventResult.handled;
    }
    return KeyEventResult.handled;
  }
}

/// A tile's frame: Glint's glass, and on focus a 6 % grow and the accent ring (design §5). Moving, the ring pulses
/// between the accent and white.
class _ShelfTileFrame extends StatefulWidget {
  final FocusNode focusNode;
  final bool moving;
  final VoidCallback onTap;
  final Widget Function(bool focused) builder;

  const _ShelfTileFrame(
      {super.key, required this.focusNode, required this.moving, required this.onTap, required this.builder});

  @override
  State<_ShelfTileFrame> createState() => _ShelfTileFrameState();
}

class _ShelfTileFrameState extends State<_ShelfTileFrame> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(GlintLook.corner);
    return Focus(
      focusNode: widget.focusNode,
      onFocusChange: (focused) {
        setState(() => _focused = focused);
        // The page scrolls so the tile's row is in view (the shelf's first row just under the top bar)
        if (focused) {
          Scrollable.ensureVisible(context,
              alignment: 0.1, duration: const Duration(milliseconds: 200), curve: Curves.easeInOut);
        }
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _focused ? GlintLook.focusScale : 1,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: shape,
              boxShadow: _focused
                  ? [
                      // Outside the tile only: under the see-through glass a glow would tint the whole face
                      BoxShadow(
                          color: GlintLook.accent.withValues(alpha: 0.45),
                          blurRadius: 16,
                          spreadRadius: 1,
                          blurStyle: BlurStyle.outer),
                    ]
                  : null,
            ),
            child: Stack(fit: StackFit.expand, children: [
              GlintGlass(shape: shape),
              widget.builder(_focused),
              if (_focused || widget.moving)
                IgnorePointer(
                  child: DecoratedBox(
                    key: const Key("shelf_focus_ring"),
                    decoration: BoxDecoration(
                      borderRadius: shape,
                      border: Border.all(
                          color: widget.moving ? Colors.white : GlintLook.accent, width: GlintLook.focusRingWidth),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// One item per face: the big value bottom left, the lowercase label under it, the accent only for "on" (a lit strip
/// down the left edge). Faint: unavailable, no value.
class _Face extends StatelessWidget {
  final String? value;
  final double valueSize;
  final IconData? icon;
  final String label;
  final bool focused;
  final bool faint;
  final bool lit;

  const _Face({
    this.value,
    this.valueSize = 32,
    this.icon,
    required this.label,
    required this.focused,
    this.faint = false,
    this.lit = false,
  });

  @override
  Widget build(BuildContext context) {
    final labelStyle = GlintLook.label(focused: focused);
    return Stack(children: [
      if (lit)
        Positioned(
          left: 0,
          top: GlintLook.corner,
          bottom: GlintLook.corner,
          width: GlintLook.onStripWidth,
          child: const ColoredBox(color: GlintLook.accent),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 10),
        child: Opacity(
          opacity: faint ? 0.45 : 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (icon != null) ...[
                Icon(icon, color: Colors.white, size: 22),
                const SizedBox(height: 6),
              ],
              if (value != null)
                Text(value!,
                    key: const Key("shelf_value"),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GlintLook.value(valueSize)),
              const SizedBox(height: 4),
              Text(label.toLowerCase(), style: labelStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    ]);
  }
}
