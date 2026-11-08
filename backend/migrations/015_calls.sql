-- ============================================================
-- Migration 015 — Voice Calls (WebRTC signaling)
-- ============================================================

CREATE TABLE IF NOT EXISTS calls (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    caller_id INTEGER NOT NULL,
    callee_id INTEGER NOT NULL,
    status TEXT NOT NULL CHECK(status IN ('ringing', 'accepted', 'rejected', 'ended', 'missed', 'failed')),
    offer TEXT,                    -- SDP offer from caller
    answer TEXT,                   -- SDP answer from callee
    caller_candidates TEXT,        -- JSON array of caller ICE candidates
    callee_candidates TEXT,        -- JSON array of callee ICE candidates
    started_at TEXT DEFAULT (datetime('now')),
    accepted_at TEXT,
    ended_at TEXT,
    duration_seconds INTEGER,
    end_reason TEXT,
    FOREIGN KEY (caller_id) REFERENCES farmers(id) ON DELETE CASCADE,
    FOREIGN KEY (callee_id) REFERENCES farmers(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_calls_caller ON calls(caller_id, started_at DESC);
CREATE INDEX IF NOT EXISTS idx_calls_callee ON calls(callee_id, started_at DESC);
CREATE INDEX IF NOT EXISTS idx_calls_status ON calls(status);
