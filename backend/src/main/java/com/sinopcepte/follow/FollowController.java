package com.sinopcepte.follow;

import java.util.List;

import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RestController;

import com.sinopcepte.auth.AppUser;
import com.sinopcepte.auth.AppUserRepository;
import com.sinopcepte.auth.CurrentUser;
import com.sinopcepte.auth.Handles;
import com.sinopcepte.web.BadRequestException;
import com.sinopcepte.web.NotFoundException;

/**
 * {@code GET /api/users/{handle}/follow} herkese açık (sayılar; girişliyse "takip ediyor muyum").
 * Takip et/bırak ve kendi takip listen oturum ister; hedef kişi yoldan, takip eden her zaman oturumdan gelir.
 */
@RestController
public class FollowController {

    private final FollowService follows;
    private final AppUserRepository users;
    private final CurrentUser currentUser;

    public FollowController(FollowService follows, AppUserRepository users, CurrentUser currentUser) {
        this.follows = follows;
        this.users = users;
        this.currentUser = currentUser;
    }

    private AppUser target(String handle) {
        return users.findByUsername(Handles.normalize(handle))
                .orElseThrow(() -> new NotFoundException("Kullanıcı bulunamadı"));
    }

    @GetMapping("/api/users/{handle}/follow")
    public FollowService.FollowStats stats(@PathVariable String handle, Authentication auth) {
        Long viewer = currentUser.find(auth).map(AppUser::getId).orElse(null);
        return follows.stats(target(handle).getId(), viewer);
    }

    @PutMapping("/api/users/{handle}/follow")
    public FollowService.FollowStats follow(@PathVariable String handle, Authentication auth) {
        AppUser me = currentUser.require(auth);
        AppUser t = target(handle);
        if (!follows.follow(me.getId(), t.getId())) {
            throw new BadRequestException("Kendini takip edemezsin");
        }
        return follows.stats(t.getId(), me.getId());
    }

    @DeleteMapping("/api/users/{handle}/follow")
    public FollowService.FollowStats unfollow(@PathVariable String handle, Authentication auth) {
        AppUser me = currentUser.require(auth);
        AppUser t = target(handle);
        follows.unfollow(me.getId(), t.getId());
        return follows.stats(t.getId(), me.getId());
    }

    @GetMapping("/api/me/following")
    public List<String> following(Authentication auth) {
        return follows.followingHandles(currentUser.require(auth).getId());
    }
}
