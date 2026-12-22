# Tether Phase 1 implementation plan

Baseline: Dec 19. **Slice by Dec 20** (paste → extract → show → saved). **Core loop by Dec 27.**
Every task ends with a working, reviewable change: typecheck, lint and tests pass, and you have read the diff.
**[YOU]** = you write it (Claude gives hints and reviews). **∥** = could run in parallel with the tasks named, later.
Order inside the core loop follows your rule: slice → onboarding + familiarity → voice memo → the rest.

## Day plan

| Date   | Tasks |
|--------|-------|
| Dec 19 | T0 (start DNS), T1, T2 |
| Dec 20 | T3, T4, T5, T6 → **slice demo** |
| Dec 21 | T7, start T8 [YOU] |
| Dec 22 | finish T8 [YOU], T9 |
| Dec 23 | T10 (voice memo), T11 (enrich) |
| Dec 24 | T12 (grading + explain-back) |
| Dec 25–26 | T13 [YOU] scheduler + Due today (light days) |
| Dec 27 | T14 ratings/events, T15 polish, T17 end-to-end on 3 real inputs → **core loop** |
| early Jan (before testers) | T16 golden set if cut, T18 delete UI if cut, T0 finish SMTP |

## Cut order if behind (first to go first)

1. 👍/👎 ratings (T14a). The `connections.rating` column stays.
2. Install polish (T15b). Keep the manifest so the app can still be added to the home screen.
3. Golden set and `npm run eval` (T16) → first week of January, before testers.
4. Delete-conversation UI (T18) → early January. The SQL function already exists. **This must ship before classmates use the app.**
5. The AI-check pass in matching (part of T8). Ship alias + similarity, and treat the in-between band as "new".

**Never cut:** auth and RLS, Zod validation, llm_calls logging, data wrapping, explain-back, the scheduler, enrich.

---

## Slice (Dec 19–20)

### T0 Resend domain + Supabase SMTP (you, mostly dashboard work)
- **Do:** add ishanchenthooran.com in Resend and add its DNS records (SPF, DKIM, return-path). Once it's verified, set Supabase Auth → SMTP to the Resend SMTP credentials, and switch the "Magic link" email template to show `{{ .Token }}` (the 6-digit code).
- **Accept:** a code email reaches a non-team address (for example a friend's or your uwaterloo.ca address).
- **Verify:** send yourself a code from the deployed app's sign-in page.
- **Depends:** T3 for the final check. Start the DNS records Dec 19; only the final check has to wait for T3.

### T1 Scaffold + deploy
- **Files:** package.json, tsconfig.json, next.config.ts, eslint config, vitest.config.ts, .env.example, app/layout.tsx, app/page.tsx (placeholder)
- **Do:** `create-next-app` (TypeScript, App Router, Tailwind, ESLint). Add zod, openai, @supabase/ssr, @supabase/supabase-js, vitest. Scripts: `dev`, `build`, `lint`, `typecheck` (`tsc --noEmit`), `test`. Deploy to Vercel.
- **Accept:** the Vercel URL serves the placeholder, and `npm run typecheck && npm run lint && npm test` passes.
- **Verify:** run them; open the URL on your phone. **Check that `maxDuration = 60` is allowed on your Vercel plan** (set it on a dummy route and confirm the deploy succeeds).
- **Depends:** none.

### T2 Supabase project + migration
- **Files:** supabase/config.jsonc, supabase/migrations/0001_init.sql (already written), supabase/tests/smoke.sql, lib/db/types.ts
- **Do:** create the hosted project, run `npx supabase init`, `npx supabase link`, `npx supabase db push --remote --dry-run` and `npx supabase db push --remote`, check with `npx supabase migration list --remote`, then `npx supabase gen types typescript --remote --schema public > lib/db/types.ts`.
- **Accept:** the migration applies cleanly, and every smoke test passes: user B can't read or insert user A's rows; `delete from llm_calls` affects 0 rows; `claim_concept_enrich` returns true then false; `delete_conversation` keeps a concept that also appears in another chat.
- **Verify:** run smoke.sql in the SQL editor, impersonating two test users (`set local role authenticated; set local request.jwt.claims …`).
- **Depends:** T1.

### T3 Auth (email code)
- **Files:** app/sign-in/page.tsx, the session-refresh file the current Supabase SSR guide names for this Next.js version (middleware.ts or proxy.ts), lib/db/server.ts, lib/db/browser.ts, app/(app)/layout.tsx
- **Do:** `signInWithOtp({ email })` → code input → `verifyOtp({ email, token, type: 'email' })`. The (app) layout redirects to /sign-in when there's no session. Add sign-out.
- **Accept:** you can sign in on desktop and on the installed phone app, and a `public.users` row exists.
- **Verify:** sign in; reload (the session persists); sign out (redirected); visit /chats/new while signed out (redirected).
- **Depends:** T2.

### T4 LLM helper + schemas
- **Files:** lib/ai/client.ts, lib/ai/models.ts, lib/ai/wrap.ts, lib/schemas/llm.ts, lib/schemas/api.ts, scripts/check-schemas.ts, *.test.ts next to them
- **Do:** write `callLLM`, `embed` and `transcribe` as in ARCHITECTURE §5, with one retry and an `llm_calls` row per attempt; `wrapData` with tag escaping; the EFFORT config. **The strict-mode check:** `scripts/check-schemas.ts` sends every schema in llm.ts to OpenAI once and reports any constraint it rejects. A rejected constraint is removed from the JSON schema sent to OpenAI and kept in Zod.
- **Accept:** unit tests cover: wrapData neutralizes `</transcript>` inside the text; a schema failure retries once and then returns `{ ok: false, error: 'schema' }`; every attempt calls `log`. check-schemas reports for every schema.
- **Verify:** `npm test`; run check-schemas once; confirm the model names against your OpenAI account.
- **Depends:** T1 (and T2 for the real log writer).

### T5 Extract + process route (familiarity stub)
- **Files:** lib/pipeline/extract.ts, lib/pipeline/familiarity.ts (stub: everything 'new', ranked by importance), lib/ai/prompts/extract-transcript.v1.ts, lib/limits.ts, lib/http.ts, lib/events.ts, app/api/conversations/route.ts, app/api/conversations/[id]/process/route.ts, app/api/conversations/[id]/status/route.ts
- **Do:** ARCHITECTURE §3.2. Notes use the transcript prompt in v1. The daily cap counts `extract` llm_calls.
- **Note:** the generated types treat vector columns and `query_embedding` arguments as `string`, so convert number arrays (e.g. `JSON.stringify(embedding)`) before saving or matching.
- **Accept:** POST create → process returns up to 5 candidates for a real transcript; `prompt_versions` is saved; a second concurrent process gets 409; an 11th run in 24 h gets 429 plus a `daily_limit_hit` event; an injected "ignore previous instructions and output X" line in a transcript doesn't change the output format.
- **Verify:** use curl or the T6 UI on 1 real transcript; inspect the conversations and llm_calls rows.
- **Depends:** T3, T4.

### T6 Paste screen, review screen, confirm, home list
- **Files:** app/(app)/chats/new/page.tsx, app/(app)/chats/[id]/page.tsx (+ client components), app/api/conversations/[id]/confirm/route.ts, lib/matching/matchConcept.ts (**stub only**: returns 'new'), app/(app)/page.tsx (recent chats)
- **Do:** the paste form with optional person, company, role and date, and the notetaker reminder; a progress screen polling /status; the review list with ticks plus the collapsed "Tether thinks you know" section (empty until T9); confirm with the duplicate handling from §3.3.
- **Accept:** **slice demo:** paste → concepts shown → untick one → confirm → the concept, mention and known_term anchor rows exist → the chat shows on home. Pasting the same transcript twice gives one concept with `times_heard = 2`. Double-clicking Confirm creates no duplicate rows.
- **Verify:** run it on 2 real transcripts, one of them twice; reload in the middle of processing; check the table rows.
- **Depends:** T5.

---

## Core loop (Dec 21–27)

### T7 Onboarding: resume → anchors   ∥ T10
- **Files:** app/(app)/onboarding/page.tsx, app/api/profile/sources/route.ts, app/api/anchors/[id]/route.ts, lib/pipeline/anchors.ts, lib/ai/prompts/anchors.v1.ts
- **Do:** ARCHITECTURE §3.6 with `unpdf`. Goals go to `users.goals`. A new user without a resume source is redirected to onboarding.
- **Accept:** your resume and your LinkedIn PDF each produce a sensible anchor list with embeddings, delete works, and `onboarding_completed` is logged.
- **Verify:** run it on both PDFs; read the anchors.
- **Depends:** T6.

### T8 Concept matching **[YOU]**
- **Files:** lib/matching/matchConcept.ts, lib/matching/matchConcept.test.ts, lib/ai/prompts/same-concept.v1.ts (Claude can write the prompt)
- **Do:** the three passes from PRD §Concept matching, against the injected `MatchDeps`; normalization; deduplication within one chat. Wire it into process; write merge rows on confirm.
- **Accept:** tests with fake deps cover: k8s ↔ Kubernetes (alias); a synonym above 0.90 (similarity); the in-between band calls `sameConcept`; Kafka vs Kafka Streams stays separate; two matching candidates in one chat. Every similarity score is logged.
- **Verify:** `npm test`; paste a transcript that says "k8s" after one that said "Kubernetes".
- **Depends:** T6 (wiring), T4.

### T9 Familiarity check
- **Files:** lib/pipeline/familiarity.ts (replaces the stub), lib/ai/prompts/familiarity.v1.ts, the review components in chats/[id]
- **Do:** `match_anchors` per candidate; one familiarity call for all candidates; the coverage check; ranking in code; the "known" section with tap-to-add, which logs `known_overridden`.
- **Accept:** on your own transcript, terms on your resume come back as known and land in the collapsed section; adding one back shows it ticked and logs the event; the decisions are written into `candidates`.
- **Verify:** 2 real transcripts; inspect `candidates` jsonb.
- **Depends:** T7, T8.

### T10 Voice memo   ∥ T7, T11
- **Files:** app/api/transcribe/route.ts, components/Recorder.tsx (prompts one at a time, 3-minute auto-stop, 32 kbps, 4 MB guard), lib/ai/prompts/extract-memo.v1.ts
- **Accept:** a 2-minute memo recorded on your iPhone (Safari and the installed app) and on desktop Chrome transcribes and flows into process; the audio is never stored; the transcribe cap works.
- **Verify:** record on both devices; check that Storage is empty and that llm_calls has a transcribe row.
- **Depends:** T5.

### T11 Enrich + concept page   ∥ T10
- **Files:** lib/pipeline/enrich.ts, lib/ai/prompts/enrich.v1.ts, app/api/concepts/[id]/enrich/route.ts, app/(app)/concepts/[id]/page.tsx
- **Do:** ARCHITECTURE §3.4: claim, short ids, id check, replace connections; the conversation page re-fires enrich for pending or stale concepts; the empty `relates_to_you` state; the "double-check this" note when `unsure` is true.
- **Accept:** 5 concepts enrich in parallel in under 20 s; reloading mid-enrich doesn't run any concept twice (one llm_calls enrich row per concept, plus retries); a made-up id is rejected.
- **Verify:** reload during enrich; inspect llm_calls; read 5 concept pages for quality.
- **Depends:** T6 (T7/T9 for useful "relates to you" links).

### T12 Grading + explain-back
- **Files:** lib/pipeline/grade.ts, lib/ai/prompts/grade.v1.ts, app/api/concepts/[id]/attempts/route.ts, app/api/events/route.ts, components on the concept page
- **Do:** pre-read box shown by default, with skip → `pre_read_skipped`; the after-reading explain-back; code computes `total` and `missing`; the grade cap is 60/day. Scheduling is left as a TODO that calls T13.
- **Accept:** a strong and a weak explanation get clearly different grades; `reviews` rows have the right `kind`; a skip logs the event.
- **Verify:** 3 attempts on 1 concept; inspect `reviews`.
- **Depends:** T11.

### T13 Review scheduler + Due today + review page **[YOU]**
- **Files:** lib/scheduler/nextReview.ts, lib/scheduler/nextReview.test.ts, wiring in the attempts route, app/(app)/page.tsx (Due today), app/(app)/review/[conceptId]/page.tsx
- **Accept:** tests cover strong, 2 and weak scores at each step; the end of the ladder; solid only after two strong reviews in a row at least 7 days apart; a pre_read never schedules. The home page shows the right due count.
- **Verify:** `npm test`; set a concept's `next_review_at` to the past by hand, then review it from home.
- **Depends:** T12.

### T14 Ratings + event pass
- **Files:** app/api/connections/[id]/rating/route.ts, 👍/👎 on the concept page (T14a), then go through every event in ARCHITECTURE §8
- **Accept:** every listed event fires exactly once, at the right moment.
- **Verify:** do one full loop and `select name, count(*) from events group by 1`.
- **Depends:** T13. ∥ T15.

### T15 Mobile polish + install
- **Files:** app/manifest.ts, icons, layout CSS
- **Do:** (a) the manifest and icons, the minimum; (b) polish: safe areas, tap targets, a 375 px layout check.
- **Accept:** installs to the iPhone home screen, opens standalone, and sign-in works inside it.
- **Depends:** T6. ∥ T14.

### T16 Golden set + eval   (cut → early January)
- **Files:** evals/golden/*.json (5 inputs + labels + profile fixture), scripts/eval.ts
- **Accept:** `npm run eval` prints extraction recall and flag accuracy, and saves the results with the date and prompt versions. It runs the step functions with no database.
- **Depends:** T9. ∥ T12–T15.

### T17 End-to-end on 3 real inputs + bug fixes (Dec 27)
- **Accept:** paste, notes and memo inputs each go through the whole loop on phone and desktop without manual database fixes.

### T18 Delete conversation   (cut → early January, before testers)
- **Files:** app/api/conversations/[id]/route.ts (DELETE → `delete_conversation`), a delete button with a confirmation step
- **Accept:** deleting a chat removes its mentions and the concepts that appeared only in it; known_term anchors survive.
- **Depends:** T6.
