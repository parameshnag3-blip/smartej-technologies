-- SMARTEJ TECHNOLOGIES
-- Read-only SECURITY DEFINER owner verification for PostgreSQL 16+.
-- Run only in a disposable/review environment before any production migration.
-- This script does not create roles, change ownership, or modify grants.
--
-- Expected owners: smartej_policy_owner (read-only helpers), smartej_write_owner (write RPCs)
-- A failed assertion raises an error and, with ON_ERROR_STOP, exits psql non-zero.
-- Manual review is still required for effective grants, PostgREST exposure,
-- default privileges, nested calls, and runtime RLS.

\set ON_ERROR_STOP on

\echo '0) Mandatory assertions (script stops on failure)'
DO $verify$
DECLARE
  policy_owner CONSTANT text := 'smartej_policy_owner';
  write_owner CONSTANT text := 'smartej_write_owner';
  security_definer_count integer;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = policy_owner)
     OR NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = write_owner) THEN
    RAISE EXCEPTION 'FAIL: both dedicated policy and write owner roles must exist';
  END IF;

  -- Assert the exact seven SECURITY DEFINER routines defined by the current
  -- application draft; a partial or renamed set must never pass silently.
  IF EXISTS (
    SELECT expected.signature
    FROM (VALUES
      ('private.current_admin_role()'),
      ('private.is_active_admin()'),
      ('private.is_founder_admin()'),
      ('private.is_team_member(uuid)'),
      ('private.can_access_enquiry(uuid,uuid)'),
      ('private.add_enquiry_note(uuid,text)'),
      ('private.transition_enquiry_status(uuid,public.enquiry_status,text,integer)')
    ) AS expected(signature)
    WHERE to_regprocedure(expected.signature) IS NULL
       OR NOT EXISTS (
         SELECT 1 FROM pg_proc p
         WHERE p.oid = to_regprocedure(expected.signature)
           AND p.prosecdef
       )
  ) THEN
    RAISE EXCEPTION 'FAIL: one or more expected SECURITY DEFINER signatures are missing or not SECURITY DEFINER';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'private') THEN
    RAISE EXCEPTION 'FAIL: required private schema does not exist';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon')
     OR NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    RAISE EXCEPTION 'FAIL: expected Supabase roles anon and authenticated must exist';
  END IF;

  SELECT count(*) INTO security_definer_count
  FROM pg_proc p
  JOIN pg_namespace n ON n.oid = p.pronamespace
  WHERE n.nspname = 'private' AND p.prosecdef;

  IF security_definer_count = 0 THEN
    RAISE EXCEPTION 'FAIL: no SECURITY DEFINER functions found in private schema';
  END IF;

  -- Policy helpers and write RPCs have distinct privilege boundaries.
  IF EXISTS (
    SELECT 1 FROM (VALUES
      ('private.current_admin_role()','smartej_policy_owner'),
      ('private.is_active_admin()','smartej_policy_owner'),
      ('private.is_founder_admin()','smartej_policy_owner'),
      ('private.is_team_member(uuid)','smartej_policy_owner'),
      ('private.can_access_enquiry(uuid,uuid)','smartej_policy_owner'),
      ('private.add_enquiry_note(uuid,text)','smartej_write_owner'),
      ('private.transition_enquiry_status(uuid,public.enquiry_status,text,integer)','smartej_write_owner')
    ) expected(signature, owner_name)
    JOIN pg_proc p ON p.oid=to_regprocedure(expected.signature)
    WHERE pg_get_userbyid(p.proowner) <> expected.owner_name
       OR NOT p.prosecdef
  ) THEN
    RAISE EXCEPTION 'FAIL: SECURITY DEFINER function ownership does not match least-privilege owner split';
  END IF;

  IF EXISTS (
    SELECT 1 FROM pg_roles r
    WHERE r.rolname IN (policy_owner,write_owner)
      AND (r.rolcanlogin OR r.rolsuper OR r.rolcreatedb OR r.rolcreaterole
           OR r.rolreplication OR r.rolbypassrls OR r.rolinherit)
  ) THEN
    RAISE EXCEPTION 'FAIL: both function owners must be NOLOGIN NOINHERIT and unprivileged';
  END IF;

