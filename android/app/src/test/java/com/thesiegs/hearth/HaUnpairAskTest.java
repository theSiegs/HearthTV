package com.thesiegs.hearth;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertTrue;

import org.junit.Before;
import org.junit.Test;

/**
 * Home Assistant's Hearth seems to be gone (a 410 "removed", or a week of answers that it has no Hearth integration):
 * the TV doesn't unpair itself, it asks an adult. Unpair unpairs; Keep asks again a day later; a normal answer drops
 * the question; it lasts across a restart; a kids profile never answers it.
 */
public class HaUnpairAskTest {
    private static final long MINUTE = 60_000L;
    private static final long HOUR = 60 * MINUTE;
    private static final long DAY = 24 * HOUR;
    private static final long T0 = 1_800_000_000_000L;

    private FakeContext.Prefs prefs;

    @Before
    public void paired() {
        prefs = new FakeContext.Prefs();
        prefs.edit().putString(HaIntegration.SECRET_SEALED_KEY, "sealed").apply();
    }

    private boolean stillPaired() {
        return prefs.contains(HaIntegration.SECRET_SEALED_KEY);
    }

    /** Two-minute statuses answered {@code code}/{@code error} from {@code from} for {@code ms}; the last one's time. */
    private long answers(int code, String error, long from, long ms) {
        long t = from;
        for (; t <= from + ms; t += 2 * MINUTE) HaIntegration.heard(prefs, code, error, t);
        return t - 2 * MINUTE;
    }

    @Test
    public void aRemovedHouseholdAsksAndDoesntUnpair() {
        assertTrue("The question came", HaIntegration.heard(prefs, 410, "removed", T0));
        assertTrue("A 410 unpaired the TV by itself", stillPaired());
        assertEquals(HaUnpairAsk.REMOVED, HaUnpairAsk.pending(prefs));
        assertTrue("Asked at once", HaUnpairAsk.due(prefs, T0));
        // Said again with every status: still one question, nothing more
        assertFalse(HaIntegration.heard(prefs, 410, "removed", T0 + 2 * MINUTE));
        assertTrue(stillPaired());
        // A 410 without "removed" isn't it
        FakeContext.Prefs other = new FakeContext.Prefs();
        assertFalse(HaIntegration.heard(other, 410, null, T0));
        assertNull(HaUnpairAsk.pending(other));
    }

    @Test
    public void aWeekOfNoIntegrationAsksAndDoesntUnpair() {
        long almost = answers(404, null, T0, HaIntegration.UNPAIR_AFTER_GONE_MS - 2 * MINUTE);
        assertNull("Asked before a week", HaUnpairAsk.pending(prefs));
        assertTrue(HaIntegration.heard(prefs, 503, "not_set_up", almost + 2 * MINUTE));
        assertEquals(HaUnpairAsk.GONE, HaUnpairAsk.pending(prefs));
        assertTrue(HaUnpairAsk.due(prefs, almost + 2 * MINUTE));
        assertTrue("A week of 404s unpaired the TV by itself", stillPaired());
    }

    @Test
    public void aWeekOfFewAnswersDoesntAsk() {
        // A TV that was off all week heard it at its start and its end only
        HaIntegration.heard(prefs, 404, null, T0);
        HaIntegration.heard(prefs, 404, null, T0 + HaIntegration.UNPAIR_AFTER_GONE_MS + HOUR);
        assertNull(HaUnpairAsk.pending(prefs));
    }

    @Test
    public void keepAsksAgainADayLaterNotBefore() {
        HaIntegration.heard(prefs, 410, "removed", T0);
        long kept = T0 + 5 * MINUTE;
        assertEquals(HaIntegration.UnpairAnswer.KEPT, HaIntegration.answerUnpairAsk(prefs, false, false, kept));
        assertTrue(stillPaired());
        assertFalse("Shown right after Keep", HaUnpairAsk.due(prefs, kept));
        // The 410s go on meanwhile: they don't undo the Keep
        HaIntegration.heard(prefs, 410, "removed", kept + HOUR);
        assertFalse("Shown again before a day", HaUnpairAsk.due(prefs, kept + HaUnpairAsk.REASK_MS - 1));
        assertTrue("Not shown again after a day", HaUnpairAsk.due(prefs, kept + HaUnpairAsk.REASK_MS));
        assertEquals(kept + HaUnpairAsk.REASK_MS, HaUnpairAsk.dueAt(prefs, kept));
        assertEquals(DAY, HaUnpairAsk.REASK_MS);
    }

    @Test
    public void keepThenHearthsClockGoingBackShowsItAgain() {
        HaIntegration.heard(prefs, 410, "removed", T0);
        HaIntegration.answerUnpairAsk(prefs, false, false, T0);
        // A next time further off than a day can't be a Keep's: the question isn't hidden for longer than a day
        assertTrue(HaUnpairAsk.due(prefs, T0 - 2 * DAY));
    }

    @Test
    public void unpairUnpairs() {
        HaIntegration.heard(prefs, 410, "removed", T0);
        assertEquals(HaIntegration.UnpairAnswer.UNPAIRED, HaIntegration.answerUnpairAsk(prefs, false, true, T0));
        assertFalse("Unpair left the TV paired", stillPaired());
        assertNull("The question stayed", HaUnpairAsk.pending(prefs));
        // As before: nobody took the TV out on purpose, so a household set up again pairs it with the others
        assertFalse(prefs.contains(HaIntegration.LEFT_KEY));
    }

    @Test
    public void unpairAfterAWeekGoneForgetsTheCounts() {
        answers(404, null, T0, HaIntegration.UNPAIR_AFTER_GONE_MS);
        assertEquals(HaUnpairAsk.GONE, HaUnpairAsk.pending(prefs));
        assertEquals(HaIntegration.UnpairAnswer.UNPAIRED,
                HaIntegration.answerUnpairAsk(prefs, false, true, T0 + HaIntegration.UNPAIR_AFTER_GONE_MS));
        assertFalse(stillPaired());
        assertTrue(prefs.getAll().isEmpty());
    }

    @Test
    public void aNormalAnswerDropsItAtOnce() {
        HaIntegration.heard(prefs, 410, "removed", T0);
        assertTrue("A 200 didn't drop the question", HaIntegration.heard(prefs, 200, null, T0 + MINUTE));
        assertNull(HaUnpairAsk.pending(prefs));
        assertFalse(HaUnpairAsk.due(prefs, T0 + MINUTE));
        assertTrue(stillPaired());
        // After Keep too, and for a week gone
        answers(404, null, T0, HaIntegration.UNPAIR_AFTER_GONE_MS);
        HaIntegration.answerUnpairAsk(prefs, false, false, T0 + HaIntegration.UNPAIR_AFTER_GONE_MS);
        assertTrue(HaIntegration.heard(prefs, 204, null, T0 + HaIntegration.UNPAIR_AFTER_GONE_MS + HOUR));
        assertNull(HaUnpairAsk.pending(prefs));
        // Nothing left to answer
        assertEquals(HaIntegration.UnpairAnswer.REFUSED,
                HaIntegration.answerUnpairAsk(prefs, false, true, T0 + 2 * HaIntegration.UNPAIR_AFTER_GONE_MS));
        assertTrue(stillPaired());
    }

    @Test
    public void unreachableOrOtherErrorsKeepIt() {
        HaIntegration.heard(prefs, 410, "removed", T0);
        // Home Assistant away (the TV's offline rules go on), down behind a proxy, or refusing: still asked
        assertFalse(HaIntegration.heard(prefs, 0, null, T0 + MINUTE));
        assertFalse(HaIntegration.heard(prefs, 503, null, T0 + 2 * MINUTE));
        assertFalse(HaIntegration.heard(prefs, 500, null, T0 + 3 * MINUTE));
        assertEquals(HaUnpairAsk.REMOVED, HaUnpairAsk.pending(prefs));
        assertTrue(stillPaired());
    }

    @Test
    public void itLastsAcrossARestart() {
        HaIntegration.heard(prefs, 410, "removed", T0);
        HaIntegration.answerUnpairAsk(prefs, false, false, T0);
        // A restart: only what the preferences kept
        FakeContext.Prefs restarted = new FakeContext.Prefs();
        restarted.values.putAll(prefs.values);
        assertEquals(HaUnpairAsk.REMOVED, HaUnpairAsk.pending(restarted));
        assertFalse(HaUnpairAsk.due(restarted, T0 + HOUR));
        assertTrue(HaUnpairAsk.due(restarted, T0 + DAY));
        // The week's count lasts too
        FakeContext.Prefs counting = new FakeContext.Prefs();
        long last = T0;
        for (int i = 0; i < 150; i++, last += MINUTE) HaIntegration.heard(counting, 404, null, last);
        FakeContext.Prefs later = new FakeContext.Prefs();
        later.values.putAll(counting.values);
        for (int i = 0; i < 50; i++, last += MINUTE) HaIntegration.heard(later, 404, null, last);
        assertNull(HaUnpairAsk.pending(later));
        assertTrue(HaIntegration.heard(later, 404, null, T0 + HaIntegration.UNPAIR_AFTER_GONE_MS));
        assertEquals(HaUnpairAsk.GONE, HaUnpairAsk.pending(later));
    }

    @Test
    public void aKidsProfileNeverSeesOrAnswersIt() {
        HaIntegration.heard(prefs, 410, "removed", T0);
        assertFalse("Shown in a kids profile", HaUnpairAsk.shows(true, prefs, T0));
        assertTrue(HaUnpairAsk.shows(false, prefs, T0));
        assertFalse(HaUnpairAsk.mayAnswer(true, prefs));
        assertEquals("A kid unpaired the TV", HaIntegration.UnpairAnswer.REFUSED,
                HaIntegration.answerUnpairAsk(prefs, true, true, T0));
        assertEquals("A kid put the question off", HaIntegration.UnpairAnswer.REFUSED,
                HaIntegration.answerUnpairAsk(prefs, true, false, T0));
        assertTrue(stillPaired());
        assertTrue(HaUnpairAsk.due(prefs, T0));
        // An adult may
        assertTrue(HaUnpairAsk.mayAnswer(false, prefs));
        // Nothing pending: nobody answers anything
        assertFalse(HaUnpairAsk.mayAnswer(false, new FakeContext.Prefs()));
    }
}
