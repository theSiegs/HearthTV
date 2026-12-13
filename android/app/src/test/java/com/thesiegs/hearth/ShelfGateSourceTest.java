package com.thesiegs.hearth;

import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

import org.junit.Test;

import java.io.File;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;

/**
 * The paths that act on Home Assistant from a press on the TV go through ShelfGate: the shelf, the remote's mapped
 * buttons, a notice's pop-up buttons and the Bell's (security review of the shelf gate, 2026-12-13, H1).
 */
public class ShelfGateSourceTest {
    private static String source(String name) throws Exception {
        for (String dir : new String[]{"src/main/java/com/thesiegs/hearth/",
                "app/src/main/java/com/thesiegs/hearth/", "android/app/src/main/java/com/thesiegs/hearth/"}) {
            File file = new File(dir + name);
            if (file.isFile()) return new String(Files.readAllBytes(file.toPath()), StandardCharsets.UTF_8);
        }
        throw new AssertionError("Not found: " + name);
    }

    @Test
    public void theRemotesButtonsAndNoticesPopUpsNeverCallHomeAssistantThemselves() throws Exception {
        for (String name : new String[]{"ButtonMapper.java", "HaNotificationOverlay.java"}) {
            String code = source(name);
            assertFalse(name, code.contains("HaApi.callService("));
            assertFalse(name, code.contains("/api/services/"));
            assertTrue(name, code.contains("ShelfGate."));
        }
    }

    @Test
    public void aBellPressOutsideAnAdultsProfileGoesThroughTheGate() throws Exception {
        String code = source("Household.java");
        int press = code.indexOf("static void pressNotice(");
        int direct = code.indexOf("callAction(app, n.actions.get(index))", press);
        int gate = code.indexOf("ShelfGate.notice(", press);
        assertTrue(press > 0 && gate > press && direct > gate);
    }
}
