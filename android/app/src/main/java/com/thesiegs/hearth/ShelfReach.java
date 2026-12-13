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
import org.json.JSONObject;

import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;

/**
 * What a kid's shelf may hold, read by Java itself, so the gate never takes Dart's word for which entity (design 2.2
 * §3.3 step 4): the entities of this TV's area as the frontend lists them (not hidden, not config or diagnostic, in a
 * room domain; an entity's own area wins over its device's), and from anywhere in the house its locks and its garage,
 * door and gate covers. Read with the panel's token over the non-admin registry lists, kept a few minutes.
 */
final class ShelfReach {
    private static final String TAG = "HearthShelfReach";

    /** The domains the room's tiles draw (ShelfHome.roomDomains). */
    static final Set<String> ROOM_DOMAINS = Collections.unmodifiableSet(new HashSet<>(Arrays.asList(
            "light", "switch", "fan", "cover", "climate", "media_player", "scene", "script")));
    /** Covers the doors tile draws from anywhere in the house (ShelfHome.doorClasses). */
    static final Set<String> DOOR_CLASSES = Collections.unmodifiableSet(new HashSet<>(Arrays.asList(
            "garage", "door", "gate")));
    static final long KEEP_MS = 5 * 60_000;

    private static final Object LOCK = new Object();
    private static String sArea;
    private static Set<String> sRoom;
    private static long sReadAt;

    private ShelfReach() {
    }

    /**
     * The entity ids of the area named [area] (by name or id, any case), from the three registry lists as Home
     * Assistant answered them. Null when the area isn't there or a list can't be read.
     */
    static Set<String> room(String area, JSONArray areas, JSONArray devices, JSONObject display) {
        if (area == null || area.isEmpty() || areas == null || display == null) return null;
        String wanted = area.toLowerCase(java.util.Locale.ROOT);
        String areaId = null;
        for (int i = 0; i < areas.length(); i++) {
            JSONObject a = areas.optJSONObject(i);
            if (a == null) continue;
            String id = a.optString("area_id", null);
            String name = a.optString("name", null);
            if (id != null && (id.toLowerCase(java.util.Locale.ROOT).equals(wanted)
                    || (name != null && name.toLowerCase(java.util.Locale.ROOT).equals(wanted)))) {
                areaId = id;
                break;
            }
        }
        if (areaId == null) return null;
        Map<String, String> deviceArea = new HashMap<>();
        if (devices != null) {
            for (int i = 0; i < devices.length(); i++) {
                JSONObject d = devices.optJSONObject(i);
                if (d != null && d.optString("id", null) != null) {
                    deviceArea.put(d.optString("id"), d.isNull("area_id") ? null : d.optString("area_id", null));
                }
            }
        }
        JSONArray entities = display.optJSONArray("entities");
        if (entities == null) return null;
        Set<String> ids = new HashSet<>();
        for (int i = 0; i < entities.length(); i++) {
            JSONObject e = entities.optJSONObject(i);
            if (e == null) continue;
            String id = e.optString("ei", null);
            if (id == null || !id.contains(".")) continue;
            if (e.optBoolean("hb", false) || (e.has("ec") && !e.isNull("ec"))) continue;
            if (!ROOM_DOMAINS.contains(id.substring(0, id.indexOf('.')))) continue;
            String own = e.isNull("ai") ? null : e.optString("ai", null);
            String device = e.isNull("di") ? null : e.optString("di", null);
            String where = own != null ? own : device != null ? deviceArea.get(device) : null;
            if (areaId.equals(where)) ids.add(id);
        }
        return ids;
    }

    /**
     * Whether a kid's tile may hold [entityId]: in [room], or a lock, or a cover whose [state] says garage, door or
     * gate. False when the room is unknown (null): fail closed.
     */
    static boolean holds(String entityId, Set<String> room, JSONObject state) {
        if (entityId == null || room == null) return false;
        if (room.contains(entityId)) return true;
        if (entityId.startsWith("lock.")) return true;
        if (entityId.startsWith("cover.") && state != null) {
            JSONObject attributes = state.optJSONObject("attributes");
            return attributes != null && DOOR_CLASSES.contains(attributes.optString("device_class"));
        }
        return false;
    }

    /** This TV's room, read again when older than KEEP_MS or for another area. Null when it can't be read. Blocks. */
    static Set<String> room(Context context) {
        String area = BtProxy.area(context);
        if (area == null || area.isEmpty()) return null;
        long now = SystemClock.elapsedRealtime();
        synchronized (LOCK) {
            if (area.equals(sArea) && sRoom != null && now - sReadAt < KEEP_MS) return sRoom;
        }
        Set<String> room = read(context, area);
        if (room != null) {
            synchronized (LOCK) {
                sArea = area;
                sRoom = Collections.unmodifiableSet(room);
                sReadAt = now;
            }
        }
        return room;
    }

    /** Reads it now, warming what a kid's first press will need (on the shelf's first ask). */
    static void warm(Context context) {
        room(context);
    }

    private static Set<String> read(Context context, String area) {
        HaEvents link = HaEvents.connect(context);
        if (link == null) return null;
        try {
            link.allowRegistrySize();
            Object areas = result(link, "config/area_registry/list");
            Object devices = result(link, "config/device_registry/list");
            Object display = result(link, "config/entity_registry/list_for_display");
            return room(area, areas instanceof JSONArray a ? a : null, devices instanceof JSONArray d ? d : null,
                    display instanceof JSONObject o ? o : null);
        } catch (Exception e) {
            Log.w(TAG, "Couldn't read this TV's room: " + e.getClass().getSimpleName());
            return null;
        } finally {
            link.disconnect();
        }
    }

    /** One command's result; null when it failed. */
    private static Object result(HaEvents link, String type) throws Exception {
        JSONObject answer = link.command(new JSONObject().put("type", type));
        return answer != null && answer.optBoolean("success", false) ? answer.opt("result") : null;
    }
}
