package com.sinopcepte.posts;

import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;

import com.sinopcepte.auth.AppUser;
import com.sinopcepte.auth.AppUserRepository;
import com.sinopcepte.notification.AppNotification;
import com.sinopcepte.notification.AppNotificationRepository;
import com.sinopcepte.auth.Role;

@Service
public class PostService {
    private final PostRepository repo;
    private final PostReactionRepository reactions;
    private final AppNotificationRepository notifications;
    private final AppUserRepository users;

    public PostService(PostRepository repo, PostReactionRepository reactions,
                       AppNotificationRepository notifications, AppUserRepository users) {
        this.notifications = notifications;
        this.users = users;
        this.repo = repo;
        this.reactions = reactions;
    }

    @Transactional(readOnly = true)
    public List<PostDto> list(AppUser viewer) {
        return toDtos(repo.findTop100ByParentIdIsNullOrderByCreatedAtDesc(), viewer);
    }

    @Transactional(readOnly = true)
    public List<PostDto> replies(String postId, AppUser viewer) {
        return toDtos(repo.findByParentIdOrderByCreatedAtAsc(postId), viewer);
    }

    @Transactional
    public PostDto create(AppUser user, String body) {
        return save(user, body, null);
    }

    /** Yanıt her zaman ana gönderiye bağlanır (yanıta yanıt tek seviyede toplanır). */
    @Transactional
    public PostDto reply(AppUser user, String targetId, String body) {
        Post target = find(targetId);
        String root = target.getParentId() != null ? target.getParentId() : target.getId();
        return save(user, body, root);
    }

    @Transactional
    public PostDto toggle(AppUser user, String postId, String kind) {
        Post p = find(postId);
        reactions.findByPostIdAndHandleAndKind(postId, user.getUsername(), kind).ifPresentOrElse(
                reactions::delete,
                () -> reactions.save(new PostReaction(postId, user.getUsername(), kind)));
        reactions.flush();
        return toDtos(List.of(p), user).get(0);
    }

    @Transactional
    public void delete(AppUser user, String id) {
        Post p = find(id);
        if (user.getRole() != Role.ADMIN && !user.getUsername().equals(p.getAuthorHandle())) {
            throw new AccessDeniedException("Bu gönderiyi silemezsin.");
        }
        repo.delete(p);
    }

    private PostDto save(AppUser user, String body, String parentId) {
        String clean = PostRules.cleanBody(body);
        String avatar = user.getAvatar() != null ? user.getAvatar() : "default";
        Post saved = repo.save(new Post("post-" + UUID.randomUUID().toString().substring(0, 8),
                user.getUsername(), avatar, clean, parentId));
        notifyFor(user.getUsername(), saved, parentId);
        return toDtos(List.of(saved), user).get(0);
    }

    /**
     * Etiketlenenlere ve (yanıtsa) ana gönderinin sahibine bildirim. Kendine bildirim yok; var olmayan
     * rumuz sessizce geçilir; aynı kişi hem etiketlenip hem yanıt sahibiyse tek bildirim alır.
     */
    private void notifyFor(String author, Post saved, String parentId) {
        String target = "/sosyal#post-" + (parentId != null ? parentId : saved.getId());
        String excerpt = saved.getBody().length() > 120 ? saved.getBody().substring(0, 117) + "..." : saved.getBody();
        Set<String> done = new HashSet<>();
        done.add(author);
        if (parentId != null) {
            repo.findById(parentId).map(Post::getAuthorHandle).filter(done::add).ifPresent(owner ->
                    send(owner, "reply", "@" + author + " gönderine yanıt verdi", excerpt, target, "Yanıtı gör"));
        }
        for (String h : Mentions.extract(saved.getBody())) {
            if (done.add(h) && users.existsByUsername(h)) {
                send(h, "mention", "@" + author + " seni etiketledi", excerpt, target, "Gönderiyi gör");
            }
        }
    }

    private void send(String to, String type, String title, String body, String href, String action) {
        notifications.save(new AppNotification("n-" + UUID.randomUUID(), to, type, title, body, "Az önce",
                false, href, action, OffsetDateTime.now()));
    }

    private Post find(String id) {
        return repo.findById(id).orElseThrow(() -> new IllegalArgumentException("Gönderi bulunamadı."));
    }

    /** Sayıları ve izleyicinin kendi tepkilerini tek seferde (N+1 olmadan) toplar. */
    private List<PostDto> toDtos(List<Post> posts, AppUser viewer) {
        if (posts.isEmpty()) return List.of();
        List<String> ids = posts.stream().map(Post::getId).toList();
        Map<String, Integer> likes = new HashMap<>();
        Map<String, Integer> reposts = new HashMap<>();
        for (Object[] r : reactions.counts(ids)) {
            ("like".equals(r[1]) ? likes : reposts).put((String) r[0], ((Number) r[2]).intValue());
        }
        Map<String, Integer> replies = new HashMap<>();
        for (Object[] r : repo.replyCounts(ids)) {
            replies.put((String) r[0], ((Number) r[1]).intValue());
        }
        String handle = viewer != null ? viewer.getUsername() : null;
        Set<String> liked = new HashSet<>();
        Set<String> reposted = new HashSet<>();
        if (handle != null) {
            for (PostReaction r : reactions.findByHandleAndPostIdIn(handle, ids)) {
                (PostReaction.LIKE.equals(r.getKind()) ? liked : reposted).add(r.getPostId());
            }
        }
        return posts.stream().map(p -> new PostDto(p.getId(), p.getAuthorHandle(), p.getAuthorAvatar(), p.getBody(),
                p.getCreatedAt(), p.getAuthorHandle().equals(handle), p.getParentId(),
                likes.getOrDefault(p.getId(), 0), reposts.getOrDefault(p.getId(), 0), replies.getOrDefault(p.getId(), 0),
                liked.contains(p.getId()), reposted.contains(p.getId()))).toList();
    }
}
