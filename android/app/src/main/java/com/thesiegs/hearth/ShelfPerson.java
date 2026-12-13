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

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Whose the person tiles are (design v2 §2, §6): the Google TV profile's person in Hearth's people map, keyed by the
 * full profile key, so two adults on user 0 get two different persons and adult A's stale key reads nothing while B
 * is on. Only for a profile whose tier is ADULT or KID now; never guessed from names.
 */
final class ShelfPerson {
    /** What Docket's lists said for one person: whether it's there at all, answered, and the person's own lists. */
    static final class Lists {
        /** Docket isn't installed (its service doesn't exist): no lists tile. */
        final boolean missing;
        /** Docket answered; false: the tile greys. */
        final boolean answered;
        final List<Map<String, Object>> lists;

        Lists(boolean missing, boolean answered, List<Map<String, Object>> lists) {
            this.missing = missing;
            this.answered = answered;
            this.lists = lists;
        }

        Map<String, Object> toMap() {
            Map<String, Object> out = new HashMap<>();
            out.put("missing", missing);
            out.put("answered", answered);
            out.put("lists", lists);
            return out;
        }
    }

    private ShelfPerson() {
    }

    /** The person entity id for [key]: only when [tier] is ADULT or KID and the people map names one. */
    static String person(ProfileTier.Tier tier, Map<String, String> people, String key) {
        if (key == null || people == null) return null;
        if (tier != ProfileTier.Tier.ADULT && tier != ProfileTier.Tier.KID) return null;
        String person = people.get(key);
        return person != null && person.matches("person\\.[a-z0-9_]+") ? person : null;
    }

    /** The person for [key] on this TV now. */
    static String person(Context context, String key) {
        return person(ProfileTier.of(context, key), HaAllowance.people(context), key);
    }

    /**
     * [person]'s own lists from Docket's answer to {@code docket.lists} ([raw], as the REST call returned it; [code]
     * its HTTP status): those whose {@code owners} name the person (by object id or entity id). Others' lists, private
     * or not, are never passed on.
     */
    static Lists ownLists(int code, String raw, String person) {
        if (code == 400 || code == 404) return new Lists(true, false, new ArrayList<>());
        List<Map<String, Object>> out = new ArrayList<>();
        if (person == null || raw == null || code < 200 || code >= 300) return new Lists(false, false, out);
        String objectId = person.substring(person.indexOf('.') + 1);
        try {
            JSONObject whole = new JSONObject(raw);
            JSONObject answer = whole.optJSONObject("service_response");
            if (answer == null) answer = whole;
            JSONArray lists = answer.optJSONArray("lists");
            if (lists == null) return new Lists(false, false, out);
            for (int i = 0; i < lists.length(); i++) {
                JSONObject list = lists.optJSONObject(i);
                if (list == null) continue;
                String entityId = list.optString("entity_id", "");
                if (!entityId.matches("todo\\.[a-z0-9_]+")) continue;
                JSONArray owners = list.optJSONArray("owners");
                boolean mine = false;
                for (int j = 0; owners != null && j < owners.length(); j++) {
                    String owner = owners.optString(j);
                    if (owner.equals(objectId) || owner.equals(person)) mine = true;
                }
                if (!mine) continue;
                Map<String, Object> one = new HashMap<>();
                one.put("entity_id", entityId);
                one.put("name", list.optString("name", entityId));
                one.put("private", list.optBoolean("private", false));
                out.add(one);
            }
            return new Lists(false, true, out);
        } catch (JSONException e) {
            return new Lists(false, false, out);
        }
    }

    /** [key]'s person's own lists, asked of Docket now with the panel's token. Blocks; off the main thread. */
    static Lists lists(Context context, String key) {
        String person = person(context, key);
        if (person == null) return new Lists(false, false, new ArrayList<>());
        HaApi.Response response = HaApi.exchange(context, "POST", "/api/services/docket/lists?return_response",
                "{}".getBytes(StandardCharsets.UTF_8), 5000);
        Lists lists = ownLists(response.code, response.body == null ? null
                : new String(response.body, StandardCharsets.UTF_8), person);
        // The profile may have changed while Docket answered: nothing of the last person's goes out
        return person.equals(person(context, key)) ? lists : new Lists(false, false, new ArrayList<>());
    }
}
