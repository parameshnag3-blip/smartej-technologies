# SMARTEJ AI Prototype — Run and Review Guide

## What this is

A static, mobile-first concept prototype for the SMARTEJ AI product direction. It is intended for interface review, not real AI use.

## Open locally

1. Download or clone the repository.
2. Open `products/smartej-ai/prototype/index.html` in a modern browser.
3. For Android review, open the file from a local static preview or use the repository's GitHub preview after the change is merged and published by an approved workflow.
4. No account, server, API key or installation is required for the local static demo.

## Included in this prototype

- Responsive home screen and mobile bottom navigation.
- Desktop side navigation.
- English, Hindi and Odia selector covering the home screen, navigation, chat, writing, translation, document helper, prompt library, workspace, notices and demo interaction messages.
- In-memory sample chat interaction.
- Writing and translation placeholder flows that explicitly disclose they are not live AI.
- Prompt cards with copy actions.
- Document Helper planned-feature explanation.
- Local-only session state; refreshing the page clears the sample conversation.

## Not implemented

- Live model/provider connection or real AI responses.
- Live model/provider connection or real AI responses.
- Authentication, user accounts, cloud database, cross-device history or cloud backup.
- Real document upload, parsing or analysis.
- Voice, image understanding, payment, subscriptions or analytics.
- Production privacy/security controls or service availability guarantees.

## Automated static smoke test

If Node.js is installed, run this from the repository root:

`node products/smartej-ai/prototype/test-prototype.cjs`

The dependency-free check validates inline JavaScript syntax, required page controls, key English/Hindi/Odia labels, demo limitation notices and absence of direct network API calls in the inline prototype script. It does not run a browser or prove mobile layout, accessibility, clipboard permissions or end-to-end interactions; those remain manual review items.

## Manual review checklist

Record pass/fail and device/browser details; do not mark a test passed without actually running it.

### Layout and navigation
- [ ] At 360px viewport width, no page-level horizontal scroll.
- [ ] Bottom navigation remains visible and does not cover the last content.
- [ ] Each navigation destination opens the correct section.
- [ ] Desktop sidebar and mobile bottom navigation both work.
- [ ] Browser back/refresh behaviour is understood and documented.

### Core interactions
- [ ] Submit an empty chat message; no blank message is added.
- [ ] Submit a sample message; user and clearly labelled demo response appear.
- [ ] Clear demo chat; conversation and recent activity reset.
- [ ] Writing tool handles empty input and non-empty input without breaking layout.
- [ ] Translation placeholder clearly states it is not connected.
- [ ] Prompt copy action works where clipboard permission is available and has a fallback.
- [ ] Clear local demo activity works as described.

### Language and accessibility
- [ ] Switch English, Hindi and Odia; verify all translated controls remain readable.
- [ ] Check Odia conjuncts and Hindi glyph rendering on Android.
- [ ] Navigate controls using keyboard on desktop.
- [ ] Confirm focus visibility and accessible names.
- [ ] Check text enlargement and long user-entered content.
- [ ] Confirm status is not communicated by colour alone.

### Privacy and honesty
- [ ] Confirm no network requests are made by the prototype.
- [ ] Confirm no API keys or credentials are present.
- [ ] Confirm no user file upload is offered.
- [ ] Confirm all sample/mock responses are visibly identified.
- [ ] Confirm no false login, cloud sync, live usage or billing claims appear.

## Release gates

1. This prototype remains a Draft PR until reviewed.
2. Do not merge or publish from this PR automatically.
3. Do not add analytics, third-party scripts, API keys, backend services or real user data.
4. Any live AI/provider or backend work requires a separate technical, privacy, security and cost review plus explicit founder approval.
5. Maintain the ₹0 boundary. If a proposed action could create a charge, stop and seek approval first.

## Current known limitations

- Language coverage has been expanded across the main prototype screens, but it still requires human review by fluent Hindi and Odia readers.
- Some native browser controls, language names and prompt example text may remain in English; do not claim professional-grade localization until reviewed.
- Hindi/Odia font rendering, long text wrapping and accessibility still require manual Android and desktop checks.
