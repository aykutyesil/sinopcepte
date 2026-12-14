package com.sinopcepte.feature;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

import com.sinopcepte.TestHttp;
import com.sinopcepte.auth.UserTestSupport;

class FeatureFlagApiTest extends UserTestSupport {

    private TestHttp admin() {
        return loggedIn(ADMIN_USER, ADMIN_PASS);
    }

    @Test
    void publicFlagsListAllKeys() {
        TestHttp.Res res = newClient().get("/api/features");
        assertThat(res.status()).isEqualTo(200);
        assertThat(keys(res.json())).containsExactlyInAnyOrder(
                "checkin", "okeye4", "taxi", "campus", "jobs", "marketplace", "confession", "business");
    }

    @Test
    void disabledFeatureReturns404AndEnabledReturns200() {
        TestHttp admin = admin();
        TestHttp.Res off = admin.sendWithCsrf("PUT", "/api/admin/features/confession", "{\"enabled\":false}");
        assertThat(off.status()).as(off.body()).isEqualTo(200);
        assertThat(off.json().get("enabled").asBoolean()).isFalse();
        assertThat(off.json().get("updatedBy").asString()).isEqualTo(ADMIN_USER);

        assertThat(newClient().get("/api/confessions").status()).isEqualTo(404);
        assertThat(newClient().get("/api/posts").status()).isEqualTo(404);
        assertThat(newClient().get("/api/features").json().get("confession").asBoolean()).isFalse();
        // Bayraksız özellikler etkilenmez
        assertThat(newClient().get("/api/jobs").status()).isEqualTo(200);

        TestHttp.Res on = admin.sendWithCsrf("PUT", "/api/admin/features/confession", "{\"enabled\":true}");
        assertThat(on.status()).isEqualTo(200);
        assertThat(newClient().get("/api/confessions").status()).isEqualTo(200);
    }

    @Test
    void nonAdminCannotToggle() {
        TestHttp anon = csrfClient();
        assertThat(anon.sendWithCsrf("PUT", "/api/admin/features/jobs", "{\"enabled\":false}").status()).isEqualTo(401);

        TestHttp user = registered(uniqueHandle("bayrak"), PASSWORD);
        assertThat(user.sendWithCsrf("PUT", "/api/admin/features/jobs", "{\"enabled\":false}").status()).isEqualTo(403);
        assertThat(newClient().get("/api/jobs").status()).isEqualTo(200);
    }

    @Test
    void unknownKeyIs404AndMissingBodyIs400() {
        TestHttp admin = admin();
        assertThat(admin.sendWithCsrf("PUT", "/api/admin/features/yok", "{\"enabled\":true}").status()).isEqualTo(404);
        assertThat(admin.sendWithCsrf("PUT", "/api/admin/features/jobs", "{}").status()).isEqualTo(400);
    }
}
