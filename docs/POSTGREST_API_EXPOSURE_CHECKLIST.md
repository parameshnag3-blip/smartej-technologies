# PostgREST API Exposure Verification Checklist

**Status:** Disposable CI fixture passed; actual target environment not verified.
**Purpose:** Verify that policy helper functions in the `private` schema are not exposed as RPC endpoints.

## Latest disposable CI evidence (2026-12-24)

For commit `8553e888309a1d7c440b9ea90a46584247460fde`:

- Push run `51624680526` and PR run `51624687621` completed successfully.
- Disposable PostgreSQL and PostgREST containers initialized.
- Synthetic public endpoint returned the expected fixture response.
- Synthetic private RPC route returned 404.
- Synthetic private schema route returned 404.

**Scope limitation:** This verifies only the fixture configuration and two negative routes. It does not verify a real Supabase project, actual production allowlist, authenticated JWT roles, all helper RPC names, or production RLS/data access. The live-environment checklist below remains open.

## Required API configuration — actual target environment

- [ ] Inspect the exact PostgREST/Supabase exposed-schema allowlist in the target environment.
- [ ] Confirm `private` is absent from the exposed-schema allowlist.
- [ ] Keep only the explicitly approved API schemas exposed; do not assume SQL schema grants hide an RPC endpoint.
- [ ] Confirm the live API configuration matches the reviewed deployment configuration.
- [ ] Confirm `private` has no client `CREATE` privilege and only the grants required for RLS evaluation.
- [ ] Review every SECURITY DEFINER function owner and effective privileges before enabling client access.

## Disposable-environment API tests — broader coverage still required

Use synthetic accounts and records only. Never paste service-role keys, access tokens, customer information, or production secrets into logs or issue comments.

- [ ] Authenticated request to the schema's RPC route for `is_active_admin` is unavailable / denied.
- [ ] Authenticated request to `is_team_member` with a guessed team UUID is unavailable / denied.
- [ ] Authenticated request to `can_access_enquiry` with arbitrary identifiers is unavailable / denied.
- [ ] Anonymous requests to all helper RPC names are unavailable / denied.
- [ ] Normal authenticated table reads still apply the intended RLS restrictions.
- [ ] Requests from an agent cannot read another agent's enquiry or notes.
- [ ] Requests from an operations admin cannot read another team's records.
- [ ] Analyst, auditor, inactive, and unassigned identities cannot read raw restricted records.
- [ ] Direct client writes remain denied until reviewed trusted write endpoints exist.

## Evidence to retain

Record the environment/version, exposed-schema allowlist (with secrets omitted), test identity aliases, request paths, HTTP status outcomes, and pass/fail results. Do not record bearer tokens or real personal data.

## Current repository evidence and limitation

The repository has passing isolated PostgreSQL 16 CI checks for synthetic role/RLS scenarios and a passing disposable PostgREST fixture for a public route plus two private-route denial checks. These tests are useful regression evidence but are not equivalent to testing the actual Supabase Auth/PostgREST configuration or the complete application schema. Keep all actual-environment checkboxes above open until that work is performed.

**Release gate:** Do not connect the admin preview to a database or deploy until this checklist, function-owner review, broader permission tests, independent security review, and explicit deployment approval are complete.


## Follow-up disposable CI evidence (2026-12-24)

For commit `9d75b6ea53a019e54e0104e2df0fbb591bd048d5`, disposable PostgREST negative test run `51628991516` completed successfully. The run validates only its synthetic fixture routes. It does not inspect any real Supabase project's exposed-schema allowlist, authenticated JWT behavior, every helper RPC name, or production RLS/data access. All actual target-environment checkboxes above remain open.
