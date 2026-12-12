package com.sinopcepte.feature;

import java.io.IOException;
import java.nio.charset.StandardCharsets;

import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import com.sinopcepte.web.ApiError;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/** Kapalı özelliğin uçları 404 döner (sadece UI gizleme değil). /api/admin/** etkilenmez. */
@Component
public class FeatureGateFilter extends OncePerRequestFilter {

    private final FeatureFlagService features;

    public FeatureGateFilter(FeatureFlagService features) {
        this.features = features;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest req, HttpServletResponse res, FilterChain chain)
            throws ServletException, IOException {
        String path = req.getRequestURI().substring(req.getContextPath().length());
        var flag = features.flagFor(path);
        if (flag.isPresent() && !features.isEnabled(flag.get())) {
            res.setStatus(404);
            res.setContentType(MediaType.APPLICATION_JSON_VALUE);
            res.setCharacterEncoding(StandardCharsets.UTF_8.name());
            res.getWriter().write(ApiError.of(404, "Not Found").toJson());
            return;
        }
        chain.doFilter(req, res);
    }
}
