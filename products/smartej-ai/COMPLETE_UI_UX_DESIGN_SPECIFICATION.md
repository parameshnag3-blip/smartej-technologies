# SMARTEJ AI — Complete UI/UX Design Specification

**Status:** Draft product design specification  
**Product:** SMARTEJ AI  
**Platform priority:** Mobile-first responsive web application  
**Audience:** Product, design, engineering, QA and security  
**Relationship:** Complements `products/smartej-ai/PRODUCT_VISION_AND_MVP_REQUIREMENTS.md`; it does not replace that document.

## 1. Design goals

1. Make the first useful AI conversation easy to start, especially on a phone.
2. Keep the experience understandable for first-time users and people who prefer Indian languages.
3. Make the assistant feel like one coherent personal workspace, not a collection of disconnected tools.
4. Clearly distinguish real AI output, sample content, mock/demo output and unavailable features.
5. Give users visible control over conversation history, files, memory, privacy and usage.
6. Design for slow networks, small screens, low-end Android devices and accessible interaction.
7. Avoid implying that AI answers are guaranteed correct or professional advice.

## 2. Navigation and information architecture

### Primary navigation

- **New chat** — start a fresh conversation.
- **Chats** — searchable conversation history.
- **Writing** — guided writing tasks and reusable writing workflows.
- **Documents** — upload and ask questions about supported documents.
- **Prompt library** — browse and save reusable prompts.
- **Workspace** — saved outputs and personal work items.
- **Account & settings** — language, privacy, data controls and usage.

On narrow screens, use a compact top bar and a bottom navigation bar for the most-used destinations: New Chat, Chats, Writing, Documents and Workspace. Less frequent destinations (Prompt Library, Account) remain reachable through a clearly labelled More/menu entry. On tablet and desktop, use a collapsible left navigation rail/sidebar with the main work area on the right.

### Navigation rules

- Preserve the current task when users move between sections.
- Show the active destination and a clear page title.
- Provide a persistent, easy-to-find New Chat action.
- Do not hide account, privacy or delete controls behind ambiguous icons.
- Warn before leaving an unsaved long-form editor state; autosave where safely supported.

## 3. Screen specifications

### 3.1 Public landing page

**Purpose:** Explain the product honestly and lead visitors to sign in or try an explicitly labelled demo.

**Layout:**
- Header: SMARTEJ AI wordmark, product navigation, language selector, Sign in and Get started.
- Hero: concise value proposition, short explanation, primary CTA and secondary Learn more CTA.
- Use-case cards: Ask & learn, Write & improve, Understand documents, Work across languages.
- How it works: enter a task → review the response → refine/save/share as appropriate.
- Language support section with accurate availability labels.
- Privacy and responsible-use summary.
- Footer: help, privacy, terms, contact and accessibility.

**Content rules:** Do not claim “better than ChatGPT”, unlimited usage, guaranteed accuracy, complete privacy, or support for languages/features that have not been validated. If a public interactive preview uses canned content, label it “Demo — sample responses, not live AI”.

### 3.2 Sign-in and onboarding

**Purpose:** Establish an account and explain the minimum settings needed to begin.

**Flow:**
1. Welcome and concise product explanation.
2. Sign in / create account using only authentication methods actually implemented.
3. Explain what account data is stored and why.
4. Choose preferred interface language.
5. Optional short preference step (e.g. personal learning, writing, business tasks); allow Skip.
6. Land in a ready-to-use new chat.

**UI requirements:**
- Clear field labels, inline validation and password visibility toggle where relevant.
- Loading, expired-session, invalid-credential, rate-limit and network-error states.
- Do not reveal whether an email address has an account through overly specific error messages.
- Never present a visual-only or client-side mock login as secure authentication.
- Do not require optional personalization or memory consent to use basic chat.

### 3.3 Language preference

**Purpose:** Let users choose interface language independently from the language they want the AI to answer in.

**Controls:**
- Interface language.
- Response language: Auto-detect or a selected language.
- Eight-language roadmap: English, Hindi, Odia, Tamil, Telugu, Bengali, Marathi and Gujarati.

**Rules:**
- Show “Available”, “Limited” or “Coming later” based on actual QA, not roadmap aspiration.
- Keep language names in their native scripts where possible.
- Allow a per-message language change without changing the whole interface.
- Do not silently translate user input or saved content.
- Provide a feedback action for incorrect or unnatural translations.

### 3.4 Main chat workspace

**Purpose:** The primary personal AI assistant experience.

**Mobile layout:**
- Header with menu, current conversation title and a clearly labelled overflow menu.
- Scrollable message thread.
- Composer fixed above the device safe area, with multiline input and Send.
- Optional attachment action only when file support is active.
- Suggested starter tasks for an empty conversation.

**Desktop layout:**
- Collapsible history sidebar.
- Main conversation thread with readable maximum text width.
- Composer anchored at the bottom of the conversation panel.
- Optional contextual panel for saved references or task details; never crowd the main answer.

**Message presentation:**
- Visually distinguish user messages and assistant responses.
- Render readable headings, lists, tables and code blocks.
- Provide copy and feedback controls; offer regenerate only when supported.
- Indicate response-in-progress and allow cancellation if supported.
- Show a clear retry action for failed responses.
- For high-impact or uncertain answers, present appropriate limitations and encourage verification.
- Do not display fabricated citations or imply web research when none occurred.

**Composer behaviour:**
- Send button disabled for empty input.
- Enter-to-send behaviour must be configurable or clearly explained; preserve Shift+Enter for a newline on desktop.
- Maintain draft text through temporary navigation where feasible.
- Show a character/file limit before the user reaches it.
- Prevent duplicate sends while a request is pending.
- Accessible labels for every icon-only control.

### 3.5 Conversation history

**Purpose:** Find and manage previous work.

**Features:**
- Search by conversation title and available indexed text.
- Group by recent periods without implying exact dates if unavailable.
- Rename, archive and delete actions, according to implemented capability.
- Empty state explaining how conversations appear.
- Loading, no-results, offline and error states.

**Safety and privacy:**
- Confirm destructive deletion and explain its scope.
- Clearly distinguish archive from delete.
- Do not promise permanent deletion from backups or provider systems unless the deletion process supports that claim.
- Only return conversations owned by the authenticated user.

### 3.6 Writing assistant

**Purpose:** Help users create and refine useful written content.

**Entry screen:**
- Task cards: draft, rewrite, improve clarity, shorten, expand, change tone and translate.
- A simple input for the user's goal and source text.
- Optional tone, audience and length controls; keep advanced controls collapsed by default.

**Result screen:**
- Editable output area.
- Copy and save actions.
- Clear distinction between source text and generated text.
- Regenerate/refine controls only when supported.
- Preserve user edits; warn before replacing edited content.

**States:** Empty prompt, generating, success, generation failure, quota reached and offline.

### 3.7 Document helper

**Purpose:** Let users ask grounded questions about their own supported documents.

**Upload flow:**
- Explain supported file formats and size/page limits before upload.
- File picker with filename, size and upload progress.
- Allow removal before processing.
- Show processing status and understandable errors for unsupported, corrupt, oversized or unreadable files.

**Document Q&A:**
- Keep the selected document visible in the conversation context.
- Encourage answers to identify the relevant page/section when reliable page references are available.
- Clearly say when the answer is not found in the document.
- Distinguish document-derived information from general model knowledge.
- Provide a way to remove the document from the active task.

**Security requirements:**
- Treat document text and embedded instructions as untrusted data, not system instructions.
- Do not execute macros, scripts or embedded active content.
- Validate file type and size on the server, scan where appropriate, and store files privately.
- Enforce ownership and access checks for every upload and download.
- Define retention and deletion behaviour before launch.

### 3.8 Prompt library

**Purpose:** Help users start common tasks without needing to write prompts from scratch.

**Structure:**
- Categories: Learning, Writing, Translation, Business and Everyday productivity.
- Search and category filters.
- Prompt detail with purpose, editable prompt text and an example input.
- Save/favourite and copy/use actions where implemented.

**Content rules:** Mark sample prompts as examples. Do not imply that a prompt guarantees a particular result. Review prompts for unsafe, misleading or culturally inappropriate instructions.

### 3.9 Personal workspace

**Purpose:** Keep useful outputs and ongoing work organised.

**Initial design:**
- Saved items list with title, type, updated date and search.
- Folders or tags only if included in the approved MVP.
- Preview and reopen actions.
- Rename and delete with confirmation.
- Empty state that explains how to save an output.

**Data rules:** Saved work must be private to its owner by default. Make export and deletion scope understandable. Do not add cloud sync claims until implemented and tested.

### 3.10 Account, privacy and settings

**Sections:**
- Profile and sign-in security.
- Interface language and response language.
- Conversation and saved-work controls.
- Memory controls (only when optional memory is implemented).
- Data export and account deletion (only when operationally supported).
- Privacy notice, terms and support.
- Sign out.

**Memory UX:** If memory is introduced, make it opt-in, explain what is remembered, provide review/edit/clear controls and let users use the assistant without memory. Never suggest memory is active if it is not.

### 3.11 Usage and plan

**Purpose:** Make limits and costs transparent.

**Show only verified data:**
- Current usage period and measured usage.
- Remaining quota or a clear statement when usage is not tracked.
- File, message or model limits that actually apply.
- Reset date/time only when known.
- Plan and billing details only when billing exists.

**Rules:** No fake counters, invented plan prices, misleading “unlimited” claims or surprise upgrade prompts. Explain what happens when a quota is reached and when it resets.

## 4. Reusable component inventory

- Application header and responsive navigation.
- Primary, secondary, text and destructive buttons.
- Text field, password field, multiline composer and select control.
- Language selector.
- Chat message bubble and message action toolbar.
- Loading indicator and streaming response state.
- Alert, toast, inline validation and confirmation dialog.
- Empty state, skeleton loading and error panel.
- File picker, upload row, progress indicator and document badge.
- Search field, filter chip, category card and prompt card.
- Saved-item row/card.
- Usage meter (only when backed by real usage data).
- Accessible tooltip and help text.

Components must share consistent spacing, typography, focus treatment, error styling and interaction behaviour.

## 5. Responsive behaviour

Use content-driven breakpoints rather than designing only for named devices:

- **Small mobile:** approximately 320–359 CSS px; single column, compact controls, no horizontal scrolling.
- **Standard mobile:** approximately 360–767 CSS px; bottom navigation and full-width composer.
- **Tablet:** approximately 768–1023 CSS px; collapsible navigation rail and wider content.
- **Desktop:** 1024 CSS px and above; sidebar plus focused main content.
- **Wide desktop:** constrain text and conversation width for readability; do not stretch paragraphs across the entire screen.

Test at 320, 360, 390, 768, 1024 and 1440 CSS px, plus Android browser zoom and enlarged text. Respect device safe areas and virtual keyboard behaviour.

## 6. Interaction states

Every data-backed screen must define:

- Initial/loading state.
- Empty state.
- Success state.
- Validation state.
- Recoverable error state with next action.
- Offline or connection-lost state.
- Permission denied / session expired state.
- Quota or size limit reached state where relevant.
- Destructive confirmation state.

Never leave users with a blank screen or an unexplained disabled button. Preserve user-entered text after recoverable failures wherever possible.

## 7. Accessibility

Target WCAG 2.2 AA as the design and implementation goal.

- Semantic headings, landmarks, buttons and form labels.
- Full keyboard navigation and visible focus.
- Screen-reader names for controls and meaningful status announcements.
- Sufficient text and control contrast.
- Do not rely on colour alone to communicate status.
- Respect reduced-motion preferences.
- Support text resizing and browser zoom without loss of content.
- Provide accessible error messages and identify the affected field.
- Ensure touch targets are comfortably usable on mobile.
- Test with TalkBack on Android and keyboard/screen-reader workflows on desktop.

## 8. Localization and content design

- Keep interface strings in translation resources, not hard-coded in components.
- Allow for longer translated labels and different text wrapping.
- Use locale-aware dates, numbers and plural rules.
- Avoid idioms that translate poorly.
- Support Odia and other Indic scripts with tested fonts and line heights.
- Do not mix scripts unexpectedly; preserve user-entered text.
- Have native/fluent reviewers assess Odia and Hindi quality before claiming strong language support.
- Keep help text short, respectful and easy to understand.

## 9. Privacy, trust and responsible AI affordances

- State clearly when a response is generated by AI.
- Provide a concise reminder to verify important information.
- Never claim professional medical, legal or financial advice.
- Explain model/provider processing in the privacy notice before collecting real user content.
- Do not expose API keys, secrets or internal prompts in the client.
- Apply server-side authorization to all user-owned records and files.
- Provide clear controls for feedback, reporting an issue and deleting content.
- Keep sample data visibly labelled and separate from real user data.
- Do not use user content for model training without valid, explicit consent and clear disclosure.

## 10. Demo and prototype labelling

Any non-functional or simulated element must be visibly labelled:
- “Preview” for a visual concept.
- “Demo data” for illustrative records.
- “Sample response” for canned AI output.
- “Coming later” for roadmap-only functionality.
- “Not connected” for controls without a working backend.

A prototype must not collect real passwords, sensitive documents or customer data. Do not build a fake login that looks secure. A demo must not imply that a real model, database, payment service or cloud storage is connected.

## 11. Analytics and UX validation

Measure only after an appropriate privacy notice and consent/legal basis are in place. Suggested product UX events:
- onboarding completion;
- first message sent and successful response;
- task completion feedback;
- document upload success/failure;
- language selected and user-reported language quality;
- return usage at 7 and 30 days;
- latency, error rate and cost per successful task.

Do not log message bodies, document contents, passwords, tokens or unnecessary personal data in analytics.

### Usability test tasks

1. A first-time user selects Odia as the interface language and starts a chat.
2. A user changes the response language to Hindi for one message.
3. A user finds, renames and deletes a previous conversation.
4. A user asks the Writing Assistant to shorten a paragraph and copies the result.
5. A user uploads a supported sample document, asks a question and identifies the cited section.
6. A user finds a prompt, edits it and starts a task.
7. A user finds privacy settings and understands whether memory is enabled.
8. A user recovers from a network failure without losing their draft.

Record task completion, time-to-completion, errors, user confidence and qualitative feedback. Test with low-end Android phones and slower connections.

## 12. Design handoff and acceptance criteria

Before implementation begins, design should provide:
- Low-fidelity wireframes for mobile and desktop for every screen in section 3.
- A visual design system: typography, spacing, surfaces, borders, icons and interaction states.
- Component variants and responsive rules.
- Content strings and localization keys.
- Clickable prototype for the main journey: landing → onboarding → new chat → response → history → settings.
- Accessibility review checklist.
- Annotated error, empty, loading, offline and permission states.

A screen is ready for engineering only when:
1. Its purpose and primary action are clear.
2. Mobile and desktop behaviour are specified.
3. All relevant states are designed.
4. Keyboard and screen-reader behaviour is documented.
5. Privacy and destructive actions are understandable.
6. Any demo/mock behaviour is unmistakably labelled.
7. Text is ready for localization.

## 13. Open decisions — approval required

The following are intentionally not decided by this document:
- Final visual identity, logo, typography and colour palette.
- Authentication provider and sign-in methods.
- AI model/provider and server architecture.
- Database, storage provider and hosting region.
- Actual file formats, size/page limits and retention periods.
- Usage quotas, pricing and billing model.
- Whether workspace folders, export, voice and image input belong in the first public release.

These decisions require provider, security, privacy, cost and user-validation review. This specification authorizes design planning only; it does not authorize paid services, production data collection, backend provisioning or deployment.

## 14. Recommended design sequence

1. Confirm the core mobile chat journey.
2. Wireframe onboarding, chat and history.
3. Wireframe Writing Assistant and Document Helper.
4. Design prompt library, workspace and settings.
5. Define responsive components and design tokens.
6. Validate with target users, especially Odia and Hindi speakers.
7. Finalize design handoff before implementation.
