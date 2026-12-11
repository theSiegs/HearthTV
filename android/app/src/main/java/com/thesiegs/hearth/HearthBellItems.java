package com.thesiegs.hearth;

import android.content.Context;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * What Hearth lists in its notification Bell itself, beside the apps' notifications: a TV asking this one to join the
 * household (HouseholdJoining), with Allow and Don't allow, only for adults (never while a kids profile is on); and the
 * household's notifications for the profile on screen (Household.notices: Home Assistant's, and a TV asking another TV
 * of the household to join, answered from here). Clearing one of those here clears it on every TV, and so does
 * pressing one of a Home Assistant notification's buttons (Household.pressNotice runs it once).
 */
final class HearthBellItems {
    private static final String PREFIX = "hearth:";
    static final String JOIN_KEY = PREFIX + "household-join";
    /** After Allow: whether the new TV also gets the Home Assistant connection (this TV's request, or another's). */
    static final String JOIN_HA_KEY = PREFIX + "household-join-ha";
    /** A household notification's key: this, its item, "|" and its person (an item never holds a "|"). */
    private static final String NOTICE_PREFIX = PREFIX + "notice:";
    /**
     * Home Assistant's Hearth seems to be gone: should this TV stop using it (HaUnpairAsk)? {@link #ALLOW} is Unpair
     * (after the Parent PIN), {@link #DENY} and clearing it are Keep (asked again in a day). Adults only.
     */
    static final String UNPAIR_KEY = PREFIX + "ha-unpair";
    static final int ALLOW = 0;
    static final int DENY = 1;

    /** When the waiting request came, so it sorts among the apps' notifications. */
    private static long sJoinPosted;
    /** The question whether to unpair popped up for this due time (HaIntegration.unpairAskDueAt) already. */
    private static long sUnpairPopped = -1;

    private HearthBellItems() {
    }

    /** Whether this Bell key is one of Hearth's own items. */
    static boolean owns(String key) {
        return key != null && key.startsWith(PREFIX);
    }

    /** A request came ({@code joiner}, its TV's name) or ended (null): the Bell changes, and a new one pops up. */
    static void joinRequestChanged(Context context, String joiner) {
        synchronized (HearthBellItems.class) {
            sJoinPosted = joiner != null ? System.currentTimeMillis() : 0;
        }
        LauncherNotificationListenerService.hearthItemsChanged();
        if (joiner != null && !ProfileUsers.isKids(context)) {
            LauncherNotificationListenerService.popUpHearthItem(context.getString(R.string.household_join_bell_app),
                    context.getString(R.string.household_join_bell_title, joiner), joinText(context));
        }
    }

    /** The waiting request's text: the code to check against the new TV's screen, and what joining gives it. */
    private static String joinText(Context context) {
        String code = HouseholdJoining.requestCode();
        return context.getString(R.string.household_join_bell_text, code == null ? "" : code);
    }

    /**
     * Allow was chosen and the Home Assistant question follows ({@code joiner}, the TV that joins), or it was answered
     * (null): the Bell changes, and the question pops up.
     */
    static void haQuestionChanged(Context context, String joiner) {
        LauncherNotificationListenerService.hearthItemsChanged();
        if (joiner == null || ProfileUsers.isKids(context)) return;
        String[] shown = haTexts(context);
        if (shown != null) LauncherNotificationListenerService.popUpHearthItem(shown[0], shown[1], shown[2]);
    }

    /** The Home Assistant question's app name, title and text, or null when none is asked here. */
    private static String[] haTexts(Context context) {
        String own = HouseholdJoining.haQuestion();
        String[] other = own == null ? HouseholdJoining.otherHaQuestion() : null;
        if (own == null && (other == null || !listed(context, other[0]))) return null;
        String title = own != null ? context.getString(R.string.household_join_ha_title, own)
                : context.getString(R.string.household_join_ha_title_other, other[1], other[2]);
        return new String[] {context.getString(R.string.household_join_bell_app), title,
                context.getString(R.string.household_join_ha_text)};
    }

    /**
     * The profile on screen changed: a request that came while a kids profile was on shows now, and pops up, for the
     * adult who came on; a kids profile's Bell loses it. The household's notifications follow the profile too.
     */
    static void profileChanged(Context context) {
        Household.noticesProfileChanged(context);
        // The question whether to unpair: listed for an adult who came on (popped up once), gone for a kid
        if (HaIntegration.unpairAskReason(context) != null) unpairAskChanged(context, true);
        String joiner = HouseholdJoining.requestName();
        if (joiner == null) return;
        LauncherNotificationListenerService.hearthItemsChanged();
        if (!ProfileUsers.isKids(context)) {
            LauncherNotificationListenerService.popUpHearthItem(context.getString(R.string.household_join_bell_app),
                    context.getString(R.string.household_join_bell_title, joiner), joinText(context));
        }
    }

    /**
     * The question whether to unpair came, went or was answered ({@code changed}: the Bell's list changes), or a status
     * was heard while it is pending. Once it is due (at once, or a day after Keep) it pops up once for that time, only
     * while an adult is on: never over a kid in a kids profile.
     */
    static void unpairAskChanged(Context context, boolean changed) {
        long due = HaIntegration.unpairAskDueAt(context);
        boolean shows = HaIntegration.unpairAskShows(context);
        boolean fresh;
        synchronized (HearthBellItems.class) {
            fresh = shows && due != sUnpairPopped;
            if (fresh) sUnpairPopped = due;
        }
        if (changed || fresh) LauncherNotificationListenerService.hearthItemsChanged();
        if (fresh) {
            String[] shown = unpairTexts(context);
            if (shown != null) LauncherNotificationListenerService.popUpHearthItem(shown[0], shown[1], shown[2]);
        }
    }

    /** The question whether to unpair: its app name, title and text, or null when none is pending. */
    private static String[] unpairTexts(Context context) {
        String reason = HaIntegration.unpairAskReason(context);
        if (reason == null) return null;
        return new String[] {context.getString(R.string.ha_notice_bell_app),
                context.getString(R.string.ha_unpair_ask_title),
                context.getString(HaUnpairAsk.REMOVED.equals(reason) ? R.string.ha_unpair_ask_text_removed
                        : R.string.ha_unpair_ask_text_gone)};
    }

    /** A household notification that came from another TV pops up (Household decides when). */
    static void popUp(Context context, HouseholdNotices.Notice n) {
        if (!n.actions.isEmpty()) {
            // With its buttons, as Home Assistant's own card: pressed here, it runs once and goes from every TV
            HaNotificationServer.Notification card = new HaNotificationServer.Notification();
            card.title = n.title;
            card.message = n.text;
            for (HouseholdNotices.Action a : n.actions) card.actions.add(a.asSent());
            card.onAction = index -> Household.pressNotice(context, n.person, n.item, n.at, index);
            if (LauncherAccessibilityService.showHaNotification(card)) return;
        }
        String[] shown = texts(context, n);
        LauncherNotificationListenerService.popUpHearthItem(shown[0], shown[1], shown[2]);
    }

    /** Whether another TV's join request {@code item} still waits in this TV's Bell (it ends when that TV's does). */
    private static boolean listed(Context context, String item) {
        for (HouseholdNotices.Notice n : Household.notices(context)) {
            if (n.isJoin() && n.item.equals(item)) return true;
        }
        return false;
    }

    /** Adds Hearth's items to the Bell's list, in its form; a kids profile sees only what is for that kid. */
    static void addTo(Context context, List<Map<String, Object>> list) {
        String joiner = HouseholdJoining.requestName();
        if (joiner != null && !ProfileUsers.isKids(context)) {
            long posted;
            synchronized (HearthBellItems.class) {
                posted = sJoinPosted > 0 ? sJoinPosted : System.currentTimeMillis();
            }
            // Counted on the Bell like any app's; clearing it is Don't allow ({@link #dismiss}). It also goes away
            // when the request ends.
            list.add(item(context, JOIN_KEY, context.getString(R.string.household_join_bell_app),
                    context.getString(R.string.household_join_bell_title, joiner), joinText(context), posted, true));
        }
        String[] ha = ProfileUsers.isKids(context) ? null : haTexts(context);
        if (ha != null) {
            // Clearing it is no: the new TV joins without the connection
            Map<String, Object> question = item(context, JOIN_HA_KEY, ha[0], ha[1], ha[2], System.currentTimeMillis(),
                    false);
            List<Map<String, Object>> actions = new ArrayList<>();
            actions.add(action(ALLOW, context.getString(R.string.household_join_ha_give)));
            actions.add(action(DENY, context.getString(R.string.household_join_ha_keep)));
            question.put("actions", actions);
            list.add(question);
        }
        String[] unpair = HaIntegration.unpairAskShows(context) ? unpairTexts(context) : null;
        if (unpair != null) {
            // Clearing it is Keep: asked again in a day. Unpair opens the Parent PIN pad first
            Map<String, Object> question = item(context, UNPAIR_KEY, unpair[0], unpair[1], unpair[2],
                    System.currentTimeMillis(), false);
            List<Map<String, Object>> actions = new ArrayList<>();
            actions.add(action(ALLOW, context.getString(R.string.ha_unpair_ask_unpair)));
            actions.add(action(DENY, context.getString(R.string.ha_unpair_ask_keep)));
            question.put("actions", actions);
            // It acts on the whole TV: the Bell opens its options on Dismiss
            question.put("carefulActions", true);
            list.add(question);
        }
        String[] otherHa = HouseholdJoining.otherHaQuestion();
        long now = System.currentTimeMillis();
        for (HouseholdNotices.Notice n : Household.notices(context)) {
            if (now >= n.until) continue;
            // Allowed here, and its Home Assistant question shows instead
            if (otherHa != null && otherHa[0].equals(n.item)) continue;
            String[] shown = texts(context, n);
            Map<String, Object> item = item(context, NOTICE_PREFIX + n.item + "|" + n.person, shown[0], shown[1],
                    shown[2], n.at, n.isJoin());
            if (!n.isJoin()) {
                // Home Assistant's buttons, numbered as in the notification (Household.pressNotice)
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> actions = (List<Map<String, Object>>) item.get("actions");
                for (int i = 0; i < n.actions.size(); i++) actions.add(action(i, n.actions.get(i).title));
                // They act on the home: the Bell opens its options on Dismiss, as the pop-up's card on Close. Answer
                // buttons (notices v2) run nothing: plain buttons
                boolean careful = false;
                for (HouseholdNotices.Action a : n.actions) careful |= !a.answer;
                item.put("carefulActions", careful);
            }
            list.add(item);
        }
    }

    /** A household notification's app name, title and text, as the Bell and its pop-up show them. */
    private static String[] texts(Context context, HouseholdNotices.Notice n) {
        if (n.isJoin()) {
            String joiner = n.joiner.isEmpty() ? context.getString(R.string.household_join_unnamed) : n.joiner;
            String asked = n.askedName.isEmpty() ? context.getString(R.string.household_join_asked_unnamed)
                    : n.askedName;
            return new String[] {context.getString(R.string.household_join_bell_app),
                    context.getString(R.string.household_join_bell_title, joiner),
                    n.code.isEmpty() ? context.getString(R.string.household_join_bell_text_other, asked)
                            : context.getString(R.string.household_join_bell_text_other_code, asked, n.code)};
        }
        return new String[] {context.getString(n.fromIntegration() ? R.string.ha_notice_bell_app
                : R.string.ha_notification_bell_app), n.title, n.text};
    }

    private static Map<String, Object> item(Context context, String key, String label, String title, String text,
            long posted, boolean join) {
        Map<String, Object> item = new HashMap<>();
        item.put("key", key);
        item.put("packageName", context.getPackageName());
        item.put("appLabel", label);
        item.put("title", title);
        item.put("text", text);
        item.put("postTime", posted);
        item.put("isClearable", true);
        item.put("canOpen", false);
        List<Map<String, Object>> actions = new ArrayList<>();
        if (join) {
            actions.add(action(ALLOW, context.getString(R.string.household_join_allow)));
            actions.add(action(DENY, context.getString(R.string.household_join_deny)));
        }
        item.put("actions", actions);
        return item;
    }

    /** One of Hearth's items' buttons pressed. Whether it did something. */
    static boolean open(Context context, String key, int action) {
        String[] notice = noticeOf(key);
        if (notice != null && HouseholdNotices.requestIdOf(notice[0]) == null) {
            // A Home Assistant notification's button: run once, and the notification goes from every TV
            return Household.pressNotice(context, notice[1], notice[0], action);
        }
        if (action != ALLOW && action != DENY) return false;
        if (UNPAIR_KEY.equals(key)) return answerUnpair(context, action == ALLOW);
        // Adults only: a kids profile's Bell never lists a TV asking to join, and nothing it sends answers one
        if (isJoin(key) && ProfileUsers.isKids(context)) return false;
        if (JOIN_KEY.equals(key)) {
            boolean answered = HouseholdJoining.answer(action == ALLOW);
            if (answered) LauncherNotificationListenerService.hearthItemsChanged();
            return answered;
        }
        if (JOIN_HA_KEY.equals(key)) {
            if (HouseholdJoining.answerHa(action == ALLOW)) return true;
            String[] other = HouseholdJoining.otherHaQuestion();
            return other != null && HouseholdJoining.answerHaForOther(context, other[0], action == ALLOW);
        }
        if (notice == null || HouseholdNotices.requestIdOf(notice[0]) == null) return false;
        if (action == ALLOW) {
            // A request that offers its asked TV's Home Assistant connection asks about it next, then answers
            for (HouseholdNotices.Notice n : Household.notices(context)) {
                if (!n.isJoin() || !n.item.equals(notice[0]) || !n.offersHa) continue;
                String joiner = n.joiner.isEmpty() ? context.getString(R.string.household_join_unnamed) : n.joiner;
                String asked = n.askedName.isEmpty() ? context.getString(R.string.household_join_asked_unnamed)
                        : n.askedName;
                HouseholdJoining.askHaForOther(context, n.item, joiner, asked);
                return true;
            }
        }
        return Household.answerJoin(context, notice[0], action == ALLOW);
    }

    /**
     * One of Hearth's items cleared: a TV asking to join isn't allowed; a household notification goes from every TV's
     * Bell.
     */
    static boolean dismiss(Context context, String key) {
        if (UNPAIR_KEY.equals(key)) return answerUnpair(context, false);
        if (isJoin(key) && ProfileUsers.isKids(context)) return false;
        String[] notice = noticeOf(key);
        if (notice == null) return open(context, key, DENY);
        if (HouseholdNotices.requestIdOf(notice[0]) != null) return Household.answerJoin(context, notice[0], false);
        Household.clearNotice(context, notice[1], notice[0]);
        return true;
    }

    /**
     * The question whether to unpair answered in the Bell. Never in a kids profile. Keep (or clearing it) hides it for
     * a day; Unpair brings Hearth to the front for the Parent PIN, and only then unpairs (answerHaUnpairAsk).
     */
    private static boolean answerUnpair(Context context, boolean unpair) {
        if (ProfileUsers.isKids(context) || HaIntegration.unpairAskReason(context) == null) return false;
        if (!unpair) return HaIntegration.answerUnpairAsk(context, false);
        Map<String, Object> press = new HashMap<>();
        press.put("unpairAsk", true);
        MainActivity.openNoticePress(context, press);
        return true;
    }

    /** Clear all: the household's notifications the profile on screen sees go too (not a TV asking to join). */
    static void clearAll(Context context) {
        Household.clearNotices(context);
    }

    /** Whether this Bell key is a TV asking to join (this TV's request, its Home Assistant question, or another's). */
    static boolean isJoin(String key) {
        if (JOIN_KEY.equals(key) || JOIN_HA_KEY.equals(key)) return true;
        String[] notice = noticeOf(key);
        return notice != null && HouseholdNotices.requestIdOf(notice[0]) != null;
    }

    /** {item, person} of a household notification's key, or null when it isn't one. */
    private static String[] noticeOf(String key) {
        if (key == null || !key.startsWith(NOTICE_PREFIX)) return null;
        String rest = key.substring(NOTICE_PREFIX.length());
        int bar = rest.indexOf('|');
        return bar <= 0 ? null : new String[] {rest.substring(0, bar), rest.substring(bar + 1)};
    }

    private static Map<String, Object> action(int index, String title) {
        Map<String, Object> out = new HashMap<>();
        out.put("index", index);
        out.put("title", title);
        return out;
    }
}
