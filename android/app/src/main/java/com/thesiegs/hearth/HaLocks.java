package com.thesiegs.hearth;

import org.json.JSONArray;
import org.json.JSONObject;

import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;

/**
 * What the Hearth integration says about a kids profile's locks (docs/home-assistant-integration.md, Pause and locks,
 * Ask for more): a family pause {until, reason}, the lock on now {kind, until}, the next bedtime or school time
 * {at, kind}, and the latest request for more time. They come in each profile's state document and are kept with its
 * allowance (HaAllowance, under {@link HaAllowance#LOCKS_KEY}); this reads them for Flutter's time's up card and for
 * the bedtime heads-up. Times come as ISO 8601 with an offset and go on as epoch ms.
 */
final class HaLocks {
    /** Minutes before a bedtime or school time that a heads-up shows, the first one first. */
    static final int[] HEADS_UP_MINUTES = {15, 5};
    /** Minutes left of today's time (or of the category in front, when that ends first) that a heads-up shows at. */
    static final int[] TIME_LEFT_MINUTES = {10, 5};
    /** The newest of today's origins of extra time the detail shows ("Bonus +30 · added by Alex in Hearth · 3:05 PM"). */
    static final int MAX_ORIGINS = 5;

    private HaLocks() {
    }

    /** An ISO 8601 date-time with an offset ("2026-10-26T19:00:00-05:00") as epoch ms; null when it isn't one. */
    static Long parseTime(String iso) {
        if (iso == null || iso.trim().isEmpty() || "null".equals(iso)) return null;
        try {
            return OffsetDateTime.parse(iso.trim()).toInstant().toEpochMilli();
        } catch (DateTimeParseException e) {
            return null;
        }
    }

    /** The profile entry's kept lock fields (none: an empty object). */
    static JSONObject locksOf(JSONObject entry) {
        JSONObject locks = entry != null ? entry.optJSONObject(HaAllowance.LOCKS_KEY) : null;
        return locks != null ? locks : new JSONObject();
    }

    /**
     * What Flutter's time's up card shows for the profile at [now]: {paired, kids, pause: {reason, until}, lock:
     * {kind, kinds, until}, nextLock: {kind, at}, request: {id, status, minutes, askedMinutes, group, expires,
     * answered}, timeUp: [{id, name} of the groups out of time today], dayLeft: minutes left of today's time (All screen
     * time's; null: not known), time: today's time as Home Assistant shows it ({@link #timeForFlutter}; only while its
     * word is fresh), allowedUntil: [{group, name, until}] (an allow or Unlimited lifting a group until then),
     * allowEnds: [{app, group, until, text}] (an allow that ends on a place), schoolTimeOff: School time taken off
     * today}; times are epoch ms (null: not known). A pause or next lock that's over is left out.
     */
    static Map<String, Object> forFlutter(JSONObject entry, boolean paired, boolean kids, long now) {
        Map<String, Object> out = new HashMap<>();
        out.put("paired", paired);
        out.put("kids", kids);
        JSONObject locks = locksOf(entry);
        JSONObject pause = locks.optJSONObject("pause");
        if (pause != null) {
            Long until = parseTime(pause.optString("until", null));
            if (until == null || until > now) {
                Map<String, Object> map = new HashMap<>();
                map.put("reason", text(pause, "reason"));
                map.put("until", until);
                out.put("pause", map);
            }
        }
        JSONObject lock = locks.optJSONObject("lock");
        if (lock != null) {
            Map<String, Object> map = new HashMap<>();
            map.put("kind", kindOf(lock.optString("kind", "other")));
            // Everything that holds the kid now (bedtime and a pause, say), the first one first
            List<String> kinds = new ArrayList<>();
            JSONArray all = lock.optJSONArray("kinds");
            for (int i = 0; all != null && i < all.length(); i++) {
                String kind = kindOf(all.optString(i, ""));
                if (!kinds.contains(kind)) kinds.add(kind);
            }
            map.put("kinds", kinds);
            map.put("until", parseTime(lock.optString("until", null)));
            out.put("lock", map);
        }
        JSONObject next = locks.optJSONObject("next_lock");
        Long at = next != null ? parseTime(next.optString("at", null)) : null;
        if (at != null && at > now) {
            Map<String, Object> map = new HashMap<>();
            map.put("kind", kindOf(next.optString("kind", "bedtime")));
            map.put("at", at);
            out.put("nextLock", map);
        }
        JSONObject request = locks.optJSONObject("request");
        if (request != null) out.put("request", requestForFlutter(request));
        out.put("timeUp", timeUpGroups(entry));
        out.put("dayLeft", entry != null && entry.has(HaAllowance.DAY_LEFT_KEY) && !entry.isNull(HaAllowance.DAY_LEFT_KEY)
                ? Integer.valueOf(entry.optInt(HaAllowance.DAY_LEFT_KEY)) : null);
        JSONObject time = entry != null ? entry.optJSONObject(HaAllowance.TIME_KEY) : null;
        // Home Assistant's own words only while they're fresh: quiet for a while, its minutes are counted down here
        boolean fresh = entry != null && (!entry.has(HaAllowance.WORD_AT_KEY)
                || now - entry.optLong(HaAllowance.WORD_AT_KEY, now) <= HaAllowance.STALE_AFTER_MS);
        if (time != null && fresh) out.put("time", timeForFlutter(time));
        out.put("allowedUntil", allowedUntil(entry, now));
        out.put("allowEnds", allowEnds(entry, now));
        out.put("schoolTimeOff", schoolTimeOff(entry, now));
        return out;
    }

    /**
     * Today's time as Home Assistant shows the kid (household.py time_view), for the home's time left and its detail:
     * {text, todayLeft, todayMinutes, bonus, bonusLeft, unlimited: {text, until} | null, categories: [{id, name, left,
     * text, limitText, raised, until, closed, bonus, bonusLeft}], categoryBonuses: [{id, name, bonus, bonusLeft, text}],
     * origins: [{kind, text, at}] (the newest few that weren't ended)}. A field an older Home Assistant doesn't send is
     * null (numbers) or empty (lists).
     */
    static Map<String, Object> timeForFlutter(JSONObject time) {
        Map<String, Object> out = new HashMap<>();
        out.put("text", text(time, "text"));
        out.put("todayLeft", number(time, "today_left"));
        out.put("todayMinutes", number(time, "today_minutes"));
        out.put("bonus", number(time, "bonus"));
        out.put("bonusLeft", number(time, "bonus_left"));
        JSONObject unlimited = time.optJSONObject("unlimited");
        if (unlimited != null) {
            Map<String, Object> map = new HashMap<>();
            map.put("text", text(unlimited, "text"));
            map.put("until", parseTime(unlimited.optString("until", null)));
            out.put("unlimited", map);
        }
        List<Map<String, Object>> categories = new ArrayList<>();
        JSONArray list = time.optJSONArray("categories");
        for (int i = 0; list != null && i < list.length(); i++) {
            JSONObject category = list.optJSONObject(i);
            if (category == null || text(category, "name") == null) continue;
            Map<String, Object> map = new HashMap<>();
            map.put("id", text(category, "id"));
            map.put("name", text(category, "name"));
            map.put("left", number(category, "left"));
            map.put("text", text(category, "text"));
            map.put("limitText", text(category, "limit_text"));
            map.put("raised", category.optBoolean("raised", false));
            map.put("until", parseTime(category.optString("until", null)));
            map.put("closed", category.optBoolean("closed", false));
            map.put("bonus", number(category, "bonus"));
            map.put("bonusLeft", number(category, "bonus_left"));
            categories.add(map);
        }
        out.put("categories", categories);
        List<Map<String, Object>> bonuses = new ArrayList<>();
        list = time.optJSONArray("category_bonuses");
        for (int i = 0; list != null && i < list.length(); i++) {
            JSONObject bonus = list.optJSONObject(i);
            if (bonus == null || text(bonus, "name") == null) continue;
            Map<String, Object> map = new HashMap<>();
            map.put("id", text(bonus, "id"));
            map.put("name", text(bonus, "name"));
            map.put("bonus", number(bonus, "bonus"));
            map.put("bonusLeft", number(bonus, "bonus_left"));
            map.put("text", text(bonus, "text"));
            bonuses.add(map);
        }
        out.put("categoryBonuses", bonuses);
        List<Map<String, Object>> origins = new ArrayList<>();
        list = time.optJSONArray("origins");
        // Newest first as Home Assistant lists them; one an adult ended is gone
        for (int i = 0; list != null && i < list.length() && origins.size() < MAX_ORIGINS; i++) {
            JSONObject origin = list.optJSONObject(i);
            if (origin == null || text(origin, "ended_at") != null) continue;
            String said = text(origin, "text");
            if (said == null) said = text(origin, "detail");
            if (said == null) continue;
            Map<String, Object> map = new HashMap<>();
            map.put("kind", text(origin, "kind"));
            map.put("text", said);
            map.put("at", parseTime(origin.optString("at", null)));
            origins.add(map);
        }
        out.put("origins", origins);
        return out;
    }

    /** The groups an allow or Unlimited lifts until a time that's still to come, [{group, name, until}] (the lifts). */
    static List<Map<String, Object>> allowedUntil(JSONObject entry, long now) {
        List<Map<String, Object>> out = new ArrayList<>();
        JSONArray lifts = entry != null ? entry.optJSONArray(HaAllowance.LIFTS_KEY) : null;
        for (int i = 0; lifts != null && i < lifts.length(); i++) {
            JSONObject lift = lifts.optJSONObject(i);
            Long until = lift != null ? parseTime(lift.optString("until", null)) : null;
            if (until == null || until <= now) continue;
            Map<String, Object> map = new HashMap<>();
            map.put("group", text(lift, "group"));
            map.put("name", text(lift, "name"));
            map.put("until", until);
            out.add(map);
        }
        return out;
    }

    /** The kid's allows that end on a place, [{app, group, name, until, text: "ends when you get home"}], while they last. */
    static List<Map<String, Object>> allowEnds(JSONObject entry, long now) {
        List<Map<String, Object>> out = new ArrayList<>();
        JSONArray ends = entry != null ? entry.optJSONArray(HaAllowance.ALLOW_ENDS_KEY) : null;
        for (int i = 0; ends != null && i < ends.length(); i++) {
            JSONObject end = ends.optJSONObject(i);
            if (end == null || text(end, "text") == null) continue;
            Long until = parseTime(end.optString("until", null));
            if (until != null && until <= now) continue;
            Map<String, Object> map = new HashMap<>();
            map.put("app", text(end, "app"));
            map.put("group", text(end, "group"));
            // What's allowed in Home Assistant's words (a newer one's); the TV's own app list otherwise
            map.put("name", text(end, "name"));
            map.put("until", until);
            map.put("text", text(end, "text"));
            out.add(map);
        }
        return out;
    }

    /** Whether an adult took today's School time off (a newer Home Assistant's "school_time_off" naming today). */
    static boolean schoolTimeOff(JSONObject entry, long now) {
        JSONArray offs = entry != null ? entry.optJSONArray(HaAllowance.SCHOOL_OFF_KEY) : null;
        String today = Instant.ofEpochMilli(now).atZone(ZoneId.systemDefault()).toLocalDate().toString();
        for (int i = 0; offs != null && i < offs.length(); i++) {
            JSONObject off = offs.optJSONObject(i);
            if (off != null && today.equals(off.optString("day", ""))) return true;
        }
        return false;
    }

    /**
     * The time-left heads-up due for the app in front ([frontApp]; null or Hearth's home: today's time alone): of
     * today's time and the category holding that app, the one with the fewest minutes left, when that's
     * {@link #TIME_LEFT_MINUTES} or fewer and not none: {group, name (null for today's time), minutes, mark}. Null when
     * none is due. Today's time doesn't count for an app it spares (an allowed app, music outside it).
     */
    static Map<String, Object> timeLeftHeadsUp(JSONObject entry, String frontApp) {
        JSONArray groups = entry != null ? entry.optJSONArray(HaAllowance.GROUPS_KEY) : null;
        JSONObject least = null;
        for (int i = 0; groups != null && i < groups.length(); i++) {
            JSONObject group = groups.optJSONObject(i);
            if (group == null || group.isNull("minutes_left")) continue;
            boolean all = HaAllowance.ALL_GROUP.equals(group.optString("id"));
            Set<String> apps = strings(group.optJSONArray(all ? "except" : "apps"));
            boolean counts = all ? frontApp == null || !apps.contains(frontApp)
                    : frontApp != null && apps.contains(frontApp);
            if (!counts) continue;
            if (least == null || group.optInt("minutes_left") < least.optInt("minutes_left")) least = group;
        }
        if (least == null) return null;
        int left = least.optInt("minutes_left");
        if (left <= 0 || left > TIME_LEFT_MINUTES[0]) return null;
        int mark = TIME_LEFT_MINUTES[0];
        for (int minutes : TIME_LEFT_MINUTES) {
            if (left <= minutes) mark = minutes;
        }
        boolean all = HaAllowance.ALL_GROUP.equals(least.optString("id"));
        Map<String, Object> out = new HashMap<>();
        out.put("group", least.optString("id"));
        out.put("name", all ? null : text(least, "name"));
        out.put("minutes", left);
        out.put("mark", mark);
        return out;
    }

    private static Set<String> strings(JSONArray list) {
        Set<String> out = new HashSet<>();
        for (int i = 0; list != null && i < list.length(); i++) out.add(list.optString(i, ""));
        return out;
    }

    private static Integer number(JSONObject object, String key) {
        if (!object.has(key) || object.isNull(key)) return null;
        Object value = object.opt(key);
        return value instanceof Number ? Integer.valueOf(Math.max(0, ((Number) value).intValue())) : null;
    }

    /** An ask's answer or a state document's request, for Flutter (times as epoch ms). */
    static Map<String, Object> requestForFlutter(JSONObject request) {
        Map<String, Object> map = new HashMap<>();
        map.put("id", text(request, "id"));
        map.put("status", text(request, "status"));
        map.put("minutes", request.isNull("minutes") ? null : request.optInt("minutes"));
        map.put("askedMinutes", request.isNull("asked_minutes") ? null : request.optInt("asked_minutes"));
        map.put("group", text(request, "group"));
        map.put("expires", parseTime(request.optString("expires", null)));
        map.put("answered", parseTime(request.optString("answered", null)));
        return map;
    }

    /**
     * The profile's groups out of time today, [{id, name}] (All screen time's included), as the document listed them;
     * from what an older Hearth kept, the names alone (id null).
     */
    static List<Map<String, Object>> timeUpGroups(JSONObject entry) {
        List<Map<String, Object>> groups = new ArrayList<>();
        JSONArray kept = entry != null ? entry.optJSONArray(HaAllowance.TIME_UP_GROUPS_KEY) : null;
        if (kept != null) {
            for (int i = 0; i < kept.length(); i++) {
                JSONObject group = kept.optJSONObject(i);
                String name = group != null ? text(group, "name") : null;
                if (name == null) continue;
                Map<String, Object> map = new HashMap<>();
                map.put("id", text(group, "id"));
                map.put("name", name);
                JSONObject paused = group.optJSONObject("paused");
                if (paused != null) {
                    // An adult paused it: the card says so, until when, and offers no ask
                    Map<String, Object> pause = new HashMap<>();
                    pause.put("name", text(paused, "name"));
                    pause.put("reason", text(paused, "reason"));
                    pause.put("until", parseTime(paused.optString("until", null)));
                    // An app limit or block Home Assistant lets the kid ask past (a newer Home Assistant says so)
                    pause.put("askable", paused.optBoolean("askable", false));
                    map.put("paused", pause);
                }
                groups.add(map);
            }
            return groups;
        }
        TreeSet<String> names = new TreeSet<>();
        JSONObject held = entry != null ? entry.optJSONObject("out_of_time") : null;
        for (Iterator<String> keys = held != null ? held.keys() : Collections.emptyIterator(); keys.hasNext(); ) {
            String name = held.optString(keys.next(), "");
            if (!name.trim().isEmpty()) names.add(name.trim());
        }
        String all = entry != null && !entry.isNull("all_out_of_time") ? entry.optString("all_out_of_time", "") : "";
        if (!all.trim().isEmpty()) names.add(all.trim());
        for (String name : names) {
            Map<String, Object> map = new HashMap<>();
            map.put("id", null);
            map.put("name", name);
            groups.add(map);
        }
        return groups;
    }

    /** The next bedtime or school time's start (epoch ms), or null when none is coming. */
    static Long nextLockAt(JSONObject entry, long now) {
        JSONObject next = locksOf(entry).optJSONObject("next_lock");
        Long at = next != null ? parseTime(next.optString("at", null)) : null;
        return at != null && at > now ? at : null;
    }

    /** The next lock's kind: bedtime or school_time. */
    static String nextLockKind(JSONObject entry) {
        JSONObject next = locksOf(entry).optJSONObject("next_lock");
        return kindOf(next != null ? next.optString("kind", "bedtime") : "bedtime");
    }

    /**
     * Which heads-up is due at [now] for a lock at [at]: 15 from 15 minutes before until 5 minutes before, 5 from then
     * until it starts, 0 otherwise. A heads-up missed at its moment (the TV was asleep, the answer came late) still
     * shows while its stretch lasts, with the minutes actually left.
     */
    static int headsUpMark(long at, long now) {
        for (int i = 0; i < HEADS_UP_MINUTES.length; i++) {
            long from = at - HEADS_UP_MINUTES[i] * 60_000L;
            long to = i + 1 < HEADS_UP_MINUTES.length ? at - HEADS_UP_MINUTES[i + 1] * 60_000L : at;
            if (now >= from && now < to) return HEADS_UP_MINUTES[i];
        }
        return 0;
    }

    /** When the next heads-up after [now] is due for a lock at [at] (epoch ms), or -1 when there's none to come. */
    static long nextHeadsUpAt(long at, long now) {
        for (int minutes : HEADS_UP_MINUTES) {
            long due = at - minutes * 60_000L;
            if (due > now) return due;
        }
        return -1;
    }

    /** Whole minutes until [at], rounded up (a heads-up at 14:10 left says 15). */
    static int minutesUntil(long at, long now) {
        return (int) Math.max(1, (at - now + 59_999) / 60_000);
    }

    private static String kindOf(String kind) {
        switch (kind == null ? "" : kind) {
            case "bedtime":
            case "school_time":
            case "pause":
                return kind;
            default:
                return "other";
        }
    }

    private static String text(JSONObject object, String key) {
        if (object.isNull(key)) return null;
        String value = object.optString(key, "").trim();
        return value.isEmpty() ? null : value;
    }
}
