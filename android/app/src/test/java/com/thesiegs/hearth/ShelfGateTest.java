package com.thesiegs.hearth;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertTrue;

import com.thesiegs.hearth.ProfileTier.Tier;
import com.thesiegs.hearth.ShelfGate.Refusal;

import org.json.JSONArray;
import org.json.JSONObject;
import org.junit.Test;

import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.Set;

/** The shelf's one way to act: tier first, a whitelist per domain, a body built here, and Hearth's kid rule closed. */
public class ShelfGateTest {
    private static final List<String> IDS = Arrays.asList("light.den", "switch.fireplace");

    @Test
    public void anUnknownTierActsOnNothing() {
        assertEquals(Refusal.TIER, ShelfGate.precheck(Tier.UNKNOWN, true, "light", "turn_on", "light.den"));
        assertEquals(Refusal.TIER, ShelfGate.precheck(null, true, "light", "turn_on", "light.den"));
    }

    @Test
    public void anAdultMayCallWhatTheWhitelistHas() {
        assertNull(ShelfGate.precheck(Tier.ADULT, false, "light", "turn_on", "light.den"));
        assertNull(ShelfGate.precheck(Tier.ADULT, false, "lock", "unlock", "lock.front_door"));
        assertNull(ShelfGate.precheck(Tier.ADULT, false, "input_boolean", "turn_on", "input_boolean.guests"));
    }

    @Test
    public void noHearthOrScreenTimeServiceIsOnAnyList() {
        for (Map<String, Set<String>> list : Arrays.asList(ShelfGate.KID_SERVICES, ShelfGate.ADULT_SERVICES)) {
            for (String domain : Arrays.asList("hearth", "familylink", "microsoft_family_safety",
                    "nintendo_parental_controls", "homeassistant", "automation", "shell_command", "rest_command")) {
                assertFalse(domain, list.containsKey(domain));
            }
        }
        assertEquals(Refusal.NOT_ALLOWED,
                ShelfGate.precheck(Tier.ADULT, false, "hearth", "grant_bonus", "hearth.alex"));
    }

    @Test
    public void aServiceOffItsDomainsListIsRefused() {
        assertEquals(Refusal.NOT_ALLOWED, ShelfGate.precheck(Tier.ADULT, false, "light", "turn_off_all", "light.den"));
        assertEquals(Refusal.NOT_ALLOWED, ShelfGate.precheck(Tier.KID, true, "input_boolean", "turn_on",
                "input_boolean.guests"));
        assertEquals(Refusal.NOT_ALLOWED, ShelfGate.precheck(Tier.KID, true, "media_player", "play_media",
                "media_player.den"));
    }

    @Test
    public void theEntityMustBeOneIdOfTheCallsOwnDomain() {
        assertEquals(Refusal.NOT_ALLOWED, ShelfGate.precheck(Tier.ADULT, false, "light", "turn_on", "switch.den"));
        assertEquals(Refusal.NOT_ALLOWED, ShelfGate.precheck(Tier.ADULT, false, "light", "turn_on", null));
        assertEquals(Refusal.NOT_ALLOWED, ShelfGate.precheck(Tier.ADULT, false, "light", "turn_on", "light."));
        assertEquals(Refusal.NOT_ALLOWED, ShelfGate.precheck(Tier.ADULT, false, "light", "turn_on",
                "light.den,light.hall"));
        assertEquals(Refusal.NOT_ALLOWED, ShelfGate.precheck(Tier.ADULT, false, "light", "turn_on", "all"));
    }

    @Test
    public void aKidNotInHearthsPeopleMapIsRefused() {
        assertEquals(Refusal.NOT_MAPPED, ShelfGate.precheck(Tier.KID, false, "light", "turn_on", "light.den"));
        assertNull(ShelfGate.precheck(Tier.KID, true, "light", "turn_on", "light.den"));
    }

    @Test
    public void bodiesAreBuiltHereWithOneEntity() throws Exception {
        assertEquals("{\"entity_id\":\"light.den\"}",
                ShelfGate.body("light", "toggle", "light.den", null, null).toString());
        JSONObject dim = ShelfGate.body("light", "turn_on", "light.den", 40, null);
        assertEquals(40, dim.getInt("brightness_pct"));
        assertEquals(2, dim.length());
        assertEquals(0.3, ShelfGate.body("media_player", "volume_set", "media_player.den", 0.3, null)
                .getDouble("volume_level"), 1e-9);
        assertEquals(50, ShelfGate.body("cover", "set_cover_position", "cover.blinds", 50, null).getInt("position"));
    }

    @Test
    public void aValueOutsideItsRangeOrWhereNoneBelongsIsRefused() {
        assertNull(ShelfGate.body("light", "turn_on", "light.den", 140, null));
        assertNull(ShelfGate.body("light", "turn_on", "light.den", 40.5, null));
        assertNull(ShelfGate.body("light", "turn_on", "light.den", "40", null));
        assertNull(ShelfGate.body("media_player", "volume_set", "media_player.den", 1.5, null));
        assertNull(ShelfGate.body("media_player", "volume_set", "media_player.den", Double.NaN, null));
        assertNull(ShelfGate.body("cover", "set_cover_position", "cover.blinds", -1, null));
        assertNull(ShelfGate.body("light", "toggle", "light.den", 1, null));
        assertNull(ShelfGate.body("lock", "unlock", "lock.front", "1234", null));
    }

    @Test
    public void climateStaysInsideTheEntitysOwnRangeAndModes() throws Exception {
        JSONObject state = new JSONObject().put("attributes", new JSONObject()
                .put("min_temp", 60).put("max_temp", 75)
                .put("hvac_modes", new JSONArray(Arrays.asList("off", "heat"))));
        assertEquals(75, ShelfGate.body("climate", "set_temperature", "climate.den", 90, state)
                .getDouble("temperature"), 1e-9);
        assertEquals(60, ShelfGate.body("climate", "set_temperature", "climate.den", 40, state)
                .getDouble("temperature"), 1e-9);
        assertEquals(68, ShelfGate.body("climate", "set_temperature", "climate.den", 68, state)
                .getDouble("temperature"), 1e-9);
        assertEquals("heat", ShelfGate.body("climate", "set_hvac_mode", "climate.den", "heat", state)
                .getString("hvac_mode"));
        assertNull(ShelfGate.body("climate", "set_hvac_mode", "climate.den", "cool", state));
        // No state to judge by: refused, never sent unclamped
        assertNull(ShelfGate.body("climate", "set_temperature", "climate.den", 68, null));
        assertTrue(ShelfGate.needsState("climate", "set_temperature"));
        assertFalse(ShelfGate.needsState("light", "toggle"));
    }

    @Test
    public void hearthsAnswerAllowsOnlyWhatItSaysYesTo() {
        String raw = "{\"changed_states\": [], \"service_response\": {\"ready\": true, \"version\": 3,"
                + " \"entities\": {\"light.den\": {\"allowed\": true, \"reason\": null},"
                + " \"switch.fireplace\": {\"allowed\": false, \"reason\": \"kid_blocked\"}}}}";
        Map<String, Boolean> answer = ShelfGate.kidAnswer(raw, IDS, null);
        assertTrue(answer.get("light.den"));
        assertFalse(answer.get("switch.fireplace"));
    }

    @Test
    public void hearthsAnswerFailsClosed() {
        // No answer, not ready, unreadable, an id left out
        assertAllRefused(ShelfGate.kidAnswer(null, IDS, null));
        assertAllRefused(ShelfGate.kidAnswer("{\"service_response\": {\"ready\": false, \"entities\": "
                + "{\"light.den\": {\"allowed\": true}}}}", IDS, null));
        assertAllRefused(ShelfGate.kidAnswer("not json", IDS, null));
        assertAllRefused(ShelfGate.kidAnswer("{\"service_response\": {\"ready\": true}}", IDS, null));
        Map<String, Boolean> partial = ShelfGate.kidAnswer("{\"service_response\": {\"ready\": true, \"entities\": "
                + "{\"light.den\": {\"allowed\": true}}}}", IDS, null);
        assertFalse(partial.get("switch.fireplace"));
    }

    @Test
    public void aRefusedOrMissingActionRefusesTheCall() {
        String allowedEntity = "{\"service_response\": {\"ready\": true, \"entities\": "
                + "{\"light.den\": {\"allowed\": true}}%s}}";
        List<String> one = Collections.singletonList("light.den");
        assertTrue(ShelfGate.kidAnswer(String.format(allowedEntity, ", \"action\": {\"allowed\": true}"), one,
                "light.toggle").get("light.den"));
        assertFalse(ShelfGate.kidAnswer(String.format(allowedEntity, ", \"action\": {\"allowed\": false}"), one,
                "light.toggle").get("light.den"));
        assertFalse(ShelfGate.kidAnswer(String.format(allowedEntity, ""), one, "light.toggle").get("light.den"));
    }

    @Test
    public void theQuestionNamesTheEntitiesAndTheAction() throws Exception {
        JSONObject question = ShelfGate.kidQuestion(IDS, "light.toggle");
        assertEquals(2, question.getJSONArray("entity_id").length());
        assertEquals("light.toggle", question.getString("action"));
        assertFalse(ShelfGate.kidQuestion(IDS, null).has("action"));
    }

    @Test
    public void aKidsMediaWaitsWhileHearthHoldsTheirScreen() {
        assertFalse(ShelfGate.kidMediaHeld("media_player", true, false, false, false));
        assertTrue(ShelfGate.kidMediaHeld("media_player", true, true, false, false));
        assertTrue(ShelfGate.kidMediaHeld("media_player", true, false, true, false));
        assertTrue(ShelfGate.kidMediaHeld("media_player", true, false, false, true));
        // No word from Hearth today: held, never let go on no information
        assertTrue(ShelfGate.kidMediaHeld("media_player", false, false, false, false));
        // Lights and the rest aren't screen time
        assertFalse(ShelfGate.kidMediaHeld("light", false, true, true, true));
    }

    @Test
    public void aKidsListHasOnlyWhatTheirTilesDraw() {
        for (String[] call : new String[][]{{"light", "toggle"}, {"switch", "toggle"}, {"fan", "toggle"},
                {"media_player", "media_play"}, {"media_player", "media_pause"}, {"lock", "open"},
                {"cover", "set_cover_position"}}) {
            assertEquals(call[0] + "." + call[1], Refusal.NOT_ALLOWED,
                    ShelfGate.precheck(Tier.KID, true, call[0], call[1], call[0] + ".den"));
        }
        assertNull(ShelfGate.precheck(Tier.KID, true, "light", "turn_off", "light.den"));
        assertNull(ShelfGate.precheck(Tier.KID, true, "media_player", "media_play_pause", "media_player.den"));
    }

    private static void assertAllRefused(Map<String, Boolean> answer) {
        assertEquals(IDS.size(), answer.size());
        for (Boolean allowed : answer.values()) assertFalse(allowed);
    }
}
