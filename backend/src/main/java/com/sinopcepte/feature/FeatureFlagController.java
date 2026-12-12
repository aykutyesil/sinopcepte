package com.sinopcepte.feature;

import java.util.List;
import java.util.Map;

import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import com.sinopcepte.web.BadRequestException;

@RestController
public class FeatureFlagController {

    private final FeatureFlagService features;

    public FeatureFlagController(FeatureFlagService features) {
        this.features = features;
    }

    /** Herkese açık: web ve mobil hangi özelliklerin açık olduğunu buradan okur. */
    @GetMapping("/api/features")
    public Map<String, Boolean> publicFlags() {
        return features.all();
    }

    @GetMapping("/api/admin/features")
    public List<FeatureFlagDto> adminList() {
        return features.list();
    }

    public record ToggleRequest(Boolean enabled) {
    }

    @PutMapping("/api/admin/features/{key}")
    public FeatureFlagDto toggle(@PathVariable("key") String key, @RequestBody ToggleRequest req, Authentication auth) {
        if (req == null || req.enabled() == null) {
            throw new BadRequestException("enabled alanı zorunlu");
        }
        return features.set(key, req.enabled(), auth.getName());
    }
}
