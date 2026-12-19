-- 0001_init.sql: Tether Phase 1 schema
-- Every user-owned table has user_id defaulting to auth.uid() and RLS limited to the owner.

create extension if not exists vector with schema extensions;

-- ───────────────────────── users ─────────────────────────
create table public.users (
  id          uuid primary key references auth.users (id) on delete cascade,
  email       text not null,
  name        text,
  goals       text check (char_length(goals) <= 300),
  created_at  timestamptz not null default now()
);

-- Create the profile row whenever Supabase Auth creates a user.
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  insert into public.users (id, email) values (new.id, new.email);
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ───────────────────────── sources ─────────────────────────
create table public.sources (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references public.users (id) on delete cascade,
  type        text not null check (type in ('resume','linkedin_pdf','courses','github','website','calibration')),
  raw_text    text not null check (char_length(raw_text) <= 100000),
  status      text not null default 'processed' check (status in ('pending','processed','failed')),
  created_at  timestamptz not null default now()
);

-- ───────────────────────── conversations ─────────────────────────
create table public.conversations (
  id                   uuid primary key default gen_random_uuid(),
  user_id              uuid not null default auth.uid() references public.users (id) on delete cascade,
  input_type           text not null check (input_type in ('memo','transcript','notes')),
  raw_text             text not null check (char_length(raw_text) between 1 and 50000),
  person_name          text,
  company              text,
  role                 text,
  happened_at          date,
  pipeline_status      text not null default 'created'
                       check (pipeline_status in ('created','extracting','checking','awaiting_review',
                                                  'confirming','confirmed','failed')),
  pipeline_error       text,                      -- step that failed: 'extract' | 'familiarity'
  pipeline_started_at  timestamptz,
  candidates           jsonb,                     -- every candidate + label, rank, decision
  prompt_versions      jsonb not null default '{}'::jsonb,   -- {"extract-transcript": 1, ...}
  created_at           timestamptz not null default now()
);
create index conversations_user_created_idx on public.conversations (user_id, created_at desc);

-- ───────────────────────── anchors ─────────────────────────
create table public.anchors (
  id               uuid primary key default gen_random_uuid(),
  user_id          uuid not null default auth.uid() references public.users (id) on delete cascade,
  source_id        uuid references public.sources (id) on delete cascade,          -- null for known_term
  conversation_id  uuid references public.conversations (id) on delete set null,   -- where a known_term came from
  kind             text not null check (kind in ('experience','project','course','skill','known_term')),
  title            text not null check (char_length(title) <= 120),
  summary          text not null default '' check (char_length(summary) <= 300),
  embedding        extensions.vector(1536),
  created_at       timestamptz not null default now()
);
create index anchors_user_idx on public.anchors (user_id);

-- ───────────────────────── concepts ─────────────────────────
create table public.concepts (
  id                 uuid primary key default gen_random_uuid(),
  user_id            uuid not null default auth.uid() references public.users (id) on delete cascade,
  canonical_name     text not null check (char_length(canonical_name) <= 80),
  aliases            text[] not null default '{}',   -- normalized; always includes normalized canonical_name
  definition_line    text not null,
  explanation        text,
  ask_question       text,
  unsure             boolean not null default false,
  embedding          extensions.vector(1536),
  state              text not null default 'new' check (state in ('new','learning','solid')),
  times_heard        int  not null default 1 check (times_heard >= 1),
  review_step        int  check (review_step >= 0),              -- meaning defined by lib/scheduler/nextReview.ts
  next_review_at     timestamptz,
  last_strong_at     timestamptz,
  enrich_status      text not null default 'pending' check (enrich_status in ('pending','running','done','failed')),
  enrich_started_at  timestamptz,
  created_at         timestamptz not null default now()
);
create unique index concepts_user_name_uidx on public.concepts (user_id, lower(canonical_name));
create index concepts_aliases_idx on public.concepts using gin (aliases);
create index concepts_due_idx on public.concepts (user_id, next_review_at) where state <> 'solid';

-- ───────────────────────── mentions ─────────────────────────
create table public.mentions (
  id               uuid primary key default gen_random_uuid(),
  user_id          uuid not null default auth.uid() references public.users (id) on delete cascade,
  concept_id       uuid not null references public.concepts (id) on delete cascade,
  conversation_id  uuid not null references public.conversations (id) on delete cascade,
  why_it_came_up   text not null,
  quote            text,
  familiarity      text not null check (familiarity in ('known','seen','new')),
  created_at       timestamptz not null default now(),
  unique (concept_id, conversation_id)
);
create index mentions_conversation_idx on public.mentions (conversation_id);

-- ───────────────────────── connections ─────────────────────────
create table public.connections (
  id                 uuid primary key default gen_random_uuid(),
  user_id            uuid not null default auth.uid() references public.users (id) on delete cascade,
  concept_id         uuid not null references public.concepts (id) on delete cascade,
  type               text not null check (type in ('belongs_to','alternative_to','relates_to_you')),
  target_concept_id  uuid references public.concepts (id) on delete set null,
  target_anchor_id   uuid references public.anchors (id) on delete set null,
  target_label       text not null,       -- always stored so the link still reads if the target is deleted
  reason             text not null,
  rating             smallint check (rating in (-1, 1)),
  created_at         timestamptz not null default now()
);
create index connections_concept_idx on public.connections (concept_id);

-- ───────────────────────── reviews ─────────────────────────
create table public.reviews (
  id             uuid primary key default gen_random_uuid(),
  user_id        uuid not null default auth.uid() references public.users (id) on delete cascade,
  concept_id     uuid not null references public.concepts (id) on delete cascade,
  kind           text not null check (kind in ('pre_read','initial','review')),
  attempt_text   text not null check (char_length(attempt_text) between 1 and 2000),
  rubric_scores  jsonb not null,          -- {what_it_is:0|1, alternative_to, why_it_matters, relates_to_you}
  total_score    smallint not null check (total_score between 0 and 4),
  missing        text[] not null default '{}',
  feedback       text not null,
  created_at     timestamptz not null default now()
);
create index reviews_concept_idx on public.reviews (concept_id, created_at);

-- ───────────────────────── merges ─────────────────────────
create table public.merges (
  id                 uuid primary key default gen_random_uuid(),
  user_id            uuid not null default auth.uid() references public.users (id) on delete cascade,
  kept_concept_id    uuid not null references public.concepts (id) on delete cascade,
  merged_concept_id  uuid references public.concepts (id) on delete set null,   -- Phase 2 manual merge
  merged_name        text not null,                                              -- the name that matched
  conversation_id    uuid references public.conversations (id) on delete set null,
  method             text not null check (method in ('alias','similarity','ai_check','manual')),
  similarity         real,
  created_at         timestamptz not null default now()
);

-- ───────────────────────── events ─────────────────────────
create table public.events (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references public.users (id) on delete cascade,
  name        text not null,
  props       jsonb not null default '{}'::jsonb,
  created_at  timestamptz not null default now()
);
create index events_user_name_idx on public.events (user_id, name, created_at);

-- ───────────────────────── llm_calls ─────────────────────────
create table public.llm_calls (
  id               uuid primary key default gen_random_uuid(),
  user_id          uuid not null default auth.uid() references public.users (id) on delete cascade,
  conversation_id  uuid references public.conversations (id) on delete set null,
  concept_id       uuid references public.concepts (id) on delete set null,
  task             text not null,          -- extract | familiarity | same_concept | anchors | enrich | grade | embed | transcribe
  model            text not null,
  prompt_id        text,
  prompt_version   int,
  attempt          smallint not null default 1,
  latency_ms       int not null,
  input_tokens     int,
  output_tokens    int,
  schema_ok        boolean,                -- null for embed/transcribe
  error            text,
  created_at       timestamptz not null default now()
);
create index llm_calls_user_task_idx on public.llm_calls (user_id, task, created_at);

-- ───────────────────────── row-level security ─────────────────────────
alter table public.users         enable row level security;
alter table public.sources       enable row level security;
alter table public.conversations enable row level security;
alter table public.anchors       enable row level security;
alter table public.concepts      enable row level security;
alter table public.mentions      enable row level security;
alter table public.connections   enable row level security;
alter table public.reviews       enable row level security;
alter table public.merges        enable row level security;
alter table public.events        enable row level security;
alter table public.llm_calls     enable row level security;

-- users: read and update own row only (rows are created by the trigger)
create policy users_select on public.users for select to authenticated using (id = (select auth.uid()));
create policy users_update on public.users for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

-- full access to own rows
create policy own_all on public.sources       for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy own_all on public.conversations for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy own_all on public.anchors       for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy own_all on public.concepts      for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy own_all on public.mentions      for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy own_all on public.connections   for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- append-only: select + insert, no update/delete
create policy own_select on public.reviews   for select to authenticated using (user_id = (select auth.uid()));
create policy own_insert on public.reviews   for insert to authenticated with check (user_id = (select auth.uid()));
create policy own_select on public.merges    for select to authenticated using (user_id = (select auth.uid()));
create policy own_insert on public.merges    for insert to authenticated with check (user_id = (select auth.uid()));
create policy own_select on public.events    for select to authenticated using (user_id = (select auth.uid()));
create policy own_insert on public.events    for insert to authenticated with check (user_id = (select auth.uid()));
create policy own_select on public.llm_calls for select to authenticated using (user_id = (select auth.uid()));
create policy own_insert on public.llm_calls for insert to authenticated with check (user_id = (select auth.uid()));

-- ───────────────────────── functions (all security invoker → RLS applies) ─────────────────────────

-- Atomically claim a conversation for processing. Returns true if this caller won.
create function public.claim_conversation(p_id uuid) returns boolean
language sql security invoker set search_path = public
as $$
  with claimed as (
    update conversations
       set pipeline_status = 'extracting', pipeline_started_at = now(), pipeline_error = null
     where id = p_id
       and (pipeline_status in ('created','failed')
            or (pipeline_status in ('extracting','checking')
                and pipeline_started_at < now() - interval '2 minutes'))
    returning 1
  )
  select exists (select 1 from claimed);
$$;

-- Atomically claim a concept for enrichment. Returns true if this caller won.
create function public.claim_concept_enrich(p_id uuid) returns boolean
language sql security invoker set search_path = public
as $$
  with claimed as (
    update concepts
       set enrich_status = 'running', enrich_started_at = now()
     where id = p_id
       and (enrich_status in ('pending','failed')
            or (enrich_status = 'running' and enrich_started_at < now() - interval '2 minutes'))
    returning 1
  )
  select exists (select 1 from claimed);
$$;

-- Atomically claim a conversation for confirm (review → saved). Returns true if this caller won.
create function public.claim_confirm(p_id uuid) returns boolean
language sql security invoker set search_path = public
as $$
  with claimed as (
    update conversations
       set pipeline_status = 'confirming', pipeline_started_at = now()
     where id = p_id
       and (pipeline_status = 'awaiting_review'
            or (pipeline_status = 'confirming' and pipeline_started_at < now() - interval '2 minutes'))
    returning 1
  )
  select exists (select 1 from claimed);
$$;

-- A kept candidate matched an existing concept: count it once and add any new aliases, in one atomic update.
create function public.record_concept_heard(p_id uuid, p_aliases text[]) returns void
language sql security invoker set search_path = public
as $$
  update concepts
     set times_heard = times_heard + 1,
         aliases = array(select distinct unnest(aliases || p_aliases))
   where id = p_id;
$$;

-- Nearest anchors to an embedding (cosine similarity, 1 = identical).
create function public.match_anchors(query_embedding extensions.vector(1536), match_count int default 5)
returns table (id uuid, kind text, title text, summary text, similarity float)
language sql stable security invoker set search_path = public, extensions
as $$
  select a.id, a.kind, a.title, a.summary, 1 - (a.embedding <=> query_embedding) as similarity
    from anchors a
   where a.user_id = (select auth.uid()) and a.embedding is not null
   order by a.embedding <=> query_embedding
   limit match_count;
$$;

-- Nearest concepts to an embedding, optionally excluding one (the concept being enriched).
create function public.match_concepts(query_embedding extensions.vector(1536), match_count int default 5,
                                      exclude_id uuid default null)
returns table (id uuid, canonical_name text, definition_line text, state text, similarity float)
language sql stable security invoker set search_path = public, extensions
as $$
  select c.id, c.canonical_name, c.definition_line, c.state, 1 - (c.embedding <=> query_embedding) as similarity
    from concepts c
   where c.user_id = (select auth.uid()) and c.embedding is not null
     and (exclude_id is null or c.id <> exclude_id)
   order by c.embedding <=> query_embedding
   limit match_count;
$$;

-- Delete a conversation and any concepts that appeared only in it.
create function public.delete_conversation(p_id uuid) returns void
language plpgsql security invoker set search_path = public
as $$
declare
  affected uuid[];
begin
  select coalesce(array_agg(concept_id), '{}') into affected from mentions where conversation_id = p_id;
  delete from conversations where id = p_id;            -- mentions cascade
  delete from concepts c
   where c.id = any (affected)
     and not exists (select 1 from mentions m where m.concept_id = c.id);
end;
$$;
