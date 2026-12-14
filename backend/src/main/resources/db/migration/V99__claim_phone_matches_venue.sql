-- V99: Patron yetkisi başvurusunda girilen numara mekanın kayıtlı numarasıyla aynıysa admin için işaret.
ALTER TABLE venue_claim_request ADD COLUMN IF NOT EXISTS phone_matches_venue BOOLEAN NOT NULL DEFAULT FALSE;
