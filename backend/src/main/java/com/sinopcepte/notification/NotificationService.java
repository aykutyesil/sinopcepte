package com.sinopcepte.notification;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.sinopcepte.auth.AppUser;
import com.sinopcepte.web.ForbiddenException;
import com.sinopcepte.web.NotFoundException;

/**
 * Kişisel bildirimlerde okundu bilgisi satırın kendisinde; herkese giden (alıcısı boş) bildirimlerde
 * kullanıcı başına {@code notification_user_state} tablosunda. Böylece biri açınca başkası için okundu
 * sayılmaz, biri silince yalnız kendi listesinden kalkar.
 */
@Service
public class NotificationService {

    private record State(boolean read, boolean hidden) {
    }

    private final AppNotificationRepository notifications;
    private final JdbcTemplate jdbc;

    public NotificationService(AppNotificationRepository notifications, JdbcTemplate jdbc) {
        this.notifications = notifications;
        this.jdbc = jdbc;
    }

    @Transactional(readOnly = true)
    public List<NotificationDto> listForUser(AppUser user) {
        String handle = user.getUsername();
        Map<String, State> states = statesFor(handle);
        return notifications.findForUser(handle).stream()
                .filter(n -> !isBroadcast(n) || !states.getOrDefault(n.getId(), new State(false, false)).hidden())
                .map(n -> NotificationDto.of(n, isBroadcast(n)
                        ? states.getOrDefault(n.getId(), new State(false, false)).read()
                        : n.isRead()))
                .toList();
    }

    @Transactional
    public NotificationDto markAsRead(AppUser user, String id) {
        AppNotification notif = owned(user, id);
        if (isBroadcast(notif)) {
            upsert(id, user.getUsername(), true, false);
            return NotificationDto.of(notif, true);
        }
        notif.setRead(true);
        return NotificationDto.of(notifications.save(notif), true);
    }

    @Transactional
    public void markAllRead(AppUser user) {
        String handle = user.getUsername();
        notifications.markAllReadForUser(handle);
        jdbc.update("INSERT INTO notification_user_state (notification_id, user_handle, read) "
                + "SELECT id, ?, TRUE FROM app_notification WHERE recipient_handle IS NULL "
                + "ON CONFLICT (notification_id, user_handle) DO UPDATE SET read = TRUE", handle);
    }

    @Transactional
    public void delete(AppUser user, String id) {
        AppNotification notif = owned(user, id);
        if (isBroadcast(notif)) {
            // Herkese giden bildirim silinmez; yalnız bu kullanıcının listesinden kalkar.
            upsert(id, user.getUsername(), true, true);
            return;
        }
        notifications.delete(notif);
    }

    private AppNotification owned(AppUser user, String id) {
        AppNotification notif = notifications.findById(id)
                .orElseThrow(() -> new NotFoundException("Bildirim bulunamadı"));
        if (!isBroadcast(notif) && !notif.getRecipientHandle().equalsIgnoreCase(user.getUsername())) {
            throw new ForbiddenException("Bu bildirime erişim yetkiniz yok");
        }
        return notif;
    }

    private static boolean isBroadcast(AppNotification n) {
        return n.getRecipientHandle() == null;
    }

    private Map<String, State> statesFor(String handle) {
        Map<String, State> m = new HashMap<>();
        jdbc.query("SELECT notification_id, read, hidden FROM notification_user_state WHERE user_handle = ?",
                rs -> {
                    m.put(rs.getString(1), new State(rs.getBoolean(2), rs.getBoolean(3)));
                }, handle);
        return m;
    }

    private void upsert(String id, String handle, boolean read, boolean hidden) {
        jdbc.update("INSERT INTO notification_user_state (notification_id, user_handle, read, hidden) VALUES (?, ?, ?, ?) "
                + "ON CONFLICT (notification_id, user_handle) DO UPDATE SET read = notification_user_state.read OR EXCLUDED.read, "
                + "hidden = notification_user_state.hidden OR EXCLUDED.hidden", id, handle, read, hidden);
    }
}
