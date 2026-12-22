-- smoke.sql: RLS and function checks for 0001_init.sql.
-- Run the whole file in the Supabase SQL editor. Everything happens inside one transaction that is
-- rolled back, so it leaves nothing behind. Any failed check stops the script with a 'smoke:' message.
-- If you only see 'all smoke tests passed', every check passed.
--
-- Fixed ids:
--   user A  aaaaaaaa-0000-4000-8000-000000000001     user B  bbbbbbbb-0000-4000-8000-000000000002
--   chat 1  c0000000-0000-4000-8000-000000000001     chat 2  c0000000-0000-4000-8000-000000000002
--   X (in chats 1 and 2)  d0000000-0000-4000-8000-000000000001
--   Y (in chat 1 only)    d0000000-0000-4000-8000-000000000002
--   known_term anchor from chat 1  e0000000-0000-4000-8000-000000000001

begin;

-- ───────── setup (as postgres): two auth users; the trigger must create their public.users rows ─────────
insert into auth.users (id, instance_id, aud, role, email) values
  ('aaaaaaaa-0000-4000-8000-000000000001', '00000000-0000-0000-0000-000000000000',
   'authenticated', 'authenticated', 'smoke-a@example.test'),
  ('bbbbbbbb-0000-4000-8000-000000000002', '00000000-0000-0000-0000-000000000000',
   'authenticated', 'authenticated', 'smoke-b@example.test');

do $$ begin
  assert (select count(*) from public.users
           where id in ('aaaaaaaa-0000-4000-8000-000000000001', 'bbbbbbbb-0000-4000-8000-000000000002')) = 2,
    'smoke: on_auth_user_created did not create both public.users rows';
end $$;

-- ───────── as user A: create one row in every user table ─────────
set local role authenticated;
select set_config('request.jwt.claims',
  '{"sub":"aaaaaaaa-0000-4000-8000-000000000001","role":"authenticated"}', true);

insert into public.sources (type, raw_text) values ('resume', 'smoke resume');
insert into public.conversations (id, input_type, raw_text) values
  ('c0000000-0000-4000-8000-000000000001', 'transcript', 'smoke chat 1'),
  ('c0000000-0000-4000-8000-000000000002', 'transcript', 'smoke chat 2');
insert into public.concepts (id, canonical_name, aliases, definition_line) values
  ('d0000000-0000-4000-8000-000000000001', 'Kubernetes', '{kubernetes}', 'container orchestrator'),
  ('d0000000-0000-4000-8000-000000000002', 'Kafka', '{kafka}', 'event log');
insert into public.mentions (concept_id, conversation_id, why_it_came_up, familiarity) values
  ('d0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', 'smoke', 'new'),
  ('d0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000002', 'smoke', 'new'),
  ('d0000000-0000-4000-8000-000000000002', 'c0000000-0000-4000-8000-000000000001', 'smoke', 'new');
insert into public.anchors (id, conversation_id, kind, title) values
  ('e0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', 'known_term', 'Docker');
insert into public.connections (concept_id, type, target_label, reason) values
  ('d0000000-0000-4000-8000-000000000001', 'belongs_to', 'Infrastructure', 'smoke');
insert into public.reviews (concept_id, kind, attempt_text, rubric_scores, total_score, feedback) values
  ('d0000000-0000-4000-8000-000000000001', 'initial', 'smoke attempt', '{}', 0, 'smoke');
insert into public.merges (kept_concept_id, merged_name, method) values
  ('d0000000-0000-4000-8000-000000000001', 'k8s', 'alias');
insert into public.events (name) values ('smoke');
insert into public.llm_calls (task, model, latency_ms) values ('extract', 'smoke-model', 1);

-- Check 1: A can read every row they own (also proves authenticated has table grants).
do $$ begin
  assert (select count(*) from public.users)         = 1, 'smoke: A should see exactly their own users row';
  assert (select count(*) from public.sources)       = 1, 'smoke: A cannot read own sources';
  assert (select count(*) from public.conversations) = 2, 'smoke: A cannot read own conversations';
  assert (select count(*) from public.concepts)      = 2, 'smoke: A cannot read own concepts';
  assert (select count(*) from public.mentions)      = 3, 'smoke: A cannot read own mentions';
  assert (select count(*) from public.anchors)       = 1, 'smoke: A cannot read own anchors';
  assert (select count(*) from public.connections)   = 1, 'smoke: A cannot read own connections';
  assert (select count(*) from public.reviews)       = 1, 'smoke: A cannot read own reviews';
  assert (select count(*) from public.merges)        = 1, 'smoke: A cannot read own merges';
  assert (select count(*) from public.events)        = 1, 'smoke: A cannot read own events';
  assert (select count(*) from public.llm_calls)     = 1, 'smoke: A cannot read own llm_calls';
end $$;

-- ───────── as user B ─────────
select set_config('request.jwt.claims',
  '{"sub":"bbbbbbbb-0000-4000-8000-000000000002","role":"authenticated"}', true);

-- Check 2: B sees none of A's rows, and cannot update or delete them.
do $$
declare n int;
begin
  assert (select count(*) from public.users where id = 'aaaaaaaa-0000-4000-8000-000000000001') = 0,
    'smoke: B can read A''s users row';
  assert (select count(*) from public.users) = 1, 'smoke: B should see exactly their own users row';
  assert (select count(*) from public.sources)       = 0, 'smoke: B can read A''s sources';
  assert (select count(*) from public.conversations) = 0, 'smoke: B can read A''s conversations';
  assert (select count(*) from public.concepts)      = 0, 'smoke: B can read A''s concepts';
  assert (select count(*) from public.mentions)      = 0, 'smoke: B can read A''s mentions';
  assert (select count(*) from public.anchors)       = 0, 'smoke: B can read A''s anchors';
  assert (select count(*) from public.connections)   = 0, 'smoke: B can read A''s connections';
  assert (select count(*) from public.reviews)       = 0, 'smoke: B can read A''s reviews';
  assert (select count(*) from public.merges)        = 0, 'smoke: B can read A''s merges';
  assert (select count(*) from public.events)        = 0, 'smoke: B can read A''s events';
  assert (select count(*) from public.llm_calls)     = 0, 'smoke: B can read A''s llm_calls';

  update public.concepts set canonical_name = 'hacked';
  get diagnostics n = row_count;
  assert n = 0, 'smoke: B updated A''s concepts';
  update public.users set name = 'hacked' where id = 'aaaaaaaa-0000-4000-8000-000000000001';
  get diagnostics n = row_count;
  assert n = 0, 'smoke: B updated A''s users row';
  delete from public.conversations;
  get diagnostics n = row_count;
  assert n = 0, 'smoke: B deleted A''s conversations';

  assert public.claim_concept_enrich('d0000000-0000-4000-8000-000000000001') = false,
    'smoke: B claimed A''s concept for enrich';
end $$;

-- Check 3: B cannot insert rows owned by A (RLS with check → SQLSTATE 42501).
do $$ begin
  begin
    insert into public.conversations (user_id, input_type, raw_text)
      values ('aaaaaaaa-0000-4000-8000-000000000001', 'notes', 'forged');
    raise exception 'smoke: B inserted a conversation for A';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.concepts (user_id, canonical_name, definition_line)
      values ('aaaaaaaa-0000-4000-8000-000000000001', 'Forged', 'forged');
    raise exception 'smoke: B inserted a concept for A';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.events (user_id, name) values ('aaaaaaaa-0000-4000-8000-000000000001', 'forged');
    raise exception 'smoke: B inserted an event for A';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.llm_calls (user_id, task, model, latency_ms)
      values ('aaaaaaaa-0000-4000-8000-000000000001', 'extract', 'forged', 1);
    raise exception 'smoke: B inserted an llm_calls row for A';
  exception when insufficient_privilege then null;
  end;
end $$;

-- ───────── back to user A ─────────
select set_config('request.jwt.claims',
  '{"sub":"aaaaaaaa-0000-4000-8000-000000000001","role":"authenticated"}', true);

-- Check 4: append-only tables cannot be deleted or updated, even by their owner.
do $$
declare n int;
begin
  delete from public.llm_calls;
  get diagnostics n = row_count;
  assert n = 0, 'smoke: delete from llm_calls affected rows';
  update public.llm_calls set error = 'tampered';
  get diagnostics n = row_count;
  assert n = 0, 'smoke: update on llm_calls affected rows';
  delete from public.events;
  get diagnostics n = row_count;
  assert n = 0, 'smoke: delete from events affected rows';
  delete from public.reviews;
  get diagnostics n = row_count;
  assert n = 0, 'smoke: delete from reviews affected rows';
  delete from public.merges;
  get diagnostics n = row_count;
  assert n = 0, 'smoke: delete from merges affected rows';
  assert (select count(*) from public.llm_calls) = 1, 'smoke: llm_calls row is gone';
end $$;

-- Check 5: claim_concept_enrich wins once, then loses.
do $$ begin
  assert public.claim_concept_enrich('d0000000-0000-4000-8000-000000000001') = true,
    'smoke: first claim_concept_enrich should return true';
  assert public.claim_concept_enrich('d0000000-0000-4000-8000-000000000001') = false,
    'smoke: second claim_concept_enrich should return false';
end $$;

-- Check 6: delete_conversation keeps shared concepts and known_term anchors, drops chat-only concepts.
select public.delete_conversation('c0000000-0000-4000-8000-000000000001');

do $$ begin
  assert not exists (select 1 from public.conversations where id = 'c0000000-0000-4000-8000-000000000001'),
    'smoke: chat 1 was not deleted';
  assert exists (select 1 from public.concepts where id = 'd0000000-0000-4000-8000-000000000001'),
    'smoke: concept X (also in chat 2) was deleted';
  assert not exists (select 1 from public.concepts where id = 'd0000000-0000-4000-8000-000000000002'),
    'smoke: concept Y (only in chat 1) survived';
  assert (select count(*) from public.mentions) = 1, 'smoke: chat 1 mentions were not removed';
  assert exists (select 1 from public.anchors
                  where id = 'e0000000-0000-4000-8000-000000000001' and conversation_id is null),
    'smoke: known_term anchor did not survive with conversation_id null';
end $$;

-- ───────── as anon (signed out) ─────────
reset role;
set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);

-- Check 7: anon reads nothing and cannot write.
do $$ begin
  assert (select count(*) from public.users)         = 0, 'smoke: anon can read users';
  assert (select count(*) from public.sources)       = 0, 'smoke: anon can read sources';
  assert (select count(*) from public.conversations) = 0, 'smoke: anon can read conversations';
  assert (select count(*) from public.concepts)      = 0, 'smoke: anon can read concepts';
  assert (select count(*) from public.mentions)      = 0, 'smoke: anon can read mentions';
  assert (select count(*) from public.anchors)       = 0, 'smoke: anon can read anchors';
  assert (select count(*) from public.connections)   = 0, 'smoke: anon can read connections';
  assert (select count(*) from public.reviews)       = 0, 'smoke: anon can read reviews';
  assert (select count(*) from public.merges)        = 0, 'smoke: anon can read merges';
  assert (select count(*) from public.events)        = 0, 'smoke: anon can read events';
  assert (select count(*) from public.llm_calls)     = 0, 'smoke: anon can read llm_calls';
  begin
    insert into public.events (user_id, name) values ('aaaaaaaa-0000-4000-8000-000000000001', 'forged');
    raise exception 'smoke: anon inserted an event';
  exception when insufficient_privilege then null;
  end;
end $$;

reset role;
rollback;

select 'all smoke tests passed' as result;
