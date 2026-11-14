-- ============================================================
-- Migration 017 — Direct-message attachments
-- ============================================================
-- routes/messages.py (list_messages / send_message) reads and writes
-- messages.attachment_json to carry photo, file and voice-note metadata.
-- Migration 012 created `messages` without that column, so every
-- GET/POST on /api/messages/conversations/:id/messages failed with
-- "no such column: m.attachment_json" (HTTP 500) and the Android chat
-- screen rendered an empty conversation.
--
-- The migration runner makes ALTER TABLE ... ADD COLUMN idempotent by
-- checking PRAGMA table_info first, so re-running this file is safe.
--
-- Apply with:
--   python backend/migrations/migration_runner.py --remote --file 017_messages_attachment_json.sql

ALTER TABLE messages ADD COLUMN attachment_json TEXT;
