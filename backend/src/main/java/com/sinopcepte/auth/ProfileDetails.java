package com.sinopcepte.auth;

import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

import com.sinopcepte.web.FieldError;

/** Profil listeleri (hobiler, ilgi alanları, sevdikleri) ve okul/bölüm için kurallar ve saklama biçimi. */
public final class ProfileDetails {

    public static final int MAX_ITEMS = 8;
    public static final int MAX_ITEM_LENGTH = 30;
    public static final int MAX_TEXT_LENGTH = 80;

    private ProfileDetails() {
    }

    /** Trim, boşları at, büyük/küçük harf duyarsız tekrarları ele; sıra korunur. Null → null (alan değişmez). */
    public static List<String> normalize(List<String> raw) {
        if (raw == null) {
            return null;
        }
        Set<String> seen = new LinkedHashSet<>();
        List<String> out = new ArrayList<>();
        for (String r : raw) {
            if (r == null) continue;
            String t = r.strip().replaceAll("\\s+", " ");
            if (t.isEmpty()) continue;
            if (seen.add(t.toLowerCase(java.util.Locale.forLanguageTag("tr")))) out.add(t);
        }
        return out;
    }

    public static void validateList(String field, List<String> items, List<FieldError> errors) {
        if (items == null) return;
        if (items.size() > MAX_ITEMS) {
            errors.add(new FieldError(field, "En fazla " + MAX_ITEMS + " madde ekleyebilirsin"));
            return;
        }
        for (String i : items) {
            if (i.codePointCount(0, i.length()) > MAX_ITEM_LENGTH) {
                errors.add(new FieldError(field, "Her madde en fazla " + MAX_ITEM_LENGTH + " karakter olabilir"));
                return;
            }
        }
    }

    public static void validateText(String field, String value, List<FieldError> errors) {
        if (value != null && value.strip().codePointCount(0, value.strip().length()) > MAX_TEXT_LENGTH) {
            errors.add(new FieldError(field, "En fazla " + MAX_TEXT_LENGTH + " karakter olabilir"));
        }
    }

    static String join(List<String> items) {
        return items.isEmpty() ? null : String.join("\n", items);
    }

    static List<String> split(String stored) {
        if (stored == null || stored.isBlank()) return List.of();
        return List.of(stored.split("\n"));
    }
}
