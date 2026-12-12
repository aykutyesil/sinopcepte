package com.sinopcepte.posts;

import java.time.Instant;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "post")
public class Post {
    @Id
    private String id;
    @Column(name = "author_handle", nullable = false)
    private String authorHandle;
    @Column(name = "author_avatar", nullable = false)
    private String authorAvatar;
    @Column(nullable = false, length = 280)
    private String body;
    @Column(name = "parent_id")
    private String parentId;
    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    protected Post() {}

    public Post(String id, String authorHandle, String authorAvatar, String body, String parentId) {
        this.parentId = parentId;
        this.id = id;
        this.authorHandle = authorHandle;
        this.authorAvatar = authorAvatar;
        this.body = body;
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public String getAuthorHandle() { return authorHandle; }
    public String getAuthorAvatar() { return authorAvatar; }
    public String getBody() { return body; }
    public String getParentId() { return parentId; }
    public Instant getCreatedAt() { return createdAt; }
}
