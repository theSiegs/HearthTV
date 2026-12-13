/*
 * Hearth
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

package com.thesiegs.hearth;

import android.content.Context;
import android.os.SystemClock;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * The home shelf's one way to act on Home Assistant (design v2 §3.3, §6). Dart says what it wants (profile key,
 * domain, service, entity, value); Java decides and builds the call itself:
 * <ol>
 * <li>The profile's tier is read again now ({@link ProfileTier#of}): UNKNOWN (a switch pending, a stale key, an
 * unreadable user) is refused.</li>
 * <li>The service must be on its domain's whitelist, and the body is built here from the one entity id and a checked
 * value: nothing from Dart passes through. No {@code hearth.*} or screen-time service is on any list.</li>
 * <li>A kid must be in Hearth's people map; the entity must be one a kid's tile may hold, as Java reads the TV's
 * room itself ({@link ShelfReach}); a player must already be playing or paused; and Hearth's rule
 * ({@code hearth.kid_may_control}, asked for this entity and action at the moment of the call) must allow both.
 * Anything else fails closed: no answer, {@code ready: false}, an error, an answer later than 5 s.</li>
 * <li>A press has {@link #CALL_DEADLINE_MS} from the moment it reached Java: one queued behind a slow call, or held up
 * by a slow Home Assistant, is dropped rather than run late. The tier is read once more just before the call.</li>
 * </ol>
 * The remote's mapped buttons ({@link #remote}) and Home Assistant notices' buttons ({@link #notice}) go through the
 * same tier and rule: an adult's as before, a kid's or an unknown profile's only with Hearth's yes.
 * No PIN is asked for any action, for any tier (owner, design 2.2 M1).
 */
final class ShelfGate {
    private static final String TAG = "HearthShelfGate";

    /** Hearth's contract: an answer slower than this is no answer. */
    static final int KID_RULE_TIMEOUT_MS = 5000;

    /** From the press to the call: later than this a press is dropped, not run late. */
    static final int CALL_DEADLINE_MS = 5000;

    /** A notice's button names at most this many entities for a kid. */
    static final int NOTICE_MAX_ENTITIES = 20;

    /** What a kid tile may call: only what its tiles draw (design 2.2). */
    static final Map<String, Set<String>> KID_SERVICES;

    /** What an adult tile may call: the kid list, and helpers' switches. */
    static final Map<String, Set<String>> ADULT_SERVICES;

    static {
        Map<String, Set<String>> kid = new HashMap<>();
        kid.put("light", set("turn_on", "turn_off"));
        kid.put("switch", set("turn_on", "turn_off"));
        kid.put("fan", set("turn_on", "turn_off"));
        kid.put("climate", set("set_temperature", "set_hvac_mode"));
        kid.put("cover", set("open_cover", "close_cover", "stop_cover"));
        kid.put("lock", set("lock", "unlock"));
        kid.put("media_player", set("media_play_pause", "media_next_track", "volume_set"));
        kid.put("scene", set("turn_on"));
        kid.put("script", set("turn_on"));
        KID_SERVICES = Collections.unmodifiableMap(kid);
        Map<String, Set<String>> adult = new HashMap<>(kid);
        adult.put("input_boolean", set("turn_on", "turn_off"));
        ADULT_SERVICES = Collections.unmodifiableMap(adult);
    }

    private static Set<String> set(String... services) {
        return Collections.unmodifiableSet(new HashSet<>(Arrays.asList(services)));
    }

    /** Why a call was refused; null for none. Dart says one line for some of them. */
    enum Refusal { TIER, NOT_ALLOWED, BAD_VALUE, NOT_MAPPED, KID_RULE, OUT_OF_TIME, NO_ANSWER }

    private ShelfGate() {
    }

    /**
     * The rule before anyone is asked: [tier] now, whether a kid's profile is in Hearth's people map, and the call.
     * Null when the call may go on (a kid's still waits for Hearth's rule).
     */
    static Refusal precheck(ProfileTier.Tier tier, boolean mapped, String domain, String service, String entityId) {
        if (tier == null || tier == ProfileTier.Tier.UNKNOWN) return Refusal.TIER;
        if (!entityOf(domain, entityId)) return Refusal.NOT_ALLOWED;
        Map<String, Set<String>> services = tier == ProfileTier.Tier.KID ? KID_SERVICES : ADULT_SERVICES;
        Set<String> allowed = services.get(domain);
        if (allowed == null || !allowed.contains(service)) return Refusal.NOT_ALLOWED;
        if (tier == ProfileTier.Tier.KID && !mapped) return Refusal.NOT_MAPPED;
        return null;
    }

    /** Whether [entityId] is a plain entity id in [domain]. */
    static boolean entityOf(String domain, String entityId) {
        return domain != null && entityId != null && entityId.startsWith(domain + ".")
                && entityId.length() > domain.length() + 1 && entityId.matches("[a-z0-9_]+\\.[a-z0-9_]+");
    }

    /**
     * The call's body, built here: {@code entity_id} and, for a service that takes one, the [value] checked against
     * the entity's own [state] (climate's range and modes). Null when the value isn't acceptable.
     */
    static JSONObject body(String domain, String service, String entityId, Object value, JSONObject state) {
        try {
            JSONObject body = new JSONObject().put("entity_id", entityId);
            JSONObject attributes = state == null ? null : state.optJSONObject("attributes");
            switch (domain + "." + service) {
                case "light.turn_on":
                    if (value == null) return body;
                    Integer pct = whole(value);
                    if (pct == null || pct < 0 || pct > 100) return null;
                    return body.put("brightness_pct", pct);
                case "climate.set_temperature": {
                    Double t = number(value);
                    if (t == null || attributes == null) return null;
                    double min = attributes.optDouble("min_temp", Double.NaN);
                    double max = attributes.optDouble("max_temp", Double.NaN);
                    if (Double.isNaN(min) || Double.isNaN(max) || min > max) return null;
                    return body.put("temperature", Math.max(min, Math.min(max, t)));
                }
                case "climate.set_hvac_mode": {
                    if (!(value instanceof String) || attributes == null) return null;
                    JSONArray modes = attributes.optJSONArray("hvac_modes");
                    if (modes == null) return null;
                    for (int i = 0; i < modes.length(); i++) {
                        if (value.equals(modes.optString(i))) return body.put("hvac_mode", value);
                    }
                    return null;
                }
                case "media_player.volume_set": {
                    Double v = number(value);
                    if (v == null || v < 0 || v > 1) return null;
                    return body.put("volume_level", v);
                }
                case "cover.set_cover_position": {
                    Integer p = whole(value);
                    if (p == null || p < 0 || p > 100) return null;
                    return body.put("position", p);
                }
                default:
                    // Plain on/off/toggle/open/close/stop/lock/unlock/play/pause/next: no data, so a value is wrong
                    return value == null ? body : null;
            }
        } catch (JSONException e) {
            return null;
        }
    }

    /**
     * A kid's media is refused while Hearth holds their screen: all screen time used up today, a family pause, or a
     * lock (bedtime, School time) in force (design 3.2). With no word from Hearth today ([known] false) it is held
     * too: a mapped kid's media is never let go on no information.
     */
    static boolean kidMediaHeld(String domain, boolean known, boolean allOutOfTime, boolean paused, boolean locked) {
        return "media_player".equals(domain) && (!known || allOutOfTime || paused || locked);
    }

    /** kidMediaHeld for [profileKey]'s media now, from what Hearth last said. */
    static boolean kidMediaHeld(Context context, String profileKey) {
        long now = TvClock.now(context);
        HaAllowance.Values values = HaAllowance.forProfile(context, profileKey, now);
        boolean paused = values.pausedUntil != null && now < values.pausedUntil;
        boolean locked = Allowance.lockedNow(HaAllowance.entryFor(context, profileKey, now), now);
        return kidMediaHeld("media_player", values.checkedAt != null, values.allOutOfTime != null, paused, locked);
    }

    /** Whether a service needs the entity's state to build its body. */
    static boolean needsState(String domain, String service) {
        return "climate".equals(domain);
    }

    private static Double number(Object value) {
        if (!(value instanceof Number)) return null;
        double d = ((Number) value).doubleValue();
        return Double.isNaN(d) || Double.isInfinite(d) ? null : d;
    }

    private static Integer whole(Object value) {
        Double d = number(value);
        return d == null || d != Math.rint(d) ? null : d.intValue();
    }

    /**
     * Hearth's answer for [entityIds] (and [action], when given), as the REST call returned it: each id allowed or
     * not. Fails closed: an id missing from the answer, {@code ready: false}, a refused action or an answer that
     * can't be read leaves every id refused.
     */
    static Map<String, Boolean> kidAnswer(String raw, List<String> entityIds, String action) {
        Map<String, Boolean> out = new LinkedHashMap<>();
        for (String id : entityIds) out.put(id, false);
        if (raw == null) return out;
        try {
            JSONObject whole = new JSONObject(raw);
            // REST wraps a response-only service's answer
            JSONObject answer = whole.optJSONObject("service_response");
            if (answer == null) answer = whole;
            if (!answer.optBoolean("ready", false)) return out;
            if (action != null) {
                JSONObject verdict = answer.optJSONObject("action");
                if (verdict == null || !verdict.optBoolean("allowed", false)) return out;
            }
            JSONObject entities = answer.optJSONObject("entities");
            if (entities == null) return out;
            for (String id : entityIds) {
                JSONObject verdict = entities.optJSONObject(id);
                out.put(id, verdict != null && verdict.optBoolean("allowed", false));
            }
        } catch (JSONException e) {
            return out;
        }
        return out;
    }

    /** The request asking Hearth about [entityIds] (and [action]). */
    static JSONObject kidQuestion(List<String> entityIds, String action) throws JSONException {
        JSONObject question = new JSONObject().put("entity_id", new JSONArray(entityIds));
        if (action != null) question.put("action", action);
        return question;
    }

    /** Whether Hearth answered at all ({@code ready: true}), as opposed to an answer that allows nothing. */
    static boolean answered(String raw) {
        if (raw == null) return false;
        try {
            JSONObject whole = new JSONObject(raw);
            JSONObject answer = whole.optJSONObject("service_response");
            if (answer == null) answer = whole;
            return answer.optBoolean("ready", false) && answer.optJSONObject("entities") != null;
        } catch (JSONException e) {
            return false;
        }
    }

    /** What the gate reads and does, behind one face so tests drive every step without a network or a TV. */
    interface Port {
        /** A monotonic clock, in ms. */
        long now();

        /** The profile's tier, read now. */
        ProfileTier.Tier tier();

        /** Whether the profile is in Hearth's people map. */
        boolean mapped();

        /** Whether Hearth holds the kid's media now (kidMediaHeld). */
        boolean mediaHeld();

        /** The TV's room as Java reads it (ShelfReach); null when it can't be read. */
        Set<String> room();

        /** An entity's state object, or null. */
        JSONObject state(String entityId, int timeoutMs);

        /** Hearth's raw answer to [question] (hearth.kid_may_control over REST), or null on any failure. */
        String askHearth(byte[] question, int timeoutMs);

        boolean callService(String domain, String service, JSONObject body, int timeoutMs);
    }

    /** One ask of Hearth's rule, and whether Hearth answered in time. */
    static final class Asked {
        final boolean answered;
        final Map<String, Boolean> allowed;

        Asked(boolean answered, Map<String, Boolean> allowed) {
            this.answered = answered;
            this.allowed = allowed;
        }
    }

    /**
     * Asks Hearth about [entityIds] (with [action] for one call), by [deadline] on the port's clock. An answer that
     * took longer than KID_RULE_TIMEOUT_MS, or came after the deadline, is no answer: everything refused.
     */
    static Asked ask(Port port, List<String> entityIds, String action, long deadline) {
        Map<String, Boolean> none = kidAnswer(null, entityIds, action);
        if (entityIds.isEmpty() || entityIds.size() > 500) return new Asked(false, none);
        long start = port.now();
        long budget = Math.min(KID_RULE_TIMEOUT_MS, deadline - start);
        if (budget <= 0) return new Asked(false, none);
        String raw;
        try {
            raw = port.askHearth(kidQuestion(entityIds, action).toString().getBytes(StandardCharsets.UTF_8),
                    (int) budget);
        } catch (JSONException e) {
            return new Asked(false, none);
        }
        long end = port.now();
        if (end - start > KID_RULE_TIMEOUT_MS || end > deadline) {
            Log.i(TAG, "Hearth's rule answered late: refused");
            return new Asked(false, none);
        }
        return new Asked(answered(raw), kidAnswer(raw, entityIds, action));
    }

    /** Whether [profileKey] is in Hearth's people map, as this TV last heard it. */
    static boolean mapped(Context context, String profileKey) {
        return profileKey != null && HaAllowance.people(context).containsKey(profileKey);
    }

    /** What the shelf may draw as acting for a kid: each of [entityIds] allowed by Hearth's rule now. */
    static Asked kidMay(Context context, String profileKey, List<String> entityIds) {
        Port port = port(context, profileKey);
        if (port.tier() != ProfileTier.Tier.KID || !port.mapped()) {
            return new Asked(true, kidAnswer(null, entityIds, null));
        }
        // What a kid's first press will need, read now rather than in the press's 5 s
        ShelfReach.warm(context);
        return ask(port, entityIds, null, port.now() + KID_RULE_TIMEOUT_MS);
    }

    private static int left(Port port, long deadline) {
        return (int) Math.max(1, deadline - port.now());
    }

    private static boolean playing(JSONObject state) {
        String now = state == null ? "" : state.optString("state");
        return "playing".equals(now) || "paused".equals(now);
    }

    /**
     * The last checks and the call: not past the deadline, the tier unchanged since the first read, then the call
     * with what time is left.
     */
    private static Refusal finish(Port port, ProfileTier.Tier tier, long deadline, String domain, String service,
            JSONObject body) {
        if (port.now() > deadline) {
            Log.i(TAG, "Dropped " + domain + "." + service + ": too late");
            return Refusal.NO_ANSWER;
        }
        if (port.tier() != tier) return Refusal.TIER;
        return port.callService(domain, service, body, left(port, deadline)) ? null : Refusal.NO_ANSWER;
    }

    /** One shelf call, decided and made through [port]; [pressedAt] on the port's clock. Null when it went through. */
    static Refusal decide(Port port, long pressedAt, String domain, String service, String entityId, Object value) {
        long deadline = pressedAt + CALL_DEADLINE_MS;
        if (port.now() > deadline) return Refusal.NO_ANSWER;
        ProfileTier.Tier tier = port.tier();
        Refusal refusal = precheck(tier, tier == ProfileTier.Tier.KID && port.mapped(), domain, service, entityId);
        if (refusal != null) {
            Log.i(TAG, "Refused " + domain + "." + service + ": " + refusal);
            return refusal;
        }
        JSONObject state = null;
        if (tier == ProfileTier.Tier.KID) {
            if ("media_player".equals(domain) && port.mediaHeld()) return Refusal.OUT_OF_TIME;
            Set<String> room = port.room();
            if (room == null) return Refusal.NO_ANSWER;
            boolean needState = "media_player".equals(domain) || needsState(domain, service)
                    || (!room.contains(entityId) && entityId.startsWith("cover."));
            if (needState) {
                state = port.state(entityId, left(port, deadline));
                if (state == null) return Refusal.NO_ANSWER;
            }
            if (!ShelfReach.holds(entityId, room, state)) {
                Log.i(TAG, "Refused " + domain + "." + service + " for a kid: not on their shelf");
                return Refusal.NOT_ALLOWED;
            }
            // Kids never start media: only a player already playing or paused
            if ("media_player".equals(domain) && !playing(state)) return Refusal.NOT_ALLOWED;
            Boolean allowed = ask(port, Collections.singletonList(entityId), domain + "." + service, deadline)
                    .allowed.get(entityId);
            if (!Boolean.TRUE.equals(allowed)) {
                Log.i(TAG, "Refused " + domain + "." + service + " for a kid: Hearth's rule");
                return Refusal.KID_RULE;
            }
        }
        if (state == null && needsState(domain, service)) state = port.state(entityId, left(port, deadline));
        JSONObject body = body(domain, service, entityId, value, state);
        if (body == null) return Refusal.BAD_VALUE;
        return finish(port, tier, deadline, domain, service, body);
    }

    /**
     * A remote button mapped to [entityId], pressed at [pressedAt]: an adult's as before (toggle, or turn on a scene
     * or script); a kid's or an unknown profile's only with Hearth's yes for that entity and action.
     */
    static Refusal remote(Port port, long pressedAt, String entityId) {
        long deadline = pressedAt + CALL_DEADLINE_MS;
        if (port.now() > deadline) return Refusal.NO_ANSWER;
        String domain = entityId == null || !entityId.contains(".") ? "" : entityId.substring(0, entityId.indexOf('.'));
        String call = HaApi.serviceFor(domain);
        if (call == null || !entityOf(domain, entityId)) return Refusal.NOT_ALLOWED;
        ProfileTier.Tier tier = port.tier();
        if (tier == null) tier = ProfileTier.Tier.UNKNOWN;
        if (tier != ProfileTier.Tier.ADULT) {
            // The domain's own toggle, so Hearth's rule is asked about the action that runs
            if (call.startsWith("homeassistant.")) call = domain + ".toggle";
            if (tier == ProfileTier.Tier.KID && "media_player".equals(domain) && port.mediaHeld()) {
                return Refusal.OUT_OF_TIME;
            }
            Boolean allowed = ask(port, Collections.singletonList(entityId), call, deadline).allowed.get(entityId);
            if (!Boolean.TRUE.equals(allowed)) {
                Log.i(TAG, "Refused a remote button's " + call + ": Hearth's rule");
                return Refusal.KID_RULE;
            }
        }
        String[] parts = call.split("\\.", 2);
        try {
            return finish(port, tier, deadline, parts[0], parts[1], new JSONObject().put("entity_id", entityId));
        } catch (JSONException e) {
            return Refusal.BAD_VALUE;
        }
    }

    /**
     * The entity ids a notice's button [data] names, when that is all it says (only {@code entity_id}: one id or a
     * list of up to NOTICE_MAX_ENTITIES); null otherwise.
     */
    static List<String> noticeEntities(String domain, JSONObject data) {
        if (data == null || data.length() != 1 || !data.has("entity_id")) return null;
        List<String> ids = new java.util.ArrayList<>();
        Object raw = data.opt("entity_id");
        if (raw instanceof String) {
            ids.add((String) raw);
        } else if (raw instanceof JSONArray) {
            JSONArray list = (JSONArray) raw;
            for (int i = 0; i < list.length(); i++) {
                Object one = list.opt(i);
                if (!(one instanceof String)) return null;
                ids.add((String) one);
            }
        } else {
            return null;
        }
        if (ids.isEmpty() || ids.size() > NOTICE_MAX_ENTITIES) return null;
        for (String id : ids) if (!id.matches("[a-z0-9_]+\\.[a-z0-9_]+")) return null;
        return ids;
    }

    /**
     * A Home Assistant notice's button, pressed at [pressedAt]: [service] with [data]. An adult's as before. A kid's
     * or an unknown profile's only when the data names nothing but entities, never Hearth's own services, and Hearth's
     * rule allows every one of them for that action.
     */
    static Refusal notice(Port port, long pressedAt, String service, JSONObject data) {
        long deadline = pressedAt + CALL_DEADLINE_MS;
        if (port.now() > deadline) return Refusal.NO_ANSWER;
        if (service == null || !service.matches("[a-z0-9_]+\\.[a-z0-9_]+")) return Refusal.NOT_ALLOWED;
        String[] parts = service.split("\\.", 2);
        ProfileTier.Tier tier = port.tier();
        if (tier == null) tier = ProfileTier.Tier.UNKNOWN;
        if (tier == ProfileTier.Tier.ADULT) return finish(port, tier, deadline, parts[0], parts[1], data);
        if ("hearth".equals(parts[0])) return Refusal.NOT_ALLOWED;
        List<String> ids = noticeEntities(parts[0], data);
        if (ids == null) return Refusal.NOT_ALLOWED;
        if (tier == ProfileTier.Tier.KID && "media_player".equals(parts[0]) && port.mediaHeld()) {
            return Refusal.OUT_OF_TIME;
        }
        Map<String, Boolean> allowed = ask(port, ids, service, deadline).allowed;
        for (String id : ids) {
            if (!Boolean.TRUE.equals(allowed.get(id))) {
                Log.i(TAG, "Refused a notice's " + service + ": Hearth's rule");
                return Refusal.KID_RULE;
            }
        }
        try {
            JSONObject body = new JSONObject().put("entity_id", ids.size() == 1 ? ids.get(0) : new JSONArray(ids));
            return finish(port, tier, deadline, parts[0], parts[1], body);
        } catch (JSONException e) {
            return Refusal.BAD_VALUE;
        }
    }

    /** The real port: this TV, its profile [profileKey], and Home Assistant over REST with the panel's token. */
    static Port port(Context context, String profileKey) {
        Context app = context.getApplicationContext() != null ? context.getApplicationContext() : context;
        return new Port() {
            @Override
            public long now() {
                return SystemClock.elapsedRealtime();
            }

            @Override
            public ProfileTier.Tier tier() {
                return ProfileTier.of(app, profileKey);
            }

            @Override
            public boolean mapped() {
                return ShelfGate.mapped(app, profileKey);
            }

            @Override
            public boolean mediaHeld() {
                return kidMediaHeld(app, profileKey);
            }

            @Override
            public Set<String> room() {
                return ShelfReach.room(app);
            }

            @Override
            public JSONObject state(String entityId, int timeoutMs) {
                HaApi.Response response = HaApi.exchange(app, "GET", "/api/states/" + entityId, null, timeoutMs);
                if (!response.ok() || response.body == null) return null;
                try {
                    return new JSONObject(new String(response.body, StandardCharsets.UTF_8));
                } catch (JSONException e) {
                    return null;
                }
            }

            @Override
            public String askHearth(byte[] question, int timeoutMs) {
                HaApi.Response response = HaApi.exchange(app, "POST",
                        "/api/services/hearth/kid_may_control?return_response", question, timeoutMs);
                return response.ok() && response.body != null
                        ? new String(response.body, StandardCharsets.UTF_8) : null;
            }

            @Override
            public boolean callService(String domain, String service, JSONObject body, int timeoutMs) {
                byte[] bytes = (body == null ? new JSONObject() : body).toString().getBytes(StandardCharsets.UTF_8);
                return HaApi.exchange(app, "POST", "/api/services/" + domain + "/" + service, bytes, timeoutMs).ok();
            }
        };
    }

    /** One shelf call, pressed at [pressedAt] (elapsedRealtime). Null when it went through. Blocks; off the main thread. */
    static Refusal call(Context context, String profileKey, long pressedAt, String domain, String service,
            String entityId, Object value) {
        return decide(port(context, profileKey), pressedAt, domain, service, entityId, value);
    }
}
