# Tether

**Tether turns the concepts you didn't know in a coffee chat into ones you can confidently discuss in your next one.**

After a networking coffee chat, you record a short guided voice memo or paste a transcript. Tether picks out the concepts you didn't know and places each one in context: what it belongs to, what it's an alternative to, why it came up, and how it relates to your own experience. You then explain each concept back in your own words, get graded, and review it over the following two weeks.

Tether is built for Waterloo co-op students doing technical networking chats.

## How it works

1. **Onboarding:** upload a resume or LinkedIn PDF. Tether builds a profile of your experiences, projects, courses and skills.
2. **Capture:** record a 1–2 minute guided memo, or paste a transcript or notes.
3. **Review:** Tether shows up to 5 concepts it thinks are new to you. Untick any you already know.
4. **Concept page:** a short explanation, plus what it belongs to, what it's an alternative to, why it came up, and how it relates to you.
5. **Explain it back:** write it in your own words and get graded on four points.
6. **Reviews:** concepts come back after 1, 3, 7 and 14 days until they're solid.

## Stack

- **App:** Next.js (App Router, TypeScript) on Vercel
- **Data and auth:** Supabase (Postgres, pgvector, email-code sign-in, row-level security)
- **AI:** OpenAI for extraction, explanations, grading, embeddings and transcription, behind one helper
- **Validation:** Zod on every LLM output before it's saved
- **Tests:** Vitest

## Docs

| Doc | What's in it |
| --- | --- |
| [docs/PRD.md](docs/PRD.md) | Product requirements and decision log |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Folder structure, request flows, API routes, LLM schemas |
| [docs/IMPLEMENTATION_PLAN.md](docs/IMPLEMENTATION_PLAN.md) | Phase 1 tasks, dates and cut order |
| [supabase/migrations/0001_init.sql](supabase/migrations/0001_init.sql) | Database schema and row-level security |
| [CLAUDE.md](CLAUDE.md) | Conventions and rules for AI-assisted development |

## Getting started

Requires Node 24.

```bash
npm install
cp .env.example .env.local   # then fill in the values
npm run dev                  # http://localhost:3000
```

Checks:

```bash
npm run typecheck
npm run lint
npm test
```
