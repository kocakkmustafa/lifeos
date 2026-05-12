-- Households / couples mode — schema, indices, and Row-Level Security.
--
-- A household is a shared scope across one or more authenticated users.
-- Members can opt into sharing specific life-domain modules (finance,
-- calendar, life) without exposing health by default. Invitations use a
-- short, single-use code so the inviter can share it out-of-band (text
-- message, AirDrop, or QR) without exposing a full URL.
--
-- Design notes:
--   * Per-member share flags live on `household_members` so each user can
--     independently revoke a single module.
--   * Invitations have a short TTL (72 hours) and are single-use; rotating
--     a code is simple — just insert a new row and let the old one expire.
--   * RLS is the only authorisation surface: there is no service-role path
--     from the mobile app.
--   * Deletions are soft (`deleted_at`) to stay aligned with the rest of the
--     V3 event-sourcing scheme.

CREATE TABLE IF NOT EXISTS public.households (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL DEFAULT 'Home',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  deleted_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS households_owner_idx
  ON public.households(owner_id)
  WHERE deleted_at IS NULL;

CREATE TABLE IF NOT EXISTS public.household_members (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  household_id UUID NOT NULL REFERENCES public.households(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (role IN ('owner', 'partner', 'guest')),
  share_finance BOOLEAN NOT NULL DEFAULT false,
  share_calendar BOOLEAN NOT NULL DEFAULT false,
  share_life BOOLEAN NOT NULL DEFAULT false,
  -- Health/journal are NEVER shared by default — sensitive data class.
  share_health BOOLEAN NOT NULL DEFAULT false,
  joined_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  deleted_at TIMESTAMPTZ,
  UNIQUE (household_id, user_id)
);

CREATE INDEX IF NOT EXISTS household_members_user_idx
  ON public.household_members(user_id)
  WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS household_members_household_idx
  ON public.household_members(household_id)
  WHERE deleted_at IS NULL;

CREATE TABLE IF NOT EXISTS public.household_invitations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  household_id UUID NOT NULL REFERENCES public.households(id) ON DELETE CASCADE,
  -- Short, human-friendly invitation code (e.g. "7K2-9XR").
  code TEXT NOT NULL UNIQUE,
  invited_by UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  intended_role TEXT NOT NULL DEFAULT 'partner'
    CHECK (intended_role IN ('partner', 'guest')),
  expires_at TIMESTAMPTZ NOT NULL DEFAULT (now() + interval '72 hours'),
  consumed_at TIMESTAMPTZ,
  consumed_by UUID REFERENCES auth.users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS household_invitations_code_idx
  ON public.household_invitations(code)
  WHERE consumed_at IS NULL;

-- ── Row-Level Security ─────────────────────────────────────────────

ALTER TABLE public.households ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.household_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.household_invitations ENABLE ROW LEVEL SECURITY;

-- Owner can see and mutate their own households.
CREATE POLICY households_owner_select ON public.households
  FOR SELECT USING (owner_id = auth.uid() AND deleted_at IS NULL);

CREATE POLICY households_owner_insert ON public.households
  FOR INSERT WITH CHECK (owner_id = auth.uid());

CREATE POLICY households_owner_update ON public.households
  FOR UPDATE USING (owner_id = auth.uid());

-- Members can read the household record they belong to.
CREATE POLICY households_member_select ON public.households
  FOR SELECT USING (
    EXISTS (
      SELECT 1
        FROM public.household_members m
       WHERE m.household_id = households.id
         AND m.user_id = auth.uid()
         AND m.deleted_at IS NULL
    )
    AND deleted_at IS NULL
  );

-- Members can see their own membership rows; owners see the whole household.
CREATE POLICY household_members_self_select ON public.household_members
  FOR SELECT USING (
    user_id = auth.uid()
    OR EXISTS (
      SELECT 1
        FROM public.households h
       WHERE h.id = household_members.household_id
         AND h.owner_id = auth.uid()
    )
  );

CREATE POLICY household_members_self_update ON public.household_members
  FOR UPDATE USING (user_id = auth.uid());

CREATE POLICY household_members_owner_insert ON public.household_members
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1
        FROM public.households h
       WHERE h.id = household_members.household_id
         AND h.owner_id = auth.uid()
    )
  );

CREATE POLICY household_members_owner_delete ON public.household_members
  FOR DELETE USING (
    EXISTS (
      SELECT 1
        FROM public.households h
       WHERE h.id = household_members.household_id
         AND h.owner_id = auth.uid()
    )
  );

-- Invitations: owner of the target household can create / read invites.
-- Other authenticated users can look up an invite by code only.
CREATE POLICY household_invitations_owner_select ON public.household_invitations
  FOR SELECT USING (
    EXISTS (
      SELECT 1
        FROM public.households h
       WHERE h.id = household_invitations.household_id
         AND h.owner_id = auth.uid()
    )
  );

CREATE POLICY household_invitations_owner_insert ON public.household_invitations
  FOR INSERT WITH CHECK (
    invited_by = auth.uid()
    AND EXISTS (
      SELECT 1
        FROM public.households h
       WHERE h.id = household_invitations.household_id
         AND h.owner_id = auth.uid()
    )
  );

-- Consuming an invite is performed via the `consume_household_invitation`
-- RPC so we can enforce: code valid, not expired, not already consumed,
-- and (atomically) insert the membership row.
CREATE OR REPLACE FUNCTION public.consume_household_invitation(invite_code TEXT)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_invite public.household_invitations%ROWTYPE;
  v_member_id UUID;
BEGIN
  SELECT *
    INTO v_invite
    FROM public.household_invitations
   WHERE code = invite_code
     AND consumed_at IS NULL
     AND expires_at > now()
   FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'invalid_or_expired_invitation';
  END IF;

  -- Insert the membership row (idempotent on the unique constraint).
  INSERT INTO public.household_members (
    household_id, user_id, role
  ) VALUES (
    v_invite.household_id, auth.uid(), v_invite.intended_role
  )
  ON CONFLICT (household_id, user_id) DO UPDATE
    SET deleted_at = NULL,
        updated_at = now()
  RETURNING id INTO v_member_id;

  UPDATE public.household_invitations
     SET consumed_at = now(),
         consumed_by = auth.uid()
   WHERE id = v_invite.id;

  RETURN v_member_id;
END;
$$;

REVOKE ALL ON FUNCTION public.consume_household_invitation(TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.consume_household_invitation(TEXT)
  TO authenticated;
