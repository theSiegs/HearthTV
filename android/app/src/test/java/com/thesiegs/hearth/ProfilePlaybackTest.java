package com.thesiegs.hearth;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertSame;
import static org.junit.Assert.assertTrue;

import android.media.session.PlaybackState;

import org.json.JSONObject;
import org.junit.Test;

/**
 * What plays in a kids profile's own Android user, as Hearth's agent there tells Hearth: the message, how Hearth checks
 * and keeps it, and when Hearth's status takes it instead of the owner's own media sessions.
 */
public class ProfilePlaybackTest {
    private static final String APP = "com.example.player";
    private static final long NOW = 1_700_000_000_000L;

    private static ProfilePlayback.Report playing(long position, long at) {
        return new ProfilePlayback.Report(APP, "Player", ProfilePlayback.PLAYING, "A Film", "Studio", null,
                5_400_000, position, at, 1f);
    }

    @Test
    public void aSessionsStateComesToPlayingPausedOrIdle() {
        assertEquals("playing", ProfilePlayback.stateOf(PlaybackState.STATE_PLAYING));
        assertEquals("playing", ProfilePlayback.stateOf(PlaybackState.STATE_BUFFERING));
        assertEquals("paused", ProfilePlayback.stateOf(PlaybackState.STATE_PAUSED));
        assertEquals("idle", ProfilePlayback.stateOf(PlaybackState.STATE_STOPPED));
        assertEquals("idle", ProfilePlayback.stateOf(PlaybackState.STATE_NONE));
        assertEquals("idle", ProfilePlayback.stateOf(PlaybackState.STATE_ERROR));
        assertEquals(PlaybackState.STATE_PLAYING, ProfilePlayback.playbackStateOf("playing"));
        assertEquals(PlaybackState.STATE_PAUSED, ProfilePlayback.playbackStateOf("paused"));
    }

    @Test
    public void whatPlaysGoesAndComesBackAsSent() throws Exception {
        JSONObject m = playing(600_000, NOW - 2_000).toMessage();
        assertEquals("playback", m.getString("type"));
        assertEquals("playing", m.getString("state"));
        assertEquals(APP, m.getString("package"));
        assertEquals("Player", m.getString("label"));
        assertEquals("A Film", m.getString("title"));
        assertEquals("Studio", m.getString("artist"));
        assertFalse(m.has("album"));
        assertEquals(5_400_000, m.getLong("duration"));
        assertEquals(600_000, m.getLong("position"));
        assertEquals(NOW - 2_000, m.getLong("positionAt"));

        // Over the wire, as Hearth reads it
        ProfilePlayback.Report r = ProfilePlayback.parse(new JSONObject(m.toString()), NOW);
        assertEquals(APP, r.packageName);
        assertEquals("Player", r.label);
        assertEquals("playing", r.state);
        assertEquals("A Film", r.title);
        assertEquals("Studio", r.artist);
        assertNull(r.album);
        assertEquals(5_400_000, r.durationMs);
        assertEquals(600_000, r.positionMs);
        assertEquals(NOW - 2_000, r.positionAt);
        assertEquals(1f, r.speed, 0f);
    }

    @Test
    public void nothingPlayingIsOnlyIdle() throws Exception {
        JSONObject m = ProfilePlayback.NOTHING.toMessage();
        assertEquals("idle", m.getString("state"));
        assertFalse(m.has("package"));
        assertFalse(m.has("title"));
        ProfilePlayback.Report r = ProfilePlayback.parse(m, NOW);
        assertTrue(r.isIdle());
        assertNull(r.packageName);
    }

    @Test
    public void whatTheAgentSaysIsChecked() throws Exception {
        // Not a playback message
        assertNull(ProfilePlayback.parse(new JSONObject().put("type", "played"), NOW));
        // An unknown state, or no proper app: nothing playing
        assertTrue(ProfilePlayback.parse(new JSONObject().put("type", "playback").put("state", "rewinding")
                .put("package", APP), NOW).isIdle());
        assertTrue(ProfilePlayback.parse(new JSONObject().put("type", "playback").put("state", "playing")
                .put("package", "not a package"), NOW).isIdle());
        assertTrue(ProfilePlayback.parse(new JSONObject().put("type", "playback").put("state", "playing"), NOW)
                .isIdle());
        // Titles tidied as the watch history's are; numbers that aren't a show's left out
        ProfilePlayback.Report r = ProfilePlayback.parse(new JSONObject().put("type", "playback")
                .put("state", "paused").put("package", APP).put("title", "A\nFilm\u0000").put("artist", 42)
                .put("duration", -1).put("position", AgentHub.MAX_PLAYED_MS + 1).put("speed", 1000), NOW);
        assertEquals("paused", r.state);
        assertEquals("A Film", r.title);
        assertNull(r.artist);
        assertEquals(0, r.durationMs);
        assertEquals(-1, r.positionMs);
        assertEquals(0f, r.speed, 0f);
        // Past the end: at the end; no time given: as received
        r = ProfilePlayback.parse(new JSONObject().put("type", "playback").put("state", "playing")
                .put("package", APP).put("duration", 1_000_000).put("position", 2_000_000), NOW);
        assertEquals(1_000_000, r.positionMs);
        assertEquals(NOW, r.positionAt);
        assertEquals(1f, r.speed, 0f);
    }

    @Test
    public void aReportHoldsUntilItIsStale() {
        ProfilePlayback.Kept kept = new ProfilePlayback.Kept(playing(0, NOW), NOW);
        assertSame(kept.report, ProfilePlayback.current(kept, NOW + ProfilePlayback.REFRESH_MS));
        assertSame(kept.report, ProfilePlayback.current(kept, NOW + ProfilePlayback.STALE_MS));
        // No word for longer than that: the agent went quiet, so nothing plays
        assertTrue(ProfilePlayback.current(kept, NOW + ProfilePlayback.STALE_MS + 1).isIdle());
        // Nothing said yet: not known (now playing not available)
        assertNull(ProfilePlayback.current(null, NOW));
        // An idle report stays idle
        ProfilePlayback.Kept idle = new ProfilePlayback.Kept(ProfilePlayback.NOTHING, NOW);
        assertTrue(ProfilePlayback.current(idle, NOW + 10 * ProfilePlayback.STALE_MS).isIdle());
        // The agent re-sends while it plays, well within the stale time
        assertTrue(ProfilePlayback.REFRESH_MS * 2 <= ProfilePlayback.STALE_MS);
    }

    @Test
    public void onlyAnotherUsersProfileTakesTheAgents() {
        long owner = 0;
        assertTrue(ProfilePlayback.usesAgent(10, owner));
        // The owner's own user: Hearth's own media sessions, as before
        assertFalse(ProfilePlayback.usesAgent(owner, owner));
        // Mid-switch, or not known
        assertFalse(ProfilePlayback.usesAgent(ProfileUsers.UNKNOWN, owner));
        assertFalse(ProfilePlayback.usesAgent(10, ProfileUsers.UNKNOWN));
    }

    @Test
    public void aSessionThatOnlyRefreshesItsPositionIsNoChange() {
        ProfilePlayback.Report first = playing(600_000, NOW);
        // 60 s later, 60 s further on: the same play
        assertTrue(playing(660_000, NOW + 60_000).sameAs(first));
        assertTrue(playing(661_500, NOW + 60_000).sameAs(first));
        // A seek
        assertFalse(playing(900_000, NOW + 60_000).sameAs(first));
        // Paused: the position stays put
        ProfilePlayback.Report paused = new ProfilePlayback.Report(APP, "Player", ProfilePlayback.PAUSED, "A Film",
                "Studio", null, 5_400_000, 600_000, NOW, 0f);
        assertFalse(paused.sameAs(first));
        assertTrue(new ProfilePlayback.Report(APP, "Player", ProfilePlayback.PAUSED, "A Film", "Studio", null,
                5_400_000, 600_000, NOW + 60_000, 0f).sameAs(paused));
        // Another title
        assertFalse(new ProfilePlayback.Report(APP, "Player", ProfilePlayback.PLAYING, "Another Film", "Studio",
                null, 5_400_000, 660_000, NOW + 60_000, 1f).sameAs(first));
        assertFalse(first.sameAs(null));
        assertTrue(ProfilePlayback.NOTHING.sameAs(ProfilePlayback.NOTHING));
    }

    @Test
    public void aPositionIsTrueAtTheSessionsLastUpdate() {
        assertEquals(NOW - 3_000, ProfilePlayback.positionAt(497_000, 500_000, NOW));
        assertEquals(NOW, ProfilePlayback.positionAt(0, 500_000, NOW));
    }

    @Test
    public void theStatusPositionOfAProfilesPlaybackIsSentNoMoreOften() {
        // The agent's refresh a minute on, a minute further: the status keeps the position it sent
        HaStatusReporter.MediaPosition first = HaStatusReporter.MediaPosition.atWall(null, APP,
                PlaybackState.STATE_PLAYING, 600_000, 1f, NOW);
        assertSame(first, HaStatusReporter.MediaPosition.atWall(first, APP, PlaybackState.STATE_PLAYING, 660_000,
                1f, NOW + 60_000));
        assertEquals(NOW, first.at);
        assertNull(HaStatusReporter.MediaPosition.atWall(null, APP, PlaybackState.STATE_PLAYING, -1, 1f, NOW));
    }
}
