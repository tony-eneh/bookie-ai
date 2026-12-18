-- New categories default to an icon name instead of an emoji. Existing rows
-- are untouched: the app maps stored emoji to icons at display time.
-- Revert: ALTER TABLE "categories" ALTER COLUMN "icon" SET DEFAULT '📦';
ALTER TABLE "categories" ALTER COLUMN "icon" SET DEFAULT 'package';
