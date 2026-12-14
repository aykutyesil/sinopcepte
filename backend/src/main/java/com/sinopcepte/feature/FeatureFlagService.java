package com.sinopcepte.feature;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import com.sinopcepte.web.NotFoundException;

/**
 * Özellik bayrakları. Okumalar bellekteki kopyadan, yazmalar DB'ye gider ve kopyayı yeniler.
 * Kapalı özelliğin API'si {@link FeatureGateFilter} ile 404 döner.
 */
@Service
public class FeatureFlagService {

    /** API yolu öneki → bayrak anahtarı. marketplace'in backend'i yok; bayrağı sadece UI'ı gizler. */
    static final Map<String, String> GATED_PREFIXES = Map.of(
            "/api/checkins", "checkin",
            "/api/okeye4", "okeye4",
            "/api/taxi", "taxi",
            "/api/campus", "campus",
            "/api/jobs", "jobs",
            "/api/confessions", "confession",
            "/api/posts", "confession",
            "/api/business-leads", "business");

    private final JdbcTemplate jdbc;
    private volatile Map<String, Boolean> cache;

    public FeatureFlagService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public Map<String, Boolean> all() {
        Map<String, Boolean> c = cache;
        if (c == null) {
            c = reload();
        }
        return c;
    }

    public boolean isEnabled(String key) {
        return Boolean.TRUE.equals(all().get(key));
    }

    public List<FeatureFlagDto> list() {
        return jdbc.query("SELECT flag_key, enabled, updated_by, updated_at FROM feature_flag ORDER BY flag_key",
                (rs, i) -> new FeatureFlagDto(rs.getString(1), rs.getBoolean(2), rs.getString(3),
                        rs.getTimestamp(4).toInstant()));
    }

    public FeatureFlagDto set(String key, boolean enabled, String by) {
        int n = jdbc.update("UPDATE feature_flag SET enabled = ?, updated_by = ?, updated_at = NOW() WHERE flag_key = ?",
                enabled, by, key);
        if (n == 0) {
            throw new NotFoundException("Bilinmeyen özellik: " + key);
        }
        reload();
        return list().stream().filter(f -> f.key().equals(key)).findFirst().orElseThrow();
    }

    /** İstek yolunu bayrağa eşler; bayraksız yollar boş döner. */
    Optional<String> flagFor(String path) {
        return GATED_PREFIXES.entrySet().stream()
                .filter(e -> path.equals(e.getKey()) || path.startsWith(e.getKey() + "/"))
                .map(Map.Entry::getValue)
                .findFirst();
    }

    public synchronized Map<String, Boolean> reload() {
        Map<String, Boolean> m = new LinkedHashMap<>();
        jdbc.query("SELECT flag_key, enabled FROM feature_flag ORDER BY flag_key",
                rs -> { m.put(rs.getString(1), rs.getBoolean(2)); });
        cache = Map.copyOf(m);
        return cache;
    }
}
