-- V98: "İşletmeler için" başvuruları (SinopCepte'de öne çıkma, Google Haritalar kaydı, bakım).
-- Bayrak kapalı başlar; admin açana kadar sayfa ve API gizli.
CREATE TABLE IF NOT EXISTS business_lead (
    id            VARCHAR(16)  PRIMARY KEY,
    venue_name    VARCHAR(120) NOT NULL,
    contact_name  VARCHAR(80)  NOT NULL,
    phone         VARCHAR(20)  NOT NULL,
    service       VARCHAR(16)  NOT NULL CHECK (service IN ('sinopcepte', 'google', 'paket', 'diger')),
    item_id       VARCHAR(64),
    note          VARCHAR(500) NOT NULL DEFAULT '',
    status        VARCHAR(16)  NOT NULL DEFAULT 'NEW' CHECK (status IN ('NEW', 'CONTACTED', 'DONE', 'REJECTED')),
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_business_lead_created ON business_lead (created_at DESC);

INSERT INTO feature_flag (flag_key, enabled) VALUES ('business', FALSE)
ON CONFLICT (flag_key) DO NOTHING;
