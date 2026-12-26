# PR #65 Admin Foundation — Pre-execution Test Plan

**Disposition: NOT APPROVED FOR EXECUTION.** This is a test specification only. It does not authorize a Supabase project, database provisioning, SQL execution, paid service, migration, merge, or deployment.

## Test environment and data boundary
- Use a newly created, disposable local PostgreSQL instance only after separately approved environment setup; never point tests at production or a shared project.
- Use synthetic users, synthetic UUIDs, and fictional product records. No real customer or employee information.
- Record PostgreSQL version, migration commit SHA, test harness version, role attributes, grants, and complete test output.
- A green local test does not prove Supabase Auth/PostgREST configuration or production safety.

## A. Identity and role bootstrap
1. Confirm migration seeds role definitions only; it must not silently create a founder or grant any user a role.
2. Verify a user with no profile, pending profile, suspended profile, or no role receives no privileged access.
3. Verify only the trusted bootstrap path can create the first founder assignment; no public client request can self-assign.
4. Verify last-active-founder protections for role removal, suspension, and recovery.
5. Verify invite acceptance binds the provider identity to the exact invitation and fixed role; expired, revoked, reused, mismatched, and replayed invitations fail closed.

## B. SECURITY DEFINER and privilege boundary
1. Inspect owner of every SECURITY DEFINER function and prove the owner is a dedicated, non-login, non-superuser, non-bypass-RLS role with only required privileges.
2. Inspect inherited role memberships, schema CREATE rights, object ownership, database-level privileges, and default privileges.
3. Verify search_path is empty/fixed and all object references are schema-qualified.
4. Verify PUBLIC, anon, and untrusted authenticated users cannot assume the function owner or execute privileged helper paths.
5. Verify private schema is not exposed by PostgREST and helper functions cannot be called through the API.
6. Verify RLS behavior when the helper owner is subject to RLS; explicitly test recursion and bypass assumptions.

## C. Product attribution and authorization
Run direct SQL and API-negative tests for founder, product_manager, operations_admin, content_manager, support_agent, readonly_analyst, authenticated-without-role, inactive, suspended, and anon identities.
- A creator cannot be rewritten or cleared after insert.
- updated_by is derived from trusted identity, not accepted as arbitrary client input.
- Client cannot set another user's creator/updater identity.
- Product managers cannot publish, change protected visibility/release state, delete, or access out-of-scope products unless a written policy explicitly grants it.
- Every role is denied operations outside its approved scope; test cross-user, cross-team, and cross-tenant records.
- Test SELECT/INSERT/UPDATE/DELETE independently, including no-row and multi-row edge cases.

## D. Audit integrity and transactionality
- Define the only trusted server-side audit writer and its least-privilege owner.
- Ordinary roles must fail INSERT/UPDATE/DELETE/TRUNCATE and sequence manipulation on audit storage.
- Actor identity must come from verified server/database context, not request payload.
- Business mutation and audit event must commit or roll back together.
- Metadata allowlist rejects secrets, tokens, passwords, OTPs, and unnecessary personal data.
- Test concurrent writes, failure injection, duplicate retries, and attempted audit tampering.

## E. Migration safety and recovery
- Fresh install succeeds on a clean disposable database.
- Second run behavior is explicitly defined and tested; existing objects with unexpected definitions must fail with a clear drift report, not be silently accepted.
- Interrupted migration and partial policy/function creation are recoverable.
- Rollback/recovery procedure is tested on disposable data.
- Policy/function creation is repeat-safe or the migration explicitly refuses unsafe reruns.
- Compare resulting grants, policies, constraints, indexes, function owners, and defaults against an expected schema snapshot.

## F. Required evidence before reconsideration
- [ ] All implementation findings in PR #66 are fixed in code, not only described in documentation.
- [ ] Independent reviewer approves SQL, ownership, grants, RLS, bootstrap, and audit design.
- [ ] Disposable PostgreSQL positive and negative matrix passes.
- [ ] Supabase/PostgREST integration tests pass in a separately approved development project.
- [ ] Exposed-schema and direct-RPC denial tests pass.
- [ ] Backup/restore and rollback/recovery drill passes.
- [ ] No secrets or real data appear in repository, logs, fixtures, or artifacts.
- [ ] Founder receives exact target, cost (must remain ₹0 unless separately approved), expected changes, and rollback plan before any consequential action.


## G. Business Suite backup/restore validation (browser-only, synthetic data)

Run only in a disposable browser profile with fictional records. These cases test the client-side prototype and are not a production backup guarantee.

- [ ] Valid version-1 backup restores after explicit confirmation.
- [ ] Cancel at the confirmation prompt leaves all current records unchanged.
- [ ] Reject files larger than 5 MiB and reject unsupported app/version metadata.
- [ ] Reject missing collections, non-array collections, and collection limits above 10,000 records (movement history above 50,000).
- [ ] Reject duplicate record IDs, unsafe movement IDs, invalid dates, invalid invoice arithmetic, and invoice/income amount or date mismatches.
- [ ] Reject overlong invoice phone, SKU, category, note, customer phone/email/note fields.
- [ ] Reject movement records with zero/non-finite quantity changes or malformed optional stock references.
- [ ] Confirm older movement-history records without a `stockId` remain importable for backward compatibility.
- [ ] Simulate browser storage quota failure during persistence; verify prior in-memory records are restored and rendered.
- [ ] Verify the file input resets after both success and failure so the same file can be selected again.

The automated static checker currently protects the presence of selected source guards only. It is not a substitute for executing this matrix in a browser; record actual browser/device, fixture version, result, and evidence before treating the cases as passed.

## Current known blockers
- The migration seeds role rows but does not implement trusted founder bootstrap or role lifecycle.
- Product attribution checks do not by themselves make creator identity immutable or updater identity server-derived.
- Product-manager authorization is global rather than scoped.
- Audit table has no implemented trusted writer in this migration.
- CREATE TABLE IF NOT EXISTS does not validate schema drift, and policy creation is not safely repeatable as written.
- SECURITY DEFINER ownership/effective privileges require environment-specific verification.

**Final rule:** No migration execution, database project setup, merge, or deployment is authorized by this document. Until all gates have evidence and separate founder approval is obtained, keep the migration unexecuted.

## H. Eight-language homepage manual smoke test (static-site release)

Run the same checklist on a current desktop browser and a real Android/mobile browser for each locale: English (root), Hindi (/hi/), Odia (/or/), Bengali (/bn/), Tamil (/ta/), Telugu (/te/), Marathi (/mr/), and Gujarati (/gu/). Use fictional contact details only.

- [ ] Page loads directly by URL and refreshes without a 404.
- [ ] The page language, hero/banner copy, navigation labels, service content, and product-card copy match the selected locale; no language is accidentally mixed into another locale's hero.
- [ ] Language selector lists all eight supported languages, navigates to the matching page, and preserves the intended language after refresh.
- [ ] Home, About, Services, Products, and Contact navigation targets work; no menu item points to a missing section.
- [ ] On narrow screens, the menu opens and closes, Escape closes it where a keyboard is available, and the layout has no horizontal overflow.
- [ ] Keyboard focus remains visible; skip link, form labels, image alternative text, and reduced-motion behavior are usable.
- [ ] Contact form validates required fields and length limits. Confirm its privacy disclosure is visible and that submission only prepares a message in the visitor's email/share interface; it is not a server-side inbox.
- [ ] Product readiness labels clearly distinguish prototypes/research from live services; no demo feature is represented as production AI, live accounting, payment, or automatic messaging.
- [ ] Browser console has no uncaught errors and all local images/scripts/styles load successfully.

Record locale, exact URL, device/browser/version, viewport, test date, pass/fail, observed issue, and evidence. A static CI pass does not mark any manual case as passed. Fix blocking issues before considering public launch.

## I. Main-branch parity gate before merge

A source comparison on 26 December 2026 found that the release branch and `main` are not fully identical: `index.html` and `assets/js/main.js` matched at the time of review, while `or/index.html`, `hi/index.html`, and `v2/products.html` differed. This is a source-level observation, not proof of which version is publicly deployed.

- [ ] Review each differing file and classify the change as intentional, required, or obsolete.
- [ ] Confirm all eight language homepages and the Business Suite product page are mutually consistent and link to the intended release experience.
- [ ] Re-run the full CI suite against the exact proposed merge commit.
- [ ] Compare the GitHub Pages publishing source and verify the deployment result after separately approved merge/deploy.
- [ ] Do not infer live-site parity from a successful branch CI run or from the fact that the root homepage file currently matches.

Until this comparison and the other release gates are complete, keep PR #65 in draft and do not merge.
