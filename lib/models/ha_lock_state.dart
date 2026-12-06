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

/// Why a kids profile is held, as the Hearth integration for Home Assistant says it (docs/home-assistant-integration.md,
/// Pause and locks).
enum HaLockKind { bedtime, schoolTime, pause, other }

HaLockKind _kindOf(Object? kind) => switch (kind) {
      "bedtime" => HaLockKind.bedtime,
      "school_time" => HaLockKind.schoolTime,
      "pause" => HaLockKind.pause,
      _ => HaLockKind.other,
    };

enum HaRequestStatus { pending, approved, denied, expired, unknown }

DateTime? _time(Object? ms) => ms is int ? DateTime.fromMillisecondsSinceEpoch(ms) : null;

int? _int(Object? value) => value is int ? value : null;

String? _text(Object? value) => value is String && value.trim().isNotEmpty ? value.trim() : null;

/// A kid's latest request for more time and its answer (docs/home-assistant-integration.md, Ask for more).
class HaRequest {
  final String? id;
  final HaRequestStatus status;

  /// What an adult gave when approved, otherwise what was asked.
  final int? minutes;
  final int? askedMinutes;
  final String? group;
  final DateTime? expires;

  /// When it was answered or expired; null while pending.
  final DateTime? answered;

  const HaRequest({
    this.id,
    required this.status,
    this.minutes,
    this.askedMinutes,
    this.group,
    this.expires,
    this.answered,
  });

  factory HaRequest.fromMap(Map<dynamic, dynamic> map) => HaRequest(
        id: _text(map["id"]),
        status: switch (map["status"]) {
          "pending" => HaRequestStatus.pending,
          "approved" => HaRequestStatus.approved,
          "denied" => HaRequestStatus.denied,
          "expired" => HaRequestStatus.expired,
          _ => HaRequestStatus.unknown,
        },
        minutes: _int(map["minutes"]),
        askedMinutes: _int(map["askedMinutes"]),
        group: _text(map["group"]),
        expires: _time(map["expires"]),
        answered: _time(map["answered"]),
      );

  /// Pending, and not past its expiry by this TV's clock (the integration says expired with its next answer).
  bool isWaitingAt(DateTime now) =>
      status == HaRequestStatus.pending && (expires == null || now.isBefore(expires!));

  /// Pending but past its expiry: no adult answered in time.
  bool isExpiredAt(DateTime now) =>
      status == HaRequestStatus.expired ||
      (status == HaRequestStatus.pending && expires != null && !now.isBefore(expires!));
}

/// A group whose time is up today: its id (for asking for more of it; null from an older Hearth) and name. Or an app
/// or group an adult paused (hearth.pause with an app or group): [paused], with its plain name, reason and end; more
/// time doesn't end it, so there's no asking for it. Hearth's own app limits and blocks come the same way ([isAppLimit],
/// [isBlock]); one Home Assistant marks [askable] may be asked past.
class HaTimeUpGroup {
  final String? id;
  final String name;
  final bool paused;
  final String? pausedName;
  final String? pauseReason;
  final DateTime? pauseUntil;
  final bool askable;

  const HaTimeUpGroup(this.id, this.name,
      {this.paused = false, this.pausedName, this.pauseReason, this.pauseUntil, this.askable = false});

  /// An app's own daily limit, used up today (app_limits.py: `app_limit:<app>`).
  bool get isAppLimit => id?.startsWith("app_limit:") ?? false;

  /// An app an adult blocked (hearth.block_app: `block:<package>`).
  bool get isBlock => id?.startsWith("block:") ?? false;
}

/// A category's time today as Home Assistant shows it (time_view's categories): its line ("Games: 25 min left"), and a
/// limit an adult raised today, until when.
class HaCategoryTime {
  final String? id;
  final String name;
  final int? left;
  final String? text;
  final bool raised;
  final DateTime? raisedUntil;
  final bool closed;
  final int bonus;
  final int bonusLeft;

  const HaCategoryTime(this.name,
      {this.id, this.left, this.text, this.raised = false, this.raisedUntil, this.closed = false, this.bonus = 0,
      this.bonusLeft = 0});
}

/// A category's own bonus today ("Messaging: 10 min bonus left").
class HaCategoryBonus {
  final String? id;
  final String name;
  final int bonus;
  final int bonusLeft;
  final String? text;

  const HaCategoryBonus(this.name, {this.id, this.bonus = 0, this.bonusLeft = 0, this.text});
}

/// Where some of today's extra time came from ("Bonus +60 · added by Alex in Hearth · 3:21 PM").
class HaOrigin {
  final String? kind;
  final String text;
  final DateTime? at;

  const HaOrigin(this.text, {this.kind, this.at});
}

/// Today's time as Home Assistant shows the kid (docs/contracts/time-model.md): its own line ([text]: "1 h 10 min
/// left today", "30 min bonus left", "Unlimited until 6 PM"), the minutes behind it, bonus time, Unlimited, the
/// categories and their bonuses, and where extra time came from. Fields an older Home Assistant doesn't send are null
/// or empty.
class HaTimeView {
  final String? text;
  final int? todayLeft;
  final int? todayMinutes;
  final int bonus;
  final int bonusLeft;
  final bool unlimited;
  final String? unlimitedText;
  final DateTime? unlimitedUntil;
  final List<HaCategoryTime> categories;
  final List<HaCategoryBonus> categoryBonuses;
  final List<HaOrigin> origins;

  const HaTimeView({
    this.text,
    this.todayLeft,
    this.todayMinutes,
    this.bonus = 0,
    this.bonusLeft = 0,
    this.unlimited = false,
    this.unlimitedText,
    this.unlimitedUntil,
    this.categories = const [],
    this.categoryBonuses = const [],
    this.origins = const [],
  });

  factory HaTimeView.fromMap(Map<dynamic, dynamic> map) {
    final unlimited = map["unlimited"];
    final categories = map["categories"];
    final bonuses = map["categoryBonuses"];
    final origins = map["origins"];
    return HaTimeView(
      text: _text(map["text"]),
      todayLeft: _int(map["todayLeft"]),
      todayMinutes: _int(map["todayMinutes"]),
      bonus: _int(map["bonus"]) ?? 0,
      bonusLeft: _int(map["bonusLeft"]) ?? 0,
      unlimited: unlimited is Map,
      unlimitedText: unlimited is Map ? _text(unlimited["text"]) : null,
      unlimitedUntil: unlimited is Map ? _time(unlimited["until"]) : null,
      categories: [
        if (categories is List)
          for (final c in categories)
            if (c is Map && _text(c["name"]) != null)
              HaCategoryTime(
                _text(c["name"])!,
                id: _text(c["id"]),
                left: _int(c["left"]),
                text: _text(c["text"]),
                raised: c["raised"] == true,
                raisedUntil: _time(c["until"]),
                closed: c["closed"] == true,
                bonus: _int(c["bonus"]) ?? 0,
                bonusLeft: _int(c["bonusLeft"]) ?? 0,
              ),
      ],
      categoryBonuses: [
        if (bonuses is List)
          for (final b in bonuses)
            if (b is Map && _text(b["name"]) != null)
              HaCategoryBonus(_text(b["name"])!,
                  id: _text(b["id"]), bonus: _int(b["bonus"]) ?? 0, bonusLeft: _int(b["bonusLeft"]) ?? 0,
                  text: _text(b["text"])),
      ],
      origins: [
        if (origins is List)
          for (final o in origins)
            if (o is Map && _text(o["text"]) != null) HaOrigin(_text(o["text"])!, kind: _text(o["kind"]), at: _time(o["at"])),
      ],
    );
  }

  /// Whether there's anything to say beyond today's minutes: bonus time, Unlimited, a raised limit, a category bonus.
  bool get hasExtra =>
      bonusLeft > 0 || unlimited || categories.any((c) => c.raised) || categoryBonuses.isNotEmpty || origins.isNotEmpty;
}

/// A group an allow (or Unlimited) lifts until [until] ("Games allowed until 5 PM"); [group] "all" is today's time.
class HaAllowedUntil {
  final String? group;
  final String? name;
  final DateTime until;

  const HaAllowedUntil(this.until, {this.group, this.name});
}

/// An allow that ends on a place: its app or group and Home Assistant's words ("ends when you get home").
class HaAllowEnd {
  final String? app;
  final String? group;

  /// What's allowed, in Home Assistant's words (a newer one's): "YouTube"; null for daily time or an older one.
  final String? name;
  final DateTime? until;
  final String text;

  const HaAllowEnd(this.text, {this.app, this.group, this.name, this.until});
}

/// What the Hearth integration last said about the active profile: a family pause, the lock on now, the next bedtime
/// or school time, the latest request for more time and the groups out of time. Without Home Assistant, [none].
class HaLockState {
  /// The integration's cooldown after "not now" before the same kid may ask again (asks.py COOLDOWN).
  static const askCooldown = Duration(minutes: 10);

  /// The amounts a kid can ask for (asks.py AMOUNTS).
  static const askMinutes = [15, 30, 45, 60];

  final bool paired;
  final bool kids;
  final bool paused;
  final String? pauseReason;
  final DateTime? pauseUntil;
  final HaLockKind? lockKind;

  /// Everything that holds the kid now, [lockKind] first (bedtime and a pause, say); empty from an older Hearth.
  final List<HaLockKind> lockKinds;
  final DateTime? lockUntil;
  final HaLockKind? nextLockKind;
  final DateTime? nextLockAt;
  final HaRequest? request;
  final List<HaTimeUpGroup> timeUp;

  /// Minutes left of today's time (All screen time's) as the integration last said; null when not known.
  final int? dayLeft;

  /// Today's time as Home Assistant shows the kid; null without it (or while its word is old).
  final HaTimeView? time;

  /// Groups an allow or Unlimited lifts until a time.
  final List<HaAllowedUntil> allowedUntil;

  /// Allows that end on a place.
  final List<HaAllowEnd> allowEnds;

  /// An adult took today's School time off.
  final bool schoolTimeOff;

  const HaLockState({
    this.paired = false,
    this.kids = false,
    this.paused = false,
    this.pauseReason,
    this.pauseUntil,
    this.lockKind,
    this.lockKinds = const [],
    this.lockUntil,
    this.nextLockKind,
    this.nextLockAt,
    this.request,
    this.timeUp = const [],
    this.dayLeft,
    this.time,
    this.allowedUntil = const [],
    this.allowEnds = const [],
    this.schoolTimeOff = false,
  });

  static const none = HaLockState();

  /// From the Android side's getHaLockState (HaLocks.forFlutter): times are epoch ms.
  factory HaLockState.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) return none;
    final pause = map["pause"];
    final lock = map["lock"];
    final next = map["nextLock"];
    final request = map["request"];
    final timeUp = map["timeUp"];
    final time = map["time"];
    final allowedUntil = map["allowedUntil"];
    final allowEnds = map["allowEnds"];
    return HaLockState(
      paired: map["paired"] == true,
      kids: map["kids"] == true,
      paused: pause is Map,
      pauseReason: pause is Map ? _text(pause["reason"]) : null,
      pauseUntil: pause is Map ? _time(pause["until"]) : null,
      lockKind: lock is Map ? _kindOf(lock["kind"]) : null,
      lockKinds: [
        if (lock is Map && lock["kinds"] is List)
          for (final kind in lock["kinds"] as List) _kindOf(kind),
      ],
      lockUntil: lock is Map ? _time(lock["until"]) : null,
      nextLockKind: next is Map ? _kindOf(next["kind"]) : null,
      nextLockAt: next is Map ? _time(next["at"]) : null,
      request: request is Map ? HaRequest.fromMap(request) : null,
      dayLeft: _int(map["dayLeft"]),
      time: time is Map ? HaTimeView.fromMap(time) : null,
      allowedUntil: [
        if (allowedUntil is List)
          for (final a in allowedUntil)
            if (a is Map && _time(a["until"]) != null)
              HaAllowedUntil(_time(a["until"])!, group: _text(a["group"]), name: _text(a["name"])),
      ],
      allowEnds: [
        if (allowEnds is List)
          for (final a in allowEnds)
            if (a is Map && _text(a["text"]) != null)
              HaAllowEnd(_text(a["text"])!,
                  app: _text(a["app"]), group: _text(a["group"]), name: _text(a["name"]), until: _time(a["until"])),
      ],
      schoolTimeOff: map["schoolTimeOff"] == true,
      timeUp: [
        if (timeUp is List)
          for (final group in timeUp)
            if (group is Map && _text(group["name"]) != null)
              HaTimeUpGroup(
                _text(group["id"]),
                _text(group["name"])!,
                paused: group["paused"] is Map,
                pausedName: group["paused"] is Map ? _text(group["paused"]["name"]) : null,
                pauseReason: group["paused"] is Map ? _text(group["paused"]["reason"]) : null,
                pauseUntil: group["paused"] is Map ? _time(group["paused"]["until"]) : null,
                askable: group["paused"] is Map && group["paused"]["askable"] == true,
              ),
      ],
    );
  }

  /// Whether the kid may ask for more time here at all: a kids profile on a paired TV, with time up and nothing more
  /// holding it (more time doesn't end a pause, a bedtime or a school time).
  /// An app limit Home Assistant marks askable may be asked past too.
  bool get canAsk => paired && kids && !paused && lockKind == null && timeUp.any((g) => !g.paused || g.askable);

  /// The other things holding the kid besides [lockKind] (a pause during bedtime, say).
  List<HaLockKind> get otherLockKinds => [
        for (final kind in lockKinds)
          if (kind != lockKind) kind,
      ];

  /// The adult's pause of the held group or app, when that's what holds it (by its name as the TV was told).
  HaTimeUpGroup? pauseOf(String? heldName) {
    for (final group in timeUp) {
      if (group.paused && group.name == heldName) return group;
    }
    return null;
  }

  /// The group an ask names: always "all". A kid asks for bonus time, which adds to today's time and may be spent on
  /// anything (past a category's cap too), so an ask never names a category (docs/contracts/time-model.md).
  /// [heldName] is kept for callers; it no longer changes the answer.
  String askGroupFor(String? heldName) => "all";

  /// Whether [heldName] is a category (Games, say) that reached its cap while today's time still has minutes left:
  /// "Games are done for today · 40 min left for other things".
  bool categoryDone(String? heldName) {
    if (heldName == null || (dayLeft ?? 0) <= 0) return false;
    if (timeUp.any((g) => g.id == "all")) return false;
    return timeUp.any((g) => g.name == heldName && g.id != null && g.id != "all" && !g.paused);
  }

  /// How long until the kid may ask again after an adult's "not now" (null: they may ask).
  Duration? cooldownLeftAt(DateTime now) {
    final r = request;
    if (r == null || r.status != HaRequestStatus.denied || r.answered == null) return null;
    final left = r.answered!.add(askCooldown).difference(now);
    return left > Duration.zero ? left : null;
  }
}

/// Whole minutes in [d], rounded up (at least 1), for "in 7 min".
int minutesRoundedUp(Duration d) => d.inSeconds <= 0 ? 1 : ((d.inSeconds + 59) ~/ 60).clamp(1, 1 << 30);
