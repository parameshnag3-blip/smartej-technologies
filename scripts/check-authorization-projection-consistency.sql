-- SMARTEJ TECHNOLOGIES — authorization projection reconciliation
-- READ-ONLY REVIEW QUERY. Run only in a disposable environment after the
-- projection tables and synchronization triggers have been installed.
-- This file does not repair, insert, update, or delete any data.
--
-- Expected model:
--   private.user_access = one row per public.profiles row (role + active copied)
--   private.team_access = one row per ACTIVE public.team_members row
--
-- Any exception is a release blocker. Investigate the source transaction and
-- trigger path; do not auto-repair projections from an API client session.

\set ON_ERROR_STOP on

DO $reconcile$
DECLARE
  missing_users bigint;
  orphan_users bigint;
  mismatched_users bigint;
  missing_teams bigint;
  orphan_teams bigint;
BEGIN
  SELECT count(*) INTO missing_users
  FROM public.profiles p
  LEFT JOIN private.user_access u ON u.user_id = p.user_id
  WHERE u.user_id IS NULL;

  SELECT count(*) INTO orphan_users
  FROM private.user_access u
  LEFT JOIN public.profiles p ON p.user_id = u.user_id
  WHERE p.user_id IS NULL;

  SELECT count(*) INTO mismatched_users
  FROM public.profiles p
  JOIN private.user_access u ON u.user_id = p.user_id
  WHERE u.role::text IS DISTINCT FROM p.role::text
     OR u.active IS DISTINCT FROM p.active;

  SELECT count(*) INTO missing_teams
  FROM public.team_members tm
  LEFT JOIN private.team_access t
    ON t.team_id = tm.team_id AND t.user_id = tm.user_id
  WHERE tm.active = true AND t.user_id IS NULL;

  SELECT count(*) INTO orphan_teams
  FROM private.team_access t
  LEFT JOIN public.team_members tm
    ON tm.team_id = t.team_id AND tm.user_id = t.user_id AND tm.active = true
  WHERE tm.user_id IS NULL;

  RAISE NOTICE 'projection reconciliation: missing_users=%, orphan_users=%, mismatched_users=%, missing_active_memberships=%, orphan_or_inactive_memberships=%',
    missing_users, orphan_users, mismatched_users, missing_teams, orphan_teams;

  IF missing_users <> 0 OR orphan_users <> 0 OR mismatched_users <> 0
     OR missing_teams <> 0 OR orphan_teams <> 0 THEN
    RAISE EXCEPTION 'BLOCKED: authorization projection drift detected; do not approve release';
  END IF;

  RAISE NOTICE 'PASS: source and authorization projections are consistent at this transaction snapshot';
END;
$reconcile$;

-- Human-readable summary for review evidence.
SELECT 'user_access' AS projection,
       (SELECT count(*) FROM public.profiles) AS source_rows,
       (SELECT count(*) FROM private.user_access) AS projection_rows
UNION ALL
SELECT 'team_access_active_memberships',
       (SELECT count(*) FROM public.team_members WHERE active = true),
       (SELECT count(*) FROM private.team_access);
