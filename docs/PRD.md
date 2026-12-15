# Tether PRD

Dec 13, 2026 · @Ishan

## Summary

**Tether turns the concepts you didn't know in a coffee chat into ones you can confidently discuss in your next one.**

After a chat, the user records a guided 1–2 minute voice memo or pastes a transcript. Tether pulls out the unfamiliar concepts and places each one in context: what it belongs to, what it's an alternative to, why it came up, and how it relates to the user's own experience. The user explains each concept back, gets graded, and reviews it over the following two weeks.

Tether is a product rather than a prompt because of two things. It keeps a **record of what each user knows**, built from their resume and every chat. And it **comes to the user** with reviews and pre-chat briefs instead of waiting to be asked.

## Users and problem

**Primary users:** Waterloo students doing co-op networking coffee chats, especially technical ones. The first user is the builder; the user test adds 5–10 classmates.

**The problem:** people mention concepts, companies and tools the student doesn't know. Looking them up afterward gives an isolated definition that fades and can't support a conversation. Knowing a definition lets you recognize a term. Discussing it needs to know where it sits: what it belongs to, what it competes with, and how it relates to what you already know.

**Current workarounds and where they fall short:**

| Workaround | Where it falls short |
| --- | --- |
| Google or ChatGPT after the chat | Isolated definition, no memory of what you learned, no follow-up |
| Claude with an Obsidian connector | Reactive: works only when you remember to prompt it, and keeps no record of what you know |
| Obsidian related-notes plugins (e.g. Smart Connections) | Links by text similarity only, only to notes you wrote, and needs an existing vault |
| Flashcards (Anki) | Manual, and loses the context of the conversation |

## Goals and success metrics

**Headline metric:** two weeks after a chat, a user can explain a concept without looking it up: what it is, what it's an alternative to, and how it relates to them.

| Metric | Definition | Source | Starting target |
| --- | --- | --- | --- |
| Flag accuracy | % of flagged concepts the user keeps (doesn't untick) | Review step | 60% or more |
| Connection quality | % of connections rated 👍 | Rating on each connection | 50% or more |
| Retention | Explain-back score on day 0 vs day 7 and day 14 | Reviews table | Day 14 above day 0 |
| Engagement | % of users who log a second chat within 2 weeks; % of due reviews completed | Conversations and reviews tables | 60% or more |
| Used in conversation | User reports using a learned concept in a later chat | Two-week check-in | At least half of testers |

Targets are starting points, to be revisited after the first golden-set run.

**Product goals for v1:**

- A working, demoable core loop by Dec 22
- 5–10 real users in January, with two weeks of usage data
- A case study with real numbers and 2–3 decisions that users changed

## Scope

v1 ships in two phases: the core loop by Dec 22, then the features that come to the user by Jan 6.

**Phase 1: core loop (by Dec 22)**

- Sign-in and onboarding with a resume or LinkedIn PDF (required) and a course list (optional)
- Capture: guided voice memo or pasted transcript/notes
- AI pipeline: extract, check familiarity, user review, enrich, grade
- Concept page with explanation and the four kinds of connections
- Explain-back with grading
- Review schedule and a "Due today" list
- 👍/👎 on connections, event logging, golden set and scoring script
- Mobile-friendly layout and home-screen install

**Phase 2: comes to you (by Jan 6)**

- Manual pre-chat brief
- Email review reminders
- GitHub and personal website as extra profile sources
- 2-minute familiarity calibration
- Manual "same as" merge button
- Push notifications

**Later (v1.1+)**

- Obsidian import as a knowledge source, and export of notes into a vault
- Google Calendar integration for automatic pre-chat briefs
- Detecting when a concept is used correctly in a later transcript
- Mock conversation practice
- Knowledge map visual
- Shared concept catalog and concept packs
- Web search for grounded explanations with source links

**Out of scope**

- Live or in-call mode
- Recording or uploading full conversations
- Native mobile app
- Granola, Otter or other notetaker integrations
- Note apps other than Obsidian

## User flows

Seven flows make up v1. The first five are Phase 1; reviews by email and the pre-chat brief are Phase 2.

**1. Onboarding (about 3 minutes)**

1. Sign in.
2. Upload a resume or LinkedIn "Save to PDF" export. This is the only required step.
3. Optionally paste completed courses and write one line on goals (e.g. "product and FDE roles").
4. Tether extracts anchors (experiences, projects, courses, skills) and shows them as a list the user can delete from.
5. Later, "Improve your profile" prompts ask for GitHub, a personal website and calibration (Phase 2).

**2. Capture a conversation**

1. Tap "New chat" and pick **Record a memo** or **Paste a transcript or notes**.
2. Optional fields: person's name, company, role, date.
3. Memo path: the screen shows one prompt at a time while recording:
   - Who did you talk to, and what do they work on?
   - What came up that you didn't know?
   - What did they say about it, or why did it come up?
   - Anything you want to dig into?
4. Paste path: a one-line hint ("Use Otter, Granola or Meet transcripts") and a reminder to tell the other person you're taking notes.
5. Submit. A progress screen shows "Transcribing → Finding concepts → Checking what you know" (about 10–20 seconds).

**3. Review the concepts**

1. Up to 5 concepts appear, pre-ticked, each with a one-line "why it came up."
2. Each shows a label: **new** or **seen before**.
3. The user unticks anything they already know. Unticked concepts are saved to the profile as known, so they are never flagged again.
4. Confirm. Concept pages fill in over about 10–20 seconds.

**4. Concept page**

- A plain explanation (3 sentences or fewer)
- **Belongs to:** the bigger idea it's part of
- **Alternative to:** what it competes with or gets confused with
- **Why it came up:** from this conversation, with who said it
- **Relates to you:** 1–2 links to the user's anchors or past concepts, each with a one-line reason
- **A question you could ask** about it next time
- 👍/👎 on each connection

**5. Explain it back**

1. Before reading the page, the user is asked to write 1–2 sentences on what they think it means. This step can be skipped.
2. After reading, the user explains it in their own words (text in v1).
3. Tether grades it on four points: what it is, what it's an alternative to, why it matters, and how it relates to them. It shows which points are missing.

**6. Reviews**

1. The home screen shows "Due today" with a count.
2. Each review is a short explain-back with no page visible, then the grade and the page.
3. Phase 2: an email digest when reviews are due, linking straight to the review.

**7. Pre-chat brief (Phase 2)**

1. Tap "Prep for a chat" and enter name, company and role, optionally pasting their LinkedIn "About" text.
2. In about 15 seconds the brief shows: learned concepts likely to come up, ones still shaky (with a 30-second refresher), and two questions to ask.

## Architecture and stack

Tether is one Next.js app on Vercel that talks to Supabase for data, OpenAI for AI and Resend for email.

*Diagram: One Next.js app connects the user to three services (system architecture · 1 app, 3 services)*

The API routes hold all pipeline logic; the UI never calls OpenAI directly.

- **Language:** TypeScript end to end, one repo, one deploy.
- **No job queue in v1.** Long work is split into separate requests with status saved in the database. Add a queue (e.g. Inngest) only if requests start timing out.
- **AI provider:** OpenAI, using existing credits, behind one helper function so the provider can change later.
- **Install:** a web app manifest on day one so users can add Tether to their home screen; push notifications come last.

## Data model

All data lives in Supabase Postgres, one row set per user, protected by row-level security on `user_id`. Embedding columns use pgvector.

| Table | Key fields | Purpose |
| --- | --- | --- |
| users | id, email, name, goals | Account and the one-line goal used to rank concepts |
| sources | id, user\_id, type (resume, linkedin\_pdf, courses, github, website, calibration), raw\_text, status | Every input to the profile |
| anchors | id, user\_id, source\_id, kind (experience, project, course, skill, known\_term), title, summary, embedding | Things the user knows or has done; what new concepts connect to |
| conversations | id, user\_id, input\_type (memo, transcript, notes), raw\_text, person\_name, company, role, happened\_at, pipeline\_status | Each coffee chat |
| concepts | id, user\_id, canonical\_name, aliases, definition\_line, explanation, ask\_question, embedding, state (new, learning, solid), times\_heard, review\_step, next\_review\_at | Each concept the user has met; the core of the knowledge record |
| mentions | id, concept\_id, conversation\_id, why\_it\_came\_up, quote, familiarity (known, seen, new), kept | A concept appearing in one conversation |
| connections | id, concept\_id, type (belongs\_to, alternative\_to, relates\_to\_you), target\_concept\_id, target\_anchor\_id, target\_label, reason, rating | Typed links with a one-line reason |
| reviews | id, concept\_id, attempt\_text, rubric\_scores, total\_score, missing, created\_at | Each explain-back and its grade |
| merges | id, user\_id, kept\_concept\_id, merged\_concept\_id, method (alias, similarity, ai\_check, manual) | Log of concept merges |
| briefs | id, user\_id, person\_name, company, role, context\_text, content | Pre-chat briefs (Phase 2) |
| events | id, user\_id, name, props, created\_at | Product analytics for the metrics |

Rules:

- Voice memo audio is deleted after transcription; only the text is kept.
- A user can delete any conversation, which removes its mentions but keeps concepts that appear elsewhere.
- Concepts are per user in v1. `canonical_name` is stored so a shared catalog can be added later.

## AI pipeline

The pipeline is a fixed sequence of steps, each returning JSON in a fixed schema. It is split into separate requests so no serverless function times out, and each step's status is saved on the conversation so the UI can show progress.

1. **Transcribe** (memo only). Audio in, text out, using OpenAI transcription.
2. **Extract** (small model). Input: the text, its type (memo or transcript) and the user's goals. Output: up to 8 candidates, each with `name`, `canonical_name`, `aliases`, `why_it_came_up`, `quote` and `importance` (1–3). Resolves fuzzy mentions ("something like CDC" → Change Data Capture). Memos and transcripts use separate prompts.
3. **Check familiarity** (embeddings + small model). Each candidate is matched against the user's concepts (see Concept matching) and their top anchors by similarity. A short AI judgment labels it known, seen or new with a reason. Candidates are ranked by importance, times heard and relevance to the user's goals; the top 5 non-known ones go to review.
4. **User review** (no AI). The user unticks what they know. Unticked items become `known_term` anchors.
5. **Enrich** (stronger model, one request per concept, run in parallel). Input: the concept, why it came up, the user's top 5 matching anchors and related existing concepts. Output: explanation (3 sentences or fewer), `belongs_to`, `alternative_to` (1–2), `relates_to_you` (1–2, each must cite an anchor or concept id), and a question to ask.
6. **Grade** (stronger model, on demand). Input: the user's explanation and the concept record. Output: a 0/1 score for each of the four points (what it is, alternative, why it matters, link to you), the missing points, and one line of feedback.

Engineering rules:

- Every LLM call goes through one helper function, so switching providers is a one-file change.
- Prompts live in the repo with a version number; each pipeline run stores the prompt versions it used.
- A step that fails retries once, then shows the user a retry button.
- Request 1 = transcribe + extract + check familiarity. Request 2..n = one enrich per kept concept. Grading is its own request.

## Concept matching

A new candidate is matched to an existing concept in three passes, cheapest first, so "k8s" and "Kubernetes" are one concept.

1. **Name and alias match.** Lowercased, trimmed `canonical_name` or any alias equals an existing name or alias → same concept.
2. **Similarity match.** Embed "name: one-line definition" and compare to the user's concepts. At or above a high threshold → same concept. Below a low threshold → new concept.
3. **AI check** for the band in between: a small-model yes/no on "Is X the same concept as Y?" with both definitions.

Starting thresholds are 0.90 (same) and 0.80 (new), to be tuned on the golden set. On a match, the new name is added to aliases and `times_heard` goes up by one. Every merge is written to the `merges` table with its method. Phase 2 adds a manual "same as…" button on the concept page.

Known risk: close relatives (Kafka and Kafka Streams) can be wrongly merged. The AI check prompt explicitly treats a sub-tool or variant as a different concept.

## Reviews and notifications

Reviews follow fixed intervals of 1, 3, 7 and 14 days, adjusted by the explain-back score out of 4.

| Score | What happens |
| --- | --- |
| 3–4 (strong) | Move to the next interval |
| 2 | Repeat the same interval |
| 0–1 (weak) | Back to the 1-day interval |

A concept becomes **solid** after two strong explain-backs in a row at least 7 days apart. Solid concepts leave the review queue but stay in the record and feed future connections.

**Delivery:**

- **Phase 1:** a "Due today" list on the home screen.
- **Phase 2:** an email digest when at least one review is due, sent once a day via Resend, linking straight to the review. Push notifications for users who install Tether to their home screen are built last.

**Pre-chat brief (Phase 2):** a manual "Prep for a chat" form calls one brief generator. Google Calendar detection in v1.1 calls the same generator.

## Evaluation

Quality is measured three ways: a golden set while building, logged metrics during the user test, and a check-in after two weeks.

**Golden set (Phase 1, Dec 20)**

- 5 inputs: 2 public podcast or interview clips, 2 of the builder's own memos, 1 of the builder's own transcripts.
- Each labeled by hand with the concepts that should be extracted and, for the builder's profile, whether each is known or new.
- A script (`npm run eval`) runs extraction and familiarity on all 5 and prints extraction recall and flag accuracy.
- Run it after every prompt change. Save results with the date and prompt version, so the case study can show the before and after.

**Logged metrics (user test)**

Every metric in Goals and success metrics comes from the `events`, `mentions`, `connections` and `reviews` tables. Key events: `onboarding_completed`, `conversation_submitted`, `concept_unticked`, `connection_rated`, `explain_back_submitted`, `review_completed`, `brief_generated`, `email_opened`.

**Two-week check-in**

Asked in the app two weeks after a user's first chat:

1. Without looking, can you explain the concepts from your last chat?
2. Did you use one of them in a conversation?

## Phased plan

The core loop ships by Dec 22, the remaining v1 features by Jan 6, and the user test runs in January because retention needs two weeks of use.

*Diagram: The core loop ships Dec 22; real-user results land in late January (phased plan · 3 phases, 3 gates)*

**Phase 1 build order**

- [ ] Dec 14: Next.js app, Supabase auth and schema, deploy to Vercel
- [ ] Dec 15: Onboarding: resume/LinkedIn PDF and courses → anchors with embeddings
- [ ] Dec 16: Capture screen: guided voice memo with transcription, paste option
- [ ] Dec 17: Pipeline steps 1–2 (extract, check familiarity) and concept matching
- [ ] Dec 18: Review/untick screen, parallel enrichment, concept page
- [ ] Dec 19: Explain-back grading, review schedule, "Due today" list
- [ ] Dec 20: Golden set and scoring script; tune prompts
- [ ] Dec 21: Mobile polish, home-screen install, 👍/👎 on connections, event logging
- [ ] Dec 22: End-to-end test on 3 real inputs, bug fixes, buffer

If Phase 1 falls behind, cut in this order: 👍/👎 ratings, then install polish, then the golden set (moved to Phase 2).

## Decision log

Each decision below was made with its alternatives on the table; the rationale is source material for the case study.

| # | Decision | Choice | Why | Rejected |
| --- | --- | --- | --- | --- |
| 1 | Who v1 is for | Standalone app; knowledge base from resume/LinkedIn PDF, GitHub, website, courses, calibration and learned concepts; Obsidian in v1.1 | Most target users don't use Obsidian; links to the user's experience are what they'd say in a conversation | Obsidian-only; full two-way sync in v1 |
| 2 | Form factor | Mobile-friendly Next.js web app, installable to the home screen | One codebase for capture on the phone, review anywhere and a recruiter demo link | Desktop-only web app, native app, desktop app, chat bot |
| 3 | Storage | Supabase (Postgres + pgvector + auth + file storage) | Three services in one; the graph fits in one connections table | Neon + Clerk + S3, Firestore, Neo4j |
| 4 | Input | Guided voice memo + paste a transcript or notes | Works for phone and in-person chats; no consent issue for memos; Meet transcripts need paid plans and land in the organizer's Drive | Full recordings, notetaker integrations |
| 5 | Pipeline | Fixed steps: extract, check familiarity, user review, enrich in parallel, grade | Each step testable on its own; review step saves cost on known concepts | One big call, tool-using agent |
| 6 | Concept matching | Name/alias match, then similarity, then AI check for borderline; per-user concepts | Cheap first; reuses embeddings from step 2 | Exact match only, shared catalog in v1 |
| 7 | Delivery | In-app due list + email, push last; manual brief, calendar in v1.1; fixed intervals | Simplest that works; keeps focus on the core product | Push-only, calendar in v1, SM-2/FSRS |
| 8 | Stack | Next.js on Vercel; OpenAI for LLM, transcription and embeddings; Resend for email | One language, one deploy; one AI account using existing credits | Next.js + FastAPI, Streamlit; Claude API (Pro plan doesn't include API usage) |
| 9 | Evaluation | Logged metrics + 5-input golden set + two-week check-in | Prompt changes can be measured in a minute; real-user numbers for the case study | Live data only |
| 10 | Timeline | Three phases: core loop by Dec 22, features by Jan 6, user test in January | Retention needs two weeks of use, and coffee chats pause over the holidays | Full scope by Dec 22, everything pushed to mid-January |

## Risks and open questions

| Risk | Mitigation |
| --- | --- |
| Familiarity check flags things the user knows | Review step; unticked concepts become known anchors; calibration in Phase 2 |
| Thin profile gives weak "relates to you" links | Resume required; GitHub and website in Phase 2; the record grows with every chat |
| Memos miss terms the user didn't notice | Accepted tradeoff; paste path for transcripts |
| Explanations are confidently wrong | Prompt to say when unsure; web-grounded sources in v1.1 |
| Few coffee chats over the holidays | Golden set and the builder's own chats until January |
| iOS push setup is fiddly | Email is the main channel; push is a bonus |
| Transcripts contain other people's words | Delete audio after transcription; user can delete any conversation; reminder to tell the other person about notetakers |
| AI cost | Small model for extract and familiarity; enrich only concepts the user keeps |

**Open questions**

- [ ] Sign-in method: Google sign-in (fits calendar later) or email magic link?
- [ ] Final product name
- [ ] Which 5–10 classmates join the January test, and how they are recruited
- [ ] Confirm the metric targets after the first golden-set run
