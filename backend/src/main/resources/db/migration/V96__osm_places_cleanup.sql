-- V96: OSM'den gelen hatalı/ilgisiz kayıtları ayıkla, İngilizce adları Türkçeleştir.
DELETE FROM item WHERE id IN (
    'osm-n3639272859',  -- 2015 motosiklet festivali kamp alanı (eski etkinlik)
    'osm-w236822087',   -- Cumhuriyet İlkokulu (okul)
    'osm-w890052075');  -- Yaşlılar Dinlenme Lokali (çocuk parkı değil)
UPDATE item SET category = 'gezi', badge = 'Gezilecek yer' WHERE id = 'osm-w115131751';  -- Uğur Mumcu Meydanı
UPDATE item SET title = 'Tarihi hamam' WHERE id = 'osm-n8273814298';
UPDATE item SET title = 'Yukarı hamam' WHERE id = 'osm-w756779723';
UPDATE item SET title = 'Irmak Restaurant' WHERE id = 'osm-n9053488817';
