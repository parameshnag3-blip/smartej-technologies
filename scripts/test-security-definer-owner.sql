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

  IF EXISTS (
    SELECT 1 FROM pg_auth_members m
    JOIN pg_roles member ON member.oid=m.member
    JOIN pg_roles granted ON granted.oid=m.roleid
    WHERE member.rolname IN (policy_owner,write_owner)
       OR granted.rolname IN (policy_owner,write_owner)
  ) THEN
    RAISE EXCEPTION 'FAIL: unexpected role membership involving function owners';
  END IF;

  IF EXISTS (
    SELECT 1 FROM pg_class c JOIN pg_roles r ON r.oid=c.relowner
    WHERE r.rolname IN (policy_owner,write_owner)
      AND c.relkind IN ('r','p','v','m','S','f')
  ) THEN
    RAISE EXCEPTION 'FAIL: function owner must not own relations';
  END IF;

  IF has_schema_privilege('anon','private','CREATE')
     OR has_schema_privilege('authenticated','private','CREATE') THEN
    RAISE EXCEPTION 'FAIL: API client roles must not CREATE in private schema';
  END IF;

  IF has_table_privilege(policy_owner,'public.profiles','SELECT')
     OR has_table_privilege(policy_owner,'public.team_members','SELECT') THEN
    RAISE EXCEPTION 'FAIL: policy owner must not read source authorization tables';
  END IF;

  IF has_table_privilege(policy_owner,'private.user_access','INSERT')
     OR has_table_privilege(policy_owner,'private.user_access','UPDATE')
     OR has_table_privilege(policy_owner,'private.user_access','DELETE')
     OR has_table_privilege(policy_owner,'private.team_access','INSERT')
     OR has_table_privilege(policy_owner,'private.team_access','UPDATE')
     OR has_table_privilege(policy_owner,'private.team_access','DELETE') THEN
    RAISE EXCEPTION 'FAIL: policy owner must be read-only on projections';
  END IF;

  IF has_table_privilege(write_owner,'public.profiles','INSERT')
     OR has_table_privilege(write_owner,'public.profiles','UPDATE')
     OR has_table_privilege(write_owner,'public.profiles','DELETE')
     OR has_table_privilege(write_owner,'public.team_members','INSERT')
     OR has_table_privilege(write_owner,'public.team_members','UPDATE')
     OR has_table_privilege(write_owner,'public.team_members','DELETE')
     OR has_table_privilege(write_owner,'private.user_access','INSERT')
     OR has_table_privilege(write_owner,'private.user_access','UPDATE')
     OR has_table_privilege(write_owner,'private.user_access','DELETE')
     OR has_table_privilege(write_owner,'private.team_access','INSERT')
     OR has_table_privilege(write_owner,'private.team_access','UPDATE')
     OR has_table_privilege(write_owner,'private.team_access','DELETE') THEN
    RAISE EXCEPTION 'FAIL: write function owner has forbidden source/projection DML privileges';
  END IF;

  -- Write RPC owner receives only the exact data access needed by the two
  -- reviewed function bodies. No profile/team membership or projection writes.
  IF NOT has_table_privilege(write_owner,'public.profiles','SELECT')
     OR NOT has_table_privilege(write_owner,'public.enquiries','SELECT')
     OR NOT has_table_privilege(write_owner,'public.enquiries','UPDATE')
     OR NOT has_table_privilege(write_owner,'public.enquiry_notes','INSERT')
     OR NOT has_table_privilege(write_owner,'public.audit_events','INSERT')
     OR NOT has_function_privilege(write_owner,'private.can_access_enquiry(uuid,uuid)','EXECUTE')
     OR NOT has_function_privilege(write_owner,'auth.uid()','EXECUTE') THEN
    RAISE EXCEPTION 'FAIL: write owner lacks a required least-privilege grant for the reviewed RPC bodies';
  END IF;

  IF has_table_privilege(write_owner,'public.team_members','SELECT')
     OR has_table_privilege(write_owner,'public.enquiry_notes','SELECT')
     OR has_table_privilege(write_owner,'public.audit_events','SELECT')
     OR has_table_privilege(write_owner,'public.enquiries','DELETE')
     OR has_table_privilege(write_owner,'public.enquiry_notes','UPDATE')
     OR has_table_privilege(write_owner,'public.enquiry_notes','DELETE')
     OR has_table_privilege(write_owner,'public.audit_events','UPDATE')
     OR has_table_privilege(write_owner,'public.audit_events','DELETE') THEN
    RAISE EXCEPTION 'FAIL: write owner has unnecessary read/delete/update privileges';
  END IF;

  IF NOT has_table_privilege(policy_owner,'private.user_access','SELECT')
     OR NOT has_table_privilege(policy_owner,'private.team_access','SELECT')
     OR has_table_privilege(policy_owner,'public.profiles','SELECT')
     OR has_table_privilege(policy_owner,'public.team_members','SELECT') THEN
    RAISE EXCEPTION 'FAIL: policy owner must read only private authorization projections';
  END IF;

  RAISE NOTICE 'PASS: split function ownership, role flags, memberships, relation ownership, and privilege boundaries';
END;
$verify$;

\echo '1) SECURITY DEFINER function owners and role attributes'
SELECT n.nspname AS function_schema, p.proname AS function_name,
       pg_get_userbyid(p.proowner) AS owner_name, r.rolcanlogin,
       r.rolsuper, r.rolcreatedb, r.rolcreaterole, r.rolreplication,
       r.rolbypassrls, r.rolinherit
FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
JOIN pg_roles r ON r.oid=p.proowner
WHERE n.nspname='private' AND p.prosecdef
ORDER BY p.proname;

\echo '2) Dedicated function-owner roles'
SELECT rolname,rolcanlogin,rolsuper,rolcreatedb,rolcreaterole,
       rolreplication,rolbypassrls,rolinherit
FROM pg_roles
WHERE rolname IN ('smartej_policy_owner','smartej_write_owner')
ORDER BY rolname;

\echo '3) Private schema ownership and client privileges'
SELECT n.nspname,pg_get_userbyid(n.nspowner) AS schema_owner,
       has_schema_privilege('anon',n.oid,'USAGE') AS anon_usage,
       has_schema_privilege('anon',n.oid,'CREATE') AS anon_create,
       has_schema_privilege('authenticated',n.oid,'USAGE') AS authenticated_usage,
       has_schema_privilege('authenticated',n.oid,'CREATE') AS authenticated_create
FROM pg_namespace n WHERE n.nspname='private';

\echo '4) Default privileges in private schema (manual review required)'
SELECT pg_get_userbyid(d.defaclrole) AS creator_role,n.nspname,
       d.defaclobjtype,d.defaclacl
FROM pg_default_acl d JOIN pg_namespace n ON n.oid=d.defaclnamespace
WHERE n.nspname='private' ORDER BY creator_role,d.defaclobjtype;

\echo '5) Effective privileges requiring manual review'
SELECT 'REVIEW_REQUIRED' AS status,
       'Inspect actual write RPC bodies and prove exact DML table/column grants; the verifier intentionally rejects broad writer ownership.' AS item
UNION ALL SELECT 'REVIEW_REQUIRED',
       'Inspect fixed search_path, schema-qualified objects, nested SECURITY DEFINER calls, and EXECUTE grants.'
UNION ALL SELECT 'REVIEW_REQUIRED',
       'Verify PostgREST exposed schemas exclude private and direct RPC is not exposed.'
UNION ALL SELECT 'REVIEW_REQUIRED',
       'Review default privileges, provider roles, Auth integration, and runtime RLS before production.';


