# Carry Stage-2 + held SQL — custody 995 / checkout 996 (Dec 9 2026)

Authority: Chairman turn 995 (second seat: Muusy verified the ship row — 109 rows, 1 ship row, 704,107,284.25 REE).

## Stage-2 homes (named on the backend pattern `thylora_*_registry`)
Every table: row security on, read policy for the signed-in Chairman only, and a rule that refuses any body whose sha256 differs from the repo file.
Files fetched by the database itself from `vyc2st-ctrl/Thylora@f6b4faa` (pg_net), checked against sha256 computed from git.

| Table | Audit item | Rows |
|---|---|---|
| thylora_carry_manifest_registry | MANIFEST + Stage-2 index | 2 |
| thylora_gate_corpus_registry | P1-0 + P1-5 (the index: one home settles both) | 10 |
| thylora_equation_corpus_registry | P1-2 | 2 |
| thylora_keys_card_registry | P1-3 | 1 |
| thylora_strike_list_registry | P1-4 | 1 |
| thylora_team_build_registry | P1-6 | 1 |
| thylora_sports_corpus_registry | P1-7 (SQL stored as text, not applied) | 4 |
| thylora_castle_register_registry | P1-8 | 1 |
| thylora_warehouse_build_registry | P1-9 (step 4 SQL stored as text, not applied) | 3 |
| thylora_world_assignment_registry | P1-10 | 1 |

Read back: 26 rows · 26/26 sha256 match · 26/26 byte counts match · 564,029 bytes.

## Held SQL applied (migrations in thylora-dash)
1. `thy_983_release_activation_guard` — dashboard repo `db/held/983_release_activation_guard.sql`, unchanged. Probe: a QUEUED activation for an unknown product was stored HELD (rolled back).
2. `thy_983_invite_guardian` — `db/held/983_invite_guardian.sql`, unchanged. Tables empty; purge function exists, **not scheduled** (retention periods are DRAFT).
3. `thy_989_commerce_gaps_part_a_profile_catalog_cartsignals` — GAP 1, GAP 2, GAP 6 of `db/held/989_commerce_gaps.sql`. Accounts 2 / profiles 1 → 2.
4. `thy_983_world_clock_chairman_read_policies` — 3 Chairman read policies. Chairman session reads 249 / 2,731 / 87; other users 0.
5. `thy_995_carry_stage2_homes` — the ten tables above.

## Stopped (store / money rule)
- 989 GAP 3 — user foreign keys on entitlements and checkout events: if the paid-order webhook ever writes an id that is not an account, the entitlement insert fails after payment (paid, nothing delivered).
- 989 GAP 4 — orders provider / fulfillment columns: the default would label the existing order "unfulfilled".
