# PostgREST API Exposure Verification Checklist

**Status:** Pre-provisioning checklist; not executed against a live API.
**Purpose:** Verify that policy helper functions in the `private` schema are not exposed as RPC endpoints.

## Required API configuration

- [ ] Inspect the exact PostgREST/Supabase exposed-schema allowlist in the target environment.
- [ ] Confirm `private` is absent from the exposed-schema allowlist.
- [ ] Keep only the explicitly approved API schemas exposed; do not assume SQL schema grants hide an RPC endpoint.
- [ ] Confirm the live API configuration matches the reviewed deployment configuration.
- [ ] Confirm `private` has no client `CREATE` privilege and only the grants required for RLS evaluation.
- [ ] Review every SECURITY DEFINER function owner and effective privileges before enabling client access.

## Disposable-environment API tests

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

The CI workflow runs the SQL design in isolated PostgreSQL 16 and passes selected RLS integration checks for synthetic founder, operations, agent, analyst, auditor, inactive, and unassigned identities. PostgreSQL itself does not reproduce Supabase Auth/PostgREST routing. Therefore none of the API checks above are claimed complete until run against a disposable Supabase/PostgREST environment.

**Release gate:** Do not connect the admin preview to a database or deploy until this checklist, function-owner review, broader permission tests, and explicit deployment approval are complete.
