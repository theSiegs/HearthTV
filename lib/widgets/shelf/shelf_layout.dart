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

  /// The room's players (a stack): play/pause, next, volume.
  static const media = ShelfKind("media", 2, 2);

  /// The room's lights, switches, fans and blinds (a stack).
  static const lights = ShelfKind("lights", 2, 1);

  /// The room's thermostat.
  static const climate = ShelfKind("climate", 2, 1);

  /// The room's scenes and scripts (a stack).
  static const routines = ShelfKind("routines", 2, 1);

  /// The house's locks and garage, door and gate covers.
  static const doors = ShelfKind("doors", 2, 1);

  /// Who's home: 2×2 for an adult, 2×1 for a kid ([familyKid]).
  static const family = ShelfKind("family", 2, 2);
  static const familyKid = ShelfKind("family", 2, 1);

  /// The profile's person's own: Pigeon's messages waiting, Docket's lists, their calendars (read only).
  static const messages = ShelfKind("messages", 2, 1);
  static const lists = ShelfKind("lists", 2, 1);
  static const calendar = ShelfKind("calendar", 2, 1);

  /// Every kind, in the default order.
  static const all = [allApps, myTime, media, lights, climate, routines, doors, family, messages, lists, calendar];

  static ShelfKind? byId(String id) => all.where((k) => k.id == id).firstOrNull;

  @override
  bool operator ==(Object other) =>
      other is ShelfKind && other.id == id && other.width == width && other.height == height;

  @override
  int get hashCode => Object.hash(id, width, height);

  @override
  String toString() => "$id $width×$height";
}

/// The order tiles go on the shelf: the profile's `shelf_order` as far as it goes (ids it doesn't know are skipped:
/// a tile kind from a newer Hearth, or one gone), then any shown kind it doesn't list, in the default order. Only the
/// [shown] kinds come out; a kind not shown now keeps its place in the saved order for when it's back.
abstract final class ShelfOrder {
  static List<ShelfKind> resolve(List<String> saved, Iterable<ShelfKind> shown) {
    // By id: the shown kind's own size wins (a kid's family tile is smaller)
    final showing = {for (final kind in shown) kind.id: kind};
    final result = <ShelfKind>[];
    for (final id in [...saved, ...ShelfKind.all.map((k) => k.id)]) {
      final kind = showing.remove(id);
      if (kind != null) result.add(kind);
    }
    return result;
  }

  /// The saved order after moving [kind] one place by [step] (-1 earlier, 1 later) among the [shown] tiles. Kinds not
  /// shown now keep their saved places relative to the rest.
  static List<String> move(List<String> saved, List<ShelfKind> shown, ShelfKind kind, int step) {
    final order = resolve(saved, shown).map((k) => k.id).toList();
    final int from = order.indexOf(kind.id);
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

/// A direction on the remote.
enum ShelfStep { left, right, up, down }

/// Where the selection goes inside the shelf (design §5): over the packing grid's cells, with a cursor (row, column)
/// so a move across a 2×2 and back returns where it started. Right goes to the nearest column past this tile's right
/// edge; among those, the tile covering the cursor's row, else the nearest row. The other keys alike. Horizontal moves
/// keep the cursor's row, vertical ones its column.
abstract final class ShelfNav {
  /// The tile to go to from [from] for [step], and the cursor after; null at an edge (Up from the top row: the dock).
  static ({ShelfPlace to, int row, int column})? move(
      List<ShelfPlace> places, ShelfPlace from, ShelfStep step, int cursorRow, int cursorColumn) {
    int rowDistance(ShelfPlace p) =>
        cursorRow < p.row ? p.row - cursorRow : (cursorRow >= p.bottom ? cursorRow - p.bottom + 1 : 0);
    int columnDistance(ShelfPlace p) => cursorColumn < p.column
        ? p.column - cursorColumn
        : (cursorColumn >= p.right ? cursorColumn - p.right + 1 : 0);
    final horizontal = step == ShelfStep.left || step == ShelfStep.right;
    final candidates = places.where((p) {
      if (identical(p, from) || p == from) return false;
      return switch (step) {
        ShelfStep.right => p.column >= from.right,
        ShelfStep.left => p.right <= from.column,
        ShelfStep.down => p.row >= from.bottom,
        ShelfStep.up => p.bottom <= from.row,
      };
    }).toList();
    if (candidates.isEmpty) return null;
    int gap(ShelfPlace p) => switch (step) {
          ShelfStep.right => p.column - from.right,
          ShelfStep.left => from.column - p.right,
          ShelfStep.down => p.row - from.bottom,
          ShelfStep.up => from.row - p.bottom,
        };
    candidates.sort((a, b) {
      final byGap = gap(a).compareTo(gap(b));
      if (byGap != 0) return byGap;
      final byCursor = horizontal
          ? rowDistance(a).compareTo(rowDistance(b))
          : columnDistance(a).compareTo(columnDistance(b));
      if (byCursor != 0) return byCursor;
      return horizontal ? a.row.compareTo(b.row) : a.column.compareTo(b.column);
    });
    final to = candidates.first;
    // The cursor's other coordinate stays as it was, even off the new tile: back the other way finds the old one
    if (horizontal) return (to: to, row: cursorRow, column: step == ShelfStep.right ? to.column : to.right - 1);
    return (to: to, row: step == ShelfStep.down ? to.row : to.bottom - 1, column: cursorColumn);
  }
}
