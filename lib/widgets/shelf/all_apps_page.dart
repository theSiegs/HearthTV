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

import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/models/category.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/profile_service.dart';
import 'package:flauncher/widgets/apps_grid.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Every app but the dock's, on a page of its own behind the shelf's all-apps tile (design v2 §4): today's grid, with
/// its sections, held apps' look and launches (AppCard's path: the time hold, the profile's own copy of the app,
/// Profile Pairing and PINs) unchanged. Back returns to the tile; another profile coming on closes the page.
class AllAppsPage extends StatefulWidget {
  const AllAppsPage({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(PageRouteBuilder(
        settings: const RouteSettings(name: "all_apps"),
        opaque: false,
        transitionDuration: const Duration(milliseconds: 150),
        reverseTransitionDuration: const Duration(milliseconds: 150),
        pageBuilder: (_, _, _) => const AllAppsPage(),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
      ));

  /// The sections the page shows: everything but the dock's Favorites, without empty ones.
  static List<Category> sectionsOf(AppsService apps) => apps.launcherSections
      .whereType<Category>()
      .where((c) => c.name != AppsService.favoritesName && c.applications.isNotEmpty)
      .toList();

  /// How many apps the page holds (an app in two sections counts once): the all-apps tile's number.
  static int countOf(AppsService apps) =>
      {for (final c in sectionsOf(apps)) for (final a in c.applications) a.packageName}.length;

  @override
  State<AllAppsPage> createState() => _AllAppsPageState();
}

class _AllAppsPageState extends State<AllAppsPage> {
  ProfileService? _profiles;
  String? _key;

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

  /// Another profile: the page was the last person's, so it closes (to the home, where that profile lands).
  void _onProfile() {
    final key = _profiles?.activeProfileKey;
    if (key == _key) return;
    _key = key;
    if (mounted && (ModalRoute.of(context)?.isActive ?? false)) Navigator.of(context).removeRoute(ModalRoute.of(context)!);
  }

  @override
  Widget build(BuildContext context) {
    final apps = context.watch<AppsService>();
    final sections = AllAppsPage.sectionsOf(apps);
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      key: const Key("all_apps_page"),
      backgroundColor: Colors.transparent,
      body: Stack(children: [
        // Glint's dark glass over the home, dense enough to read on without a blur (a blur costs the TV a frame)
        const Positioned.fill(child: ColoredBox(color: Color(0xE60E1016))),
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 32, bottom: 12),
                child: Text(l10n.shelfAllApps, style: Theme.of(context).textTheme.headlineSmall),
              ),
              for (int i = 0; i < sections.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: AppsGrid(
                    key: Key("all_apps_${sections[i].id}"),
                    category: sections[i],
                    isFirstSection: i == 0,
                    // With one section its heading says nothing the page's doesn't
                    showTitle: sections.length > 1,
                  ),
                ),
            ],
          ),
        ),
      ]),
    );
  }
}
