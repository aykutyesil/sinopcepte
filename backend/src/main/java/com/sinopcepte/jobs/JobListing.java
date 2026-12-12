package com.sinopcepte.jobs;

import java.time.OffsetDateTime;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "job_listing")
public class JobListing {

    @Id
    private String id;

    @Column(nullable = false)
    private String kind;

    @Column(nullable = false)
    private String category;

    @Column(nullable = false)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(nullable = false)
    private String location;

    private String budget;

    @Column(name = "contact_phone")
    private String contactPhone;

    @Column(name = "author_handle", nullable = false)
    private String authorHandle;

    @Column(name = "author_avatar", nullable = false)
    private String authorAvatar = "default";

    @Column(nullable = false)
    private String status = "open";

    @Column(name = "created_at", nullable = false)
    private OffsetDateTime createdAt = OffsetDateTime.now();

    protected JobListing() {}

    public JobListing(String id, JobListingRules.Clean c, String authorHandle, String authorAvatar) {
        this.id = id;
        this.kind = c.kind();
        this.category = c.category();
        this.title = c.title();
        this.description = c.description();
        this.location = c.location();
        this.budget = c.budget();
        this.contactPhone = c.contactPhone();
        this.authorHandle = authorHandle;
        this.authorAvatar = authorAvatar;
        this.status = "open";
        this.createdAt = OffsetDateTime.now();
    }

    public String getId() { return id; }
    public String getKind() { return kind; }
    public String getCategory() { return category; }
    public String getTitle() { return title; }
    public String getDescription() { return description; }
    public String getLocation() { return location; }
    public String getBudget() { return budget; }
    public String getContactPhone() { return contactPhone; }
    public String getAuthorHandle() { return authorHandle; }
    public String getAuthorAvatar() { return authorAvatar; }
    public String getStatus() { return status; }
    public OffsetDateTime getCreatedAt() { return createdAt; }

    public void close() { this.status = "closed"; }
}
