-- SMARTEJ TECHNOLOGIES — transactional projection sync candidate
-- DISPOSABLE PostgreSQL 16 ONLY. Synthetic fixture. Never run in production.
-- Run as disposable database administrator in a FRESH database:
-- psql -v ON_ERROR_STOP=1 -f scripts/test-rls-projection-sync-candidate.sql

\set ON_ERROR_STOP on
CREATE ROLE authenticated NOLOGIN;
CREATE ROLE anon NOLOGIN;
CREATE ROLE smartej_policy_owner NOLOGIN NOSUPERUSER NOBYPASSRLS;
CREATE ROLE smartej_backend_writer NOLOGIN NOSUPERUSER NOBYPASSRLS;

CREATE SCHEMA auth;
CREATE SCHEMA private;
GRANT USAGE ON SCHEMA auth TO authenticated, smartej_policy_owner, smartej_backend_writer;
GRANT USAGE ON SCHEMA private TO authenticated, smartej_policy_owner, smartej_backend_writer;

CREATE FUNCTION auth.uid() RETURNS uuid
LANGUAGE sql STABLE SET search_path = ''
AS $$ SELECT nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
GRANT EXECUTE ON FUNCTION auth.uid() TO authenticated, smartej_policy_owner;

CREATE TABLE public.profiles (
  user_id uuid PRIMARY KEY,
  role text NOT NULL CHECK (role IN ('founder_admin','operations_admin','enquiry_agent')),
  active boolean NOT NULL
);
CREATE TABLE public.team_members (
  team_id uuid NOT NULL,
  user_id uuid NOT NULL REFERENCES public.profiles(user_id) ON DELETE RESTRICT,
  active boolean NOT NULL,
  PRIMARY KEY(team_id,user_id)
);
CREATE TABLE private.user_access (
  user_id uuid PRIMARY KEY,
  role text NOT NULL CHECK (role IN ('founder_admin','operations_admin','enquiry_agent')),
  active boolean NOT NULL
);
CREATE TABLE private.team_access (
  team_id uuid NOT NULL,
  user_id uuid NOT NULL,
  PRIMARY KEY(team_id,user_id)
);

REVOKE ALL ON SCHEMA private FROM PUBLIC, anon, authenticated;
GRANT USAGE ON SCHEMA private TO authenticated, smartej_policy_owner, smartej_backend_writer;
REVOKE ALL ON private.user_access, private.team_access FROM PUBLIC, anon, authenticated, smartej_policy_owner;
GRANT SELECT ON private.user_access, private.team_access TO smartej_policy_owner;
GRANT INSERT, UPDATE, DELETE ON private.user_access, private.team_access TO smartej_backend_writer;
-- PostgreSQL requires SELECT on columns read by conflict/DELETE predicates.
-- Expose only the key columns needed for synchronization, never role/active facts.
GRANT SELECT (user_id) ON private.user_access TO smartej_backend_writer;
GRANT SELECT (team_id, user_id) ON private.team_access TO smartej_backend_writer;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.profiles, public.team_members TO smartej_backend_writer;
REVOKE ALL ON public.profiles, public.team_members FROM PUBLIC, anon, authenticated;
GRANT SELECT ON public.profiles, public.team_members TO authenticated;

-- Ordinary invoker triggers: no SECURITY DEFINER elevation.
-- The trusted backend transaction must hold the exact source + projection DML grants.
CREATE FUNCTION private.sync_profile_access()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = ''
AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    DELETE FROM private.team_access WHERE user_id = OLD.user_id;
    DELETE FROM private.user_access WHERE user_id = OLD.user_id;
    RETURN OLD;
  END IF;
  -- If the source primary key changes, move both projection keys atomically.
  IF TG_OP = 'UPDATE' AND NEW.user_id IS DISTINCT FROM OLD.user_id THEN
    DELETE FROM private.team_access WHERE user_id = OLD.user_id;
    DELETE FROM private.user_access WHERE user_id = OLD.user_id;
    -- The old key was deleted above; a plain INSERT avoids requiring
    -- the writer to SELECT protected role/active projection columns.
    INSERT INTO private.user_access(user_id, role, active)
    VALUES (NEW.user_id, NEW.role, NEW.active);
    RETURN NEW;
  END IF;
  UPDATE private.user_access
     SET role = NEW.role, active = NEW.active
   WHERE user_id = NEW.user_id;
  IF NOT FOUND THEN
    INSERT INTO private.user_access(user_id, role, active)
    VALUES (NEW.user_id, NEW.role, NEW.active);
  END IF;
  RETURN NEW;
END;
$$;

CREATE FUNCTION private.sync_team_access()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = ''
AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    DELETE FROM private.team_access
      WHERE team_id = OLD.team_id AND user_id = OLD.user_id;
    RETURN OLD;
  END IF;
  IF TG_OP = 'UPDATE' THEN
    DELETE FROM private.team_access
      WHERE team_id = OLD.team_id AND user_id = OLD.user_id;
  END IF;
  IF NEW.active THEN
    INSERT INTO private.team_access(team_id, user_id)
    VALUES (NEW.team_id, NEW.user_id)
    ON CONFLICT (team_id, user_id) DO NOTHING;
  END IF;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION private.sync_profile_access() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION private.sync_team_access() FROM PUBLIC, anon, authenticated;
CREATE TRIGGER profiles_projection_sync
AFTER INSERT OR UPDATE OR DELETE ON public.profiles
FOR EACH ROW EXECUTE FUNCTION private.sync_profile_access();
CREATE TRIGGER team_members_projection_sync
AFTER INSERT OR UPDATE OR DELETE ON public.team_members
FOR EACH ROW EXECUTE FUNCTION private.sync_team_access();

-- Read-only helper owner: verify strict role and table privilege boundary.
DO $$
BEGIN
  IF (SELECT rolcanlogin OR rolsuper OR rolbypassrls FROM pg_roles WHERE rolname='smartej_policy_owner') THEN
    RAISE EXCEPTION 'FAIL: policy owner must be NOLOGIN, NOSUPERUSER, NOBYPASSRLS';
  END IF;
  IF (SELECT rolcanlogin OR rolsuper OR rolbypassrls FROM pg_roles WHERE rolname='smartej_backend_writer') THEN
    RAISE EXCEPTION 'FAIL: backend writer fixture role must be NOLOGIN, NOSUPERUSER, NOBYPASSRLS';
  END IF;
  IF has_table_privilege('smartej_policy_owner','private.user_access','INSERT')
     OR has_table_privilege('smartej_policy_owner','private.user_access','UPDATE')
     OR has_table_privilege('smartej_policy_owner','private.user_access','DELETE')
     OR has_table_privilege('smartej_policy_owner','private.team_access','INSERT')
     OR has_table_privilege('smartej_policy_owner','private.team_access','UPDATE')
     OR has_table_privilege('smartej_policy_owner','private.team_access','DELETE') THEN
    RAISE EXCEPTION 'FAIL: helper owner has projection write privileges';
  END IF;
  IF has_column_privilege('smartej_backend_writer','private.user_access','role','SELECT')
     OR has_column_privilege('smartej_backend_writer','private.user_access','active','SELECT') THEN
    RAISE EXCEPTION 'FAIL: writer can read profile authorization facts';
  END IF;
  IF has_column_privilege('smartej_backend_writer','private.team_access','team_id','SELECT') = false
     OR has_column_privilege('smartej_backend_writer','private.team_access','user_id','SELECT') = false THEN
    RAISE EXCEPTION 'FAIL: writer lacks only the key-column reads needed for sync';
  END IF;
  IF pg_has_role('smartej_policy_owner','smartej_backend_writer','MEMBER')
     OR pg_has_role('smartej_backend_writer','smartej_policy_owner','MEMBER') THEN
    RAISE EXCEPTION 'FAIL: helper owner and writer must be separate principals';
  END IF;
  IF has_table_privilege('authenticated','private.user_access','SELECT')
     OR has_table_privilege('authenticated','private.team_access','SELECT')
     OR has_table_privilege('anon','private.user_access','SELECT') THEN
    RAISE EXCEPTION 'FAIL: client role can read private projection';
  END IF;
END $$;

-- All subsequent source writes run as the restricted trusted-writer fixture role.
SET ROLE smartej_backend_writer;
INSERT INTO public.profiles VALUES
('00000000-0000-4000-8000-000000000001','founder_admin',true),
('00000000-0000-4000-8000-000000000002','enquiry_agent',true),
('00000000-0000-4000-8000-000000000003','enquiry_agent',true);
INSERT INTO public.team_members VALUES
('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000001',true),
('10000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002',true);
RESET ROLE;

DO $$
BEGIN
  IF (SELECT count(*) FROM private.user_access) <> 3 THEN RAISE EXCEPTION 'FAIL: profile INSERT did not sync'; END IF;
  IF (SELECT count(*) FROM private.team_access) <> 2 THEN RAISE EXCEPTION 'FAIL: membership INSERT did not sync'; END IF;
END $$;

-- Role and active-state changes update the projection transactionally.
SET ROLE smartej_backend_writer;
UPDATE public.profiles SET role='operations_admin' WHERE user_id='00000000-0000-4000-8000-000000000002';
UPDATE public.profiles SET active=false WHERE user_id='00000000-0000-4000-8000-000000000002';
RESET ROLE;
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM private.user_access WHERE user_id='00000000-0000-4000-8000-000000000002' AND role='operations_admin' AND active=false) THEN
    RAISE EXCEPTION 'FAIL: profile role/active update did not sync';
  END IF;
  -- A stale team membership is harmless when user_access.active is false.
  IF NOT EXISTS (SELECT 1 FROM private.team_access WHERE user_id='00000000-0000-4000-8000-000000000002') THEN
    RAISE EXCEPTION 'FAIL: expected membership projection retained for inactive-user fail-closed check';
  END IF;
END $$;

-- Team reassignment, activation and deactivation.
SET ROLE smartej_backend_writer;
UPDATE public.team_members SET team_id='10000000-0000-4000-8000-000000000002'
 WHERE team_id='10000000-0000-4000-8000-000000000001'
   AND user_id='00000000-0000-4000-8000-000000000002';
UPDATE public.team_members SET active=false
 WHERE team_id='10000000-0000-4000-8000-000000000002'
   AND user_id='00000000-0000-4000-8000-000000000002';
UPDATE public.team_members SET active=true
 WHERE team_id='10000000-0000-4000-8000-000000000002'
   AND user_id='00000000-0000-4000-8000-000000000002';
DELETE FROM public.team_members
 WHERE team_id='10000000-0000-4000-8000-000000000002'
   AND user_id='00000000-0000-4000-8000-000000000002';
RESET ROLE;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM private.team_access WHERE user_id='00000000-0000-4000-8000-000000000002') THEN
    RAISE EXCEPTION 'FAIL: team membership DELETE/deactivation did not clear projection';
  END IF;
END $$;

-- Rollback proof: source and projection must both revert after a later failure.
DO $$
DECLARE source_role text; projected_role text;
BEGIN
  SELECT role INTO source_role FROM public.profiles WHERE user_id='00000000-0000-4000-8000-000000000001';
  SELECT role INTO projected_role FROM private.user_access WHERE user_id='00000000-0000-4000-8000-000000000001';
  BEGIN
    SET LOCAL ROLE smartej_backend_writer;
    UPDATE public.profiles SET role='operations_admin' WHERE user_id='00000000-0000-4000-8000-000000000001';
    RAISE EXCEPTION 'intentional rollback probe';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'intentional rollback probe' THEN RAISE; END IF;
  END;
  IF (SELECT role FROM public.profiles WHERE user_id='00000000-0000-4000-8000-000000000001') <> source_role
     OR (SELECT role FROM private.user_access WHERE user_id='00000000-0000-4000-8000-000000000001') <> projected_role THEN
    RAISE EXCEPTION 'FAIL: rollback did not restore source and projection atomically';
  END IF;
END $$;

-- Primary-key update without memberships must not leave a stale projection key.
SET ROLE smartej_backend_writer;
UPDATE public.profiles
   SET user_id='00000000-0000-4000-8000-000000000004'
 WHERE user_id='00000000-0000-4000-8000-000000000003';
RESET ROLE;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM private.user_access WHERE user_id='00000000-0000-4000-8000-000000000003')
     OR NOT EXISTS (SELECT 1 FROM private.user_access WHERE user_id='00000000-0000-4000-8000-000000000004') THEN
    RAISE EXCEPTION 'FAIL: profile primary-key update left a stale/missing projection key';
  END IF;
END $$;

-- Membership user_id mutation must move the projection key atomically.
SET ROLE smartej_backend_writer;
INSERT INTO public.team_members(team_id,user_id,active)
VALUES ('10000000-0000-4000-8000-000000000003','00000000-0000-4000-8000-000000000004',true);
UPDATE public.team_members
   SET user_id='00000000-0000-4000-8000-000000000001'
 WHERE team_id='10000000-0000-4000-8000-000000000003'
   AND user_id='00000000-0000-4000-8000-000000000004';
RESET ROLE;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM private.team_access
             WHERE team_id='10000000-0000-4000-8000-000000000003'
               AND user_id='00000000-0000-4000-8000-000000000004')
     OR NOT EXISTS (SELECT 1 FROM private.team_access
                    WHERE team_id='10000000-0000-4000-8000-000000000003'
                      AND user_id='00000000-0000-4000-8000-000000000001') THEN
    RAISE EXCEPTION 'FAIL: membership user_id mutation left stale/missing projection key';
  END IF;
END $$;

-- Profile deletion removes both authorization projection rows in the same transaction.
SET ROLE smartej_backend_writer;
DELETE FROM public.profiles WHERE user_id='00000000-0000-4000-8000-000000000002';
RESET ROLE;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM private.user_access WHERE user_id='00000000-0000-4000-8000-000000000002')
     OR EXISTS (SELECT 1 FROM private.team_access WHERE user_id='00000000-0000-4000-8000-000000000002') THEN
    RAISE EXCEPTION 'FAIL: profile DELETE left stale projection rows';
  END IF;
END $$;

-- Reconciliation gate: projections must match their authoritative source rows.
DO $$
BEGIN
  IF EXISTS (
    (SELECT user_id, role, active FROM public.profiles
     EXCEPT
     SELECT user_id, role, active FROM private.user_access)
    UNION ALL
    (SELECT user_id, role, active FROM private.user_access
     EXCEPT
     SELECT user_id, role, active FROM public.profiles)
  ) THEN
    RAISE EXCEPTION 'FAIL: user authorization projection is out of sync';
  END IF;

  IF EXISTS (
    (SELECT team_id, user_id FROM public.team_members WHERE active=true
     EXCEPT
     SELECT team_id, user_id FROM private.team_access)
    UNION ALL
    (SELECT team_id, user_id FROM private.team_access
     EXCEPT
     SELECT team_id, user_id FROM public.team_members WHERE active=true)
  ) THEN
    RAISE EXCEPTION 'FAIL: team authorization projection is out of sync';
  END IF;
END $$;

SELECT 'PASS: disposable transactional projection sync, role separation, primary-key mutation and rollback checks.' AS result;
SELECT 'LIMITATION: synthetic schema only; no concurrent-session test, full application RLS, Supabase/PostgREST integration, provider grants, or production assurance.' AS limitation;
