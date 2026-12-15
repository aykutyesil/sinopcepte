package com.sinopcepte.image;

import java.time.Duration;
import java.util.Map;
import java.util.UUID;

import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RestController;

import com.sinopcepte.auth.AppUser;
import com.sinopcepte.auth.CurrentUser;
import com.sinopcepte.web.BadRequestException;
import com.sinopcepte.web.NotFoundException;

/**
 * Görsel yükleme: gövde ham bayt (Content-Type image/webp|jpeg|png), en çok {@link #MAX_BYTES}.
 * İçerik türü başlığa değil dosyanın ilk baytlarına göre doğrulanır. Herkes okuyabilir, yalnız üye yükler.
 */
@RestController
public class ImageController {

    public static final int MAX_BYTES = 400 * 1024;
    /** Bir kullanıcı günde en çok bu kadar görsel yükleyebilir. */
    static final int DAILY_LIMIT = 60;

    private final JdbcTemplate jdbc;
    private final CurrentUser currentUser;

    public ImageController(JdbcTemplate jdbc, CurrentUser currentUser) {
        this.jdbc = jdbc;
        this.currentUser = currentUser;
    }

    @PostMapping(value = "/api/images", consumes = {"image/webp", "image/jpeg", "image/png"})
    public ResponseEntity<Map<String, String>> upload(@RequestBody byte[] body,
                                                      @RequestHeader("Content-Type") String declared,
                                                      Authentication auth) {
        AppUser me = currentUser.require(auth);
        if (body == null || body.length == 0) {
            throw new BadRequestException("Görsel boş.");
        }
        if (body.length > MAX_BYTES) {
            throw new BadRequestException("Görsel çok büyük (en çok 400 KB).");
        }
        String type = sniff(body);
        if (type == null) {
            throw new BadRequestException("Yalnız JPEG, PNG ya da WebP yüklenebilir.");
        }
        Integer today = jdbc.queryForObject(
                "select count(*) from uploaded_image where owner_handle = ? and created_at > now() - interval '1 day'",
                Integer.class, me.getUsername());
        if (today != null && today >= DAILY_LIMIT) {
            throw new BadRequestException("Bugünlük görsel yükleme sınırına ulaştın.");
        }
        String id = "img-" + UUID.randomUUID().toString().replace("-", "").substring(0, 20);
        jdbc.update("insert into uploaded_image (id, owner_handle, content_type, data) values (?, ?, ?, ?)",
                id, me.getUsername(), type, body);
        return ResponseEntity.status(HttpStatus.CREATED).body(Map.of("url", "/api/images/" + id));
    }

    @GetMapping("/api/images/{id}")
    public ResponseEntity<byte[]> get(@PathVariable String id) {
        if (!id.matches("img-[a-f0-9]{20}")) {
            throw new NotFoundException("Görsel bulunamadı");
        }
        return jdbc.query("select content_type, data from uploaded_image where id = ?", rs -> {
            if (!rs.next()) {
                throw new NotFoundException("Görsel bulunamadı");
            }
            return ResponseEntity.ok()
                    .contentType(MediaType.parseMediaType(rs.getString(1)))
                    .cacheControl(CacheControl.maxAge(Duration.ofDays(365)).cachePublic().immutable())
                    .header("X-Content-Type-Options", "nosniff")
                    .body(rs.getBytes(2));
        }, id);
    }

    /** Dosya imzası: JPEG FF D8 FF, PNG 89 50 4E 47, WebP "RIFF....WEBP". */
    static String sniff(byte[] b) {
        if (b.length >= 3 && (b[0] & 0xff) == 0xFF && (b[1] & 0xff) == 0xD8 && (b[2] & 0xff) == 0xFF) return "image/jpeg";
        if (b.length >= 4 && (b[0] & 0xff) == 0x89 && b[1] == 'P' && b[2] == 'N' && b[3] == 'G') return "image/png";
        if (b.length >= 12 && b[0] == 'R' && b[1] == 'I' && b[2] == 'F' && b[3] == 'F'
                && b[8] == 'W' && b[9] == 'E' && b[10] == 'B' && b[11] == 'P') return "image/webp";
        return null;
    }
}
