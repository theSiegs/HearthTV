package com.thesiegs.hearth;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertTrue;

import com.thesiegs.hearth.ProfileTier.Tier;

import org.junit.Test;

import java.util.HashMap;
import java.util.Map;

/** Person tiles are per Google TV profile key, and only a person's own lists are passed on (design v2 §2, §6). */
public class ShelfPersonTest {
    private static final Map<String, String> PEOPLE = new HashMap<>();

    static {
        PEOPLE.put("user:0:alex", "person.alex");
        PEOPLE.put("user:0:sam", "person.sam");
        PEOPLE.put("user:11", "person.robin");
        PEOPLE.put("user:12", "Robin's mum");
    }

    @Test
    public void twoAdultsOnUserZeroGetTheirOwnPerson() {
        assertEquals("person.alex", ShelfPerson.person(Tier.ADULT, PEOPLE, "user:0:alex"));
        assertEquals("person.sam", ShelfPerson.person(Tier.ADULT, PEOPLE, "user:0:sam"));
        assertEquals("person.robin", ShelfPerson.person(Tier.KID, PEOPLE, "user:11"));
    }

    @Test
    public void anUnknownTierOrAnUnmappedKeyHasNoPerson() {
        // Adult A's stale key while B is on reads as UNKNOWN: nothing of A's
        assertNull(ShelfPerson.person(Tier.UNKNOWN, PEOPLE, "user:0:alex"));
        assertNull(ShelfPerson.person(null, PEOPLE, "user:0:alex"));
        assertNull(ShelfPerson.person(Tier.ADULT, PEOPLE, "user:0:nobody"));
        assertNull(ShelfPerson.person(Tier.ADULT, PEOPLE, null));
        assertNull(ShelfPerson.person(Tier.ADULT, null, "user:0:alex"));
        // Never something that isn't a person entity id
        assertNull(ShelfPerson.person(Tier.KID, PEOPLE, "user:12"));
    }

    private static final String LISTS = "{\"service_response\": {\"lists\": ["
            + "{\"entity_id\": \"todo.groceries\", \"name\": \"Groceries\", \"private\": false, \"owners\": [\"alex\", \"sam\"]},"
            + "{\"entity_id\": \"todo.alex_private\", \"name\": \"Gifts\", \"private\": true, \"owners\": [\"alex\"]},"
            + "{\"entity_id\": \"todo.sam_private\", \"name\": \"Sam's\", \"private\": true, \"owners\": [\"sam\"]},"
            + "{\"entity_id\": \"todo.house\", \"name\": \"House\", \"private\": false, \"owners\": []},"
            + "{\"entity_id\": \"not a list\", \"owners\": [\"alex\"]}"
            + "]}}";

    @Test
    public void onlyThePersonsOwnListsArePassedOn() {
        ShelfPerson.Lists alex = ShelfPerson.ownLists(200, LISTS, "person.alex");
        assertTrue(alex.answered);
        assertFalse(alex.missing);
        assertEquals(2, alex.lists.size());
        assertEquals("todo.groceries", alex.lists.get(0).get("entity_id"));
        assertEquals("todo.alex_private", alex.lists.get(1).get("entity_id"));
        ShelfPerson.Lists sam = ShelfPerson.ownLists(200, LISTS, "person.sam");
        for (Map<String, Object> list : sam.lists) assertFalse("todo.alex_private".equals(list.get("entity_id")));
    }

    @Test
    public void docketMissingOrFailingIsToldApart() {
        assertTrue(ShelfPerson.ownLists(400, "{\"message\": \"Service not found\"}", "person.alex").missing);
        ShelfPerson.Lists failed = ShelfPerson.ownLists(500, null, "person.alex");
        assertFalse(failed.missing);
        assertFalse(failed.answered);
        assertFalse(ShelfPerson.ownLists(200, "not json", "person.alex").answered);
        assertFalse(ShelfPerson.ownLists(200, LISTS, null).answered);
        assertTrue(ShelfPerson.ownLists(0, null, "person.alex").lists.isEmpty());
    }
}
