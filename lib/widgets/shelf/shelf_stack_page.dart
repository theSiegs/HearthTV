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

import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/glint_look.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/profile_service.dart';
import 'package:flauncher/widgets/shelf/home_tiles.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// A Home Assistant tile opened: its entities, one row each, with what may be done. Every action goes through Java's
/// `shelfCall` with the profile's key (never a Dart service call). Back returns to the tile; another profile closes
/// the page.
class ShelfStackPage extends StatefulWidget {
  /// The tile as it is now (read again on every change of [changes]).
  final ShelfTileView Function() view;
  final Listenable changes;
  final FLauncherChannel? channel;

  const ShelfStackPage({super.key, required this.view, required this.changes, required this.channel});

  static Future<void> open(BuildContext context,
          {required ShelfTileView Function() view, required Listenable changes, required FLauncherChannel? channel}) =>
      Navigator.of(context).push(PageRouteBuilder(
        settings: const RouteSettings(name: "shelf_stack"),
        opaque: false,
        transitionDuration: const Duration(milliseconds: 150),
        reverseTransitionDuration: const Duration(milliseconds: 150),
        pageBuilder: (_, _, _) => ShelfStackPage(view: view, changes: changes, channel: channel),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
      ));

  @override
  State<ShelfStackPage> createState() => _ShelfStackPageState();
}

class _ShelfStackPageState extends State<ShelfStackPage> {
  ProfileService? _profiles;
  String? _key;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _profiles = context.read<ProfileService?>();
    _key = _profiles?.activeProfileKey;
    _profiles?.addListener(_onProfile);
  }

  @override
  void dispose() {
    _profiles?.removeListener(_onProfile);
    super.dispose();
  }

  void _onProfile() {
    final key = _profiles?.activeProfileKey;
    final switching = _profiles?.transition != null;
    if (key == _key && !switching) return;
    final route = ModalRoute.of(context);
    if (mounted && route != null && route.isActive) Navigator.of(context).removeRoute(route);
  }

  Future<void> _run(ShelfAction action) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final channel = widget.channel;
    _busy = true;
    final answer = channel == null
        ? "NO_ANSWER"
        : await channel.shelfCall(_key, action.domain, action.service, action.entityId, value: action.value);
    _busy = false;
    if (!mounted || answer == "ok") return;
    final refused = const {"TIER", "NOT_ALLOWED", "NOT_MAPPED", "KID_RULE", "OUT_OF_TIME"}.contains(answer);
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(refused ? l10n.shelfNotAllowed : l10n.shelfDidntGoThrough)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      key: const Key("shelf_stack_page"),
      backgroundColor: const Color(0xE60E1016),
      body: ListenableBuilder(
        listenable: widget.changes,
        builder: (context, _) {
          final view = widget.view();
          var first = true;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(48, 28, 48, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(view.label, style: GlintLook.value(28)),
                const SizedBox(height: 16),
                for (final row in view.rows)
                  Padding(
                    key: Key("shelf_row_${row.entity.entityId}"),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      SizedBox(
                        width: 360,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(row.entity.name,
                              maxLines: 1, overflow: TextOverflow.ellipsis, style: GlintLook.value(20)),
                          if (row.state.isNotEmpty || row.refused)
                            Text(
                              row.refused ? "${row.state} · ${l10n.shelfReadOnly}" : row.state,
                              style: GlintLook.label(),
                            ),
                        ]),
                      ),
                      if (row.refused) const Icon(Icons.lock_outline, color: Colors.white54, size: 20),
                      for (final action in row.actions)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _ActionChip(
                            key: Key("shelf_action_${row.entity.entityId}_${action.service}_${action.value ?? ""}"),
                            label: action.label,
                            autofocus: () {
                              final f = first;
                              first = false;
                              return f;
                            }(),
                            onPressed: () => _run(action),
                          ),
                        ),
                    ]),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ActionChip extends StatefulWidget {
  final String label;
  final bool autofocus;
  final VoidCallback onPressed;

  const _ActionChip({super.key, required this.label, required this.autofocus, required this.onPressed});

  @override
  State<_ActionChip> createState() => _ActionChipState();
}

class _ActionChipState extends State<_ActionChip> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      autofocus: widget.autofocus,
      onFocusChange: (f) => setState(() => _focused = f),
      onTap: widget.onPressed,
      borderRadius: BorderRadius.circular(GlintLook.corner),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: _focused ? GlintLook.accent : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(GlintLook.corner),
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: Text(widget.label,
            style: TextStyle(color: _focused ? Colors.black : Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
