package com.sinopcepte.posts;

import java.util.LinkedHashSet;
import java.util.Locale;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Gönderi metnindeki @rumuz etiketleri. E-posta gibi "ad@alan" eşleşmez (önünde harf/rakam olmamalı). */
public final class Mentions {

    /** Bir gönderide en çok bu kadar kişiye bildirim gider (toplu etiketle spam olmasın). */
    public static final int MAX = 5;

    private static final Pattern MENTION = Pattern.compile("(?<![\\p{L}\\p{N}_.@])@([A-Za-z0-9_.]{3,30})");

    private Mentions() {
    }

    public static Set<String> extract(String body) {
        Set<String> out = new LinkedHashSet<>();
        if (body == null) {
            return out;
        }
        Matcher m = MENTION.matcher(body);
        while (m.find() && out.size() < MAX) {
            String h = m.group(1).replaceAll("\\.+$", "").toLowerCase(Locale.ROOT);
            if (h.length() >= 3) {
                out.add(h);
            }
        }
        return out;
    }
}
