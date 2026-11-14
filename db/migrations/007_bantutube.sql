-- Marcbantu Africa — BantuTube schema (Migration 007)
PRAGMA foreign_keys = OFF;

CREATE TABLE IF NOT EXISTS videos (
  id                INTEGER PRIMARY KEY AUTOINCREMENT,
  farmer_id         INTEGER NOT NULL,
  stream_uid        TEXT UNIQUE,
  r2_key            TEXT,
  title             TEXT NOT NULL,
  description       TEXT,
  category          TEXT,
  tags              TEXT,
  thumbnail_url     TEXT,
  playback_hls_url  TEXT,
  playback_dash_url TEXT,
  download_mp4_url  TEXT,
  duration_seconds  INTEGER,
  size_bytes        INTEGER,
  width             INTEGER,
  height            INTEGER,
  status            TEXT NOT NULL DEFAULT 'pending',
  visibility        TEXT NOT NULL DEFAULT 'public',
  content_type      TEXT NOT NULL DEFAULT 'video',
  view_count        INTEGER NOT NULL DEFAULT 0,
  like_count        INTEGER NOT NULL DEFAULT 0,
  comment_count     INTEGER NOT NULL DEFAULT 0,
  save_count        INTEGER NOT NULL DEFAULT 0,
  share_count       INTEGER NOT NULL DEFAULT 0,
  report_count      INTEGER NOT NULL DEFAULT 0,
  language          TEXT DEFAULT 'en',
  moderation_json   TEXT,
  moderation_score  REAL,
  reject_reason     TEXT,
  published_at      TEXT,
  created_at        TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at        TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_videos_feed           ON videos(status, published_at DESC);
CREATE INDEX IF NOT EXISTS idx_videos_farmer         ON videos(farmer_id, status, published_at DESC);
CREATE INDEX IF NOT EXISTS idx_videos_category       ON videos(category, status, published_at DESC);
CREATE INDEX IF NOT EXISTS idx_videos_content_type   ON videos(content_type, status, published_at DESC);
CREATE INDEX IF NOT EXISTS idx_videos_status_created ON videos(status, created_at DESC);

CREATE TABLE IF NOT EXISTS video_likes (
  video_id    INTEGER NOT NULL,
  farmer_id   INTEGER NOT NULL,
  created_at  TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (video_id, farmer_id)
);
CREATE INDEX IF NOT EXISTS idx_video_likes_farmer ON video_likes(farmer_id, created_at DESC);

CREATE TABLE IF NOT EXISTS video_comments (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  video_id    INTEGER NOT NULL,
  farmer_id   INTEGER NOT NULL,
  parent_id   INTEGER,
  body        TEXT NOT NULL,
  status      TEXT NOT NULL DEFAULT 'published',
  like_count  INTEGER NOT NULL DEFAULT 0,
  created_at  TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_video_comments_video  ON video_comments(video_id, status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_video_comments_farmer ON video_comments(farmer_id, created_at DESC);

CREATE TABLE IF NOT EXISTS video_saves (
  video_id    INTEGER NOT NULL,
  farmer_id   INTEGER NOT NULL,
  created_at  TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (video_id, farmer_id)
);
CREATE INDEX IF NOT EXISTS idx_video_saves_farmer ON video_saves(farmer_id, created_at DESC);

CREATE TABLE IF NOT EXISTS video_views (
  id                INTEGER PRIMARY KEY AUTOINCREMENT,
  video_id          INTEGER NOT NULL,
  farmer_id         INTEGER,
  watched_seconds   INTEGER NOT NULL DEFAULT 0,
  completed         INTEGER NOT NULL DEFAULT 0,
  device            TEXT,
  source            TEXT,
  created_at        TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_video_views_video  ON video_views(video_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_video_views_farmer ON video_views(farmer_id, created_at DESC);

CREATE TABLE IF NOT EXISTS video_watch_progress (
  video_id          INTEGER NOT NULL,
  farmer_id         INTEGER NOT NULL,
  position_seconds  INTEGER NOT NULL,
  duration_seconds  INTEGER,
  updated_at        TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (video_id, farmer_id)
);
CREATE INDEX IF NOT EXISTS idx_watch_progress_farmer ON video_watch_progress(farmer_id, updated_at DESC);

CREATE TABLE IF NOT EXISTS video_downloads (
  video_id      INTEGER NOT NULL,
  farmer_id     INTEGER NOT NULL,
  size_bytes    INTEGER,
  quality       TEXT,
  device_id     TEXT,
  downloaded_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (video_id, farmer_id, device_id)
);
CREATE INDEX IF NOT EXISTS idx_video_downloads_farmer ON video_downloads(farmer_id, downloaded_at DESC);

CREATE TABLE IF NOT EXISTS video_playlists (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  farmer_id       INTEGER NOT NULL,
  title           TEXT NOT NULL,
  description     TEXT,
  cover_video_id  INTEGER,
  is_course       INTEGER NOT NULL DEFAULT 0,
  visibility      TEXT NOT NULL DEFAULT 'public',
  item_count      INTEGER NOT NULL DEFAULT 0,
  total_seconds   INTEGER NOT NULL DEFAULT 0,
  created_at      TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at      TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_playlists_farmer ON video_playlists(farmer_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_playlists_course ON video_playlists(is_course, visibility, created_at DESC);

CREATE TABLE IF NOT EXISTS video_playlist_items (
  playlist_id INTEGER NOT NULL,
  video_id    INTEGER NOT NULL,
  position    INTEGER NOT NULL,
  added_at    TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (playlist_id, video_id)
);
CREATE INDEX IF NOT EXISTS idx_playlist_items_order ON video_playlist_items(playlist_id, position);

CREATE TABLE IF NOT EXISTS video_reports (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  video_id      INTEGER NOT NULL,
  reporter_id   INTEGER NOT NULL,
  reason        TEXT NOT NULL,
  details       TEXT,
  status        TEXT NOT NULL DEFAULT 'open',
  reviewed_by   INTEGER,
  reviewed_at   TEXT,
  created_at    TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_video_reports_open  ON video_reports(status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_video_reports_video ON video_reports(video_id, created_at DESC);

CREATE TABLE IF NOT EXISTS video_channel_follows (
  follower_id INTEGER NOT NULL,
  channel_id  INTEGER NOT NULL,
  created_at  TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (follower_id, channel_id)
);
CREATE INDEX IF NOT EXISTS idx_channel_follows_channel ON video_channel_follows(channel_id, created_at DESC);

CREATE TRIGGER IF NOT EXISTS trg_video_likes_insert
AFTER INSERT ON video_likes
BEGIN
  UPDATE videos SET like_count = like_count + 1 WHERE id = NEW.video_id;
END;

CREATE TRIGGER IF NOT EXISTS trg_video_likes_delete
AFTER DELETE ON video_likes
BEGIN
  UPDATE videos SET like_count = MAX(0, like_count - 1) WHERE id = OLD.video_id;
END;

CREATE TRIGGER IF NOT EXISTS trg_video_saves_insert
AFTER INSERT ON video_saves
BEGIN
  UPDATE videos SET save_count = save_count + 1 WHERE id = NEW.video_id;
END;

CREATE TRIGGER IF NOT EXISTS trg_video_saves_delete
AFTER DELETE ON video_saves
BEGIN
  UPDATE videos SET save_count = MAX(0, save_count - 1) WHERE id = OLD.video_id;
END;

CREATE TRIGGER IF NOT EXISTS trg_video_comments_insert
AFTER INSERT ON video_comments
WHEN NEW.status = 'published'
BEGIN
  UPDATE videos SET comment_count = comment_count + 1 WHERE id = NEW.video_id;
END;

CREATE TRIGGER IF NOT EXISTS trg_video_comments_delete
AFTER DELETE ON video_comments
BEGIN
  UPDATE videos SET comment_count = MAX(0, comment_count - 1) WHERE id = OLD.video_id;
END;

CREATE TRIGGER IF NOT EXISTS trg_video_reports_insert
AFTER INSERT ON video_reports
BEGIN
  UPDATE videos SET report_count = report_count + 1 WHERE id = NEW.video_id;
  UPDATE videos
     SET status = 'flagged'
   WHERE id = NEW.video_id
     AND status = 'published'
     AND report_count >= 5;
END;

PRAGMA foreign_keys = ON;
