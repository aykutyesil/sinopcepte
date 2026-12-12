package com.sinopcepte.posts;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** Bir kullanıcının bir gönderiye beğenisi ({@code like}) ya da repostu ({@code repost}). */
@Entity
@Table(name = "post_reaction")
public class PostReaction {
    public static final String LIKE = "like";
    public static final String REPOST = "repost";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(name = "post_id", nullable = false)
    private String postId;
    @Column(nullable = false)
    private String handle;
    @Column(nullable = false)
    private String kind;

    protected PostReaction() {}

    public PostReaction(String postId, String handle, String kind) {
        this.postId = postId;
        this.handle = handle;
        this.kind = kind;
    }

    public String getPostId() { return postId; }
    public String getHandle() { return handle; }
    public String getKind() { return kind; }
}
