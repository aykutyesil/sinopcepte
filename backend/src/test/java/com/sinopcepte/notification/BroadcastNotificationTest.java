package com.sinopcepte.notification;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

import tools.jackson.databind.JsonNode;
import com.sinopcepte.TestHttp;
import com.sinopcepte.auth.UserTestSupport;

/** Herkese giden bildirimin okundu/silindi durumu kullanıcı başınadır. */
class BroadcastNotificationTest extends UserTestSupport {

    private static final String ID = "n-bc-test";

    private boolean readFlag(TestHttp user) {
        for (JsonNode n : user.get("/api/notifications").json()) {
            if (ID.equals(n.get("id").asString())) {
                return n.get("read").asBoolean();
            }
        }
        throw new AssertionError("bildirim listede yok");
    }

    private boolean listed(TestHttp user) {
        for (JsonNode n : user.get("/api/notifications").json()) {
            if (ID.equals(n.get("id").asString())) {
                return true;
            }
        }
        return false;
    }

    @Test
    void readingOrDeletingBroadcastAffectsOnlyThatUser() {
        jdbc.update("DELETE FROM app_notification WHERE id = ?", ID);
        jdbc.update("INSERT INTO app_notification (id, recipient_handle, type, title, body, time_label, read, created_at) "
                + "VALUES (?, NULL, 'city', 'Şehir duyurusu', 'gövde', 'Az önce', FALSE, NOW())", ID);

        TestHttp a = registered(uniqueHandle("bca"), PASSWORD);
        TestHttp b = registered(uniqueHandle("bcb"), PASSWORD);
        assertThat(readFlag(a)).isFalse();
        assertThat(readFlag(b)).isFalse();

        assertThat(a.sendWithCsrf("POST", "/api/notifications/" + ID + "/read", "").status()).isEqualTo(200);
        assertThat(readFlag(a)).isTrue();
        assertThat(readFlag(b)).as("başkası okuyunca okundu sayılmamalı").isFalse();

        assertThat(b.sendWithCsrf("DELETE", "/api/notifications/" + ID, null).status()).isEqualTo(204);
        assertThat(listed(b)).isFalse();
        assertThat(listed(a)).as("başkası silince herkesten gitmemeli").isTrue();
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM app_notification WHERE id = ?", Integer.class, ID)).isEqualTo(1);

        TestHttp c = registered(uniqueHandle("bcc"), PASSWORD);
        assertThat(c.sendWithCsrf("POST", "/api/notifications/read-all", "").status()).isEqualTo(204);
        assertThat(readFlag(c)).isTrue();
    }
}
