import 'package:flauncher/widgets/shelf/shelf_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
