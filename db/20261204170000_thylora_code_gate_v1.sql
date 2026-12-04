-- THY-CODE-GATE-001 · v1 · additive only
-- Chairman direction 2026-12-04 (custody 957 / 958): every ambassador applies the backend's laws before
-- any information or work; code is verified accurate before insertion, made stronger, verified stronger
-- (why and how), then enforced. Existing gates, invariants, boot registry and translator 955/956 are untouched.

create table if not exists public.thylora_code_gate_runs (
  run_id uuid primary key default gen_random_uuid(),
  conversation_serial text not null,
  custody_sequence bigint not null,
  submitter text not null,
  artifact_kind text not null check (artifact_kind in ('SQL_MIGRATION','EDGE_FUNCTION','REPO_FILE','OTHER')),
  artifact_ref text not null,
  baseline_sha256 text not null check (baseline_sha256 ~ '^[0-9a-f]{64}$'),
  final_sha256 text not null check (final_sha256 ~ '^[0-9a-f]{64}$'),
  laws_applied jsonb not null,
  pre_verify jsonb not null,
  strengthening jsonb not null,
  strength_verify jsonb not null,
  state text not null default 'SUBMITTED' check (state in ('SUBMITTED','PASS','FAIL')),
  check_result jsonb,
  laws_snapshot_sha256 text,
  created_at timestamptz not null default now(),
  passed_at timestamptz
);
create index if not exists thylora_code_gate_runs_artifact_idx on public.thylora_code_gate_runs (artifact_ref, created_at desc);
alter table public.thylora_code_gate_runs enable row level security;
revoke all on public.thylora_code_gate_runs from public, anon, authenticated;
grant select, insert, update on public.thylora_code_gate_runs to service_role;

create or replace function public.thylora_code_gate_check_v1(p_packet jsonb)
returns jsonb
language plpgsql
stable
set search_path to 'pg_catalog','public'
as $fn$
declare
  e jsonb := '[]'::jsonb;
  rules text[]; seen text[] := array[]::text[]; missing text[] := array[]::text[];
  r text; v jsonb; t jsonb; ph text; fh text; flips integer := 0; final_failed boolean := false;
  snap text;
begin
  if jsonb_typeof(p_packet) is distinct from 'object' then
    return jsonb_build_object('gate','THY-CODE-GATE-001','pass',false,'errors',jsonb_build_array('PACKET_OBJECT_REQUIRED'));
  end if;
  ph := p_packet->>'baseline_sha256'; fh := p_packet->>'final_sha256';

  if nullif(btrim(coalesce(p_packet->>'conversation_serial','')),'') is null then e := e || '["CONVERSATION_SERIAL_INVALID"]'::jsonb; end if;
  if coalesce(p_packet->>'custody_sequence','') !~ '^[0-9]+$'
     or not exists (select 1 from public.thylora_query_carryforward q where q.sequence_no = (p_packet->>'custody_sequence')::bigint) then
    e := e || '["CUSTODY_SEQUENCE_NOT_IN_BACKEND"]'::jsonb;
  end if;
  if nullif(btrim(coalesce(p_packet->>'submitter','')),'') is null then e := e || '["SUBMITTER_REQUIRED"]'::jsonb; end if;
  if coalesce(p_packet->>'artifact_kind','') not in ('SQL_MIGRATION','EDGE_FUNCTION','REPO_FILE','OTHER') then e := e || '["ARTIFACT_KIND_INVALID"]'::jsonb; end if;
  if nullif(btrim(coalesce(p_packet->>'artifact_ref','')),'') is null then e := e || '["ARTIFACT_REF_REQUIRED"]'::jsonb; end if;
  if coalesce(ph,'') !~ '^[0-9a-f]{64}$' or coalesce(fh,'') !~ '^[0-9a-f]{64}$' then e := e || '["ARTIFACT_HASHES_REQUIRED"]'::jsonb; end if;

  -- LAWS: every controlling rule in the ACTIVE boot record must be addressed exactly once.
  select array_agg(x) into rules
  from (select jsonb_array_elements_text(to_jsonb(b)->'controlling_rules') as x
        from public.thylora_continuity_boot_registry b where b.status = 'ACTIVE') s;
  if rules is null then
    e := e || '["BOOT_RULES_UNREADABLE"]'::jsonb;
  else
    snap := encode(sha256(convert_to((select string_agg(x, E'\n' order by x) from unnest(rules) x),'UTF8')),'hex');
    if jsonb_typeof(p_packet->'laws_applied') is distinct from 'array' then
      e := e || '["LAWS_ARRAY_REQUIRED"]'::jsonb;
    else
      for v in select value from jsonb_array_elements(p_packet->'laws_applied') loop
        r := v->>'code';
        if r is null or not (r = any(rules)) then e := e || '["LAW_CODE_UNKNOWN"]'::jsonb;
        elsif r = any(seen) then e := e || '["LAW_CODE_DUPLICATE"]'::jsonb;
        else seen := array_append(seen, r); end if;
        if coalesce(v->>'disposition','') not in ('APPLIED','NOT_APPLICABLE') or nullif(btrim(coalesce(v->>'how','')),'') is null then
          e := e || '["LAW_ENTRY_INCOMPLETE"]'::jsonb;
        end if;
      end loop;
      foreach r in array rules loop
        if not (r = any(seen)) then missing := array_append(missing, r); end if;
      end loop;
      if coalesce(array_length(missing,1),0) > 0 then
        e := e || jsonb_build_array('LAWS_NOT_ADDRESSED:' || array_length(missing,1) || ':' || array_to_string(missing[1:5], ','));
      end if;
    end if;
  end if;

  -- VERIFIED ACCURATE BEFORE INSERTION: bound to the baseline hash.
  v := p_packet->'pre_verify';
  if jsonb_typeof(v) is distinct from 'object' or coalesce(v->>'result','') <> 'PASS'
     or nullif(btrim(coalesce(v->>'method','')),'') is null or nullif(btrim(coalesce(v->>'evidence','')),'') is null then
    e := e || '["PRE_VERIFY_INCOMPLETE"]'::jsonb;
  elsif (v->>'verified_sha256') is distinct from ph then
    e := e || '["PRE_VERIFY_HASH_MISMATCH"]'::jsonb;
  end if;

  -- STRONGER: what, why, how for every change, and the code must actually differ.
  if jsonb_typeof(p_packet->'strengthening') is distinct from 'array' or jsonb_array_length(p_packet->'strengthening') = 0 then
    e := e || '["STRENGTHENING_REQUIRED"]'::jsonb;
  else
    for t in select value from jsonb_array_elements(p_packet->'strengthening') loop
      if nullif(btrim(coalesce(t->>'what','')),'') is null or nullif(btrim(coalesce(t->>'why','')),'') is null or nullif(btrim(coalesce(t->>'how','')),'') is null then
        e := e || '["STRENGTHENING_ENTRY_INCOMPLETE"]'::jsonb;
      end if;
    end loop;
  end if;
  if ph is not null and ph = fh then e := e || '["NOT_STRONGER_CODE_UNCHANGED"]'::jsonb; end if;

  -- STRENGTH VERIFIED: bound to the final hash, with at least one case the baseline fails and the final passes.
  v := p_packet->'strength_verify';
  if jsonb_typeof(v) is distinct from 'object' or coalesce(v->>'result','') <> 'PASS'
     or nullif(btrim(coalesce(v->>'why_stronger','')),'') is null or nullif(btrim(coalesce(v->>'how_stronger','')),'') is null then
    e := e || '["STRENGTH_VERIFY_INCOMPLETE"]'::jsonb;
  else
    if (v->>'verified_sha256') is distinct from fh then e := e || '["STRENGTH_VERIFY_HASH_MISMATCH"]'::jsonb; end if;
    if jsonb_typeof(v->'tests') is distinct from 'array' or jsonb_array_length(v->'tests') = 0 then
      e := e || '["STRENGTH_TESTS_REQUIRED"]'::jsonb;
    else
      for t in select value from jsonb_array_elements(v->'tests') loop
        if nullif(btrim(coalesce(t->>'name','')),'') is null or nullif(btrim(coalesce(t->>'evidence','')),'') is null
           or coalesce(t->>'baseline_result','') not in ('PASS','FAIL') or coalesce(t->>'final_result','') not in ('PASS','FAIL') then
          e := e || '["STRENGTH_TEST_INCOMPLETE"]'::jsonb;
        end if;
        if t->>'final_result' = 'FAIL' then final_failed := true; end if;
        if t->>'baseline_result' = 'FAIL' and t->>'final_result' = 'PASS' then flips := flips + 1; end if;
      end loop;
      if final_failed then e := e || '["FINAL_CODE_FAILED_A_TEST"]'::jsonb; end if;
      if flips = 0 then e := e || '["STRENGTH_NOT_DEMONSTRATED"]'::jsonb; end if;
    end if;
  end if;

  return jsonb_build_object('gate','THY-CODE-GATE-001','pass',jsonb_array_length(e) = 0,'errors',e,
                            'laws_snapshot_sha256',snap,'strength_cases_flipped',flips);
end
$fn$;

create or replace function public.thylora_code_gate_enforce_v1()
returns trigger
language plpgsql
set search_path to 'pg_catalog','public'
as $fn$
declare res jsonb;
begin
  if tg_op in ('DELETE','TRUNCATE') then
    raise exception 'CODE_GATE_NO_LOSS: code gate runs are evidence and are never deleted';
  end if;
  if tg_op = 'UPDATE' and old.state <> 'SUBMITTED' then
    raise exception 'CODE_GATE_RECORD_IMMUTABLE: % runs cannot be changed', old.state;
  end if;
  res := public.thylora_code_gate_check_v1(to_jsonb(new));
  new.check_result := res;
  new.laws_snapshot_sha256 := res->>'laws_snapshot_sha256';
  if new.state = 'PASS' then
    if not coalesce((res->>'pass')::boolean, false) then
      raise exception 'CODE_GATE_REFUSED: %', res->'errors';
    end if;
    new.passed_at := now();
  end if;
  return new;
end
$fn$;

drop trigger if exists thylora_code_gate_enforce_row on public.thylora_code_gate_runs;
create trigger thylora_code_gate_enforce_row
  before insert or update or delete on public.thylora_code_gate_runs
  for each row execute function public.thylora_code_gate_enforce_v1();
drop trigger if exists thylora_code_gate_enforce_truncate on public.thylora_code_gate_runs;
create trigger thylora_code_gate_enforce_truncate
  before truncate on public.thylora_code_gate_runs
  for each statement execute function public.thylora_code_gate_enforce_v1();

create or replace function public.thylora_code_gate_readback_v1(p_run_id uuid)
returns jsonb
language plpgsql
stable
set search_path to 'pg_catalog','public'
as $fn$
declare r public.thylora_code_gate_runs; cur text;
begin
  select * into r from public.thylora_code_gate_runs where run_id = p_run_id;
  if not found then return jsonb_build_object('found',false); end if;
  select encode(sha256(convert_to(string_agg(x, E'\n' order by x),'UTF8')),'hex') into cur
  from (select jsonb_array_elements_text(to_jsonb(b)->'controlling_rules') x
        from public.thylora_continuity_boot_registry b where b.status='ACTIVE') s;
  return jsonb_build_object('found',true,'state',r.state,'artifact_ref',r.artifact_ref,
    'baseline_sha256',r.baseline_sha256,'final_sha256',r.final_sha256,'passed_at',r.passed_at,
    'laws_snapshot_sha256',r.laws_snapshot_sha256,
    'laws_current', r.laws_snapshot_sha256 is not distinct from cur,
    'note', case when r.laws_snapshot_sha256 is not distinct from cur then 'PASS holds against the current laws'
                 else 'LAWS_CHANGED_SINCE_PASS: re-run the gate against the current laws' end);
end
$fn$;

revoke all on function public.thylora_code_gate_check_v1(jsonb) from public, anon, authenticated;
revoke all on function public.thylora_code_gate_enforce_v1() from public, anon, authenticated;
revoke all on function public.thylora_code_gate_readback_v1(uuid) from public, anon, authenticated;
grant execute on function public.thylora_code_gate_check_v1(jsonb) to service_role;
grant execute on function public.thylora_code_gate_readback_v1(uuid) to service_role;

insert into public.thylora_gate_of_gates_declaration
  (gate_key, gate_table, gate_code, title, scope, authority, evidence, fail_state, test, readback, version, owner,
   enforcement_layer, state, enforced_by_function, governs_tables)
values
  ('GOG-CODE-GATE','thylora_code_gate_runs','THY-CODE-GATE-001',
   'Code Gate: laws applied, verified before insertion, strengthened, strength verified',
   'Every code artifact an ambassador records as verified: SQL migrations, edge functions, repository files. Run ledger enforced by trigger. Interception of unregistered DDL and deployments is NOT yet active.',
   'Chairman Vyc',
   'A run row binding the baseline hash, the final hash, every current boot law with disposition, pre-insert verification, strengthening with what/why/how, and tests the baseline fails and the final passes',
   'The code may not be recorded PASS or presented as verified',
   'thylora_code_gate_check_v1 on a packet before insertion; the trigger re-runs it on every write and refuses PASS on any error',
   'thylora_code_gate_readback_v1(run_id): state, hashes, and whether the laws are unchanged since the PASS',
   'v1','THY-AGENT-CODE','DATABASE_TRIGGER','ACTIVE','thylora_code_gate_enforce_v1','["thylora_code_gate_runs"]'::jsonb)
on conflict (gate_key) do nothing;

-- Code Ambassador seat: PROPOSED only, held for Chairman approval; not written here.
