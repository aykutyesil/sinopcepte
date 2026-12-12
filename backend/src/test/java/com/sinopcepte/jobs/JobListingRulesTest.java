package com.sinopcepte.jobs;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import org.junit.jupiter.api.Test;

class JobListingRulesTest {

    private static JobListingRules.Cmd cmd(String kind, String category, String title, String phone) {
        return new JobListingRules.Cmd(kind, category, title, "  açıklama  ", "  ", " 500 TL ", phone);
    }

    @Test
    void validAriyorumIsTrimmedAndDefaulted() {
        JobListingRules.Clean c = JobListingRules.validate(cmd("ariyorum", "tesisat", "  Su tesisatçısı arıyorum ", "0532 123 45 67"));
        assertEquals("ariyorum", c.kind());
        assertEquals("tesisat", c.category());
        assertEquals("Su tesisatçısı arıyorum", c.title());
        assertEquals("açıklama", c.description());
        assertEquals("Sinop Merkez", c.location());
        assertEquals("500 TL", c.budget());
        assertEquals("05321234567", c.contactPhone());
    }

    @Test
    void unknownCategoryFallsBackToDiger() {
        assertEquals("diger", JobListingRules.validate(cmd("is_ilani", "uzay", "Garson aranıyor", "05321234567")).category());
    }

    @Test
    void badKindIsRejected() {
        assertThrows(IllegalArgumentException.class, () -> JobListingRules.validate(cmd("satilik", "diger", "Başlık yeterli", null)));
        assertThrows(IllegalArgumentException.class, () -> JobListingRules.validate(cmd(null, "diger", "Başlık yeterli", null)));
    }

    @Test
    void shortTitleIsRejected() {
        assertThrows(IllegalArgumentException.class, () -> JobListingRules.validate(cmd("ariyorum", "temizlik", " abc ", null)));
    }

    @Test
    void everyKindNeedsPhone() {
        assertThrows(IllegalArgumentException.class, () -> JobListingRules.validate(cmd("hizmet", "tesisat", "Su tesisatçısıyım", null)));
        assertThrows(IllegalArgumentException.class, () -> JobListingRules.validate(cmd("ariyorum", "elektrik", "Elektrikçi arıyorum", null)));
        assertEquals("05321234567", JobListingRules.validate(cmd("hizmet", "tesisat", "Su tesisatçısıyım", "0532 123 45 67")).contactPhone());
    }

    @Test
    void phoneIsNormalizedOrRejected() {
        assertEquals("05321234567", JobListingRules.validate(cmd("ariyorum", "elektrik", "Elektrikçi arıyorum", "0532 123 45 67")).contactPhone());
        assertEquals("+905321234567", JobListingRules.normalizePhone("+90 (532) 123-45-67"));
        assertThrows(IllegalArgumentException.class, () -> JobListingRules.normalizePhone("12345"));
    }
}
