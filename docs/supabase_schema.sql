-- Supabase Schema Draft for Settings-driven Routines & Goals
-- This schema matches the local Drift database with sync-ready columns.

-- 1. Tracker Definitions
CREATE TABLE tracker_definitions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) NOT NULL,
  
  key TEXT NOT NULL,
  module TEXT NOT NULL,
  type TEXT NOT NULL,
  aggregation TEXT NOT NULL,
  unit TEXT,
  min NUMERIC,
  max NUMERIC,
  step NUMERIC,
  is_active BOOLEAN DEFAULT true,
  
  -- Sync columns
  version INT DEFAULT 1,
  dirty BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),
  deleted_at TIMESTAMPTZ,
  
  UNIQUE (user_id, key)
);

-- 2. Routine Templates
CREATE TABLE routine_templates (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) NOT NULL,
  
  module TEXT NOT NULL,
  title TEXT NOT NULL,
  icon_key TEXT,
  theme_key TEXT,
  
  -- Sync columns
  version INT DEFAULT 1,
  dirty BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),
  deleted_at TIMESTAMPTZ
);

-- 3. Routine Schedules
CREATE TABLE routine_schedules (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) NOT NULL,
  
  routine_id UUID REFERENCES routine_templates(id) ON DELETE CASCADE,
  week_mask INT NOT NULL,
  is_enabled BOOLEAN DEFAULT true,
  
  -- Sync columns
  version INT DEFAULT 1,
  dirty BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),
  deleted_at TIMESTAMPTZ
);

-- 4. Routine Tracker Links
CREATE TABLE routine_tracker_links (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) NOT NULL,
  
  routine_id UUID REFERENCES routine_templates(id) ON DELETE CASCADE,
  tracker_definition_id UUID REFERENCES tracker_definitions(id) ON DELETE CASCADE,
  target_value NUMERIC,
  
  -- Sync columns
  version INT DEFAULT 1,
  dirty BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),
  deleted_at TIMESTAMPTZ
);

-- 5. Goals
CREATE TABLE goals (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) NOT NULL,
  
  module TEXT NOT NULL,
  title TEXT NOT NULL,
  goal_type TEXT NOT NULL,
  metric_key TEXT,
  target_value NUMERIC,
  description TEXT,
  
  -- Sync columns
  version INT DEFAULT 1,
  dirty BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),
  deleted_at TIMESTAMPTZ
);

-- 6. Tracker Entries
CREATE TABLE tracker_entries (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) NOT NULL,
  
  entry_at TIMESTAMPTZ NOT NULL,
  module TEXT NOT NULL,
  tracker_key TEXT NOT NULL,
  
  value_num NUMERIC,
  value_int INT,
  value_bool BOOLEAN,
  value_text TEXT,
  
  source TEXT DEFAULT 'manual',
  note TEXT,
  
  -- Sync columns
  version INT DEFAULT 1,
  dirty BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),
  deleted_at TIMESTAMPTZ
);

-- INDEXES for fast retrieval
CREATE INDEX idx_tracker_definitions_user_module ON tracker_definitions(user_id, module);
CREATE INDEX idx_routine_templates_user_module ON routine_templates(user_id, module);
CREATE INDEX idx_tracker_entries_user_date ON tracker_entries(user_id, entry_at DESC);
CREATE INDEX idx_tracker_entries_user_tracker ON tracker_entries(user_id, tracker_key);
