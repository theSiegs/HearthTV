package com.thesiegs.hearth;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

import android.media.session.PlaybackState;

import org.json.JSONObject;
import org.junit.Test;

/**
 * A video left paused stops counting after two minutes, and only then: what Hearth can't see (no session, an unknown
 * state, a kids profile whose agent is quiet) counts as it always did.
 */
public class PausedPlaybackTest {
    private static final String APP = "com.example.player";
    private static final String GAME = "com.example.game";
    private static final long OWNER = 0;
    private static final long KID = 12;
    private static final long T = 5_000_000;
    private static final long MIN = 60_000;
    private static final long WALL = 1_700_000_000_000L;

    private static final int NONE = PausedPlayback.NONE;
    private static final int PLAYING = PausedPlayback.PLAYING;
    private static final int PAUSED = PausedPlayback.PAUSED;

    private static ProfilePlayback.Report report(String app, String state) {
        return new ProfilePlayback.Report(app, "Player", state, "A Film", null, null, 5_400_000, 600_000, WALL, 1f);
    }

    /** The state of APP in a kids profile, from what Hearth keeps of its agent's word, at a wall-clock time. */
    private static int kids(ProfilePlayback.Kept kept, long wall) {
        return PausedPlayback.frontState(APP, KID, OWNER, NONE, ProfilePlayback.current(kept, wall));
    }

    @Test
    public void pausedForLessThanTwoMinutesStillCounts() {
        PausedPlayback p = new PausedPlayback();
        assertTrue(p.update(APP, PLAYING, T));
        assertTrue(p.update(APP, PAUSED, T + MIN));
        assertTrue(p.paused());
        assertEquals(2 * MIN, p.stopsIn(T + MIN));
        assertTrue(p.update(APP, PAUSED, T + 2 * MIN));
        assertTrue(p.update(APP, PAUSED, T + 3 * MIN - 1));
        assertEquals(1, p.stopsIn(T + 3 * MIN - 1));
    }

    @Test
    public void pausedForTwoMinutesStopsCounting() {
        PausedPlayback p = new PausedPlayback();
        p.update(APP, PLAYING, T);
        p.update(APP, PAUSED, T + MIN);
        assertFalse(p.update(APP, PAUSED, T + 3 * MIN));
        assertEquals(0, p.stopsIn(T + 3 * MIN));
        assertFalse(p.counts(T + 60 * MIN));
        // Still the same pause an hour on, however often it's looked at
        assertFalse(p.update(APP, PAUSED, T + 61 * MIN));
    }

    @Test
    public void playingAgainCountsAgainAndTheNextPauseStartsOver() {
        PausedPlayback p = new PausedPlayback();
        p.update(APP, PAUSED, T);
        assertFalse(p.update(APP, PAUSED, T + 10 * MIN));
        assertTrue(p.update(APP, PLAYING, T + 11 * MIN));
        assertFalse(p.paused());
        assertEquals(-1, p.stopsIn(T + 11 * MIN));
        // Paused again: two minutes from this pause, not from the first
        assertTrue(p.update(APP, PAUSED, T + 12 * MIN));
        assertTrue(p.update(APP, PAUSED, T + 13 * MIN));
        assertFalse(p.update(APP, PAUSED, T + 14 * MIN));
    }

    @Test
    public void anotherAppInFrontStartsOver() {
        PausedPlayback p = new PausedPlayback();
        p.update(APP, PAUSED, T);
        assertFalse(p.update(APP, PAUSED, T + 5 * MIN));
        // A game with no session counts at once
        assertTrue(p.update(GAME, NONE, T + 5 * MIN));
        assertFalse(p.paused());
        // Another app that's paused too gets its own two minutes from when it came in front
        p.update(APP, PAUSED, T + 6 * MIN);
        assertFalse(p.update(APP, PAUSED, T + 9 * MIN));
        assertTrue(p.update("com.example.other", PAUSED, T + 9 * MIN));
        assertTrue(p.update("com.example.other", PAUSED, T + 10 * MIN));
        assertFalse(p.update("com.example.other", PAUSED, T + 11 * MIN));
    }

    @Test
    public void hearthsHomeBetweenStartsOverForTheSameApp() {
        PausedPlayback p = new PausedPlayback();
        p.update(APP, PAUSED, T);
        assertFalse(p.update(APP, PAUSED, T + 5 * MIN));
        // Home (no app counted), then back to the app, still paused
        assertTrue(p.update(null, NONE, T + 6 * MIN));
        assertTrue(p.update(APP, PAUSED, T + 7 * MIN));
        assertTrue(p.update(APP, PAUSED, T + 8 * MIN));
        assertFalse(p.update(APP, PAUSED, T + 9 * MIN));
    }

    @Test
    public void noSessionAlwaysCounts() {
        PausedPlayback p = new PausedPlayback();
        for (long at = T; at < T + 600 * MIN; at += 7 * MIN) {
            assertTrue(p.update(GAME, NONE, at));
            assertFalse(p.paused());
        }
        // A session that goes away while paused counts again
        p.update(APP, PAUSED, T);
        assertFalse(p.update(APP, PAUSED, T + 5 * MIN));
        assertTrue(p.update(APP, NONE, T + 6 * MIN));
    }

    @Test
    public void aKeyStartsThePauseOver() {
        PausedPlayback p = new PausedPlayback();
        p.update(APP, PAUSED, T);
        // Browsing with a paused session behind: a key every minute, never two minutes without one
        for (int i = 1; i <= 30; i++) {
            p.touched(T + i * MIN);
            assertTrue(p.update(APP, PAUSED, T + i * MIN + 30_000));
        }
        // Left alone, it stops two minutes after the last key
        assertTrue(p.update(APP, PAUSED, T + 32 * MIN - 1));
        assertFalse(p.update(APP, PAUSED, T + 32 * MIN));
        // A key while it isn't counted: counted from then
        p.touched(T + 40 * MIN);
        assertTrue(p.counts(T + 40 * MIN));
        assertFalse(p.counts(T + 42 * MIN));
        // A key means nothing while nothing is paused
        PausedPlayback q = new PausedPlayback();
        q.update(APP, PLAYING, T);
        q.touched(T + MIN);
        assertFalse(q.paused());
        assertTrue(q.counts(T + 100 * MIN));
    }

    @Test
    public void onlyPausedAndStoppedArePaused() {
        assertEquals(PAUSED, PausedPlayback.stateOf(PlaybackState.STATE_PAUSED));
        assertEquals(PAUSED, PausedPlayback.stateOf(PlaybackState.STATE_STOPPED));
        assertEquals(PLAYING, PausedPlayback.stateOf(PlaybackState.STATE_PLAYING));
        assertEquals(PLAYING, PausedPlayback.stateOf(PlaybackState.STATE_BUFFERING));
        assertEquals(PLAYING, PausedPlayback.stateOf(PlaybackState.STATE_CONNECTING));
        assertEquals(PLAYING, PausedPlayback.stateOf(PlaybackState.STATE_FAST_FORWARDING));
        assertEquals(PLAYING, PausedPlayback.stateOf(PlaybackState.STATE_REWINDING));
        assertEquals(PLAYING, PausedPlayback.stateOf(PlaybackState.STATE_SKIPPING_TO_NEXT));
        assertEquals(NONE, PausedPlayback.stateOf(PlaybackState.STATE_NONE));
        assertEquals(NONE, PausedPlayback.stateOf(PlaybackState.STATE_ERROR));
        assertEquals(NONE, PausedPlayback.stateOf(99));
    }

    @Test
    public void bufferingCountsAsPlaying() {
        PausedPlayback p = new PausedPlayback();
        int buffering = PausedPlayback.stateOf(PlaybackState.STATE_BUFFERING);
        for (int i = 0; i < 10; i++) assertTrue(p.update(APP, buffering, T + i * MIN));
        assertFalse(p.paused());
    }

    @Test
    public void anAppsSessionsTogether() {
        assertEquals(NONE, PausedPlayback.ofSessions());
        assertEquals(NONE, PausedPlayback.ofSessions((int[]) null));
        assertEquals(NONE, PausedPlayback.ofSessions(NONE));
        assertEquals(PAUSED, PausedPlayback.ofSessions(NONE, PAUSED));
        assertEquals(PLAYING, PausedPlayback.ofSessions(PAUSED, PLAYING));
        assertEquals(PLAYING, PausedPlayback.ofSessions(PLAYING, NONE));
    }

    @Test
    public void anAdultsProfileTakesHearthsOwnSessions() {
        assertEquals(PAUSED, PausedPlayback.frontState(APP, OWNER, OWNER, PAUSED, null));
        assertEquals(PLAYING, PausedPlayback.frontState(APP, OWNER, OWNER, PLAYING, null));
        assertEquals(NONE, PausedPlayback.frontState(APP, OWNER, OWNER, NONE, null));
        // An agent's report isn't an adult's
        assertEquals(PLAYING, PausedPlayback.frontState(APP, OWNER, OWNER, PLAYING, report(APP, "paused")));
        // No app counted, or nobody known to be on (mid-switch): nothing sure
        assertEquals(NONE, PausedPlayback.frontState(null, OWNER, OWNER, PAUSED, null));
        assertEquals(NONE, PausedPlayback.frontState(APP, ProfileUsers.UNKNOWN, OWNER, PAUSED, report(APP, "paused")));
        assertEquals(NONE, PausedPlayback.frontState(APP, KID, ProfileUsers.UNKNOWN, PAUSED, report(APP, "paused")));
    }

    @Test
    public void aKidsProfileTakesItsAgentsReport() {
        // The owner's own sessions say nothing of a kids profile's apps (a paused one left behind in the owner's user)
        assertEquals(PLAYING, PausedPlayback.frontState(APP, KID, OWNER, PAUSED, report(APP, "playing")));
        assertEquals(PAUSED, PausedPlayback.frontState(APP, KID, OWNER, PLAYING, report(APP, "paused")));
        // The agent hasn't said (not connected, no notification access there): counts
        assertEquals(NONE, PausedPlayback.frontState(APP, KID, OWNER, PAUSED, null));
        // Idle, another app's session (music behind a game), or a state Hearth doesn't know: counts
        assertEquals(NONE, PausedPlayback.frontState(APP, KID, OWNER, PAUSED, ProfilePlayback.NOTHING));
        assertEquals(NONE, PausedPlayback.frontState(GAME, KID, OWNER, PAUSED, report(APP, "paused")));
        assertEquals(NONE, PausedPlayback.frontState(APP, KID, OWNER, PAUSED, report(APP, "stopped")));
    }

    @Test
    public void aKidsProfilePausedThenPlaying() throws Exception {
        // As the agent's messages come in over AgentHub, and as Hearth keeps them
        JSONObject pausedMessage = new JSONObject(report(APP, "paused").toMessage().toString());
        ProfilePlayback.Report paused = ProfilePlayback.parse(pausedMessage, WALL);
        PausedPlayback p = new PausedPlayback();
        assertTrue(p.update(APP, kids(new ProfilePlayback.Kept(paused, WALL), WALL), T));
        // The agent says paused again each minute
        assertTrue(p.update(APP, kids(new ProfilePlayback.Kept(paused, WALL + MIN), WALL + MIN), T + MIN));
        assertFalse(p.update(APP, kids(new ProfilePlayback.Kept(paused, WALL + 2 * MIN), WALL + 2 * MIN),
                T + 2 * MIN));
        // Play again
        JSONObject playingMessage = new JSONObject(report(APP, "playing").toMessage().toString());
        ProfilePlayback.Report playing = ProfilePlayback.parse(playingMessage, WALL + 5 * MIN);
        assertTrue(p.update(APP, kids(new ProfilePlayback.Kept(playing, WALL + 5 * MIN), WALL + 5 * MIN),
                T + 5 * MIN));
        assertFalse(p.paused());
    }

    @Test
    public void aKidsProfileWhoseAgentGoesQuietCountsAgain() {
        ProfilePlayback.Kept kept = new ProfilePlayback.Kept(report(APP, "paused"), WALL);
        PausedPlayback p = new PausedPlayback();
        p.update(APP, kids(kept, WALL), T);
        // Exactly two minutes: the pause stops the count while the report still holds
        assertFalse(p.update(APP, kids(kept, WALL + 2 * MIN), T + 2 * MIN));
        // Not a word since: the report is stale, so nothing is known and the time counts
        long later = ProfilePlayback.STALE_MS + 1;
        assertTrue(p.update(APP, kids(kept, WALL + later), T + later));
        assertFalse(p.paused());
        // The agent gone (disconnected): the same
        assertTrue(p.update(APP, kids(null, WALL + later), T + later + MIN));
    }
}
