package com.thesiegs.hearth;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertTrue;

import org.json.JSONObject;
import org.junit.Test;

import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.Map;

/**
 * What the TV shows a kid of today's time beyond the minutes that hold apps: Home Assistant's own lines, bonus time
 * and who gave it, raised limits, allows and their ends, School time off, the lock's every kind, and the time-left
 * heads-up (HaLocks, from what HaAllowance keeps of the state document).
 */
public class HaTimeDetailTest {
    private static final long MIN = 60_000L;

    /** Sam's entry as HaAllowance keeps it from a person document. */
    private static JSONObject kept(String person) throws Exception {
        JSONObject profiles = HaAllowance.profilesFromDocument(new JSONObject("{\"profiles\": {\"user:10\": " + person + "}}"));
        return new JSONObject(profiles.toString()).getJSONObject("user:10");
    }

    private static final String TIME = "{\"today_left\": 70, \"today_minutes\": 120, \"base_minutes\": 60,"
            + " \"bonus\": 60, \"bonus_left\": 40, \"used\": 50, \"unlimited\": null,"
            + " \"text\": \"1 h 10 min left today\","
            + " \"categories\": [{\"id\": \"games\", \"name\": \"Games\", \"limit\": 30, \"limit_today\": 60,"
            + "   \"raised\": true, \"closed\": false, \"until\": \"2026-11-17T17:00:00-08:00\", \"left\": 25, \"used\": 35,"
            + "   \"text\": \"Games: 25 min left\", \"limit_text\": \"Games limit today: 1 h (raised)\","
            + "   \"bonus\": 0, \"bonus_left\": 0}],"
            + " \"category_bonuses\": [{\"id\": \"messaging\", \"name\": \"Messaging\", \"bonus\": 15, \"bonus_left\": 10,"
            + "   \"text\": \"Messaging: 10 min bonus left\"}],"
            + " \"origins\": ["
            + "   {\"kind\": \"bonus\", \"by\": \"Alex\", \"at\": \"2026-11-17T15:21:00-08:00\","
            + "    \"text\": \"Bonus +60 · added by Alex in Hearth · 3:21 PM\", \"ended_at\": null},"
            + "   {\"kind\": \"bonus\", \"at\": \"2026-11-17T14:00:00-08:00\", \"detail\": \"Bonus +15\","
            + "    \"text\": \"Bonus +15 · added in Hearth · 2 PM\", \"ended_at\": \"2026-11-17T14:30:00-08:00\"}]}";

    @Test
    public void todaysTimeComesWithHomeAssistantsOwnWords() throws Exception {
        long now = HaLocks.parseTime("2026-11-17T16:00:00-08:00");
        JSONObject entry = kept("{\"groups\": [{\"id\": \"all\", \"name\": \"Daily time\", \"minutes_left\": 70, \"apps\": []}],"
                + " \"time\": " + TIME + "}");
        Map<String, Object> card = HaLocks.forFlutter(entry, true, true, now);
        @SuppressWarnings("unchecked") Map<String, Object> time = (Map<String, Object>) card.get("time");
        assertEquals("1 h 10 min left today", time.get("text"));
        assertEquals(70, time.get("todayLeft"));
        assertEquals(60, time.get("bonus"));
        assertEquals(40, time.get("bonusLeft"));
        assertNull(time.get("unlimited"));
        @SuppressWarnings("unchecked") List<Map<String, Object>> categories = (List<Map<String, Object>>) time.get("categories");
        assertEquals(1, categories.size());
        assertEquals("Games: 25 min left", categories.get(0).get("text"));
        assertEquals(true, categories.get(0).get("raised"));
        assertEquals(HaLocks.parseTime("2026-11-17T17:00:00-08:00"), categories.get(0).get("until"));
        @SuppressWarnings("unchecked") List<Map<String, Object>> bonuses = (List<Map<String, Object>>) time.get("categoryBonuses");
        assertEquals("Messaging", bonuses.get(0).get("name"));
        assertEquals(10, bonuses.get(0).get("bonusLeft"));
        // The ended one is left out
        @SuppressWarnings("unchecked") List<Map<String, Object>> origins = (List<Map<String, Object>>) time.get("origins");
        assertEquals(1, origins.size());
        assertEquals("Bonus +60 · added by Alex in Hearth · 3:21 PM", origins.get(0).get("text"));
        assertEquals(HaLocks.parseTime("2026-11-17T15:21:00-08:00"), origins.get(0).get("at"));
    }

    @Test
    public void anOlderHomeAssistantsTimeIsReadAsFarAsItGoes() throws Exception {
        Map<String, Object> time = HaLocks.timeForFlutter(new JSONObject("{\"used\": 15, \"today_left\": 45,"
                + " \"categories\": [{\"id\": \"video\", \"name\": \"Video\", \"left\": 20, \"used\": 10}]}"));
        assertNull(time.get("text"));
        assertEquals(45, time.get("todayLeft"));
        assertNull(time.get("bonusLeft"));
        @SuppressWarnings("unchecked") List<Map<String, Object>> categories = (List<Map<String, Object>>) time.get("categories");
        assertEquals(20, categories.get(0).get("left"));
        assertNull(categories.get(0).get("text"));
        assertEquals(false, categories.get(0).get("raised"));
        assertTrue(((List<?>) time.get("origins")).isEmpty());
        assertTrue(((List<?>) time.get("categoryBonuses")).isEmpty());
    }

    @Test
    public void unlimitedSaysItsLine() throws Exception {
        Map<String, Object> time = HaLocks.timeForFlutter(new JSONObject("{\"today_left\": 30, \"text\": \"Unlimited until 6 PM\","
                + " \"unlimited\": {\"until\": \"2026-11-17T18:00:00-08:00\", \"text\": \"Unlimited until 6 PM\"}}"));
        @SuppressWarnings("unchecked") Map<String, Object> unlimited = (Map<String, Object>) time.get("unlimited");
        assertEquals("Unlimited until 6 PM", unlimited.get("text"));
        assertEquals(HaLocks.parseTime("2026-11-17T18:00:00-08:00"), unlimited.get("until"));
    }

    @Test
    public void staleWordsAreNotShown() throws Exception {
        JSONObject entry = kept("{\"groups\": [], \"time\": " + TIME + "}");
        entry.put(HaAllowance.WORD_AT_KEY, 1_000_000L);
        assertTrue(HaLocks.forFlutter(entry, true, true, 1_000_000L + HaAllowance.STALE_AFTER_MS).containsKey("time"));
        assertFalse(HaLocks.forFlutter(entry, true, true, 1_000_000L + HaAllowance.STALE_AFTER_MS + 1).containsKey("time"));
    }

    @Test
    public void allowsTheirEndsAndSchoolTimeOff() throws Exception {
        long now = HaLocks.parseTime("2026-11-17T16:00:00-08:00");
        String today = java.time.Instant.ofEpochMilli(now).atZone(ZoneId.systemDefault()).toLocalDate().toString();
        String yesterday = LocalDate.parse(today).minusDays(1).toString();
        JSONObject entry = kept("{\"groups\": [], \"lifts\": ["
                + "{\"group\": \"video\", \"name\": \"Video\", \"until\": \"2026-11-17T17:00:00-08:00\", \"minutes_after\": 0},"
                + "{\"group\": \"games\", \"name\": \"Games\", \"until\": \"2026-11-17T15:00:00-08:00\", \"minutes_after\": 0},"
                + "{\"group\": \"messaging\", \"name\": \"Messaging\", \"minutes\": 10, \"minutes_after\": 0}],"
                + " \"allow_ends\": [{\"id\": \"a1\", \"app\": \"com.example.chat\", \"group\": null, \"name\": \"Chat\","
                + "   \"until\": \"2026-11-17T21:00:00-08:00\", \"text\": \"ends when you get home\"}],"
                + " \"school_time_off\": [{\"day\": \"" + yesterday + "\"}, {\"day\": \"" + today + "\", \"reason\": \"Snow day\"}]}");
        Map<String, Object> card = HaLocks.forFlutter(entry, true, true, now);
        @SuppressWarnings("unchecked") List<Map<String, Object>> allowed = (List<Map<String, Object>>) card.get("allowedUntil");
        assertEquals(1, allowed.size());
        assertEquals("Video", allowed.get(0).get("name"));
        assertEquals(HaLocks.parseTime("2026-11-17T17:00:00-08:00"), allowed.get(0).get("until"));
        @SuppressWarnings("unchecked") List<Map<String, Object>> ends = (List<Map<String, Object>>) card.get("allowEnds");
        assertEquals("ends when you get home", ends.get(0).get("text"));
        assertEquals("com.example.chat", ends.get(0).get("app"));
        assertEquals("Chat", ends.get(0).get("name"));
        assertEquals(true, card.get("schoolTimeOff"));
        entry.remove(HaAllowance.SCHOOL_OFF_KEY);
        assertEquals(false, HaLocks.forFlutter(entry, true, true, now).get("schoolTimeOff"));
        // An older Home Assistant: none of them
        Map<String, Object> older = HaLocks.forFlutter(kept("{\"groups\": []}"), true, true, now);
        assertTrue(((List<?>) older.get("allowedUntil")).isEmpty());
        assertTrue(((List<?>) older.get("allowEnds")).isEmpty());
        assertFalse(older.containsKey("time"));
    }

    @Test
    public void theLockSaysEverythingThatHolds() throws Exception {
        JSONObject entry = kept("{\"groups\": [], \"locked\": true, \"lock\": {\"by\": [\"schedule\", \"pause\"],"
                + " \"kind\": \"bedtime\", \"kinds\": [\"bedtime\", \"pause\", \"homework\"], \"until\": null}}");
        @SuppressWarnings("unchecked") Map<String, Object> lock = (Map<String, Object>) HaLocks.forFlutter(entry, true, true, 0).get("lock");
        assertEquals("bedtime", lock.get("kind"));
        assertEquals(List.of("bedtime", "pause", "other"), lock.get("kinds"));
    }

    @Test
    public void anAppLimitMaySayItCanBeAskedPast() throws Exception {
        JSONObject entry = kept("{\"groups\": ["
                + "{\"id\": \"app_limit:chat\", \"name\": \"Chat (daily limit reached)\", \"minutes_left\": 0, \"apps\": [\"com.example.chat\"],"
                + " \"paused\": {\"until\": \"2026-11-18T00:00:00-08:00\", \"reason\": \"Daily limit reached\", \"name\": \"Chat\", \"askable\": true}},"
                + "{\"id\": \"block:com.example.toy\", \"name\": \"Toy (blocked)\", \"minutes_left\": 0, \"apps\": [\"com.example.toy\"],"
                + " \"paused\": {\"until\": null, \"reason\": \"Blocked\", \"name\": \"Toy\"}}]}");
        List<Map<String, Object>> timeUp = HaLocks.timeUpGroups(entry);
        @SuppressWarnings("unchecked") Map<String, Object> limit = (Map<String, Object>) timeUp.get(0).get("paused");
        @SuppressWarnings("unchecked") Map<String, Object> block = (Map<String, Object>) timeUp.get(1).get("paused");
        assertEquals(true, limit.get("askable"));
        assertEquals(false, block.get("askable"));
    }

    @Test
    public void theHeadsUpIsForTodaysTimeOrTheCategoryInFrontWhicheverEndsFirst() throws Exception {
        JSONObject entry = kept("{\"groups\": ["
                + "{\"id\": \"all\", \"name\": \"Daily time\", \"minutes_left\": 9, \"apps\": [], \"except\": [\"com.example.music\"]},"
                + "{\"id\": \"games\", \"name\": \"Games\", \"minutes_left\": 4, \"apps\": [\"com.example.game\"]},"
                + "{\"id\": \"video\", \"name\": \"Video\", \"minutes_left\": 30, \"apps\": [\"com.example.tv\"]}]}");
        Map<String, Object> home = HaLocks.timeLeftHeadsUp(entry, null);
        assertEquals("all", home.get("group"));
        assertNull(home.get("name"));
        assertEquals(9, home.get("minutes"));
        assertEquals(10, home.get("mark"));
        Map<String, Object> game = HaLocks.timeLeftHeadsUp(entry, "com.example.game");
        assertEquals("Games", game.get("name"));
        assertEquals(4, game.get("minutes"));
        assertEquals(5, game.get("mark"));
        // Video has more than today's time: today's time ends first
        assertEquals("all", HaLocks.timeLeftHeadsUp(entry, "com.example.tv").get("group"));
        // Music doesn't count in today's time
        assertNull(HaLocks.timeLeftHeadsUp(entry, "com.example.music"));
    }

    @Test
    public void noHeadsUpWithPlentyLeftNoneLeftOrNoLimit() throws Exception {
        assertNull(HaLocks.timeLeftHeadsUp(kept("{\"groups\": [{\"id\": \"all\", \"name\": \"Daily time\", \"minutes_left\": 11, \"apps\": []}]}"), null));
        assertNull(HaLocks.timeLeftHeadsUp(kept("{\"groups\": [{\"id\": \"all\", \"name\": \"Daily time\", \"minutes_left\": 0, \"apps\": []}]}"), null));
        assertNull(HaLocks.timeLeftHeadsUp(kept("{\"groups\": []}"), null));
        assertNull(HaLocks.timeLeftHeadsUp(null, null));
        // A category the app in front isn't in doesn't count
        assertNull(HaLocks.timeLeftHeadsUp(kept("{\"groups\": [{\"id\": \"games\", \"name\": \"Games\", \"minutes_left\": 3,"
                + " \"apps\": [\"com.example.game\"]}]}"), "com.example.tv"));
    }
}
