package com.thesiegs.hearth;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;
import static org.junit.Assert.fail;

import org.json.JSONArray;
import org.json.JSONObject;
import org.junit.Test;

import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.Iterator;
import java.util.List;

/**
 * The remote API's wire cases (src/test/resources/contract_fixtures/remote-wire-cases.json), which Hearth TV owns and a phone
 * end runs from a pinned copy: each case played against {@link RemoteSession} on the test TV of
 * {@link RemoteSessionV2Test.TvV2}, which the file's "tv" describes.
 */
public class RemoteWireCasesTest {
    static final String CASES = "/contract_fixtures/remote-wire-cases.json";

    @Test
    public void everyCaseHolds() throws Exception {
        JSONObject file = new JSONObject(new String(readAll(), StandardCharsets.UTF_8));
        JSONArray cases = file.getJSONArray("cases");
        assertTrue(cases.length() >= 10);
        for (int i = 0; i < cases.length(); i++) {
            JSONObject c = cases.getJSONObject(i);
            String name = c.getString("name");
            RemoteSessionV2Test.TvV2 tv = new RemoteSessionV2Test.TvV2();
            if ("adult".equals(c.optString("front"))) tv.front = RemoteSessionV2Test.ADULT;
            if ("ha".equals(c.optString("mode"))) tv.mode = RemoteSession.MODE_HA;
            String kid = c.isNull("kid") ? null
                    : "other".equals(c.getString("kid")) ? RemoteSessionV2Test.OTHER_KID : RemoteSessionV2Test.KID;
            RemoteSession session = new RemoteSession(tv,
                    new RemoteSession.Fixed(new RemoteSession.Binding(c.getString("role"), kid)));
            JSONArray steps = c.getJSONArray("steps");
            for (int s = 0; s < steps.length(); s++) {
                JSONObject step = steps.getJSONObject(s);
                List<JSONObject> out = session.handle(step.getJSONObject("phone").toString()
                        .getBytes(StandardCharsets.UTF_8));
                JSONArray expected = step.getJSONArray("tv");
                String at = name + ", step " + (s + 1);
                assertEquals(at + ": how many answers " + out, expected.length(), out.size());
                for (int m = 0; m < expected.length(); m++) {
                    matches(at + ", answer " + (m + 1), expected.getJSONObject(m), out.get(m));
                }
            }
        }
    }

    static byte[] readAll() throws Exception {
        try (InputStream in = RemoteWireCasesTest.class.getResourceAsStream(CASES)) {
            if (in == null) throw new IllegalStateException("no " + CASES);
            return in.readAllBytes();
        }
    }

    /** The file's matching: given keys match, null is null or absent, "$absent" keys aren't there. */
    static void matches(String at, Object expected, Object actual) throws Exception {
        if (expected == JSONObject.NULL) {
            assertTrue(at + ": null, was " + actual, actual == null || actual == JSONObject.NULL);
        } else if (expected instanceof JSONObject) {
            if (!(actual instanceof JSONObject)) fail(at + ": an object, was " + actual);
            JSONObject want = (JSONObject) expected;
            JSONObject got = (JSONObject) actual;
            for (Iterator<String> keys = want.keys(); keys.hasNext(); ) {
                String key = keys.next();
                if ("$absent".equals(key)) {
                    JSONArray absent = want.getJSONArray(key);
                    for (int i = 0; i < absent.length(); i++) {
                        assertFalse(at + ": no " + absent.getString(i) + " in " + got, got.has(absent.getString(i)));
                    }
                } else {
                    matches(at + "." + key, want.get(key), got.opt(key));
                }
            }
        } else if (expected instanceof JSONArray) {
            if (!(actual instanceof JSONArray)) fail(at + ": an array, was " + actual);
            JSONArray want = (JSONArray) expected;
            JSONArray got = (JSONArray) actual;
            assertEquals(at + ": length of " + got, want.length(), got.length());
            for (int i = 0; i < want.length(); i++) matches(at + "[" + i + "]", want.get(i), got.get(i));
        } else if (expected instanceof Number && actual instanceof Number) {
            assertEquals(at, ((Number) expected).longValue(), ((Number) actual).longValue());
        } else {
            assertEquals(at, expected, actual);
        }
    }
}
