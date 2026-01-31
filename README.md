# lifeos

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Cloud Sync (Supabase)

LifeOS uses offline-first local storage (Hive) as the source of truth.
Supabase sync is optional and can be enabled in Settings.

### Configure Supabase
Edit `lib/core/services/supabase_config.dart`:
```
static const supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
static const supabaseAnonKey = 'YOUR_ANON_KEY';
```

### SQL (Supabase)
Run this in Supabase SQL editor:
```
create table if not exists user_categories (
  id uuid primary key,
  user_id uuid references auth.users,
  name text not null,
  type text not null, -- number | boolean
  unit text,
  order_index int,
  created_at timestamptz,
  updated_at timestamptz,
  device_id text,
  is_deleted boolean default false
);

create table if not exists user_entries (
  id uuid primary key,
  user_id uuid references auth.users,
  category_id uuid references user_categories(id),
  entry_date date,
  value_number double precision,
  value_bool boolean,
  created_at timestamptz,
  updated_at timestamptz,
  device_id text,
  is_deleted boolean default false
);

create index if not exists idx_user_categories_updated on user_categories(user_id, updated_at);
create index if not exists idx_user_categories_deleted on user_categories(user_id, is_deleted);
create index if not exists idx_user_entries_updated on user_entries(user_id, updated_at);
create index if not exists idx_user_entries_date on user_entries(user_id, entry_date);
create index if not exists idx_user_entries_cat_date on user_entries(user_id, category_id, entry_date);
create index if not exists idx_user_entries_deleted on user_entries(user_id, is_deleted);

alter table user_categories enable row level security;
alter table user_entries enable row level security;

create policy "user_categories_select" on user_categories
  for select using (user_id = auth.uid());
create policy "user_categories_insert" on user_categories
  for insert with check (user_id = auth.uid());
create policy "user_categories_update" on user_categories
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy "user_entries_select" on user_entries
  for select using (user_id = auth.uid());
create policy "user_entries_insert" on user_entries
  for insert with check (user_id = auth.uid());
create policy "user_entries_update" on user_entries
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());
```

### How sync works
- Local Hive is source of truth.
- Sync pulls remote updates (since last sync), merges locally using LWW.
- Then pushes local changes (updated_at > lastSync).
- Deletes are soft: `is_deleted = true`.
- Conflict rule: newer `updated_at` wins; tie-breaker = higher `device_id`.

## MVP Gate Tests

Run unit/widget tests:
```
flutter test
```

Run integration tests (E2E mode):
```
flutter test integration_test/ --dart-define=E2E=true
```

Run app in E2E mode and open debug MVP gate:
```
flutter run --dart-define=E2E=true
```
Then open `/debug/mvp-gate` from Settings (Debug section).
