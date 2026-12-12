package com.sinopcepte.posts;

import java.time.Instant;

public record PostDto(String id, String authorHandle, String authorAvatar, String body, Instant createdAt, boolean mine,
                      String parentId, int likes, int reposts, int replies, boolean liked, boolean reposted) {
}
