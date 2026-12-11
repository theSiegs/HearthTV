package com.thesiegs.hearth;

import android.content.ComponentName;
import android.content.Context;
import android.content.pm.PackageManager;
import android.media.MediaMetadata;
import android.media.session.MediaController;
import android.media.session.MediaSessionManager;
import android.media.session.PlaybackState;
import android.os.Handler;
import android.os.SystemClock;

import org.json.JSONException;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
import java.util.regex.Pattern;

/**
 * What plays now in a Google TV profile's own Android user (a kids profile), for Hearth in the owner's user: Android
 * shows a notification listener only its own user's media sessions, so Hearth's status (HaStatusReporter) and the
 * remote API (RemoteTv) would see nothing playing there. Hearth's agent in that user follows its sessions
 * ({@link Watcher}) and sends a "playback" message whenever what plays changes, and again every
 * {@link #REFRESH_MS} while something plays or is paused; Hearth keeps the last one ({@link Kept}) and takes it as
 * stale after {@link #STALE_MS} without a word.
 */
final class ProfilePlayback {
    static final String PLAYING = "playing";
    static final String PAUSED = "paused";
    static final String IDLE = "idle";
    /** The agent sends what plays again this often while it isn't idle, so Hearth knows it still holds. */
    static final long REFRESH_MS = 60_000;
    /** Hearth takes a report with no word for this long as nothing playing (the agent went quiet). */
    static final long STALE_MS = 2 * 60_000;
    /** A change waits this long for the next before it's sent (a new title brings a few callbacks at once). */
    static final long DEBOUNCE_MS = 1_000;
    /** A position this close to where the last report says playback should be is the same play going on. */
    static final long SLACK_MS = 2_000;
    /** Faster than any player plays: a speed past it isn't one. */
    static final float MAX_SPEED = 16f;
    static final Report NOTHING = new Report(null, null, IDLE, null, null, null, 0, -1, 0, 0f);

    private static final Pattern PACKAGE_NAME =
            Pattern.compile("[A-Za-z][A-Za-z0-9_]*(\\.[A-Za-z0-9_]+)+");

    private ProfilePlayback() {
    }

    /** What plays in a profile's user: its app (null when nothing), state and what the session says of it. */
    static final class Report {
        final String packageName;
        /** The app's name as that user's Android has it (the owner's may not have the app); may be null. */
        final String label;
        /** {@link #PLAYING}, {@link #PAUSED} or {@link #IDLE}. */
        final String state;
        final String title;
        final String artist;
        final String album;
        /** 0 when unknown. */
        final long durationMs;
        /** Where it was at {@link #positionAt} (epoch ms); -1 when unknown. */
        final long positionMs;
        final long positionAt;
        final float speed;

        Report(String packageName, String label, String state, String title, String artist, String album,
                long durationMs, long positionMs, long positionAt, float speed) {
            this.packageName = packageName;
            this.label = label;
            this.state = state;
            this.title = title;
            this.artist = artist;
            this.album = album;
            this.durationMs = durationMs;
            this.positionMs = positionMs;
            this.positionAt = positionAt;
            this.speed = speed;
        }

        boolean isIdle() {
            return IDLE.equals(state) || packageName == null;
        }

        /** The agent's message (AgentHub's protocol). */
        JSONObject toMessage() {
            try {
                JSONObject m = new JSONObject().put("type", "playback").put("state", isIdle() ? IDLE : state);
                if (isIdle()) return m;
                m.put("package", packageName);
                if (label != null) m.put("label", label);
                if (title != null) m.put("title", title);
                if (artist != null) m.put("artist", artist);
                if (album != null) m.put("album", album);
                if (durationMs > 0) m.put("duration", durationMs);
                if (positionMs >= 0) m.put("position", positionMs).put("positionAt", positionAt);
                m.put("speed", (double) speed);
                return m;
            } catch (JSONException e) {
                throw new IllegalArgumentException(e);
            }
        }

        /**
         * Whether this says the same as [last]: the same app, state and metadata, and a position where the last one
         * puts playback now (a session that only refreshes its position isn't a change).
         */
        boolean sameAs(Report last) {
            if (last == null) return false;
            if (!Objects.equals(packageName, last.packageName) || !Objects.equals(state, last.state)
                    || !Objects.equals(title, last.title) || !Objects.equals(artist, last.artist)
                    || !Objects.equals(album, last.album) || !Objects.equals(label, last.label)
                    || durationMs != last.durationMs || speed != last.speed) {
                return false;
            }
            if (positionMs < 0 || last.positionMs < 0) return positionMs < 0 && last.positionMs < 0;
            long expected = last.positionMs + (PLAYING.equals(state)
                    ? (long) ((positionAt - last.positionAt) * (double) speed) : 0);
            return Math.abs(expected - positionMs) <= SLACK_MS;
        }
    }

    /** The state a session's PlaybackState comes to (as Hearth's status says it for the owner's user). */
    static String stateOf(int playbackState) {
        switch (playbackState) {
            case PlaybackState.STATE_PLAYING:
            case PlaybackState.STATE_BUFFERING:
                return PLAYING;
            case PlaybackState.STATE_PAUSED:
                return PAUSED;
            default:
                return IDLE;
        }
    }

    /** The PlaybackState a state stands for, for MediaPosition. */
    static int playbackStateOf(String state) {
        return PLAYING.equals(state) ? PlaybackState.STATE_PLAYING
                : PAUSED.equals(state) ? PlaybackState.STATE_PAUSED : PlaybackState.STATE_NONE;
    }

    /**
     * A "playback" message as Hearth keeps it, checked (the agent is another user's app, so nothing is taken as is);
     * null when it isn't one. An unknown state, or a playing or paused one without a proper app, is nothing playing.
     */
    static Report parse(JSONObject message, long receivedAt) {
        if (message == null || !"playback".equals(message.optString("type"))) return null;
        String state = message.optString("state", IDLE);
        if (!PLAYING.equals(state) && !PAUSED.equals(state)) return NOTHING;
        String pkg = message.optString("package", "");
        if (pkg.length() > 255 || !PACKAGE_NAME.matcher(pkg).matches()) return NOTHING;
        long duration = message.optLong("duration", 0);
        if (duration < 0 || duration > AgentHub.MAX_PLAYED_MS) duration = 0;
        long position = message.has("position") ? message.optLong("position", -1) : -1;
        if (position < 0 || position > AgentHub.MAX_PLAYED_MS) position = -1;
        if (position >= 0 && duration > 0 && position > duration) position = duration;
        long at = message.optLong("positionAt", 0);
        if (at <= 0) at = receivedAt;
        double speed = message.optDouble("speed", PLAYING.equals(state) ? 1.0 : 0.0);
        if (Double.isNaN(speed) || speed < 0 || speed > MAX_SPEED) speed = PLAYING.equals(state) ? 1.0 : 0.0;
        return new Report(pkg, AgentHub.playedText(message.opt("label")), state,
                AgentHub.playedText(message.opt("title")), AgentHub.playedText(message.opt("artist")),
                AgentHub.playedText(message.opt("album")), duration, position, position >= 0 ? at : 0,
                (float) speed);
    }

    /** A profile's last report, as Hearth received it (wall clock). */
    static final class Kept {
        final Report report;
        final long receivedAt;

        Kept(Report report, long receivedAt) {
            this.report = report;
            this.receivedAt = receivedAt;
        }
    }

    /**
     * What plays in the profile's user now, from its agent's last report: null when the agent hasn't said (it isn't
     * connected, or has no notification access there); nothing playing once the report is stale.
     */
    static Report current(Kept kept, long now) {
        if (kept == null) return null;
        if (!kept.report.isIdle() && now - kept.receivedAt > STALE_MS) return NOTHING;
        return kept.report;
    }

    /**
     * Whether the active profile's playback is its agent's to report: the active profile is another user's (a kids
     * profile). Unknown (mid-switch) or the owner's own user: Hearth's own media sessions, as always.
     */
    static boolean usesAgent(long activeSerial, long ownerSerial) {
        return activeSerial >= 0 && ownerSerial >= 0 && activeSerial != ownerSerial;
    }

    /** Where the session's position was true, on the wall clock ([updatedElapsed] 0: as of now). */
    static long positionAt(long updatedElapsed, long elapsedNow, long wallNow) {
        return updatedElapsed > 0 ? wallNow - Math.max(0, elapsedNow - updatedElapsed) : wallNow;
    }

    /** Where what plays goes: the agent's connection to Hearth. */
    interface Sink {
        void send(JSONObject message);
    }

    /**
     * The agent's side: follows the media sessions in its own user (needs notification access there) and sends what
     * the session shown as now playing (the playing one, else the first, as Hearth's status picks) does. Every app
     * counts, HearthTube too; only Hearth's own sessions don't. Runs on the agent's handler.
     */
    static final class Watcher {
        private final Context mContext;
        private final Handler mHandler;
        private final Sink mSink;
        private final List<MediaController> mControllers = new ArrayList<>();
        private MediaSessionManager mManager;
        private Report mLast;
        private final MediaSessionManager.OnActiveSessionsChangedListener mListener = this::setControllers;
        private final Runnable mCheck = () -> check(false);
        private final Runnable mRefresh = new Runnable() {
            @Override
            public void run() {
                check(true);
            }
        };
        private final MediaController.Callback mCallback = new MediaController.Callback() {
            @Override
            public void onPlaybackStateChanged(PlaybackState state) {
                schedule();
            }

            @Override
            public void onMetadataChanged(MediaMetadata metadata) {
                schedule();
            }

            @Override
            public void onSessionDestroyed() {
                schedule();
            }
        };

        Watcher(Context context, Handler handler, Sink sink) {
            mContext = context;
            mHandler = handler;
            mSink = sink;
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
            setControllers(null);
            mHandler.removeCallbacks(mCheck);
            mHandler.removeCallbacks(mRefresh);
        }

        /** Sends what plays now, changed or not (Hearth just (re)connected). */
        void resend() {
            if (mManager == null) return;
            check(true);
        }

        /** Pauses every session here that is playing (Hearth asked: a notice that pauses). Whether one was. */
        boolean pause() {
            boolean any = false;
            for (MediaController controller : mControllers) {
                try {
                    PlaybackState state = controller.getPlaybackState();
                    if (state == null || state.getState() != PlaybackState.STATE_PLAYING) continue;
                    controller.getTransportControls().pause();
                    any = true;
                } catch (RuntimeException ignored) {
                    // A session that went away meanwhile
                }
            }
            return any;
        }

        private void setControllers(List<MediaController> controllers) {
            for (MediaController controller : mControllers) {
                try {
                    controller.unregisterCallback(mCallback);
                } catch (RuntimeException ignored) {
                }
            }
            mControllers.clear();
            if (controllers != null) {
                for (MediaController controller : controllers) {
                    if (mContext.getPackageName().equals(controller.getPackageName())) continue;
                    controller.registerCallback(mCallback, mHandler);
                    mControllers.add(controller);
                }
            }
            if (mManager != null) schedule();
        }

        private void schedule() {
            mHandler.removeCallbacks(mCheck);
            mHandler.postDelayed(mCheck, DEBOUNCE_MS);
        }

        /** Sends the report when it changed (or always: [force]); again in a while while it isn't idle. */
        private void check(boolean force) {
            mHandler.removeCallbacks(mCheck);
            mHandler.removeCallbacks(mRefresh);
            Report now = report(primary());
            if (force || !now.sameAs(mLast)) {
                mSink.send(now.toMessage());
                mLast = now;
            }
            if (!now.isIdle()) mHandler.postDelayed(mRefresh, REFRESH_MS);
        }

        /** The session shown as now playing: the playing one, else the first. */
        private MediaController primary() {
            MediaController first = null;
            for (MediaController controller : mControllers) {
                PlaybackState state = controller.getPlaybackState();
                if (state != null && state.getState() == PlaybackState.STATE_PLAYING) return controller;
                if (first == null) first = controller;
            }
            return first;
        }

        private Report report(MediaController controller) {
            if (controller == null) return NOTHING;
            PlaybackState playback = controller.getPlaybackState();
            String state = playback == null ? IDLE : stateOf(playback.getState());
            if (IDLE.equals(state)) return NOTHING;
            MediaMetadata metadata = controller.getMetadata();
            String pkg = controller.getPackageName();
            long position = playback.getPosition();
            long at = position >= 0 ? positionAt(playback.getLastPositionUpdateTime(), SystemClock.elapsedRealtime(),
                    System.currentTimeMillis()) : 0;
            long duration = metadata == null ? 0 : Math.max(0, metadata.getLong(MediaMetadata.METADATA_KEY_DURATION));
            return new Report(pkg, label(pkg), state,
                    text(metadata, MediaMetadata.METADATA_KEY_TITLE, MediaMetadata.METADATA_KEY_DISPLAY_TITLE),
                    text(metadata, MediaMetadata.METADATA_KEY_ARTIST, MediaMetadata.METADATA_KEY_DISPLAY_SUBTITLE),
                    text(metadata, MediaMetadata.METADATA_KEY_ALBUM), duration, position < 0 ? -1 : position, at,
                    playback.getPlaybackSpeed());
        }

        private String label(String pkg) {
            PackageManager pm = mContext.getPackageManager();
            try {
                return pm.getApplicationLabel(pm.getApplicationInfo(pkg, 0)).toString();
            } catch (PackageManager.NameNotFoundException | RuntimeException e) {
                return null;
            }
        }

        private static String text(MediaMetadata metadata, String... keys) {
            if (metadata == null) return null;
            for (String key : keys) {
                CharSequence value = metadata.getText(key);
                if (value != null && value.length() > 0) return value.toString();
            }
            return null;
        }
    }
}
