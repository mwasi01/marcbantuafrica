-- ============================================================
-- Migration 021 — View-once messages
-- ============================================================
-- A view-once message may be opened by the recipient exactly once. The
-- media fields are withheld from list responses after it has been viewed,
-- so the protection lives on the server rather than in the client UI.
--
--   view_once   1 for a message that may be opened once
--   viewed_at   when the recipient first opened it (NULL until then)
--
-- The migration runner makes ADD COLUMN idempotent via PRAGMA table_info.

ALTER TABLE messages ADD COLUMN view_once INTEGER NOT NULL DEFAULT 0;
ALTER TABLE messages ADD COLUMN viewed_at TEXT;

CREATE INDEX IF NOT EXISTS idx_messages_view_once ON messages(conversation_id, view_once);
