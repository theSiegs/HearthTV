package com.thesiegs.hearth;

import static org.junit.Assert.assertEquals;

import org.junit.Test;

/**
 * Kid detection rule 1 (Glint's docs/contracts/kid-detection.md, "Hearth TV" row): on a TV Hearth TV is the authority
 * and decides from the profile user's Family Link supervision. Unknown never loosens: supervision that can't be read
 * keeps the profile's last known kid answer, and only then does Google TV's suspended apps guess count.
 */
public class KidRuleTest {
    /** supervised (null: can't be read), seen as a kid before, apps suspended in Hearth's user, expected. */
    private static final Object[][] CASES = {
            {true, false, false, true},
            {true, true, true, true},
            {false, false, false, false},
            {false, true, false, false},
            {false, false, true, false},
            {null, true, false, true},
            {null, false, true, true},
            {null, true, true, true},
            {null, false, false, false},
    };

    @Test
    public void theRulesTable() {
        for (Object[] c : CASES) {
            boolean suspended = (Boolean) c[2];
            assertEquals(java.util.Arrays.toString(c), c[3],
                    ProfileUsers.kidsDecision((Boolean) c[0], (Boolean) c[1], () -> suspended));
        }
    }

    @Test
    public void readableSupervisionDecidesWithoutTheGuess() {
        ProfileUsers.kidsDecision(true, false, () -> {
            throw new AssertionError("the suspended apps guess was read");
        });
        ProfileUsers.kidsDecision(false, false, () -> {
            throw new AssertionError("the suspended apps guess was read");
        });
    }

    @Test
    public void aProfileOnceSeenAsAKidStaysOneWhileUnreadable() {
        assertEquals(true, ProfileUsers.kidsDecision(null, true, () -> false));
    }
}
