package com.sinopcepte.jobs;

import java.util.List;
import java.util.UUID;

import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.sinopcepte.auth.AppUser;
import com.sinopcepte.auth.Role;

@Service
public class JobListingService {

    private final JobListingRepository repo;

    public JobListingService(JobListingRepository repo) {
        this.repo = repo;
    }

    @Transactional(readOnly = true)
    public List<JobListingDto> list(String kind, String category, String q, AppUser viewer) {
        // Set.of(...).contains(null) NPE atar: önce null kontrolü
        String k = kind != null && JobListingRules.KINDS.contains(kind) ? kind : null;
        String c = category != null && JobListingRules.CATEGORIES.contains(category) ? category : null;
        String query = (q != null && !q.isBlank()) ? q.trim().toLowerCase() : null;
        String handle = viewer != null ? viewer.getUsername() : null;
        return repo.search(k, c, query).stream().map(j -> JobListingDto.of(j, handle)).toList();
    }

    @Transactional
    public JobListingDto create(AppUser user, JobListingRules.Cmd cmd) {
        JobListingRules.Clean clean = JobListingRules.validate(cmd);
        String id = "job-" + UUID.randomUUID().toString().substring(0, 8);
        String avatar = user.getAvatar() != null ? user.getAvatar() : "default";
        JobListing saved = repo.save(new JobListing(id, clean, user.getUsername(), avatar));
        return JobListingDto.of(saved, user.getUsername());
    }

    @Transactional
    public JobListingDto close(AppUser user, String id) {
        JobListing j = owned(user, id);
        j.close();
        return JobListingDto.of(repo.save(j), user.getUsername());
    }

    @Transactional
    public void delete(AppUser user, String id) {
        repo.delete(owned(user, id));
    }

    private JobListing owned(AppUser user, String id) {
        JobListing j = repo.findById(id).orElseThrow(() -> new IllegalArgumentException("İlan bulunamadı."));
        boolean admin = user.getRole() == Role.ADMIN;
        if (!admin && !user.getUsername().equals(j.getAuthorHandle())) {
            throw new AccessDeniedException("Bu ilan üzerinde yetkiniz yok.");
        }
        return j;
    }
}
