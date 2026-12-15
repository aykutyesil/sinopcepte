-- Profil ayrıntıları: okul, bölüm ve virgülsüz satır listeleri (hobiler, ilgi alanları, sevdikleri).
-- Listeler '\n' ile ayrılmış metin olarak tutulur; API'de dizi olarak döner.
alter table app_user add column school varchar(80);
alter table app_user add column department varchar(80);
alter table app_user add column hobbies varchar(400);
alter table app_user add column interests varchar(400);
alter table app_user add column likes varchar(400);
