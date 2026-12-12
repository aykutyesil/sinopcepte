package com.sinopcepte.posts;

import java.util.List;
import java.util.Map;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.sinopcepte.auth.AppUser;
import com.sinopcepte.auth.CurrentUser;

@RestController
@RequestMapping("/api/posts")
public class PostController {
    public record CreatePost(String body) {}

    private final PostService service;
    private final CurrentUser currentUser;

    public PostController(PostService service, CurrentUser currentUser) {
        this.service = service;
        this.currentUser = currentUser;
    }

    @GetMapping
    public List<PostDto> list(Authentication auth) {
        AppUser viewer = currentUser.find(auth).orElse(null);
        return service.list(viewer);
    }

    @PostMapping
    public ResponseEntity<PostDto> create(@RequestBody(required = false) CreatePost req, Authentication auth) {
        return ResponseEntity.ok(service.create(currentUser.require(auth), req == null ? null : req.body()));
    }

    @GetMapping("/{id}/replies")
    public List<PostDto> replies(@PathVariable("id") String id, Authentication auth) {
        return service.replies(id, currentUser.find(auth).orElse(null));
    }

    @PostMapping("/{id}/replies")
    public ResponseEntity<PostDto> reply(@PathVariable("id") String id, @RequestBody(required = false) CreatePost req,
                                         Authentication auth) {
        return ResponseEntity.ok(service.reply(currentUser.require(auth), id, req == null ? null : req.body()));
    }

    @PostMapping("/{id}/like")
    public ResponseEntity<PostDto> like(@PathVariable("id") String id, Authentication auth) {
        return ResponseEntity.ok(service.toggle(currentUser.require(auth), id, PostReaction.LIKE));
    }

    @PostMapping("/{id}/repost")
    public ResponseEntity<PostDto> repost(@PathVariable("id") String id, Authentication auth) {
        return ResponseEntity.ok(service.toggle(currentUser.require(auth), id, PostReaction.REPOST));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable("id") String id, Authentication auth) {
        service.delete(currentUser.require(auth), id);
        return ResponseEntity.noContent().build();
    }

    @ExceptionHandler(IllegalArgumentException.class)
    ResponseEntity<Map<String, String>> badInput(IllegalArgumentException e) {
        return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
    }
}
