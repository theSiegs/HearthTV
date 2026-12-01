package com.thesiegs.hearth;

/**
 * When the remote was last used (elapsed realtime), for idle standby and for a video left paused (PausedPlayback).
 *
 * Two things move it, and only one of them is someone using the TV. {@link #input} is a key or remote navigation
 * (or the idle check finding a session playing or sound coming out: someone's watching), and starts a paused app's
 * wait over too. {@link #restart} is the idle check starting its own wait again (idle standby off, the screen off,
 * the TV just put to sleep), which nobody pressed anything for, so a paused app's wait goes on. The idle check runs
 * every 30 seconds: taken as input, it would keep a paused video counting for good wherever idle standby is off.
 */
final class InputIdle {
    private final PausedPlayback mPaused;
    private long mLastInputAt;
    private boolean mWarned;

    InputIdle(PausedPlayback paused, long now) {
        mPaused = paused;
        mLastInputAt = now;
    }

    /** A key, remote navigation, or something found playing. Returns whether a paused app's wait started over with it. */
    boolean input(long now) {
        restart(now);
        if (!mPaused.paused()) return false;
        mPaused.touched(now);
        return true;
    }

    /** The idle check's wait starts again, with nothing pressed. */
    void restart(long now) {
        mLastInputAt = now;
        mWarned = false;
    }

    long idleFor(long now) {
        return now - mLastInputAt;
    }

    /** Whether the warning before idle standby was shown since the wait last started. */
    boolean warned() {
        return mWarned;
    }

    void setWarned() {
        mWarned = true;
    }
}
