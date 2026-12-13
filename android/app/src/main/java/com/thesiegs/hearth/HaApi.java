package com.thesiegs.hearth;

import android.content.Context;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * Home Assistant's REST API, signed in with the Home Assistant panel's long-lived token. Used for remote-button
 * actions, notification buttons and camera pictures. Plain HTTP is only used for addresses on the home network,
 * so the token never crosses the internet unencrypted. Every call blocks: run them off the main thread.
 */
final class HaApi {
    private static final String TAG = "HearthHaApi";
    static final ExecutorService EXECUTOR = Executors.newSingleThreadExecutor();

    private HaApi() {}

    /** Calls a service, e.g. ("light", "toggle", {"entity_id": "light.kitchen"}). True on success. */
    static boolean callService(Context context, String domain, String service, JSONObject data) {
        byte[] body = (data == null ? new JSONObject() : data).toString().getBytes(StandardCharsets.UTF_8);
        return request(context, "POST", "/api/services/" + domain + "/" + service, body) != null;
    }

    /** An entity's state object ({entity_id, state, attributes, ...}), or null when it can't be read. */
    static JSONObject state(Context context, String entityId) {
        byte[] raw = request(context, "GET", "/api/states/" + entityId, null);
        if (raw == null) return null;
        try {
            return new JSONObject(new String(raw, StandardCharsets.UTF_8));
        } catch (JSONException e) {
            return null;
        }
    }

    /** Home Assistant's services, by domain ([{domain, services: {name: …}}]), or null when they can't be read. */
    static JSONArray services(Context context) {
        byte[] raw = request(context, "GET", "/api/services", null);
        if (raw == null) return null;
        try {
            return new JSONArray(new String(raw, StandardCharsets.UTF_8));
        } catch (JSONException e) {
            return null;
        }
    }

    /** A still picture from a camera entity, or null. */
    static byte[] cameraImage(Context context, String entityId) {
        return request(context, "GET", "/api/camera_proxy/" + entityId, null);
    }

    /** [{entity_id, name, domain}] for entities a remote button can act on, sorted by name. */
    static JSONArray actionableEntities(Context context) {
        byte[] raw = request(context, "GET", "/api/states", null);
        if (raw == null) return new JSONArray();
        return actionable(new String(raw, StandardCharsets.UTF_8));
    }

    /** actionableEntities from Home Assistant's /api/states answer; empty when it can't be read. */
    static JSONArray actionable(String statesJson) {
        JSONArray result = new JSONArray();
        try {
            JSONArray states = new JSONArray(statesJson);
            List<JSONObject> list = new ArrayList<>();
            for (int i = 0; i < states.length(); i++) {
                JSONObject state = states.getJSONObject(i);
                String id = state.getString("entity_id");
                String domain = id.substring(0, id.indexOf('.'));
                if (serviceFor(domain) == null) continue;
                String name = state.optJSONObject("attributes") != null
                        ? state.getJSONObject("attributes").optString("friendly_name", id) : id;
                list.add(new JSONObject().put("entity_id", id).put("name", name).put("domain", domain));
            }
            list.sort((a, b) -> a.optString("name").compareToIgnoreCase(b.optString("name")));
            for (JSONObject o : list) result.put(o);
        } catch (Exception e) {
            Log.w(TAG, "Couldn't read entities", e);
        }
        return result;
    }

    /** The service a button runs for an entity of this domain: a toggle, or a turn_on for scenes and scripts. */
    static String serviceFor(String domain) {
        switch (domain) {
            case "scene":
            case "script":
                return domain + ".turn_on";
            case "button":
            case "input_button":
                return domain + ".press";
            case "light":
            case "switch":
            case "fan":
            case "input_boolean":
            case "cover":
            case "media_player":
            case "automation":
                return "homeassistant.toggle";
            default:
                return null;
        }
    }

    /** What Home Assistant answered: the HTTP status (0 when it couldn't be reached or isn't set up) and the body. */
    static final class Response {
        final int code;
        final byte[] body;

        Response(int code, byte[] body) {
            this.code = code;
            this.body = body;
        }

        boolean ok() {
            return code >= 200 && code < 300;
        }
    }

    private static byte[] request(Context context, String method, String path, byte[] body) {
        Response response = exchange(context, method, path, body);
        return response.ok() ? response.body : null;
    }

    /** One call to Home Assistant's REST API, whatever it answers. */
    static Response exchange(Context context, String method, String path, byte[] body) {
        return exchange(context, method, path, body, 10000);
    }

    /** One call, as [exchange], that gives up after [timeoutMs] to connect and as long again to read. */
    static Response exchange(Context context, String method, String path, byte[] body, int timeoutMs) {
        String base = HaConfig.baseUrl(context);
        String token = HaConfig.token(context);
        if (base == null || token == null) return new Response(0, null);
        HttpURLConnection connection = null;
        try {
            URL url = new URL(base + path);
            if (!LocalNet.allows(url)) {
                Log.w(TAG, "Refusing plain HTTP to a non-local address; use https");
                return new Response(0, null);
            }
            connection = (HttpURLConnection) url.openConnection();
            connection.setConnectTimeout(Math.min(5000, timeoutMs));
            connection.setReadTimeout(timeoutMs);
            connection.setRequestMethod(method);
            connection.setRequestProperty("Authorization", "Bearer " + token);
            if (body != null) {
                connection.setDoOutput(true);
                connection.setRequestProperty("Content-Type", "application/json");
                try (OutputStream out = connection.getOutputStream()) {
                    out.write(body);
                }
            }
            int code = connection.getResponseCode();
            if (code < 200 || code >= 300) {
                Log.w(TAG, method + " " + path + " -> " + code);
                return new Response(code, null);
            }
            try (InputStream in = connection.getInputStream()) {
                ByteArrayOutputStream buffer = new ByteArrayOutputStream();
                byte[] chunk = new byte[16 * 1024];
                int n;
                while ((n = in.read(chunk)) > 0) buffer.write(chunk, 0, n);
                return new Response(code, buffer.toByteArray());
            }
        } catch (IOException e) {
            Log.w(TAG, method + " " + path + " failed: " + e.getMessage());
            return new Response(0, null);
        } finally {
            if (connection != null) connection.disconnect();
        }
    }
}
