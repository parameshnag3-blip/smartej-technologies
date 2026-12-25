# GST Calculator Input Validation Review

Date: 2026-12-24
Branch: feature/admin-dashboard-consolidated-preview
Scope: Static source inspection of `v2/products.html` only. No browser or Android runtime test was performed.

## Finding GST-01 — Calculator silently normalizes invalid input

The invoice form validates its GST rate and rejects values outside 0–100. The standalone GST Calculator does not use the same validation. Its `gstCalc()` currently applies `Math.max(0, ...)` to the amount and clamps the rate to 0–100 before calculating.

Consequences:
- A negative amount is silently treated as zero.
- A GST rate above 100 is silently treated as 100.
- A negative GST rate is silently treated as zero.
- Blank or non-numeric input can be converted to zero by the `Number(...) || 0` fallback.

This can make an invalid entry appear to be a valid calculation and gives the user no clear indication that the input was rejected.

## Required correction

Before calculating, validate the raw input values:
- Both fields must be non-empty.
- Amount must be finite and greater than or equal to zero.
- GST rate must be finite and between 0 and 100 inclusive.
- If invalid, show a clear validation message and do not display a plausible calculated total.
- Do not silently clamp or replace invalid user input.

Keep the calculator as an estimate only; it is not tax advice or statutory GST validation.

## Acceptance tests

1. Amount 1000, rate 18: Add GST => base 1000, GST 180, total 1180.
2. Amount 1180, rate 18: GST already included => base 1000, GST 180, total 1180.
3. Negative amount => validation error; no computed total.
4. Rate -1 => validation error; no computed total.
5. Rate 100.01 => validation error; no computed total.
6. Blank amount or rate => validation error; no computed total.
7. Amount 0, rate 0 => valid zero calculation if zero amount is intentionally supported.

## Release status

- Finding documented; code correction not yet applied.
- No browser/device QA performed.
- No merge or deployment.
- No paid services or real customer data used.
