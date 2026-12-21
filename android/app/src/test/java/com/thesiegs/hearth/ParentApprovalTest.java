package com.thesiegs.hearth;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

import org.junit.Test;

/** Parent approval through the Hearth integration (parent_approval): what the TV makes of its answers. */
public class ParentApprovalTest {
    @Test
    public void onlyAnOldOrUnreachableIntegrationLeavesItToTheTvsOwnToken() {
        assertTrue(ParentApproval.fallsBack("unsupported"));
        assertTrue(ParentApproval.fallsBack("unreachable"));
        // The integration's own refusals stand: the TV doesn't go around them
        for (String refusal : new String[]{"no_phone", "too_often", "not_sent", "not_paired", "bad_request", "failed",
                null}) {
            assertFalse(refusal, ParentApproval.fallsBack(refusal));
        }
    }

    @Test
    public void theIntegrationsStatusesBecomeTheDialogsStates() {
        assertEquals(ParentApproval.ALLOWED, ParentApproval.stateFor("allowed"));
        assertEquals(ParentApproval.DENIED, ParentApproval.stateFor("denied"));
        assertEquals(ParentApproval.PENDING, ParentApproval.stateFor("pending"));
        for (String ended : new String[]{"expired", "withdrawn", "", "ALLOWED", null}) {
            assertEquals(String.valueOf(ended), ParentApproval.EXPIRED, ParentApproval.stateFor(ended));
        }
    }
}
