-- V90: İtiraflar ekranındaki "Feed" sekmesi için isimli kısa gönderiler (Twitter tarzı).
CREATE TABLE post (
    id            VARCHAR(40)  PRIMARY KEY,
    author_handle VARCHAR(64)  NOT NULL,
    author_avatar VARCHAR(40)  NOT NULL DEFAULT 'default',
    body          VARCHAR(280) NOT NULL,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now()
);
CREATE INDEX post_created_idx ON post (created_at DESC);
CREATE INDEX post_author_idx ON post (author_handle);
