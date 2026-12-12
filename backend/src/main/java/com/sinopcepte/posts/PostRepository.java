package com.sinopcepte.posts;

import java.util.Collection;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface PostRepository extends JpaRepository<Post, String> {
    List<Post> findTop100ByParentIdIsNullOrderByCreatedAtDesc();

    List<Post> findByParentIdOrderByCreatedAtAsc(String parentId);

    /** [parentId, yanıt sayısı] satırları. */
    @Query("select p.parentId, count(p) from Post p where p.parentId in :ids group by p.parentId")
    List<Object[]> replyCounts(@Param("ids") Collection<String> ids);
}
