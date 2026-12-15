package com.sinopcepte.follow;

import java.util.List;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Takip ilişkisi. Kendini takip etmek yok; tekrar takip etmek ve takipte olmayanı bırakmak sessizce geçer. */
@Service
public class FollowService {

    public record FollowStats(long followers, long following, boolean followedByMe) {
    }

    private final JdbcTemplate jdbc;

    public FollowService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    /** {@code false}: kendini takip etmeye çalıştı. */
    @Transactional
    public boolean follow(long followerId, long followeeId) {
        if (followerId == followeeId) {
            return false;
        }
        jdbc.update("insert into user_follow (follower_id, followee_id) values (?, ?) on conflict do nothing",
                followerId, followeeId);
        return true;
    }

    @Transactional
    public void unfollow(long followerId, long followeeId) {
        jdbc.update("delete from user_follow where follower_id = ? and followee_id = ?", followerId, followeeId);
    }

    public FollowStats stats(long userId, Long viewerId) {
        Long followers = jdbc.queryForObject("select count(*) from user_follow where followee_id = ?", Long.class, userId);
        Long following = jdbc.queryForObject("select count(*) from user_follow where follower_id = ?", Long.class, userId);
        boolean mine = viewerId != null && Boolean.TRUE.equals(jdbc.queryForObject(
                "select exists(select 1 from user_follow where follower_id = ? and followee_id = ?)",
                Boolean.class, viewerId, userId));
        return new FollowStats(followers == null ? 0 : followers, following == null ? 0 : following, mine);
    }

    /** Takip ettiklerinin rumuzları (akışta "Takip Ediliyor" süzgeci için). */
    public List<String> followingHandles(long userId) {
        return jdbc.queryForList("""
                select u.username from user_follow f join app_user u on u.id = f.followee_id
                where f.follower_id = ? order by f.created_at desc""", String.class, userId);
    }
}
