package com.sinopcepte.jobs;

import java.util.Set;

/** İlan girdisini doğrular ve temizler. Veritabanından bağımsız, birim testli. */
public final class JobListingRules {

    /** is_ilani: eleman arıyorum · ariyorum: usta/hizmet arıyorum · hizmet: ustayım, numaram şu */
    public static final Set<String> KINDS = Set.of("is_ilani", "ariyorum", "hizmet");
    public static final Set<String> CATEGORIES = Set.of(
        "tesisat", "elektrik", "temizlik", "tadilat", "nakliye", "elektronik",
        "ozel_ders", "garson_servis", "satis_magaza", "bakim_bakici", "diger");

    public record Cmd(String kind, String category, String title, String description,
                      String location, String budget, String contactPhone) {}

    public record Clean(String kind, String category, String title, String description,
                        String location, String budget, String contactPhone) {}

    private JobListingRules() {}

    public static Clean validate(Cmd cmd) {
        if (cmd == null) throw new IllegalArgumentException("İlan bilgisi eksik.");
        String kind = trim(cmd.kind());
        if (kind == null || !KINDS.contains(kind)) {
            throw new IllegalArgumentException("İlan türü geçersiz.");
        }
        String category = trim(cmd.category());
        if (category == null || !CATEGORIES.contains(category)) category = "diger";

        String title = trim(cmd.title());
        if (title == null || title.length() < 5) {
            throw new IllegalArgumentException("Başlık en az 5 karakter olmalı.");
        }
        if (title.length() > 150) throw new IllegalArgumentException("Başlık en fazla 150 karakter olabilir.");

        String description = trim(cmd.description());
        if (description != null && description.length() > 1000) {
            throw new IllegalArgumentException("Açıklama en fazla 1000 karakter olabilir.");
        }
        String location = trim(cmd.location());
        if (location == null) location = "Sinop Merkez";
        if (location.length() > 120) location = location.substring(0, 120);

        String budget = trim(cmd.budget());
        if (budget != null && budget.length() > 60) budget = budget.substring(0, 60);

        String phone = normalizePhone(cmd.contactPhone());
        if (phone == null) {
            // Numarasız ilana kimse ulaşamaz: her türde zorunlu
            throw new IllegalArgumentException("İletişim numarası zorunlu.");
        }
        return new Clean(kind, category, title, description, location, budget, phone);
    }

    /** Boşsa null; doluysa yalnız rakamlar (başta + olabilir), 10 ile 13 hane. */
    static String normalizePhone(String raw) {
        String s = trim(raw);
        if (s == null) return null;
        String digits = s.replaceAll("[^0-9+]", "");
        String only = digits.replace("+", "");
        if (only.length() < 10 || only.length() > 13) {
            throw new IllegalArgumentException("Telefon numarası geçersiz.");
        }
        return digits;
    }

    private static String trim(String s) {
        if (s == null) return null;
        String t = s.trim();
        return t.isEmpty() ? null : t;
    }
}
