-- Disposable PostgreSQL integration test for projection-backed policy helpers.
-- Synthetic data only. Run only in a fresh throwaway PostgreSQL database.
\set ON_ERROR_STOP on
CREATE ROLE authenticated NOLOGIN;
CREATE ROLE anon NOLOGIN;
CREATE TYPE public.admin_role AS ENUM
  ('founder_admin','operations_admin','enquiry_agent','read_only_analyst','auditor');
CREATE SCHEMA auth;
CREATE SCHEMA private;
CREATE FUNCTION auth.uid() RETURNS uuid
LANGUAGE sql STABLE SET search_path = ''
AS $$
  SELECT nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;

CREATE TABLE private.user_access (
  user_id uuid PRIMARY KEY,
  role public.admin_role NOT NULL,
  active boolean NOT NULL
);
CREATE TABLE private.team_access (
  team_id uuid NOT NULL,
  user_id uuid NOT NULL,
  PRIMARY KEY(team_id,user_id)
);

\i supabase/projection_backed_policy_helpers_draft.sql
GRANT USAGE ON SCHEMA auth TO authenticated, smartej_policy_owner;
GRANT EXECUTE ON FUNCTION auth.uid() TO authenticated, smartej_policy_owner;

INSERT INTO private.user_access VALUES
 ('00000000-0000-4000-8000-000000000001','founder_admin',true),
 ('00000000-0000-4000-8000-000000000002','operations_admin',true),
 ('00000000-0000-4000-8000-000000000003','enquiry_agent',true),
 ('00000000-0000-4000-8000-000000000004','enquiry_agent',false);
INSERT INTO private.team_access VALUES
 ('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002'),
 ('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000003'),
 ('10000000-0000-4000-8000-000000000002','00000000-0000-4000-8000-000000000003'),
 ('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000004');

-- Client roles cannot directly read the projections or execute helpers as anon.
DO $$
BEGIN
  IF has_table_privilege('authenticated','private.user_access','SELECT')
     OR has_table_privilege('authenticated','private.team_access','SELECT') THEN
    RAISE EXCEPTION 'FAIL: authenticated can read projection tables directly';
  END IF;
  IF has_function_privilege('anon','private.is_active_admin()','EXECUTE') THEN
    RAISE EXCEPTION 'FAIL: anon can execute policy helper';
  END IF;
  IF (SELECT proowner FROM pg_proc WHERE oid='private.current_admin_role()'::regprocedure)
       <> (SELECT oid FROM pg_roles WHERE rolname='smartej_policy_owner') THEN
    RAISE EXCEPTION 'FAIL: helper owner is not dedicated policy role';
  END IF;
END
$$;

SET ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000001',false);
DO $$
BEGIN
  IF private.current_admin_role() <> 'founder_admin'::public.admin_role
     OR NOT private.is_active_admin()
     OR NOT private.is_founder_admin()
     OR NOT private.is_team_member('10000000-0000-4000-8000-000000000001')
     OR NOT private.can_access_enquiry('10000000-0000-4000-8000-000000000099',NULL) THEN
    RAISE EXCEPTION 'FAIL: founder helper results incorrect';
  END IF;
END
$$;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000002',false);
DO $$
BEGIN
  IF private.current_admin_role() <> 'operations_admin'::public.admin_role
     OR NOT private.is_team_member('10000000-0000-4000-8000-000000000001')
     OR private.is_team_member('10000000-0000-4000-8000-000000000002')
     OR NOT private.can_access_enquiry('10000000-0000-4000-8000-000000000001',NULL)
     OR private.can_access_enquiry('10000000-0000-4000-8000-000000000002',NULL) THEN
    RAISE EXCEPTION 'FAIL: operations team-scope helper results incorrect';
  END IF;
END
$$;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000003',false);
DO $$
BEGIN
  IF private.current_admin_role() <> 'enquiry_agent'::public.admin_role
     OR NOT private.can_access_enquiry('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000003')
     OR private.can_access_enquiry('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002')
     OR private.can_access_enquiry('10000000-0000-4000-8000-000000000002','00000000-0000-4000-8000-000000000003') THEN
    RAISE EXCEPTION 'FAIL: agent assignment/team-scope helper results incorrect';
  END IF;
END
$$;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000004',false);
DO $$
BEGIN
  IF private.is_active_admin()
     OR private.current_admin_role() IS NOT NULL
     OR private.is_team_member('10000000-0000-4000-8000-000000000001')
     OR private.can_access_enquiry('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000004') THEN
    RAISE EXCEPTION 'FAIL: inactive user was not denied';
  END IF;
END
$$;
RESET ROLE;
SELECT 'PASS: projection-backed policy helpers, owner boundary, direct projection denial, team scope and inactive-user checks.' AS result;
SELECT 'LIMITATION: disposable PostgreSQL only; no full application policies, Supabase Auth/PostgREST configuration, provider grants, concurrent-session testing, or production assurance.' AS limitation;
