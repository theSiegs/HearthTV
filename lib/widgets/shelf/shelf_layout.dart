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

// The shelf below the dock (design v2): its tile kinds, their order and where each sits on its grid. Pure, no widgets.

/// A kind of tile: its id in `shelf_order` and its size in grid cells.
class ShelfKind {
  final String id;
  final int width;
  final int height;

  const ShelfKind(this.id, this.width, this.height);

  /// Opens the all-apps page: first by default, movable, never removable.
  static const allApps = ShelfKind("all_apps", 2, 1);

  /// A kid's time today, as the top bar's pill says it.
  static const myTime = ShelfKind("my_time", 2, 2);

  /// Every kind, in the default order (later stages add theirs here).
  static const all = [allApps, myTime];

  static ShelfKind? byId(String id) => all.where((k) => k.id == id).firstOrNull;
}

/// The order tiles go on the shelf: the profile's `shelf_order` as far as it goes (ids it doesn't know are skipped:
/// a tile kind from a newer Hearth, or one gone), then any shown kind it doesn't list, in the default order. Only the
/// [shown] kinds come out; a kind not shown now keeps its place in the saved order for when it's back.
abstract final class ShelfOrder {
  static List<ShelfKind> resolve(List<String> saved, Iterable<ShelfKind> shown) {
    final showing = shown.toSet();
    final result = <ShelfKind>[];
    for (final id in saved) {
      final kind = ShelfKind.byId(id);
      if (kind != null && showing.contains(kind) && !result.contains(kind)) result.add(kind);
    }
    for (final kind in ShelfKind.all) {
      if (showing.contains(kind) && !result.contains(kind)) result.add(kind);
    }
    return result;
  }

  /// The saved order after moving [kind] one place by [step] (-1 earlier, 1 later) among the [shown] tiles. Kinds not
  /// shown now keep their saved places relative to the rest.
  static List<String> move(List<String> saved, List<ShelfKind> shown, ShelfKind kind, int step) {
    final order = resolve(saved, shown).map((k) => k.id).toList();
    final from = order.indexOf(kind.id);
    final to = from + step;
    if (from < 0 || to < 0 || to >= order.length) return saved;
    order
      ..removeAt(from)
      ..insert(to, kind.id);
    // Hidden kinds the profile had placed stay in the list, after the shown ones
    for (final id in saved) {
      if (!order.contains(id) && ShelfKind.byId(id) != null) order.add(id);
    }
    return order;
  }
}

/// A tile's place on the shelf's grid, in cells.
class ShelfPlace {
  final ShelfKind kind;
  final int column;
  final int row;

  const ShelfPlace(this.kind, this.column, this.row);

  int get right => column + kind.width;
  int get bottom => row + kind.height;

  @override
  bool operator ==(Object other) =>
      other is ShelfPlace && other.kind == kind && other.column == column && other.row == row;

  @override
  int get hashCode => Object.hash(kind, column, row);

  @override
  String toString() => "${kind.id}@$column,$row";
}

/// Glint's packing: in order, each tile takes the first free spot it fits, reading left to right, top to bottom, so a
/// 2×2 takes the next free 2×2 and smaller tiles fill around it. Nothing is placed by hand.
abstract final class ShelfPacker {
  /// The TV's shelf: eight columns (design §4.2).
  static const int columns = 8;

  static List<ShelfPlace> pack(List<ShelfKind> order, {int columns = columns}) {
    final taken = <int, Set<int>>{};
    bool free(int column, int row, ShelfKind kind) {
      if (column + kind.width > columns) return false;
      for (int r = row; r < row + kind.height; r++) {
        for (int c = column; c < column + kind.width; c++) {
          if (taken[r]?.contains(c) ?? false) return false;
        }
      }
      return true;
    }

    final places = <ShelfPlace>[];
    for (final kind in order) {
      final width = kind.width.clamp(1, columns);
      final fitted = width == kind.width ? kind : ShelfKind(kind.id, width, kind.height);
      for (int row = 0;; row++) {
        final column = Iterable<int>.generate(columns).where((c) => free(c, row, fitted)).firstOrNull;
        if (column == null) continue;
        for (int r = row; r < row + fitted.height; r++) {
          for (int c = column; c < column + fitted.width; c++) {
            (taken[r] ??= {}).add(c);
          }
        }
        places.add(ShelfPlace(kind, column, row));
        break;
      }
    }
    return places;
  }

  /// How many rows [places] take.
  static int rows(List<ShelfPlace> places) => places.fold(0, (rows, p) => p.bottom > rows ? p.bottom : rows);
}
