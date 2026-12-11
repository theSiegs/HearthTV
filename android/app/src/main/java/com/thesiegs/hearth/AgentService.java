package com.thesiegs.hearth;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.Service;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.content.pm.ServiceInfo;
import android.database.ContentObserver;
import android.graphics.Rect;
import android.media.tv.TvContract;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.IBinder;
import android.os.Process;
import android.os.UserManager;
import android.provider.CalendarContract;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.File;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.PrintWriter;
import java.net.InetAddress;
import java.net.Socket;
import java.nio.charset.StandardCharsets;
import java.util.Calendar;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicLong;

/**
 * Hearth as an agent: when Hearth runs in another Google TV profile's user (one a parent approved Hearth for), it
 * shows nothing there and instead keeps this connection to Hearth in the owner's user (see {@link AgentHub}): it
 * reports this user's Watch Next and what plays here, and opens what Hearth asks for (via {@link AgentActivity}).
 * It starts with the profile (BOOT_COMPLETED, once Hearth has started it here the first time) and lives while the profile user runs.
 */
public class AgentService extends Service {
    private static final String TAG = "HearthAgent";
    private static final String PREFS = "ltv_agent";
    private static final String KEY = "key";
    private static final String HEARTH_ROW = "hearth_row";
    private static final String CHANNEL = "hearth_agent";
    private static final long RETRY_MS = 5_000;
    private static final long PING_MS = 30_000;
    private static final long WATCH_NEXT_DEBOUNCE_MS = 1_000;
    private static final long CALENDAR_DEBOUNCE_MS = 3_000;
    /** How often the calendars are read again anyway (a new day, an event that started). */
    private static final long CALENDAR_EVERY_MS = 15 * 60_000;
    /** The days of events the agent reports: from yesterday, so the home's week has all it needs. */
    private static final int CALENDAR_DAYS = 9;
    private static final long PIN_REPLY_SECONDS = 3;

    private static final AtomicLong sPinIds = new AtomicLong();
    private static final Map<Long, BlockingQueue<JSONObject>> sPinReplies = new ConcurrentHashMap<>();
    private static volatile String sPendingOpen;
    private static volatile String sListeningTo;
    private static volatile boolean sConnected;
    private static volatile AgentService sInstance;

    private HandlerThread mThread;
    private Handler mHandler;
    private volatile boolean mRunning;
    private volatile PrintWriter mOut;
    private volatile Socket mSocket;
    private volatile long mSerial = ProfileUsers.UNKNOWN;
    private ContentObserver mWatchNextObserver;
    private ContentObserver mCalendarObserver;

    /** Whether Hearth is running in a profile user other than the owner's (the system user), as an agent. */
    static boolean isAgent(Context context) {
        UserManager users = (UserManager) context.getSystemService(Context.USER_SERVICE);
        return users != null && !users.isSystemUser();
    }

    static void start(Context context) {
        Intent intent = new Intent(context, AgentService.class);
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent);
            } else {
                context.startService(intent);
            }
        } catch (RuntimeException e) {
            Log.w(TAG, "Couldn't start the agent: " + e);
        }
    }

    /** Keeps the key Hearth passed in the launch's source bounds, and reconnects with it. */
    static void rememberKey(Context context, Rect bounds) {
        if (bounds == null) return;
        String key = bounds.left + "," + bounds.top + "," + bounds.right + "," + bounds.bottom;
        SharedPreferences prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        if (key.equals(prefs.getString(KEY, null))) return;
        prefs.edit().putString(KEY, key).apply();
        AgentService service = sInstance;
        if (service != null) service.reconnect();
    }

    /** Hearth's Profile Pairing is handling this app: Hearth's voice here relays what it says (HearthVoiceService). */
    static boolean isListeningTo(String packageName) {
        return packageName != null && packageName.equals(sListeningTo);
    }

    /** Relays what an app said through Hearth's voice here to Profile Pairing in Hearth. */
    static void relaySpeech(String packageName, String text) {
        AgentService service = sInstance;
        if (service != null && text != null) service.send(json("type", "speech", "package", packageName, "text", text));
    }

    /**
     * Hearth's provider row as Hearth last sent it, in ProfileProvider's column order, for the provider here (a kid's
     * HearthTube in this user can't reach Hearth's). service_running says whether this agent is connected to
     * Hearth now. The wallpaper columns are this profile's own wallpaper as Hearth last sent it (AgentWallpaper);
     * before Hearth has, there's no picture here (wallpaper_stamp 0, wallpaper_kind "gradient": Hearth's gradient).
     * Defaults before the first.
     */
    static Object[] mirroredRow(Context context) {
        String[] columns = ProfileProvider.columns();
        Object[] values = new Object[columns.length];
        JSONObject row = null;
        try {
            String saved = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(HEARTH_ROW, null);
            if (saved != null) row = new JSONObject(saved);
        } catch (Exception e) {
            Log.w(TAG, "Hearth's saved row didn't read, starting without it: " + e.getClass().getSimpleName());
        }
        AgentWallpaper.Kept wallpaper = AgentWallpaper.kept(context);
        for (int i = 0; i < columns.length; i++) {
            Object value = row != null && !row.isNull(columns[i]) ? row.opt(columns[i]) : null;
            switch (columns[i]) {
                case "service_running":
                    value = sConnected && row != null ? 1 : 0;
                    break;
                case "wallpaper_stamp":
                    value = wallpaper != null && wallpaper.picture != null ? wallpaper.picture.lastModified() : 0;
                    break;
                case "wallpaper_kind":
                    // Without this profile's own yet: Hearth's gradient stands in (wallpaper_gradient, its brightness)
                    value = wallpaper != null ? wallpaper.kind : HearthWallpaper.KIND_GRADIENT;
                    break;
                case "wallpaper_version":
                    if (wallpaper != null) value = wallpaper.version;
                    break;
                case "wallpaper_gradient":
                    if (wallpaper != null && wallpaper.gradient != null) value = wallpaper.gradient;
                    break;
                case "wallpaper_brightness":
                    value = wallpaper != null ? wallpaper.brightness : null;
                    break;
                case "wallpaper_title":
                    value = wallpaper != null ? wallpaper.title : null;
                    break;
                case "wallpaper_credit":
                    value = wallpaper != null ? wallpaper.credit : null;
                    break;
                case "contract_version":
                    value = ProfileProvider.CONTRACT_VERSION;
                    break;
                default:
                    break;
            }
            values[i] = value;
        }
        return values;
    }

    /**
     * An app played this long in this profile's user (HearthTube reports its own): Hearth counts it today. False when
     * Hearth isn't connected, so nothing was passed on.
     */
    static boolean relayPlaying(String packageName, long ms) {
        AgentService service = sInstance;
        // Not connected: the caller keeps the time and reports it again later
        if (service == null || !sConnected) return false;
        service.send(json("type", "playing", "package", packageName, "ms", ms));
        return true;
    }

    /**
     * HearthTube started a video in this profile's user: Hearth keeps it for the parent. False when Hearth isn't
     * connected, so nothing was passed on and HearthTube keeps it to send again.
     */
    static boolean relayStarted(long timeMs, String videoId, String title, String channel, String channelId,
            boolean parentApproved) {
        AgentService service = sInstance;
        if (service == null || !sConnected) return false;
        service.send(json("type", "started", "t", timeMs, "v", videoId, "title", title != null ? title : "",
                "ch", channel != null ? channel : "", "cid", channelId != null ? channelId : "",
                "pa", parentApproved));
        return true;
    }

    /**
     * An app here asked for Hearth's time's up card ({@link TimeUpRequest#ACTION}): Hearth in the owner's user brings
     * its home up, with the card when this profile is out of time. False when Hearth isn't connected.
     */
    static boolean relayTimeUp(String packageName, String group) {
        AgentService service = sInstance;
        if (service == null || !sConnected) return false;
        service.send(json("type", "time_up", "package", packageName != null ? packageName : "",
                "group", group != null ? group : ""));
        return true;
    }

    /**
     * What a kids profile hid or blocked itself in HearthTube (the whole list): Hearth keeps it for the parent. False
     * when Hearth isn't connected; HearthTube sends it again later.
     */
    static boolean relayKidBlocks(String blocks) {
        AgentService service = sInstance;
        if (service == null || !sConnected) return false;
        service.send(json("type", "kid_blocks", "blocks", blocks));
        return true;
    }

    /** Checks a PIN with Hearth (it stays there); null when Hearth doesn't answer within a few seconds. */
    static Bundle verifyPinWithHearth(String pin) {
        AgentService service = sInstance;
        if (service == null || service.mOut == null) return null;
        long id = sPinIds.incrementAndGet();
        BlockingQueue<JSONObject> reply = new ArrayBlockingQueue<>(1);
        sPinReplies.put(id, reply);
        try {
            service.send(json("type", "verifyPin", "id", id, "pin", pin));
            JSONObject answer = reply.poll(PIN_REPLY_SECONDS, TimeUnit.SECONDS);
            if (answer == null) return null;
            Bundle result = new Bundle();
            result.putBoolean("ok", answer.optBoolean("ok"));
            if (answer.optInt("wait") > 0) result.putInt("wait_seconds", answer.optInt("wait"));
            return result;
        } catch (InterruptedException e) {
            return null;
        } finally {
            sPinReplies.remove(id);
        }
    }

    private void onConnectionChanged(boolean connected) {
        sConnected = connected;
        getContentResolver().notifyChange(ProfileProvider.activeUri(this), null);
    }

    /** Whether this agent is connected to Hearth now. */
    static boolean isConnected() {
        return sConnected;
    }

    /** Whether Hearth has asked to open something that hasn't been taken yet. */
    static boolean hasPendingOpen() {
        return sPendingOpen != null;
    }

    /** What Hearth asked to open, once (AgentActivity polls for it). */
    static String takePendingOpen() {
        String pending = sPendingOpen;
        sPendingOpen = null;
        return pending;
    }

    static void reportOpened(boolean ok) {
        AgentService service = sInstance;
        if (service != null) service.send(json("type", "opened", "ok", ok));
    }

    /**
     * Hides Hearth from this profile's own home (Google TV's): the full launcher screen gives way to AgentActivity,
     * which only Hearth itself opens. Done the first time Hearth runs here.
     */
    static void hideFromHome(Context context) {
        PackageManager pm = context.getPackageManager();
        pm.setComponentEnabledSetting(new ComponentName(context, AgentActivity.class),
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED, PackageManager.DONT_KILL_APP);
        pm.setComponentEnabledSetting(new ComponentName(context, MainActivity.class),
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED, PackageManager.DONT_KILL_APP);
    }

    @Override
    public void onCreate() {
        super.onCreate();
        sInstance = this;
        startInForeground();
        mThread = new HandlerThread("HearthAgent");
        mThread.start();
        mHandler = new Handler(mThread.getLooper());
        mRunning = true;
        // How long apps play in this profile's user, for its usage today in Hearth (needs notification access here)
        mPlaying = new PlayingClock(this, mHandler,
                (pkg, ms, now) -> send(json("type", "playing", "package", pkg, "ms", ms)));
        // What plays here (title, episode, how far it got), for this profile's watch history in Hearth (the same
        // notification access): Hearth's own recorder sees only the owner's user
        long mine = ((UserManager) getSystemService(Context.USER_SERVICE)).getSerialNumberForUser(Process.myUserHandle());
        mPlayback = new PlaybackRecorder(this, new PlaybackRecorder.Sink() {
            @Override
            public String profile() {
                return ProfileUsers.key(mine);
            }

            @Override
            public void record(String profile, String packageName, String title, String subtitle, long durationMs,
                    long positionMs, long now) {
                send(json("type", "played", "package", packageName, "title", title, "subtitle", subtitle,
                        "duration", durationMs, "position", positionMs));
            }
        });
        // What plays here now (any app's but Hearth's, HearthTube's too), for Hearth's status and remote API, which
        // can't see this user's sessions (the same notification access)
        mNowPlaying = new ProfilePlayback.Watcher(this, mHandler, this::send);
        mHandler.post(mPlayingTick);
        mWatchNextObserver = new ContentObserver(mHandler) {
            @Override
            public void onChange(boolean selfChange) {
                mHandler.removeCallbacks(mSendWatchNext);
                mHandler.postDelayed(mSendWatchNext, WATCH_NEXT_DEBOUNCE_MS);
            }
        };
        try {
            getContentResolver().registerContentObserver(TvContract.WatchNextPrograms.CONTENT_URI, true, mWatchNextObserver);
        } catch (RuntimeException e) {
            Log.w(TAG, "Can't watch Watch Next here: " + e);
        }
        mCalendarObserver = new ContentObserver(mHandler) {
            @Override
            public void onChange(boolean selfChange) {
                mHandler.removeCallbacks(mSendCalendar);
                mHandler.postDelayed(mSendCalendar, CALENDAR_DEBOUNCE_MS);
            }
        };
        watchCalendars();
        new Thread(this::connectLoop, "HearthAgent-socket").start();
    }

    /** Hears changes to this user's calendars (once it may read them: before, Android may refuse). */
    private boolean mWatchingCalendars;

    private void watchCalendars() {
        if (mWatchingCalendars || !TvCalendars.canRead(this)) return;
        try {
            getContentResolver().registerContentObserver(CalendarContract.CONTENT_URI, true, mCalendarObserver);
            mWatchingCalendars = true;
        } catch (RuntimeException e) {
            Log.w(TAG, "Can't watch the calendars here: " + e);
        }
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        return START_STICKY;
    }

    private void startInForeground() {
        NotificationManager notifications = getSystemService(NotificationManager.class);
        Notification.Builder builder;
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            notifications.createNotificationChannel(
                    new NotificationChannel(CHANNEL, getString(R.string.agent_channel_name), NotificationManager.IMPORTANCE_MIN));
            builder = new Notification.Builder(this, CHANNEL);
        } else {
            builder = new Notification.Builder(this);
        }
        Notification notification = builder.setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle("Hearth TV")
                .setContentText(getString(R.string.agent_notification_text))
                .build();
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(1, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE);
        } else {
            startForeground(1, notification);
        }
    }

    private void connectLoop() {
        long serial = ((UserManager) getSystemService(Context.USER_SERVICE))
                .getSerialNumberForUser(Process.myUserHandle());
        while (mRunning) {
            String key = getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, null);
            if (key != null) {
                session(serial, key);
                if (!mRunning) return;
            }
            synchronized (this) {
                if (!mRunning) return;
                try {
                    wait(RETRY_MS);
                } catch (InterruptedException e) {
                    return;
                }
            }
        }
    }

    /** One connection to Hearth, handled until it ends. Returns whether Hearth accepted this agent. */
    private boolean session(long serial, String key) {
        boolean connected = false;
        try (Socket socket = new Socket(InetAddress.getByName("127.0.0.1"), AgentHub.PORT)) {
            mSocket = socket;
            if (!mRunning) return false;
            PrintWriter out = new PrintWriter(socket.getOutputStream(), true);
            BufferedReader in = new BufferedReader(new InputStreamReader(socket.getInputStream(), StandardCharsets.UTF_8));
            String agentNonce = AgentAuth.nonce();
            out.println(new JSONObject().put("type", "hello").put("serial", serial).put("nonce", agentNonce)
                    .put("hasAdbKey", hasSharedKey())
                    .put("voiceDefault", ProfilePairingService.isVoiceDefault(this))
                    .put("wallpaperVersion", AgentWallpaper.versionHere(this)));
            // Hearth proves it has this agent's key before the agent proves it (AgentAuth): something else on the
            // port while Hearth isn't running learns nothing from the agent
            String line = in.readLine();
            JSONObject challenge = line != null ? new JSONObject(line) : new JSONObject();
            String hubNonce = challenge.optString("nonce");
            if (!"challenge".equals(challenge.optString("type")) || hubNonce.isEmpty() || !AgentAuth.verify(
                    AgentAuth.proof(key, AgentAuth.HUB, agentNonce, hubNonce), challenge.optString("proof", null))) {
                Log.i(TAG, "Not Hearth on its port, or Hearth refused this agent's key");
                return false;
            }
            out.println(new JSONObject().put("type", "auth")
                    .put("proof", AgentAuth.proof(key, AgentAuth.AGENT, agentNonce, hubNonce)).toString());
            line = in.readLine();
            JSONObject reply = line != null ? new JSONObject(line) : new JSONObject();
            if (!"welcome".equals(reply.optString("type"))) {
                Log.i(TAG, "Hearth refused this agent's key");
                return false;
            }
            Log.i(TAG, "Connected to Hearth as serial " + serial);
            mSerial = serial;
            mOut = out;
            connected = true;
            onConnectionChanged(true);
            mHandler.post(mSendWatchNext);
            mHandler.post(() -> {
                mLastCalendar = null;
                mSendCalendar.run();
            });
            mHandler.postDelayed(mPing, PING_MS);
            mHandler.post(mNowPlaying::resend);
            while ((line = in.readLine()) != null) onMessage(new JSONObject(line));
        } catch (Exception e) {
            Log.i(TAG, "Hearth unreachable: " + e.getMessage());
        } finally {
            mSocket = null;
            boolean wasConnected = mOut != null;
            mOut = null;
            sListeningTo = null;
            if (wasConnected) onConnectionChanged(false);
            mHandler.removeCallbacks(mPing);
        }
        return connected;
    }

    /** One message from Hearth (the protocol is in {@link AgentHub}). */
    private void onMessage(JSONObject message) {
        switch (message.optString("type")) {
            case "open":
                sPendingOpen = message.optString("intent");
                break;
            case "listen":
                sListeningTo = message.isNull("package") ? null : message.optString("package");
                Log.i(TAG, "Listening to " + sListeningTo);
                break;
            case "hearth": {
                JSONObject row = message.optJSONObject("row");
                if (row != null) {
                    getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
                            .putString(HEARTH_ROW, row.toString()).apply();
                    getContentResolver().notifyChange(ProfileProvider.activeUri(this), null);
                }
                break;
            }
            case "wallpaper":
                // This profile's own wallpaper (AgentWallpaper): HearthTube here shows it
                if (AgentWallpaper.store(this, message, ProfileUsers.key(mSerial))) {
                    getContentResolver().notifyChange(ProfileProvider.activeUri(this), null);
                }
                break;
            case "pinResult": {
                BlockingQueue<JSONObject> reply = sPinReplies.get(message.optLong("id"));
                if (reply != null) reply.offer(message);
                break;
            }
            case "calendarRefresh":
                mHandler.post(() -> {
                    mLastCalendar = null;
                    mSendCalendar.run();
                });
                break;
            case "pausePlayback":
                // A Hearth integration notice for this kid asks to pause (notices v2): what plays here pauses
                mHandler.post(() -> {
                    if (mNowPlaying != null) mNowPlaying.pause();
                });
                break;
            case "forgetAdbKey":
                // Hearth no longer shares its adb key with the profiles' copies: delete the one an older version sent
                forgetSharedKey();
                break;
            default:
                break;
        }
    }

    private synchronized void reconnect() {
        notifyAll();
    }

    /**
     * Queues the message for Hearth on the agent's thread, in order: callers include the main thread, where Android
     * refuses socket writes (NetworkOnMainThreadException).
     */
    private void send(JSONObject message) {
        if (message == null || mOut == null) return;
        String line = message.toString();
        mHandler.post(() -> {
            PrintWriter out = mOut;
            if (out != null) out.println(line);
        });
    }

    /** How many entries the agent last sent (for its log); -1 before the first. */
    private int mWatchNextSent = -1;

    private final Runnable mSendWatchNext = () -> {
        JSONArray rows = new JSONArray();
        for (Map<String, Object> row : WatchNextRows.read(this)) rows.put(new JSONObject(row));
        if (rows.length() != mWatchNextSent) {
            Log.i(TAG, "Watch Next here: " + rows.length() + " entries" + (canReadWatchNext() ? ""
                    : " (only Hearth's own: it may not read the other apps' entries here yet)"));
            mWatchNextSent = rows.length();
        }
        send(json("type", "watchNext", "rows", rows));
    };

    private boolean canReadWatchNext() {
        return checkSelfPermission(ProfileAppAccess.READ_TV_LISTINGS) == PackageManager.PERMISSION_GRANTED;
    }

    /** What the agent last sent about the calendars (null: send the next reading whatever it is). */
    private String mLastCalendar;

    /**
     * Sends Hearth this user's Google calendars and their events from yesterday on (TvCalendars' maps), when they
     * changed; and reads them again every {@link #CALENDAR_EVERY_MS}. Every calendar here that syncs and shows: a
     * kids profile's user has its one account.
     */
    private final Runnable mSendCalendar = new Runnable() {
        @Override
        public void run() {
            mHandler.removeCallbacks(this);
            mHandler.postDelayed(this, CALENDAR_EVERY_MS);
            if (mOut == null) return;
            try {
                JSONObject message = new JSONObject().put("type", "calendar");
                boolean access = TvCalendars.canRead(AgentService.this);
                message.put("access", access);
                JSONArray calendars = new JSONArray();
                JSONArray events = new JSONArray();
                if (access) {
                    watchCalendars();
                    List<TvCalendars.Cal> shown = TvCalendars.shown(TvCalendars.readAll(AgentService.this), null);
                    for (Map<String, Object> calendar : TvCalendars.toMaps(shown)) {
                        calendars.put(new JSONObject(calendar));
                    }
                    Calendar from = Calendar.getInstance();
                    from.set(Calendar.HOUR_OF_DAY, 0);
                    from.set(Calendar.MINUTE, 0);
                    from.set(Calendar.SECOND, 0);
                    from.set(Calendar.MILLISECOND, 0);
                    from.add(Calendar.DAY_OF_MONTH, -1);
                    Calendar to = (Calendar) from.clone();
                    to.add(Calendar.DAY_OF_MONTH, CALENDAR_DAYS);
                    for (Map<String, Object> event : TvCalendars.events(AgentService.this, shown,
                            from.getTimeInMillis(), to.getTimeInMillis())) {
                        events.put(new JSONObject(event));
                    }
                }
                message.put("calendars", calendars).put("events", events);
                String line = message.toString();
                if (line.equals(mLastCalendar)) return;
                mLastCalendar = line;
                Log.i(TAG, "Calendars here: " + (access ? calendars.length() + " calendars, " + events.length()
                        + " events" : "not allowed to read them"));
                send(message);
            } catch (Exception e) {
                Log.w(TAG, "Couldn't read the calendars here: " + e);
            }
        }
    };

    private PlayingClock mPlaying;
    private PlaybackRecorder mPlayback;
    private ProfilePlayback.Watcher mNowPlaying;
    /** Starts counting and recording once notification access is there, and hands over what's played so far. */
    private final Runnable mPlayingTick = new Runnable() {
        @Override
        public void run() {
            if (mPlaying.ensureStarted()) mPlaying.flush();
            mNowPlaying.ensureStarted();
            // Its callbacks run on the main thread (its own handler); starting it twice changes nothing
            new Handler(getMainLooper()).post(() -> {
                if (mRunning) mPlayback.ensureStarted();
            });
            mHandler.postDelayed(this, PING_MS);
        }
    };

    private final Runnable mPing = new Runnable() {
        @Override
        public void run() {
            send(json("type", "ping"));
            mHandler.postDelayed(this, PING_MS);
        }
    };

    /**
     * Whether this copy still holds owner-Hearth's adb key, which Hearth up to 2026.10.60 handed to the profiles'
     * copies. Hearth no longer does; it tells a copy that reports having it to forget it ({@link #forgetSharedKey}).
     */
    private boolean hasSharedKey() {
        return new File(new File(getFilesDir(), "selfadb"), "adbkey").exists();
    }

    /** Deletes the adb key an older Hearth shared with this copy. Nothing here uses it any more. */
    private void forgetSharedKey() {
        File dir = new File(getFilesDir(), "selfadb");
        File[] files = dir.listFiles();
        if (files == null) return;
        boolean all = true;
        for (File file : files) {
            if (!file.delete()) all = false;
        }
        if (all) dir.delete();
        Log.i(TAG, all ? "Forgot the adb key an older Hearth shared" : "Couldn't delete all of the shared adb key");
    }

    private static JSONObject json(Object... pairs) {
        try {
            JSONObject object = new JSONObject();
            for (int i = 0; i + 1 < pairs.length; i += 2) object.put((String) pairs[i], pairs[i + 1]);
            return object;
        } catch (Exception e) {
            return null;
        }
    }

    @Override
    public void onDestroy() {
        mRunning = false;
        if (mPlaying != null) mHandler.post(mPlaying::stop);
        if (mNowPlaying != null) mHandler.post(mNowPlaying::stop);
        // On the main thread, where its callbacks run
        if (mPlayback != null) mPlayback.stop();
        // Ends the socket thread's read, so it stops handling Hearth's messages and Hearth sees the agent go.
        Socket socket = mSocket;
        if (socket != null) {
            try {
                socket.close();
            } catch (IOException e) {
                Log.w(TAG, "Couldn't close the connection to Hearth: " + e);
            }
        }
        reconnect();
        if (mWatchNextObserver != null) getContentResolver().unregisterContentObserver(mWatchNextObserver);
        if (mCalendarObserver != null && mWatchingCalendars) {
            getContentResolver().unregisterContentObserver(mCalendarObserver);
        }
        if (mHandler != null) mHandler.removeCallbacks(mSendCalendar);
        if (mThread != null) mThread.quitSafely();
        if (sInstance == this) sInstance = null;
        super.onDestroy();
    }

    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }
}
