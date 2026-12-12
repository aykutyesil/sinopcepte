package com.sinopcepte.posts;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface PostReactionRepository extends JpaRepository<PostReaction, Long> {
    /** [postId, kind, adet] satırları. */
    @Query("select r.postId, r.kind, count(r) from PostReaction r where r.postId in :ids group by r.postId, r.kind")
    List<Object[]> counts(@Param("ids") Collection<String> ids);

    List<PostReaction> findByHandleAndPostIdIn(String handle, Collection<String> ids);

    Optional<PostReaction> findByPostIdAndHandleAndKind(String postId, String handle, String kind);
}
