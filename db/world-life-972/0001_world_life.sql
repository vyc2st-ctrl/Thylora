-- WR-WORLD-LIFE-972 · The world breathes on its own clock (Chairman custody 972).
-- Additive. Ties every resident and every hired worker to the EdereAirah clock (EA-TIME-829-DESIGN:
-- 33 SI-hour day, three 11-hour phases Aethon/Solin/Vell, anchor Day83 Aethon04:05 = 2026-09-17T14:05Z).
-- Each 5-minute tick moves people through their native day (commute, work, home life, sleep, rest days),
-- writes every change as an event, and clocks REAL measured hours for hired workers into timesheets
-- priced at their recorded REE rate (PROJECTED_NOT_PAID; no money moves).
-- Strengthened under THY-CODE-GATE-001: S1 hours bounded, S2 forward time, S3 one shift/day, S4 append-only history.
-- The daily rhythm below is a FORWARD DESIGN default (PROPOSED_DEFAULT_RHYTHM_972); the Chairman may change it.

create or replace function thylora_internal.ea_clock_v1(p_ts timestamptz default now()) returns jsonb
language sql immutable set search_path to 'pg_catalog' as $$
  with e as (select extract(epoch from p_ts - timestamptz '2026-09-17 14:05:00+00')::numeric + 14700 as s),
       d as (select floor(s/118800)::int as dn, (s - floor(s/118800)*118800) as sec from e)
  select jsonb_build_object(
    'continuous_day', 83 + dn,
    'native_hour', floor(sec/3600)::int,
    'native_minute', floor((sec - floor(sec/3600)*3600)/60)::int,
    'phase', (array['Aethon','Solin','Vell'])[1 + floor(sec/3600)::int / 11],
    'phase_hour', floor(sec/3600)::int % 11,
    'model','EA-TIME-829-DESIGN')
  from d;
$$;

create or replace function thylora_internal.world_life_activity_v1(p_group int, p_day int, p_hour int) returns text
language sql immutable as $$
  select case
    when p_hour / 11 = p_group then
      case when (p_day + p_group) % 6 = 0 then 'REST_DAY_HOME'
           when p_hour % 11 = 0 then 'COMMUTING_TO_WORK'
           when p_hour % 11 <= 9 then 'AT_WORK'
           else 'COMMUTING_HOME' end
    when p_hour / 11 = (p_group + 1) % 3 then
      case when (p_day + p_group) % 6 = 0 then 'REST_DAY_HOME' else 'HOME_LIFE' end
    else 'SLEEPING' end;
$$;

create table if not exists public.thylora_world_life_state (
  subject_key    text primary key,
  subject_kind   text not null check (subject_kind in ('RESIDENT','WORKER')),
  shift_group    int  not null check (shift_group between 0 and 2),
  activity       text not null,
  activity_since timestamptz not null,
  since_ea_day   int  not null,
  work_days      int  not null default 0,
  rest_days      int  not null default 0,
  hours_worked   numeric not null default 0,
  updated_at     timestamptz not null default now()
);
create table if not exists public.thylora_world_life_events (
  event_id     bigint generated always as identity primary key,
  subject_key  text not null,
  subject_kind text not null,
  ea_day       int  not null,
  ea_hour      int  not null,
  earth_at     timestamptz not null,
  from_activity text,
  to_activity  text not null
);
create table if not exists public.thylora_world_timesheets (
  timesheet_id   bigint generated always as identity primary key,
  employment_id  uuid not null,
  ea_day         int  not null,
  clock_in       timestamptz not null,
  clock_out      timestamptz not null,
  si_hours       numeric not null check (si_hours > 0 and si_hours <= 11),  -- S1: one native work phase max
  ree_rate       numeric,
  gross_ree_projected numeric,
  payment_state  text not null default 'PROJECTED_NOT_PAID',
  basis          text not null default 'MEASURED_BETWEEN_TICKS',
  check (clock_out > clock_in),          -- S2: time runs forward
  unique (employment_id, ea_day)         -- S3: one shift per worker per native day
);
alter table public.thylora_world_life_state  enable row level security;
alter table public.thylora_world_life_events enable row level security;
alter table public.thylora_world_timesheets  enable row level security;
revoke all on public.thylora_world_life_state, public.thylora_world_life_events, public.thylora_world_timesheets from public;

create or replace function thylora_internal.world_life_tick_v1(p_now timestamptz default now()) returns jsonb
language plpgsql set search_path to 'pg_catalog','public' as $$
declare
  c jsonb := thylora_internal.ea_clock_v1(p_now);
  cday int := (c->>'continuous_day')::int; hr int := (c->>'native_hour')::int;
  r record; st public.thylora_world_life_state%rowtype; tgt text; hrs numeric;
  moved int := 0; started int := 0; sheets int := 0;
begin
  if not pg_try_advisory_xact_lock(hashtext('thylora_world_life_tick_v1')) then
    return jsonb_build_object('status','SKIPPED_OVERLAP'); end if;
  if exists (select 1 from public.thylora_autonomy_runtime where singleton and (not enabled or kill_switch)) then
    return jsonb_build_object('status','PAUSED'); end if;

  for r in
    select resident_key as k, 'RESIDENT' as kind, abs(hashtext(resident_key)) % 3 as g, null::uuid as emp, null::numeric as rate
      from public.thylora_resident_execution_registry
    union all
    select e.id::text, 'WORKER',
           case e.schedule->>'shift_code' when 'SHIFT-A' then 0 when 'SHIFT-B' then 1 when 'SHIFT-C' then 2
                else abs(hashtext(e.id::text)) % 3 end,
           e.id, e.ree_pay_rate
      from public.worker_employment e where e.employment_state = 'ACTIVE_HIRED'
  loop
    tgt := thylora_internal.world_life_activity_v1(r.g, cday, hr);
    select * into st from public.thylora_world_life_state where subject_key = r.k;
    if not found then
      insert into public.thylora_world_life_state(subject_key, subject_kind, shift_group, activity, activity_since, since_ea_day)
      values (r.k, r.kind, r.g, tgt, p_now, cday);
      insert into public.thylora_world_life_events(subject_key, subject_kind, ea_day, ea_hour, earth_at, from_activity, to_activity)
      values (r.k, r.kind, cday, hr, p_now, null, tgt);
      started := started + 1;
    elsif st.activity <> tgt then
      if st.activity = 'AT_WORK' and r.emp is not null then
        hrs := least(round(extract(epoch from p_now - st.activity_since)::numeric / 3600, 2), 11);
        if hrs > 0 and not exists (select 1 from public.thylora_world_timesheets where employment_id = r.emp and ea_day = st.since_ea_day) then
          insert into public.thylora_world_timesheets(employment_id, ea_day, clock_in, clock_out, si_hours, ree_rate, gross_ree_projected)
          values (r.emp, st.since_ea_day, st.activity_since, p_now, hrs, r.rate, round(hrs * r.rate, 2));
          sheets := sheets + 1;
        end if;
      end if;
      insert into public.thylora_world_life_events(subject_key, subject_kind, ea_day, ea_hour, earth_at, from_activity, to_activity)
      values (r.k, r.kind, cday, hr, p_now, st.activity, tgt);
      update public.thylora_world_life_state
         set activity = tgt, activity_since = p_now, since_ea_day = cday, updated_at = p_now,
             work_days = work_days + case when st.activity = 'AT_WORK' then 1 else 0 end,
             rest_days = rest_days + case when tgt = 'REST_DAY_HOME' and st.activity <> 'REST_DAY_HOME' then 1 else 0 end,
             hours_worked = hours_worked + case when st.activity = 'AT_WORK'
                              then least(round(extract(epoch from p_now - st.activity_since)::numeric / 3600, 2), 11) else 0 end
       where subject_key = r.k;
      moved := moved + 1;
    end if;
  end loop;
  return jsonb_build_object('status','TICKED','clock',c,'started',started,'moved',moved,'timesheets',sheets);
end $$;

create or replace view public.thylora_world_pulse_v1 with (security_invoker = true) as
select thylora_internal.ea_clock_v1(now()) as clock,
       (select jsonb_object_agg(activity, n) from (select activity, count(*) n from public.thylora_world_life_state group by 1) a) as people_now,
       (select count(*) from public.thylora_world_life_state) as people_tracked,
       (select count(*) from public.thylora_world_life_events) as life_events_total,
       (select count(*) from public.thylora_world_timesheets) as timesheets_total,
       (select coalesce(sum(si_hours),0) from public.thylora_world_timesheets) as hours_worked_total,
       (select coalesce(sum(gross_ree_projected),0) from public.thylora_world_timesheets) as ree_earned_projected_total;
revoke all on public.thylora_world_pulse_v1 from public;

-- S4: life events and timesheets are the world's history; they can be added, never edited or erased.
create or replace function thylora_internal.world_history_append_only() returns trigger
language plpgsql as $$
begin
  raise exception 'WORLD_HISTORY_APPEND_ONLY: % is not allowed on %', tg_op, tg_table_name;
end $$;
drop trigger if exists thylora_world_life_events_append_only on public.thylora_world_life_events;
create trigger thylora_world_life_events_append_only before update or delete on public.thylora_world_life_events
  for each row execute function thylora_internal.world_history_append_only();
drop trigger if exists thylora_world_life_events_no_truncate on public.thylora_world_life_events;
create trigger thylora_world_life_events_no_truncate before truncate on public.thylora_world_life_events
  for each statement execute function thylora_internal.world_history_append_only();
drop trigger if exists thylora_world_timesheets_append_only on public.thylora_world_timesheets;
create trigger thylora_world_timesheets_append_only before update or delete on public.thylora_world_timesheets
  for each row execute function thylora_internal.world_history_append_only();
drop trigger if exists thylora_world_timesheets_no_truncate on public.thylora_world_timesheets;
create trigger thylora_world_timesheets_no_truncate before truncate on public.thylora_world_timesheets
  for each statement execute function thylora_internal.world_history_append_only();
revoke all on function thylora_internal.world_history_append_only() from public;
revoke all on function thylora_internal.world_life_tick_v1(timestamptz) from public;
