-- Full-app projection-backed RLS candidate. Disposable PostgreSQL 16 only.
-- Synthetic fixture; never execute against production or shared databases.
\set ON_ERROR_STOP on
CREATE ROLE anon NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
CREATE ROLE smartej_policy_owner NOLOGIN NOINHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
CREATE SCHEMA auth;
CREATE TABLE auth.users(id uuid PRIMARY KEY);
CREATE OR REPLACE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE SET search_path=''
AS $$ SELECT nullif(current_setting('request.jwt.claim.sub',true),'')::uuid $$;
GRANT USAGE ON SCHEMA auth TO authenticated, smartej_policy_owner;
GRANT EXECUTE ON FUNCTION auth.uid() TO authenticated, smartej_policy_owner;

\i supabase/poc_schema_design.sql

-- Seed the source-of-truth fixture as disposable administrator.
INSERT INTO auth.users(id) VALUES
('00000000-0000-4000-8000-000000000001'),
('00000000-0000-4000-8000-000000000002'),
('00000000-0000-4000-8000-000000000003'),
('00000000-0000-4000-8000-000000000004'),
('00000000-0000-4000-8000-000000000005'),
('00000000-0000-4000-8000-000000000006');
INSERT INTO public.teams(id,name) VALUES
('10000000-0000-4000-8000-000000000001','Synthetic Team A'),
('10000000-0000-4000-8000-000000000002','Synthetic Team B');
INSERT INTO public.profiles(user_id,display_name,role,active) VALUES
('00000000-0000-4000-8000-000000000001','Founder','founder_admin',true),
('00000000-0000-4000-8000-000000000002','Operations','operations_admin',true),
('00000000-0000-4000-8000-000000000003','Agent A','enquiry_agent',true),
('00000000-0000-4000-8000-000000000004','Auditor','auditor',true),
('00000000-0000-4000-8000-000000000005','Analyst','read_only_analyst',true),
('00000000-0000-4000-8000-000000000006','Inactive','operations_admin',false);
INSERT INTO public.team_members(team_id,user_id,active) VALUES
('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000001',true),
('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002',true),
('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000003',true);
INSERT INTO public.enquiries(team_id,assigned_to,category,subject,message,status)
VALUES
('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000003','general','Team A assigned','Synthetic confidential body','new'),
('10000000-0000-4000-8000-000000000002',NULL,'general','Team B unassigned','Synthetic confidential body','new');
INSERT INTO public.enquiry_notes(enquiry_id,author_user_id,note)
SELECT id,'00000000-0000-4000-8000-000000000001','Synthetic internal note'
FROM public.enquiries WHERE subject='Team A assigned';

-- Minimal, private authorization projections. Clients get no direct access.
CREATE TABLE private.user_access(
  user_id uuid PRIMARY KEY,
  role public.admin_role NOT NULL,
  active boolean NOT NULL
);
CREATE TABLE private.team_access(
  team_id uuid NOT NULL,
  user_id uuid NOT NULL,
  PRIMARY KEY(team_id,user_id)
);
INSERT INTO private.user_access(user_id,role,active)
SELECT user_id,role,active FROM public.profiles;
INSERT INTO private.team_access(team_id,user_id)
SELECT team_id,user_id FROM public.team_members WHERE active=true;
REVOKE ALL ON private.user_access,private.team_access FROM PUBLIC,anon,authenticated;
GRANT SELECT ON private.user_access,private.team_access TO smartej_policy_owner;
GRANT USAGE ON SCHEMA private TO smartej_policy_owner;

-- Replace recursion-prone source-table lookups with projection-only lookups.
CREATE OR REPLACE FUNCTION private.current_admin_role()
RETURNS public.admin_role LANGUAGE sql STABLE SECURITY DEFINER SET search_path=''
AS $$ SELECT ua.role FROM private.user_access ua
      WHERE ua.user_id=(SELECT auth.uid()) AND ua.active=true $$;
CREATE OR REPLACE FUNCTION private.is_active_admin()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path=''
AS $$ SELECT EXISTS(SELECT 1 FROM private.user_access ua
      WHERE ua.user_id=(SELECT auth.uid()) AND ua.active=true) $$;
CREATE OR REPLACE FUNCTION private.is_founder_admin()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path=''
AS $$ SELECT EXISTS(SELECT 1 FROM private.user_access ua
      WHERE ua.user_id=(SELECT auth.uid()) AND ua.active=true
      AND ua.role='founder_admin') $$;
CREATE OR REPLACE FUNCTION private.is_team_member(target_team uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path=''
AS $$ SELECT EXISTS(SELECT 1 FROM private.team_access ta
      JOIN private.user_access ua ON ua.user_id=ta.user_id
      WHERE ta.team_id=target_team AND ta.user_id=(SELECT auth.uid())
      AND ua.active=true) $$;
CREATE OR REPLACE FUNCTION private.can_access_enquiry(target_team uuid,target_assignee uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path=''
AS $$ SELECT private.is_founder_admin()
      OR (private.current_admin_role()='operations_admin'
          AND private.is_team_member(target_team))
      OR (private.current_admin_role()='enquiry_agent'
          AND target_assignee=(SELECT auth.uid())
          AND private.is_team_member(target_team)) $$;

-- Transfer ownership only to the restricted NOLOGIN/NOBYPASSRLS principal.
-- CREATE is temporary for ALTER OWNER and is revoked immediately afterwards.
GRANT CREATE ON SCHEMA private TO smartej_policy_owner;
ALTER FUNCTION private.current_admin_role() OWNER TO smartej_policy_owner;
ALTER FUNCTION private.is_active_admin() OWNER TO smartej_policy_owner;
ALTER FUNCTION private.is_founder_admin() OWNER TO smartej_policy_owner;
ALTER FUNCTION private.is_team_member(uuid) OWNER TO smartej_policy_owner;
ALTER FUNCTION private.can_access_enquiry(uuid,uuid) OWNER TO smartej_policy_owner;
REVOKE CREATE ON SCHEMA private FROM smartej_policy_owner;
GRANT EXECUTE ON FUNCTION private.current_admin_role() TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_active_admin() TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_founder_admin() TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_team_member(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION private.can_access_enquiry(uuid,uuid) TO authenticated;

-- Owner/ACL boundary assertions; fail closed.
DO $$
DECLARE fn record;
BEGIN
 IF (SELECT rolcanlogin OR rolsuper OR rolbypassrls FROM pg_roles
     WHERE rolname='smartej_policy_owner') OR
    (SELECT rolinherit FROM pg_roles WHERE rolname='smartej_policy_owner') THEN
   RAISE EXCEPTION 'FAIL: helper owner role flags are unsafe';
 END IF;
 IF EXISTS(SELECT 1 FROM pg_auth_members m
           WHERE m.member=(SELECT oid FROM pg_roles WHERE rolname='smartej_policy_owner')) THEN
   RAISE EXCEPTION 'FAIL: helper owner has role memberships';
 END IF;
 IF has_schema_privilege('smartej_policy_owner','private','CREATE') THEN
   RAISE EXCEPTION 'FAIL: helper owner retained CREATE on private schema';
 END IF;
 IF has_table_privilege('smartej_policy_owner','public.profiles','SELECT')
    OR has_table_privilege('smartej_policy_owner','public.team_members','SELECT')
    OR has_table_privilege('smartej_policy_owner','public.enquiries','SELECT')
    OR has_table_privilege('smartej_policy_owner','private.user_access','INSERT')
    OR has_table_privilege('smartej_policy_owner','private.user_access','UPDATE')
    OR has_table_privilege('smartej_policy_owner','private.user_access','DELETE') THEN
   RAISE EXCEPTION 'FAIL: helper owner has source/business reads or projection writes';
 END IF;
 IF EXISTS(SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
           JOIN pg_roles r ON r.oid=p.proowner
           WHERE n.nspname='private' AND p.prosecdef
           AND (r.rolsuper OR r.rolbypassrls OR r.rolname<>'smartej_policy_owner')) THEN
   RAISE EXCEPTION 'FAIL: unsafe SECURITY DEFINER owner remains in private schema';
 END IF;
 IF has_table_privilege('authenticated','private.user_access','SELECT')
    OR has_table_privilege('authenticated','private.team_access','SELECT') THEN
   RAISE EXCEPTION 'FAIL: authenticated can read authorization projections';
 END IF;
END $$;

-- Role matrix, including cross-team, unassigned, notes, and restricted roles.
BEGIN;
SET LOCAL ROLE authenticated;
DO $$
DECLARE n integer;
BEGIN
 PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000001',true);
 SELECT count(*) INTO n FROM public.enquiries;
 IF n<>2 THEN RAISE EXCEPTION 'Founder expected 2 enquiries, got %',n; END IF;
 SELECT count(*) INTO n FROM public.teams;
 IF n<>2 THEN RAISE EXCEPTION 'Founder expected 2 teams, got %',n; END IF;
 SELECT count(*) INTO n FROM public.profiles;
 IF n<>6 THEN RAISE EXCEPTION 'Founder expected 6 profiles, got %',n; END IF;
 SELECT count(*) INTO n FROM public.team_members;
 IF n<>3 THEN RAISE EXCEPTION 'Founder expected 3 memberships, got %',n; END IF;
 SELECT count(*) INTO n FROM public.audit_events;
 IF n<>0 THEN RAISE EXCEPTION 'Founder fixture expected 0 audit rows, got %',n; END IF;

 PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000002',true);
 SELECT count(*) INTO n FROM public.enquiries;
 IF n<>1 THEN RAISE EXCEPTION 'Operations expected only Team A enquiry, got %',n; END IF;
 SELECT count(*) INTO n FROM public.teams;
 IF n<>1 THEN RAISE EXCEPTION 'Operations expected only Team A, got % teams',n; END IF;
 SELECT count(*) INTO n FROM public.profiles;
 IF n<>1 THEN RAISE EXCEPTION 'Operations expected only own profile, got %',n; END IF;
 SELECT count(*) INTO n FROM public.team_members;
 IF n<>3 THEN RAISE EXCEPTION 'Operations expected Team A memberships, got %',n; END IF;

 PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000003',true);
 SELECT count(*) INTO n FROM public.enquiries;
 IF n<>1 THEN RAISE EXCEPTION 'Assigned agent expected own assigned enquiry, got %',n; END IF;
 SELECT count(*) INTO n FROM public.teams;
 IF n<>1 THEN RAISE EXCEPTION 'Assigned agent expected Team A only, got % teams',n; END IF;
 SELECT count(*) INTO n FROM public.profiles;
 IF n<>1 THEN RAISE EXCEPTION 'Assigned agent expected own profile, got %',n; END IF;
 SELECT count(*) INTO n FROM public.team_members;
 IF n<>3 THEN RAISE EXCEPTION 'Assigned agent expected Team A memberships, got %',n; END IF;
 SELECT count(*) INTO n FROM public.enquiry_notes;
 IF n<>1 THEN RAISE EXCEPTION 'Assigned agent expected scoped note, got %',n; END IF;

 PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000004',true);
 SELECT count(*) INTO n FROM public.enquiries;
 IF n<>0 THEN RAISE EXCEPTION 'Auditor raw enquiry access must be denied'; END IF;
 SELECT count(*) INTO n FROM public.enquiry_notes;
 IF n<>0 THEN RAISE EXCEPTION 'Auditor note access must be denied'; END IF;
 SELECT count(*) INTO n FROM public.audit_events;
 IF n<>0 THEN RAISE EXCEPTION 'Auditor audit access must be denied'; END IF;

 PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000005',true);
 SELECT count(*) INTO n FROM public.enquiries;
 IF n<>0 THEN RAISE EXCEPTION 'Analyst raw enquiry access must be denied'; END IF;

 PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000006',true);
 SELECT count(*) INTO n FROM public.enquiries;
 IF n<>0 THEN RAISE EXCEPTION 'Inactive user must see zero enquiries'; END IF;
END $$;
ROLLBACK;

-- Anonymous and client write-boundary checks. These assert effective ACLs
-- without attempting unauthorized statements that would abort the fixture.
DO $acl$
DECLARE t text;
BEGIN
 FOREACH t IN ARRAY ARRAY[
   'public.teams','public.profiles','public.team_members',
   'public.enquiries','public.enquiry_notes','public.audit_events'
 ] LOOP
   IF has_table_privilege('anon',t,'SELECT')
      OR has_table_privilege('anon',t,'INSERT')
      OR has_table_privilege('anon',t,'UPDATE')
      OR has_table_privilege('anon',t,'DELETE') THEN
     RAISE EXCEPTION 'FAIL: anon has unexpected table privilege on %',t;
   END IF;
   IF has_table_privilege('authenticated',t,'INSERT')
      OR has_table_privilege('authenticated',t,'UPDATE')
      OR has_table_privilege('authenticated',t,'DELETE') THEN
     RAISE EXCEPTION 'FAIL: authenticated has unexpected write privilege on %',t;
   END IF;
 END LOOP;
 IF has_schema_privilege('anon','private','USAGE')
    OR has_schema_privilege('anon','private','CREATE') THEN
   RAISE EXCEPTION 'FAIL: anon has private schema access';
 END IF;
 IF has_function_privilege('anon','private.current_admin_role()','EXECUTE')
    OR has_function_privilege('anon','private.is_active_admin()','EXECUTE')
    OR has_function_privilege('anon','private.is_founder_admin()','EXECUTE')
    OR has_function_privilege('anon','private.is_team_member(uuid)','EXECUTE')
    OR has_function_privilege('anon','private.can_access_enquiry(uuid,uuid)','EXECUTE') THEN
   RAISE EXCEPTION 'FAIL: anon can execute private policy helpers';
 END IF;
 IF has_table_privilege('authenticated','private.user_access','SELECT')
    OR has_table_privilege('authenticated','private.team_access','SELECT')
    OR has_table_privilege('authenticated','private.user_access','INSERT')
    OR has_table_privilege('authenticated','private.team_access','INSERT') THEN
   RAISE EXCEPTION 'FAIL: authenticated has direct projection privileges';
 END IF;
END $acl$;

SELECT 'PASS: projection-backed full-app owner gate and role matrix plus anon/write ACL checks.' AS result;
SELECT 'LIMITATION: synthetic read-only authorization candidate; no trusted projection sync, concurrent-session, write RPC, PostgREST, or production assurance.' AS limitation;
