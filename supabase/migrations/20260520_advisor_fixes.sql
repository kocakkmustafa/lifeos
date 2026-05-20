-- 20260520_advisor_fixes.sql
-- Security Advisor uyarılarını fix eden migration.
-- Production'da Chrome MCP üzerinden manuel olarak da uygulandı (20 May 2026).
-- Bu dosya yeniden deploy için referans + audit trail amaçlı.

-- ============================================================
-- 1) v_tracker_daily_agg → SECURITY INVOKER (Postgres 15+)
-- Aggregate view'lar SECURITY DEFINER ile çalışırsa kullanıcı RLS'ini
-- bypass eder. INVOKER mode'da view sorgu yapan kullanıcının yetkisiyle
-- çalışır → tracker_entries RLS'i devreye girer.
-- ============================================================
ALTER VIEW public.v_tracker_daily_agg SET (security_invoker = true);

-- ============================================================
-- 2) Function search_path fix
-- set_updated_at() fonksiyonu mutable search_path uyarısı veriyordu.
-- search_path boş string = qualified isim zorunlu = injection saldırısı
-- riski yok.
-- ============================================================
ALTER FUNCTION public.set_updated_at() SET search_path = '';

-- ============================================================
-- 3) Anon (public) role'ünden hassas tablolara erişim kaldır
-- RLS yetersiz — base GRANT'ler hala anon role'üne SELECT izni veriyordu.
-- ============================================================
REVOKE ALL ON public.tracker_entries FROM anon;
REVOKE ALL ON public.trackers FROM anon;
REVOKE ALL ON public.v_tracker_daily_agg FROM anon;

-- ============================================================
-- 4) user_categories + user_entries için RLS + policy seti
-- Bu tablolar advisor'da "Public Can See Object in Grant Roles"
-- warning'i veriyordu. RLS açılıp policy'ler eklendi.
-- ============================================================
ALTER TABLE public.user_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_entries ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON public.user_categories FROM anon;
REVOKE ALL ON public.user_entries FROM anon;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.user_categories TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.user_entries TO authenticated;

DROP POLICY IF EXISTS user_categories_select_own ON public.user_categories;
DROP POLICY IF EXISTS user_categories_insert_own ON public.user_categories;
DROP POLICY IF EXISTS user_categories_update_own ON public.user_categories;
DROP POLICY IF EXISTS user_categories_delete_own ON public.user_categories;
DROP POLICY IF EXISTS user_entries_select_own ON public.user_entries;
DROP POLICY IF EXISTS user_entries_insert_own ON public.user_entries;
DROP POLICY IF EXISTS user_entries_update_own ON public.user_entries;
DROP POLICY IF EXISTS user_entries_delete_own ON public.user_entries;

CREATE POLICY user_categories_select_own
  ON public.user_categories FOR SELECT TO authenticated
  USING (user_id = auth.uid());
CREATE POLICY user_categories_insert_own
  ON public.user_categories FOR INSERT TO authenticated
  WITH CHECK (user_id = auth.uid());
CREATE POLICY user_categories_update_own
  ON public.user_categories FOR UPDATE TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());
CREATE POLICY user_categories_delete_own
  ON public.user_categories FOR DELETE TO authenticated
  USING (user_id = auth.uid());

CREATE POLICY user_entries_select_own
  ON public.user_entries FOR SELECT TO authenticated
  USING (user_id = auth.uid());
CREATE POLICY user_entries_insert_own
  ON public.user_entries FOR INSERT TO authenticated
  WITH CHECK (user_id = auth.uid());
CREATE POLICY user_entries_update_own
  ON public.user_entries FOR UPDATE TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());
CREATE POLICY user_entries_delete_own
  ON public.user_entries FOR DELETE TO authenticated
  USING (user_id = auth.uid());

COMMENT ON SCHEMA public IS
  'LifeOS — Security Advisor pass (0 errors, 5 by-design warnings) — 2026-05-20.';
