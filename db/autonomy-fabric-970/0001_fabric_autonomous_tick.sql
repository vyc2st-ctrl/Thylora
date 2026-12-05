-- WR-AUTONOMY-FABRIC-970 · Agents work and report without being prompted (Chairman custody 968/970).
-- Additive. Gives the autonomy worker real, safe, internal work: every hour it builds a proven-state
-- report (artifact + SHA-256) under executor THYLORA-FABRIC-AUTONOMOUS-001; on a later tick a
-- different identity, THYLORA-FABRIC-VERIFIER-001, recomputes the hash and only then marks it VERIFIED
-- and moves thylora_autonomy_runtime.last_success_at. Respects the global kill switch.
-- Strengthened under THY-CODE-GATE-001: S1 three-way hash agreement, S2 append-only evidence.

create table if not exists public.thylora_fabric_reports (
  report_id   bigint generated always as identity primary key,
  work_code   text not null unique,
  body        jsonb not null,
  body_sha256 text not null check (body_sha256 ~ '^[0-9a-f]{64}$'),
  created_at  timestamptz not null default now()
);
alter table public.thylora_fabric_reports enable row level security;
revoke all on public.thylora_fabric_reports from public;

create or replace function thylora_internal.fabric_report_body_v1() returns jsonb
language sql stable set search_path to 'pg_catalog','public' as $$
  select jsonb_build_object(
    'generated_at', now(),
    'fabric_states', (select jsonb_object_agg(coalesce(fabric_state,'UNCLASSIFIED'), n)
                        from (select fabric_state, count(*) n from public.thylora_execution_work_registry group by 1) x),
    'label_overstates', (select count(*) from public.thylora_execution_truth_v1 where label_overstates),
    'impact_queue', (select jsonb_object_agg(coalesce(status,'NULL'), n)
                       from (select status, count(*) n from public.thylora_change_impact_queue group by 1) x),
    'autonomy_tasks', (select jsonb_object_agg(state, n)
                         from (select state, count(*) n from public.thylora_autonomy_tasks group by 1) x),
    'idle_ticks_24h', (select count(*) from thylora_internal.worker_dispatch_receipts_v1
                         where started_at > now() - interval '24 hours' and status = 'IDLE_NO_SUPPORTED_JOB'));
$$;

create or replace function thylora_internal.fabric_autonomous_tick_v1() returns jsonb
language plpgsql set search_path to 'pg_catalog','public' as $$
declare
  exec_id constant text := 'THYLORA-FABRIC-AUTONOMOUS-001';
  ver_id  constant text := 'THYLORA-FABRIC-VERIFIER-001';
  swept int := 0; verified int := 0; failed int := 0; made text; body jsonb; sha text; rid bigint;
  r record; wc text; t0 timestamptz; began timestamptz := clock_timestamp(); res jsonb;
begin
  if not pg_try_advisory_xact_lock(hashtext('thylora_fabric_autonomous_tick_v1')) then
    return jsonb_build_object('status','SKIPPED_OVERLAP');
  end if;
  if exists (select 1 from public.thylora_autonomy_runtime where singleton and (not enabled or kill_switch)) then
    return jsonb_build_object('status','PAUSED');
  end if;

  swept := public.thylora_fabric_block_stale_heartbeats();

  -- VERIFY (separate identity, artifacts made on an earlier tick)
  for r in select w.work_code, w.artifact_sha256, f.report_id, f.body, f.body_sha256
             from public.thylora_execution_work_registry w
             join public.thylora_fabric_reports f on f.work_code = w.work_code
            where w.fabric_state = 'EVIDENCED' and w.executor_id = exec_id loop
    -- S1: three-way agreement: recomputed body hash = stored hash = hash recorded on the work item at make time
    if encode(sha256(convert_to(r.body::text,'UTF8')),'hex') = r.body_sha256 and r.body_sha256 = r.artifact_sha256 then
      update public.thylora_execution_work_registry
         set fabric_state = 'VERIFIED', verifier_id = ver_id, verified_at = clock_timestamp(),
             readback_ref = 'thylora_fabric_reports:' || r.report_id || '#sha256-recomputed', updated_at = clock_timestamp()
       where work_code = r.work_code;
      verified := verified + 1;
    else
      update public.thylora_execution_work_registry
         set fabric_state = 'BLOCKED', blocker_layer = 'WORKER_LOGIC',
             blocker_reason = 'ARTIFACT_HASH_MISMATCH on readback', updated_at = clock_timestamp()
       where work_code = r.work_code;
      failed := failed + 1;
    end if;
  end loop;
  if verified > 0 then
    update public.thylora_autonomy_runtime set last_success_at = clock_timestamp(), updated_at = clock_timestamp() where singleton;
  end if;

  -- MAKE (one report per UTC hour)
  wc := 'FAB-AUTO-REPORT-' || to_char(now() at time zone 'UTC','YYYYMMDD-HH24');
  if not exists (select 1 from public.thylora_execution_work_registry where work_code = wc) then
    t0 := clock_timestamp();
    insert into public.thylora_execution_work_registry
      (work_code, phase, work_item, owner_role, who, where_system, why, acceptance_test, state,
       fabric_state, executor_class, executor_id, captured_at, assigned_at, heartbeat_ttl_seconds, evidence)
    values (wc, 'AUTONOMOUS', 'Hourly proven-state report for the Chairman and ambassadors', 'SOFTWARE_AGENT_AUTONOMOUS', exec_id,
       'thylora_internal.fabric_autonomous_tick_v1', 'Chairman custody 968/970: agents work and report without prompting',
       'Body hash recomputed by a different verifier identity on a later tick', 'AUTONOMOUS_REPORT',
       'ASSIGNED', 'SOFTWARE_AGENT_AUTONOMOUS', exec_id, t0, t0, 600, '[]'::jsonb);
    update public.thylora_execution_work_registry
       set fabric_state = 'EXECUTING', started_at = clock_timestamp(), heartbeat_at = clock_timestamp()
     where work_code = wc;
    body := thylora_internal.fabric_report_body_v1();
    sha := encode(sha256(convert_to(body::text,'UTF8')),'hex');
    insert into public.thylora_fabric_reports(work_code, body, body_sha256) values (wc, body, sha) returning report_id into rid;
    update public.thylora_execution_work_registry
       set fabric_state = 'EVIDENCED', finished_at = clock_timestamp(),
           artifact_ref = 'thylora_fabric_reports:' || rid, artifact_sha256 = sha, updated_at = clock_timestamp()
     where work_code = wc;
    made := wc;
  end if;

  res := jsonb_build_object('status', case when made is not null or verified > 0 then 'WORKED' else 'NOTHING_DUE' end,
           'made', made, 'verified', verified, 'verify_failed', failed, 'stale_swept', swept);
  if made is not null or verified > 0 or failed > 0 or swept > 0 then
    insert into thylora_internal.worker_dispatch_receipts_v1(worker_code, trigger_source, started_at, finished_at, status, result)
    values (exec_id, 'cron:thylora-fabric-autonomous', began, clock_timestamp(), res->>'status', res);
  end if;
  return res;
end $$;

-- S2: reports are evidence; they can be added, never edited or removed.
create or replace function thylora_internal.fabric_reports_append_only() returns trigger
language plpgsql as $$
begin
  raise exception 'FABRIC_REPORT_APPEND_ONLY: % is not allowed on evidence', tg_op;
end $$;
drop trigger if exists thylora_fabric_reports_append_only on public.thylora_fabric_reports;
create trigger thylora_fabric_reports_append_only before update or delete on public.thylora_fabric_reports
  for each row execute function thylora_internal.fabric_reports_append_only();
drop trigger if exists thylora_fabric_reports_no_truncate on public.thylora_fabric_reports;
create trigger thylora_fabric_reports_no_truncate before truncate on public.thylora_fabric_reports
  for each statement execute function thylora_internal.fabric_reports_append_only();

revoke all on function thylora_internal.fabric_reports_append_only() from public;
revoke all on function thylora_internal.fabric_report_body_v1() from public;
revoke all on function thylora_internal.fabric_autonomous_tick_v1() from public;
