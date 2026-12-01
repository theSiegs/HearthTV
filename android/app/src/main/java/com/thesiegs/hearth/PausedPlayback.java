package com.thesiegs.hearth;

import android.content.ComponentName;
import android.content.Context;
import android.media.session.MediaController;
import android.media.session.MediaSessionManager;
import android.media.session.PlaybackState;
import android.os.Handler;

import java.util.ArrayList;
import java.util.List;
import java.util.Objects;

/**
 * A video left paused isn't screen time: once the app in front has had its media session paused (or stopped) for
 * {@link #PAUSED_MS} with no key from the remote, its time in front stops counting (UsageToday) until it plays
 * again, a key is pressed, or another app comes in front.
 *
 * Only a session that says paused stops the count. No session, an unknown state, an app that never has one (a game),
 * a kids profile whose agent hasn't said, or a report gone stale all count as before: what Hearth can't see is never
 * free time. Buffering and seeking count as playing.
 *
 * The session comes from where Hearth's status takes it: Hearth's own media sessions in the owner's user
 * ({@link Sessions}), and the profile's agent for a kids profile (ProfilePlayback, through AgentHub).
 */
final class PausedPlayback {
    /** A session paused this long, with no key pressed, stops its app's time in front. */
    static final long PAUSED_MS = 2 * 60_000;
    /** While paused, how often it's looked at again (a kids profile's report goes stale without a word). */
    static final long RECHECK_MS = 30_000;

    /** No session, or a state that says nothing sure: counts. */
    static final int NONE = 0;
    static final int PLAYING = 1;
    static final int PAUSED = 2;

    private String mApp;
    private boolean mPaused;
    /** When the app in front was first seen paused, or a key was last pressed since (elapsed realtime). */
    private long mPausedSince;

    /** What a session's PlaybackState says: playing (also getting there), paused (also stopped), or nothing sure. */
    static int stateOf(int playbackState) {
        switch (playbackState) {
            case PlaybackState.STATE_PLAYING:
            case PlaybackState.STATE_BUFFERING:
            case PlaybackState.STATE_CONNECTING:
            case PlaybackState.STATE_FAST_FORWARDING:
            case PlaybackState.STATE_REWINDING:
            case PlaybackState.STATE_SKIPPING_TO_NEXT:
            case PlaybackState.STATE_SKIPPING_TO_PREVIOUS:
            case PlaybackState.STATE_SKIPPING_TO_QUEUE_ITEM:
                return PLAYING;
            case PlaybackState.STATE_PAUSED:
            case PlaybackState.STATE_STOPPED:
                return PAUSED;
            default:
                return NONE;
        }
    }

    /** An app's sessions together: playing if any plays, paused if one is paused and none plays. */
    static int ofSessions(int... states) {
        int all = NONE;
        if (states == null) return all;
        for (int state : states) {
            if (state == PLAYING) return PLAYING;
            if (state == PAUSED) all = PAUSED;
        }
        return all;
    }

    /**
     * What a kids profile's agent says of the app in front: only its report of that very app counts (null: the agent
     * hasn't said; another app's session, idle or stale: nothing sure about this one).
     */
    static int ofReport(ProfilePlayback.Report report, String frontApp) {
        if (report == null || frontApp == null || report.isIdle() || !frontApp.equals(report.packageName)) return NONE;
        if (ProfilePlayback.PLAYING.equals(report.state)) return PLAYING;
        return ProfilePlayback.PAUSED.equals(report.state) ? PAUSED : NONE;
    }

    /**
     * The state of the app in front for the profile that's on: a kids profile's from its agent's report, the owner's
     * user's from Hearth's own sessions ([ownState]), and nothing sure while the profile isn't known (mid-switch).
     */
    static int frontState(String frontApp, long activeSerial, long ownerSerial, int ownState,
            ProfilePlayback.Report report) {
        if (frontApp == null) return NONE;
        if (ProfilePlayback.usesAgent(activeSerial, ownerSerial)) return ofReport(report, frontApp);
        if (activeSerial < 0 || activeSerial != ownerSerial) return NONE;
        return ownState;
    }

    /**
     * The app in front (null: none counted) and its session's state, now (elapsed realtime). Returns whether its
     * time in front counts.
     */
    boolean update(String frontApp, int state, long now) {
        if (!Objects.equals(frontApp, mApp)) {
            // Another app: its pause starts from when it came in front
            mApp = frontApp;
            mPaused = false;
        }
        if (frontApp == null || state != PAUSED) {
            mPaused = false;
        } else if (!mPaused) {
            mPaused = true;
            mPausedSince = now;
        }
        return counts(now);
    }

    /** Someone pressed a key, or woke the TV: they're using the app, so a pause starts over. */
    void touched(long now) {
        if (mPaused) mPausedSince = now;
    }

    /** Whether the app in front is paused (counting or not). */
    boolean paused() {
        return mPaused;
    }

    boolean counts(long now) {
        return !mPaused || now - mPausedSince < PAUSED_MS;
    }

    /** How long until a paused app stops counting (0: it has); -1 when it isn't paused. */
    long stopsIn(long now) {
        return mPaused ? Math.max(0, PAUSED_MS - (now - mPausedSince)) : -1;
    }

    /**
     * The media sessions in Hearth's own user (the owner's: adult profiles), every app's, HearthTube's too. Needs
     * notification access; without it no app has a state, so everything counts. Runs on the given handler.
     */
    static final class Sessions {
        private final Context mContext;
        private final Handler mHandler;
        private final Runnable mOnChange;
        private final List<MediaController> mControllers = new ArrayList<>();
        private MediaSessionManager mManager;
        private final MediaSessionManager.OnActiveSessionsChangedListener mListener = this::setControllers;
        private final MediaController.Callback mCallback = new MediaController.Callback() {
            @Override
            public void onPlaybackStateChanged(PlaybackState state) {
                mOnChange.run();
            }

            @Override
            public void onSessionDestroyed() {
                mOnChange.run();
            }
        };

        Sessions(Context context, Handler handler, Runnable onChange) {
            mContext = context;
            mHandler = handler;
            mOnChange = onChange;
        }

        /** Starts following if it isn't and notification access allows it; false without access (try again later). */
        boolean ensureStarted() {
            if (mManager != null) return true;
            MediaSessionManager manager = (MediaSessionManager) mContext.getSystemService(Context.MEDIA_SESSION_SERVICE);
            if (manager == null) return false;
            ComponentName listener = new ComponentName(mContext, LauncherNotificationListenerService.class);
            try {
                manager.addOnActiveSessionsChangedListener(mListener, listener, mHandler);
                mManager = manager;
                setControllers(manager.getActiveSessions(listener));
                return true;
            } catch (SecurityException e) {
                return false;
            }
        }

        void stop() {
            if (mManager != null) {
                try {
                    mManager.removeOnActiveSessionsChangedListener(mListener);
                } catch (RuntimeException ignored) {
                }
                mManager = null;
            }
            release();
        }

        /** What the app's sessions say now ({@link #ofSessions}); nothing sure when it has none. */
        int stateOf(String packageName) {
            int[] states = new int[mControllers.size()];
            int count = 0;
            for (MediaController controller : mControllers) {
                if (!Objects.equals(packageName, controller.getPackageName())) continue;
                PlaybackState state = null;
                try {
                    state = controller.getPlaybackState();
                } catch (RuntimeException ignored) {
                    // The session went away under us: nothing sure
                }
                states[count++] = state == null ? NONE : PausedPlayback.stateOf(state.getState());
            }
            return ofSessions(java.util.Arrays.copyOf(states, count));
        }

        private void release() {
            for (MediaController controller : mControllers) {
                try {
                    controller.unregisterCallback(mCallback);
                } catch (RuntimeException ignored) {
                }
            }
            mControllers.clear();
        }

        private void setControllers(List<MediaController> controllers) {
            release();
            if (controllers != null) {
                for (MediaController controller : controllers) {
                    if (mContext.getPackageName().equals(controller.getPackageName())) continue;
                    controller.registerCallback(mCallback, mHandler);
                    mControllers.add(controller);
                }
            }
            if (mManager != null) mOnChange.run();
        }
    }
}
