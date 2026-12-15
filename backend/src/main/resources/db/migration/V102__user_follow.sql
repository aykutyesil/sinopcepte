-- Takip: kim kimi takip ediyor. Hesap silinince satırlar da gider.
create table user_follow (
    follower_id bigint not null references app_user(id) on delete cascade,
    followee_id bigint not null references app_user(id) on delete cascade,
    created_at timestamptz not null default now(),
    primary key (follower_id, followee_id),
    constraint user_follow_self_chk check (follower_id <> followee_id)
);
create index user_follow_followee_idx on user_follow (followee_id);
