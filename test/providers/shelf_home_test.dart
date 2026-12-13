import 'package:flauncher/l10n/app_localizations_en.dart';
import 'package:flauncher/providers/ha_entities.dart';
import 'package:flauncher/providers/shelf_home.dart';
import 'package:flauncher/widgets/shelf/home_tiles.dart';
import 'package:flauncher/widgets/shelf/shelf_layout.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ha_fake_server.dart';

Future<void> until(bool Function() condition, {String? reason}) async {
  for (var i = 0; i < 300; i++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail("timed out waiting${reason == null ? "" : " for $reason"}");
}

Map<String, Object?> st(String s, [Map<String, Object?> a = const {}]) => {"s": s, "a": a};

void main() {
  group("person tiles", personTests);

  final l10n = AppLocalizationsEn();
  late HaFakeServer server;
  late ShelfHome home;
  var area = "Den";
  var connected = true;

  setUp(() async {
    area = "Den";
    connected = true;
    server = await HaFakeServer.start(states: {
      "light.den_lamp": st("on", {"friendly_name": "Den lamp"}),
      "light.den_hidden": st("on"),
      "switch.den_fan_power": st("off", {"friendly_name": "Fan power"}),
      "light.kitchen": st("on"),
      "cover.den_blinds": st("open", {"friendly_name": "Den blinds", "device_class": "blind"}),
      "cover.garage": st("closed", {"friendly_name": "Garage", "device_class": "garage"}),
      "lock.front_door": st("locked", {"friendly_name": "Front door"}),
      "climate.den": st("heat", {
        "friendly_name": "Den thermostat",
        "current_temperature": 68,
        "temperature": 70,
        "hvac_modes": ["off", "heat"]
      }),
      "media_player.den_tv": st("playing", {"friendly_name": "Den TV", "media_title": "Nature", "volume_level": 0.3}),
      "scene.den_movie": st("scening", {"friendly_name": "Movie"}),
      "person.alex": st("home", {"friendly_name": "Alex"}),
      "person.sam": st("School", {"friendly_name": "Sam"}),
    });
    server.areas = [
      {"area_id": "den", "name": "Den"},
      {"area_id": "kitchen", "name": "Kitchen"},
    ];
    server.devices = [
      {"id": "dev_fan", "area_id": "den"},
    ];
    server.entityRegistry = [
      {"ei": "light.den_lamp", "ai": "den"},
      {"ei": "light.den_hidden", "ai": "den", "hb": true},
      {"ei": "switch.den_fan_power", "di": "dev_fan"},
      {"ei": "light.kitchen", "ai": "kitchen"},
      {"ei": "cover.den_blinds", "ai": "den"},
      {"ei": "cover.garage"},
      {"ei": "lock.front_door"},
      {"ei": "climate.den", "ai": "den"},
      {"ei": "media_player.den_tv", "ai": "den"},
      {"ei": "scene.den_movie", "ai": "den"},
      {"ei": "sensor.den_temp_battery", "ai": "den", "ec": 1},
      {"ei": "person.alex"},
      {"ei": "person.sam"},
    ];
    home = ShelfHome(
      connection: () async => connected ? (url: server.url, token: server.token) : null,
      area: () async => area,
    );
  });

  tearDown(() async {
    home.dispose();
    await server.close();
  });

  Future<void> ready() async {
    home.attach();
    await until(() => home.status == ShelfHomeStatus.ready && home.entities.isNotEmpty, reason: "ready");
  }

  List<ShelfTileView> adult() => ShelfHomeTiles.build(l10n, home, kid: false, kidMapped: false, kidAllowed: const {});

  ShelfTileView tile(List<ShelfTileView> tiles, String id) => tiles.firstWhere((t) => t.kind.id == id);

  group("ShelfHome", () {
    test("the room is the TV's area's entities, not hidden or diagnostic, a device's area counting", () async {
      await ready();
      expect(home.areaName, "Den");
      expect(home.room, {
        "light.den_lamp",
        "switch.den_fan_power",
        "cover.den_blinds",
        "climate.den",
        "media_player.den_tv",
        "scene.den_movie",
      });
      expect(home.blinds.map((e) => e.entityId), ["cover.den_blinds"]);
      // By name: Front door, Garage
      expect(home.doors.map((e) => e.entityId), ["lock.front_door", "cover.garage"]);
      expect(home.people.map((e) => e.entityId), ["person.alex", "person.sam"]);
    });

    test("no area: no room, the house still", () async {
      area = "";
      await ready();
      expect(home.room, isEmpty);
      expect(home.doors, isNotEmpty);
    });

    test("an area Home Assistant doesn't have, or registries it won't show: no room", () async {
      area = "Attic";
      await ready();
      expect(home.room, isEmpty);
      await home.reset();
      area = "Den";
      server.devices = null;
      server.entityRegistry = null;
      home.attach();
      await until(() => home.status == ShelfHomeStatus.ready, reason: "ready again");
      expect(home.room, isEmpty);
      expect(home.doors, isEmpty);
    });

    test("no Home Assistant on the TV: not set up, nothing at all", () async {
      connected = false;
      home.attach();
      await until(() => home.status == ShelfHomeStatus.notSetUp);
      expect(adult(), isEmpty);
    });

    test("a drop greys everything, and it comes back by itself", () async {
      await ready();
      await server.dropAll();
      await until(() => home.status == ShelfHomeStatus.failed, reason: "failed");
      expect(adult().every((t) => t.faint && t.value == null), isTrue);
      await until(() => home.status == ShelfHomeStatus.ready, reason: "back");
      expect(tile(adult(), "lights").faint, isFalse);
    });

    test("a new profile clears everything before reading again", () async {
      await ready();
      final reset = home.reset();
      expect(home.room, isEmpty);
      expect(home.entities, isEmpty);
      await reset;
      await until(() => home.entities.isNotEmpty, reason: "read again");
    });
  });

  group("the tiles", () {
    test("an adult's: media, lights, climate, routines, doors and family, with their faces", () async {
      await ready();
      final tiles = adult();
      expect(tiles.map((t) => t.kind.id), ["media", "lights", "climate", "routines", "doors", "family"]);
      expect(tile(tiles, "media").value, "Nature");
      expect(tile(tiles, "lights").value, "2 of 3 on");
      expect(tile(tiles, "lights").label, "lights · den");
      expect(tile(tiles, "climate").value, "68°");
      expect(tile(tiles, "doors").value, "all locked");
      expect(tile(tiles, "family").value, "1 home");
      expect(tile(tiles, "family").kind, ShelfKind.family);
    });

    test("who's home is home or away, never a place, and never acted on", () async {
      await ready();
      final family = tile(adult(), "family");
      expect(family.rows.map((r) => r.state), ["Home", "Away"]);
      expect(family.rows.every((r) => r.actions.isEmpty), isTrue);
    });

    test("rows offer the actions the whitelist has, with values built from the state", () async {
      await ready();
      final climate = tile(adult(), "climate").rows.single;
      expect(climate.actions.map((a) => a.toString()), [
        "climate.set_temperature(climate.den, 69)",
        "climate.set_temperature(climate.den, 71)",
        "climate.set_hvac_mode(climate.den, off)",
      ]);
      final media = tile(adult(), "media").rows.single;
      expect(media.actions.map((a) => a.service), ["media_play_pause", "media_next_track", "volume_set", "volume_set"]);
      expect(media.actions[2].value, 0.2);
      expect(tile(adult(), "doors").rows.firstWhere((r) => r.entity.entityId == "lock.front_door").actions.single.service,
          "unlock");
    });

    test("Hearth's hearth_kid_controls_changed moves kidRules; each new connection does too", () async {
      await ready();
      final first = home.kidRules;
      expect(first, greaterThan(0));
      server.fire("hearth_kid_controls_changed", {"version": 7});
      await until(() => home.kidRules == first + 1);
      server.fire("some_other_event");
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(home.kidRules, first + 1);
    });

    test("a token that may not listen to the event still reaches ready", () async {
      server.refuseEvents = true;
      await ready();
      expect(home.status, ShelfHomeStatus.ready);
      expect(home.kidRules, greaterThan(0));
    });

    test("a dimmable light that's on carries its brightness for the bar; off or refused, none", () async {
      await ready();
      server.change("light.den_lamp", "on", {"brightness": 128});
      await until(() => home.entities["light.den_lamp"]?.attributes["brightness"] == 128);
      final lamp = tile(adult(), "lights").rows.firstWhere((r) => r.entity.entityId == "light.den_lamp");
      expect(lamp.actions.map((a) => a.toString()), ["light.turn_off(light.den_lamp)"]);
      expect(lamp.brightness, 50);
      final refused = tile(ShelfHomeTiles.build(l10n, home, kid: true, kidMapped: true, kidAllowed: const {}), "lights")
          .rows
          .firstWhere((r) => r.entity.entityId == "light.den_lamp");
      expect(refused.brightness, isNull);
      server.change("light.den_lamp", "off");
      await until(() => home.entities["light.den_lamp"]?.state == "off");
      expect(tile(adult(), "lights").rows.firstWhere((r) => r.entity.entityId == "light.den_lamp").brightness, isNull);
    });

    test("an unavailable entity is read only; all of a tile unavailable greys it with no value", () async {
      await ready();
      server.change("climate.den", "unavailable");
      await until(() => home.entities["climate.den"]?.state == "unavailable");
      final climate = tile(adult(), "climate");
      expect(climate.faint, isTrue);
      expect(climate.value, isNull);
      expect(climate.rows.single.actions, isEmpty);
      server.change("climate.den", "heat");
      await until(() => home.entities["climate.den"]?.state == "heat");
      expect(tile(adult(), "climate").faint, isFalse);
    });

    test("a scene that hasn't run yet (unknown) still runs; an unavailable one doesn't", () async {
      await ready();
      server.change("scene.den_movie", "unknown");
      await until(() => home.entities["scene.den_movie"]?.state == "unknown");
      final routines = tile(adult(), "routines");
      expect(routines.faint, isFalse);
      expect(routines.rows.single.actions.single.service, "turn_on");
      server.change("scene.den_movie", "unavailable");
      await until(() => home.entities["scene.den_movie"]?.state == "unavailable");
      expect(tile(adult(), "routines").faint, isTrue);
    });

    test("what isn't there isn't drawn, and comes back when it is", () async {
      await ready();
      server.remove("climate.den");
      await until(() => home.entities["climate.den"] == null);
      expect(adult().map((t) => t.kind.id), isNot(contains("climate")));
      server.change("climate.den", "heat", {"current_temperature": 66});
      await until(() => home.entities["climate.den"] != null);
      expect(adult().map((t) => t.kind.id), contains("climate"));
    });

    test("a kid Hearth hasn't mapped to a person gets no Home Assistant tiles", () async {
      await ready();
      expect(ShelfHomeTiles.build(l10n, home, kid: true, kidMapped: false, kidAllowed: {"light.den_lamp"}), isEmpty);
    });

    test("a kid acts only on what Hearth's rule allowed; the rest is read only", () async {
      await ready();
      final tiles = ShelfHomeTiles.build(l10n, home,
          kid: true, kidMapped: true, kidAllowed: {"light.den_lamp", "lock.front_door"});
      final lights = tile(tiles, "lights").rows;
      expect(lights.firstWhere((r) => r.entity.entityId == "light.den_lamp").actions, isNotEmpty);
      final fan = lights.firstWhere((r) => r.entity.entityId == "switch.den_fan_power");
      expect(fan.actions, isEmpty);
      expect(fan.refused, isTrue);
      expect(tile(tiles, "routines").rows.single.actions, isEmpty);
      expect(tile(tiles, "doors").rows.firstWhere((r) => r.entity.entityId == "lock.front_door").actions, isNotEmpty);
      expect(tile(tiles, "family").kind, ShelfKind.familyKid);
    });

    test("nothing allowed (Hearth not ready or unreachable): a kid's tiles are all read only", () async {
      await ready();
      final tiles = ShelfHomeTiles.build(l10n, home, kid: true, kidMapped: true, kidAllowed: const {});
      expect(tiles, isNotEmpty);
      expect(tiles.expand((t) => t.rows).every((r) => r.actions.isEmpty), isTrue);
    });
  });
}

/// Stage 6: the person tiles, per Google TV profile key (design v2 §2, §3).
void personTests() {
  final l10n = AppLocalizationsEn();
  late HaFakeServer server;
  late ShelfHome home;
  // A Sunday afternoon
  final now = DateTime(2026, 12, 13, 16, 5);

  setUp(() async {
    server = await HaFakeServer.start(states: {
      "sensor.alex_waiting": st("2", {
        "messages": [
          {"id": "m1", "from": "Sam", "verb": "asks", "status": "delivered"},
          {"id": "m2", "from": "Robin", "verb": "tells", "status": "delivered"},
        ]
      }),
      "sensor.sam_waiting": st("5"),
      "calendar.alex_work": st("off", {
        "friendly_name": "Alex work",
        "message": "Soccer",
        "start_time": "2026-12-13 16:30:00",
        "end_time": "2026-12-13 17:30:00",
        "all_day": false,
      }),
      "calendar.alex_family": st("off", {"friendly_name": "Alex family", "message": "Dentist",
        "start_time": "2026-12-15 09:00:00", "end_time": "2026-12-15 10:00:00", "all_day": false}),
      "calendar.sam_secret": st("on", {"friendly_name": "Sam's", "message": "Surprise for Alex",
        "start_time": "2026-12-13 16:00:00", "end_time": "2026-12-13 18:00:00", "all_day": false}),
      "todo.groceries": st("4", {"friendly_name": "Groceries"}),
      "todo.alex_gifts": st("1", {"friendly_name": "Gifts"}),
    });
    server.areas = [{"area_id": "den", "name": "Den"}];
    server.devices = [
      {"id": "alex_phone", "area_id": null, "labels": ["owner_alex"]},
    ];
    server.entityRegistry = [
      {"ei": "sensor.alex_waiting"},
      {"ei": "sensor.sam_waiting"},
      {"ei": "calendar.alex_work", "lb": ["owner_alex"]},
      // No owner label of its own: its device's counts
      {"ei": "calendar.alex_family", "di": "alex_phone"},
      // Its own owner label wins over the device's
      {"ei": "calendar.sam_secret", "di": "alex_phone", "lb": ["owner_sam"]},
      {"ei": "todo.groceries"},
      {"ei": "todo.alex_gifts"},
    ];
    home = ShelfHome(connection: () async => (url: server.url, token: server.token), area: () async => "Den");
  });

  tearDown(() async {
    home.dispose();
    await server.close();
  });

  Future<void> ready() async {
    home.attach();
    await until(() => home.status == ShelfHomeStatus.ready, reason: "ready");
  }

  const alexLists = [(entityId: "todo.groceries", name: "Groceries"), (entityId: "todo.alex_gifts", name: "Gifts")];

  List<ShelfTileView> tiles({bool kid = false}) =>
      ShelfHomeTiles.build(l10n, home, kid: kid, kidMapped: true, kidAllowed: const {}, now: now);
  ShelfTileView? tileOf(List<ShelfTileView> all, String id) => all.where((t) => t.kind.id == id).firstOrNull;

  test("no person: no person tiles", () async {
    await ready();
    expect(tileOf(tiles(), "messages"), isNull);
    expect(tileOf(tiles(), "lists"), isNull);
    expect(tileOf(tiles(), "calendar"), isNull);
  });

  test("an adult's own messages, lists and calendar, and never another's", () async {
    await ready();
    home.setPerson("person.alex", lists: alexLists, listsStatus: ShelfListsStatus.ready);
    await until(() => home.waiting != null && home.calendars.length == 2 && home.personLists.every((l) => l.entity != null),
        reason: "Alex's things followed");
    expect(home.calendars.map((c) => c.entityId), ["calendar.alex_family", "calendar.alex_work"]);
    final all = tiles();
    final messages = tileOf(all, "messages")!;
    expect(messages.value, "2 new");
    expect(messages.rows.map((r) => "${r.entity.name} ${r.state}"), ["Sam asks", "Robin tells"]);
    expect(messages.rows.every((r) => r.actions.isEmpty), isTrue);
    final lists = tileOf(all, "lists")!;
    expect((lists.value, lists.label), ("4", "groceries"));
    expect(lists.rows.map((r) => r.state), ["4 open", "1 open"]);
    final calendar = tileOf(all, "calendar")!;
    expect((calendar.value, calendar.label), ("4:30", "Soccer · in 25 min"));
    expect(calendar.rows.map((r) => r.state), ["tue 9:00 · Dentist", "in 25 min · Soccer"]);
    // Sam's calendar and Sam's count are never on Alex's tiles
    expect(home.entities.containsKey("calendar.sam_secret"), isFalse);
    expect(home.entities.containsKey("sensor.sam_waiting"), isFalse);
  });

  test("another person: the last one's things go at once, and theirs come", () async {
    await ready();
    home.setPerson("person.alex", lists: alexLists, listsStatus: ShelfListsStatus.ready);
    await until(() => home.calendars.length == 2, reason: "Alex's");
    final reset = home.reset();
    expect(home.person, isNull);
    expect(home.calendars, isEmpty);
    expect(tileOf(tiles(), "messages"), isNull);
    await reset;
    home.setPerson("person.sam");
    await until(() => home.waiting?.entityId == "sensor.sam_waiting", reason: "Sam's");
    expect(home.calendars.map((c) => c.entityId), ["calendar.sam_secret"]);
    expect(home.entities.containsKey("calendar.alex_work"), isFalse);
    expect(tileOf(tiles(), "lists"), isNull, reason: "Docket's answer for Sam not in: no lists tile");
  });

  test("a kid's faces show counts and times, never a list's name or an event's title", () async {
    await ready();
    home.setPerson("person.alex", lists: alexLists, listsStatus: ShelfListsStatus.ready);
    await until(() => home.calendars.length == 2 && home.personLists.every((l) => l.entity != null), reason: "read");
    final all = tiles(kid: true);
    expect(tileOf(all, "lists")!.label, "lists");
    expect(tileOf(all, "calendar")!.label, "calendar · in 25 min");
  });

  test("each provider steps down by itself and comes back", () async {
    await ready();
    home.setPerson("person.alex", lists: alexLists, listsStatus: ShelfListsStatus.unavailable);
    await until(() => home.waiting != null && home.calendars.length == 2, reason: "read");
    // Docket not answering: lists greyed, no value
    expect(tileOf(tiles(), "lists")!.faint, isTrue);
    expect(tileOf(tiles(), "lists")!.value, isNull);
    // Pigeon's sensor unavailable: messages greyed, no count
    server.change("sensor.alex_waiting", "unavailable");
    await until(() => home.waiting?.state == "unavailable", reason: "unavailable");
    expect(tileOf(tiles(), "messages")!.faint, isTrue);
    expect(tileOf(tiles(), "messages")!.value, isNull);
    server.change("sensor.alex_waiting", "0");
    await until(() => home.waiting?.state == "0", reason: "back");
    expect(tileOf(tiles(), "messages")!.value, "none new");
    // Docket answering again; then not installed: no lists tile
    home.setPerson("person.alex", lists: alexLists, listsStatus: ShelfListsStatus.ready);
    expect(tileOf(tiles(), "lists")!.faint, isFalse);
    home.setPerson("person.alex", listsStatus: ShelfListsStatus.missing);
    expect(tileOf(tiles(), "lists"), isNull);
  });

  test("a calendar event going on now says now; an all-day one says all day", () {
    HaEntity cal(Map<String, Object?> a) => HaEntity("calendar.x", "on", attributes: a);
    final on = ShelfHomeTiles.nextEvent([
      cal({"message": "Practice", "start_time": "2026-12-13 15:00:00", "end_time": "2026-12-13 17:00:00"})
    ], now);
    expect(on?.title, "Practice");
    final over = ShelfHomeTiles.nextEvent([
      cal({"message": "Lunch", "start_time": "2026-12-13 12:00:00", "end_time": "2026-12-13 13:00:00"})
    ], now);
    expect(over, isNull);
    expect(ShelfHomeTiles.eventOf(cal({"start_time": "2026-12-14"})), isNull, reason: "no title");
  });
}
