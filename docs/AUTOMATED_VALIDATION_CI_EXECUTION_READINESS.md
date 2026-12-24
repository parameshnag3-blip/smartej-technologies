# Automated Validation — CI Execution Readiness

**Reviewed:** 2026-12-24  
**Branch:** `feature/admin-dashboard-consolidated-preview`  
**Scope:** SMARTEJ BUSINESS browser prototype only.

## Source and workflow inspection

The current `.github/workflows/site-check.yml` includes six dedicated Node.js validation steps, each running against functions extracted from `v2/products.html`:

1. `scripts/test-gst-calculator.mjs` — 9 scenarios.
2. `scripts/test-stock-validation.mjs` — 13 scenarios.
3. `scripts/test-backup-validation.mjs` — 10 scenarios.
4. `scripts/test-customer-validation.mjs` — 8 scenarios.
5. `scripts/test-invoice-validation.mjs` — 14 scenarios.
6. `scripts/test-transaction-validation.mjs` — 15 scenarios.

**Total: 69 authored scenarios.** This is a count of assertions/scenarios described by the scripts, not a pass count.

The workflow runs the six scripts as separate steps in the `validate` job. A failure in an earlier step causes later steps to be skipped under normal GitHub Actions behavior; inspect the exact failed step and logs rather than treating a job-level failure as evidence that every test failed.

## Trigger configuration observed

The workflow declares:
- `pull_request` targeting `main`
- `push` to `main` or `v2-development`
- `workflow_dispatch`

The feature branch itself is not listed as a push trigger. A pull request targeting `main` should trigger the PR event. A direct feature-branch push should not be expected to trigger this workflow from the current push filter.

## Latest candidate observation

The Android QA audit commit `030cc9c6dcf8facbe580a3f8a4d4faf2400608fc` was queried for pull-request workflow runs; the GitHub Actions API returned an empty run list for that commit at the time of inspection.

**Execution status: NOT VERIFIED.** No CI result is available for this candidate commit. The six test scripts have not been declared passed.

## Required operator checks

If a PR event produces no workflow run:
1. Open the repository's Actions tab and confirm Actions are enabled.
2. Check repository/organization Actions policy and whether GitHub App/token-created commits are permitted to trigger workflows.
3. Confirm PR #62 still targets `main`, remains open, and the current head contains this workflow file.
4. Inspect workflow run history and event filters; do not assume an empty commit query means tests passed.
5. If authorized, use the repository Actions UI to run the declared `workflow_dispatch` workflow on the exact feature branch and record the resulting run URL, commit SHA, and each test step result.

Do not alter repository Actions permissions, secrets, billing, or organization policy as part of this task.

## Release boundary

- No tests are marked PASS until the corresponding Actions logs show success on the exact candidate SHA.
- No Android or desktop runtime QA has been executed by this document.
- Synthetic CI tests do not certify production security or accounting/GST compliance.
- Keep PR #62 in draft. No merge, deployment, backend provisioning, paid service, or real customer data is authorized.
