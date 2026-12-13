import 'package:flauncher/widgets/shelf/shelf_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  navTests();
  const allApps = ShelfKind.allApps;
  const myTime = ShelfKind.myTime;
  const wide = ShelfKind("wide", 2, 1);
  const small = ShelfKind("small", 1, 1);
  const big = ShelfKind("big", 2, 2);

  group("ShelfOrder", () {
    test("nothing saved: the default order, all apps first", () {
      expect(ShelfOrder.resolve(const [], [myTime, allApps]), [allApps, myTime]);
    });

    test("the saved order first; unknown ids ignored; missing kinds after it in default order", () {
      expect(ShelfOrder.resolve(const ["my_time", "all_apps"], [allApps, myTime]), [myTime, allApps]);
      expect(ShelfOrder.resolve(const ["from_a_newer_hearth", "my_time"], [allApps, myTime]), [myTime, allApps]);
      expect(ShelfOrder.resolve(const ["my_time", "my_time"], [allApps, myTime]), [myTime, allApps]);
    });

    test("a kind not shown now is left out, and keeps its saved place for when it's back", () {
      expect(ShelfOrder.resolve(const ["my_time", "all_apps"], [allApps]), [allApps]);
      final moved = ShelfOrder.move(const ["my_time", "all_apps"], [allApps], allApps, 1);
      expect(moved, const ["my_time", "all_apps"]);
    });

    test("moving a tile one place either way, and not past the ends", () {
      expect(ShelfOrder.move(const [], [allApps, myTime], allApps, 1), ["my_time", "all_apps"]);
      expect(ShelfOrder.move(const ["my_time", "all_apps"], [allApps, myTime], allApps, -1), ["all_apps", "my_time"]);
      expect(ShelfOrder.move(const [], [allApps, myTime], allApps, -1), const <String>[]);
      expect(ShelfOrder.move(const ["my_time", "all_apps"], [allApps, myTime], allApps, 1), ["my_time", "all_apps"]);
    });
  });

  group("ShelfPacker", () {
    test("left to right, top to bottom, in eight columns", () {
      final places = ShelfPacker.pack([wide, wide, wide, wide, wide]);
      expect(places.map((p) => (p.column, p.row)), [(0, 0), (2, 0), (4, 0), (6, 0), (0, 1)]);
      expect(ShelfPacker.rows(places), 2);
    });

    test("a 2×2 takes the next free 2×2 spot and smaller tiles fill around it", () {
      final places = ShelfPacker.pack([wide, big, wide, wide, wide, small, small]);
      expect(places.map((p) => (p.kind.id, p.column, p.row)), [
        ("wide", 0, 0),
        ("big", 2, 0),
        ("wide", 4, 0),
        ("wide", 6, 0),
        ("wide", 0, 1),
        ("small", 4, 1),
        ("small", 5, 1),
      ]);
    });

    test("a 2×2 that doesn't fit the row's end goes to the next row's start, leaving the gap for smaller tiles", () {
      final places = ShelfPacker.pack([wide, wide, wide, small, big, small]);
      expect(places.map((p) => (p.kind.id, p.column, p.row)), [
        ("wide", 0, 0),
        ("wide", 2, 0),
        ("wide", 4, 0),
        ("small", 6, 0),
        ("big", 0, 1),
        ("small", 7, 0),
      ]);
    });

    test("the default kid shelf: all apps, then my time beside it", () {
      expect(ShelfPacker.pack(ShelfOrder.resolve(const [], [allApps, myTime])),
          [const ShelfPlace(allApps, 0, 0), const ShelfPlace(myTime, 2, 0)]);
    });

    test("nothing to place: no rows", () {
      expect(ShelfPacker.rows(ShelfPacker.pack(const [])), 0);
    });
  });
}

void navTests() {
  const wide = ShelfKind("wide", 2, 1);
  const big = ShelfKind("big", 2, 2);
  const small = ShelfKind("small", 1, 1);

  ShelfPlace at(List<ShelfPlace> places, int column, int row) =>
      places.firstWhere((p) => p.column == column && p.row == row);

  /// Moves from [from] by each step, carrying the cursor as the home does.
  ShelfPlace walk(List<ShelfPlace> places, ShelfPlace from, List<ShelfStep> steps) {
    var here = from;
    var row = from.row, column = from.column;
    for (final step in steps) {
      final next = ShelfNav.move(places, here, step, row, column);
      if (next == null) continue;
      here = next.to;
      row = next.row;
      column = next.column;
    }
    return here;
  }

  group("ShelfNav", () {
    // [w0 0-1][ big 2-3 ][w 4-5][w 6-7]   row 0
    // [w0 0-1][ big     ][s4][s5]         row 1
    final places = ShelfPacker.pack([wide, big, wide, wide, wide, small, small]);

    test("every tile is reachable from the first", () {
      final reached = <ShelfPlace>{places.first};
      var frontier = [places.first];
      while (frontier.isNotEmpty) {
        final next = <ShelfPlace>[];
        for (final p in frontier) {
          for (final step in ShelfStep.values) {
            final to = ShelfNav.move(places, p, step, p.row, p.column)?.to;
            if (to != null && reached.add(to)) next.add(to);
          }
        }
        frontier = next;
      }
      expect(reached.length, places.length);
    });

    test("Right then Left, and Down then Up, come back on mixed sizes", () {
      for (final p in places) {
        for (final (a, b) in [(ShelfStep.right, ShelfStep.left), (ShelfStep.down, ShelfStep.up)]) {
          final there = ShelfNav.move(places, p, a, p.row, p.column);
          if (there == null) continue;
          final back = ShelfNav.move(places, there.to, b, there.row, there.column);
          expect(back?.to, p, reason: "$p $a then $b");
        }
      }
    });

    test("across a 2×2 the cursor keeps its row", () {
      // From the second row's left tile, Right crosses the 2×2 and lands on the second row's small tile
      expect(walk(places, at(places, 0, 1), [ShelfStep.right, ShelfStep.right]), at(places, 4, 1));
      expect(walk(places, at(places, 0, 0), [ShelfStep.right, ShelfStep.right]), at(places, 4, 0));
    });

    test("Up from the top row and the far edges go nowhere", () {
      expect(ShelfNav.move(places, at(places, 4, 0), ShelfStep.up, 0, 4), isNull);
      expect(ShelfNav.move(places, at(places, 0, 0), ShelfStep.left, 0, 0), isNull);
      expect(ShelfNav.move(places, at(places, 6, 0), ShelfStep.right, 0, 6), isNull);
    });

    test("Down from a wide tile goes to the tile under its cursor column", () {
      final down = ShelfNav.move(places, at(places, 4, 0), ShelfStep.down, 0, 5);
      expect(down?.to, at(places, 5, 1));
    });
  });
}
