package com.thesiegs.hearth;

import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import android.os.PowerManager;
import android.util.Log;
import android.widget.Toast;

import org.json.JSONObject;

import java.util.HashSet;
import java.util.Map;
import java.util.Set;

/**
 * A quiet heads-up before a kid's bedtime or school time (the Hearth integration's "next_lock"): "Bedtime in 15 min",
 * then "in 5 min", over whatever is on, with no sound. Paired TVs only, kids profiles only, and only while the screen
 * is on. It's worked out again with each state document, profile change and screen on, and waits for the next mark
 * on the main thread. Each mark shows once for a profile and lock time.
 *
 * <p>And the same quiet heads-up when about 10 minutes of today's time are left, or of the category of the app in front
 * when that ends first ("10 min left today", "Games: 10 min left"; HaLocks.timeLeftHeadsUp), once per mark, group and
 * day: worked out again with each state document, screen on, profile change and app change.
 */
final class BedtimeHeadsUp {
    private static final String TAG = "HearthHeadsUp";
    private static final Handler sHandler = new Handler(Looper.getMainLooper());
    /** The next check, waiting on sHandler (main thread only). */
    private static Runnable sPending;
    /** "profile|at|mark" of the heads-ups shown (main thread only). */
    private static final Set<String> sTold = new HashSet<>();

    private BedtimeHeadsUp() {
    }

    /** Shows the heads-up that's due now, if any, and waits for the next one (main thread). */
    static void schedule(Context context) {
        Context app = context.getApplicationContext() != null ? context.getApplicationContext() : context;
        if (sPending != null) sHandler.removeCallbacks(sPending);
        sPending = null;
        if (!HaIntegration.isPaired(app)) return;
        String profile = LauncherAccessibilityService.getActiveProfileKey(app);
        if (profile == null || !ProfileUsers.isKids(app)) return;
        long now = TvClock.now(app);
        JSONObject entry = HaAllowance.entryFor(app, profile, now);
        timeLeft(app, profile, entry, now);
        Long at = HaLocks.nextLockAt(entry, now);
        if (at == null) return;
        int mark = HaLocks.headsUpMark(at, now);
        if (mark > 0 && isInteractive(app) && sTold.add(profile + "|" + at + "|" + mark)) {
            int minutes = HaLocks.minutesUntil(at, now);
            boolean school = "school_time".equals(HaLocks.nextLockKind(entry));
            String text = app.getString(school ? R.string.heads_up_school_time : R.string.heads_up_bedtime, minutes);
            Log.i(TAG, (school ? "School time" : "Bedtime") + " in " + minutes + " min");
            Toast.makeText(app, text, Toast.LENGTH_LONG).show();
        }
        long next = HaLocks.nextHeadsUpAt(at, now);
        if (next > 0) {
            sPending = () -> schedule(app);
            // A moment past the mark, so it's inside its stretch
            sHandler.postDelayed(sPending, next - now + 1_000);
        }
    }

    /** The app in front changed: its category may have fewer minutes left than today's time (main thread). */
    static void onForegroundChanged(Context context) {
        Context app = context.getApplicationContext() != null ? context.getApplicationContext() : context;
        if (!HaIntegration.isPaired(app)) return;
        String profile = LauncherAccessibilityService.getActiveProfileKey(app);
        if (profile == null || !ProfileUsers.isKids(app)) return;
        long now = TvClock.now(app);
        timeLeft(app, profile, HaAllowance.entryFor(app, profile, now), now);
    }

    /** Shows the time-left heads-up that's due for the app in front, once per profile, day, group and mark. */
    private static void timeLeft(Context app, String profile, JSONObject entry, long now) {
        String front = LauncherAccessibilityService.foregroundPackage();
        // On Hearth's own home only today's time counts
        if (front != null && front.equals(app.getPackageName())) front = null;
        Map<String, Object> due = HaLocks.timeLeftHeadsUp(entry, front);
        if (due == null || !isInteractive(app)) return;
        if (!sTold.add(profile + "|" + UsageToday.day(now) + "|left|" + due.get("group") + "|" + due.get("mark"))) return;
        int minutes = (Integer) due.get("minutes");
        Object name = due.get("name");
        String text = name != null ? app.getString(R.string.heads_up_group_left, minutes, name)
                : app.getString(R.string.heads_up_time_left, minutes);
        Log.i(TAG, (name != null ? "Category" : "Today's time") + ": " + minutes + " min left");
        Toast.makeText(app, text, Toast.LENGTH_LONG).show();
    }

    private static boolean isInteractive(Context context) {
        PowerManager power = (PowerManager) context.getSystemService(Context.POWER_SERVICE);
        return power == null || power.isInteractive();
    }
}
