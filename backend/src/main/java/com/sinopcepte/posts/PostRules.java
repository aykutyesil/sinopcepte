package com.sinopcepte.posts;

/** Gönderi metni kuralları: boşluklar kırpılır, 1–280 karakter. */
public final class PostRules {
    public static final int MAX = 280;

    private PostRules() {}

    public static String cleanBody(String raw) {
        String b = raw == null ? "" : raw.strip();
        if (b.isEmpty()) throw new IllegalArgumentException("Boş gönderi paylaşılamaz.");
        if (b.length() > MAX) throw new IllegalArgumentException("Gönderi en fazla " + MAX + " karakter olabilir.");
        return b;
    }
}
