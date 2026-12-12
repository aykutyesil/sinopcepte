package com.sinopcepte.feature;

import java.time.Instant;

public record FeatureFlagDto(String key, boolean enabled, String updatedBy, Instant updatedAt) {
}
