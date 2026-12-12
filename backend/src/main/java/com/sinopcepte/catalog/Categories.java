package com.sinopcepte.catalog;

import java.util.List;

/** İzin verilen kart kategorileri (V93 şemasındaki check kısıtıyla aynı küme). mekan = akşam/gece mekanları.. */
public final class Categories {

    public static final List<String> ALL = List.of("mekan", "tekel", "taksi", "eczane", "cicek",
            "yemek", "kahvalti", "kahve", "cocuk", "plaj", "gezi");

    /** Bean Validation @Pattern için. */
    public static final String REGEX = "mekan|tekel|taksi|eczane|cicek|yemek|kahvalti|kahve|cocuk|plaj|gezi";

    private Categories() {
    }

    public static boolean isValid(String category) {
        return category != null && ALL.contains(category);
    }
}
