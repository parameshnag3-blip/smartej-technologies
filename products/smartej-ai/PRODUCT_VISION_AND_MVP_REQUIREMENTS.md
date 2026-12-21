# SMARTEJ AI — Product Vision and MVP Requirements

**Document type:** Product requirements / planning baseline  
**Status:** Proposed MVP scope; not yet implemented  
**Product:** SMARTEJ AI  
**Company:** SMARTEJ TECHNOLOGIES  
**Initial market:** India, with a path to global users  
**Primary experience:** Multilingual personal AI assistant on the web  
**Product principle:** Build one dependable product first; expand the wider product ecosystem later.

## 1. Product vision

SMARTEJ AI is intended to be a practical personal AI assistant that helps people understand information, write, learn, work with documents, and organize everyday tasks. It should feel simple to use while being built on a secure, scalable service architecture.

The initial product should not claim to be a new foundation model or promise that it is better than every competitor. Its value should come from a useful India-first experience, strong multilingual support, clear workflows, responsible AI use, and reliable product quality.

## 2. Target users and initial jobs-to-be-done

### Initial user groups
- Individuals who need help writing, learning, translating, and understanding information.
- Students and self-learners who need explanations and document assistance.
- Small-business owners and workers who need everyday writing and information support.
- Users who prefer to communicate in Indian languages rather than English alone.

### Jobs the product should help with
- Ask questions and receive useful explanations.
- Draft, rewrite, summarize, and translate text.
- Understand uploaded documents and ask questions about their contents.
- Save and revisit useful conversations and work.
- Get help in a familiar language with a clear language switch.

The MVP must not be marketed as a substitute for professional medical, legal, financial, or other regulated advice.

## 3. Language strategy

Plan the interface and language handling for:
- English
- Hindi
- Odia
- Tamil
- Telugu
- Bengali
- Marathi
- Gujarati

MVP launch quality gate: English and Hindi interface/content flows must be checked end-to-end, with Odia prioritized as a key differentiating language. Tamil, Telugu, Bengali, Marathi, and Gujarati should be added through a tested localization process, not machine-translated UI shipped without review.

The assistant may support additional languages through the selected model provider, but actual quality must be measured and described honestly. Never label a language fully supported until core prompts, UI, errors, document workflows, and safety messages have been reviewed.

## 4. MVP scope — build in stages

### MVP 1: dependable assistant foundation
- Responsive web app designed for mobile and desktop.
- Sign-up/sign-in through a trusted authentication provider; invitation-only admin access remains separate from customer accounts.
- New conversation, conversation history, rename, and delete.
- Text chat with streaming or clear progress feedback.
- Language selector and language-aware responses.
- Basic assistant instructions for concise, detailed, translation, and explanation tasks.
- Feedback/report response control.
- Clear usage limits and graceful error handling.

### MVP 2: practical productivity tools
- AI Writing Assistant: draft, rewrite, summarize, correct, and change tone.
- Translation and explanation workflows for supported languages.
- Document Helper: upload supported PDF, DOCX, and TXT files; extract text safely; ask questions grounded in the uploaded document.
- Prompt Library with searchable, categorized templates.
- Personal Workspace to organize saved outputs and useful conversations.

### MVP 3: personalization and richer interaction
- Optional user-controlled memory, with clear visibility and delete controls.
- Task planning and reminders only after notification and scheduling permissions are designed.
- Image understanding after safe upload, moderation, size, and cost controls are in place.
- Voice input/output after accessibility, language quality, privacy, and usage costs are validated.
- Coding assistance as a later capability with safe code handling and no execution of untrusted code on production servers.

MVP 1 should be completed and tested before expanding to later stages. Do not build all features at once.

## 5. Core user journeys

### Journey A — first conversation
1. User opens the public product page.
2. User sees a clear explanation of what SMARTEJ AI can and cannot do.
3. User creates an account or signs in.
4. User selects a preferred language.
5. User starts a conversation and receives an answer.
6. User can rename, revisit, or delete the conversation.

### Journey B — writing help
1. User chooses Writing Assistant.
2. User selects task type and output language.
3. User enters notes or a rough draft.
4. Assistant returns a draft with an option to refine it.
5. User copies or saves the result.

### Journey C — document help
1. User uploads an allowed document type.
2. App validates file type, size, and safety.
3. App extracts text in a controlled server-side process.
4. User asks a question about the document.
5. The answer identifies when information is not present or uncertain.
6. User can delete the uploaded file and related extracted content according to the retention policy.

## 6. Product experience and key screens

- Public landing page: value proposition, supported languages, privacy summary, limitations, pricing/usage explanation, sign-in.
- Chat workspace: conversation list, message composer, language selector, response state, feedback.
- Writing Assistant: task selector, source text, language/tone controls, generated output.
- Document Helper: upload status, document list, question area, source-grounded answer.
- Prompt Library: categories, search, preview, save.
- Personal Workspace: saved outputs and organized conversations.
- Account & Privacy: profile, language preference, data export/deletion, memory settings, session management.
- Usage & Plan: usage consumption and limits; paid checkout stays disabled until pricing, tax, payment provider, refunds, and support are ready.

## 7. Differentiation and positioning

Potential differentiators to validate with real users:
- India-first multilingual UX, with careful Odia support.
- Language selection available throughout core workflows.
- Simple document and writing workflows rather than a confusing collection of disconnected tools.
- Transparent usage limits and understandable privacy controls.
- Mobile-first design for users who primarily use phones.
- A coherent workspace that brings chat, writing, documents, and saved work together.

These are hypotheses, not proven competitive advantages. Validate through user interviews, task testing, retention, answer-quality reviews, and operating-cost measurement.

## 8. Technical architecture principles

The production product requires more than a static website:
- Web frontend with responsive accessible components.
- Trusted backend/API that authenticates users and enforces ownership and quotas.
- Database for user profiles, conversations, messages, usage events, and saved workspace items.
- Private file storage for uploads with authorization and lifecycle deletion.
- Server-side AI provider adapter so model vendors can be evaluated or changed without exposing keys to browsers.
- Background processing for document extraction and other long-running tasks.
- Monitoring, audit events for sensitive operations, backups, and incident response.

Provider choice is intentionally open. Supabase is a provisional candidate from the company backend evaluation, not an approved production commitment. Compare providers and AI model APIs on total cost, quality in Indian languages, latency in India, data processing, retention, reliability, and exit options before choosing.

## 9. Security, privacy, and responsible AI requirements

- Never put model API keys, database passwords, or service-role credentials in browser code or a public repository.
- Enforce authentication, user ownership, authorization, and usage quotas on the server.
- Keep uploaded documents private; use short-lived access links where required.
- Validate file type by content as well as extension, limit file size/pages, and reject unsupported or dangerous files.
- Protect against prompt injection in uploaded documents; treat document text as untrusted content, not system instructions.
- Do not let document content override system or developer rules or access other users' data.
- Define retention and deletion for chats, files, extracted text, logs, and backups before launch.
- Clearly explain whether an external AI provider processes prompts/files and what its retention terms are; do not make unsupported privacy promises.
- Provide reporting and moderation controls, abuse prevention, and a process for harmful or incorrect outputs.
- Avoid guaranteed accuracy claims. Make uncertainty visible and encourage verification for consequential decisions.
- Do not train on user content unless a clear, valid, opt-in policy and provider arrangement explicitly permit it.

## 10. Cost and sustainability controls

The product must be designed for a low-cost pilot without promising unlimited free AI:
- Set per-user daily/monthly quotas and model-specific limits.
- Limit input/output tokens and document size/pages.
- Use cheaper models for routine tasks only after quality evaluation.
- Add request throttling, abuse detection, and budget alerts.
- Cache only where safe and privacy-compatible.
- Track cost per active user and cost per successful task.
- Keep payment processing inactive until commercial terms and compliance are approved.
- Establish a hard monthly spending ceiling before enabling any paid infrastructure or AI provider.

A ₹0 prototype may demonstrate UI and mock flows, but a real AI service normally incurs model/API and hosting costs. Never represent a mock response as a real AI answer.

## 11. MVP success measures

Measure the product with privacy-conscious aggregate analytics:
- First-conversation completion rate.
- Successful task completion for writing and explanation workflows.
- Returning users over 7 and 30 days.
- User-rated answer helpfulness and language quality.
- Document question answer quality against a reviewed test set.
- Error rate, response latency, and availability.
- Cost per successful task and per active user.
- Deletion and support requests completed within the published policy.

Do not optimize only for message volume. The primary signal is whether users complete useful tasks and return.

## 12. Validation before implementation

Conduct a small discovery and usability cycle:
1. Interview a small, diverse set of intended users about their language and task needs.
2. Test sample tasks in English, Hindi, and Odia.
3. Build a reviewed evaluation set for factuality, translation quality, document grounding, and refusal behavior.
4. Compare a small number of AI providers/models using the same prompts and scoring rubric.
5. Estimate cost under low, expected, and high usage.
6. Confirm data processing, retention, and deletion terms.
7. Revise the MVP based on evidence.

No public launch claims should be made from internal demos alone.

## 13. Delivery roadmap

### Stage 0 — product definition
- Approve the product vision and MVP boundaries.
- Finalize initial user journeys and screen wireframes.
- Create language quality and AI evaluation criteria.
- Compare backend and model providers with cost estimates.

### Stage 1 — prototype
- Build responsive UI with clearly labelled mock/demo responses.
- Validate navigation and workflows on mobile and desktop.
- Do not collect real documents or imply live AI integration.

### Stage 2 — controlled technical pilot
- Configure approved authentication, database, storage, and server-side AI integration.
- Use synthetic/test accounts first.
- Add quotas, logging, deletion, security tests, and budget alerts.
- Invite a small pilot group only after review.

### Stage 3 — public MVP
- Launch only the verified features and languages.
- Publish privacy, terms, usage limits, support, and known limitations.
- Monitor quality, cost, abuse, and reliability.
- Expand features only after evidence supports them.

## 14. Decisions intentionally left open

These require research or explicit approval before implementation:
- AI model/provider and fallback strategy.
- Backend hosting/provider and region.
- Monthly infrastructure and AI spend ceiling.
- Exact free-tier quotas and any paid plans.
- Data retention periods and external-provider processing terms.
- Initial pilot size and launch date.

## 15. Immediate next deliverables

1. User journey and mobile-first screen specification.
2. AI provider evaluation matrix focused on Indian-language quality, privacy, latency, and cost.
3. Data model and API design for conversations, messages, usage, and saved workspace.
4. Test and evaluation set for English, Hindi, and Odia.
5. Clickable/static prototype clearly marked as a demo.

**Release rule:** Do not provision paid services, expose API keys, upload real customer documents, or activate public AI usage without explicit approval and a reviewed cost/security plan.
