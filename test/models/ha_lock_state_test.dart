import 'package:flauncher/models/ha_lock_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 10, 26, 18, 30);
  int ms(DateTime t) => t.millisecondsSinceEpoch;

  test("reads the pause, the lock, the next lock, the request and the groups out of time", () {
    final state = HaLockState.fromMap({
      "paired": true,
      "kids": true,
      "pause": {"reason": "Dinner", "until": ms(DateTime(2026, 10, 26, 19))},
      "lock": {"kind": "school_time", "until": null},
      "nextLock": {"kind": "bedtime", "at": ms(DateTime(2026, 10, 26, 20, 30))},
      "request": {"id": "r1", "status": "approved", "minutes": 30, "askedMinutes": 15, "group": "all"},
      "timeUp": [
        {"id": "games", "name": "Games"},
        {"id": null, "name": "TV"},
        {"name": ""},
      ],
    });
    expect(state.paused, isTrue);
    expect(state.pauseReason, "Dinner");
    expect(state.pauseUntil, DateTime(2026, 10, 26, 19));
    expect(state.lockKind, HaLockKind.schoolTime);
    expect(state.lockUntil, isNull);
    expect(state.nextLockKind, HaLockKind.bedtime);
    expect(state.request!.status, HaRequestStatus.approved);
    expect(state.request!.minutes, 30);
    expect(state.request!.askedMinutes, 15);
    expect(state.timeUp.map((g) => g.name), ["Games", "TV"]);
  });

  test("nothing from Home Assistant is no state, and no asking", () {
    expect(HaLockState.fromMap(null).canAsk, isFalse);
    expect(HaLockState.fromMap({}).paired, isFalse);
    expect(HaLockState.fromMap({"lock": {"kind": "homework"}}).lockKind, HaLockKind.other);
  });

  test("a kid asks only on a paired TV, with time up and nothing else holding them", () {
    const timeUp = [HaTimeUpGroup("games", "Games")];
    expect(const HaLockState(paired: true, kids: true, timeUp: timeUp).canAsk, isTrue);
    expect(const HaLockState(paired: false, kids: true, timeUp: timeUp).canAsk, isFalse);
    expect(const HaLockState(paired: true, kids: false, timeUp: timeUp).canAsk, isFalse);
    expect(const HaLockState(paired: true, kids: true).canAsk, isFalse);
    expect(const HaLockState(paired: true, kids: true, paused: true, timeUp: timeUp).canAsk, isFalse);
    expect(const HaLockState(paired: true, kids: true, lockKind: HaLockKind.bedtime, timeUp: timeUp).canAsk, isFalse);
  });

  test("asks are for bonus time, never a category", () {
    const state = HaLockState(timeUp: [HaTimeUpGroup("games", "Games"), HaTimeUpGroup("all", "All screen time")]);
    expect(state.askGroupFor("Games"), "all");
    expect(state.askGroupFor(null), "all");
    expect(const HaLockState(timeUp: [HaTimeUpGroup("games", "Games")]).askGroupFor("Other"), "all");
    expect(const HaLockState(timeUp: [HaTimeUpGroup(null, "Games")]).askGroupFor("Games"), "all");
  });

  test("a category is done while today's time is left", () {
    expect(HaLockState.fromMap({"dayLeft": 40}).dayLeft, 40);
    expect(HaLockState.fromMap({"dayLeft": null}).dayLeft, isNull);
    const games = [HaTimeUpGroup("games", "Games")];
    expect(const HaLockState(timeUp: games, dayLeft: 40).categoryDone("Games"), isTrue);
    expect(const HaLockState(timeUp: games, dayLeft: 0).categoryDone("Games"), isFalse);
    expect(const HaLockState(timeUp: games).categoryDone("Games"), isFalse);
    expect(const HaLockState(timeUp: games, dayLeft: 40).categoryDone(null), isFalse);
    // Today's time out too: time's up, not a category
    expect(const HaLockState(timeUp: [...games, HaTimeUpGroup("all", "All screen time")], dayLeft: 40)
        .categoryDone("Games"), isFalse);
  });

  test("not now starts a ten-minute wait from the answer", () {
    HaLockState denied(DateTime answered) => HaLockState(
        request: HaRequest(status: HaRequestStatus.denied, answered: answered));
    expect(denied(now.subtract(const Duration(minutes: 3))).cooldownLeftAt(now), const Duration(minutes: 7));
    expect(denied(now.subtract(const Duration(minutes: 10))).cooldownLeftAt(now), isNull);
    expect(HaLockState(request: HaRequest(status: HaRequestStatus.expired, answered: now)).cooldownLeftAt(now), isNull);
  });

  test("a pending request past its expiry is no longer waiting", () {
    final request = HaRequest(status: HaRequestStatus.pending, expires: now.add(const Duration(minutes: 1)));
    expect(request.isWaitingAt(now), isTrue);
    expect(request.isExpiredAt(now), isFalse);
    expect(request.isWaitingAt(now.add(const Duration(minutes: 1))), isFalse);
    expect(request.isExpiredAt(now.add(const Duration(minutes: 1))), isTrue);
  });

  test("minutes round up", () {
    expect(minutesRoundedUp(const Duration(minutes: 6, seconds: 1)), 7);
    expect(minutesRoundedUp(const Duration(minutes: 7)), 7);
    expect(minutesRoundedUp(Duration.zero), 1);
  });

  test("reads today's time, bonus time, categories, allows and where extra time came from", () {
    final state = HaLockState.fromMap({
      "paired": true,
      "kids": true,
      "lock": {"kind": "bedtime", "kinds": ["bedtime", "pause"]},
      "time": {
        "text": "1 h 10 min left today",
        "todayLeft": 70,
        "bonus": 60,
        "bonusLeft": 40,
        "categories": [
          {"id": "games", "name": "Games", "left": 25, "text": "Games: 25 min left", "raised": true,
            "until": ms(DateTime(2026, 10, 26, 17))},
          {"name": ""},
        ],
        "categoryBonuses": [
          {"id": "messaging", "name": "Messaging", "bonus": 15, "bonusLeft": 10, "text": "Messaging: 10 min bonus left"}
        ],
        "origins": [
          {"kind": "bonus", "text": "Bonus +60 · added by Alex in Hearth · 3:21 PM", "at": ms(DateTime(2026, 10, 26, 15, 21))}
        ],
      },
      "allowedUntil": [
        {"group": "video", "name": "Video", "until": ms(DateTime(2026, 10, 26, 19))},
        {"group": "games", "name": "Games", "until": null},
      ],
      "allowEnds": [
        {"app": "com.example.chat", "name": "Chat", "text": "ends when you get home"}
      ],
      "schoolTimeOff": true,
    });
    expect(state.lockKinds, [HaLockKind.bedtime, HaLockKind.pause]);
    expect(state.otherLockKinds, [HaLockKind.pause]);
    final time = state.time!;
    expect(time.text, "1 h 10 min left today");
    expect(time.todayLeft, 70);
    expect(time.bonusLeft, 40);
    expect(time.unlimited, isFalse);
    expect(time.categories.single.raised, isTrue);
    expect(time.categories.single.raisedUntil, DateTime(2026, 10, 26, 17));
    expect(time.categoryBonuses.single.bonusLeft, 10);
    expect(time.origins.single.text, "Bonus +60 · added by Alex in Hearth · 3:21 PM");
    expect(time.hasExtra, isTrue);
    expect(state.allowedUntil.single.name, "Video");
    expect(state.allowEnds.single.app, "com.example.chat");
    expect(state.allowEnds.single.name, "Chat");
    expect(state.schoolTimeOff, isTrue);
  });

  test("an older Home Assistant: no time, no allows, no other kinds", () {
    final state = HaLockState.fromMap({"paired": true, "kids": true, "lock": {"kind": "bedtime"}});
    expect(state.time, isNull);
    expect(state.lockKinds, isEmpty);
    expect(state.allowedUntil, isEmpty);
    expect(state.allowEnds, isEmpty);
    expect(state.schoolTimeOff, isFalse);
    expect(HaTimeView.fromMap({"todayLeft": 45}).hasExtra, isFalse);
  });

  test("app limits and blocks are told apart from pauses, and an askable one may be asked past", () {
    const limit = HaTimeUpGroup("app_limit:chat", "Chat (daily limit reached)", paused: true);
    const block = HaTimeUpGroup("block:com.example.chat", "Chat (blocked)", paused: true);
    const pause = HaTimeUpGroup("pause:app:com.example.chat", "Chat (paused)", paused: true);
    expect(limit.isAppLimit, isTrue);
    expect(block.isBlock, isTrue);
    expect(pause.isAppLimit || pause.isBlock, isFalse);
    expect(const HaLockState(paired: true, kids: true, timeUp: [limit]).canAsk, isFalse);
    final askable = HaLockState.fromMap({
      "paired": true,
      "kids": true,
      "timeUp": [
        {"id": "app_limit:chat", "name": "Chat (daily limit reached)", "paused": {"name": "Chat", "askable": true}}
      ],
    });
    expect(askable.timeUp.single.askable, isTrue);
    expect(askable.canAsk, isTrue);
  });
}
