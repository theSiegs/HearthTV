package com.thesiegs.hearth;

import android.content.SharedPreferences;

/**
 * Home Assistant's Hearth seems to be gone: it said the household was removed there (410 "removed"), or it has answered
 * for a week that it has no Hearth integration (HaIntegration.goneLongEnough). The TV doesn't unpair itself for that:
 * it asks an adult in Hearth's Bell (HearthBellItems) whether it should stop using Home Assistant. Unpair does what
 * unpairing for a removed integration does; Keep hides the question until {@link #REASK_MS} later, when it is asked
 * again while the condition still holds; a normal answer from Hearth (2xx) drops it at once. The condition and when to
 * ask next are kept in the TV's Home Assistant preferences, so they last across restarts. Until an adult answers
 * Unpair, the TV keeps its pairing and its rules for Home Assistant being away. Never in a kids profile: there the
 * question isn't listed, popped up or answered, since unpairing frees the TV from Home Assistant's rules.
 * Nothing here knows about Android but the preferences, so the rules can be tested alone.
 */
final class HaUnpairAsk {
    /** Why it asks: Home Assistant said the household was removed. */
    static final String REMOVED = "removed";
    /** Why it asks: a week (and {@link HaIntegration#UNPAIR_AFTER_GONE_ANSWERS} answers) of no Hearth integration. */
    static final String GONE = "gone";
    /** After Keep, the question comes back this much later (by Hearth's time) if the condition still holds. */
    static final long REASK_MS = 24 * 60 * 60_000L;

    static final String REASON_KEY = "ha_unpair_ask_reason";
    static final String NEXT_KEY = "ha_unpair_ask_next";

    private HaUnpairAsk() {
    }

    /** Why it asks ({@link #REMOVED} or {@link #GONE}), or null when nothing is pending. */
    static String pending(SharedPreferences prefs) {
        String reason = prefs.getString(REASON_KEY, null);
        return REMOVED.equals(reason) || GONE.equals(reason) ? reason : null;
    }

    /**
     * The condition holds: the question is pending from now on. Already pending, it keeps when it is asked next (a Keep
     * isn't undone by the next answer saying the same); only the reason may change. Whether it wasn't pending before.
     */
    static boolean raise(SharedPreferences prefs, String reason, long now) {
        if (pending(prefs) != null) {
            if (!reason.equals(prefs.getString(REASON_KEY, null))) prefs.edit().putString(REASON_KEY, reason).apply();
            return false;
        }
        prefs.edit().putString(REASON_KEY, reason).putLong(NEXT_KEY, now).apply();
        return true;
    }

    /** Hearth answered normally again (or the TV was paired or unpaired): no question. Whether one was pending. */
    static boolean clear(SharedPreferences prefs) {
        boolean was = prefs.contains(REASON_KEY) || prefs.contains(NEXT_KEY);
        if (was) prefs.edit().remove(REASON_KEY).remove(NEXT_KEY).apply();
        return was;
    }

    /**
     * When the pending question is to be shown from ({@code now} or earlier: it is shown now), or -1 when none is
     * pending. A next time more than {@link #REASK_MS} ahead can only come from Hearth's clock going back: it is
     * shown now.
     */
    static long dueAt(SharedPreferences prefs, long now) {
        if (pending(prefs) == null) return -1;
        long next = prefs.getLong(NEXT_KEY, 0);
        return next - now > REASK_MS ? now : next;
    }

    /** Whether the question shows now (in an adult's Bell). */
    static boolean due(SharedPreferences prefs, long now) {
        long at = dueAt(prefs, now);
        return at >= 0 && at <= now;
    }

    /** Keep: the question goes, and comes back {@link #REASK_MS} later if still pending. Whether one was pending. */
    static boolean keep(SharedPreferences prefs, long now) {
        if (pending(prefs) == null) return false;
        prefs.edit().putLong(NEXT_KEY, now + REASK_MS).apply();
        return true;
    }

    /**
     * Whether the profile on screen may answer it (Unpair or Keep): never a kids profile, and only while one is pending.
     * Unpair also needs the Parent PIN (asked on the Flutter side, as for Hearth's other parent-only actions).
     */
    static boolean mayAnswer(boolean kids, SharedPreferences prefs) {
        return !kids && pending(prefs) != null;
    }

    /** Whether the question is listed, or pops up, for the profile on screen. */
    static boolean shows(boolean kids, SharedPreferences prefs, long now) {
        return !kids && due(prefs, now);
    }
}
