-- Disposable PostgreSQL 16 experiment for RLS helper recursion.
-- This tests one candidate pattern only; it is NOT a production migration.
-- Run as a database administrator in an empty disposable database.

\set ON_ERROR_STOP on

CREATE ROLE smartej_rls_helper_owner NOLOGIN BYPASSRLS;

CREATE SCHEMA auth;
CREATE SCHEMA private;
GRANT USAGE ON SCHEMA auth TO authenticated, smartej_rls_helper_owner;
GRANT USAGE ON SCHEMA private TO authenticated;
GRANT CREATE ON SCHEMA private TO smartej_rls_helper_owner;

CREATE FUNCTION auth.uid()
RETURNS uuid
LANGUAGE sql
STABLE
SET search_path = ''
AS $$
  SELECT nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;
GRANT EXECUTE ON FUNCTION auth.uid() TO authenticated, smartej_rls_helper_owner;

CREATE TABLE public.profiles (
  user_id uuid PRIMARY KEY,
  active boolean NOT NULL
);
CREATE TABLE public.enquiries (
  id integer PRIMARY KEY,
  confidential text NOT NULL
);
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.enquiries ENABLE ROW LEVEL SECURITY;

INSERT INTO public.profiles(user_id, active)
VALUES ('00000000-0000-0000-0000-000000000011', true),
       ('00000000-0000-0000-0000-000000000022', false);

GRANT SELECT ON public.profiles TO authenticated;
GRANT SELECT ON public.profiles TO smartej_rls_helper_owner;
-- Deliberately do not grant the helper owner access to unrelated business data.

CREATE FUNCTION private.is_active_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.profiles p
    WHERE p.user_id = (SELECT auth.uid())
      AND p.active = true
  )
$$;
ALTER FUNCTION private.is_active_admin() OWNER TO smartej_rls_helper_owner;
REVOKE CREATE ON SCHEMA private FROM smartej_rls_helper_owner;
REVOKE ALL ON FUNCTION private.is_active_admin() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION private.is_active_admin() TO authenticated;

CREATE POLICY profiles_read_self
ON public.profiles FOR SELECT TO authenticated
USING (private.is_active_admin() AND user_id = (SELECT auth.uid()));

CREATE POLICY enquiries_deny_all
ON public.enquiries FOR SELECT TO authenticated
USING (false);

DO $checks$
BEGIN
  IF NOT (SELECT rolcanlogin = false AND rolbypassrls = true
          FROM pg_roles WHERE rolname = 'smartej_rls_helper_owner') THEN
    RAISE EXCEPTION 'FAIL: helper owner must be NOLOGIN and BYPASSRLS for this candidate pattern';
  END IF;
  IF has_table_privilege('smartej_rls_helper_owner', 'public.enquiries', 'SELECT') THEN
    RAISE EXCEPTION 'FAIL: helper owner has unintended access to enquiries';
  END IF;
  IF EXISTS (
    SELECT 1 FROM pg_auth_members m
    JOIN pg_roles r ON r.oid = m.member
    WHERE r.rolname = 'smartej_rls_helper_owner'
  ) THEN
    RAISE EXCEPTION 'FAIL: helper owner has role memberships';
  END IF;
END;
$checks$;

SET ROLE authenticated;
SET request.jwt.claim.sub = '00000000-0000-0000-0000-000000000011';
DO $active_user$
DECLARE visible_count integer;
BEGIN
  SELECT count(*) INTO visible_count FROM public.profiles;
  IF visible_count <> 1 THEN
    RAISE EXCEPTION 'FAIL: active identity expected exactly one visible profile, got %', visible_count;
  END IF;
END;
$active_user$;

SET request.jwt.claim.sub = '00000000-0000-0000-0000-000000000022';
DO $inactive_user$
DECLARE visible_count integer;
BEGIN
  SELECT count(*) INTO visible_count FROM public.profiles;
  IF visible_count <> 0 THEN
    RAISE EXCEPTION 'FAIL: inactive identity expected zero visible profiles, got %', visible_count;
  END IF;
END;
$inactive_user$;

RESET ROLE;
\echo 'PASS: isolated RLS helper pattern completed without recursion; helper owner has narrowly granted profile access only.'
