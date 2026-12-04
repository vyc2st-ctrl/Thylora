-- ============================================================================
-- WAREHOUSE STEP 4 — THE WIRING: movement events -> custody appends
-- Spec: warehouse-step4-wiring-BUILD-2026-12-01.md (same folder)
-- Upstream: warehouse-build-steps-1-3-DRAFT-2026-11-29.md §3.3/§3.4/§4.1,
--           Appendix A (the Step 3 migration, APPLIED + VERIFIED 2026-11-30)
--
-- STATUS: WRITTEN, NOT APPLIED (2026-12-01).
-- Application waits for a signed-in session and the apply+test protocol in
-- the spec §7 — TEST movements only; no product state changes at any step.
--
-- NAMING FLAG: this migration is written against the Step 3 objects as
-- applied per Appendix A —
--   public.thylora_goods_custody_chain
--   public.thylora_goods_custody_record_v1(...)
--   public.thylora_goods_custody_readback_v1(text)
-- The Step 4 tasking named them goods_custody_ledger / goods_custody_append.
-- The preflight below asserts the Appendix A names exist and STOPS with a
-- named error if the live project disagrees; correct this file to the live
-- names first, never apply blind.
--
-- WHAT IT CREATES (new objects only; alters no existing table's shape):
--   public.thylora_custody_wiring_ledger          — idempotency + failure log
--   public.thylora_custody_wire_event_v1(...)     — the one bridge function
--   public.thylora_custody_wiring_retry_v1()      — Failure Protocol reapply
--   public.thylora_custody_wiring_status_v1()     — read-back verification V2
--   trigger functions + triggers:
--     thylora_product_checkout_events   -> Hop 6   (shape read live 2026-11-30)
--     thylora_product_download_audit    -> evidence link only (shape read live)
--     thylora_store_shelf_assignments   -> Hop 4   (GUARDED: shape unconfirmed)
--     thylora_product_release_decisions -> Hop 5   (GUARDED: shape unconfirmed)
--     thylora_store_movement_map        -> its hop (GUARDED: shape unconfirmed)
-- Guarded triggers install only if the preflight finds the fields the
-- mapping needs; otherwise a NOTICE names the table + missing fields and
-- that trigger is skipped — the migration never fails mid-run on a guess.
--
-- HOUSE RULES CARRIED IN:
--   * Hop numbers reach the write function as smallint (6::smallint, never
--     a bare 6) — the 2026-11-30 T1 lesson.
--   * A movement already chained is never chained twice (claim-first ledger).
--   * A wiring failure never blocks the source write and is never silent:
--     it lands in the ledger with the verbatim error (Failure Protocol:
--     verify why -> repair -> reapply -> verified handoff -> escalate).
--   * Hop 5 without a Chairman approval reference and Hop 3 without a
--     receiving check are refused BY THE CHAIN's write function; the wiring
--     records the refusal and never supplies the missing value itself.
-- ============================================================================

begin;

-- ---------------------------------------------------------------------------
-- PREFLIGHT — the Step 3 chain objects must exist under the Appendix A
-- names, and the proven primitives must be reachable. Stop named, not mid-run.
-- ---------------------------------------------------------------------------
do $$
begin
  perform encode(extensions.digest('step4-wiring-preflight', 'sha256'), 'hex');

  if to_regclass('public.thylora_goods_custody_chain') is null then
    raise exception 'STEP4_PREFLIGHT_CHAIN_MISSING: public.thylora_goods_custody_chain not found — Step 3 must be applied first, or the live object names differ from Appendix A (see header naming flag); nothing applied';
  end if;

  if to_regprocedure('public.thylora_goods_custody_record_v1(text,text,smallint,text,text,text,timestamptz,text,text,text,text,boolean,text,text,text,text,boolean,text,boolean,bigint,jsonb)') is null then
    raise exception 'STEP4_PREFLIGHT_WRITE_FN_MISSING: thylora_goods_custody_record_v1 with the Appendix A signature not found; nothing applied';
  end if;

  if to_regprocedure('public.thylora_goods_custody_readback_v1(text)') is null then
    raise exception 'STEP4_PREFLIGHT_READBACK_FN_MISSING: thylora_goods_custody_readback_v1(text) not found; nothing applied';
  end if;

  if to_regclass('public.thylora_product_checkout_events') is null then
    raise exception 'STEP4_PREFLIGHT_CHECKOUT_MISSING: public.thylora_product_checkout_events not found (its shape was read live 2026-11-30; absence means the live project differs); nothing applied';
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- THE WIRING LEDGER — one row per (source event, action). The claim is the
-- idempotency mechanism: insert-first, ON CONFLICT DO NOTHING. Statuses:
--   PENDING           claimed, append not yet completed
--   CHAINED           append done; chain_seq + row_hash recorded
--   EVIDENCE_LINKED   E5 download rows: linked as Hop 6 evidence, no append
--   SKIPPED_NOT_APPROVAL  E3 decision rows that are not approvals
--   FAILED            append refused/failed; error_text verbatim; retryable
--   ESCALATED         failed 3rd attempt; waits for a human decision
-- ---------------------------------------------------------------------------
create table if not exists public.thylora_custody_wiring_ledger (
  id            uuid primary key default gen_random_uuid(),
  source_table  text not null,
  source_key    text not null,
  action        text not null check (action in ('HOP_APPEND','EVIDENCE_LINK')),
  status        text not null default 'PENDING'
                  check (status in ('PENDING','CHAINED','EVIDENCE_LINKED',
                                    'SKIPPED_NOT_APPROVAL','FAILED','ESCALATED')),
  unit_serial   text null,
  product_key   text null,
  hop_no        smallint null,
  chain_seq     bigint null,
  row_hash      text null,
  attempts      int not null default 0,
  error_text    text null,
  payload       jsonb not null default '{}'::jsonb,
  claimed_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  unique (source_table, source_key, action)
);

create index if not exists thylora_custody_wiring_ledger_status_idx
  on public.thylora_custody_wiring_ledger (status, source_table);

alter table public.thylora_custody_wiring_ledger enable row level security;
-- No anon/authenticated policies: same posture as the chain itself.

-- ---------------------------------------------------------------------------
-- Helpers: payload field picking (first non-empty key wins), test detection.
-- ---------------------------------------------------------------------------
create or replace function public.thylora_custody_pick_v1(
  p_payload jsonb, variadic p_keys text[]
) returns text
language plpgsql immutable as $$
declare
  k text;
  v text;
begin
  foreach k in array p_keys loop
    v := p_payload ->> k;
    if v is not null and length(btrim(v)) > 0 then
      return v;
    end if;
  end loop;
  return null;
end $$;

create or replace function public.thylora_custody_is_test_v1(
  p_payload jsonb, p_product_key text
) returns boolean
language plpgsql immutable as $$
begin
  return coalesce(p_product_key, '') like 'TEST-%'
      or coalesce(p_payload ->> 'is_test', '') in ('true','t','1')
      or coalesce(p_payload ->> 'record_kind', '') = 'TEST'
      or coalesce(p_payload ->> 'truth_class', '') = 'TEST_RECORD';
end $$;

-- ---------------------------------------------------------------------------
-- THE BRIDGE — one function every trigger calls.
-- Claim -> map -> append -> record outcome. Never raises into the source
-- write: an append failure is captured on the claim row (Failure Protocol).
-- Returns a jsonb outcome for callers/tests; triggers ignore it.
-- ---------------------------------------------------------------------------
create or replace function public.thylora_custody_wire_event_v1(
  p_source_table text,
  p_source_key   text,
  p_payload      jsonb
) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  v_action      text;
  v_claim_id    uuid;
  v_product_key text;
  v_unit_serial text;
  v_is_test     boolean;
  v_hop         smallint;
  v_hop_type    text;
  v_from        text;
  v_to          text;
  v_occurred    timestamptz;
  v_shelf_key   text;
  v_release_ref text;
  v_order_ref   text;
  v_delivery    boolean;
  v_hash_ver    boolean;
  v_decision    text;
  v_result      jsonb;
  v_err         text;
begin
  -- Action by source: downloads link evidence; everything else appends a hop.
  v_action := case when p_source_table = 'thylora_product_download_audit'
                   then 'EVIDENCE_LINK' else 'HOP_APPEND' end;

  -- 1. CLAIM (idempotency): a movement already claimed is never chained twice.
  insert into public.thylora_custody_wiring_ledger
    (source_table, source_key, action, payload)
  values (p_source_table, p_source_key, v_action, coalesce(p_payload, '{}'::jsonb))
  on conflict (source_table, source_key, action) do nothing
  returning id into v_claim_id;

  if v_claim_id is null then
    return jsonb_build_object('outcome', 'ALREADY_CLAIMED',
      'source_table', p_source_table, 'source_key', p_source_key);
  end if;

  -- From here the claim is ours; any failure is recorded on it, not raised.
  begin
    v_product_key := public.thylora_custody_pick_v1(p_payload,
                       'product_key', 'product_code');
    v_is_test := public.thylora_custody_is_test_v1(p_payload, v_product_key);
    v_occurred := coalesce(
      nullif(public.thylora_custody_pick_v1(p_payload,
        'occurred_at','assigned_at','decided_at','created_at'), '')::timestamptz,
      now());

    -- 2a. E5 — download audit: evidence link only, no append.
    if v_action = 'EVIDENCE_LINK' then
      update public.thylora_custody_wiring_ledger
        set status = 'EVIDENCE_LINKED', product_key = v_product_key,
            attempts = attempts + 1, updated_at = now()
        where id = v_claim_id;
      return jsonb_build_object('outcome', 'EVIDENCE_LINKED',
        'source_table', p_source_table, 'source_key', p_source_key);
    end if;

    -- 2b. MAP by source table.
    if p_source_table = 'thylora_product_checkout_events' then
      -- Hop 6 · STORE_TO_BUYER (spec §3.1)
      v_hop := 6::smallint; v_hop_type := 'STORE_TO_BUYER';
      v_order_ref := public.thylora_custody_pick_v1(p_payload, 'external_order_id');
      v_unit_serial := coalesce(
        public.thylora_custody_pick_v1(p_payload, 'unit_serial', 'serial'),
        case when v_product_key is not null and v_order_ref is not null
             then v_product_key || ':' || v_order_ref end);
      v_from := 'STORE';
      v_to := coalesce(public.thylora_custody_pick_v1(p_payload, 'buyer_ref'),
                       'BUYER_REF_MISSING');
      v_delivery := case
        when upper(coalesce(p_payload ->> 'delivery_state', '')) in
             ('DELIVERED','FULFILLED','COMPLETE','COMPLETED') then true
        when p_payload ->> 'delivery_state' is null then null
        else false end;

    elsif p_source_table = 'thylora_store_shelf_assignments' then
      -- Hop 4 · WAREHOUSE_TO_SHELF (spec §3.2)
      v_hop := 4::smallint; v_hop_type := 'WAREHOUSE_TO_SHELF';
      v_unit_serial := public.thylora_custody_pick_v1(p_payload,
                         'unit_serial', 'serial');
      v_shelf_key := public.thylora_custody_pick_v1(p_payload,
                       'shelf_key', 'shelf_id', 'shelf');
      v_from := coalesce(public.thylora_custody_pick_v1(p_payload,
                  'from_holder', 'from_location'), 'WAREHOUSE');
      v_to := case when v_shelf_key is not null
                   then 'SHELF:' || v_shelf_key else 'SHELF' end;

    elsif p_source_table = 'thylora_product_release_decisions' then
      -- Hop 5 · SHELF_TO_STORE_RELEASE, approvals only (spec §3.3)
      v_decision := upper(coalesce(public.thylora_custody_pick_v1(p_payload,
                      'decision', 'status', 'decision_state'), ''));
      if v_decision not in ('APPROVED','RELEASE','RELEASED','GO') then
        update public.thylora_custody_wiring_ledger
          set status = 'SKIPPED_NOT_APPROVAL', product_key = v_product_key,
              attempts = attempts + 1, updated_at = now()
          where id = v_claim_id;
        return jsonb_build_object('outcome', 'SKIPPED_NOT_APPROVAL',
          'source_table', p_source_table, 'source_key', p_source_key);
      end if;
      v_hop := 5::smallint; v_hop_type := 'SHELF_TO_STORE_RELEASE';
      v_unit_serial := public.thylora_custody_pick_v1(p_payload,
                         'unit_serial', 'serial');
      v_shelf_key := public.thylora_custody_pick_v1(p_payload,
                       'shelf_key', 'shelf_id', 'shelf');
      v_release_ref := 'decision:' || p_source_key ||
        coalesce(';approval:' || public.thylora_custody_pick_v1(p_payload,
          'approval_ref', 'chairman_approval_ref', 'approved_by'), '');
      v_from := case when v_shelf_key is not null
                     then 'SHELF:' || v_shelf_key else 'SHELF' end;
      v_to := 'STORE';

    elsif p_source_table = 'thylora_store_movement_map' then
      -- Executed movement rows only; the hop is the row's own (spec §3.4)
      v_decision := upper(coalesce(public.thylora_custody_pick_v1(p_payload,
                      'status', 'movement_state', 'state'), ''));
      if v_decision not in ('EXECUTED','COMPLETED','DONE','MOVED') then
        update public.thylora_custody_wiring_ledger
          set status = 'SKIPPED_NOT_APPROVAL', product_key = v_product_key,
              attempts = attempts + 1, updated_at = now()
          where id = v_claim_id;
        return jsonb_build_object('outcome', 'SKIPPED_PLAN_ROW',
          'source_table', p_source_table, 'source_key', p_source_key);
      end if;
      v_hop := nullif(public.thylora_custody_pick_v1(p_payload,
                 'hop_no', 'hop', 'stage'), '')::smallint;
      if v_hop is null or v_hop < 1 or v_hop > 6 then
        raise exception 'STEP4_HOP_UNREADABLE: movement row names no hop in 1..6';
      end if;
      v_hop_type := (array['MAKER_TO_FACTORY','FACTORY_TO_TRUCK',
        'TRUCK_TO_WAREHOUSE_RECEIVING','WAREHOUSE_TO_SHELF',
        'SHELF_TO_STORE_RELEASE','STORE_TO_BUYER'])[v_hop];
      v_unit_serial := public.thylora_custody_pick_v1(p_payload,
                         'unit_serial', 'serial');
      v_from := public.thylora_custody_pick_v1(p_payload,
                  'from_holder', 'from_location');
      v_to := public.thylora_custody_pick_v1(p_payload,
                'to_holder', 'to_location');
      v_shelf_key := public.thylora_custody_pick_v1(p_payload,
                       'shelf_key', 'shelf_id', 'shelf');
      v_hash_ver := nullif(public.thylora_custody_pick_v1(p_payload,
                      'hash_verified', 'receiving_check',
                      'condition_verified'), '')::boolean;
      v_release_ref := public.thylora_custody_pick_v1(p_payload,
                         'release_decision_ref', 'approval_ref');
      v_order_ref := public.thylora_custody_pick_v1(p_payload,
                       'order_ref', 'external_order_id');
      if v_from is null or v_to is null then
        raise exception 'STEP4_HOLDER_MISSING: a hop with an unnamed hand is not a custody record';
      end if;

    else
      raise exception 'STEP4_UNKNOWN_SOURCE: no mapping for source table %',
        p_source_table;
    end if;

    if v_unit_serial is null then
      raise exception 'STEP4_UNIT_SERIAL_MISSING: source row names no unit; a custody chain cannot carry an unnamed unit';
    end if;
    if v_product_key is null then
      raise exception 'STEP4_PRODUCT_KEY_MISSING: source row names no product';
    end if;

    -- 3. APPEND — hop number passed as smallint (2026-11-30 T1 lesson).
    v_result := public.thylora_goods_custody_record_v1(
      v_unit_serial, v_product_key, v_hop::smallint, v_hop_type,
      v_from, v_to, v_occurred,
      'step4-wiring:' || p_source_table,
      case when v_is_test then 'TEST_RECORD' else 'BACKEND_VERIFIED' end,
      case when v_is_test then 'TEST' else 'HOP' end,
      null,               -- unit_hash: not carried by source rows today
      v_hash_ver,         -- hash_verified (Hop 3 gate lives in the write fn)
      null,               -- condition_note
      v_shelf_key,
      v_release_ref,      -- Hop 5: write fn refuses without it — by design
      v_order_ref,        -- Hop 6: write fn refuses without it — by design
      v_delivery,
      p_source_table || ':' || p_source_key,   -- evidence_ref
      v_is_test,
      null,               -- supersedes_chain_seq (corrections are not wiring)
      jsonb_build_object(
        'wiring_version', 'STEP4-2026-12-01',
        'source_table', p_source_table,
        'source_key', p_source_key,
        'unit_serial_derivation',
          case when p_source_table = 'thylora_product_checkout_events'
                 and public.thylora_custody_pick_v1(p_payload,
                       'unit_serial','serial') is null
               then 'product_key || '':'' || external_order_id (one order = one delivered unit)'
               else 'source row field' end)
    );

    -- 4. RECORD the outcome on the claim.
    update public.thylora_custody_wiring_ledger
      set status = 'CHAINED', unit_serial = v_unit_serial,
          product_key = v_product_key, hop_no = v_hop,
          chain_seq = (v_result ->> 'chain_seq')::bigint,
          row_hash = v_result ->> 'row_hash',
          attempts = attempts + 1, error_text = null, updated_at = now()
      where id = v_claim_id;

    return jsonb_build_object('outcome', 'CHAINED',
      'chain_seq', v_result ->> 'chain_seq',
      'row_hash', v_result ->> 'row_hash',
      'unit_serial', v_unit_serial, 'hop_no', v_hop);

  exception when others then
    -- Failure Protocol: capture verbatim, never raise into the source write.
    v_err := sqlerrm;
    update public.thylora_custody_wiring_ledger
      set status = 'FAILED', unit_serial = v_unit_serial,
          product_key = v_product_key, hop_no = v_hop,
          attempts = attempts + 1, error_text = v_err, updated_at = now()
      where id = v_claim_id;
    return jsonb_build_object('outcome', 'FAILED', 'error', v_err,
      'source_table', p_source_table, 'source_key', p_source_key);
  end;
end $$;

-- ---------------------------------------------------------------------------
-- RETRY — the Failure Protocol's reapply step. Reprocesses FAILED/PENDING
-- claims by replaying their stored payloads through the bridge. A claim
-- whose append provably never landed (chain_seq is null) is freed and
-- re-claimed by the replay; its cumulative attempt count is carried onto
-- the fresh claim. A claim reaching its 3rd attempt becomes ESCALATED and
-- is left for a human decision; nothing escalated is force-appended.
-- CHAINED claims are never freed — a chained movement cannot be re-chained.
-- ---------------------------------------------------------------------------
create or replace function public.thylora_custody_wiring_retry_v1()
returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  r record;
  v_freed int := 0;
  v_escalated int := 0;
  v_outcome jsonb;
  v_results jsonb := '[]'::jsonb;
begin
  for r in
    select * from public.thylora_custody_wiring_ledger
    where status in ('FAILED','PENDING') and chain_seq is null
    order by claimed_at
  loop
    if r.attempts >= 3 then
      update public.thylora_custody_wiring_ledger
        set status = 'ESCALATED', updated_at = now()
        where id = r.id;
      v_escalated := v_escalated + 1;
      continue;
    end if;
    -- Free the claim so the bridge can re-claim and re-run this one event.
    delete from public.thylora_custody_wiring_ledger where id = r.id;
    v_freed := v_freed + 1;
    v_outcome := public.thylora_custody_wire_event_v1(
      r.source_table, r.source_key, r.payload);
    -- Carry the attempt history onto the fresh claim: the bridge counted
    -- this replay as attempt 1; restore the true cumulative count.
    update public.thylora_custody_wiring_ledger
      set attempts = r.attempts + 1, updated_at = now()
      where source_table = r.source_table and source_key = r.source_key
        and action = r.action;
    v_results := v_results || jsonb_build_object(
      'source_table', r.source_table, 'source_key', r.source_key,
      'outcome', v_outcome);
  end loop;
  return jsonb_build_object('replayed', v_freed, 'escalated', v_escalated,
    'results', v_results);
end $$;

-- ---------------------------------------------------------------------------
-- STATUS — read-back verification V2 (spec §6). A wiring run is clean only
-- when FAILED = 0, ESCALATED = 0, PENDING = 0.
-- ---------------------------------------------------------------------------
create or replace function public.thylora_custody_wiring_status_v1()
returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  v_counts jsonb;
  v_open jsonb;
begin
  select coalesce(jsonb_agg(jsonb_build_object(
           'source_table', source_table, 'status', status, 'n', n)), '[]'::jsonb)
    into v_counts
  from (select source_table, status, count(*) n
        from public.thylora_custody_wiring_ledger
        group by source_table, status) c;

  select coalesce(jsonb_agg(jsonb_build_object(
           'source_table', source_table, 'source_key', source_key,
           'status', status, 'attempts', attempts,
           'error_text', error_text)), '[]'::jsonb)
    into v_open
  from public.thylora_custody_wiring_ledger
  where status in ('FAILED','ESCALATED','PENDING');

  return jsonb_build_object('counts', v_counts, 'open_items', v_open,
    'clean', not exists (select 1 from public.thylora_custody_wiring_ledger
                          where status in ('FAILED','ESCALATED','PENDING')));
end $$;

-- ---------------------------------------------------------------------------
-- TRIGGER FUNCTIONS — thin: hand the row to the bridge. Source key: the
-- row's own stable key (event_key, else id, else payload md5).
-- ---------------------------------------------------------------------------
create or replace function public.thylora_custody_wire_checkout_trg()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  perform public.thylora_custody_wire_event_v1(
    'thylora_product_checkout_events',
    coalesce(nullif(new.event_key, ''), new.id::text,
             md5(to_jsonb(new)::text)),
    to_jsonb(new));
  return new;
end $$;

create or replace function public.thylora_custody_wire_download_trg()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  perform public.thylora_custody_wire_event_v1(
    'thylora_product_download_audit',
    coalesce(new.id::text, md5(to_jsonb(new)::text)),
    to_jsonb(new));
  return new;
end $$;

create or replace function public.thylora_custody_wire_assignment_trg()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  perform public.thylora_custody_wire_event_v1(
    'thylora_store_shelf_assignments',
    coalesce(to_jsonb(new) ->> 'id', md5(to_jsonb(new)::text)),
    to_jsonb(new));
  return new;
end $$;

create or replace function public.thylora_custody_wire_release_trg()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  perform public.thylora_custody_wire_event_v1(
    'thylora_product_release_decisions',
    coalesce(to_jsonb(new) ->> 'id', md5(to_jsonb(new)::text)),
    to_jsonb(new));
  return new;
end $$;

create or replace function public.thylora_custody_wire_movement_trg()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  perform public.thylora_custody_wire_event_v1(
    'thylora_store_movement_map',
    coalesce(to_jsonb(new) ->> 'id', md5(to_jsonb(new)::text)),
    to_jsonb(new));
  return new;
end $$;

-- ---------------------------------------------------------------------------
-- TRIGGERS — E1/E5 install directly (shapes read live 2026-11-30).
-- Re-runnable: drop-by-name first.
-- ---------------------------------------------------------------------------
drop trigger if exists thylora_custody_wire_checkout
  on public.thylora_product_checkout_events;
create trigger thylora_custody_wire_checkout
  after insert on public.thylora_product_checkout_events
  for each row execute function public.thylora_custody_wire_checkout_trg();

drop trigger if exists thylora_custody_wire_download
  on public.thylora_product_download_audit;
create trigger thylora_custody_wire_download
  after insert on public.thylora_product_download_audit
  for each row execute function public.thylora_custody_wire_download_trg();

-- ---------------------------------------------------------------------------
-- TRIGGERS — E2/E3/E4 install GUARDED. Each installs only if its table
-- exists and carries at least the minimal fields its mapping can work
-- with; otherwise a NOTICE names what is missing and the trigger is
-- skipped (a designed outcome — read the table's shape, then install the
-- skipped trigger with the one-line CREATE TRIGGER in the spec §7 notes).
-- ---------------------------------------------------------------------------
do $$
declare
  v_cols text[];
begin
  -- E2 · shelf assignments -> Hop 4: needs a product field and a shelf field.
  if to_regclass('public.thylora_store_shelf_assignments') is not null then
    select array_agg(column_name) into v_cols from information_schema.columns
    where table_schema = 'public'
      and table_name = 'thylora_store_shelf_assignments';
    if v_cols && array['product_key','product_code']
       and v_cols && array['shelf_key','shelf_id','shelf'] then
      execute 'drop trigger if exists thylora_custody_wire_assignment
                 on public.thylora_store_shelf_assignments';
      execute 'create trigger thylora_custody_wire_assignment
                 after insert on public.thylora_store_shelf_assignments
                 for each row execute function
                   public.thylora_custody_wire_assignment_trg()';
      raise notice 'STEP4: E2 assignment trigger installed (Hop 4). NOTE: rows without a unit_serial/serial field will land as FAILED/STEP4_UNIT_SERIAL_MISSING by design.';
    else
      raise notice 'STEP4_DEFERRED_E2: thylora_store_shelf_assignments lacks a product field (product_key/product_code) or a shelf field (shelf_key/shelf_id/shelf) — trigger NOT installed; read the live shape and install per spec §7.';
    end if;
  else
    raise notice 'STEP4_DEFERRED_E2: table thylora_store_shelf_assignments not found — trigger NOT installed.';
  end if;

  -- E3 · release decisions -> Hop 5: needs a decision/status field.
  if to_regclass('public.thylora_product_release_decisions') is not null then
    select array_agg(column_name) into v_cols from information_schema.columns
    where table_schema = 'public'
      and table_name = 'thylora_product_release_decisions';
    if v_cols && array['decision','status','decision_state'] then
      execute 'drop trigger if exists thylora_custody_wire_release
                 on public.thylora_product_release_decisions';
      execute 'create trigger thylora_custody_wire_release
                 after insert on public.thylora_product_release_decisions
                 for each row execute function
                   public.thylora_custody_wire_release_trg()';
      raise notice 'STEP4: E3 release-decision trigger installed (Hop 5). Hop 5 still requires the approval reference — the chain write function enforces it.';
    else
      raise notice 'STEP4_DEFERRED_E3: thylora_product_release_decisions lacks a decision field (decision/status/decision_state) — trigger NOT installed; read the live shape and install per spec §7.';
    end if;
  else
    raise notice 'STEP4_DEFERRED_E3: table thylora_product_release_decisions not found — trigger NOT installed.';
  end if;

  -- E4 · movement map -> its hop: needs a status field and a hop field.
  if to_regclass('public.thylora_store_movement_map') is not null then
    select array_agg(column_name) into v_cols from information_schema.columns
    where table_schema = 'public'
      and table_name = 'thylora_store_movement_map';
    if v_cols && array['status','movement_state','state']
       and v_cols && array['hop_no','hop','stage'] then
      execute 'drop trigger if exists thylora_custody_wire_movement
                 on public.thylora_store_movement_map';
      execute 'create trigger thylora_custody_wire_movement
                 after insert or update on public.thylora_store_movement_map
                 for each row execute function
                   public.thylora_custody_wire_movement_trg()';
      raise notice 'STEP4: E4 movement-map trigger installed (executed rows only; plan rows chain nothing).';
    else
      raise notice 'STEP4_DEFERRED_E4: thylora_store_movement_map lacks a status field (status/movement_state/state) or a hop field (hop_no/hop/stage) — trigger NOT installed; read the live shape and install per spec §7.';
    end if;
  else
    raise notice 'STEP4_DEFERRED_E4: table thylora_store_movement_map not found — trigger NOT installed.';
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- GRANT LOCKDOWN — same posture as Step 3: service_role only.
-- ---------------------------------------------------------------------------
revoke all on function public.thylora_custody_pick_v1(jsonb, variadic text[])
  from public, anon, authenticated;
revoke all on function public.thylora_custody_is_test_v1(jsonb, text)
  from public, anon, authenticated;
revoke all on function public.thylora_custody_wire_event_v1(text, text, jsonb)
  from public, anon, authenticated;
revoke all on function public.thylora_custody_wiring_retry_v1()
  from public, anon, authenticated;
revoke all on function public.thylora_custody_wiring_status_v1()
  from public, anon, authenticated;
grant execute on function public.thylora_custody_wire_event_v1(text, text, jsonb)
  to service_role;
grant execute on function public.thylora_custody_wiring_retry_v1()
  to service_role;
grant execute on function public.thylora_custody_wiring_status_v1()
  to service_role;

commit;

-- ============================================================================
-- SELF-TEST — run immediately after applying, same signed-in session.
-- TEST rows only; no product state changes. (Spec §7, tests T-W1..T-W5.)
-- Hop numbers as smallint throughout — the 2026-11-30 T1 lesson.
--
-- T-W1 · Hop 6 wiring fires on a TEST checkout event:
--   insert into public.thylora_product_checkout_events
--     (event_key, product_key, source, external_order_id, buyer_ref,
--      amount_cents, currency, occurred_at, raw_payload, product_title,
--      delivery_state)
--   values
--     ('TEST-EVENT-STEP4-001', 'TEST-PRODUCT', 'step4-selftest',
--      'TEST-ORDER-STEP4-001', 'TEST BUYER', 0, 'USD', now(),
--      '{"is_test": true}'::jsonb, 'TEST PRODUCT', 'DELIVERED');
--   -- expect: one wiring claim, status CHAINED; one chain row for unit
--   -- 'TEST-PRODUCT:TEST-ORDER-STEP4-001' at hop 6, is_test true.
--   select * from public.thylora_custody_wiring_ledger
--     where source_key = 'TEST-EVENT-STEP4-001';
--
-- T-W2 · Idempotency — re-present the same event; expect ALREADY_CLAIMED
-- and NO new chain row:
--   select public.thylora_custody_wire_event_v1(
--     'thylora_product_checkout_events', 'TEST-EVENT-STEP4-001',
--     '{"product_key":"TEST-PRODUCT","external_order_id":"TEST-ORDER-STEP4-001","buyer_ref":"TEST BUYER","delivery_state":"DELIVERED","is_test":true}'::jsonb);
--   select public.thylora_goods_custody_readback_v1(
--     'TEST-PRODUCT:TEST-ORDER-STEP4-001');   -- row_count still 1
--
-- T-W3 · Read-back verification (spec §6, V1 + V2):
--   select public.thylora_goods_custody_readback_v1(
--     'TEST-PRODUCT:TEST-ORDER-STEP4-001');   -- chain_valid true
--   select public.thylora_custody_wiring_status_v1();  -- clean true
--
-- T-W4 · Failure path — a TEST checkout event with NO order ref:
--   insert into public.thylora_product_checkout_events
--     (event_key, product_key, source, occurred_at, raw_payload)
--   values ('TEST-EVENT-STEP4-002', 'TEST-PRODUCT', 'step4-selftest',
--           now(), '{"is_test": true}'::jsonb);
--   -- expect: source row landed; NO chain row; one claim FAILED with
--   -- error GOODS_CUSTODY_ORDER_REF_REQUIRED (or STEP4_* if earlier).
--   select status, error_text from public.thylora_custody_wiring_ledger
--     where source_key = 'TEST-EVENT-STEP4-002';
--   -- repair: give the event its order ref, then reapply —
--   update public.thylora_product_checkout_events
--     set external_order_id = 'TEST-ORDER-STEP4-002'
--     where event_key = 'TEST-EVENT-STEP4-002';
--   delete from public.thylora_custody_wiring_ledger
--     where source_key = 'TEST-EVENT-STEP4-002' and status = 'FAILED';
--   select public.thylora_custody_wire_event_v1(
--     'thylora_product_checkout_events', 'TEST-EVENT-STEP4-002',
--     (select to_jsonb(e) from public.thylora_product_checkout_events e
--       where e.event_key = 'TEST-EVENT-STEP4-002'));
--   -- expect: outcome CHAINED; readback for
--   -- 'TEST-PRODUCT:TEST-ORDER-STEP4-002' chain_valid true.
--   -- (The retry function covers the same path for payloads already
--   -- complete; T-W4 replays manually because the SOURCE row changed.)
--
-- T-W5 · Append-only re-proof (spec §6, V3) — both must be refused:
--   update public.thylora_goods_custody_chain set condition_note = 'x'
--     where unit_serial = 'TEST-PRODUCT:TEST-ORDER-STEP4-001';
--     -- expect: ERROR GOODS_CUSTODY_APPEND_ONLY
--   delete from public.thylora_goods_custody_chain
--     where unit_serial = 'TEST-PRODUCT:TEST-ORDER-STEP4-001';
--     -- expect: ERROR GOODS_CUSTODY_APPEND_ONLY
--
-- Record all outputs verbatim in the spec file §8 (apply receipt).
-- ============================================================================
