# WAREHOUSE BUILD — STEP 4: THE WIRING (movement events → custody appends)

**Date:** 2026-12-01 · **Status: WRITTEN, NOT APPLIED.** The migration that implements this spec sits beside this file (`warehouse-step4-wiring-MIGRATION-2026-12-01.sql`). Nothing in this step has touched the backend: no trigger exists yet, no source row has been chained by wiring, no product state has changed. Application waits for a signed-in session and runs the apply+test protocol in §7 of this file — TEST movements only.

**What Step 4 is:** Step 3 built the chain (one append-only, hash-linked table and its write/read-back functions, applied + self-tested 2026-11-30). Step 4 is the wiring that makes real warehouse movement *write itself into that chain as it happens*, so the chain of custody stops depending on anyone remembering to record a hop. Source of truth for everything upstream: `warehouse-build-steps-1-3-DRAFT-2026-11-29.md` §3.3–§3.4 (the chain), §4.1 (the live column shapes captured 2026-11-30), §2/S-2 and §2/S-5 (the two findings this wiring answers: sales recorded nothing back; the movement map never moved anything).

> **NAMING FLAG — read before applying.** The tasking for this step named the chain objects `public.goods_custody_ledger` / `goods_custody_append`. The applied Step 3 migration (build file Appendix A, verified live 2026-11-30) names them **`public.thylora_goods_custody_chain`**, **`public.thylora_goods_custody_record_v1(...)`**, **`public.thylora_goods_custody_readback_v1(...)`**, with the append-only guard raising `GOODS_CUSTODY_APPEND_ONLY`. This spec and its migration are written against the Appendix A names. The migration's preflight (§7, step 0) asserts those exact objects exist and stops with a named error if the live project disagrees — the apply session confirms the names from the live project before anything is created, and if the live names differ, the migration is corrected to the live names first, never applied blind.

---

## 1. THE SHAPE OF THE WIRING — ONE BRIDGE, THIN TRIGGERS

Every source table gets a thin trigger whose only job is to hand the changed row to **one bridge function**:

```
source row event ──▶ trigger (per table) ──▶ thylora_custody_wire_event_v1(source_table, source_key, payload jsonb)
                                                  │
                                                  ├─ 1. CLAIM   — idempotency ledger, insert-first (§4)
                                                  ├─ 2. MAP     — payload → custody fields (§3)
                                                  ├─ 3. APPEND  — thylora_goods_custody_record_v1(...) (§3)
                                                  └─ 4. RECORD  — outcome written back to the wiring ledger (§5)
```

Why one bridge: the field mapping, the idempotency rule, and the failure behavior then exist in exactly one place. A mapping fix is one function replacement, not five trigger rewrites. Triggers pass `to_jsonb(NEW)`, so the bridge reads fields by name from the payload and never depends on a trigger knowing column types.

**What the wiring deliberately is not:** it is not the movement map (S-5: the map stays a route *plan*; wiring fires on events that record movement that *happened* — an assignment made, a release decided, a checkout recorded). It is not a backfill (Step 7 owns historical orders #1004/#1005, evidence-marked; wiring only chains events from its install forward, plus TEST events). It never opens a shelf, never crosses Hop 5 on its own — Hop 5 rows are written only when a release-decision row carrying the Chairman's approval reference already exists (§3.3), because the chain's own write function refuses a Hop 5 without that reference.

---

## 2. WHICH EVENTS TRIGGER A CUSTODY APPEND

| # | Source event | Hop written | Why this event is the hop |
|---|---|---|---|
| E1 | `thylora_product_checkout_events` — INSERT | **6 · STORE_TO_BUYER** | A checkout event is the sale write-back S-2 found missing: five real orders, zero checkout rows. When a checkout row lands, the unit's final hop exists and must be chained in the same moment. |
| E2 | `thylora_store_shelf_assignments` — INSERT | **4 · WAREHOUSE_TO_SHELF** | An assignment row is the act of placing a unit on a shelf. The assignment *is* Hop 4. |
| E3 | `thylora_product_release_decisions` — INSERT of an approving decision | **5 · SHELF_TO_STORE_RELEASE** | A release decision row is where the Chairman's approval reference lives. Hop 5 chains from it — and only from an approving decision that carries the reference (§3.3). Non-approving decisions chain nothing. |
| E4 | `thylora_store_movement_map` — INSERT/UPDATE where the row records an *executed* movement | **1–6, per the row's own hop** | The map's 225 rows are plans (S-5). A plan row chains nothing. A row whose status records execution (`EXECUTED` / `COMPLETED` / `DONE` / `MOVED`) is a movement that happened and chains at the hop the row names. This is the only route by which Hops 1–3 (maker→factory→truck→warehouse) enter the chain until factory/truck systems write events of their own. |
| E5 | `thylora_product_download_audit` — INSERT | **no hop — evidence link only** | A download is not a custody transfer; it is the *delivery evidence* for Hop 6. The wiring records the link in its ledger (product, actor, time) so Hop 6's delivery verification can be checked against it, and appends nothing. Chaining a download as a hop would double-count the sale. |

**Schema certainty, stated honestly (SCHEMA-FIRST WRITE GATE):** E1 and E5 are built against column shapes read live 2026-11-30 (build file §4.1 — checkout events: 14 columns; download audit: 6). E2, E3, E4's source tables were counted live (34 / 34 / 225 rows) but their **column shapes were never captured**. The migration therefore installs E1+E5 unconditionally and installs E2/E3/E4 **guarded**: a preflight checks each table for the fields the mapping needs (§3); if they are present, the trigger is created; if not, the migration raises a NOTICE naming exactly which table and fields are missing and skips that trigger — it never fails mid-run and never guesses a column. The skipped triggers are then a one-line follow-up once the apply session reads those three tables' shapes (the §4 Q5 query pattern, extended).

---

## 3. THE FIELD MAPPING — source row → `thylora_goods_custody_record_v1(...)`

The write function's parameters (Appendix A): `p_unit_serial, p_product_key, p_hop_no (smallint), p_hop_type, p_from_holder, p_to_holder, p_occurred_at, p_recorded_by, p_truth_class, p_record_kind, p_unit_hash, p_hash_verified, p_condition_note, p_shelf_key, p_release_decision_ref, p_order_ref, p_delivery_verified, p_evidence_ref, p_is_test, p_supersedes_chain_seq, p_metadata`.

**Rule carried from the 2026-11-30 self-test:** every hop number reaches the write function as a **smallint** — in SQL literals that means `6::smallint`, never a bare `6`. Inside the bridge the hop is cast once (`v_hop::smallint`) before the call.

**Common to every hop:**
- `p_recorded_by` = `'step4-wiring:' || source_table` — the chain always shows the wiring wrote it, and from which table.
- `p_occurred_at` = the source row's own event timestamp (below per event) — never the wiring's `now()`; *when it happened* and *when it was recorded* (`recorded_at`, the chain's own default) stay separate facts.
- `p_evidence_ref` = `'<source_table>:<source_key>'` — every chained hop points back at the exact row that caused it.
- `p_metadata` carries `source_table`, `source_key`, the wiring version, and any derivation note (e.g. how a unit serial was derived).
- **TEST detection:** if the source row is marked test by its own fields (product key beginning `TEST-`, or a test flag in its payload), the hop is written with `p_is_test = true`, `p_record_kind = 'TEST'`, `p_truth_class = 'TEST_RECORD'`. Test movement shows as test in the chain forever — the wiring never launders a test into a real movement.
- Real (non-test) hops: `p_record_kind = 'HOP'`, `p_truth_class = 'BACKEND_VERIFIED'` (the hop is known because a backend event row records it — the weakest honest class the evidence supports, never upgraded by the wiring).

### 3.1 E1 — checkout event → Hop 6 `STORE_TO_BUYER`

Source columns (live shape, §4.1): `id, event_key, product_key, source, external_order_id, buyer_ref, amount_cents, currency, occurred_at, raw_payload, created_at, product_title, delivery_state, reaccess_state`.

| Custody parameter | From the checkout row |
|---|---|
| `p_product_key` | `product_key` |
| `p_unit_serial` | `product_key || ':' || external_order_id` — checkout rows carry no unit serial; one order = one delivered unit of that product, so the serial is derived deterministically and the derivation is stated in `p_metadata.unit_serial_derivation`. (If a future checkout shape carries a true serial, the mapping prefers it — the bridge checks `unit_serial`/`serial` payload keys first.) |
| `p_hop_no` / `p_hop_type` | `6::smallint` / `'STORE_TO_BUYER'` |
| `p_from_holder` | `'STORE'` (the store of record; `source` rides in metadata) |
| `p_to_holder` | `buyer_ref`; if null/empty → `'BUYER_REF_MISSING'` and metadata flags it — the hop is still chained (the sale happened) but the gap is visible, never silently filled |
| `p_occurred_at` | `occurred_at` |
| `p_order_ref` | `external_order_id` — **required at Hop 6** by the write function; a checkout row without one cannot chain and goes to the failure path (§5) with that exact reason |
| `p_delivery_verified` | `delivery_state` mapped: `DELIVERED`/`FULFILLED`/`COMPLETE`/`COMPLETED` → `true`; null → `null` (unknown, stated as unknown); anything else → `false` |
| `p_metadata` extras | `amount_cents`, `currency`, `delivery_state`, `reaccess_state`, `event_key` |

### 3.2 E2 — shelf assignment → Hop 4 `WAREHOUSE_TO_SHELF` *(guarded — shape unconfirmed)*

Fields the mapping needs from the assignment row (preflight asserts presence of a usable subset): a unit identifier (`unit_serial` or `serial`), a product identifier (`product_key` or `product_code`), a shelf identifier (`shelf_key` / `shelf_id` / `shelf`), a timestamp (`occurred_at` / `assigned_at` / `created_at`), holder fields if present.

| Custody parameter | From the assignment row |
|---|---|
| `p_unit_serial` | `unit_serial`/`serial` — **if the row names no unit, it cannot chain**: the wiring records a FAILED ledger entry with reason `UNIT_SERIAL_MISSING` (§5). A custody chain cannot carry an unnamed unit, and inventing one is forbidden. |
| `p_product_key` | `product_key`/`product_code` |
| `p_hop_no` / `p_hop_type` | `4::smallint` / `'WAREHOUSE_TO_SHELF'` |
| `p_from_holder` | holder field if present, else `'WAREHOUSE'` |
| `p_to_holder` | the shelf: `'SHELF:' || shelf identifier` |
| `p_shelf_key` | the shelf identifier — carried at Hop 4 per the chain's design |
| `p_occurred_at` | the row's assignment timestamp, else its `created_at` |

### 3.3 E3 — release decision → Hop 5 `SHELF_TO_STORE_RELEASE` *(guarded — shape unconfirmed)*

The bridge chains **only** a decision row whose decision/status field reads as an approval (`APPROVED` / `RELEASE` / `RELEASED` / `GO`). All other decisions are recorded in the wiring ledger as `SKIPPED_NOT_APPROVAL` — visible, not chained.

| Custody parameter | From the decision row |
|---|---|
| `p_unit_serial` / `p_product_key` | as E2 — a decision that names no unit cannot chain (FAILED, `UNIT_SERIAL_MISSING`) |
| `p_hop_no` / `p_hop_type` | `5::smallint` / `'SHELF_TO_STORE_RELEASE'` |
| `p_release_decision_ref` | `'<decision row key>'` plus the row's own approval reference (`approval_ref` / `chairman_approval_ref` / `approved_by`) when present, joined as `decision:<key>;approval:<ref>`. **Required at Hop 5** — the write function raises `GOODS_CUSTODY_RELEASE_REF_REQUIRED` without one, and that refusal is the Chairman's gate working as designed: the wiring cannot forge an approval, it can only record one that exists. A refusal here goes to the failure path (§5) and is *expected behavior* for any decision row that lacks the reference — it is reported, not repaired around. |
| `p_from_holder` | `'SHELF:' || shelf identifier` when the row names one, else `'SHELF'` |
| `p_to_holder` | `'STORE'` |
| `p_shelf_key` | the shelf identifier when present |
| `p_occurred_at` | the row's decision timestamp, else `created_at` |

### 3.4 E4 — executed movement-map row → its own hop *(guarded — shape unconfirmed)*

| Custody parameter | From the movement row |
|---|---|
| `p_hop_no` / `p_hop_type` | the row's hop (`hop_no` / `hop` / `stage`, 1–6) mapped to the chain's six hop types in order: 1 `MAKER_TO_FACTORY` · 2 `FACTORY_TO_TRUCK` · 3 `TRUCK_TO_WAREHOUSE_RECEIVING` · 4 `WAREHOUSE_TO_SHELF` · 5 `SHELF_TO_STORE_RELEASE` · 6 `STORE_TO_BUYER`. A row naming no readable hop cannot chain (FAILED, `HOP_UNREADABLE`). |
| `p_from_holder` / `p_to_holder` | the row's from/to fields (`from_holder`/`from_location`, `to_holder`/`to_location`); missing holder → FAILED, `HOLDER_MISSING` — a hop with an unnamed hand is not a custody record |
| `p_hash_verified` | **Hop 3 only:** the row's receiving-check field (`hash_verified` / `receiving_check` / `condition_verified`). The write function refuses Hop 3 without it (`GOODS_CUSTODY_RECEIVING_CHECK_REQUIRED`) — a unit is not "received clean" on silence, and the wiring does not invent the check. |
| `p_unit_serial` / `p_product_key` / `p_occurred_at` | as E2 |
| Hop 5 / Hop 6 via the map | the same required-reference rules as E3/E1 apply (`release_decision_ref` / `order_ref` from the row); missing → the write function's refusal → failure path |

### 3.5 E5 — download audit → evidence link, no append

Source columns (live shape, §4.1): `id, product_key, event_type, actor_ref, occurred_at, detail`. The wiring ledger records one `EVIDENCE_LINKED` entry per download row: product, actor, time, event type. Verification (§6) can then ask, for any Hop 6, whether a download row exists for the same product at or after the hop's `occurred_at` — supporting evidence for `delivery_verified`, gathered without pretending a download is a handoff.

---

## 4. THE IDEMPOTENCY RULE — a movement already chained is never chained twice

**The rule, in one line:** one source row produces at most one custody append per action, ever — no matter how many times the trigger fires, the migration is re-run, or the retry function runs.

**The mechanism — claim-first, in the wiring ledger.** New table `public.thylora_custody_wiring_ledger`, one row per (source event, action), with a UNIQUE constraint on `(source_table, source_key, action)`:

1. The bridge's first act is `INSERT ... ON CONFLICT DO NOTHING RETURNING id` — it *claims* the event.
2. **No row returned → the event was already claimed → the bridge exits having appended nothing.** This holds whether the earlier claim ended CHAINED, FAILED, or still PENDING: a duplicate append is impossible by construction, and a failed event is retried only through the deliberate retry path (§5), never by accidental re-fire.
3. Row returned → the bridge maps and appends, then writes the outcome (`chain_seq`, `row_hash`) into the claim row. The claim and the append are linked both ways: the ledger names the chain row; the chain row's `evidence_ref` names the source row.

`source_key` is the source row's own stable key: `event_key` for checkout events when present, else the row's `id`, else — for any guarded table whose key column is unknown — the md5 of the full row payload (stable for the same row content, so the same row re-presented claims the same key). Actions: `HOP_APPEND` (E1–E4), `EVIDENCE_LINK` (E5).

**Replay safety:** re-running the whole migration is a no-op for wiring state (all objects `IF NOT EXISTS` / `CREATE OR REPLACE`; triggers dropped-and-recreated by name). Replaying history is equally safe: pointing the bridge at an old source row claims it once; a second pass claims nothing.

---

## 5. FAILURE BEHAVIOR — the Failure Protocol, wired in

A wiring failure is never silent and never terminal-by-default. The protocol, as the Chairman set it: **verify why → repair → reapply → verified handoff → escalate.** In wiring terms:

1. **The source event is never lost.** Triggers do not raise into the source write. If the custody append fails, the source row (the checkout, the assignment, the decision) still lands — the warehouse's own record of what happened is not held hostage by the chain. The failure is captured in the wiring ledger instead: the claim row is marked `FAILED` with the **exact error text** (e.g. `GOODS_CUSTODY_ORDER_REF_REQUIRED…`), the attempt count, and the full payload for diagnosis.
2. **Verify why.** The ledger's FAILED rows are the diagnosis queue, readable in one query (§6). Each failure names its cause in the error itself — the write function was built to raise named errors, and the wiring preserves them verbatim rather than summarizing them away.
3. **Repair + reapply.** `thylora_custody_wiring_retry_v1()` reprocesses every `FAILED`/`PENDING` claim from its stored payload: fix the cause (a mapping correction, a source row completed, a reference supplied), run the retry, and the claim flips to `CHAINED` with its `chain_seq` recorded. The retry goes through the same claim — idempotency (§4) makes a double-append impossible even here.
4. **Verified handoff.** A repair is not "done" when the retry returns; it is done when the read-back verification (§6) passes for the affected unit — `chain_valid = true` and the hop present in the unit's chain.
5. **Escalate.** A claim that fails its **third** attempt is marked `ESCALATED` and the retry leaves it alone. Escalated claims surface in the wiring status (§6) for a human decision in a signed-in session — they are the wiring's way of saying *this one needs eyes*, with the error, the payload, and the attempt history attached. Nothing escalated is ever force-appended by the wiring.

**One failure class is not a defect:** Hop 5 refusals for missing Chairman approval references, and Hop 3 refusals for missing receiving checks, are the chain's gates working. They land in the ledger as FAILED with their named errors, they are reported as gate refusals (not wiring bugs), and they clear only when the real-world fact exists — an approval given, a check performed — never by the wiring supplying the missing value itself.

---

## 6. READ-BACK VERIFICATION — how a wiring run proves itself

A wiring run (install, retry pass, or any period's movement) is proven by three checks, all read-only, all runnable in the apply session and any later session:

**V1 — The chain re-verifies itself.** For every unit the run touched: `select public.thylora_goods_custody_readback_v1('<unit_serial>')` → **`chain_valid` must be `true`** and the expected hop must appear in `rows` with the `chain_seq` the wiring ledger recorded. (This is the same function whose T2 test passed 2026-11-30: row_count 1, chain_valid true.)

**V2 — Nothing is silently unchained.** `select public.thylora_custody_wiring_status_v1()` → counts by source table and status. A clean run reads: every claim `CHAINED` (or `EVIDENCE_LINKED` / `SKIPPED_NOT_APPROVAL` where those are the correct outcomes), **`FAILED` = 0, `ESCALATED` = 0, `PENDING` = 0**. Any nonzero failure count names its rows in the same output — the run is not called clean until they are repaired-and-reapplied (§5) or consciously accepted as gate refusals.

**V3 — The append-only lock still holds.** One UPDATE and one DELETE attempt against `thylora_goods_custody_chain` on a TEST row → both refused with `GOODS_CUSTODY_APPEND_ONLY` (the T3/T4 proof from 2026-11-30, re-run because the wiring adds new writers to the system and the lock must be re-proven under them).

The run's receipt — V1 outputs, V2 counts, V3 refusals — is recorded in this file (§8) when the apply session runs. Until then, Step 4's status is **SPECIFIED, NOT IMPLEMENTED**, stated plainly.

---

## 7. APPLY + TEST PROTOCOL — exact steps for the signed-in session

*Session requirement: the Chairman's signed-in Supabase session (project `thylora-dash`, ref `jvsdxhrfhtlgaknhjxlz`) or an equivalent service-role session. No product state changes at any step; the only inserts are TEST-marked rows.*

0. **Preflight read (before the migration).** Confirm the live chain object names (the naming flag at the head of this file): `select to_regclass('public.thylora_goods_custody_chain');` and the two function signatures in `pg_proc`. If the names differ from Appendix A's, stop and correct the migration to the live names first. Also read the column shapes of `thylora_store_shelf_assignments`, `thylora_product_release_decisions`, `thylora_store_movement_map` (the §4 Q5 pattern) so the guarded triggers' outcome is known before, not discovered after.
1. **Apply** `warehouse-step4-wiring-MIGRATION-2026-12-01.sql` in the SQL editor. Expected: it completes; its internal preflight either creates the E2/E3/E4 triggers or raises NOTICEs naming the missing fields (a NOTICE is a designed outcome, not a failure).
2. **T-W1 — Hop 6 wiring fires.** Insert one TEST checkout event (`product_key 'TEST-PRODUCT'`, `external_order_id 'TEST-ORDER-STEP4-001'`, a buyer ref, `delivery_state 'DELIVERED'`, the row marked test in its payload). Expect: exactly **one** new chain row — unit `TEST-PRODUCT:TEST-ORDER-STEP4-001`, hop `6::smallint`, `is_test = true`, `record_kind = 'TEST'` — and one wiring-ledger claim, status `CHAINED`, naming that `chain_seq`.
3. **T-W2 — Idempotency.** Re-present the same event (call the bridge again with the same payload, or re-run the retry function). Expect: **no** new chain row; the claim is unchanged. Then re-run the whole migration: expect no errors, no new rows.
4. **T-W3 — Read-back.** `thylora_goods_custody_readback_v1('TEST-PRODUCT:TEST-ORDER-STEP4-001')` → `chain_valid = true`, the Hop 6 row present. `thylora_custody_wiring_status_v1()` → the TEST claim CHAINED, zero FAILED/ESCALATED/PENDING.
5. **T-W4 — Failure path.** Insert one TEST checkout event **without** `external_order_id`. Expect: the source row lands; **no** chain row; one wiring claim `FAILED` with error `GOODS_CUSTODY_ORDER_REF_REQUIRED…`. Then supply the order ref (correct the test row / re-present a corrected payload), run `thylora_custody_wiring_retry_v1()`, and expect the claim to flip to `CHAINED` and V1 to pass for that unit. This test is the Failure Protocol proven end-to-end, not just described.
6. **T-W5 — Append-only re-proof (V3).** UPDATE and DELETE attempts on a TEST chain row → both refused, `GOODS_CUSTODY_APPEND_ONLY`.
7. **Record the receipt** in §8 of this file: date, session, T-W1…T-W5 outputs verbatim, which guarded triggers installed vs. deferred, and the V2 status counts. The TEST rows stay in both tables, marked TEST forever, as the permanent proof the wiring was tested — the same standing rule as Step 3's TEST row.

**What applying Step 4 changes and does not change:** it creates the wiring ledger, the bridge/retry/status functions, and the triggers. From that moment, *new* checkout events chain Hop 6 automatically (and assignments/decisions/executed movements chain theirs, where their triggers installed). It changes **no product state**: no readiness row, no shelf state, no listing, nothing released, nothing published. Historical sales (#1004/#1005) remain Step 7's evidence-marked backfill, untouched by this wiring.

---

## 8. APPLY RECEIPT — (empty until the signed-in session runs)

*Step 4 stands WRITTEN, NOT APPLIED as of 2026-12-01. This section is filled by the apply session, from live output, per §7 step 7.*
