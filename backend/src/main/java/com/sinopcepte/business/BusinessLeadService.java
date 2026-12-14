package com.sinopcepte.business;

import java.time.Clock;
import java.time.Duration;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.regex.Pattern;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import com.sinopcepte.auth.RateLimiter;
import com.sinopcepte.web.BadRequestException;
import com.sinopcepte.web.NotFoundException;

/** İşletme başvuruları: herkese açık form (bayrak + IP sınırı), admin listesi ve durum. */
@Service
public class BusinessLeadService {

    static final Set<String> SERVICES = Set.of("sinopcepte", "google", "paket", "diger");
    static final Set<String> STATUSES = Set.of("NEW", "CONTACTED", "DONE", "REJECTED");
    private static final Pattern PHONE = Pattern.compile("^\\+?[0-9 ()-]{10,20}$");

    public record Submit(String venueName, String contactName, String phone, String service, String itemId,
            String note) {
    }

    private final JdbcTemplate jdbc;
    private final RateLimiter limiter = new RateLimiter(5, Duration.ofHours(1), Clock.systemUTC());

    public BusinessLeadService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public BusinessLeadDto submit(Submit s, String clientIp) {
        limiter.check(clientIp);
        if (s == null) {
            throw new BadRequestException("Form boş");
        }
        String venue = required(s.venueName(), 120, "Mekan adı");
        String contact = required(s.contactName(), 80, "Adın");
        String phone = required(s.phone(), 20, "Telefon");
        if (!PHONE.matcher(phone).matches()) {
            throw new BadRequestException("Telefon numarası geçersiz");
        }
        String service = s.service() == null ? "" : s.service().trim();
        if (!SERVICES.contains(service)) {
            throw new BadRequestException("Hizmet seçimi geçersiz");
        }
        String itemId = blankToNull(s.itemId());
        if (itemId != null) {
            Integer n = jdbc.queryForObject("SELECT COUNT(*) FROM item WHERE id = ?", Integer.class, itemId);
            if (n == null || n == 0) {
                itemId = null;
            }
        }
        String note = s.note() == null ? "" : s.note().trim();
        if (note.length() > 500) {
            throw new BadRequestException("Not en fazla 500 karakter");
        }
        limiter.record(clientIp);
        String id = "bl-" + UUID.randomUUID().toString().substring(0, 8);
        jdbc.update("INSERT INTO business_lead (id, venue_name, contact_name, phone, service, item_id, note) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)", id, venue, contact, phone, service, itemId, note);
        return get(id);
    }

    public List<BusinessLeadDto> list() {
        return jdbc.query("SELECT * FROM business_lead ORDER BY created_at DESC", BusinessLeadService::map);
    }

    public BusinessLeadDto setStatus(String id, String status) {
        if (status == null || !STATUSES.contains(status)) {
            throw new BadRequestException("Durum geçersiz");
        }
        if (jdbc.update("UPDATE business_lead SET status = ? WHERE id = ?", status, id) == 0) {
            throw new NotFoundException("Başvuru bulunamadı");
        }
        return get(id);
    }

    private BusinessLeadDto get(String id) {
        return jdbc.query("SELECT * FROM business_lead WHERE id = ?", BusinessLeadService::map, id).stream()
                .findFirst().orElseThrow(() -> new NotFoundException("Başvuru bulunamadı"));
    }

    private static BusinessLeadDto map(java.sql.ResultSet rs, int i) throws java.sql.SQLException {
        return new BusinessLeadDto(rs.getString("id"), rs.getString("venue_name"), rs.getString("contact_name"),
                rs.getString("phone"), rs.getString("service"), rs.getString("item_id"), rs.getString("note"),
                rs.getString("status"), rs.getTimestamp("created_at").toInstant());
    }

    private static String required(String v, int max, String label) {
        String t = v == null ? "" : v.trim();
        if (t.isEmpty()) {
            throw new BadRequestException(label + " zorunlu");
        }
        if (t.length() > max) {
            throw new BadRequestException(label + " en fazla " + max + " karakter");
        }
        return t;
    }

    private static String blankToNull(String v) {
        return v == null || v.isBlank() ? null : v.trim();
    }
}
