package com.sinopcepte.venue;

public record VenueMenuItem(
        String category,
        String name,
        String price,
        String desc,
        /** Yalnız /api/images/... (başka adres kaydedilmez). */
        String image) {
}
