import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flauncher/l10n/app_localizations_en.dart';
import 'package:flauncher/models/ha_lock_state.dart';
import 'package:flauncher/widgets/time_left.dart';
import 'package:flutter_test/flutter_test.dart';

/// Glint's shared kid-time vectors (copied with a sha256 pin, kid-time/SOURCE.md) against Hearth TV's own today's line.
void main() {
  final dir = Directory('test/contract_fixtures/kid-time');
  final l10n = AppLocalizationsEn();

  /// Times as the vectors say them ("6 pm", "6:30 pm"); the TV's own clock format is its locale's.
  String clock(DateTime at) {
    final t = at.toUtc();
    final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final minutes = t.minute == 0 ? "" : ":${t.minute.toString().padLeft(2, "0")}";
    return "$hour$minutes ${t.hour < 12 ? "am" : "pm"}";
  }

  /// Where Hearth TV's line says it otherwise today, on purpose, and what it says. A case listed here must still
  /// differ, so a change on either side is seen.
  const knownDifferences = {
    // Unlimited till midnight: the TV says the end on its clock, Glint says "today".
    "05-unlimited-today.json": "Unlimited until 12 am",
    // No daily time, only a category limit: the TV names the category that ends first, Glint says there's no limit.
    "07-no-daily-time.json": "YouTube: 30 min left",
    // A pause: the TV shows it on its lock card, not in this line; Glint leads with the caller's stop words.
    "10-paused.json": "1 h 10 min left today",
  };

  List<File> cases() => dir.listSync().whereType<File>().where((f) => f.path.endsWith(".json")).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  String name(File f) => f.uri.pathSegments.last;

  /// The vector's `time` as HaLocks.timeForFlutter hands it to Flutter (snake case to the channel's keys).
  HaTimeView view(Map time) {
    int? ms(Object? at) => at is String ? DateTime.parse(at).millisecondsSinceEpoch : null;
    final unlimited = time["unlimited"];
    return HaTimeView.fromMap({
      "text": time["text"],
      "todayLeft": time["today_left"],
      "todayMinutes": time["today_minutes"],
      "bonus": time["bonus"],
      "bonusLeft": time["bonus_left"],
      if (unlimited is Map) "unlimited": {"text": unlimited["text"], "until": ms(unlimited["until"])},
      "categories": [
        for (final c in (time["categories"] as List?) ?? const [])
          {
            "id": c["id"], "name": c["name"], "left": c["left"], "text": c["text"], "limitText": c["limit_text"],
            "raised": c["raised"] ?? false, "until": ms(c["until"]), "closed": c["closed"] ?? false,
            "bonus": c["bonus"], "bonusLeft": c["bonus_left"],
          },
      ],
      "categoryBonuses": [
        for (final b in (time["category_bonuses"] as List?) ?? const [])
          {"id": b["id"], "name": b["name"], "bonus": b["bonus"], "bonusLeft": b["bonus_left"], "text": b["text"]},
      ],
      "origins": const [],
    });
  }

  test("the copy is the pinned one", () {
    final pinned = <String, String>{};
    for (final line in File("${dir.path}/SOURCE.md").readAsLinesSync()) {
      final m = RegExp(r"^([0-9a-f]{64})  (\S+)$").firstMatch(line);
      if (m != null) pinned[m.group(2)!] = m.group(1)!;
    }
    final copied = [...cases().map(name), "README.md"]..sort();
    expect(pinned.keys.toList()..sort(), copied, reason: "every copied file is pinned, and only those");
    for (final file in copied) {
      expect(sha256.convert(File("${dir.path}/$file").readAsBytesSync()).toString(), pinned[file],
          reason: "$file differs from Glint's pinned copy");
    }
  });

  test("there are cases", () => expect(cases().length, greaterThanOrEqualTo(10)));

  test("Hearth TV's today's line says each case as Glint does, but for the known differences", () {
    for (final f in cases()) {
      final c = jsonDecode(f.readAsStringSync()) as Map;
      final e = c["expect"] as Map;
      final time = view(c["time"] as Map);
      final line = timeLeftLine(l10n, time, clock);
      final at = name(f);
      if (e["out"] != null) expect(line == l10n.timeLeftNone, e["out"], reason: "$at: out");
      if (e["unlimited"] != null) expect(time.unlimited, e["unlimited"], reason: "$at: unlimited");
      final known = knownDifferences[at];
      if (known != null) {
        expect(line, known, reason: "$at: Hearth TV's own words");
        expect(line?.toLowerCase(), isNot((e["left"] as String?)?.toLowerCase()), reason: "$at: no longer differs");
      } else if (e.containsKey("left")) {
        // Glint writes its lines in lower case; the TV starts a line with a capital
        expect(line?.toLowerCase(), (e["left"] as String?)?.toLowerCase(), reason: "$at: left");
      }
    }
  });
}
