package com.sinopcepte.jobs;

import java.time.OffsetDateTime;

public record JobListingDto(
    String id,
    String kind,
    String category,
    String title,
    String description,
    String location,
    String budget,
    String contactPhone,
    String authorHandle,
    String authorAvatar,
    String status,
    boolean mine,
    OffsetDateTime createdAt
) {
    public static JobListingDto of(JobListing j, String viewerHandle) {
        return new JobListingDto(j.getId(), j.getKind(), j.getCategory(), j.getTitle(), j.getDescription(),
            j.getLocation(), j.getBudget(), j.getContactPhone(), j.getAuthorHandle(), j.getAuthorAvatar(),
            j.getStatus(), viewerHandle != null && viewerHandle.equals(j.getAuthorHandle()), j.getCreatedAt());
    }
}
