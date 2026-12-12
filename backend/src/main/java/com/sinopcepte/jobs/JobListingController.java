package com.sinopcepte.jobs;

import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.sinopcepte.auth.AppUser;
import com.sinopcepte.auth.CurrentUser;

@RestController
@RequestMapping("/api/jobs")
public class JobListingController {

    private final JobListingService service;
    private final CurrentUser currentUser;

    public JobListingController(JobListingService service, CurrentUser currentUser) {
        this.service = service;
        this.currentUser = currentUser;
    }

    @GetMapping
    public List<JobListingDto> list(
        @RequestParam(name = "kind", required = false) String kind,
        @RequestParam(name = "category", required = false) String category,
        @RequestParam(name = "q", required = false) String q,
        Authentication auth
    ) {
        AppUser viewer = currentUser.find(auth).orElse(null);
        return service.list(kind, category, q, viewer);
    }

    @PostMapping
    public ResponseEntity<JobListingDto> create(@RequestBody JobListingRules.Cmd cmd, Authentication auth) {
        return ResponseEntity.ok(service.create(currentUser.require(auth), cmd));
    }

    @PostMapping("/{id}/close")
    public ResponseEntity<JobListingDto> close(@PathVariable("id") String id, Authentication auth) {
        return ResponseEntity.ok(service.close(currentUser.require(auth), id));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable("id") String id, Authentication auth) {
        service.delete(currentUser.require(auth), id);
        return ResponseEntity.noContent().build();
    }
}
