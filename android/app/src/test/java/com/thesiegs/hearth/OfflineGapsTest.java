package com.thesiegs.hearth;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertSame;
import static org.junit.Assert.assertTrue;

import org.json.JSONArray;
import org.json.JSONObject;
import org.junit.Test;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.HashMap;
import java.util.Map;

/**
 * A TV paired with Home Assistant that hears nothing from it for a long while (the gaps in Hearth's
 * docs/contracts/hearth-tv.md, "Without Home Assistant"): a lock with no end doesn't hold for good, the household's
 * other TVs' time counts against the last word, a third day doesn't reuse the second day's minutes blindly, bedtime
 * comes every night, and a Home Assistant whose Hearth integration was removed is told apart (an adult is then asked
 * whether to unpair: HaUnpairAskTest).
 */
public class OfflineGapsTest {
    private static final String GAME = "com.example.game";
    private static final String VIDEO = "com.example.video";
    private static final long MINUTE = 60_000L;
    private static final long HOUR = 60 * MINUTE;

    /** A local time on the TV's own clock (the day is the TV's local day, whatever zone the tests run in). */
    private static long local(int year, int month, int day, int hour, int minute) {
        return LocalDateTime.of(year, month, day, hour, minute).atZone(ZoneId.systemDefault()).toInstant()
                .toEpochMilli();
    }

    private static String iso(long ms) {
        return java.time.Instant.ofEpochMilli(ms).atZone(ZoneId.systemDefault()).toOffsetDateTime().toString();
    }

    private static JSONObject group(String id, int left, String... apps) throws Exception {
        JSONArray list = new JSONArray();
        for (String app : apps) list.put(app);
        return new JSONObject().put("id", id).put("name", id).put("minutes_left", left).put("apps", list);
    }

    // ---- Minutes are shared between TVs while Home Assistant is away ----

    /** Home Assistant's word: 30 minutes of Games left; this TV had 10 minutes of the game in front, the other 20. */
    private static JSONObject gamesEntry() throws Exception {
        return new JSONObject().put("youtube_minutes_left", JSONObject.NULL).put("out_of_time", new JSONObject())
                .put(HaAllowance.GROUPS_KEY, new JSONArray().put(group("games", 30, GAME)))
                .put(HaAllowance.FRONT_AT_KEY, new JSONObject().put(GAME, 10 * MINUTE))
                .put(HaAllowance.OTHERS_AT_KEY, new JSONObject().put(GAME, 20 * MINUTE));
    }

    private static Map<String, Long> ms(String app, long value) {
        Map<String, Long> out = new HashMap<>();
        out.put(app, value);
        return out;
    }

    @Test
    public void theOtherTvsTimeSinceTheWordCountsAgainstIt() throws Exception {
        JSONObject entry = gamesEntry();
        // Since the word: 10 more minutes here, 25 more on the other TV. 35 of the 30 left are gone
        Map<String, Long> front = HaAllowance.withOtherTvs(entry, ms(GAME, 20 * MINUTE), ms(GAME, 45 * MINUTE));
        assertEquals(Long.valueOf(45 * MINUTE), front.get(GAME));
        JSONObject counted = HaAllowance.staleCountdown(entry, front);
        assertEquals("Each TV counts only its own time: two TVs each spend the whole remainder",
                "games", HaAllowance.valuesOf(counted, null, 0).timeUpGroup(GAME, 0));
        // This TV's own 10 minutes alone leave the game open, as before
        assertNull(HaAllowance.valuesOf(HaAllowance.staleCountdown(entry, ms(GAME, 20 * MINUTE)), null, 0)
                .timeUpGroup(GAME, 0));
    }

    @Test
    public void theOtherTvsTimeBeforeTheWordIsNotCountedAgain() throws Exception {
        JSONObject entry = gamesEntry();
        // Nothing new on the other TV (Home Assistant's minutes left already had its 20)
        Map<String, Long> own = ms(GAME, 20 * MINUTE);
        assertEquals(own, HaAllowance.withOtherTvs(entry, own, ms(GAME, 20 * MINUTE)));
        // An app only the other TV had in front counts too
        Map<String, Long> both = HaAllowance.withOtherTvs(entry, own, ms(VIDEO, 5 * MINUTE));
        assertEquals(Long.valueOf(5 * MINUTE), both.get(VIDEO));
        assertEquals(Long.valueOf(20 * MINUTE), both.get(GAME));
        // An entry kept by an older Hearth has no snapshot of the others: their whole day isn't taken off at once
        entry.remove(HaAllowance.OTHERS_AT_KEY);
        assertSame(own, HaAllowance.withOtherTvs(entry, own, ms(GAME, 45 * MINUTE)));
    }

    @Test
    public void aNewDayCountsTheOtherTvsTimeFromItsStart() throws Exception {
        long word = local(2026, 11, 16, 19, 30);
        JSONObject entry = new JSONObject().put("out_of_time", new JSONObject())
                .put(HaAllowance.GROUPS_KEY, new JSONArray().put(group("games", 0, GAME)))
                .put(HaAllowance.WORD_AT_KEY, word)
                .put(HaAllowance.TOMORROW_KEY, new JSONObject().put("date", "2026-11-17")
                        .put("groups", new JSONArray().put(new JSONObject().put("id", "games").put("minutes", 30))));
        JSONObject carried = HaAllowance.carriedOver(entry, local(2026, 11, 17, 10, 0));
        // 20 minutes here and 15 on the other TV today: the new day's 30 are gone
        Map<String, Long> front = HaAllowance.withOtherTvs(carried, ms(GAME, 20 * MINUTE), ms(GAME, 15 * MINUTE));
        assertEquals("games", HaAllowance.valuesOf(HaAllowance.staleCountdown(carried, front), null, 0)
                .timeUpGroup(GAME, 0));
    }

    @Test
    public void aKidHomeAssistantLimitsSharesItsMinutesWithTheOtherTvs() {
        // Hearth's own rules: as ever
        assertTrue(HouseholdUsage.shared(true, false, false));
        // Paired, no own rules: only what Home Assistant limits (never an adult's time)
        assertTrue("A paired TV's minutes never reach the other TVs", HouseholdUsage.shared(false, true, true));
        assertFalse(HouseholdUsage.shared(false, true, false));
        assertFalse(HouseholdUsage.shared(false, false, true));
    }

    // ---- A lock with no end doesn't hold for good ----

    private static JSONObject openLock(long word) throws Exception {
        JSONObject locks = new JSONObject().put("lock", new JSONObject().put("kind", "other")
                .put("by", new JSONArray().put("switch.grounded")).put("until", JSONObject.NULL));
        return new JSONObject().put("schedule_locked", true).put(HaAllowance.LOCKS_KEY, locks)
                .put(HaAllowance.WORD_AT_KEY, word);
    }

    @Test
    public void aLockWithNoEndHoldsForADayWithoutHomeAssistant() throws Exception {
        long word = local(2026, 11, 16, 19, 30);
        JSONObject entry = openLock(word);
        long morning = local(2026, 11, 17, 10, 0);
        JSONObject carried = HaAllowance.carriedOver(entry, morning);
        assertTrue(Allowance.lockedNow(carried, morning));
        assertTrue(HaAllowance.valuesOf(carried, null, morning).scheduleLocked);
        // A day after the word and still nothing from Home Assistant: it doesn't hold the TV for good
        long later = word + HaAllowance.OPEN_HOLD_MS + MINUTE;
        JSONObject after = HaAllowance.carriedOver(entry, later);
        assertFalse("A lock with no end holds for days with Home Assistant gone",
                Allowance.lockedNow(after, later));
        assertFalse(HaAllowance.valuesOf(after, null, later).scheduleLocked);
    }

    @Test
    public void aLockWithItsEndIsUntouched() throws Exception {
        long word = local(2026, 11, 16, 19, 30);
        JSONObject entry = openLock(word);
        long until = word + 3 * HaAllowance.OPEN_HOLD_MS;
        entry.getJSONObject(HaAllowance.LOCKS_KEY).getJSONObject("lock").put("until", iso(until));
        long later = word + 2 * HaAllowance.OPEN_HOLD_MS;
        assertTrue(Allowance.lockedNow(HaAllowance.carriedOver(entry, later), later));
    }

    @Test
    public void aNextLockWithNoEndTheTvStartedHoldsForADay() throws Exception {
        long word = local(2026, 11, 16, 7, 0);
        long at = local(2026, 11, 16, 8, 0);
        JSONObject locks = new JSONObject().put("next_lock", new JSONObject().put("at", iso(at))
                .put("by", "switch.school").put("kind", "school_time"));
        JSONObject entry = new JSONObject().put("schedule_locked", false).put(HaAllowance.LOCKS_KEY, locks)
                .put(HaAllowance.WORD_AT_KEY, word);
        long night = local(2026, 11, 17, 1, 0);
        assertTrue(Allowance.lockedNow(HaAllowance.carriedOver(entry, night), night));
        long later = at + HaAllowance.OPEN_HOLD_MS + MINUTE;
        assertFalse("School time with no end holds for days with Home Assistant gone",
                Allowance.lockedNow(HaAllowance.carriedOver(entry, later), later));
    }

    // ---- A third day and later ----

    /** The word came on [wordDay] with these base minutes, and named [tomorrowMinutes] for the day after. */
    private static JSONObject twoDays(LocalDate wordDay, int todayAll, int todayGames, int tomorrowAll,
            int tomorrowGames) throws Exception {
        return new JSONObject().put("out_of_time", new JSONObject())
                .put(HaAllowance.GROUPS_KEY, new JSONArray()
                        .put(new JSONObject().put("id", "all").put("name", "Daily time").put("minutes_left", 5)
                                .put("apps", new JSONArray()))
                        .put(group("games", 0, GAME)))
                .put(HaAllowance.WORD_AT_KEY, wordDay.atTime(19, 30).atZone(ZoneId.systemDefault()).toInstant()
                        .toEpochMilli())
                .put(HaAllowance.BASE_KEY, new JSONObject().put("all", todayAll).put("games", todayGames))
                .put(HaAllowance.TOMORROW_KEY, new JSONObject().put("date", wordDay.plusDays(1).toString())
                        .put("groups", new JSONArray()
                                .put(new JSONObject().put("id", "all").put("minutes", tomorrowAll))
                                .put(new JSONObject().put("id", "games").put("minutes", tomorrowGames))));
    }

    private static int minutes(JSONObject carried, String id) throws Exception {
        JSONArray groups = carried.getJSONArray(HaAllowance.GROUPS_KEY);
        for (int i = 0; i < groups.length(); i++) {
            if (id.equals(groups.getJSONObject(i).getString("id"))) return groups.getJSONObject(i).getInt("minutes_left");
        }
        throw new AssertionError("no group " + id);
    }

    private static JSONObject on(JSONObject entry, LocalDate day) {
        return HaAllowance.carriedOver(entry, day.atTime(12, 0).atZone(ZoneId.systemDefault()).toInstant()
                .toEpochMilli());
    }

    @Test
    public void aLaterDayLikeTheWordsOwnTakesThatDaysMinutes() throws Exception {
        // The word came on a Sunday (120 and 90 minutes) and named Monday's (60 and 30)
        LocalDate sunday = LocalDate.of(2026, 11, 15);
        JSONObject entry = twoDays(sunday, 120, 90, 60, 30);
        // Monday is tomorrow's own day; Tuesday is a weekday like it
        assertEquals(60, minutes(on(entry, sunday.plusDays(1)), "all"));
        assertEquals(60, minutes(on(entry, sunday.plusDays(2)), "all"));
        assertEquals(30, minutes(on(entry, sunday.plusDays(2)), "games"));
        // Saturday is a weekend day like the Sunday the word came on: not a school day's minutes
        JSONObject saturday = on(entry, sunday.plusDays(6));
        assertEquals("Day 3 onward gets day 2's minutes whatever kind of day it is", 120, minutes(saturday, "all"));
        assertEquals(90, minutes(saturday, "games"));
        assertEquals(120, saturday.getInt(HaAllowance.DAY_LEFT_KEY));
    }

    @Test
    public void aLaterDayLikeNeitherTakesTheFewer() throws Exception {
        // The word came on a Tuesday (60 and 45) and named Wednesday's (90 and 20): Saturday is like neither
        LocalDate tuesday = LocalDate.of(2026, 11, 17);
        JSONObject saturday = on(twoDays(tuesday, 60, 45, 90, 20), tuesday.plusDays(4));
        assertEquals(60, minutes(saturday, "all"));
        assertEquals(20, minutes(saturday, "games"));
    }

    @Test
    public void withoutADateOrTodaysMinutesTomorrowsStand() throws Exception {
        LocalDate sunday = LocalDate.of(2026, 11, 15);
        JSONObject entry = twoDays(sunday, 120, 90, 60, 30);
        entry.getJSONObject(HaAllowance.TOMORROW_KEY).remove("date");
        assertEquals(60, minutes(on(entry, sunday.plusDays(6)), "all"));
        JSONObject noBase = twoDays(sunday, 120, 90, 60, 30);
        noBase.remove(HaAllowance.BASE_KEY);
        assertEquals(60, minutes(on(noBase, sunday.plusDays(6)), "all"));
    }

    @Test
    public void theDocumentsBaseMinutesAndBedtimeAreKeptBesideTomorrow() throws Exception {
        JSONObject person = new JSONObject().put("person", "person.sam").put("locked", false)
                .put("groups", new JSONArray().put(new JSONObject().put("id", "all").put("name", "Daily time")
                        .put("minutes_left", 20).put("apps", new JSONArray())))
                .put("time", new JSONObject().put("base_minutes", 120))
                .put("schedule", new JSONObject().put("bedtime", new JSONObject()
                        .put("at", "2026-11-16T20:00:00-06:00").put("wake", "2026-11-17T07:00:00-06:00")))
                .put("tomorrow", new JSONObject().put("date", "2026-11-17").put("groups", new JSONArray()
                        .put(new JSONObject().put("id", "all").put("minutes", 60))));
        JSONObject entry = HaAllowance.profilesFromDocument(
                new JSONObject().put("profiles", new JSONObject().put("user:10", person))).getJSONObject("user:10");
        assertEquals(120, entry.getJSONObject(HaAllowance.BASE_KEY).getInt("all"));
        assertEquals("2026-11-17T07:00:00-06:00", entry.getJSONObject(HaAllowance.BEDTIME_KEY).getString("wake"));
    }

    // ---- Bedtime comes every night ----

    /** The word at 7 AM on the 16th: School time 8 AM to 3 PM is next, tonight's bedtime is 8 PM to 7 AM. */
    private static JSONObject schoolDay() throws Exception {
        JSONObject locks = new JSONObject().put("next_lock", new JSONObject()
                .put("at", iso(local(2026, 11, 16, 8, 0))).put("until", iso(local(2026, 11, 16, 15, 0)))
                .put("by", "schedule").put("kind", "school_time"));
        return new JSONObject().put("youtube_minutes_left", 45).put("out_of_time", new JSONObject())
                .put("schedule_locked", false).put(HaAllowance.LOCKS_KEY, locks)
                .put(HaAllowance.WORD_AT_KEY, local(2026, 11, 16, 7, 0))
                .put(HaAllowance.BEDTIME_KEY, new JSONObject().put("at", iso(local(2026, 11, 16, 20, 0)))
                        .put("wake", iso(local(2026, 11, 17, 7, 0))));
    }

    @Test
    public void bedtimeStillComesTheNightHomeAssistantWentQuietBeforeSchool() throws Exception {
        JSONObject entry = schoolDay();
        // During School time nothing changes
        long noon = local(2026, 11, 16, 12, 0);
        assertSame(entry, HaAllowance.withBedtimeAgain(entry, noon));
        assertTrue(Allowance.lockedNow(entry, noon));
        // After school the kid is free, and that night bedtime holds
        long afternoon = local(2026, 11, 16, 16, 0);
        assertFalse(Allowance.lockedNow(HaAllowance.withBedtimeAgain(entry, afternoon), afternoon));
        long night = local(2026, 11, 16, 21, 0);
        JSONObject atNight = HaAllowance.withBedtimeAgain(entry, night);
        assertTrue("Only the one next lock Home Assistant named ever starts: no bedtime that night",
                Allowance.lockedNow(atNight, night));
        assertEquals("bedtime", Allowance.lockInForce(atNight, night).getString("kind"));
        assertEquals(Long.valueOf(local(2026, 11, 17, 7, 0)),
                HaLocks.parseTime(Allowance.lockInForce(atNight, night).getString("until")));
    }

    @Test
    public void aWordAfterBedtimeWasDueIsTheTruth() throws Exception {
        // Home Assistant spoke at 8:30 PM with no lock (bedtime taken off tonight): the TV doesn't start it
        JSONObject entry = schoolDay().put(HaAllowance.WORD_AT_KEY, local(2026, 11, 16, 20, 30));
        long night = local(2026, 11, 16, 21, 0);
        assertFalse(Allowance.lockedNow(HaAllowance.withBedtimeAgain(entry, night), night));
    }

    @Test
    public void bedtimeComesAgainOnTheNightsAfter() throws Exception {
        JSONObject entry = schoolDay();
        // The second night (the first lock of that day, if any, is long over)
        long secondNight = local(2026, 11, 17, 21, 0);
        JSONObject carried = HaAllowance.carriedOver(entry, secondNight);
        assertNotNull(carried);
        assertTrue("Day 2 gets its first lock only: no bedtime on the second night",
                Allowance.lockedNow(carried, secondNight));
        // The morning after it's over at the wake time, and the fourth night it comes again
        long morning = local(2026, 11, 18, 9, 0);
        assertFalse(Allowance.lockedNow(HaAllowance.carriedOver(entry, morning), morning));
        long fourthNight = local(2026, 11, 20, 2, 0);
        JSONObject late = HaAllowance.carriedOver(entry, fourthNight);
        assertTrue(Allowance.lockedNow(late, fourthNight));
        assertEquals(Long.valueOf(local(2026, 11, 20, 7, 0)),
                HaLocks.parseTime(Allowance.lockInForce(late, fourthNight).getString("until")));
    }

    @Test
    public void aBedtimeNextLockWithItsEndRepeatsWithoutASchedule() throws Exception {
        // No weekly schedule: the next lock was a lock entity's bedtime, 8 PM to 7 AM
        JSONObject locks = new JSONObject().put("next_lock", new JSONObject()
                .put("at", iso(local(2026, 11, 16, 20, 0))).put("until", iso(local(2026, 11, 17, 7, 0)))
                .put("by", "switch.bedtime").put("kind", "bedtime"));
        JSONObject entry = new JSONObject().put("schedule_locked", false).put(HaAllowance.LOCKS_KEY, locks)
                .put(HaAllowance.WORD_AT_KEY, local(2026, 11, 16, 19, 0));
        long secondNight = local(2026, 11, 17, 22, 0);
        assertTrue(Allowance.lockedNow(HaAllowance.carriedOver(entry, secondNight), secondNight));
        long afternoon = local(2026, 11, 17, 15, 0);
        assertFalse(Allowance.lockedNow(HaAllowance.carriedOver(entry, afternoon), afternoon));
    }

    // ---- The integration removed in Home Assistant ----

    @Test
    public void homeAssistantSayingTheHouseholdWasRemovedIsHeard() throws Exception {
        assertTrue(HaIntegration.saysRemoved(410, "removed"));
        assertFalse(HaIntegration.saysRemoved(410, null));
        assertFalse(HaIntegration.saysRemoved(404, "removed"));
        // The long-poll doesn't end at once on it (the TV stays paired until an adult answers, so every wait would):
        // the two-minute status hears it and asks (HaUnpairAskTest)
        assertEquals(HaIntegration.WaitResult.UNSUPPORTED,
                HaIntegration.waitResult(410, new JSONObject().put("error", "removed")));
    }

    @Test
    public void aWeekOfNoIntegrationIsLongEnoughToAsk() {
        // Home Assistant's own 404, or the integration loaded with no household
        assertTrue(HaIntegration.saysNoIntegration(404, null));
        assertTrue(HaIntegration.saysNoIntegration(503, "not_set_up"));
        // Home Assistant down behind a proxy, unreachable, refusing or answering: not that
        assertFalse(HaIntegration.saysNoIntegration(503, null));
        assertFalse(HaIntegration.saysNoIntegration(0, null));
        assertFalse(HaIntegration.saysNoIntegration(401, "not_paired"));
        assertFalse(HaIntegration.saysNoIntegration(200, null));
        long since = 1_000_000;
        long week = HaIntegration.UNPAIR_AFTER_GONE_MS;
        int often = HaIntegration.UNPAIR_AFTER_GONE_ANSWERS;
        assertTrue("A removed integration is never asked about", HaIntegration.goneLongEnough(since, often,
                since + week));
        // A restart's hour of 404s, or a broken setup mended within days: nothing is asked
        assertFalse(HaIntegration.goneLongEnough(since, often, since + HOUR));
        assertFalse(HaIntegration.goneLongEnough(since, often, since + week - 1));
        // A TV that was off all week has heard it twice, not for a week
        assertFalse(HaIntegration.goneLongEnough(since, 2, since + week));
        assertFalse(HaIntegration.goneLongEnough(0, often, since + week));
    }
}
