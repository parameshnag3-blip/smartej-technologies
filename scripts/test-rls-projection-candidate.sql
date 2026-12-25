-- SMARTEJ TECHNOLOGIES — RLS authorization-projection candidate test
-- DISPOSABLE PostgreSQL 16 ONLY. Synthetic fixtures. Never run on production.
-- This tests the proposed helper pattern, not the complete application schema.
-- Run in a FRESH disposable PostgreSQL 16 database as a disposable database administrator.
-- The script creates cluster roles and schemas; do not reuse a database containing them.
--   psql -v ON_ERROR_STOP=1 -f scripts/test-rls-projection-candidate.sql

\set ON_ERROR_STOP on

-- Roles are intentionally minimal. authenticated is the policy caller.
CREATE ROLE anon NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
CREATE ROLE smartej_policy_owner NOLOGIN;

CREATE SCHEMA auth;
CREATE SCHEMA private;
GRANT USAGE ON SCHEMA auth TO authenticated, smartej_policy_owner;
GRANT USAGE ON SCHEMA private TO authenticated, smartej_policy_owner;
GRANT USAGE, CREATE ON SCHEMA private TO smartej_policy_owner;

CREATE FUNCTION auth.uid()
RETURNS uuid
LANGUAGE sql
STABLE
SET search_path = ''
AS $$
  SELECT nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;
GRANT EXECUTE ON FUNCTION auth.uid() TO authenticated, smartej_policy_owner;

-- Source-of-truth administrative records. Client roles cannot write them.
CREATE TABLE public.profiles (
  user_id uuid PRIMARY KEY,
  role text NOT NULL CHECK (role IN ('founder_admin','operations_admin','enquiry_agent')),
  active boolean NOT NULL
);
CREATE TABLE public.team_members (
  team_id uuid NOT NULL,
  user_id uuid NOT NULL REFERENCES public.profiles(user_id),
  active boolean NOT NULL,
  PRIMARY KEY (team_id, user_id)
);
CREATE TABLE public.enquiries (
  id integer PRIMARY KEY,
  team_id uuid NOT NULL,
  assigned_to uuid,
  confidential text NOT NULL
);

-- Minimal authorization projection: no enquiry/customer content.
CREATE TABLE private.user_access (
  user_id uuid PRIMARY KEY,
  role text NOT NULL CHECK (role IN ('founder_admin','operations_admin','enquiry_agent')),
  active boolean NOT NULL
);
CREATE TABLE private.team_access (
  team_id uuid NOT NULL,
  user_id uuid NOT NULL,
  PRIMARY KEY (team_id, user_id)
);

REVOKE ALL ON SCHEMA private FROM PUBLIC, anon, authenticated;
GRANT USAGE ON SCHEMA private TO authenticated, smartej_policy_owner;
REVOKE ALL ON private.user_access, private.team_access FROM PUBLIC, anon, authenticated;
GRANT SELECT ON private.user_access, private.team_access TO smartej_policy_owner;

-- Helpers read only the projection, avoiding RLS recursion into profiles/team_members.
CREATE FUNCTION private.current_admin_role()
RETURNS text
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT ua.role FROM private.user_access ua
  WHERE ua.user_id = (SELECT auth.uid()) AND ua.active
$$;
ALTER FUNCTION private.current_admin_role() OWNER TO smartej_policy_owner;

CREATE FUNCTION private.is_active_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM private.user_access ua
    WHERE ua.user_id = (SELECT auth.uid()) AND ua.active
  )
$$;
ALTER FUNCTION private.is_active_admin() OWNER TO smartej_policy_owner;

CREATE FUNCTION private.is_founder_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM private.user_access ua
    WHERE ua.user_id = (SELECT auth.uid())
      AND ua.active AND ua.role = 'founder_admin'
  )
$$;
ALTER FUNCTION private.is_founder_admin() OWNER TO smartej_policy_owner;

CREATE FUNCTION private.is_team_member(target_team uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM private.team_access ta
    WHERE ta.team_id = target_team
      AND ta.user_id = (SELECT auth.uid())
  )
$$;
ALTER FUNCTION private.is_team_member(uuid) OWNER TO smartej_policy_owner;

CREATE FUNCTION private.can_access_enquiry(target_team uuid, target_assignee uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT private.is_founder_admin()
    OR (private.current_admin_role() = 'operations_admin'
        AND private.is_team_member(target_team))
    OR (private.current_admin_role() = 'enquiry_agent'
        AND target_assignee = (SELECT auth.uid())
        AND private.is_team_member(target_team))
$$;
ALTER FUNCTION private.can_access_enquiry(uuid, uuid) OWNER TO smartej_policy_owner;

-- Function ownership is now assigned; remove the temporary deployment privilege.
REVOKE CREATE ON SCHEMA private FROM smartej_policy_owner;

-- EXECUTE is needed by authenticated when policies invoke these functions.
-- This does not authorize PostgREST exposure: private MUST remain unexposed.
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

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.enquiries ENABLE ROW LEVEL SECURITY;
GRANT SELECT ON public.profiles, public.team_members, public.enquiries TO authenticated;

CREATE POLICY profile_scope ON public.profiles
FOR SELECT TO authenticated
USING (
  private.is_active_admin()
  AND (user_id = (SELECT auth.uid()) OR private.is_founder_admin())
);
CREATE POLICY team_member_scope ON public.team_members
FOR SELECT TO authenticated
USING (
  private.is_active_admin()
  AND (user_id = (SELECT auth.uid())
       OR private.is_founder_admin()
       OR private.is_team_member(team_id))
);
CREATE POLICY enquiry_scope ON public.enquiries
FOR SELECT TO authenticated
USING (private.can_access_enquiry(team_id, assigned_to));

-- Synthetic identities and two teams.
INSERT INTO public.profiles VALUES
('00000000-0000-4000-8000-000000000001','founder_admin',true),
('00000000-0000-4000-8000-000000000002','operations_admin',true),
('00000000-0000-4000-8000-000000000003','enquiry_agent',true),
('00000000-0000-4000-8000-000000000004','enquiry_agent',true),
('00000000-0000-4000-8000-000000000005','operations_admin',false);
INSERT INTO public.team_members VALUES
('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000001',true),
('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002',true),
('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000003',true),
('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000004',true),
('10000000-0000-4000-8000-000000000002','00000000-0000-4000-8000-000000000002',true);
INSERT INTO public.enquiries VALUES
(1,'10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000003','team one / agent one'),
(2,'10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000004','team one / agent two'),
(3,'10000000-0000-4000-8000-000000000002','00000000-0000-4000-8000-000000000002','team two / ops');

-- Trusted fixture bootstrap: projection is populated by an administrator.
-- Production must implement and audit a trusted transactional synchronization path.
INSERT INTO private.user_access SELECT user_id, role, active FROM public.profiles;
INSERT INTO private.team_access
SELECT tm.team_id, tm.user_id
FROM public.team_members tm
JOIN public.profiles p ON p.user_id = tm.user_id
WHERE tm.active AND p.active;

DO $assert_owner$
DECLARE
  owner_oid oid := (SELECT oid FROM pg_roles WHERE rolname = 'smartej_policy_owner');
BEGIN
  IF (SELECT rolcanlogin OR rolbypassrls FROM pg_roles WHERE oid = owner_oid) THEN
    RAISE EXCEPTION 'FAIL: helper owner must be NOLOGIN and must not BYPASSRLS';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_auth_members WHERE member = owner_oid OR roleid = owner_oid) THEN
    RAISE EXCEPTION 'FAIL: helper owner must have no role memberships';
  END IF;
  IF has_table_privilege('smartej_policy_owner','public.profiles','SELECT')
     OR has_table_privilege('smartej_policy_owner','public.team_members','SELECT')
     OR has_table_privilege('smartej_policy_owner','public.enquiries','SELECT') THEN
    RAISE EXCEPTION 'FAIL: helper owner must not read source or business tables';
  END IF;
  IF NOT has_table_privilege('smartej_policy_owner','private.user_access','SELECT')
     OR NOT has_table_privilege('smartej_policy_owner','private.team_access','SELECT') THEN
    RAISE EXCEPTION 'FAIL: expected projection SELECT privileges missing';
  END IF;
  IF has_table_privilege('smartej_policy_owner','private.user_access','INSERT')
     OR has_table_privilege('smartej_policy_owner','private.user_access','UPDATE')
     OR has_table_privilege('smartej_policy_owner','private.user_access','DELETE')
     OR has_table_privilege('smartej_policy_owner','private.team_access','INSERT')
     OR has_table_privilege('smartej_policy_owner','private.team_access','UPDATE')
     OR has_table_privilege('smartej_policy_owner','private.team_access','DELETE') THEN
    RAISE EXCEPTION 'FAIL: helper owner has projection write privileges';
  END IF;
  IF has_schema_privilege('smartej_policy_owner','private','CREATE') THEN
    RAISE EXCEPTION 'FAIL: helper owner must not retain CREATE on private schema';
  END IF;
  IF pg_has_role('smartej_policy_owner','authenticated','MEMBER')
     OR pg_has_role('smartej_policy_owner','anon','MEMBER') THEN
    RAISE EXCEPTION 'FAIL: helper owner unexpectedly inherits client roles';
  END IF;
END
$assert_owner$;

-- Exercise policy behavior as the authenticated client role.
BEGIN;
SET LOCAL ROLE authenticated;
DO $test$
DECLARE n integer;
BEGIN
  PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000001',true);
  SELECT count(*) INTO n FROM public.enquiries;
  IF n <> 3 THEN RAISE EXCEPTION 'Founder expected 3 enquiries, got %',n; END IF;

  PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000002',true);
  SELECT count(*) INTO n FROM public.enquiries;
  IF n <> 3 THEN RAISE EXCEPTION 'Ops expected team memberships across both teams (fixture), got %',n; END IF;

  PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000003',true);
  SELECT count(*) INTO n FROM public.enquiries;
  IF n <> 1 THEN RAISE EXCEPTION 'Agent 1 expected only assigned enquiry, got %',n; END IF;

  PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000004',true);
  SELECT count(*) INTO n FROM public.enquiries;
  IF n <> 1 THEN RAISE EXCEPTION 'Agent 2 expected only assigned enquiry, got %',n; END IF;

  PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000005',true);
  SELECT count(*) INTO n FROM public.enquiries;
  IF n <> 0 THEN RAISE EXCEPTION 'Inactive user expected zero enquiries, got %',n; END IF;
END
$test$;
ROLLBACK;

-- Direct clients cannot read the projection or mutate source records.
DO $assert_client_denials$
BEGIN
  IF has_table_privilege('authenticated','private.user_access','SELECT')
     OR has_table_privilege('authenticated','private.team_access','SELECT') THEN
    RAISE EXCEPTION 'FAIL: authenticated can directly read private projection';
  END IF;
  IF has_table_privilege('authenticated','public.profiles','INSERT')
     OR has_table_privilege('authenticated','public.profiles','UPDATE')
     OR has_table_privilege('authenticated','public.team_members','INSERT')
     OR has_table_privilege('authenticated','public.team_members','UPDATE') THEN
    RAISE EXCEPTION 'FAIL: authenticated can mutate source authorization records';
  END IF;
END
$assert_client_denials$;

SELECT 'PASS: projection helper pattern, no-BYPASSRLS owner, and sample RLS boundaries.' AS result;
SELECT 'LIMITATION: candidate fixture only; no source/projection synchronization, full app schema, write RPC, trigger, concurrency, or PostgREST test.' AS limitation;

-- Drop roles/schemas only by recreating the disposable database for each run.
