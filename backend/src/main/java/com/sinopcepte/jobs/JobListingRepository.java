package com.sinopcepte.jobs;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface JobListingRepository extends JpaRepository<JobListing, String> {

    @Query("""
        SELECT j FROM JobListing j
        WHERE j.status = 'open'
          AND (CAST(:kind AS string) IS NULL OR j.kind = CAST(:kind AS string))
          AND (CAST(:category AS string) IS NULL OR j.category = CAST(:category AS string))
          AND (CAST(:q AS string) IS NULL OR (
                LOWER(j.title) LIKE CONCAT('%', CAST(:q AS string), '%')
                OR LOWER(j.description) LIKE CONCAT('%', CAST(:q AS string), '%')
                OR LOWER(j.location) LIKE CONCAT('%', CAST(:q AS string), '%')
          ))
        ORDER BY j.createdAt DESC
    """)
    List<JobListing> search(@Param("kind") String kind, @Param("category") String category, @Param("q") String q);
}
