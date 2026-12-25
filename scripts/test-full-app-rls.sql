-- Full application SQL/RLS smoke test. Disposable PostgreSQL 16 ONLY.
-- Synthetic fixtures. Never execute against production or a shared database.
\set ON_ERROR_STOP on

CREATE ROLE anon NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
CREATE SCHEMA auth;
CREATE TABLE auth.users (id uuid PRIMARY KEY);
CREATE OR REPLACE FUNCTION auth.uid()
RETURNS uuid LANGUAGE sql STABLE SET search_path = ''
AS $$ SELECT nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
GRANT USAGE ON SCHEMA auth TO authenticated;
GRANT EXECUTE ON FUNCTION auth.uid() TO authenticated;

\i supabase/poc_schema_design.sql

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
('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000003','general','Synthetic enquiry','Synthetic confidential body','new');

-- Install synthetic authorization projections from the source fixture, then
-- replace the source-table helpers with the projection-backed candidate.
-- This validates the integrated RLS owner boundary in this disposable test;
-- it does not implement production synchronization or provisioning.
CREATE TABLE private.user_access (
  user_id uuid PRIMARY KEY,
  role public.admin_role NOT NULL,
  active boolean NOT NULL
);
CREATE TABLE private.team_access (
  team_id uuid NOT NULL,
  user_id uuid NOT NULL,
  PRIMARY KEY (team_id,user_id)
);
INSERT INTO private.user_access(user_id,role,active)
SELECT user_id,role,active FROM public.profiles;
INSERT INTO private.team_access(team_id,user_id)
SELECT team_id,user_id FROM public.team_members WHERE active=true;
\i supabase/projection_backed_policy_helpers_draft.sql


DO $checks$
DECLARE r record;
BEGIN
  FOR r IN SELECT c.relname FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
           WHERE n.nspname='public' AND c.relname IN
           ('teams','profiles','team_members','enquiries','enquiry_notes','audit_events')
  LOOP
    IF NOT (SELECT relrowsecurity FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
            WHERE n.nspname='public' AND c.relname=r.relname) THEN
      RAISE EXCEPTION 'RLS is not enabled on public.%',r.relname;
    END IF;
  END LOOP;
  IF EXISTS (
    SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
    JOIN pg_roles owner_role ON owner_role.oid=p.proowner
    WHERE n.nspname='private' AND p.prosecdef
      AND (owner_role.rolsuper OR owner_role.rolbypassrls)
  ) THEN
    RAISE NOTICE 'BLOCKER: one or more SECURITY DEFINER helpers have a superuser/BYPASSRLS owner. Role-matrix results below are diagnostic only, not security approval.';
  ELSE
    RAISE NOTICE 'PASS: SECURITY DEFINER helper owners are non-superuser and do not have BYPASSRLS.';
  END IF;
END
$checks$;

BEGIN;
SET LOCAL ROLE authenticated;
DO $matrix$
DECLARE n integer;
BEGIN
  PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000001',true);
  SELECT count(*) INTO n FROM public.enquiries;
  IF n <> 1 THEN RAISE EXCEPTION 'Founder expected 1 enquiry, got %',n; END IF;

  PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000002',true);
  SELECT count(*) INTO n FROM public.enquiries;
  IF n <> 1 THEN RAISE EXCEPTION 'Operations admin expected 1 team enquiry, got %',n; END IF;

  PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000003',true);
  SELECT count(*) INTO n FROM public.enquiries;
  IF n <> 1 THEN RAISE EXCEPTION 'Assigned agent expected 1 enquiry, got %',n; END IF;

  PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000004',true);
  SELECT count(*) INTO n FROM public.enquiries;
  IF n <> 0 THEN RAISE EXCEPTION 'Auditor raw enquiry access must be denied, got %',n; END IF;

  PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000005',true);
  SELECT count(*) INTO n FROM public.enquiries;
  IF n <> 0 THEN RAISE EXCEPTION 'Analyst raw enquiry access must be denied, got %',n; END IF;

  PERFORM set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000006',true);
  SELECT count(*) INTO n FROM public.enquiries;
  IF n <> 0 THEN RAISE EXCEPTION 'Inactive user expected zero enquiries, got %',n; END IF;
END
$matrix$;
ROLLBACK;

DO $owner_gate$
BEGIN
  IF EXISTS (
    SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
    JOIN pg_roles owner_role ON owner_role.oid=p.proowner
    WHERE n.nspname='private' AND p.prosecdef
      AND (owner_role.rolsuper OR owner_role.rolbypassrls)
  ) THEN
    RAISE EXCEPTION 'BLOCKED: role matrix completed diagnostically, but SECURITY DEFINER owner gate failed. Fix ownership and RLS-safe helper design before treating results as security evidence.';
  END IF;
END
$owner_gate$;

SELECT 'PASS: full application SQL loaded; RLS, owner and role matrix assertions completed.' AS result;
