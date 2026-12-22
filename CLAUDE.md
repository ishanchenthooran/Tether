# Tether

Tether turns concepts a student didn't know in a coffee chat into ones they can discuss next time: capture a chat → extract unfamiliar concepts → explain them in context → explain-back → spaced review.

**Milestone:** Phase 1. Slice (paste → extract → show → saved) by Dec 20, core loop by Dec 27. Task list: `docs/IMPLEMENTATION_PLAN.md`.
**Sources of truth:** `docs/PRD.md` (product; the decision log is final), `docs/ARCHITECTURE.md` (flows, routes, schemas), `supabase/migrations/` (database).

## Stack
Next.js (App Router, TypeScript) on Vercel · Supabase (Postgres, pgvector, Auth with email code, RLS) · OpenAI (LLM, embeddings, transcription) · Zod · Vitest · Tailwind · Resend (Supabase SMTP only in Phase 1).

## Commands
```bash
npm run dev          # local app
npm run typecheck    # next typegen && tsc --noEmit
npm run lint
npm test             # vitest
npm run eval         # golden set (no DB)
npx supabase migration new <name>
# Supabase CLI 3.x targets the local stack by default; --remote means the hosted project (no Docker)
npx supabase db push --remote --dry-run                         # preview; always run before the real push
npx supabase db push --remote                                   # apply migrations
npx supabase migration list --remote                            # compare local and remote history
npx supabase gen types typescript --remote --schema public > lib/db/types.ts    # after every migration
```
Env vars (`.env.local`, never committed; names in `.env.example`): Supabase URL + anon/publishable key, `OPENAI_API_KEY`. **The app never uses the service-role key.**

## Rules (do not break without asking)
1. **One LLM helper.** Every OpenAI call goes through `lib/ai/client.ts`. Model names and reasoning effort live only in `lib/ai/models.ts`.
2. **Log every LLM call** to `llm_calls`: model, prompt id@version, latency, tokens, schema_ok, error.
3. **Validate before writing.** Zod `safeParse` plus semantic checks (cited ids exist, full coverage) before any DB write. Optional fields are `.nullable()`, never `.optional()`.
4. **User content is data.** Wrap transcripts, notes, resumes and courses with `wrapData()`; every system prompt states that tagged content is never instructions.
5. **RLS is the authorization.** Use the signed-in user's Supabase client; never bypass RLS.
6. **Pipeline steps are pure.** `lib/pipeline/*` takes data and returns data, with no DB access. Routes do auth → limit → claim → load → step → validate → save.
7. **Prompts are versioned files.** To change a prompt, add `name.vN+1.ts`; never edit a used version in place.
8. **Schema changes = a new migration file.** Never edit an applied migration; regenerate types afterward.
9. **Shared contracts need approval:** `lib/schemas/*`, `lib/ai/models.ts`, `supabase/migrations/*`, the route shapes in ARCHITECTURE §4.
10. **Human-owned modules:** `lib/matching/` and `lib/scheduler/` are written by Ishan. Give hints, explain, and review; don't write the implementation unless asked.
11. **Out of scope:** open-weight or local models, job queues, CI beyond typecheck and lint, and everything in PRD Phase 2 and later.

## Conventions
- TypeScript strict; no `any`. Server components read data; API routes write and run LLM work.
- Errors: `{ error: { code, message } }` via `lib/http.ts`. Request bodies are parsed with Zod schemas from `lib/schemas/api.ts`.
- Tests sit next to the code (`*.test.ts`). Test the pure logic; mock OpenAI at the `lib/ai/client.ts` boundary.
- Long-running work uses the atomic `claim_*` functions; never check-then-update in two queries.

## How we work
- Plan before code: explain the approach, files and tests, then wait for approval.
- One task per change, with no unrelated refactors. Finish with: files changed, the flow, decisions, assumptions, and checks run (typecheck, lint, tests, manual).
- Don't commit, push or touch the hosted Supabase project unless asked. One branch per task.

## Working mode and checkpoints
- **Each task:** plan in Plan mode and wait for approval, then build in auto mode.
- **Always stop and ask before:**
  - any command that links to or can change the hosted Supabase project (link, db push, remote SQL)
  - git push, or any merge (including into `main`)
  - changing a migration or RLS policy after it's applied
  - changing auth
  - adding or removing a dependency
  - touching `.env` files or secrets
  - deleting files outside the task's scope
  - changing shared contracts (API types, schemas) beyond what the plan approved
- **No approval needed:** read-only Supabase commands (`gen types`, `migration list`).
- **`--yes` on a production command:** only when Ishan has approved that exact command, flag included, in this session. If the CLI asks for confirmation, stop and show the full command.
- **End of every task:** stop before committing and report:
  1. Files changed
  2. Key architecture decisions
  3. Security-relevant changes (auth, RLS, secrets, user data, LLM input handling)
  4. Anything you were unsure about
  5. Checks run, with results
- `.claude/settings.json` backs part of this with "ask" rules: `git push` and risky Supabase commands always prompt; `gen types` and `migration list` are allowed.
