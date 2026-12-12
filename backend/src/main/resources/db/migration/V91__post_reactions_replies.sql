-- V91: akış gönderilerine yanıt (parent_id), beğeni ve repost.
ALTER TABLE post ADD COLUMN parent_id VARCHAR(40) REFERENCES post(id) ON DELETE CASCADE;
CREATE INDEX post_parent_idx ON post (parent_id, created_at);

CREATE TABLE post_reaction (
    id         BIGSERIAL PRIMARY KEY,
    post_id    VARCHAR(40) NOT NULL REFERENCES post(id) ON DELETE CASCADE,
    handle     VARCHAR(64) NOT NULL,
    kind       VARCHAR(8)  NOT NULL CHECK (kind IN ('like', 'repost')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (post_id, handle, kind)
);
CREATE INDEX post_reaction_handle_idx ON post_reaction (handle);
