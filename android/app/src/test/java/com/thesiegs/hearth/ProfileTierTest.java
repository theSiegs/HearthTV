package com.thesiegs.hearth;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

import com.thesiegs.hearth.ProfileTier.Tier;

import org.junit.After;
import org.junit.Test;

/** ADULT only when everything says so; a kid is KID; anything uncertain (a switch under way included) is UNKNOWN. */
public class ProfileTierTest {
    private static final long OWNER = 0;
    private static final long KID = 11;
    private static final String ADULT_A = "user:0:alex";
    private static final String ADULT_B = "user:0:sam";
    private static final String KID_KEY = "user:11";

    @After
    public void noSwitch() {
        ProfileTier.switchEnded();
    }

    @Test
    public void theOwnersUnsupervisedProfileIsAdult() {
        assertEquals(Tier.ADULT, ProfileTier.decide(ADULT_A, ADULT_A, ADULT_A, OWNER, OWNER, false, false));
    }

    @Test
    public void aSupervisedProfileIsKid() {
        assertEquals(Tier.KID, ProfileTier.decide(KID_KEY, KID_KEY, KID_KEY, KID, OWNER, true, false));
        // Supervision wins even in the owner's user
        assertEquals(Tier.KID, ProfileTier.decide(ADULT_A, ADULT_A, ADULT_A, OWNER, OWNER, true, false));
    }

    @Test
    public void aKidsUserStoppedWhileTheirKeyIsStillStoredIsUnknown() {
        // The running user is the owner's again, but the stored active key still says the kid
        assertEquals(Tier.UNKNOWN, ProfileTier.decide(KID_KEY, KID_KEY, ADULT_A, OWNER, OWNER, false, false));
        // Two users running, or quiet mode unreadable: activeSerial gives UNKNOWN
        assertEquals(Tier.UNKNOWN,
                ProfileTier.decide(KID_KEY, KID_KEY, null, ProfileUsers.UNKNOWN, OWNER, null, false));
    }

    @Test
    public void twoAdultsInTheOwnersUserAcrossASwitch() {
        // A is on: B's stale key is refused, A's is ADULT
        assertEquals(Tier.UNKNOWN, ProfileTier.decide(ADULT_B, ADULT_A, ADULT_A, OWNER, OWNER, false, false));
        assertEquals(Tier.ADULT, ProfileTier.decide(ADULT_A, ADULT_A, ADULT_A, OWNER, OWNER, false, false));
        // B picked: nobody is ADULT until the switch has started
        ProfileTier.switchStarted(1_000);
        boolean pending = ProfileTier.switchPending(1_500);
        assertEquals(Tier.UNKNOWN, ProfileTier.decide(ADULT_A, ADULT_A, ADULT_A, OWNER, OWNER, false, pending));
        assertEquals(Tier.UNKNOWN, ProfileTier.decide(ADULT_B, ADULT_B, ADULT_B, OWNER, OWNER, false, pending));
        // startProfile: B is ADULT, A's key no longer is
        ProfileTier.switchEnded();
        pending = ProfileTier.switchPending(2_000);
        assertEquals(Tier.ADULT, ProfileTier.decide(ADULT_B, ADULT_B, ADULT_B, OWNER, OWNER, false, pending));
        assertEquals(Tier.UNKNOWN, ProfileTier.decide(ADULT_A, ADULT_B, ADULT_B, OWNER, OWNER, false, pending));
    }

    @Test
    public void anythingUncertainIsUnknown() {
        // A switch under way
        assertEquals(Tier.UNKNOWN, ProfileTier.decide(ADULT_A, ADULT_A, ADULT_A, OWNER, OWNER, false, true));
        assertEquals(Tier.UNKNOWN, ProfileTier.decide(KID_KEY, KID_KEY, KID_KEY, KID, OWNER, true, true));
        // Supervision unreadable
        assertEquals(Tier.UNKNOWN, ProfileTier.decide(ADULT_A, ADULT_A, ADULT_A, OWNER, OWNER, null, false));
        // Not settled: the active key isn't the running user's yet, or another adult's key on the same user
        assertEquals(Tier.UNKNOWN, ProfileTier.decide(ADULT_A, KID_KEY, ADULT_A, OWNER, OWNER, false, false));
        assertEquals(Tier.UNKNOWN, ProfileTier.decide(ADULT_A, ADULT_A, KID_KEY, KID, OWNER, true, false));
        assertEquals(Tier.UNKNOWN, ProfileTier.decide(ADULT_A, ADULT_B, ADULT_B, OWNER, OWNER, false, false));
        // Unsupervised but not the owner's user
        assertEquals(Tier.UNKNOWN, ProfileTier.decide("user:12", "user:12", "user:12", 12, OWNER, false, false));
        // Nothing known
        assertEquals(Tier.UNKNOWN, ProfileTier.decide(null, null, null, ProfileUsers.UNKNOWN, OWNER, false, false));
        assertEquals(Tier.UNKNOWN, ProfileTier.decide(ADULT_A, ADULT_A, ADULT_A, OWNER, ProfileUsers.UNKNOWN, false, false));
        assertEquals(Tier.UNKNOWN,
                ProfileTier.decide(ADULT_A, ADULT_A, ADULT_A, ProfileUsers.UNKNOWN, OWNER, false, false));
    }

    @Test
    public void aSwitchIsPendingFromThePickUntilItStartsOrIsCancelled() {
        assertFalse(ProfileTier.switchPending(1_000));
        ProfileTier.switchStarted(1_000);
        assertTrue(ProfileTier.switchPending(1_000));
        assertTrue(ProfileTier.switchPending(30_000));
        ProfileTier.switchEnded();
        assertFalse(ProfileTier.switchPending(30_000));
    }

    @Test
    public void aPickThatNeverCompletesTimesOutAfterAMinute() {
        ProfileTier.switchStarted(1_000);
        assertTrue(ProfileTier.switchPending(1_000 + ProfileTier.PENDING_LIMIT_MS - 1));
        assertFalse(ProfileTier.switchPending(1_000 + ProfileTier.PENDING_LIMIT_MS));
        assertTrue(ProfileTier.PENDING_LIMIT_MS >= 30_000);
    }

    @Test
    public void aClockBeforeThePickIsNotPending() {
        ProfileTier.switchStarted(5_000);
        assertFalse(ProfileTier.switchPending(4_000));
    }

    @Test
    public void aPickAtBootIsStillPending() {
        ProfileTier.switchStarted(0);
        assertTrue(ProfileTier.switchPending(0));
    }
}
