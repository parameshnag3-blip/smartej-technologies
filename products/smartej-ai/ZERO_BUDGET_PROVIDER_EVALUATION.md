# SMARTEJ AI — Zero-Budget AI Provider Evaluation

**Status:** Research note; no provider selected  
**Budget rule:** ₹0 spending. No paid credits, subscription, cloud deployment or API activation is authorized.  
**Scope:** Desktop/mobile-friendly research and planning only. This document complements the product vision and UI/UX specification.

## 1. Executive decision

Do not connect a live AI provider yet.

The safest next step under the current ₹0 rule is to build and validate the user experience with clearly labelled sample responses, while preparing a repeatable evaluation set for English, Hindi and Odia. A sample-response prototype is not a functioning AI assistant and must never be marketed as live AI.

A free API tier is not a dependable production foundation. Free access can be rate-limited, changed, suspended or unavailable, and its data-handling terms must be reviewed before any real user content is sent.

## 2. Current public free-access evidence

The following is a snapshot of public provider documentation reviewed on 21 December 2026. Terms and limits can change; re-check official pages immediately before any experiment. “Free” means the provider currently advertises a no-charge route under stated limits; it does not mean unlimited, private by default, production-ready or guaranteed to remain free.

| Candidate | Public free-access evidence | Important limits / cautions | Current decision |
|---|---|---|---|
| OpenRouter free model variants | Its free-model collection lists models with $0 input/output model pricing; the free plan advertises API access and a limited free model catalogue. | Free models are rate-limited; the pricing page lists 50 requests/day. Model availability and quality can change. Free plan does not list advanced budget controls. Provider-level data policies vary by model/provider. | Candidate for a later, controlled synthetic-prompt experiment only. Not approved for integration. |
| Hugging Face Inference Providers | Current pricing documentation says Free users receive no included monthly Inference Provider credits; use requires purchased credits or a paid plan. | Therefore not a dependable ₹0 API option for a Free account under the current published pricing. | Do not use for this zero-budget phase. |
| Self-hosted open model | Open model weights may be available to run on hardware the company already owns. | Compute, RAM, storage, electricity, speed and setup are constraints. No suitable company-owned inference server has been approved or verified. Model licences and redistribution terms need review. | Research only; do not assume phone can host a useful production model. |
| Static demo / sample responses | Can be built without AI inference or provider API calls. | Not real AI; must label every simulated response and never accept sensitive real documents/passwords. | Recommended for ₹0 UX validation. |

### Official references

- OpenRouter free models: https://openrouter.ai/collections/free-models
- OpenRouter pricing: https://openrouter.ai/pricing
- OpenRouter FAQ and free-model limits: https://openrouter.ai/docs/faq
- Hugging Face Inference Providers pricing: https://huggingface.co/docs/inference-providers/main/pricing
- Hugging Face Inference Providers overview: https://huggingface.co/docs/inference-providers/index

This snapshot is not a complete market survey. Other providers, including direct model vendors, require a fresh official-documentation review before they can be called zero-cost candidates. No claim is made here about their current free quotas.

## 3. Provider selection criteria

Score each candidate from 1 (poor / unknown) to 5 (strong), but do not score a category until evidence exists.

| Criterion | Weight | Evidence required |
|---|---:|---|
| Odia response quality | 20% | Native/fluent reviewer ratings on the same prompt set; accuracy, naturalness, script quality and instruction following. |
| Hindi response quality | 10% | Reviewer ratings on the same tasks and difficulty levels. |
| English response quality | 10% | Accuracy, clarity, instruction following and consistency. |
| Data handling and privacy | 20% | Official retention, training use, subprocessors, opt-out, deletion, region and contractual terms. |
| Cost predictability | 15% | Written free quota, rate limits, billing behaviour, overage controls and ability to disable paid use. |
| Reliability and latency | 10% | Repeated tests across different times; uptime/SLA only if contractually documented. |
| API and portability | 10% | Stable API, documented limits, streaming, error handling and ability to switch providers. |
| Licence and operational fit | 5% | Model licence, permitted use, commercial terms and operational requirements. |

**Hard gates:** no real user content until privacy terms are acceptable; no provider integration if a request can silently create a bill; no production selection based only on benchmark scores or a short demo.

## 4. Language evaluation plan

Create a fixed, synthetic test set with at least 30 tasks per language before comparing models. Use equivalent task intent across languages, not literal translations alone.

Suggested task groups:
1. Simple factual explanation with uncertainty handling.
2. Step-by-step learning for a beginner.
3. Rewrite a short message while preserving meaning.
4. Translate between Odia, Hindi and English.
5. Summarize a short supplied passage without inventing facts.
6. Explain a simple table or structured text.
7. Follow multi-part instructions.
8. Say “I do not know” when the supplied material does not support an answer.

For Odia, reviewers should check:
- correct Odia script and spelling;
- natural, everyday phrasing;
- grammar and respectful tone;
- no unwanted switch into Hindi;
- correct preservation of names, numbers and technical terms;
- whether the answer is understandable to a beginner.

Use two independent reviewers for language quality where possible. Keep test prompts synthetic and free of personal information. Store the prompt set and scoring sheet in the repository; do not send private customer documents to public model playgrounds.

## 5. Evaluation scoring sheet

For each answer, record:

| Field | Values |
|---|---|
| Provider and exact model ID | Exact version/name and date |
| Language | English / Hindi / Odia |
| Task ID | Stable test-set identifier |
| Correctness | 1–5 |
| Instruction following | 1–5 |
| Language naturalness | 1–5 |
| Unsupported claims | 0 none / 1 present |
| Privacy/data concern | Yes / No / Unknown |
| Latency | Measured seconds, if tested |
| Error or rate-limit | Exact observed result |
| Reviewer note | Short explanation |

Do not combine scores from different model versions or dates without recording the change. A model with a high average score must still fail if it invents sources, mishandles private data or has unacceptable Odia output.

## 6. ₹0 prototype plan

### Allowed now
- Build static responsive screens and navigation using existing repository and free local tools.
- Use clearly labelled sample conversation content.
- Test layout, accessibility, navigation, language selector and empty/error states.
- Create synthetic language test prompts and manual review sheets.
- Document provider options and security requirements.
- Use GitHub for source control and documentation.

### Not allowed without fresh approval
- Buying API credits or subscriptions.
- Enabling paid usage, automatic top-ups or a payment method.
- Deploying a paid backend, database, storage or hosting service.
- Sending real user messages, identity details or documents to an external AI provider.
- Claiming that mock output is real AI.
- Publishing a production service or collecting customer data.

### Prototype labelling

Display this notice in any non-live prototype:

> **Prototype preview:** This version uses sample responses. It is not connected to a live AI model. Do not enter passwords, personal information or private documents.

## 7. Security requirements before any API experiment

- Keep provider API keys on a trusted server, never in browser JavaScript, HTML, Git history or a public repository.
- Use a dedicated test key with the smallest possible permissions and no paid balance/payment method where the provider supports that.
- Confirm whether requests can be billed, what happens after free quota, and how to disable paid usage.
- Set strict request, token and file limits.
- Use only synthetic test prompts.
- Review provider privacy, retention, training and subprocessors.
- Log request metadata only; do not log message contents or secrets.
- Add server-side rate limiting and abuse protection before exposing an endpoint.
- Provide a provider switch/adapter so the product is not locked to one vendor.
- Stop the test immediately if unexpected billing or unclear data handling appears.

## 8. Recommendation and next milestone

**Recommendation:** Continue with a static, clearly labelled SMARTEJ AI prototype and prepare the English/Hindi/Odia evaluation set. Keep OpenRouter free variants as a possible later test candidate, not a selected provider. Current Hugging Face free-user pricing does not support treating its hosted Inference Providers as a no-cost option.

**Next milestone:** Create the synthetic 30-task-per-language test set and reviewer scorecard, then complete mobile UI wireframe planning. Do not create API keys or activate provider services in this phase.

## 9. Approval gate

A live provider experiment may begin only after all of the following are true:
1. The user explicitly approves the exact provider and model.
2. The official free quota and billing behaviour are rechecked.
3. The test cannot incur a charge or automatic top-up.
4. Data retention and training terms are reviewed.
5. Only synthetic prompts are used.
6. The experiment has a documented stop condition.

Until then, status remains **research only — ₹0 spending — no provider selected**.
