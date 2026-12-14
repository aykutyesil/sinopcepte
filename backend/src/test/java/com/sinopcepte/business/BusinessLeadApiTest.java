package com.sinopcepte.business;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;

import com.sinopcepte.TestHttp;
import com.sinopcepte.auth.UserTestSupport;

class BusinessLeadApiTest extends UserTestSupport {

    private static final String LEAD = "{\"venueName\":\"Deneme Kafe\",\"contactName\":\"Ayşe\","
            + "\"phone\":\"0555 111 22 33\",\"service\":\"google\",\"itemId\":\"m-1\",\"note\":\"akşam arayın\"}";

    private TestHttp admin() {
        return loggedIn(ADMIN_USER, ADMIN_PASS);
    }

    private void setFlag(boolean on) {
        TestHttp.Res r = admin().sendWithCsrf("PUT", "/api/admin/features/business", "{\"enabled\":" + on + "}");
        assertThat(r.status()).as(r.body()).isEqualTo(200);
    }

    @AfterEach
    void flagOff() {
        setFlag(false);
    }

    @Test
    void closedFlagHidesPublicForm() {
        setFlag(false);
        assertThat(csrfClient().sendWithCsrf("POST", "/api/business-leads", LEAD).status()).isEqualTo(404);
    }

    @Test
    void anonymousSubmitShowsUpForAdminAndStatusChanges() {
        setFlag(true);
        TestHttp.Res created = csrfClient().sendWithCsrf("POST", "/api/business-leads", LEAD);
        assertThat(created.status()).as(created.body()).isEqualTo(201);
        String id = created.json().get("id").asString();
        // Herkese açık yanıt telefonu geri yansıtmaz.
        assertThat(created.body()).doesNotContain("0555");

        TestHttp admin = admin();
        TestHttp.Res list = admin.get("/api/admin/business-leads");
        assertThat(list.status()).isEqualTo(200);
        assertThat(list.body()).contains(id, "Deneme Kafe", "\"status\":\"NEW\"");

        TestHttp.Res upd = admin.sendWithCsrf("PUT", "/api/admin/business-leads/" + id, "{\"status\":\"CONTACTED\"}");
        assertThat(upd.status()).isEqualTo(200);
        assertThat(upd.json().get("status").asString()).isEqualTo("CONTACTED");
        assertThat(admin.sendWithCsrf("PUT", "/api/admin/business-leads/" + id, "{\"status\":\"X\"}").status()).isEqualTo(400);
    }

    @Test
    void invalidInputIs400() {
        setFlag(true);
        assertThat(csrfClient().sendWithCsrf("POST", "/api/business-leads",
                LEAD.replace("0555 111 22 33", "abc")).status()).isEqualTo(400);
        assertThat(csrfClient().sendWithCsrf("POST", "/api/business-leads",
                LEAD.replace("\"google\"", "\"bedava\"")).status()).isEqualTo(400);
        assertThat(csrfClient().sendWithCsrf("POST", "/api/business-leads",
                LEAD.replace("Deneme Kafe", " ")).status()).isEqualTo(400);
    }

    @Test
    void nonAdminCannotListLeads() {
        assertThat(newClient().get("/api/admin/business-leads").status()).isEqualTo(401);
        TestHttp user = registered(uniqueHandle("isletme"), PASSWORD);
        assertThat(user.get("/api/admin/business-leads").status()).isEqualTo(403);
    }
}
