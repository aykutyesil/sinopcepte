-- V95: İstemci desc/phone/wa alanlarını her zaman metin bekler; OSM kayıtlarında boşları '' yap.
UPDATE item SET description = '' WHERE description IS NULL AND id LIKE 'osm-%';
UPDATE item SET phone = '' WHERE phone IS NULL AND id LIKE 'osm-%';
UPDATE item SET wa = '' WHERE wa IS NULL AND id LIKE 'osm-%';
