-- Küçük görseller (menü ürün fotoğrafı vb.). İstemci yüklemeden önce küçültür; sunucu 400 KB'tan büyüğünü reddeder.
create table uploaded_image (
    id           varchar(40)  primary key,
    owner_handle varchar(64)  not null,
    content_type varchar(20)  not null,
    data         bytea        not null,
    created_at   timestamptz  not null default now()
);
create index uploaded_image_owner_idx on uploaded_image (owner_handle, created_at);
