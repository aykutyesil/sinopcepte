package com.sinopcepte.auth;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;

import com.sinopcepte.TestHttp;

import tools.jackson.databind.JsonNode;

/**
 * Güvenlik açıkları için regresyon testleri (2026-12-14):
 * <ol>
 *   <li>forgot-password yanıtı sıfırlama token'ını döndürüyordu → herkes herhangi bir hesabı ele geçirebilirdi.</li>
 *   <li>forgot-password kayıtsız hesapta 404 dönüp kullanıcı varlığını sızdırıyordu.</li>
 *   <li>reset-password 6 karakterlik şifre kabul ediyordu (kayıt kuralı 8).</li>
 *   <li>Mekan sahibi, kendi mekanının yolu üzerinden başka mekanın etkinliğini silebiliyordu.</li>
 * </ol>
 */
class SecurityRegressionTest extends UserTestSupport {

    @Autowired
    JdbcTemplate jdbc;

    private TestHttp.Res forgot(String emailOrHandle) {
        // Uç CSRF muaf ve oturumsuz: saldırganın göndereceği istek gibi, oturum/CSRF olmadan.
        return newClient().send("POST", "/api/auth/forgot-password",
                "{\"emailOrHandle\":" + q(emailOrHandle) + "}", null);
    }

    private String latestTokenFor(String handle) {
        return jdbc.queryForObject(
                "SELECT t.token FROM password_reset_token t JOIN app_user u ON u.id = t.user_id "
                        + "WHERE u.username = ? ORDER BY t.expires_at DESC LIMIT 1",
                String.class, handle);
    }

    @Test
    void forgotPasswordNeverReturnsTokenAndDoesNotRevealAccountExistence() {
        String handle = uniqueHandle("sifre");
        registered(handle, PASSWORD);

        TestHttp.Res existing = forgot(handle);
        TestHttp.Res missing = forgot("boyle-biri-yok-" + handle);

        assertThat(existing.status()).as(existing.body()).isEqualTo(200);
        assertThat(missing.status()).as(missing.body()).isEqualTo(200);

        JsonNode body = existing.json();
        assertThat(keys(body)).containsExactly("message");
        assertThat(existing.body()).isEqualTo(missing.body());

        String token = latestTokenFor(handle);
        assertThat(token).isNotBlank();
        assertThat(existing.body()).doesNotContain(token);
    }

    @Test
    void resetPasswordEnforcesRegistrationMinimumAndWorksWithEmailedToken() {
        String handle = uniqueHandle("reset");
        registered(handle, PASSWORD);
        assertThat(forgot(handle).status()).isEqualTo(200);
        String token = latestTokenFor(handle);

        TestHttp anon = newClient();
        TestHttp.Res tooShort = anon.send("POST", "/api/auth/reset-password",
                "{\"token\":" + q(token) + ",\"newPassword\":\"1234567\"}", null);
        assertThat(tooShort.status()).as(tooShort.body()).isEqualTo(400);

        String newPassword = "yeni-parola-57";
        TestHttp.Res ok = anon.send("POST", "/api/auth/reset-password",
                "{\"token\":" + q(token) + ",\"newPassword\":" + q(newPassword) + "}", null);
        assertThat(ok.status()).as(ok.body()).isEqualTo(204);

        loggedIn(handle, newPassword);

        // Token tek kullanımlık
        TestHttp.Res reuse = anon.send("POST", "/api/auth/reset-password",
                "{\"token\":" + q(token) + ",\"newPassword\":\"baska-parola-99\"}", null);
        assertThat(reuse.status()).isEqualTo(400);
    }

    @Test
    void venueOwnerCannotDeleteAnotherVenuesEvent() {
        String patronHandle = uniqueHandle("patron");
        TestHttp patron = registered(patronHandle, PASSWORD);
        TestHttp admin = loggedIn(ADMIN_USER, ADMIN_PASS);

        TestHttp.Res own = admin.sendWithCsrf("POST", "/api/admin/venues/m-4/owner",
                "{\"ownerHandle\":" + q(patronHandle) + "}");
        assertThat(own.status()).as(own.body()).isEqualTo(200);

        // Başka mekanın (m-5) etkinliği
        TestHttp.Res other = admin.sendWithCsrf("POST", "/api/venues/m-5/events",
                "{\"title\":\"Baska mekan etkinligi\",\"date\":\"Bu Aksam\"}");
        assertThat(other.status()).as(other.body()).isEqualTo(200);
        String otherId = other.json().get("id").asString();

        TestHttp.Res attack = patron.sendWithCsrf("DELETE", "/api/venues/m-4/events/" + otherId, null);
        assertThat(attack.status()).as(attack.body()).isEqualTo(404);
        assertThat(newClient().get("/api/events").body()).contains(otherId);

        // Kendi mekanının etkinliğini silebilir
        TestHttp.Res mine = patron.sendWithCsrf("POST", "/api/venues/m-4/events",
                "{\"title\":\"Kendi etkinligim\",\"date\":\"Bu Aksam\"}");
        assertThat(mine.status()).as(mine.body()).isEqualTo(200);
        String mineId = mine.json().get("id").asString();
        assertThat(patron.sendWithCsrf("DELETE", "/api/venues/m-4/events/" + mineId, null).status()).isEqualTo(204);

        // Temizlik
        assertThat(admin.sendWithCsrf("DELETE", "/api/admin/events/" + otherId, null).status()).isIn(200, 204);
    }
}
