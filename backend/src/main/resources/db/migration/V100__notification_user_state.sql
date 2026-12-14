-- V100: Herkese giden (recipient_handle NULL) bildirimlerin okundu/gizli durumu kullanıcı başına tutulur.
-- Önceden tek ortak `read` alanı vardı: biri açınca herkes için okundu sayılıyor, biri silince herkesten siliniyordu.
CREATE TABLE IF NOT EXISTS notification_user_state (
    notification_id  VARCHAR(64) NOT NULL REFERENCES app_notification (id) ON DELETE CASCADE,
    user_handle      VARCHAR(64) NOT NULL,
    read             BOOLEAN     NOT NULL DEFAULT FALSE,
    hidden           BOOLEAN     NOT NULL DEFAULT FALSE,
    PRIMARY KEY (notification_id, user_handle)
);

-- Ortak alanda kalmış "okundu" kimseye ait değil; herkes kendi açana kadar okunmamış görsün.
UPDATE app_notification SET read = FALSE WHERE recipient_handle IS NULL;
