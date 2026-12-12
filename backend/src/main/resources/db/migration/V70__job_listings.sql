-- V70: İş ilanları ve "... arıyorum" (usta / hizmet arama) ilanları

CREATE TABLE IF NOT EXISTS job_listing (
    id             VARCHAR(64)   PRIMARY KEY,
    kind           VARCHAR(16)   NOT NULL,              -- 'is_ilani' | 'ariyorum'
    category       VARCHAR(32)   NOT NULL,
    title          VARCHAR(150)  NOT NULL,
    description    TEXT,
    location       VARCHAR(120)  NOT NULL DEFAULT 'Sinop Merkez',
    budget         VARCHAR(60),
    contact_phone  VARCHAR(32),
    author_handle  VARCHAR(64)   NOT NULL,
    author_avatar  VARCHAR(32)   NOT NULL DEFAULT 'default',
    status         VARCHAR(16)   NOT NULL DEFAULT 'open', -- 'open' | 'closed'
    created_at     TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS job_listing_kind_idx ON job_listing (kind, status, created_at DESC);
CREATE INDEX IF NOT EXISTS job_listing_author_idx ON job_listing (author_handle);
