-- ============================================================
-- Migration 019 — Paged lesson content + evidence base
-- ============================================================
-- Lessons used to carry one line of "content". Real course material needs
-- (a) many pages per lesson and (b) a citation list so every claim can be
-- traced to a published source.
--
-- lesson_pages      one row per page of a lesson, ordered by page_num
-- lesson_references the evidence base for that lesson (FAO, CIAT, KALRO,
--                   World Bank, peer-reviewed studies, etc.)
--
-- Idempotent: IF NOT EXISTS + UNIQUE constraints + INSERT OR IGNORE in seeds.

CREATE TABLE IF NOT EXISTS lesson_pages (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    lesson_id INTEGER NOT NULL,
    page_num INTEGER NOT NULL,
    title TEXT,
    body TEXT NOT NULL,
    created_at TEXT DEFAULT (datetime('now')),
    UNIQUE (lesson_id, page_num),
    FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_lesson_pages_lesson ON lesson_pages(lesson_id, page_num);

CREATE TABLE IF NOT EXISTS lesson_references (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    lesson_id INTEGER NOT NULL,
    cite_key TEXT NOT NULL,
    title TEXT NOT NULL,
    authors TEXT,
    year INTEGER,
    publisher TEXT,
    url TEXT,
    note TEXT,
    created_at TEXT DEFAULT (datetime('now')),
    UNIQUE (lesson_id, cite_key),
    FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_lesson_refs_lesson ON lesson_references(lesson_id);
