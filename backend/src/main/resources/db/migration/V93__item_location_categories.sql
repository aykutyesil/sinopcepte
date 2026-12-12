-- V93: Harita için konum ve ihtiyaca göre yeni kategoriler.
ALTER TABLE item ADD COLUMN IF NOT EXISTS lat DOUBLE PRECISION;
ALTER TABLE item ADD COLUMN IF NOT EXISTS lng DOUBLE PRECISION;

ALTER TABLE item DROP CONSTRAINT IF EXISTS item_category_chk;
ALTER TABLE item ADD CONSTRAINT item_category_chk CHECK (category IN (
    'mekan', 'tekel', 'taksi', 'eczane', 'cicek',
    'yemek', 'kahvalti', 'kahve', 'cocuk', 'plaj', 'gezi'));
