package com.thesiegs.hearth;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

import org.junit.Test;

/**
 * The idle check starting its wait again isn't someone pressing a key: with idle standby off it does so every 30
 * seconds, and a video left paused must still stop counting after its two minutes.
 */
public class InputIdleTest {
    private static final String APP = "com.example.player";
    private static final long T = 5_000_000;
    private static final long MIN = 60_000;
    private static final long CHECK = 30_000;

    @Test
    public void theIdleChecksOwnRestartDoesNotKeepAPausedVideoCounting() {
        PausedPlayback paused = new PausedPlayback();
        InputIdle idle = new InputIdle(paused, T);
        paused.update(APP, PausedPlayback.PAUSED, T);
        // Idle standby off: every periodic check starts the idle wait again, then looks at the pause
        boolean counts = true;
        for (long now = T + CHECK; now <= T + 2 * MIN; now += CHECK) {
            idle.restart(now);
            counts = paused.update(APP, PausedPlayback.PAUSED, now);
        }
        assertFalse("Paused two minutes with no key: not counted, whatever the idle check did", counts);
        assertEquals(0, idle.idleFor(T + 2 * MIN));
    }

    @Test
    public void aKeyStartsBothWaitsOver() {
        PausedPlayback paused = new PausedPlayback();
        InputIdle idle = new InputIdle(paused, T);
        // Nothing paused: only the idle wait
        assertFalse(idle.input(T + MIN));
        assertEquals(MIN, idle.idleFor(T + 2 * MIN));
        paused.update(APP, PausedPlayback.PAUSED, T + 2 * MIN);
        assertFalse(paused.update(APP, PausedPlayback.PAUSED, T + 4 * MIN));
        // A key while it isn't counted: counted again, for two minutes from the key
        assertTrue(idle.input(T + 10 * MIN));
        assertEquals(0, idle.idleFor(T + 10 * MIN));
        assertTrue(paused.counts(T + 12 * MIN - 1));
        assertFalse(paused.counts(T + 12 * MIN));
    }

    @Test
    public void theWarningIsShownOncePerWait() {
        InputIdle idle = new InputIdle(new PausedPlayback(), T);
        assertFalse(idle.warned());
        idle.setWarned();
        assertTrue(idle.warned());
        idle.restart(T + MIN);
        assertFalse(idle.warned());
        idle.setWarned();
        idle.input(T + 2 * MIN);
        assertFalse(idle.warned());
    }
}
