package com.sinopcepte.follow;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

import com.sinopcepte.TestHttp;
import com.sinopcepte.auth.UserTestSupport;

class FollowApiTest extends UserTestSupport {

    @Test
    void followUnfollowUpdatesCountsAndFollowingList() {
        String a = uniqueHandle("tkp");
        String b = uniqueHandle("tkp");
        TestHttp alice = registered(a, PASSWORD);
        registered(b, PASSWORD);

        TestHttp.Res f = alice.sendWithCsrf("PUT", "/api/users/" + b + "/follow", "");
        assertThat(f.status()).as(f.body()).isEqualTo(200);
        assertThat(f.json().get("followers").asLong()).isEqualTo(1);
        assertThat(f.json().get("followedByMe").asBoolean()).isTrue();
        // Tekrar takip etmek sayıyı artırmaz.
        assertThat(alice.sendWithCsrf("PUT", "/api/users/" + b + "/follow", "").json().get("followers").asLong()).isEqualTo(1);

        assertThat(alice.get("/api/me/following").body()).contains(b);
        TestHttp.Res pub = csrfClient().get("/api/users/" + b + "/follow");
        assertThat(pub.status()).isEqualTo(200);
        assertThat(pub.json().get("followedByMe").asBoolean()).isFalse();

        TestHttp.Res u = alice.sendWithCsrf("DELETE", "/api/users/" + b + "/follow", "");
        assertThat(u.json().get("followers").asLong()).isZero();
        assertThat(alice.get("/api/me/following").body()).doesNotContain(b);
    }

    @Test
    void cannotFollowSelfOrAnonymously() {
        String a = uniqueHandle("tkp");
        TestHttp alice = registered(a, PASSWORD);
        assertThat(alice.sendWithCsrf("PUT", "/api/users/" + a + "/follow", "").status()).isEqualTo(400);
        assertThat(csrfClient().sendWithCsrf("PUT", "/api/users/" + a + "/follow", "").status()).isEqualTo(401);
        assertThat(alice.sendWithCsrf("PUT", "/api/users/yok-boyle-biri-57/follow", "").status()).isEqualTo(404);
    }
}
