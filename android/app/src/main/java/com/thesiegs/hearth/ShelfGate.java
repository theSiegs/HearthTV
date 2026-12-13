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
 * <li>A kid must be in Hearth's people map, and Hearth's rule ({@code hearth.kid_may_control}, asked for this entity
 * and action at the moment of the call) must allow both. Anything else fails closed: no answer, {@code ready: false},
 * an error, more than 5 s.</li>
 * </ol>
 * No PIN is asked for any action, for any tier (owner, design 2.2 M1).
 */
final class ShelfGate {
    private static final String TAG = "HearthShelfGate";

    /** Hearth's contract: an answer slower than this is no answer. */
    static final int KID_RULE_TIMEOUT_MS = 5000;

    /** What a kid tile may call: only what its tiles draw (design 2.2). */
    static final Map<String, Set<String>> KID_SERVICES;

    /** What an adult tile may call: the kid list, and helpers' switches. */
    static final Map<String, Set<String>> ADULT_SERVICES;

    static {
        Map<String, Set<String>> kid = new HashMap<>();
        kid.put("light", set("turn_on", "turn_off", "toggle"));
        kid.put("switch", set("turn_on", "turn_off", "toggle"));
        kid.put("fan", set("turn_on", "turn_off", "toggle"));
        kid.put("climate", set("set_temperature", "set_hvac_mode"));
        kid.put("cover", set("open_cover", "close_cover", "stop_cover", "set_cover_position"));
        kid.put("lock", set("lock", "unlock", "open"));
        kid.put("media_player", set("media_play_pause", "media_play", "media_pause", "media_next_track",
                "volume_set"));
        kid.put("scene", set("turn_on"));
        kid.put("script", set("turn_on"));
        KID_SERVICES = Collections.unmodifiableMap(kid);
        Map<String, Set<String>> adult = new HashMap<>(kid);
        adult.put("input_boolean", set("turn_on", "turn_off", "toggle"));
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
        if (entityId == null || !entityId.startsWith(domain + ".") || entityId.length() <= domain.length() + 1
                || !entityId.matches("[a-z0-9_]+\\.[a-z0-9_]+")) {
            return Refusal.NOT_ALLOWED;
        }
        Map<String, Set<String>> services = tier == ProfileTier.Tier.KID ? KID_SERVICES : ADULT_SERVICES;
        Set<String> allowed = services.get(domain);
        if (allowed == null || !allowed.contains(service)) return Refusal.NOT_ALLOWED;
        if (tier == ProfileTier.Tier.KID && !mapped) return Refusal.NOT_MAPPED;
        return null;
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
     * lock (bedtime, School time) in force (design 3.2).
     */
    static boolean kidMediaHeld(String domain, boolean allOutOfTime, boolean paused, boolean locked) {
        return "media_player".equals(domain) && (allOutOfTime || paused || locked);
    }

    /** kidMediaHeld for [profileKey] now, from what Hearth last said. */
    static boolean kidMediaHeld(Context context, String profileKey, String domain) {
        if (!"media_player".equals(domain)) return false;
        long now = TvClock.now(context);
        HaAllowance.Values values = HaAllowance.forProfile(context, profileKey, now);
        boolean paused = values.pausedUntil != null && now < values.pausedUntil;
        boolean locked = Allowance.lockedNow(HaAllowance.entryFor(context, profileKey, now), now);
        return kidMediaHeld(domain, values.allOutOfTime != null, paused, locked);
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

    /** Asks Hearth which of [entityIds] a kid may act on (with [action], for one call). Blocks; off the main thread. */
    static Map<String, Boolean> askHearth(Context context, List<String> entityIds, String action) {
        if (entityIds.isEmpty() || entityIds.size() > 500) return kidAnswer(null, entityIds, action);
        try {
            byte[] question = kidQuestion(entityIds, action).toString().getBytes(StandardCharsets.UTF_8);
            HaApi.Response response = HaApi.exchange(context, "POST",
                    "/api/services/hearth/kid_may_control?return_response", question, KID_RULE_TIMEOUT_MS);
            String raw = response.ok() && response.body != null
                    ? new String(response.body, StandardCharsets.UTF_8) : null;
            return kidAnswer(raw, entityIds, action);
        } catch (JSONException e) {
            return kidAnswer(null, entityIds, action);
        }
    }

    /** Whether [profileKey] is in Hearth's people map, as this TV last heard it. */
    static boolean mapped(Context context, String profileKey) {
        return profileKey != null && HaAllowance.people(context).containsKey(profileKey);
    }

    /** What the shelf may draw as acting for a kid: each of [entityIds] allowed by Hearth's rule now. */
    static Map<String, Boolean> kidMay(Context context, String profileKey, List<String> entityIds) {
        ProfileTier.Tier tier = ProfileTier.of(context, profileKey);
        if (tier != ProfileTier.Tier.KID || !mapped(context, profileKey)) return kidAnswer(null, entityIds, null);
        return askHearth(context, entityIds, null);
    }

    /** One shelf call, decided and made. Null when it went through, else why not. Blocks; off the main thread. */
    static Refusal call(Context context, String profileKey, String domain, String service, String entityId,
            Object value) {
        ProfileTier.Tier tier = ProfileTier.of(context, profileKey);
        Refusal refusal = precheck(tier, mapped(context, profileKey), domain, service, entityId);
        if (refusal != null) {
            Log.i(TAG, "Refused " + domain + "." + service + ": " + refusal);
            return refusal;
        }
        if (tier == ProfileTier.Tier.KID) {
            if (kidMediaHeld(context, profileKey, domain)) return Refusal.OUT_OF_TIME;
            Boolean allowed = askHearth(context, Collections.singletonList(entityId), domain + "." + service)
                    .get(entityId);
            if (!Boolean.TRUE.equals(allowed)) {
                Log.i(TAG, "Refused " + domain + "." + service + " for a kid: Hearth's rule");
                return Refusal.KID_RULE;
            }
            // The tier again: the profile may have changed while Hearth answered
            if (ProfileTier.of(context, profileKey) != ProfileTier.Tier.KID) return Refusal.TIER;
        }
        JSONObject state = needsState(domain, service) ? HaApi.state(context, entityId) : null;
        JSONObject body = body(domain, service, entityId, value, state);
        if (body == null) return Refusal.BAD_VALUE;
        return HaApi.callService(context, domain, service, body) ? null : Refusal.NO_ANSWER;
    }
}
