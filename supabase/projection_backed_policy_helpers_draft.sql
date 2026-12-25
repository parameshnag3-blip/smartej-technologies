-- SMARTEJ TECHNOLOGIES — projection-backed RLS helper integration draft
-- DESIGN ONLY. Do not apply to a live/shared database.
-- Preconditions:
--   1. private.user_access(user_id uuid primary key, role public.admin_role, active boolean)
--   2. private.team_access(team_id uuid, user_id uuid, primary key(team_id,user_id))
--   3. Trusted atomic synchronization + reconciliation are implemented and tested.
--   4. This file is reviewed in a disposable Supabase/PostgreSQL project.
--
-- This draft intentionally does NOT create projection tables or synchronization
-- triggers: those require an approved provisioning identity and lifecycle design.
-- It only defines the target least-privilege read path for the five policy helpers.

-- Run as a trusted migration administrator in a disposable project.
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'smartej_policy_owner') THEN
    CREATE ROLE smartej_policy_owner
      NOLOGIN NOINHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
  END IF;
END
$$;

-- Verify the projection objects exist with the expected minimal shape.
DO $$
BEGIN
  IF to_regclass('private.user_access') IS NULL
     OR to_regclass('private.team_access') IS NULL THEN
    RAISE EXCEPTION 'BLOCKED: authorization projections are not installed';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema='private' AND table_name='user_access'
      AND column_name='user_id' AND data_type='uuid'
  ) OR NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema='private' AND table_name='user_access'
      AND column_name='role' AND udt_name='admin_role'
  ) OR NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema='private' AND table_name='user_access'
      AND column_name='active' AND data_type='boolean'
  ) OR NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema='private' AND table_name='team_access'
      AND column_name='team_id' AND data_type='uuid'
  ) OR NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema='private' AND table_name='team_access'
      AND column_name='user_id' AND data_type='uuid'
  ) THEN
    RAISE EXCEPTION 'BLOCKED: authorization projection columns do not match expected contract';
  END IF;
END
$$;

REVOKE ALL ON SCHEMA private FROM PUBLIC, anon, authenticated;
GRANT USAGE ON SCHEMA private TO authenticated, smartej_policy_owner;
-- Temporary CREATE is required for the ownership transfer below; revoke it after.
REVOKE ALL ON private.user_access, private.team_access
  FROM PUBLIC, anon, authenticated, smartej_policy_owner;
GRANT SELECT ON private.user_access, private.team_access TO smartej_policy_owner;

-- Replace policy helpers with projection-only reads. No helper below queries
-- public.profiles or public.team_members, avoiding source-table RLS recursion.
CREATE OR REPLACE FUNCTION private.current_admin_role()
RETURNS public.admin_role
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT ua.role
  FROM private.user_access AS ua
  WHERE ua.user_id = (SELECT auth.uid())
    AND ua.active = true
$function$;

CREATE OR REPLACE FUNCTION private.is_active_admin()
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT EXISTS (
    SELECT 1
    FROM private.user_access AS ua
    WHERE ua.user_id = (SELECT auth.uid())
      AND ua.active = true
  )
$function$;

CREATE OR REPLACE FUNCTION private.is_founder_admin()
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT EXISTS (
    SELECT 1
    FROM private.user_access AS ua
    WHERE ua.user_id = (SELECT auth.uid())
      AND ua.active = true
      AND ua.role = 'founder_admin'::public.admin_role
  )
$function$;

CREATE OR REPLACE FUNCTION private.is_team_member(target_team uuid)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT EXISTS (
    SELECT 1
    FROM private.user_access AS ua
    JOIN private.team_access AS ta ON ta.user_id = ua.user_id
    WHERE ua.user_id = (SELECT auth.uid())
      AND ua.active = true
      AND ta.team_id = target_team
  )
$function$;

CREATE OR REPLACE FUNCTION private.can_access_enquiry(
  target_team uuid,
  target_assignee uuid
)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT
    private.is_founder_admin()
    OR (
      private.current_admin_role() = 'operations_admin'::public.admin_role
      AND private.is_team_member(target_team)
    )
    OR (
      private.current_admin_role() = 'enquiry_agent'::public.admin_role
      AND target_assignee = (SELECT auth.uid())
      AND private.is_team_member(target_team)
    )
$function$;

-- Assign every helper to the dedicated read-only owner.
GRANT CREATE ON SCHEMA private TO smartej_policy_owner;
ALTER FUNCTION private.current_admin_role() OWNER TO smartej_policy_owner;
ALTER FUNCTION private.is_active_admin() OWNER TO smartej_policy_owner;
ALTER FUNCTION private.is_founder_admin() OWNER TO smartej_policy_owner;
ALTER FUNCTION private.is_team_member(uuid) OWNER TO smartej_policy_owner;
ALTER FUNCTION private.can_access_enquiry(uuid, uuid) OWNER TO smartej_policy_owner;
REVOKE CREATE ON SCHEMA private FROM smartej_policy_owner;

-- No direct projection reads for API clients. Execute is granted only for RLS
-- policy evaluation; private must remain excluded from PostgREST exposed schemas.
REVOKE ALL ON FUNCTION private.current_admin_role() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION private.is_active_admin() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION private.is_founder_admin() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION private.is_team_member(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION private.can_access_enquiry(uuid, uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION private.current_admin_role() TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_active_admin() TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_founder_admin() TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_team_member(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION private.can_access_enquiry(uuid, uuid) TO authenticated;
-- SECURITY DEFINER functions execute as their owner. Grant the owner the
-- minimum nested helper/auth UID EXECUTE rights needed by function calls.
GRANT USAGE ON SCHEMA auth TO smartej_policy_owner;
GRANT EXECUTE ON FUNCTION auth.uid() TO smartej_policy_owner;
GRANT EXECUTE ON FUNCTION private.is_founder_admin() TO smartej_policy_owner;
GRANT EXECUTE ON FUNCTION private.current_admin_role() TO smartej_policy_owner;
GRANT EXECUTE ON FUNCTION private.is_team_member(uuid) TO smartej_policy_owner;

-- Fail-closed owner/grant assertions.
DO $$
DECLARE
  owner_oid oid;
BEGIN
  SELECT oid INTO owner_oid FROM pg_roles WHERE rolname='smartej_policy_owner';
  IF owner_oid IS NULL
     OR (SELECT rolcanlogin OR rolsuper OR rolcreatedb OR rolcreaterole OR rolreplication OR rolbypassrls
         FROM pg_roles WHERE oid=owner_oid) THEN
    RAISE EXCEPTION 'BLOCKED: policy owner role attributes are unsafe';
  END IF;
  IF EXISTS (
    SELECT 1 FROM pg_auth_members
    WHERE member = owner_oid
  ) THEN
    RAISE EXCEPTION 'BLOCKED: policy owner must not inherit membership in another role';
  END IF;
  IF has_table_privilege('smartej_policy_owner','private.user_access','INSERT')
     OR has_table_privilege('smartej_policy_owner','private.user_access','UPDATE')
     OR has_table_privilege('smartej_policy_owner','private.user_access','DELETE')
     OR has_table_privilege('smartej_policy_owner','private.team_access','INSERT')
     OR has_table_privilege('smartej_policy_owner','private.team_access','UPDATE')
     OR has_table_privilege('smartej_policy_owner','private.team_access','DELETE') THEN
    RAISE EXCEPTION 'BLOCKED: policy owner has projection write privileges';
  END IF;
  IF has_table_privilege('authenticated','private.user_access','SELECT')
     OR has_table_privilege('authenticated','private.team_access','SELECT')
     OR has_table_privilege('anon','private.user_access','SELECT') THEN
    RAISE EXCEPTION 'BLOCKED: API client can directly read authorization projections';
  END IF;
END
$$;

-- REQUIRED BEFORE ANY APPROVAL:
-- * apply only after the projection sync mechanism exists and passes its tests;
-- * run the real application RLS suite under anon/authenticated roles;
-- * verify role revocation and team membership changes take effect immediately;
-- * inspect actual PostgREST exposed schemas and provider/default privileges;
-- * verify all five helpers are owned by smartej_policy_owner;
-- * separately design and test the two write RPCs under a different restricted
--   owner. This file does not change their ownership or privileges.
