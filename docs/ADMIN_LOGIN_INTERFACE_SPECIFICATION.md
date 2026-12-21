# SMARTEJ TECHNOLOGIES — Admin Login Interface Specification

**Status:** UI/UX specification only. No real login, session, OTP delivery, or backend is implemented by this document.

## Purpose
Define a clear, mobile-first sign-in experience for authorized SMARTEJ staff. The interface must never imply that a visual form is secure authentication. It must be connected only after the trusted server-side authentication and authorization flow is implemented.

## Screen structure
1. Company mark and title: “SMARTEJ TECHNOLOGIES — Secure Admin”.
2. Short notice: “Authorized personnel only. Access is monitored.”
3. Email address field with accessible label and validation.
4. Primary action: “Send secure sign-in link” (or “Send OTP” if the chosen Auth flow uses OTP).
5. Verification state with masked destination address, resend cooldown, and expiry guidance supplied by the Auth provider.
6. Error and success messages that do not reveal whether an email address is registered.
7. Help link for account access issues; support must never request OTPs, passwords, or recovery codes.
8. Footer with privacy notice and build/environment label (Development/Staging/Production).

## Mobile-first behavior
- Single-column layout, readable at 320px viewport width.
- Large touch targets, visible focus state, keyboard-friendly tab order.
- Use correct input types and autocomplete attributes.
- Avoid relying on color alone for validation or status.
- Prevent layout shifts when errors or verification messages appear.
- Respect reduced-motion settings and screen-reader announcements.

## Required states
- Idle / empty form.
- Invalid email format.
- Request in progress (button disabled, progress announced).
- Generic request accepted message.
- Verification pending.
- Expired/invalid token or OTP.
- Rate limited / too many attempts.
- Network unavailable.
- Session established.
- Account not authorized (generic access-denied page; do not expose role details).
- Session expired / signed out.

## Security and privacy rules
- Do not store passwords, OTPs, magic links, access tokens, or refresh tokens in localStorage/sessionStorage manually.
- Use the official Auth SDK/session handling and secure server-side checks.
- Never include service-role keys or database credentials in frontend code.
- Do not reveal whether an email belongs to an administrator.
- Enforce rate limits, redirect allow-lists, expiry, single-use verification, and session revocation in the Auth/backend layer.
- MFA must be completed before privileged access; the backend must enforce assurance level.
- Every protected route and API operation must check authorization server-side/RLS. Hiding navigation items is not authorization.
- Do not implement a demo password or hard-coded credentials.

## Accessibility and quality acceptance
- All fields have programmatic labels and useful error descriptions.
- Full keyboard navigation and visible focus.
- Screen readers announce errors, loading, and verification outcomes.
- Contrast meets WCAG AA targets.
- Responsive at narrow Android widths and desktop.
- No real account identifiers or secrets appear in screenshots, logs, or analytics.

## Integration gates
Before enabling this interface:
1. Approve the provider, region, cost, and data-processing review.
2. Configure invite-only Auth and redirect allow-list in a disposable development project.
3. Implement invitation/bootstrap workflow and MFA policy.
4. Implement server-side role checks and RLS.
5. Complete negative authorization tests for anonymous, no-role, suspended, and each role.
6. Security-review session, recovery, rate-limit, and audit behavior.
7. Only then connect the UI to the real Auth SDK.

## Non-goals
This specification does not create an admin account, send email, authenticate a user, provide a backend, or make the static GitHub Pages preview secure.
