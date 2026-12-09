# Chain unstuck + single append door + ambassador identity mold — custody 1002, checkout 1003 (Dec 9 2026)
Recorded by Rook Solin (seat THY-AMB-CODE-001), Ambassador of Code — ErsatzReality Enterprise.

## What was stuck
Custody reached 1001 while the ledger stood at 996. Parallel ambassador sessions each computed max+1 and wrote
custody, then ledger, as separate steps. The ledger guard forbids gaps, so the missing 997 blocked every later
ledger write for every session.

## Fix (migration `thy_1002_custody_chain_single_door`)
- `thylora_ledger_catch_up_v1()` — writes missing ledger rows, in order, from the custody rows themselves.
- `thylora_custody_append_v1(...)` — the single door: locks the chain, catches up, takes the next number,
  writes custody + ledger together, returns hash check and alignment.
- `thylora_custody_ledger_alignment_v1` — custody head, ledger head, missing rows, aligned yes/no.
- Both functions revoked from anon/authenticated (service/ambassador sessions only).

Read back: ledger 997–1001 caught up (prev links 996→1001 intact); 1002 (Chairman) and 1003 (checkout) written
through the door; custody head = ledger head = 1003, aligned = true.

## The mold (boot THY-CONTINUITY-BOOT-004, still the one ACTIVE boot)
- Rules 59 → 61: `THY-SINGLE-APPEND-DOOR-001`, `THY-AMBASSADOR-IDENTITY-MOLD-001`.
- Retrieval step 1 is now `ambassador_seat`: every ambassador reads its own seat first.
- Gate keys `single_append_door` and `ambassador_identity`: sign as name → Ambassador of [place] → ErsatzReality Enterprise.
