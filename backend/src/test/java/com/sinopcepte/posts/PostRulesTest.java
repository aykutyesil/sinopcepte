package com.sinopcepte.posts;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import org.junit.jupiter.api.Test;

class PostRulesTest {
    @Test
    void trimsBody() {
        assertEquals("Napisin la?", PostRules.cleanBody("  Napisin la?  "));
    }

    @Test
    void rejectsBlankAndNull() {
        assertThrows(IllegalArgumentException.class, () -> PostRules.cleanBody("   "));
        assertThrows(IllegalArgumentException.class, () -> PostRules.cleanBody(null));
    }

    @Test
    void limitIs280() {
        assertEquals(280, PostRules.cleanBody("a".repeat(280)).length());
        assertThrows(IllegalArgumentException.class, () -> PostRules.cleanBody("a".repeat(281)));
    }
}
