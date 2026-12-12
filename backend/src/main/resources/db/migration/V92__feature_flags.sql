-- V92: Kademeli açılış için özellik bayrakları. Hiçbir özellik silinmez; lansmanda kapalı başlar.
CREATE TABLE IF NOT EXISTS feature_flag (
    flag_key    VARCHAR(32)  PRIMARY KEY,
    enabled     BOOLEAN      NOT NULL DEFAULT FALSE,
    updated_by  VARCHAR(64),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

INSERT INTO feature_flag (flag_key, enabled) VALUES
    ('checkin', FALSE),
    ('okeye4', FALSE),
    ('taxi', FALSE),
    ('campus', FALSE),
    ('jobs', FALSE),
    ('marketplace', FALSE),
    ('confession', FALSE)
ON CONFLICT (flag_key) DO NOTHING;
