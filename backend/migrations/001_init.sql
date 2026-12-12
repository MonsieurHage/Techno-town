-- Ville Techno - MVP schema (PostgreSQL)

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  display_name TEXT,
  birth_year INTEGER,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS user_profiles (
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  chosen_level TEXT NOT NULL DEFAULT '5e' CHECK (chosen_level IN ('5e', '4e', '3e')),
  avatar_preset TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Single save slot MVP (can be extended to multiple slots later)
CREATE TABLE IF NOT EXISTS saves (
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  save_version INTEGER NOT NULL DEFAULT 1,
  payload_json JSONB NOT NULL DEFAULT '{}'::jsonb,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS refresh_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash TEXT NOT NULL,
  expires_at TIMESTAMPTZ NOT NULL,
  revoked_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_refresh_tokens_user_id ON refresh_tokens(user_id);

-- Learning events for adaptation + spaced repetition
CREATE TABLE IF NOT EXISTS learning_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  event_type TEXT NOT NULL,
  mission_id TEXT,
  objective_id TEXT,
  competency_tag TEXT,
  level TEXT CHECK (level IN ('5e', '4e', '3e')),
  success BOOLEAN,
  hints_used INTEGER NOT NULL DEFAULT 0,
  time_spent_sec INTEGER,
  error_tags JSONB,
  metadata_json JSONB,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_learning_events_user_time ON learning_events(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_learning_events_objective ON learning_events(user_id, objective_id);

-- Simplified spaced repetition queue
CREATE TABLE IF NOT EXISTS spaced_reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  objective_id TEXT NOT NULL,
  competency_tag TEXT,
  level TEXT CHECK (level IN ('5e', '4e', '3e')),
  due_at TIMESTAMPTZ NOT NULL,
  interval_days INTEGER NOT NULL DEFAULT 1,
  repetitions INTEGER NOT NULL DEFAULT 0,
  last_result TEXT CHECK (last_result IN ('success', 'partial', 'fail')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(user_id, objective_id)
);

CREATE INDEX IF NOT EXISTS idx_spaced_reviews_due ON spaced_reviews(user_id, due_at);
