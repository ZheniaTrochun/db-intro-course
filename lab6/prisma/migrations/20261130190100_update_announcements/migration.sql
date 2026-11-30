BEGIN;

ALTER TABLE "announcements" RENAME COLUMN "body" TO "content";
ALTER TABLE "announcements" ADD COLUMN "is_pinned" BOOLEAN NOT NULL DEFAULT false;

COMMIT;
