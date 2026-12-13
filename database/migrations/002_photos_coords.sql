-- Photos des annonces + coordonnées GPS (pour la carte)
CREATE TABLE IF NOT EXISTS property_photos (
  id          SERIAL PRIMARY KEY,
  property_id INT  NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
  url         TEXT NOT NULL,
  created_at  TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_property_photos_property ON property_photos(property_id);

ALTER TABLE properties
  ADD COLUMN IF NOT EXISTS latitude  DOUBLE PRECISION,
  ADD COLUMN IF NOT EXISTS longitude DOUBLE PRECISION;
