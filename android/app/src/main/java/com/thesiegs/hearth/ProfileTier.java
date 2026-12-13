package com.thesiegs.hearth;

import android.content.Context;
import android.os.SystemClock;

/**
 * Who is at the TV, for things that trust an adult more than a kid: ADULT, KID, or UNKNOWN whenever that can't be
 * said for sure. One sentence: ADULT is the owner's user, not supervised, no profile switch under way, and the
 * profile key asked about is both the active key and the key of the user that runs now; KID is supervised with the
 * same matches; everything else is UNKNOWN. Callers treat UNKNOWN like a kid.
 *
 * Only reads profile state. The one thing it keeps is {@link #switchPending}: set where the accessibility service
 * notes a pick in Google TV's chooser, cleared when the profile starts or the switch is cancelled, and over by itself
 * {@link #PENDING_LIMIT_MS} after it was set, so a pick that never completes can't hold anything at UNKNOWN.
 */
final class ProfileTier {
    enum Tier { ADULT, KID, UNKNOWN }

    /** Twice the longest profile user start seen; never below 30 s. */
    static final long PENDING_LIMIT_MS = 60_000;

    private static final long NONE = Long.MIN_VALUE;

    /** When a switch was picked (elapsed realtime), {@link #NONE} for none. */
    private static volatile long sPendingSince = NONE;

    private ProfileTier() {
    }

    /** A profile was picked in Google TV's chooser at [now] (elapsed realtime); its user hasn't started yet. */
    static void switchStarted(long now) {
        sPendingSince = now;
    }

    /** The picked profile started, or the switch was cancelled. */
    static void switchEnded() {
        sPendingSince = NONE;
    }

    /** Whether a switch is under way at [now]: picked, not started or cancelled, and not older than the limit. */
    static boolean switchPending(long now) {
        long since = sPendingSince;
        return since != NONE && now >= since && now - since < PENDING_LIMIT_MS;
    }

    /**
     * The rule, from what was read: [key] the profile key asked about; [activeKey] the active profile's key; [liveKey]
     * the key of the user that runs now; [serial] that user's serial; [ownerSerial] the owner's; [supervised] whether
     * that user is supervised (null: unreadable).
     */
    static Tier decide(String key, String activeKey, String liveKey, long serial, long ownerSerial,
            Boolean supervised, boolean switchPending) {
        if (key == null || switchPending || serial == ProfileUsers.UNKNOWN) return Tier.UNKNOWN;
        if (!key.equals(activeKey) || !key.equals(liveKey)) return Tier.UNKNOWN;
        if (Boolean.TRUE.equals(supervised)) return Tier.KID;
        if (Boolean.FALSE.equals(supervised) && serial == ownerSerial && ownerSerial != ProfileUsers.UNKNOWN) {
            return Tier.ADULT;
        }
        return Tier.UNKNOWN;
    }

    /** The tier of the active profile now. */
    static Tier active(Context context) {
        return of(context, LauncherAccessibilityService.getActiveProfileKey(context));
    }

    /** The tier of the profile [key], read now. */
    static Tier of(Context context, String key) {
        long serial = ProfileUsers.activeSerial(context);
        String liveKey = serial == ProfileUsers.UNKNOWN ? null : ProfileUsers.profileKey(context, serial);
        return decide(key, LauncherAccessibilityService.getActiveProfileKey(context), liveKey, serial,
                ProfileUsers.ownerSerial(context), ProfileUsers.isSupervised(context, serial),
                switchPending(SystemClock.elapsedRealtime()));
    }
}
