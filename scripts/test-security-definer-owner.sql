-- SMARTEJ TECHNOLOGIES
-- Read-only verification for SECURITY DEFINER function ownership.
-- Run only in a disposable/review environment before any production migration.
-- This script does not create roles, change ownership, or modify grants.
--
-- Expected dedicated owner: smartej_security_owner
-- Required human review: membership/SET ROLE paths, effective grants,
-- default privileges, table ownership, PostgREST exposure, and runtime RLS.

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
  CASE
    WHEN pg_get_userbyid(p.proowner) <> 'smartej_security_owner'
      THEN 'FAIL: unexpected owner'
    WHEN r.rolcanlogin OR r.rolsuper OR r.rolcreatedb
      OR r.rolcreaterole OR r.rolreplication OR r.rolbypassrls
      THEN 'FAIL: owner has prohibited role attribute'
    ELSE 'PASS: basic owner attributes'
  END AS basic_owner_check
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
JOIN pg_roles r ON r.oid = p.proowner
WHERE n.nspname = 'private'
  AND p.prosecdef
ORDER BY p.proname;

\echo '2) Expected owner role exists and has safe attributes'
SELECT
  rolname,
  rolcanlogin,
  rolsuper,
  rolcreatedb,
  rolcreaterole,
  rolreplication,
  rolbypassrls,
  CASE
    WHEN rolcanlogin OR rolsuper OR rolcreatedb OR rolcreaterole
      OR rolreplication OR rolbypassrls
      THEN 'FAIL: unsafe role attributes'
    ELSE 'PASS: basic role attributes only'
  END AS role_check
FROM pg_roles
WHERE rolname = 'smartej_security_owner';

\echo '3) Membership paths requiring manual review'
-- Any membership involving the owner can create privilege/SET ROLE paths.
SELECT
  member.rolname AS member_role,
  granted.rolname AS granted_role,
  m.admin_option
FROM pg_auth_members m
JOIN pg_roles member ON member.oid = m.member
JOIN pg_roles granted ON granted.oid = m.roleid
WHERE member.rolname = 'smartej_security_owner'
   OR granted.rolname = 'smartej_security_owner'
ORDER BY member.rolname, granted.rolname;

\echo '4) Does the function owner own application tables?'
SELECT
  r.rolname AS owner_role,
  c.oid::regclass AS owned_relation,
  c.relkind
FROM pg_class c
JOIN pg_roles r ON r.oid = c.relowner
WHERE r.rolname = 'smartej_security_owner'
  AND c.relkind IN ('r', 'p', 'v', 'm', 'S', 'f')
ORDER BY c.oid::regclass::text;

\echo '5) Private schema ownership and client CREATE privileges'
SELECT
  n.nspname,
  pg_get_userbyid(n.nspowner) AS schema_owner,
  has_schema_privilege('anon', n.oid, 'USAGE') AS anon_usage,
  has_schema_privilege('anon', n.oid, 'CREATE') AS anon_create,
  has_schema_privilege('authenticated', n.oid, 'USAGE') AS authenticated_usage,
  has_schema_privilege('authenticated', n.oid, 'CREATE') AS authenticated_create
FROM pg_namespace n
WHERE n.nspname = 'private';

\echo '6) Default privileges in private schema (review output; do not infer safety from absence)'
SELECT
  pg_get_userbyid(d.defaclrole) AS creator_role,
  n.nspname AS schema_name,
  d.defaclobjtype,
  d.defaclacl
FROM pg_default_acl d
LEFT JOIN pg_namespace n ON n.oid = d.defaclnamespace
WHERE n.nspname = 'private'
ORDER BY creator_role, d.defaclobjtype;

\echo '7) Explicit review reminders'
SELECT
  'REVIEW_REQUIRED' AS status,
  'Verify effective grants and nested helper EXECUTE privileges for the owner.' AS item
UNION ALL SELECT
  'REVIEW_REQUIRED',
  'Verify PostgREST exposed schemas exclude private and direct RPC is not exposed.'
UNION ALL SELECT
  'REVIEW_REQUIRED',
  'Verify function owner is not a table owner and has only narrowly scoped required privileges.'
UNION ALL SELECT
  'REVIEW_REQUIRED',
  'Verify membership and SET ROLE paths, including indirect memberships, against the deployed PostgreSQL version.'
UNION ALL SELECT
  'REVIEW_REQUIRED',
  'Run Supabase Auth/PostgREST negative authorization tests and runtime RLS tests before production.';
