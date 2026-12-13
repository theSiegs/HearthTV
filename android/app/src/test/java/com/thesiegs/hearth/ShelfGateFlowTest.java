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

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * The gate's whole flow (ShelfGate.decide, remote, notice) against a fake Home Assistant and a fake clock: whatever
 * goes wrong, no service call reaches Home Assistant (security review of the shelf gate, 2026-12-13).
 */
public class ShelfGateFlowTest {
    private static final String YES = "{\"service_response\": {\"ready\": true, \"version\": 3, "
            + "\"entities\": {\"%s\": {\"allowed\": true}}, \"action\": {\"allowed\": true}}}";

    /** A fake TV and Home Assistant: each step can be slow, fail or change the tier. */
    static class FakePort implements ShelfGate.Port {
        long clock = 1_000_000;
        Tier tier = Tier.KID;
        /** The tier read after Hearth answers (null: unchanged). */
        Tier tierAfterAsk;
        boolean mapped = true;
        boolean mediaHeld;
        Set<String> room = new HashSet<>(Arrays.asList("light.den", "switch.den_fan", "media_player.den_tv",
                "climate.den"));
        JSONObject state;
        /** Hearth's raw answer; "%s" is the first id asked. Null: an error. */
        String hearth = YES;
        long hearthTakesMs = 100;
        long callTakesMs = 50;
        final List<String> asked = new ArrayList<>();
        final List<String> calls = new ArrayList<>();

        @Override
        public long now() {
            return clock;
        }

        @Override
        public Tier tier() {
            return tier;
        }

        @Override
        public boolean mapped() {
            return mapped;
        }

        @Override
        public boolean mediaHeld() {
            return mediaHeld;
        }

        @Override
        public Set<String> room() {
            return room;
        }

        @Override
        public JSONObject state(String entityId, int timeoutMs) {
            return state;
        }

        @Override
        public String askHearth(byte[] question, int timeoutMs) {
            String q = new String(question, StandardCharsets.UTF_8);
            asked.add(q);
            clock += hearthTakesMs;
            if (tierAfterAsk != null) tier = tierAfterAsk;
            if (hearth == null) return null;
            try {
                return String.format(hearth, new JSONObject(q).getJSONArray("entity_id").getString(0));
            } catch (Exception e) {
                return null;
            }
        }

        @Override
        public boolean callService(String domain, String service, JSONObject body, int timeoutMs) {
            clock += callTakesMs;
            calls.add(domain + "." + service + " " + body);
            return true;
        }
    }

    private static JSONObject state(String state, String key, Object value) throws Exception {
        JSONObject attributes = new JSONObject();
        if (key != null) attributes.put(key, value);
        return new JSONObject().put("state", state).put("attributes", attributes);
    }

    // 1. End to end: each failure of Hearth's rule reaches no service call

    @Test
    public void aKidsCallHearthAllowsGoesThrough() {
        FakePort port = new FakePort();
        assertNull(ShelfGate.decide(port, port.clock, "light", "turn_on", "light.den", null));
        assertEquals(1, port.calls.size());
        assertTrue(port.asked.get(0).contains("\"action\":\"light.turn_on\""));
    }

    @Test
    public void hearthFailingRefusesAndCallsNothing() {
        FakePort port = new FakePort();
        port.hearth = null;
        assertEquals(Refusal.KID_RULE, ShelfGate.decide(port, port.clock, "light", "turn_on", "light.den", null));
        assertTrue(port.calls.isEmpty());
    }

    @Test
    public void hearthNotReadyRefuses() {
        FakePort port = new FakePort();
        port.hearth = "{\"service_response\": {\"ready\": false, \"entities\": {\"%s\": {\"allowed\": true}}, "
                + "\"action\": {\"allowed\": true}}}";
        assertEquals(Refusal.KID_RULE, ShelfGate.decide(port, port.clock, "light", "turn_on", "light.den", null));
        assertTrue(port.calls.isEmpty());
    }

    @Test
    public void anAnswerLaterThanFiveSecondsIsNoAnswer() {
        // A slow or dripping answer: whatever the socket's timeouts let through, it took too long
        FakePort port = new FakePort();
        port.hearthTakesMs = 6_000;
        assertEquals(Refusal.KID_RULE, ShelfGate.decide(port, port.clock, "light", "turn_on", "light.den", null));
        assertTrue(port.calls.isEmpty());
    }

    @Test
    public void theTierChangingWhileHearthAnswersRefuses() {
        FakePort port = new FakePort();
        port.tierAfterAsk = Tier.UNKNOWN;
        assertEquals(Refusal.TIER, ShelfGate.decide(port, port.clock, "light", "turn_on", "light.den", null));
        assertTrue(port.calls.isEmpty());
    }

    @Test
    public void anAdultsTierIsReadAgainJustBeforeTheCall() throws Exception {
        FakePort port = new FakePort();
        port.tier = Tier.ADULT;
        port.state = state("heat", "min_temp", 10);
        port.state.getJSONObject("attributes").put("max_temp", 30);
        // The state read is where a switch would slip in: the port turns UNKNOWN on the next tier read
        ShelfGate.Port switching = new FakePort() {
            int reads;

            @Override
            public Tier tier() {
                return ++reads == 1 ? Tier.ADULT : Tier.UNKNOWN;
            }

            @Override
            public JSONObject state(String entityId, int timeoutMs) {
                return port.state;
            }
        };
        assertEquals(Refusal.TIER, ShelfGate.decide(switching, ((FakePort) switching).clock, "climate",
                "set_temperature", "climate.den", 21));
        assertTrue(((FakePort) switching).calls.isEmpty());
    }

    // 2. What the kid's shelf may hold, by Java's own reading of the room

    @Test
    public void aKidsCallOutsideTheRoomIsRefused() {
        FakePort port = new FakePort();
        assertEquals(Refusal.NOT_ALLOWED,
                ShelfGate.decide(port, port.clock, "light", "turn_on", "light.upstairs", null));
        assertTrue(port.asked.isEmpty());
        assertTrue(port.calls.isEmpty());
    }

    @Test
    public void aRoomThatCantBeReadRefusesAKid() {
        FakePort port = new FakePort();
        port.room = null;
        assertEquals(Refusal.NO_ANSWER, ShelfGate.decide(port, port.clock, "light", "turn_on", "light.den", null));
        assertTrue(port.calls.isEmpty());
    }

    @Test
    public void locksAndGarageDoorsAnywhereAreOnAKidsShelfOtherCoversArent() throws Exception {
        FakePort port = new FakePort();
        assertNull(ShelfGate.decide(port, port.clock, "lock", "lock", "lock.back_door", null));
        port.state = state("closed", "device_class", "garage");
        assertNull(ShelfGate.decide(port, port.clock, "cover", "close_cover", "cover.garage", null));
        port.state = state("open", "device_class", "blind");
        assertEquals(Refusal.NOT_ALLOWED,
                ShelfGate.decide(port, port.clock, "cover", "close_cover", "cover.bedroom_blind", null));
        assertEquals(2, port.calls.size());
    }

    @Test
    public void aSecondEntityHiddenInTheValueIsRefused() throws Exception {
        FakePort port = new FakePort();
        for (Object value : new Object[]{new JSONArray().put("light.upstairs"),
                new JSONObject().put("entity_id", "light.upstairs"), "light.upstairs", "50"}) {
            assertEquals(String.valueOf(value), Refusal.BAD_VALUE,
                    ShelfGate.decide(port, port.clock, "light", "turn_on", "light.den", value));
        }
        assertTrue(port.calls.isEmpty());
    }

    // 3. Kids never start media

    @Test
    public void aKidCantStartAnIdlePlayer() throws Exception {
        FakePort port = new FakePort();
        port.state = state("idle", null, null);
        assertEquals(Refusal.NOT_ALLOWED,
                ShelfGate.decide(port, port.clock, "media_player", "media_play_pause", "media_player.den_tv", null));
        port.state = state("paused", null, null);
        assertNull(ShelfGate.decide(port, port.clock, "media_player", "media_play_pause", "media_player.den_tv", null));
        assertEquals(1, port.calls.size());
    }

    @Test
    public void aKidsMediaWaitsWhileHeld() throws Exception {
        FakePort port = new FakePort();
        port.state = state("playing", null, null);
        port.mediaHeld = true;
        assertEquals(Refusal.OUT_OF_TIME,
                ShelfGate.decide(port, port.clock, "media_player", "media_next_track", "media_player.den_tv", null));
        assertTrue(port.calls.isEmpty());
    }

    // 8. A press queued behind a slow call is dropped, not run late

    @Test
    public void aPressQueuedTooLongIsDropped() {
        FakePort port = new FakePort();
        port.tier = Tier.ADULT;
        long pressedAt = port.clock;
        port.clock += 5_001;
        assertEquals(Refusal.NO_ANSWER, ShelfGate.decide(port, pressedAt, "light", "turn_on", "light.den", null));
        assertTrue(port.calls.isEmpty());
    }

    @Test
    public void aPressThatRunsOutOfTimeWhileHearthAnswersIsDropped() {
        // Hearth answered within its 5 s, but the press had already waited: past the press's deadline
        FakePort port = new FakePort();
        long pressedAt = port.clock;
        port.clock += 3_000;
        port.hearthTakesMs = 2_500;
        assertEquals(Refusal.KID_RULE, ShelfGate.decide(port, pressedAt, "light", "turn_on", "light.den", null));
        assertTrue(port.calls.isEmpty());
    }

    // 6. The remote's mapped buttons and notices' buttons go through the same gate

    @Test
    public void aRemoteButtonInAKidsProfileAsksHearthForTheDomainsOwnToggle() {
        FakePort port = new FakePort();
        port.hearth = null;
        assertEquals(Refusal.KID_RULE, ShelfGate.remote(port, port.clock, "switch.fireplace"));
        assertTrue(port.calls.isEmpty());
        assertTrue(port.asked.get(0).contains("\"action\":\"switch.toggle\""));
        port.hearth = YES;
        assertNull(ShelfGate.remote(port, port.clock, "switch.fireplace"));
        assertTrue(port.calls.get(0).startsWith("switch.toggle "));
    }

    @Test
    public void aRemoteButtonInAnUnknownProfileNeedsHearthToo() {
        FakePort port = new FakePort();
        port.tier = Tier.UNKNOWN;
        port.hearth = null;
        assertEquals(Refusal.KID_RULE, ShelfGate.remote(port, port.clock, "scene.movie_night"));
        assertTrue(port.calls.isEmpty());
    }

    @Test
    public void anAdultsRemoteButtonWorksAsBefore() {
        FakePort port = new FakePort();
        port.tier = Tier.ADULT;
        port.hearth = null;
        assertNull(ShelfGate.remote(port, port.clock, "light.den"));
        assertTrue(port.asked.isEmpty());
        assertTrue(port.calls.get(0).startsWith("homeassistant.toggle "));
    }

    @Test
    public void aKidsNoticeButtonNeedsHearthsYesForEveryEntity() throws Exception {
        FakePort port = new FakePort();
        // Only the first id asked is allowed by the fake: a list of two is refused
        JSONObject two = new JSONObject().put("entity_id", new JSONArray().put("switch.a").put("switch.b"));
        assertEquals(Refusal.KID_RULE, ShelfGate.notice(port, port.clock, "switch.turn_on", two));
        JSONObject one = new JSONObject().put("entity_id", "switch.a");
        assertNull(ShelfGate.notice(port, port.clock, "switch.turn_on", one));
        assertEquals(1, port.calls.size());
    }

    @Test
    public void aKidsNoticeButtonWithMoreThanEntitiesOrForHearthIsRefused() throws Exception {
        FakePort port = new FakePort();
        assertEquals(Refusal.NOT_ALLOWED, ShelfGate.notice(port, port.clock, "light.turn_on",
                new JSONObject().put("entity_id", "light.den").put("brightness", 255)));
        assertEquals(Refusal.NOT_ALLOWED, ShelfGate.notice(port, port.clock, "light.turn_on",
                new JSONObject().put("area_id", "den")));
        assertEquals(Refusal.NOT_ALLOWED, ShelfGate.notice(port, port.clock, "light.turn_on", null));
        assertEquals(Refusal.NOT_ALLOWED, ShelfGate.notice(port, port.clock, "hearth.grant_bonus",
                new JSONObject().put("entity_id", "sensor.alex")));
        assertEquals(Refusal.NOT_ALLOWED, ShelfGate.notice(port, port.clock, "not a service", null));
        assertTrue(port.asked.isEmpty());
        assertTrue(port.calls.isEmpty());
    }

    @Test
    public void anAdultsNoticeButtonSendsItsDataAsBefore() throws Exception {
        FakePort port = new FakePort();
        port.tier = Tier.ADULT;
        JSONObject data = new JSONObject().put("entity_id", "light.den").put("brightness", 255);
        assertNull(ShelfGate.notice(port, port.clock, "light.turn_on", data));
        assertTrue(port.calls.get(0).contains("brightness"));
    }

    // ShelfReach: Java's own reading of the room

    @Test
    public void theRoomIsTheAreasEntitiesAsTheFrontendListsThem() throws Exception {
        JSONArray areas = new JSONArray().put(new JSONObject().put("area_id", "den").put("name", "Den"))
                .put(new JSONObject().put("area_id", "kitchen").put("name", "Kitchen"));
        JSONArray devices = new JSONArray().put(new JSONObject().put("id", "d1").put("area_id", "den"))
                .put(new JSONObject().put("id", "d2").put("area_id", "kitchen"));
        JSONArray entities = new JSONArray()
                .put(new JSONObject().put("ei", "light.den").put("ai", "den"))
                .put(new JSONObject().put("ei", "switch.den_fan").put("di", "d1"))
                // Its own area wins over its device's
                .put(new JSONObject().put("ei", "light.moved").put("di", "d1").put("ai", "kitchen"))
                .put(new JSONObject().put("ei", "light.kitchen").put("di", "d2"))
                .put(new JSONObject().put("ei", "light.hidden").put("ai", "den").put("hb", true))
                .put(new JSONObject().put("ei", "switch.den_config").put("ai", "den").put("ec", 0))
                .put(new JSONObject().put("ei", "sensor.den_temp").put("ai", "den"));
        JSONObject display = new JSONObject().put("entities", entities);
        Set<String> room = ShelfReach.room("den", areas, devices, display);
        assertEquals(new HashSet<>(Arrays.asList("light.den", "switch.den_fan")), room);
        assertEquals(room, ShelfReach.room("DEN", areas, devices, display));
        assertNull(ShelfReach.room("Attic", areas, devices, display));
        assertNull(ShelfReach.room("Den", null, devices, display));
        assertFalse(ShelfReach.holds("light.den", null, null));
    }
}
