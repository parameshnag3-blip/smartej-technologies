-- SMARTEJ TECHNOLOGIES
-- Read-only SECURITY DEFINER owner verification for PostgreSQL 16+.
-- Run only in a disposable/review environment before any production migration.
-- This script does not create roles, change ownership, or modify grants.
--
-- Expected dedicated owner: smartej_security_owner
-- A failed assertion raises an error and, with ON_ERROR_STOP, exits psql non-zero.
-- Manual review is still required for effective grants, PostgREST exposure,
-- default privileges, nested calls, and runtime RLS.

\set ON_ERROR_STOP on

\echo '0) Mandatory assertions (script stops on failure)'
DO $verify$
DECLARE
  expected_owner CONSTANT text := 'smartej_security_owner';
  security_definer_count integer;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = expected_owner) THEN
    RAISE EXCEPTION 'FAIL: required role % does not exist', expected_owner;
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

  IF EXISTS (
    SELECT 1
    FROM pg_proc p
    JOIN pg_namespace n ON n.oid = p.pronamespace
    JOIN pg_roles r ON r.oid = p.proowner
    WHERE n.nspname = 'private'
      AND p.prosecdef
      AND (
        r.rolname <> expected_owner
        OR r.rolcanlogin
        OR r.rolsuper
        OR r.rolcreatedb
        OR r.rolcreaterole
        OR r.rolreplication
        OR r.rolbypassrls
      )
  ) THEN
    RAISE EXCEPTION 'FAIL: one or more SECURITY DEFINER functions have an unexpected or privileged owner';
  END IF;

  IF EXISTS (
    SELECT 1 FROM pg_roles r
    WHERE r.rolname = expected_owner
      AND (
        r.rolcanlogin OR r.rolsuper OR r.rolcreatedb
        OR r.rolcreaterole OR r.rolreplication OR r.rolbypassrls
        OR r.rolinherit
      )
  ) THEN
    RAISE EXCEPTION 'FAIL: dedicated owner role must be NOLOGIN, NOINHERIT, NOSUPERUSER, NOCREATEDB, NOCREATEROLE, NOREPLICATION, and NOBYPASSRLS';
  END IF;

  IF EXISTS (
    SELECT 1
    FROM pg_auth_members m
    JOIN pg_roles member ON member.oid = m.member
    JOIN pg_roles granted ON granted.oid = m.roleid
    WHERE member.rolname = expected_owner
       OR granted.rolname = expected_owner
  ) THEN
    RAISE EXCEPTION 'FAIL: role membership involving the dedicated owner exists; review and remove unintended membership paths';
  END IF;

  IF EXISTS (
    SELECT 1
    FROM pg_class c
    JOIN pg_roles r ON r.oid = c.relowner
    WHERE r.rolname = expected_owner
      AND c.relkind IN ('r', 'p', 'v', 'm', 'S', 'f')
  ) THEN
    RAISE EXCEPTION 'FAIL: dedicated function owner owns relations; review and remove relation ownership';
  END IF;

  IF has_schema_privilege('anon', 'private', 'CREATE')
     OR has_schema_privilege('authenticated', 'private', 'CREATE') THEN
    RAISE EXCEPTION 'FAIL: anon or authenticated can CREATE in private schema';
  END IF;

  RAISE NOTICE 'PASS: mandatory owner, NOINHERIT, exact function signatures, membership, relation ownership, and client CREATE assertions';
END;
$verify$;

\echo '1) SECURITY DEFINER function owners and role attributes'
SELECT
  n.nspname AS function_schema,
  p.proname AS function_name,
  pg_get_userbyid(p.proowner) AS owner_name,
  r.rolcanlogin AS owner_can_login,
  r.rolsuper AS owner_is_superuser,
  r.rolcreatedb AS owner_can_createdb,
  r.rolcreaterole AS owner_can_createrole,
  r.rolreplication AS owner_can_replicate,
  r.rolbypassrls AS owner_bypasses_rls,
  'PASS: basic owner attributes' AS basic_owner_check
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
JOIN pg_roles r ON r.oid = p.proowner
WHERE n.nspname = 'private' AND p.prosecdef
ORDER BY p.proname;

\echo '2) Dedicated owner role'
SELECT
  rolname, rolcanlogin, rolsuper, rolcreatedb, rolcreaterole,
  rolreplication, rolbypassrls
FROM pg_roles
WHERE rolname = 'smartej_security_owner';

\echo '3) Private schema ownership and client privileges'
SELECT
  n.nspname,
  pg_get_userbyid(n.nspowner) AS schema_owner,
  has_schema_privilege('anon', n.oid, 'USAGE') AS anon_usage,
  has_schema_privilege('anon', n.oid, 'CREATE') AS anon_create,
  has_schema_privilege('authenticated', n.oid, 'USAGE') AS authenticated_usage,
  has_schema_privilege('authenticated', n.oid, 'CREATE') AS authenticated_create
FROM pg_namespace n
WHERE n.nspname = 'private';

\echo '4) Default privileges in private schema (manual review required)'
SELECT
  pg_get_userbyid(d.defaclrole) AS creator_role,
  n.nspname AS schema_name,
  d.defaclobjtype,
  d.defaclacl
FROM pg_default_acl d
JOIN pg_namespace n ON n.oid = d.defaclnamespace
WHERE n.nspname = 'private'
ORDER BY creator_role, d.defaclobjtype;

\echo '5) Effective privileges requiring manual review'
SELECT
  'REVIEW_REQUIRED' AS status,
  'Inspect effective table/sequence privileges and narrowly scoped SELECT/EXECUTE grants required by each function.' AS item
UNION ALL SELECT
  'REVIEW_REQUIRED',
  'Inspect function bodies and nested SECURITY DEFINER calls; verify search_path is empty and all object names are schema-qualified.'
UNION ALL SELECT
  'REVIEW_REQUIRED',
  'Verify PostgREST exposed schemas exclude private and direct RPC is not exposed.'
UNION ALL SELECT
  'REVIEW_REQUIRED',
  'Review default privileges for every role that can create objects in private; this script reports current private-schema defaults only.'
UNION ALL SELECT
  'REVIEW_REQUIRED',
  'Run Supabase Auth/PostgREST negative authorization tests and runtime RLS tests before production.';
