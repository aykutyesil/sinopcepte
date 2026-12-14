package com.sinopcepte.notification;

import java.time.OffsetDateTime;

/** İstemciye giden bildirim; `read` isteyen kullanıcıya göre hesaplanır. */
public record NotificationDto(String id, String recipientHandle, String type, String title, String body,
        String timeLabel, boolean read, String href, String actionLabel, OffsetDateTime createdAt) {

    static NotificationDto of(AppNotification n, boolean read) {
        return new NotificationDto(n.getId(), n.getRecipientHandle(), n.getType(), n.getTitle(), n.getBody(),
                n.getTimeLabel(), read, n.getHref(), n.getActionLabel(), n.getCreatedAt());
    }
}
