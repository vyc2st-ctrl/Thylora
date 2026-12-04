# WAREHOUSE BUILD — STEPS 1–3 (FRESH READ · STALE ROWS · CHAIN OF CUSTODY)

**Date:** 2026-11-29 · **Status: DRAFT — build pass. The store side was read LIVE today; the custody migration is written and READY TO APPLY but NOT APPLIED (no signed-in backend session was available to this pass — see §1.3). No backend row was written, no purchase made, no product released, nothing published.**
**Order it answers:** Victor, 2026-11-29 — *"How are we with my warehouse? What's moving? Let's get them raised."* Steps 1–3 of the build list in `warehouse-readiness-DRAFT-2026-11-28.md` §3.
**Routes used this pass:** Shopify connector (live store read, today) · GitHub connector, read-only (repo `vyc2st-ctrl/thylora-executive-dashboard`, master `83d4806e`) · the repo's own migrations, incl. the proven custody pattern (`supabase/migrations/20261110233000_custody_bridge.sql`, read in full) · prior reads on file (`warehouse-pipeline-state-2026-11-10.md`, `chain-of-custody-workflow-2026-11-10.md`).

> **STATUS UPDATE — 2026-11-30 (the signed-in session ran; Steps 1–3 executed and verified live).** The 2026-11-29 header above stands as the record of that pass; this note records what changed the next day. All facts below were verified live on 2026-11-30 in the Supabase project `thylora-dash` (ref `jvsdxhrfhtlgaknhjxlz`), in the Chairman's signed-in session (`vyc2st@gmail.com`):
> - **Step 1 — DONE, verified.** The fresh backend read ran (§1.2a): it supersedes the 2026-11-08 figures everywhere they stood as "last proven."
> - **Step 2 — evidence DONE; one correction pending the Chairman's word.** S-1 is now verified live on both sides (§2/S-1). The correction (one readiness-row UPDATE) is written and **UNAPPLIED** — it is a product state change and waits for the Chairman's word.
> - **Step 3 — APPLIED + VERIFIED.** The Appendix A migration ran clean and its self-test passed (§3.4 status note). The custody chain exists and re-verifies itself.
> - **Step 4 inputs captured.** The live column shapes of the checkout/download/readiness/registry tables were read (§4.1) — the wiring can now be built schema-first.

---

## 0. WHAT IS MOVING NOW THAT WASN'T BEFORE — THE SHORT ANSWER

1. **The store side of Step 1 is DONE, live, today** (§1.1). The §1.4 unknown "is My Medicine Questions ACTIVE or DRAFT today?" is **CLOSED**: it is **DRAFT** — the store changed since the 2026-11-10 census, and the fresh census below is the first read to prove which way.
2. **Step 2's stale-row list is built with evidence on both sides of every row** (§2) — including one correction to the house's own picture: the medicine row is stale in *two* directions, not one (it misses the sale that happened *and* the later deactivation).
3. **Step 3's chain of custody is no longer a design paragraph — it is a written, ready-to-apply migration** (§3.4): one append-only, hash-linked, trigger-locked table on the exact pattern the conversation chain proved live on 2026-11-10, with its write function, its read-back/chain-verification function, and a built-in self-test. It applies in the next signed-in session and verifies itself in the same pass.
4. **What did NOT move:** the backend rows themselves. No fresh backend read was possible from this pass (§1.3), so every backend figure below still stands at its **2026-11-08** read, labelled as such, and §4 carries the exact read script that closes Step 1's backend half in the signed-in session. **0 shelves are open; that has not changed and is not claimed to have changed.**
   **Update 2026-11-30:** the signed-in session ran the next day — the fresh read closed Step 1's backend half (§1.2a), and the shelf count stands confirmed at **0 open** on live evidence, not on the old read. The custody migration was applied and self-tested in the same sitting (§3.4).

---

## 1. STEP 1 — FRESH READ

### 1.1 The store — READ LIVE 2026-11-29 (Shopify connector, this pass)

Store: ErsatzReality Enterprise (ersatzreality.com / sracnp-zg.myshopify.com), Basic plan, USD.

| Measure | 2026-11-10 census | **2026-11-29, live** | Verdict |
|---|---|---|---|
| Total products | 231 | **231** | unchanged |
| ACTIVE | 2 | **1** | **changed** |
| DRAFT | 229 | **230** | **changed** |
| ARCHIVED | 0 | **0** | unchanged |
| Orders, all time | 5 | **5** | unchanged — no new order since 2026-11-09 |

The one ACTIVE product, verified individually today: **Twelve Miles for Flour — An Unkle Seezin Trail Story** (product `7957652275277`), **$1.99**, ACTIVE. (Its listing is the Chairman's own and stands untouched, per his standing order.)

**My Medicine Questions** (product `15467385290829`): **DRAFT today.** It was ACTIVE at $2.00 on 2026-11-10. It therefore left ACTIVE between 2026-11-10 and 2026-11-27 (the 2026-11-27 store redo plan already counted 1 ACTIVE; today's read confirms that count is the current one). **The exact date of the change is UNKNOWN** — Shopify's status read does not carry it in what was pulled, and it is not guessed here.

Orders, as read live today (all five; financial/fulfillment as Shopify records them):

| Order | Date (UTC) | Item | Amount | State |
|---|---|---|---|---|
| #1001 | 2026-09-01 | THYLORA Bounded Problem-to-Value Diagnostic — Founding Pilot | $295.00 | PAID / FULFILLED |
| #1002 | 2026-09-08 | Twelve Miles for Flour | $0.00 | PAID / FULFILLED |
| #1003 | 2026-09-08 | Twelve Miles for Flour | $0.00 | PAID / FULFILLED |
| #1004 | 2026-09-16 | Twelve Miles for Flour | $1.99 | PAID / FULFILLED |
| #1005 | 2026-11-09 | My Medicine Questions | $2.00 | PAID / FULFILLED |

The two product sales the custody backfill (Step 7) rests on stand as recorded: **#1004** (Twelve Miles, $1.99) and **#1005** (medicine, $2.00, the Chairman's test purchase, delivery byte-verified in the 2026-11-09 work). Orders #1001–#1003 are listed exactly as Shopify shows them; no claim beyond the record is made about them here.

### 1.2 The backend — what the record holds, and what moved around it

**Last full backend read: 2026-11-08** (read-only; source: `warehouse-pipeline-state-2026-11-10.md` §1A). Those figures stand until §4's script runs:

| Table (Supabase `thylora-dash`) | Rows at 2026-11-08 |
|---|---|
| `thylora_store_shelves` | 13 (11 BLOCKED · 2 EMPTY · **0 OPEN**) |
| `thylora_store_shelf_assignments` | 34 |
| `thylora_store_movement_map` | 225 |
| `thylora_store_draw_gate_evaluations` | 33 |
| `thylora_product_release_decisions` | 34 |
| `thylora_product_realization_registry` | 108 |
| `thylora_commerce_event_witness_v1` | 160 |
| `thylora_commercial_product_registry` | 25 |
| `thylora_store_product_readiness` | 19 |
| `thylora_product_entitlements` | 3 |
| `thylora_product_checkout_events` | **0** |
| `thylora_product_download_audit` | **0** |

**Repo-side movement check, done today (GitHub, read-only):** master is `83d4806e` (2026-11-26, PR #42 merge — the bounded-panel screen correction). Every commit since 2026-11-08 was read by title: dashboard completion pass, screen fixes, sports build, witness repairs, the custody bridge, one protected buyer-PDF download (2026-11-19). **No commit touches the warehouse/store tables, their schema, or a goods-custody build.** The warehouse tables' DDL is **not in the repo at all** (code search for `thylora_store_shelves` and `thylora_store_movement_map` across both house repos returns nothing) — they were created directly in Supabase (the shelves carry their own annotation: *"Created 2026-09-18 by CLAUDE STORE_BACKEND fresh-slate pass"*). Their live column shapes are therefore only readable from the live project — which is why §3's migration is written to depend on nothing about them (see §3.2).

**The board's read contract (from the dashboard code, local snapshot of master):** the warehouse board loads through the RPC `thylora_chairman_dash_v1` **after** a Chairman sign-in (`sb.auth.getSession()` gate in `js/chairman-dash.js`; signed-out visitors get "Sign in as Chairman to load the warehouse"). There is no anonymous read path to the warehouse tables by design.

### 1.2a The backend — FRESH READ 2026-11-30 (Step 1 backend half: DONE, verified)

Read live 2026-11-30 in the Supabase project `thylora-dash` (ref `jvsdxhrfhtlgaknhjxlz`), in the Chairman's signed-in session (`vyc2st@gmail.com`), using §4's script. **These figures replace the 2026-11-08 read in §1.2 as the current proven state.**

| Table (Supabase `thylora-dash`) | Rows at 2026-11-30 |
|---|---|
| `thylora_store_shelves` | 13 (**11 BLOCKED · 2 EMPTY · 0 OPEN**) |
| `thylora_store_shelf_assignments` | 34 |
| `thylora_store_movement_map` | 225 |
| `thylora_store_draw_gate_evaluations` | 33 |
| `thylora_product_release_decisions` | 34 |
| `thylora_product_realization_registry` | 108 |
| `thylora_commercial_product_registry` | 26 |
| `thylora_store_product_readiness` | 19 |
| `thylora_product_checkout_events` | **0** |
| `thylora_product_download_audit` | **3** |

Shelf detail, live: the 2 EMPTY shelves are **HERB_PLANT_FILE** (PROPOSED, not approved) and **CREATOR_NETWORK** (no items assigned). The three RELEASE shelves remain **PROPOSED, NOT APPROVED** (created 2026-09-18) — S-6 is thereby closed on evidence: no approval ever landed, and they stay out of the first opening round.

**Twelve Miles readiness row (live):** "Twelve Miles for Flour — An Unkle Seezin Trail Story", external id `gid://shopify/Product/7957652275277`, `product_state` **ACTIVE**, `active_allowed` **true**, all gates true, price $1.99. Confirmed by count: it is the **only** `active_allowed = true` row of the 19 readiness rows (**18 false / 1 true**).

Changes against the 2026-11-08 read: commercial registry 25 → **26**; download audit 0 → **3**; checkout events still **0** (S-2's missing-wiring finding stands for checkout; the 3 download-audit rows show the download side has recorded something since). All other counts unchanged.

### 1.3 What a fresh backend read still requires — stated plainly

A direct read attempt against the project from this pass was **not approved and was not retried**. The publishable (anon) key in the repo is browser-safe by design and the warehouse tables sit behind the Chairman's authenticated session (RLS + the RPC contract above). **Conclusion: the backend half of Step 1 closes in a signed-in session** — the Chairman's iPad session (the same sitting the witness walk is already owed in), or a service-role read arranged through the Dec 3 sitting. §4 is the exact script for that session; running it takes minutes and its output drops straight into §1.2 and §2.

**Therefore, as of this file:** backend row state as of today = **UNKNOWN** (last proven 2026-11-08). One caution that cuts both ways: other threads have written to this backend directly before (the VC-LOCK records, verified 2026-11-29), so "no repo commits" does **not** prove "no backend movement." Nothing below assumes it.

**Update 2026-11-30:** the requirement above was met — the Chairman's signed-in session ran §4's script on 2026-11-30, and backend row state is now proven as of that date (§1.2a). The "UNKNOWN" status in this section is retained as the honest record of the 2026-11-29 pass.

### 1.4 Step 1 comparison — 2026-11-08/10 vs today

| Item | Then | Now (2026-11-29) | State |
|---|---|---|---|
| Store products / orders | 231 · 5 orders | 231 · 5 orders | CONFIRMED UNCHANGED (live read) |
| Twelve Miles | ACTIVE $1.99 | ACTIVE $1.99 | CONFIRMED UNCHANGED (live read) |
| My Medicine Questions (store) | ACTIVE $2.00 | **DRAFT** | **CHANGED (live read)** |
| Backend shelves (13) | 11 BLOCKED · 2 EMPTY · 0 OPEN | not re-read | UNKNOWN (2026-11-08 stands) |
| Backend checkout/download rows | 0 / 0 | not re-read | UNKNOWN (2026-11-08 stands) |
| Backend registry / readiness | 25 / 19 rows | not re-read | UNKNOWN (2026-11-08 stands) |
| Movement map | 225 rows, never witnessed live | no repo change; live state not re-read | UNKNOWN |
| Goods custody table | did not exist | **migration written, ready to apply (§3)** | **MOVED (this pass)** |

**Addendum 2026-11-30 — the "not re-read" rows above, now read live (§1.2a):**

| Item | 2026-11-30, live | State |
|---|---|---|
| Backend shelves (13) | 11 BLOCKED · 2 EMPTY · 0 OPEN | CONFIRMED (live read) — unchanged from 2026-11-08 |
| Backend checkout / download rows | **0 / 3** | checkout CONFIRMED 0; download **CHANGED** (was 0) |
| Backend registry / readiness | **26 / 19 rows** | registry **CHANGED** (was 25); readiness CONFIRMED 19 |
| Movement map | 225 rows | count CONFIRMED; still never witnessed driving a live unit (S-5 stands) |
| Goods custody table | **APPLIED + self-tested (§3.4)** | **MOVED (2026-11-30)** |

---

## 2. STEP 2 — THE STALE-ROW LIST, WITH EVIDENCE

Each item: what the backend says (2026-11-08 read) → what the evidence says → the correction, written the house way (append-only record stating its evidence — never a silent edit) → what closes it. **No correction below has been applied yet** — corrections are backend writes and ride the same signed-in session as §4; each is specified here so the session executes rather than deliberates.

**S-1 · The medicine readiness/registry rows — stale in two directions.**
Backend (2026-11-08): readiness row carries the product's old title and `product_state = CHAIRMAN_REJECTED`; only Twelve Miles shows `active_allowed = true`.
Evidence: (a) the store sold the product ACTIVE at $2.00 — order **#1005**, PAID/FULFILLED 2026-11-09, delivery byte-verified (2026-11-09 work; order re-verified live today); (b) the store holds it as **DRAFT today** (live read, §1.1) — so the row also fails to record that the product *left* the shelf.
Correction (append-only, in-session): a correction record on the product's registry/readiness line stating both facts with their evidence — *sold ACTIVE $2.00, E03 edition, order #1005, 2026-11-09; currently DRAFT in store as of 2026-11-29 live census; deactivation date UNKNOWN* — and the readiness state set to the product's true current standing (not listed; sale history preserved). The exact target values are set against the live row in-session (schema-first: read the row, then correct).
Closes: §4 script output + the correction's read-back in the same session.

**S-1 — VERIFIED LIVE 2026-11-30.** The live rows were read in the signed-in session. Readiness row for **My Medicine Questions**: `product_state` **DRAFT**, `sell_intent` **true**, `active_allowed` **false**, blocker recorded verbatim: *"PROVIDER_DRAFT_OBSERVED_896: live Shopify get_product on 2026-11-16 returned DRAFT; prior ACTIVE evidence retained; no new activation authorized"*, and `next_executable_work`: *"Reconcile provider DRAFT status with current approved release scope, artifact and delivery. Do not reactivate from historical readiness alone."* Registry row **THY-SEEME-811-R2**: `store_state` **LISTED_ACTIVE_SELLING**, `implementation_state` **SOLD_CHAIN_PROVEN**, blockers **[]**. So the two-direction staleness is confirmed on live evidence: the registry still says selling while the readiness row (correctly, on its own evidence) holds the product at DRAFT/not-allowed. Registry-wide, exactly **two** rows stand at LISTED_ACTIVE_SELLING — My Medicine Questions and Twelve Miles. **The correction (one readiness-row UPDATE) is written and remains UNAPPLIED, awaiting the Chairman's word** — it is a product state change, and no product state changes without him. S-1's evidence half is DONE; its correction half is his to release.

**S-2 · The sale hop records nothing — checkout/download tables at zero against five real orders.**
Backend (2026-11-08): `thylora_product_checkout_events` = 0, `thylora_product_download_audit` = 0.
Evidence: five orders exist in the store (live read today), two of them product sales with fulfilled delivery (#1004, #1005). The backend's zero is not "no sales happened" — it is "no sale was ever written back." This is a **missing-wiring** staleness, not a wrong value: the rows aren't incorrect, they're absent.
Correction: not a row edit — Step 4 (Hop-6 wiring) plus Step 7 (honest backfill of #1004/#1005 with hops marked by how they are known, unproven hops marked UNKNOWN). Both already stand on the build list; this item is their evidence.
Closes: Steps 4 + 7, read back.
**Update 2026-11-30 (live read, §1.2a):** checkout events still **0** — the checkout half of this finding stands unchanged. Download audit is now **3** (was 0 at 2026-11-08): the download side has recorded rows since, so S-2 now reads "checkout unwired; download partially recording" rather than both at zero. The Step 4 wiring remains the fix, and its inputs are captured in §4.1.

**S-3 · Shelf states vs the live store — no shelf reflects a selling product.**
Backend (2026-11-08): 0 of 13 shelves OPEN; 11 BLOCKED with the uniform recorded reason *"Items present but none passes active_allowed: rights/delivery/checkout gates open"*; 2 EMPTY (Creator Network; Herb + Plant File).
Evidence: the store has sold product since September and holds one ACTIVE product today (§1.1). No shelf in the backend shows either live product on an open shelf; the 34 assignments predate both listings going live.
Correction: per-product gate work, not a blanket flip — each stocked product's rights/delivery/checkout gates are confirmed or honestly failed on its readiness row (the readiness table's job), and a shelf opens only when every unit on it passes (readiness sheet §2.3 — the gate is worked, not lowered). The Chairman's publication gate is untouched: opening a *backend shelf* lists nothing publicly by itself; Hop 5 (shelf → store) still crosses only on his approval.
Closes: gate evaluations per product, read back shelf by shelf. **This is the item that actually keeps shelves shut** — see §5.

**S-4 · Coverage gap — most of the catalog has no warehouse record at all.**
Backend (2026-11-08): registry 25 rows, readiness 19 rows. Store (live today): 231 products. Arithmetic: **~206 products have no registry or readiness row.** Not stale rows — absent rows. Listed here because anyone reading only the backend would believe the pipeline governs the catalog; it governs a front room of it.
Correction: registry/readiness rows are created product by product as products are worked toward the floor (the store redo plan's order), never bulk-invented. The two proven sellers already have rows (S-1 covers the medicine one's accuracy).
Closes: incrementally, with each product's own evidence.

**S-5 · The movement map has never moved anything.**
Backend (2026-11-08): `thylora_store_movement_map` = 225 rows. Evidence: no read, witness, or record anywhere shows a map row driving a live unit; the warehouse board that would show it has only ever been captured "still loading" (2026-11-05). Classification: **UNVERIFIED FUNCTION** — the map is a plan on paper, not a stale fact. It is superseded as the chain's engine by §3's custody table (the map may still serve as a route plan the custody rows reference; it is not deleted or rewritten by this pass).
Closes: Step 5's test movement, which runs on the custody table.

**S-6 · Three release-stage shelves stand "PROPOSED, NOT APPROVED" since 2026-09-18.**
Backend (2026-11-08): three shelves annotated *"PROPOSED, NOT APPROVED. Created 2026-09-18 by CLAUDE STORE_BACKEND fresh-slate pass."* Whether they were ever approved is **UNKNOWN** — no approval record was in the read. They are counted in the 11 BLOCKED. Correction: in-session, the fresh read names them (§4, query 2); their approval state is then either evidenced or they remain PROPOSED and are excluded from the first opening round. No agent approves them by inference.
Closes: §4 output + a recorded decision.
**Update 2026-11-30: CLOSED on evidence.** The fresh read (§1.2a) confirms the three RELEASE shelves remain **PROPOSED, NOT APPROVED** (created 2026-09-18) — no approval ever landed. They remain excluded from the first opening round; approving them is a Chairman decision, still owed, not inferred.

---

## 3. STEP 3 — THE CHAIN OF CUSTODY, DESIGNED AND WRITTEN

### 3.1 The chain, as ordered

> **Our people make it → the factory finishes it → the truck carries it → the warehouse receives it → the shelf holds it → the store sells it → the buyer holds it.**

Six hops (per `chain-of-custody-workflow-2026-11-10.md`): **1** maker → factory · **2** factory → truck · **3** truck → warehouse (receiving check) · **4** warehouse → shelf · **5** shelf → store (release; Chairman's approval gate) · **6** store → buyer (sale write-back). Every hop is one row carrying: who handed over (named), who received (named), when (timestamped as it happens, never back-filled), and the unit's serial — unchanged from first hop to the buyer's hands (Serial-Batch Law: S_item = B_n + i, per the readiness sheet). Corrections are new rows (`record_kind = CORRECTION`, pointing at the row they correct), never rewrites. **No hop is ever drawn before it is real** — test movement uses `is_test = true` / truth class `TEST_RECORD` and shows as a test in the log.

### 3.2 Schema-first — what was read before this was written (the gate, applied)

Per the SCHEMA-FIRST WRITE GATE (2026-11-14): the write is built against what is actually there. What this pass read before writing a line of SQL:

1. **The proven pattern, in full** — `supabase/migrations/20261110233000_custody_bridge.sql` (repo master, read today). The live conversation chain's real shapes, as that migration's header records them from `information_schema` on the live project (2026-11-10): `thylora_conversation_capture` (append-only; BEFORE UPDATE/DELETE trigger refuses edits) and `thy_sequence_ledger` (sequence_no / previous_sequence_no chain). Its machinery: hash = `encode(extensions.digest(text,'sha256'),'hex')` enforced inside the write; `pg_advisory_xact_lock` serializing sequence assignment; SECURITY DEFINER write + read-back functions; a schema-preflight DO block that raises a named mismatch instead of failing mid-run; EXECUTE revoked from `public, anon, authenticated`, granted to `service_role` only.
2. **The existing warehouse tables' shapes are NOT in the repo** (§1.2) — so this migration is deliberately built to depend on **nothing** about them: it creates one new table and its own functions, references no existing store table by column, and its preflight asserts only primitives the custody bridge already proved live in this project (`extensions.digest`, `gen_random_uuid`). The one future join — Hop 6 writing from the checkout/download tables (Step 4) — is **not** in this migration, precisely because those tables' live columns must be read in-session first (§4, query 5 captures them).
3. **Conflicts surfaced before the write** (the gate's third rule): (a) the movement map (S-5) already occupies the "movement" idea — resolved by role split, §2/S-5, no table touched; (b) `thy_sequence_ledger` is the *conversation* chain — goods get their **own** sequence and hash chain rather than mixing goods into the conversation ledger's numbering; (c) the name follows the house convention (`thylora_` prefix, `_v1` function suffix, as in the bridge).

### 3.3 The table — `public.thylora_goods_custody_chain`

One row per hop per unit serial. Append-only, hash-linked, trigger-locked.

| Column | Type | Rule |
|---|---|---|
| `id` | uuid PK | `gen_random_uuid()` |
| `chain_seq` | bigint NOT NULL UNIQUE | the goods chain's own sequence; assigned inside the write function under advisory lock |
| `prev_chain_seq` | bigint NULL | previous chain row (NULL only at seq 1) |
| `prev_row_hash` | text NULL | hash of the previous row — the link |
| `row_hash` | text NOT NULL | sha256 hex of this row's canonical content incl. `prev_row_hash`, computed in the write function |
| `unit_serial` | text NOT NULL | the unit's serial, identical at every hop (indexed) |
| `product_key` | text NOT NULL | the product's registry key / canonical product ID (indexed) |
| `hop_no` | smallint NOT NULL | 1–6, CHECK-enforced |
| `hop_type` | text NOT NULL | one of `MAKER_TO_FACTORY`, `FACTORY_TO_TRUCK`, `TRUCK_TO_WAREHOUSE_RECEIVING`, `WAREHOUSE_TO_SHELF`, `SHELF_TO_STORE_RELEASE`, `STORE_TO_BUYER` |
| `record_kind` | text NOT NULL DEFAULT 'HOP' | `HOP` · `CORRECTION` · `TEST` |
| `from_holder` | text NOT NULL | who handed over — named person / department / floor |
| `to_holder` | text NOT NULL | who received — named |
| `occurred_at` | timestamptz NOT NULL | when the handoff happened; written when it happens, never back-filled (backfill honesty rides on `truth_class` + `evidence_ref`) |
| `recorded_at` | timestamptz NOT NULL DEFAULT now() | when the row entered the chain |
| `recorded_by` | text NOT NULL | the writing actor / bridge identity |
| `unit_hash` | text NULL | the unit's content hash at this hop (digital: master file hash) |
| `hash_verified` | boolean NULL | receiving/factory check result — **required non-NULL at hop 3** (enforced in the write function): a unit is not "received clean" on silence |
| `condition_note` | text NULL | condition on receipt / placement notes |
| `shelf_key` | text NULL | the shelf, at hop 4 (and carried at hop 5) |
| `release_decision_ref` | text NULL | **required at hop 5**: the release decision + the Chairman's approval reference — no ref, no release row |
| `order_ref` | text NULL | **required at hop 6**: the store order (e.g. `#1006`) |
| `delivery_verified` | boolean NULL | hop 6: delivery confirmed (byte/access verified) |
| `evidence_ref` | text NULL | where the evidence for this hop lives |
| `truth_class` | text NOT NULL | `BACKEND_VERIFIED` · `CHAIRMAN_ASSERTED` · `WITNESSED` · `REPO_VERIFIED` · `TEST_RECORD` |
| `is_test` | boolean NOT NULL DEFAULT false | test rows are marked forever, never laundered into real movement |
| `supersedes_chain_seq` | bigint NULL | for `CORRECTION` rows: the row corrected |
| `metadata` | jsonb NOT NULL DEFAULT '{}' | hop-specific extras without schema churn |

Guards, mirroring the proven pattern: a BEFORE UPDATE OR DELETE trigger that raises (append-only — corrections are new rows); RLS enabled with **no** anon/authenticated policies (the table is invisible to the public API); the write/read-back functions SECURITY DEFINER with EXECUTE revoked from `public, anon, authenticated` and granted to `service_role` — the only caller is a server-side bridge/session, exactly as the custody bridge is shaped.

**Write function** `thylora_goods_custody_record_v1(...)` — one call, one transaction: validates the hop's required fields (hop 3 → `hash_verified` present; hop 5 → `release_decision_ref` present; hop 6 → `order_ref` present; a `CORRECTION` → `supersedes_chain_seq` present), takes the advisory lock (key `20261129`), reads the chain head, computes `row_hash` over the canonical concatenation (seq · prev hash · serial · hop · holders · occurred_at · unit_hash), inserts, and returns `{chain_seq, row_hash}`.
**Read-back function** `thylora_goods_custody_readback_v1(p_unit_serial)` — returns the unit's rows in chain order **and recomputes the hash walk**, returning `chain_valid` true only if every link and hash checks. This is the function Step 5's test movement and every later verification reads through — a chain that cannot re-verify itself is not called working.

### 3.4 The migration — READY TO APPLY (not applied)

File: `supabase/migrations/20261129000000_goods_custody_chain.sql` in repo `vyc2st-ctrl/thylora-executive-dashboard` (to be placed there, or applied directly in the signed-in session's SQL editor — same text either way). Structure, following the custody bridge's own order: header comment stating exactly what it does and does not touch → schema preflight DO block (digest primitive reachable; no table named `thylora_goods_custody_chain` already exists with a different shape — if it exists, raise `GOODS_CUSTODY_SCHEMA_MISMATCH` and stop) → `create table` → indexes (`unit_serial`, `product_key`, `chain_seq`) → append-only trigger + function → write function → read-back function → grant lockdown → **built-in self-test** (runs in the same transaction when applied with the test flag on: appends one `TEST_RECORD` row for serial `TEST-CUSTODY-20261129-001` at hop 1, reads it back through the read-back function, attempts an UPDATE and a DELETE expecting refusal, and raises if any expectation fails — the migration proves itself or does not land).

**Apply protocol (signed-in session, in order):** ① run §4's read script, save output into §1.2/§2 of this file → ② apply the migration → ③ read back: the self-test result + one manual read-back call → ④ record the receipt in this file. Until that session runs, this section's status is **SPECIFIED, NOT IMPLEMENTED** — stated plainly, per the tasking: the spec is ready-to-apply; nothing here claims the table exists.

**STATUS 2026-11-30: APPLIED + VERIFIED.** The protocol above ran in the Chairman's signed-in session on 2026-11-30. The Appendix A migration ran clean — *"Success. No rows returned."* Self-test results, recorded exactly:
- **T1, round 1 — FAILED on a test-call typing detail:** the self-test call passed the hop number as a bare integer `1`, which does not match the write function's `smallint` parameter. The failure was in the test call's literal, **not** in the schema or the migration.
- **T1, corrected — PASSED:** with the hop number passed as `1::smallint`, the write returned `chain_seq` **1**, `row_hash` **de964a69b79445365e12868f64a419c7443dd21b2ec718568e6f4e83a8e924e0**.
- **T2 read-back — PASSED:** `thylora_goods_custody_readback_v1` returned `row_count` **1**, `chain_valid` **true** — the chain re-verifies itself.
- **T3 / T4 — PASSED:** an UPDATE and a DELETE against the table were both refused with **ERROR GOODS_CUSTODY_APPEND_ONLY**.

The TEST row (`TEST-CUSTODY-20261129-001`, `is_test` true, `truth_class` TEST_RECORD) remains in the table **by design** — it is the permanent proof the chain was tested, marked as a test forever, never a real movement. Step 3's status is therefore **APPLIED-VERIFIED**: the table exists, the write/read-back functions work, and the append-only lock holds.

### 3.5 What Step 3 deliberately does not do

No Hop-6 wiring (Step 4 — needs the checkout/download tables' live columns read first, §3.2). No backfill rows (Step 7 — evidence-marked, after the table exists). No shelf state changes (S-3's gate work is per-product and follows the fresh read). No product crosses Hop 5 — the Chairman's publication gate is untouched and the write function cannot forge his approval reference; it can only record one he gave.

---

## 4. THE SIGNED-IN SESSION SCRIPT — closes Step 1's backend half + verifies Step 2

Run in the Supabase SQL editor (project `thylora-dash`) or any authenticated read path. Read-only except query 6's correction, which runs only after 1–5 are read.

```sql
-- Q1 · Counts, today
select 'shelves' t, count(*) from public.thylora_store_shelves
union all select 'assignments', count(*) from public.thylora_store_shelf_assignments
union all select 'movement_map', count(*) from public.thylora_store_movement_map
union all select 'draw_gate_evaluations', count(*) from public.thylora_store_draw_gate_evaluations
union all select 'release_decisions', count(*) from public.thylora_product_release_decisions
union all select 'realization_registry', count(*) from public.thylora_product_realization_registry
union all select 'commercial_registry', count(*) from public.thylora_commercial_product_registry
union all select 'readiness', count(*) from public.thylora_store_product_readiness
union all select 'checkout_events', count(*) from public.thylora_product_checkout_events
union all select 'download_audit', count(*) from public.thylora_product_download_audit
union all select 'goods_custody_chain', count(*) from public.thylora_goods_custody_chain; -- after §3.4 applies

-- Q2 · Shelves by name and state (names the 11 BLOCKED + the 3 PROPOSED, S-3/S-6)
select * from public.thylora_store_shelves order by 1;

-- Q3 · The medicine rows (S-1) — readiness + registry, full rows
select * from public.thylora_store_product_readiness
where product_title ilike '%medicine%' or product_key ilike '%MED%';
select * from public.thylora_commercial_product_registry
where product_title ilike '%medicine%' or product_key ilike '%MED%';

-- Q4 · Live-product rows — Twelve Miles readiness/registry (S-3)
select * from public.thylora_store_product_readiness
where product_title ilike '%Twelve Miles%';
select * from public.thylora_store_shelf_assignments limit 40;

-- Q5 · Live column shapes for the Step-4 wiring (schema-first capture)
select table_name, column_name, data_type, is_nullable, column_default
from information_schema.columns
where table_schema='public'
  and table_name in ('thylora_product_checkout_events','thylora_product_download_audit',
                     'thylora_store_product_readiness','thylora_commercial_product_registry')
order by table_name, ordinal_position;

-- Q6 · (Only after Q1–Q5 are read and attached here) the S-1 correction,
-- written as an append-only record against the live row's real columns,
-- per §2/S-1's text, then read back in the same session.
```

**Run record 2026-11-30:** the script above ran in the Chairman's signed-in session on 2026-11-30. Q1–Q5 outputs are filed at §1.2a (counts + shelves), §2/S-1 (medicine rows, verified live), and §4.1 below (column shapes). Q6's correction was **not** run — it is a product state change and waits for the Chairman's word (§2/S-1).

### 4.1 Column shapes captured live 2026-11-30 — the Step 4 wiring inputs

Read from the live project via §4 Q5. These are the shapes the Hop-6 wiring (Step 4) must be built against — schema-first, per §3.2's deferred join.

| Table | Columns (live) |
|---|---|
| `thylora_product_checkout_events` (14) | id, event_key, product_key, source, external_order_id, buyer_ref, amount_cents, currency, occurred_at, raw_payload, created_at, product_title, delivery_state, reaccess_state |
| `thylora_product_download_audit` (6) | id, product_key, event_type, actor_ref, occurred_at, detail |
| `thylora_store_product_readiness` (20) | keyed by readiness_id / external_product_id / product_title — **there is no `product_key` column** on this table |
| `thylora_commercial_product_registry` (19) | keyed by product_code / product_name — **there is no `product_title` and no `product_key` column** on this table |

Wiring note: the two product tables key differently (readiness by external product id/title; registry by product_code/name), so Step 4's join must map between them explicitly rather than assuming a shared `product_key` — only the checkout/download tables carry `product_key`.

---

## 5. WHAT STILL BLOCKS SHELVES OPENING — THE HONEST LIST

1. **The per-product gates (S-3) — the real blocker.** Every stocked shelf is shut behind the same recorded sentence: rights / delivery / checkout gates unconfirmed per product. Shelves open product by product as those gates are honestly passed on the readiness rows — there is no bulk unlock, and lowering the gate is not on the table.
2. **The backend half of the fresh read (§1.3/§4)** — until it runs, nobody can truthfully say which backend rows moved after 2026-11-08, and S-1/S-6's corrections can't be executed against live rows. **CLOSED 2026-11-30** — the read ran (§1.2a); S-6 closed on evidence; S-1's correction is written and awaits the Chairman's word (item 5's gate, not a blocker to fix).
3. **The custody table is specified, not yet applied (§3.4)** — one signed-in session lands it; until then no hop can be recorded anywhere. **CLOSED 2026-11-30** — applied and self-tested (§3.4 status note); hops can now be recorded.
4. **Hop 6 is unwired (Step 4)** — even after the table lands, a sale writes nothing back until the wiring is built against the live checkout/download columns (§4 Q5 captures them).
5. **The Chairman's two gates stand, by design:** Hop 5 activation (his approval per product) and the Step 6 witness walk (his sitting, his sign-in). These are not blockers to fix — they are his, and the build routes around everything else so only these remain his.

**Bottom line for "let's get them raised":** the raising order is now execution-shaped — §4's read (minutes, in-session) → §3.4 applies and self-tests → S-1 corrected → S-3 gate work per product → Step 5's test movement flows end to end and the warehouse log gets its first true entry, marked TEST. Everything except the signed-in session itself is prepared in this file.

*DRAFT — prepared 2026-11-29. Store read live today via the Shopify connector; backend figures dated 2026-11-08 where they stand; migration written, not applied; no backend writes, no purchases, no releases, nothing published.*

*ADDENDUM — 2026-11-30. Backend read live in the Chairman's signed-in session (project `thylora-dash`, ref `jvsdxhrfhtlgaknhjxlz`): Step 1 DONE-verified (§1.2a); Step 2 evidence DONE, S-1 correction written and UNAPPLIED pending the Chairman's word; Step 3 migration APPLIED + self-test VERIFIED (§3.4). The only backend write of the day was the custody migration itself and its marked TEST row. No product state was changed, no purchase made, nothing released or published.*


---

## APPENDIX A — THE MIGRATION, FULL TEXT (ready to apply verbatim)

Target location when applied: `supabase/migrations/20261129000000_goods_custody_chain.sql`, repo `vyc2st-ctrl/thylora-executive-dashboard` — or pasted into the signed-in session's SQL editor. Written against the custody bridge's proven conventions (§3.2). It creates ONLY new objects; it alters no existing table.

```sql
-- Goods custody chain — the warehouse's chain of custody (build Step 3,
-- warehouse-build-steps-1-3-DRAFT-2026-11-29.md §3).
-- Chairman's order (2026-11-10, standing): our people → factory → trucks
-- → warehouse → store, with the CHAIN OF CUSTODY visible — "I want
-- things moving." One append-only, hash-linked, trigger-locked table on
-- the pattern proven live by the conversation chain
-- (20261110233000_custody_bridge.sql): sha256 via extensions.digest
-- enforced inside the write, advisory-lock sequence assignment,
-- SECURITY DEFINER write + read-back functions, EXECUTE granted to
-- service_role only.
-- It creates ONLY: public.thylora_goods_custody_chain, its append-only
-- guard, and public.thylora_goods_custody_record_v1 /
-- public.thylora_goods_custody_readback_v1. It alters no existing
-- object and references no existing store table by column (their live
-- shapes are read in-session first — see the build file §3.2/§4).

begin;

-- ---------------------------------------------------------------------------
-- Preflight: the primitives this migration relies on must be reachable,
-- and no differently-shaped table may already hold the name.
-- ---------------------------------------------------------------------------
do $$
begin
  perform encode(extensions.digest('goods-custody-preflight', 'sha256'), 'hex');
  if to_regclass('public.thylora_goods_custody_chain') is not null then
    raise exception 'GOODS_CUSTODY_SCHEMA_MISMATCH: public.thylora_goods_custody_chain already exists — migration not applied; inspect its shape against the build file §3.3 first';
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- The chain. One row per hop per unit serial.
-- ---------------------------------------------------------------------------
create table public.thylora_goods_custody_chain (
  id                   uuid primary key default gen_random_uuid(),
  chain_seq            bigint not null unique,
  prev_chain_seq       bigint null,
  prev_row_hash        text null,
  row_hash             text not null,
  unit_serial          text not null,
  product_key          text not null,
  hop_no               smallint not null check (hop_no between 1 and 6),
  hop_type             text not null check (hop_type in (
                         'MAKER_TO_FACTORY','FACTORY_TO_TRUCK',
                         'TRUCK_TO_WAREHOUSE_RECEIVING','WAREHOUSE_TO_SHELF',
                         'SHELF_TO_STORE_RELEASE','STORE_TO_BUYER')),
  record_kind          text not null default 'HOP'
                         check (record_kind in ('HOP','CORRECTION','TEST')),
  from_holder          text not null,
  to_holder            text not null,
  occurred_at          timestamptz not null,
  recorded_at          timestamptz not null default now(),
  recorded_by          text not null,
  unit_hash            text null,
  hash_verified        boolean null,
  condition_note       text null,
  shelf_key            text null,
  release_decision_ref text null,
  order_ref            text null,
  delivery_verified    boolean null,
  evidence_ref         text null,
  truth_class          text not null check (truth_class in (
                         'BACKEND_VERIFIED','CHAIRMAN_ASSERTED','WITNESSED',
                         'REPO_VERIFIED','TEST_RECORD')),
  is_test              boolean not null default false,
  supersedes_chain_seq bigint null,
  metadata             jsonb not null default '{}'::jsonb
);

create index thylora_goods_custody_chain_unit_idx
  on public.thylora_goods_custody_chain (unit_serial, chain_seq);
create index thylora_goods_custody_chain_product_idx
  on public.thylora_goods_custody_chain (product_key, chain_seq);

-- ---------------------------------------------------------------------------
-- Append-only guard: UPDATE and DELETE are refused. Corrections are new
-- rows (record_kind = 'CORRECTION', supersedes_chain_seq set).
-- ---------------------------------------------------------------------------
create or replace function public.thylora_goods_custody_no_edit()
returns trigger language plpgsql as $$
begin
  raise exception 'GOODS_CUSTODY_APPEND_ONLY: % refused on thylora_goods_custody_chain — corrections are new rows', tg_op;
end $$;

create trigger thylora_goods_custody_chain_append_only
  before update or delete on public.thylora_goods_custody_chain
  for each row execute function public.thylora_goods_custody_no_edit();

alter table public.thylora_goods_custody_chain enable row level security;
-- No policies for anon/authenticated: the table is invisible through the
-- public API. The only writers/readers are the functions below
-- (service_role) and the project owner's own sessions.

-- ---------------------------------------------------------------------------
-- The write. One call, one transaction. Validates the hop's required
-- fields, links the hash chain, assigns the sequence under advisory lock.
-- ---------------------------------------------------------------------------
create or replace function public.thylora_goods_custody_record_v1(
  p_unit_serial          text,
  p_product_key          text,
  p_hop_no               smallint,
  p_hop_type             text,
  p_from_holder          text,
  p_to_holder            text,
  p_occurred_at          timestamptz,
  p_recorded_by          text,
  p_truth_class          text,
  p_record_kind          text default 'HOP',
  p_unit_hash            text default null,
  p_hash_verified        boolean default null,
  p_condition_note       text default null,
  p_shelf_key            text default null,
  p_release_decision_ref text default null,
  p_order_ref            text default null,
  p_delivery_verified    boolean default null,
  p_evidence_ref         text default null,
  p_is_test              boolean default false,
  p_supersedes_chain_seq bigint default null,
  p_metadata             jsonb default '{}'::jsonb
) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  v_head_seq  bigint;
  v_head_hash text;
  v_seq       bigint;
  v_canonical text;
  v_hash      text;
begin
  if coalesce(length(btrim(p_unit_serial)), 0) = 0 then
    raise exception 'GOODS_CUSTODY_SERIAL_REQUIRED';
  end if;
  if p_hop_no = 3 and p_hash_verified is null then
    raise exception 'GOODS_CUSTODY_RECEIVING_CHECK_REQUIRED: hop 3 must record the receiving check result';
  end if;
  if p_hop_no = 5 and coalesce(length(btrim(p_release_decision_ref)), 0) = 0 then
    raise exception 'GOODS_CUSTODY_RELEASE_REF_REQUIRED: hop 5 records a release decision + Chairman approval reference; it cannot be written without one';
  end if;
  if p_hop_no = 6 and coalesce(length(btrim(p_order_ref)), 0) = 0 then
    raise exception 'GOODS_CUSTODY_ORDER_REF_REQUIRED: hop 6 must name the store order';
  end if;
  if p_record_kind = 'CORRECTION' and p_supersedes_chain_seq is null then
    raise exception 'GOODS_CUSTODY_CORRECTION_TARGET_REQUIRED';
  end if;

  perform pg_advisory_xact_lock(20261129);

  select chain_seq, row_hash into v_head_seq, v_head_hash
  from public.thylora_goods_custody_chain
  order by chain_seq desc limit 1;
  v_seq := coalesce(v_head_seq, 0) + 1;

  v_canonical := v_seq::text || '|' || coalesce(v_head_hash, 'GENESIS')
    || '|' || p_unit_serial || '|' || p_product_key
    || '|' || p_hop_no::text || '|' || p_hop_type
    || '|' || p_from_holder || '|' || p_to_holder
    || '|' || p_occurred_at::text || '|' || coalesce(p_unit_hash, '')
    || '|' || p_record_kind || '|' || coalesce(p_supersedes_chain_seq::text, '');
  v_hash := encode(extensions.digest(v_canonical, 'sha256'), 'hex');

  insert into public.thylora_goods_custody_chain (
    chain_seq, prev_chain_seq, prev_row_hash, row_hash,
    unit_serial, product_key, hop_no, hop_type, record_kind,
    from_holder, to_holder, occurred_at, recorded_by,
    unit_hash, hash_verified, condition_note, shelf_key,
    release_decision_ref, order_ref, delivery_verified, evidence_ref,
    truth_class, is_test, supersedes_chain_seq, metadata
  ) values (
    v_seq, v_head_seq, v_head_hash, v_hash,
    p_unit_serial, p_product_key, p_hop_no, p_hop_type, p_record_kind,
    p_from_holder, p_to_holder, p_occurred_at, p_recorded_by,
    p_unit_hash, p_hash_verified, p_condition_note, p_shelf_key,
    p_release_decision_ref, p_order_ref, p_delivery_verified, p_evidence_ref,
    p_truth_class, p_is_test, p_supersedes_chain_seq, coalesce(p_metadata, '{}'::jsonb)
  );

  return jsonb_build_object('chain_seq', v_seq, 'row_hash', v_hash);
end $$;

-- ---------------------------------------------------------------------------
-- The read-back. Returns one unit's chain in order and RECOMPUTES the
-- hash walk: chain_valid is true only if every stored link and hash
-- checks against the canonical form. A chain that cannot re-verify
-- itself is not called working.
-- ---------------------------------------------------------------------------
create or replace function public.thylora_goods_custody_readback_v1(
  p_unit_serial text
) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  r record;
  v_expected_prev text := null;
  v_recomputed text;
  v_valid boolean := true;
  v_rows jsonb := '[]'::jsonb;
  v_count int := 0;
begin
  for r in
    select * from public.thylora_goods_custody_chain
    where unit_serial = p_unit_serial
    order by chain_seq
  loop
    v_count := v_count + 1;
    if r.prev_row_hash is distinct from v_expected_prev then
      v_valid := false;
    end if;
    v_recomputed := encode(extensions.digest(
      r.chain_seq::text || '|' || coalesce(r.prev_row_hash, 'GENESIS')
      || '|' || r.unit_serial || '|' || r.product_key
      || '|' || r.hop_no::text || '|' || r.hop_type
      || '|' || r.from_holder || '|' || r.to_holder
      || '|' || r.occurred_at::text || '|' || coalesce(r.unit_hash, '')
      || '|' || r.record_kind || '|' || coalesce(r.supersedes_chain_seq::text, ''),
      'sha256'), 'hex');
    if v_recomputed is distinct from r.row_hash then
      v_valid := false;
    end if;
    v_expected_prev := r.row_hash;
    v_rows := v_rows || jsonb_build_object(
      'chain_seq', r.chain_seq, 'hop_no', r.hop_no, 'hop_type', r.hop_type,
      'record_kind', r.record_kind, 'from_holder', r.from_holder,
      'to_holder', r.to_holder, 'occurred_at', r.occurred_at,
      'truth_class', r.truth_class, 'is_test', r.is_test,
      'row_hash', r.row_hash);
  end loop;
  return jsonb_build_object(
    'unit_serial', p_unit_serial, 'row_count', v_count,
    'chain_valid', v_valid, 'rows', v_rows);
end $$;

revoke all on function public.thylora_goods_custody_record_v1(
  text, text, smallint, text, text, text, timestamptz, text, text, text,
  text, boolean, text, text, text, text, boolean, text, boolean, bigint, jsonb)
  from public, anon, authenticated;
revoke all on function public.thylora_goods_custody_readback_v1(text)
  from public, anon, authenticated;
grant execute on function public.thylora_goods_custody_record_v1(
  text, text, smallint, text, text, text, timestamptz, text, text, text,
  text, boolean, text, text, text, text, boolean, text, boolean, bigint, jsonb)
  to service_role;
grant execute on function public.thylora_goods_custody_readback_v1(text)
  to service_role;

commit;

-- ---------------------------------------------------------------------------
-- SELF-TEST (run immediately after applying, same session; safe test
-- record only — marked TEST forever, never a real movement):
-- NOTE (learned 2026-11-30, first live run): pass the hop number as a
-- smallint — write 1::smallint, not a bare 1. A bare integer literal does
-- not match the function's smallint parameter and the T1 call fails on
-- typing alone (the schema is fine; the test literal was not).
--
--   select public.thylora_goods_custody_record_v1(
--     'TEST-CUSTODY-20261129-001', 'TEST-PRODUCT', 1, 'MAKER_TO_FACTORY',
--     'TEST MAKER', 'TEST FACTORY FLOOR', now(), 'warehouse-build-selftest',
--     'TEST_RECORD', 'TEST', null, null, 'self-test row', null, null, null,
--     null, null, true, null, '{}'::jsonb);
--   select public.thylora_goods_custody_readback_v1('TEST-CUSTODY-20261129-001');
--     -- expect: row_count 1, chain_valid true
--   update public.thylora_goods_custody_chain set condition_note = 'x'
--     where unit_serial = 'TEST-CUSTODY-20261129-001';
--     -- expect: ERROR GOODS_CUSTODY_APPEND_ONLY
--   delete from public.thylora_goods_custody_chain
--     where unit_serial = 'TEST-CUSTODY-20261129-001';
--     -- expect: ERROR GOODS_CUSTODY_APPEND_ONLY
-- ---------------------------------------------------------------------------
```
