# NITESTEP — DETAILED DESIGN, PHASE 2

**DRAFT — 2026-11-28. Paper engineering only: scantlings, offsets, weld schedule, control traces, test readiness. No imagery, nothing built, nothing cut.**

Continues `nitestep-detailed-design-phase1-DRAFT-2026-11-28.md` ("Phase 1") and `nitestep-engineering-program-DRAFT-2026-11-28.md` ("the Program"), priced through `nitestep-bill-sheet-DRAFT-2026-11-27.md` **Annex B** (plate at **43.75 REE/kg**; labour at the record's skilled band point **32.00 REE/h**; sheet labour 11.00 REE). Bound by the gates of 2026-11-28: never invent over a record; where the record is silent, CREATE and trace the creation to its origin; every system explainable, every control traceable to its function.

**Marks:** RECORD = stands in the record. EARTH-TRACED = real-world figure/principle, source named. CREATED = engineering's design where the record is silent, derivation shown. CREATED-WITH-TRACE = a price created under the gate, its origin chain printed or cited. OPEN = not yet closable, closer named.

**Phase 2 closes Phase 1's remaining named items:** sub scantlings + the faired offsets (§1), the weld-length schedule with consumables (§2 — closes Phase 1 OPEN item 5 and Annex B's welding-consumables UNKNOWN), the remaining panels' control-trace tables (§3), and PT-0 made executable (§7). **Folded in from Thread Import 003B (the Chairman's own words, received today):** the Emergency Buoyancy System (§4), the Vitals Alert System (§3.5), the Library reconciliation — one library, question-gated, dedicated to Kisha (§5), shipwide branding + the completeness standard (§6), and the cashier-less gift shop (§3.6). The Chairman's caution rides the whole phase: **no breaching holes in the work.**

---

## 1. SUB SCANTLINGS + FAIRED OFFSETS

### 1.1 The third design property (CREATED — PT-0 reads it too)

Phase 1's hull leans on two created alloy numbers (yield 1,650 MPa, density 4,000 kg/m³). Scantlings need a third: **elastic modulus E = 120 GPa** (CREATED design property — EARTH-TRACED base: titanium alloys run ≈ 110 GPa; graphene reinforcement is the created advance, the same trace as the yield figure). PT-0's tensile coupons read modulus off the same specimens at no extra coupon cost — the coupon program (§7) now proves three numbers, and §1.3's checks state which ones they lean on.

### 1.2 Shell — and an honest reconciliation of Phase 1's factors

Phase 1 sized the shell by t = P_d · R ÷ σ_allow = 0.155 m and built at **0.150 m**. Phase 2 checks the built number instead of repeating the formula, and the check closes clean:

| Check | Arithmetic | Reading |
|---|---|---|
| Membrane stress at rated depth (ambient 40.2 MPa, EARTH-TRACED physics) | 40.2 × 3.4 ÷ 0.150 = **911 MPa** | Factor on yield 1,650 ÷ 911 = **1.81** ✓ |
| Membrane stress at proof pressure (P_d = 50.3 MPa = 1.25 × ambient) | 50.3 × 3.4 ÷ 0.150 = **1,140 MPa** | Factor on yield 1,650 ÷ 1,140 = **1.45** — no yielding at proof ✓ |

The 1.5 material factor and the 1.25 pressure factor were never meant to stack on the same case; read case-by-case, the 0.150 m shell carries both with margin. **Build shell: 0.150 m, as Phase 1 priced.** No price moves on this reconciliation.

### 1.3 Ring frames (CREATED scantlings on Phase 1's 0.70 m spacing)

Built-up T-frames of the same alloy, internal, at every 0.70 m bay (200 per hull, 800 ship-wide):

| Part | Scantling |
|---|---|
| Web | 0.42 m deep × 0.055 m thick |
| Face flange | 0.28 m wide × 0.075 m thick |
| Effective shell flange | The bay's own shell, 0.70 m × 0.150 m (full bay effective at this t/R) |
| Section area (web + face) | 0.0441 m² |
| Section area (with effective shell) | 0.1491 m² |
| Moment of inertia about the section's neutral axis (0.194 m inboard of shell outer face) | **I = 6.26 × 10⁻³ m⁴** (summed part by part: shell 1.69 × 10⁻³ + web 0.97 × 10⁻³ + face 3.60 × 10⁻³) |

**Checks (design method stated, not hidden):**
- **General instability** (frame-controlled mode, p = 3EI ÷ (R³ · L_s)): 3 × 120 × 10⁹ × 6.26 × 10⁻³ ÷ (3.4³ × 0.70) = **81.9 MPa** against design pressure 50.3 MPa → factor **1.63** ✓. Required I for a 1.5 factor was 5.77 × 10⁻³ m⁴; the section carries 6.26 × 10⁻³.
- **Frame bay hoop stress:** the bay's pressure load P_d · R · L_s = 119.7 MN carried on the combined section 0.1491 m² = **803 MPa**, utilisation 0.73 of σ_allow (1,100 MPa) ✓.
- **Interframe shell buckling:** at bay 0.70 m and t/R = 0.044 the shell bay is short and thick; the interframe mode computes far above the frame mode, so the frame mode governs. PT-1's model verifies both modes station by station — stated here so the claim is a check to run, not a conclusion to trust.

### 1.4 Longitudinals, bulkheads, caps, penetrations (CREATED)

| Item | Scantling | Basis |
|---|---|---|
| Longitudinal stringers | 6 per hull at the deck-sole lines, L-section 0.20 m deep, A = 0.014 m² | Carry the surfaced hull-girder bending the casing spans impose; placed where decks already found the shell, so they double as deck foundations |
| Bulkheads | 0.12 m plate + radial stiffeners (× 1.6 plate-mass factor), at the three trunk stations (x = 40, 76, 112 m) in each hull — 12 ship-wide | Subdivision: one hull's flooding stays one hull's (Program §4.3's independence case) |
| End caps | Hemispherical, t = 0.10 m | Sphere membrane need = P_d · R ÷ (2 σ_allow) = 0.078 m; 0.10 m carries buckling margin |
| Penetration reinforcement | Area-replacement rule: pad material replaces ≥ the shell area cut, pad thickness ≥ shell thickness, every viewport/hatch/trunk opening | The grid law's structural twin: no hole in the boundary is weaker than the shell it interrupts — and no test ever cuts one (the caution) |

### 1.5 Scantling volume reconciliation — the +35% allowance, checked (CREATED-WITH-TRACE)

Phase 1 / Annex B carried frames, bulkheads, and caps as a flat **+35%** on shell volume (628 m³). Phase 2's actual scantlings, summed:

| Part | Build-up | Volume (m³) |
|---|---|---|
| Shell (Phase 1, unchanged) | 11,963 m² × 0.150 m | 1,794.0 |
| Ring frames (web + face) | 0.0441 m² × 20.1 m developed length × 800 frames | 709.1 |
| End caps | 8 × (2π × 3.4² = 72.6 m²) × 0.10 m | 58.1 |
| Bulkheads | 12 × (π × 3.4² = 36.3 m²) × 0.12 m × 1.6 | 83.7 |
| Longitudinals | 24 runs × 140 m × 0.014 m² | 47.0 |
| **Secondary structure total** | | **897.9** |
| Phase 1 allowance | | 628.0 |
| **Delta** | | **+269.9 m³ → +1,079,600 kg → +47,232,500 REE** at the Annex B chain (43.75 REE/kg) |

Stated the way Annex B §B.5 stated its labour correction: the flat allowance was set before scantlings existed; the engineered figure replaces it, priced, not hidden. **Consequences, printed beside the price:** structural volume becomes 2,691.9 m³, structural mass 10,767,600 kg, and the structural line would stand at 471,082,500 REE when the parent sheet next annexes. The displacement budget (Program §2.3) absorbs the +1,080 t inside its ≈ 1,510 t closing line, leaving ≈ 430 t of margin — thinner, and said so. If a PT-0 branch also fires (§7.5), the two movements stack and Phase 1 §1.5's three moves govern, in their order. The delta lands on the running account as a dated line when the parent sheet next annexes; the account is not restated here (Phase 1 practice).

### 1.6 The faired offsets table — outer casing, 21 stations (CREATED fairing on RECORD endpoints)

Phase 1 §2.2 gave station half-breadths and casing-top heights. Phase 2 fairs the form between them: half-breadth **y** (m from centreline) at five heights, with the casing's bottom line (keel rocker) stated per station. A dash means the section does not reach that height (above the casing top, or below the risen keel at the ends). Stations 5–13 are the parallel middle body — one section, repeated, which is what "parallel" means on a lines table.

| St | x (m) | Keel z (m) | y @ z 2.0 | y @ z 4.2 | y @ z 6.4 | y @ z 9.0 | y @ z 12.0 | y max (Ph.1) | Top z (Ph.1) |
|---|---|---|---|---|---|---|---|---|---|
| 0 | 0.0 | 9.8 | — | — | — | 0.4 | — | 0.4 | 9.8 |
| 1 | 7.62 | 4.6 | — | — | 3.9 | 4.5 | 3.4 | 4.6 | 12.4 |
| 2 | 15.24 | 1.8 | 5.4 | 7.0 | 7.7 | 7.8 | 7.2 | 7.8 | 14.6 |
| 3 | 22.86 | 0.6 | 7.9 | 9.0 | 9.5 | 9.6 | 9.1 | 9.6 | 15.8 |
| 4 | 30.48 | 0.0 | 9.3 | 10.0 | 10.35 | 10.4 | 9.9 | 10.4 | 16.3 |
| 5 | 38.10 | 0.0 | 9.9 | 10.5 | 10.65 | 10.65 | 10.3 | 10.65 | 16.5 |
| 6 | 45.72 | 0.0 | 9.9 | 10.5 | 10.65 | 10.65 | 10.3 | 10.65 | 16.5 |
| 7 | 53.34 | 0.0 | 9.9 | 10.5 | 10.65 | 10.65 | 10.3 | 10.65 | 16.5 |
| 8 | 60.96 | 0.0 | 9.9 | 10.5 | 10.65 | 10.65 | 10.3 | 10.65 | 16.5 |
| 9 | 68.58 | 0.0 | 9.9 | 10.5 | 10.65 | 10.65 | 10.3 | 10.65 | 16.5 |
| 10 | 76.20 | 0.0 | 9.9 | 10.5 | 10.65 | 10.65 | 10.3 | 10.65 | 16.5 |
| 11 | 83.82 | 0.0 | 9.9 | 10.5 | 10.65 | 10.65 | 10.3 | 10.65 | 16.5 |
| 12 | 91.44 | 0.0 | 9.9 | 10.5 | 10.65 | 10.65 | 10.3 | 10.65 | 16.5 |
| 13 | 99.06 | 0.0 | 9.9 | 10.5 | 10.65 | 10.65 | 10.3 | 10.65 | 16.5 |
| 14 | 106.68 | 0.0 | 9.8 | 10.35 | 10.5 | 10.45 | 10.1 | 10.5 | 16.4 |
| 15 | 114.30 | 0.0 | 9.4 | 9.9 | 10.1 | 10.0 | 9.6 | 10.1 | 16.1 |
| 16 | 121.92 | 0.0 | 8.6 | 9.15 | 9.4 | 9.3 | 8.8 | 9.4 | 15.6 |
| 17 | 129.54 | 0.4 | 7.4 | 8.1 | 8.4 | 8.3 | 7.7 | 8.4 | 14.8 |
| 18 | 137.16 | 1.2 | 5.9 | 6.6 | 7.0 | 6.9 | 6.2 | 7.0 | 13.8 |
| 19 | 144.78 | 2.6 | — | 4.6 | 5.15 | 5.2 | 4.3 | 5.2 | 12.6 |
| 20 | 152.40 | 4.4 | — | — | 2.8 | 2.8 | — | 2.8 | 11.4 |

**Fairing notes:** the stern (St 20) is a flat transom — half-breadth 2.8 m constant from its keel (z 4.4) to its top (z 11.4), the beach-club face of Phase 1 §2.2. The bow stem rakes from the St 0 point (z 9.8) down to full keel at St 4. **Volume check (stated as a band, not false precision):** integrating these offsets gives a submerged-form volume of ≈ 23,300–23,700 m³ against the 23,317 m³ the RECORD submerged displacement requires (23,900 t ÷ 1.025) — inside fairing tolerance; final hydrostatics are PT-1's to publish from the faired lines. The ship can now be drawn, modelled, and checked from numbers — the grid law (§2 of Phase 1) has its table.

---

## 2. WELD-LENGTH SCHEDULE — CLOSES THE CONSUMABLES UNKNOWN

*Annex B left welding consumables UNKNOWN, "closes with the weld-length schedule in detailed design." Phase 1 §5 item 5 named the same closer. This is that schedule. Capsule-internal welds are NOT here — they ride the capsule shop package (Annex B §B.3); counting them twice would be a quieter kind of guessing.*

### 2.1 Lengths, from the geometry (CREATED — every line derived)

Per cluster hull (circumferences: shell mid-surface 21.83 m; frame developed length 20.1 m):

| Joint | Build-up | m per hull |
|---|---|---|
| Frame-to-shell fillets (both sides of every web) | 200 frames × 20.42 m × 2 | 8,168 |
| Frame face-to-web fillets (both sides) | 200 × 18.85 m × 2 | 7,540 |
| Shell longitudinal butt seams | 8 seams (plate width 2.73 m) × 140 m | 1,120 |
| Longitudinal stringer fillets | 6 stringers × 140 m × 2 sides | 1,680 |
| Bulkhead welds (perimeter both sides + radial stiffeners) | 3 × 118.8 m | 356.5 |
| Shell circumferential butt seams | 20 seams (7.0 m plate lengths) × 21.83 m | 436.6 |
| End-cap girth seams | 2 × 21.83 m | 43.7 |
| Penetration pad welds | 60 pads × 1.2 m | 72 |
| **Per hull** | | **19,416.8** |
| **Cluster × 4 hulls** | | **77,667** |
| Inter-hull trunk girth seams | 6 trunks × 2 seams × 6.9 m (Ø 2.2 m passages) | 83 |

Casing (Class C): plate seams over 8,719 m² at a 7.0 × 2.73 m plate grid = 4,438 m; stiffener fillets at 0.70 m spacing = 12,456 m; deck/terrace seam allowance 600 m → **17,494 m**.

| Joint class | Definition | Total length |
|---|---|---|
| **Class A** — pressure butt, full penetration, 100% UT | Shell circumferential + longitudinal + cap girth seams | **6,401 m** |
| **Class B** — pressure fillet (frame, stringer, bulkhead, pad, trunk) | All cluster attachment welds | **71,349 m** |
| **Class C** — casing and deck, non-pressure | Free-flood casing, decks, terraces | **17,494 m** |
| **TOTAL WELD** | | **95,244 m** |

### 2.2 Consumables, created-with-trace (EARTH-TRACED anchors named)

| Consumable | Rate basis | Quantity | Unit price | Total (REE) |
|---|---|---|---|---|
| Filler wire, Class A | Narrow-gap groove (≈ 12 mm mean width in 155 mm of build) → 7.5 kg deposited per metre | 48,008 kg | see below | — |
| Filler wire, Class B | 6 mm fillet ≈ 0.09 kg/m | 6,421 kg | — | — |
| Filler wire, Class C | Mixed butt/fillet ≈ 0.35 kg/m | 6,123 kg | — | — |
| **Filler wire, total** | Alloy-matched to the hull plate (the weld must carry the plate's numbers — Phase 1 §1.2). EARTH-TRACED band: commercial ERTi-5 (AWS A5.16) lists at $28–50/kg; pressure-certified, alloy-matched filler for a 4,000 m boundary is priced at the certified premium point **$160/kg → 80.00 REE/kg** at the bridge | **60,552 kg** | 80.00 REE/kg | **4,844,160** |
| Argon shielding + backing gas | A: 1.2 m³/m (multi-pass, trailing shields) · B: 0.06 m³/m · C: 0.25 m³/m → 16,337 m³. EARTH-TRACED: bulk argon ≈ $1.00/m³ → 0.50 REE/m³ | 16,337 m³ | 0.50 REE/m³ | **8,169** |
| Tungsten electrodes, purge dams, backing | Yard consumables package at 3% of the wire line | — | — | **145,325** |
| NDT | Class A 100% UT at 12.00 REE/m = 76,812 · Class B 10% UT sample at 6.00 REE/m = 42,809 · Class C visual/MPI at 0.80 REE/m = 13,995 | — | — | **133,616** |
| Welding labour | Class A at 0.30 m/h (narrow-gap, multi-pass) = 21,337 h · Class B mechanised fillet at 2.5 m/h = 28,540 h · Class C at 3.5 m/h = 4,998 h → **54,875 h** × 32.00 REE/h (record skilled band point) | 54,875 h | 32.00 REE/h | **1,756,000** |
| **WELD SCHEDULE TOTAL** | | | | **6,887,270** |

*Double-count guard, printed:* fit-up and tack labour ride the stage people lines as before; this schedule prices the arc — wire, gas, NDT, and welding hours — in the manner of Annex B §B.5's correction, so the parent sheet's next annex lands it as one dated line. **Annex B's welding-consumables UNKNOWN is closed by this section.**

---

## 3. REMAINING PANELS — CONTROL-TRACE TABLES

*Phase 1 §4 traced the bridge, the studio set, and the owner's deck. These are the panels it named as phase-2 work, under the same rule: control → actuator → function, and a control with no row does not get fitted. In every table the LIFE-FIRST interlocks stand first — the rows that protect people before the rows that serve them.*

### 3.1 Engineering / damage-control panel (plant control room + DC central)

| Control | Actuator it drives | Function it performs | Trace / interlock note |
|---|---|---|---|
| Hull isolation control (per cluster hull) | Boundary valves + trunk hatch dogs at that hull's trunks and penetrations | Seals one hull off from the cluster — a flooding hull becomes one hull's problem, not the ship's | **Life-first:** isolation cannot complete against an unsealed trunk hatch — hatch state is read from the hatch dogs themselves, and the panel shows the hull NOT isolated until every boundary reports shut |
| Emergency bilge pump start (per hull) | Bilge pumps + suction valves in that hull | Removes floodwater from a sealed hull | Suction valve position is proven before the pump can run dry — pump protection is also flood protection |
| Fire boundary cooling (per zone) | Boundary spray valves + zone pumps | Cools the boundary around a fire zone | Zone map is the ship's grid (Phase 1 §2) — a fire is worked by its coordinates |
| Reactor SCRAM (per plant) | Control-rod drives (full insertion) + primary pump trip | Shuts the reactor down in one action | Guarded, single-action, and logged; the plant's state after a scram reads at this panel — rod position from the drives, not from the switch |
| Switchboard load-shed control | Main switchboard breakers (staged shed list) | Sheds non-essential load in stages so propulsion, air, and pumps are the last loads alive | The shed order is fixed in the panel's wiring, not chosen in an emergency: hotel first, propulsion and life support never |
| Battery cross-connect | Battery bank bus ties | Parallels the bank to carry the ship through a plant casualty | Voltage and state-of-charge read from the bank itself at this panel |
| Fuel-cell plant start | H₂/O₂ feed valves + fuel-cell stack contactors | Brings the air-independent backup plant online | Feed valves interlock to stack readiness — gas does not flow to a stack that has not proven itself |
| HP air compressor start | HP compressors → flask banks (ballast blow + §4 buoyancy reserve) | Recharges the ship's compressed-air reserve | Flask pressure reads beside the control; the §4 bags' dedicated flasks are a labelled section of this bank |
| Ventilation isolation / smoke purge (per zone) | Vent dampers + purge fans | Seals a zone's air or purges its smoke | Damper position from the dampers; a sealed zone's vitals nodes (§3.5) keep watching the people inside it |
| DC party dispatch | DC locker issue points + party comms circuit | Sends equipped damage-control parties to a zone by its grid coordinates | Locker issue is logged — who took what breathing set is a panel fact, not a memory |

### 3.2 Studio technical panel (the engineer's side of the studio — the set controls stand in Phase 1 §4.2)

| Control | Actuator it drives | Function it performs | Trace / interlock note |
|---|---|---|---|
| Alarm override of the broadcast chain | Feed router + chain power relays | On any ship alarm, the studio chain cuts automatically to the alarm feed and set lighting goes to egress white | **Life-first:** automatic, not a switch someone must remember; the show stops being a show the moment the ship needs the room's people |
| UPS transfer switch | Studio UPS + chain distribution | Moves the broadcast chain to battery through a power casualty | Transfer state and battery minutes read at the panel — the chain's endurance is a number, not a hope |
| Feed router controls | Router crosspoints → record servers, set screen, broadcast out | Decides which camera or feed goes where | Every crosspoint is labelled with its source camera's grid position (Phase 1 §2) |
| Record start/stop (per server) | Record servers | Captures the show and the ship's own camera record | Server health and remaining capacity read at the panel |
| Camera rail power enable | Rail/dolly drives on the set grid | Powers camera movement on its mounted tracks | **Interlock:** rails are dead while the maintenance key is in — power second, hands first |
| Talkback selector | Talkback circuits → bridge, DC central, set floor | The technical position talks to the bridge and the floor without leaving the panel | The bridge circuit is the same standing circuit as Phase 1 §4.2's studio-to-bridge row |

### 3.3 Galley / services panel

| Control | Actuator it drives | Function it performs | Trace / interlock note |
|---|---|---|---|
| Hood suppression release | Galley hood extinguishing system + cooking-fuel shutoff | Floods a galley fire at its source | **Life-first interlock:** the fuel shutoff proves closed before the suppression discharges — the system never feeds the fire it is fighting |
| Cooking-fuel isolation valve | Fuel line valves to the ranges | Cuts fuel to the galley in one action | Valve position from the valve; this control also answers to the fire panel (Phase 1 §4.1) |
| Cold-store temperature watch | Reefer plant sensors → panel alarms | Watches every cold store that feeds 116 souls for 180 days | Alarm setpoints are labelled per store; a silent reefer is found by this panel, not by the food |
| Water plant start/stop | Distillers + electrolysers (Program §4.4) | Makes the ship's water | Output and quality read at the panel; the plant's product traces to the tanks it fills |
| Grey/black water transfer | Transfer pumps + treatment plant | Moves waste water through the closed loop | Tank levels read from the tanks; no transfer runs against a full receiving tank |
| Stores hoist control | Galley/deck stores hoists | Moves provisions between Deck 0 stores and the galley | Hoist limit switches are the control's own report — it stops at its limits, not at an operator's guess |
| Vitals repeater (display only) | — | Repeats §3.5 alerts in the galley | One of the Chairman's six named alert stations (Import 003B); display only — the galley watches, medical answers |

### 3.4 Capsule local panels (inside every cabin-capsule — crew, guest, and the owner's suite-capsule alike)

| Control | Actuator it drives | Function it performs | Trace / interlock note |
|---|---|---|---|
| SEAL control | Capsule hatch dogs + seal compressor | Seals the capsule pressure-tight | **Life-first:** seal state is proven by pressure test the capsule runs on itself — SEALED is a measurement, not a lamp on a switch |
| RELEASE handles (two, on opposite faces) | Mechanical-hydraulic release gear | Lets the capsule go — reachable upright, heeled, or capsized (Program §4.3) | **Interlocks:** release cannot arm until SEALED is proven AND capsule air reads ≥ the 72-hour charge; the bridge board (Phase 1 §4.1) watches state and cannot work this release — nobody ejects a cabin from outside it |
| Air plant start | Capsule O₂ store + CO₂ scrubber | Starts the capsule's own 72 hours of air | Starts automatically on seal; manual start is the backup, and the panel says which |
| Beacon + comms | Capsule beacon + comms set | Announces the capsule from the moment it lets go | Automatic on release; the beacon's first transmission is the release itself |
| Ascent state readout (display) | Drogue + self-righting ballast sensors | Shows the occupant the ascent state — rising, rate, surface | Display only; the capsule flies itself, the readout keeps the people inside informed, not busy |
| Call control | Internal comms circuit → bridge | The capsule talks to the ship while docked | Same circuit family as Phase 1 §4.1; a docked capsule is a room, and rooms can call |
| Vitals node (no control — a sensor) | §3.5 sensing set | Watches the capsule's sleepers | §3.5 — the capsule is a sealed room, which is exactly why it is a watched room |

### 3.5 VITALS ALERT SYSTEM (Import 003B — the Chairman's system, engineered)

**Why it exists, in his framing:** her sealed and soundproof rooms are her safest rooms — and the rooms where a person in distress cannot be heard. So the rooms themselves watch. **Scope:** every cabin-capsule (38), the owner's suite rooms, the studio, the library (§5), the comms room, and the medical bay's own observation berths — **44 sensing nodes**.

**Sensing (every sensor explainable, EARTH-TRACED principles):**

| Sensed | Sensor | How it traces |
|---|---|---|
| Presence + motion | Millimetre-wave radar node, ceiling-mounted per room | Radar return → presence/motion state. Real Earth technology (radar respiration/presence sensing) — no camera, no image of anyone; the room senses movement, never watches faces |
| Heart rate + respiration | The same radar node (chest-motion extraction) + bed-frame ballistocardiography in berths | Two independent paths to the same two numbers — agreement is what raises an alert (§3.5 logic) |
| SpO₂ | Bedside clip in medical-adjacent cabins and the observation berths; a voluntary wrist unit issued to any guest who wants one | Stated honestly: blood oxygen needs contact. Radar cannot read it and this design does not pretend otherwise — where no contact sensor is worn, SpO₂ is simply not part of that room's logic |
| Fall | Radar point-track (sudden height loss) + bathroom floor-pressure mat | Two-signal agreement required for a fall call |
| Prolonged stillness | The motion record itself, timed | Stillness is only meaningful against the vitals: still + normal vitals = sleep; still + abnormal or absent vitals = the alert path |

**Logic (the escalation ladder — dignity before alarm):**
1. Anomaly detected (fall signature, vitals out of bounds, or stillness with abnormal vitals) →
2. **In-room prompt first:** a soft chime and a lit panel in the room itself — *"Are you alright? Touch to answer."* A person who fell and is fine answers; a person who is asleep and fine answers or stirs, and the motion record clears it. 60 seconds to answer.
3. No answer, or an answer of *help* → the alert class fires (§3.5 classes) to the six stations.
4. Every step is logged with its timestamps — the log is how false alarms get engineered down instead of argued about.

**Alert classes (the thread's Amber/Red/Blue/White, ADOPTED with definitions, plus the in-room stage above as the improvement — marked PROPOSED-ADOPTED for the Chairman's eye):**

| Class | Meaning | Where it flashes |
|---|---|---|
| **WHITE** | System information: a node offline, a drill, a test | The owning watch station only, steady — never ship-wide |
| **AMBER** | Caution: abnormal trend, or a vitals node that has lost agreement between its two paths | Medical bay + the nearest watch station — a person goes and looks |
| **RED** | Distress: fall + no answer, vitals out of bounds + no answer, stillness + abnormal vitals + no answer | **All six stations, flashing:** medical bay (hospital), captain's cabin, bridge/deck watch, galley, engineering watch, security — the Chairman's six, as he named them |
| **BLUE** | Confirmed medical emergency — raised by a human (the medic who arrives, or the room's occupant pressing HELP) | Ship-wide medical call: the Asokynaka is alerted, the nearest station pod (§3.4's shipmates) is readied, medical bay prepares |

**Trace table (sensor → logic → alert path):**

| Sensor | Logic it feeds | Alert path it can raise |
|---|---|---|
| Radar presence/motion node | Presence state, fall signature, stillness timer | In-room prompt → AMBER/RED per the ladder |
| Radar vitals extraction (HR/resp) | Vitals bounds check, agreement with bed sensor | In-room prompt → AMBER (trend) / RED (bounds + no answer) |
| Bed ballistocardiography | Second HR/resp path — agreement or disagreement | Disagreement alone = AMBER (a sensor arguing with itself is a maintenance fact, not an emergency) |
| SpO₂ clip / wrist unit (where worn) | Vitals bounds check | As radar vitals |
| Bathroom floor-pressure mat | Fall confirmation (second signal) | With radar fall signature → in-room prompt → RED |
| Room answer panel (the occupant's touch) | The ladder's answer input | HELP touch = BLUE path directly; OK touch clears and logs |

**Price (CREATED-WITH-TRACE):** 44 nodes × 6,800 REE (radar node + bed sensor + room panel, sensing works package) = 299,200 · 6 alert stations × 22,000 REE (flashing zone panels tied into the ship's panels of §3.1–3.3 and Phase 1 §4) = 132,000 · logic servers + logging package 68,000 → **499,200 REE**.

### 3.6 Gift shop panel — NO CASHIER (Import 003B lock)

The shop sells by itself: goods carry RFID tags; the guest walks out with what they chose; the ship's account settles it. No cashier, no till, no queue — and no trap: the system's failure mode is an open door, never a locked one.

| Control / element | Actuator it drives | Function it performs | Trace / interlock note |
|---|---|---|---|
| Entry/exit sensor gate | Tag reader array + gate state sensors | Reads every tag crossing the threshold, in or out | **Life-first:** the gate is a sensor arch, not a barrier — egress is always physically free, alarm or no alarm, power or no power |
| Acquisition logic | Reader array → shop server | An item that leaves in a guest's hand is acquired by that guest — that is the whole transaction | The server's record is item, tag, time, and the account it settles to — every sale traces like every button aboard |
| Account charge | Shop server → guest's ship account | Posts the charge to the guest's account (REE aboard; the Earth-side settlement is the store system's, not this panel's) | The guest sees every charge on their own account screen; a disputed charge is a record lookup, not an argument |
| Untagged-item alert | Gate sensors → shop attendant call | An item crossing without a readable tag calls a person | A person comes — the system summons help, it does not accuse; tag failures are the common case and are treated as such |
| Attendant call (guest's control) | Internal comms → attendant station | Any guest can call a human to the shop at any time | Autonomous never means abandoned: the call circuit is the ship's own (§3.1 family) |
| Stock/tagging station (crew side) | Tag printer/applicator + stock record | New stock is tagged and entered before it shelves | An untagged shelf item is a stock fault found by the daily sweep (§6 checklist), not by a guest at the gate |

**Price (CREATED-WITH-TRACE):** gate arch + reader array, tagging station, shop server and account link — autonomous-shop package **185,000 REE**. Stock itself rides the fit-out and Stage 11 stores lines.

---

## 4. EMERGENCY BUOYANCY SYSTEM (Import 003B — the Chairman's invention, engineered)

**His invention:** inflatable lift bags underneath and around the hull, deployed if she loses trim or is sinking — in any mode. Engineering's job is to make it explainable, sized, and priced.

### 4.1 Why compressed air — not helium (stated plainly, because he asked the system to be explainable)

Lift underwater comes from **displaced water**, not from the gas's lightness in air: a cubic metre of *any* gas at ambient pressure pushes aside a cubic metre of sea (≈ 1.025 t) and the gas itself weighs almost nothing either way — helium buys no extra lift below the surface. Against helium: it is scarce and bought, it leaks through seals faster than any other gas (the smallest molecule there is), and the ship cannot make it. **For compressed air:** the ship already makes it (her HP compressors, §3.1), already stores it (the flask system her ballast blow uses), and already trusts it with her life in the EMERGENCY BLOW. One gas, one plant, one set of gauges — every part traceable. **The bags run on compressed air.**

### 4.2 The system (CREATED design on RECORD displacements)

| Element | Design |
|---|---|
| Bags | Reinforced aramid-elastomer lift bags in faired recesses along the casing's lower sides — stowed flush (the grid law: a stowed bag changes no line of §1.6), deployed downward/outward |
| Zoning | **3 zones × port/starboard pairs = 6 bag groups:** FWD (x ≈ 25 m), CENTRAL (x ≈ 76 m), AFT (x ≈ 127 m) — each group independently valved, so lift can be placed where the casualty is |
| Volume | 200 m³ per group → **1,200 m³ total** = 1,230 t of lift at the surface ≈ **5.1% of submerged displacement** (23,900 t, RECORD) |
| Air supply | Dedicated section of the HP flask bank: **12 flasks × 2.0 m³ at 300 bar ≈ 7,200 m³ of free air** — a full surface deployment (1,200 m³) five times over, or the staged ascent profile of §4.3 |
| Valving | Per-group inflation valves + per-bag relief valves (a rising bag vents its expansion instead of bursting — the ascent is metered, never a balloon ride) |
| Sensing | Inclinometers (heel/trim), bag pressure and deployment state per group — all reading at the bridge and DC panels |

### 4.3 The three modes

| Mode | Trigger | What the system does |
|---|---|---|
| **1. Surface stabilization** | Manual from bridge/DC, or heel beyond the harbour limit | Partial inflation of the groups the casualty calls for — a holed casing section, a list alongside, a trim she cannot pump out: the bags hold her level while DC works (§3.1) |
| **2. Self-righting** | Heel past the righting threshold with the ship surfaced or shallow | The **low side's** three groups inflate together: 600 m³ ≈ 615 t of lift at ≈ 8.5 m of lever ≈ **5,230 t·m of righting moment** (design figure) — she is rolled back toward upright by placed buoyancy, the same physics as §3.4's self-righting capsules, at ship scale |
| **3. Ascent assist** | Negative buoyancy she cannot blow out — sinking, or a dead ship that must rise | Metered inflation as she rises: ambient pressure falls as she ascends, so the valves feed the bags in stages and the relief valves breathe off the expansion — lift grows as she needs it and never runs away with her. Stated honestly: at great depth a bag inflated against 400 bar of sea is a flask problem, not a bag problem — the system's full-lift case is the sinking-arrest and shallow/mid-depth ascent; the deep case remains the cluster's own independence (Program §4.3) and this system does not pretend otherwise |

**Interlocks (life-first, in the panels of §3.1 and Phase 1 §4.1):** deployment is a guarded, logged control at the bridge and DC central (two stations, either can fire it — a casualty may take one); inflation is inhibited above 5 knots (a bag torn off at speed is debris, not buoyancy); auto-inflation exists only in Mode 2 and only surfaced/shallow — at depth, a human orders it. Bag state (STOWED / DEPLOYING / SET / FAULT) reads beside the controls, from the bags' own sensors.

### 4.4 Price (CREATED-WITH-TRACE)

EARTH-TRACED anchor: commercial salvage pontoons sell at ≈ $333 per tonne of lift (a 48.5 t pontoon at $16,161, published listing) → 166.50 REE/t at the bridge. Our bags are custom, deep-rated, hull-integrated — priced as packages, with the Earth figure named as the floor they stand on:

| Line | Build-up | Total (REE) |
|---|---|---|
| Bag groups | 6 × 205,000 (205 t of lift per group; ≈ 6× the commercial per-tonne floor, for depth rating, aramid build, and hull integration — stated, not smuggled) | 1,230,000 |
| HP flask bank section | 12 × 62,500 (300-bar flasks, manifolded, through intake) | 750,000 |
| Valving + control package | Per-group valves, relief trains, panel sections at bridge + DC | 540,000 |
| Recesses + fairing doors | Casing works to stow six groups flush on the §1.6 lines | 380,000 |
| **EMERGENCY BUOYANCY TOTAL** | | **2,900,000** |

---

## 5. THE LIBRARY — RECONCILIATION, QUESTION GATE, DEDICATION (Import 003B)

**The reconciliation, stated once and plainly:** there is **ONE library** on this ship. Phase 1 placed it where the Program put it — on **Deck 5, Ebenezer's floor** (x = 72–100 m, double-height cut, books stocked to the walls; Phase 1 §2.3, §2.5). The old yacht thread's separate Culture-deck library (that thread AI's D+2 layout) was never adopted — the Program's grid superseded it before Phase 1 began — so nothing is moved and nothing is duplicated: the thread's library and Phase 1's library are the same room, and it lives on the owner's deck. Import 003B confirms the placement in the Chairman's own words. **Closed.**

**The question gate (Import 003B lock — CREATED mechanism):** entry to the library is earned, not opened. A prompt terminal at the door asks a question — drawn from a question bank Ebenezer owns and can change; the questions are his to set (the 50 Questions culture of the house, at a door). Ebenezer passes. A person Ebenezer has allowed passes — the allowance list is his, kept at the gate. A wrong answer **quietly denies**: the door simply does not open, no alarm sounds, no scene is made — and the attempt is **logged** (who, when, which question) for Ebenezer's eye. Aboard a ship where every button traces, this door traces too:

| Control | Actuator it drives | Function it performs | Trace / interlock note |
|---|---|---|---|
| Question prompt terminal (library door) | Gate logic + door lock actuator | Asks the question, judges the answer against Ebenezer's bank, opens or quietly denies | The bank and the allowance list are Ebenezer's own settings, changed only at his master panel (Phase 1 §4.3); every attempt — pass, denial, allowance used — is a log line with a timestamp |
| Library door lock | Lock actuator + seal | Opens on a pass; stays shut on a denial | **Life-first interlock, above the gate:** the door is a pressure-boundary door of the owner's deck capsule line — in any dive or emergency state the gate logic is bypassed by the ship's muster/seal system (Phase 1 §4.1), and from inside, the door always opens by hand. A question never stands between a person and their safety, in either direction |

**The dedication (Import 003B lock):** the library is **dedicated to Kisha** — the Chairman's mom, as the Import 003B record carries his words. Her name is written **beautifully** at the entry: a calligraphed dedication panel, lettered by hand as its own piece of art — **expressly not in the ship's standard font**, because she is not ship's equipment. The panel is a named fit-out piece (artisan lettering through intake), and the dedication is entered in the ship's provenance record like everything aboard: who it honours, who lettered it, when it was set.

**Price (CREATED-WITH-TRACE):** prompt terminal + gate logic + lock integration 28,500 · calligraphed dedication panel (artisan work through intake) 18,000 → **46,500 REE**. The library's fit-out itself already rides Annex B §B.5's owner's-deck premium; this line is only the gate and the dedication.

---

## 6. BRANDING + COMPLETENESS (Import 003B — the build sheets carry both)

### 6.1 Tasteful name application — the branding schedule

His rule from the thread: the names appear where they belong, worked into the ship — never shouted, never absent. The three names of the house for this schedule: **The NightStep** (the ship), **ErsatzReality Studios** (the house), **Ebenezer** (the owner) — and **Vicara** where the thread placed it (the pendant material of Import 003; gift-shop pieces).

| Where | What | Treatment |
|---|---|---|
| Helipad | **ErsatzReality Studios** lettered across the pad | Already locked (Import 003; Phase 1 §2.5) — the working mark, high-contrast, non-reflective |
| Aft glass doors | The NightStep's name + house mark | Etched into the glass — light catches it, paint never does |
| Glassware, ship's service | House mark | Etched, small, at the base — every glass aboard carries it |
| Select chairs (studio set, owner's office, library reading chairs) | House mark / ship's name | Embroidered, thread-matched — felt before it is seen |
| Owner-office carpet | The owner's name worked into the carpet's border | Woven, not printed — the floor of Ebenezer's office carries Ebenezer |
| Crew off-ship dress | ErsatzReality gear | The crew ashore are the house's face: full gear issue per crew member, replaced on wear — rides the crew phase's wardrobe lines when the crew is built (later phase, his order) |
| Gift shop stock | **Only** The NightStep / NightStep / ErsatzReality Studios marks **+ Vicara** pieces | The shop sells nothing else under any other name (Import 003B lock) — §3.6 works the shop; this row fixes what it may sell |
| Stern + bow boards | The NightStep | The ship's name boards, registry format (§6.2) — a real ship is named where harbours read names |

Branding application rides the fit-out packages (Annex B §B.5) — etching, embroidery, and weaving are fit-out crafts; no separate branding line is created, and this schedule is the checklist those packages are worked against.

### 6.2 The completeness standard — the checklist every build sheet now carries

His words from the thread: everything finished, badged, wired — *"and then some — things I don't know."* The checklist below is appended to the build sheets from this phase forward; a sheet is not complete until every row is answered, and the last row is the standing answer to "things I don't know."

| # | Completeness item | Standard |
|---|---|---|
| 1 | **Badging + certification** | Every pressure boundary carries its plate certificate (Annex B chain identity); the ship carries her registry boards (name, home port MuusyMuur, registry number — serial law); every capsule and pod carries its own serial plate and its PT-stage sign-offs; machinery plates state maker, rating, and the panel row it answers to (§3 / Phase 1 §4) |
| 2 | **Every outlet placed** | Every electrical outlet, light point, and sound point is placed on the grid (Phase 1 §2 coordinates) in its room's sheet — count per room stated, position stated; no room's sheet closes with an unplaced outlet |
| 3 | **Every outlet wired — for light and for sound** | Each placed point traces: breaker (labelled, Program §1.3) → cable run → point → the light or speaker it feeds. A speaker that cannot be traced to its feed is a decoration and is struck |
| 4 | **Every control traced** | §3 + Phase 1 §4 + Program §1.6 cover every panel; a control found in build with no row gets a row or gets removed — the rule, applied as a checklist row |
| 5 | **Every aperture true** | The §1.6 offsets + Phase 1 §2.5 window table: outside and inside agree, room by room, signed per deck |
| 6 | **Serials on everything** | Ship, capsules, pods, subs, panels, and the dedication panel (§5) — each with its provenance sheet (Annex A/B sheet labour) |
| 7 | **The "and then some" sweep** | Each phase closes with a second checker's unknowns sweep: a named checker who did not write the sheet walks it asking only *"what is missing that nobody listed?"* — findings land as OPEN lines with closers, in the next phase. This row is how "things I don't know" gets found by the system instead of by the Chairman |

---

## 7. PT-0 — EXECUTION READINESS

*Phase 1 specified the coupon program and priced its branches. Phase 2 makes it executable: the plate is ordered, the lab sequence has hold points, the results land in a form, and a decision page prices whatever the coupons say. Nothing here waits on anything but the lab standing up.*

### 7.1 The plate order (through the Annex B chain)

Phase 1 priced **525 kg of finished coupon blanks** (210 coupons × 2.5 kg average). Blanks are machined from plate, and machining yield on thick plate is ≈ 55% — the order is therefore placed by plate schedule, not by blank mass:

| Plate | Size | Mass at ρ = 4,000 kg/m³ | Serves |
|---|---|---|---|
| 2 × full-thickness plates | 155 mm × 1.2 m × 0.6 m | 446.4 kg each → 892.8 kg | Weld qualification (production thickness, production welders) + full-thickness fracture sets |
| 1 × development plate | 60 mm × 1.0 m × 0.55 m | 132.0 kg | Weld-procedure development + base-metal sets machined down |
| **ORDER TOTAL** | | **1,024.8 kg → order 1,025 kg** | Blanks machined from these plates and their offcuts |

**The chain, for this order (Annex B §B.1, worked):** 1,025 kg of plate ← ≈ 1,057 kg of sponge (rolling yield) ← ≈ **3.6 t of ilmenite concentrate** from the KEMYT coast source (at 0.3116 t of contained Ti per tonne and the chain's 85% reduction yield) — of the order's price, the ore in the ground is 1,025 × 0.64 = **656 REE**; the rest is miners, refiners, and mill people, each on a sheet, exactly as the Chairman's example demands. **Price: 1,025 kg × 43.75 REE/kg = 44,843.75 REE.**

**Execution delta, stated like §1.5's:** Phase 1's PT-0 total carried plate at 22,968.75 (the 525 kg blank mass). The order is 44,843.75 → **delta +21,875.00**. The delta is not consumed metal: ≈ 500 kg of offcut returns to yard plate stock at plate value. The decision page (§7.4) records the account's reading — recommended: the delta lands as a **stock purchase** (an asset on the yard's shelf), and PT-0's consumed cost stays Phase 1's 83,598.75.

### 7.2 Lab sequence with hold points

A hold point is a gate in the Chairman's sense: work stops there until the named reading is signed. Signatories are roles (Engineer of Record; Laboratory Lead) — the people are named when the laboratory stands up (Stage 1/2 of the bill sheet), and no hold point can be signed by the hand that did the work it checks.

| Hold point | Where | The reading that releases it |
|---|---|---|
| **HP-0 — Identity** | Plate intake | Every plate's provenance sheet verified against the Annex B chain (plate → ingot → sponge lot → concentrate lot). **No identity, no cutting.** |
| **HP-1 — First metal** | After tensile + impact (Phase 1 sequence step 2) | Yield/density first readings inside the §7.4 decision page's workable band — a bad lot dies here, cheap, before the expensive families run |
| **HP-2 — Procedure freeze** | Weld development complete | The production weld procedure is frozen in writing; qualification (§HP-5) runs on the frozen procedure only |
| **HP-3 — Racks loaded** | Creep start (day one, in parallel — the 1,000 h ≈ 42-day long pole) | 18 creep frames loaded and logged; the program's clock starts here, so the schedule is honest from day one |
| **HP-4 — Curves delivered** | Fracture + fatigue complete | K_IC readings against Phase 1's acceptance (≥ 90 MPa√m) and the S–N curve delivered as a curve — PT-1 cannot start its lifetime model without this signature |
| **HP-5 — Hands qualified** | Weld qualification complete | Every production welder's sets ≥ 95% of base yield (Phase 1 §1.3). **This hold point gates people:** an unqualified hand makes no production weld, whatever the schedule says |
| **HP-6 — Report + decision** | Program close | The §7.3 report is complete and the §7.4 decision page is applied and signed — the hull design's numbers are now measured numbers, and the account has moved by the rule, in the open |

### 7.3 The report form (the results land here — one form per coupon family, summary sheet per program)

| Field | Entry |
|---|---|
| Coupon ID / family | Serial per the house serial law; family per Phase 1 §1.2 |
| Provenance chain | Plate ID → ingot → sponge lot → concentrate lot (the HP-0 identity, carried through) |
| Test + machine + operator | Test type; machine ID; operator name — a reading without its hand is not a reading |
| Conditions | Temperature, rate, environment (seawater set), as run |
| Readings | Every coupon's value — not just the mean; the minimum is a design input (Phase 1 §1.3) |
| Family summary | Mean, minimum, scatter; measured σ_y / ρ / E for the program |
| Acceptance reading | PASS / FAIL against Phase 1 §1.3, per family, with the failing coupons named |
| Branch triggered | The §7.4 branch the summary fires — or NONE |
| Signatures | Laboratory Lead (results) · Engineer of Record (acceptance) — two hands, per HP discipline |

### 7.4 The decision page (applies the one-line rule to whatever the coupons say)

**The rule (Phase 1 §1.5, carried verbatim):**

> **Structural price = (1,650 ÷ σ_y,measured) × (ρ_measured ÷ 4,000) × 423,850,000 REE**

**The page, filled in the day HP-6 signs:**

| Line | Entry |
|---|---|
| Measured σ_y (tensile mean, with minimum) | ______ MPa (min ______ MPa) |
| Measured ρ | ______ kg/m³ |
| Measured E | ______ GPa (scantling check §1.3 re-run if E moves > 5%) |
| New shell thickness t = 0.15 × (1,650 ÷ σ_y) | ______ m (no thinning below 0.15 on good news — Phase 1: surplus is banked as margin until PT-1) |
| New structural line, by the rule | ______ REE (Δ vs 423,850,000: ______) |
| Cross-check against Phase 1 §1.5 branches | 1,400 MPa branch / 1,200 MPa branch / density case / none — the pre-computed table must agree with the rule's output; disagreement stops the page until it is explained |
| Displacement consequence | Δ mass ______ t vs the budget's remaining margin (≈ 430 t after §1.5) — if the budget does not close: move (a) PT-1 sandwich/casing recovery → (b) cluster growth + RECORD displacement re-derivation (**Chairman's ruling — never slipped past him**) → (c) stores/endurance trades, in that order |
| Non-price fail paths | Fracture short → procedure/plate-route rework + re-coupon (Phase 1 §1.3) · Fatigue short → PT-1 re-design on the real curve · Creep short → sustained-load stations re-rated · Weld short → hands re-qualify at HP-5. None of these is a price event; all are stated here so a bad coupon is a procedure, not a crisis |
| Scantling interaction | If σ_y fires a branch, §1.3's frame checks re-run at the new thickness before any plate is cut — the decision page is not complete until the re-run is attached |
| Signatures | Engineer of Record · Laboratory Lead · filed as a dated annex instruction to the bill sheet |

### 7.5 What PT-0 costs, restated for execution

Phase 1 total **83,598.75 REE** stands (coupon plate at blank mass, machining + lab labour 40,320, creep-rack occupancy 18,000, provenance sheets 2,310) · plate-order execution delta **+21,875.00** (§7.1, recommended reading: yard stock asset) → **execution cash figure 105,473.75 REE**, consumed cost unchanged at 83,598.75 under the stock reading.

---

## 8. PHASE 2 — PRICES CREATED AND WHAT STAYS OPEN

| Item | Price (REE) | Mark |
|---|---|---|
| Scantling reconciliation delta (§1.5) | +47,232,500.00 | CREATED-WITH-TRACE — engineered volumes through the Annex B chain; lands as a dated line at the parent sheet's next annex |
| Weld-length schedule (§2) | 6,887,270.00 | CREATED-WITH-TRACE — wire/gas on named Earth bands; labour at the record's rate; closes Annex B's consumables UNKNOWN |
| Emergency Buoyancy System (§4) | 2,900,000.00 | CREATED-WITH-TRACE — Import 003B system; Earth lift-bag floor named |
| Vitals Alert System fit (§3.5) | 499,200.00 | CREATED-WITH-TRACE — Import 003B system; alert classes PROPOSED-ADOPTED |
| Gift-shop autonomous package (§3.6) | 185,000.00 | CREATED-WITH-TRACE — Import 003B lock |
| Library question gate + dedication panel (§5) | 46,500.00 | CREATED-WITH-TRACE — Import 003B locks |
| PT-0 plate-order execution delta (§7.1) | +21,875.00 | CREATED-WITH-TRACE — recommended reading: yard stock asset |
| Phase-2 engineering (§1–§7: scantlings, fairing, panels, readiness) | 59,200.00 | CREATED-WITH-TRACE — 1,850 naval-architecture hours × 32.00 REE/h |
| **Phase 2 created total** | **57,831,780.00** | Lands on the running account (598,396,820 REE, Annex B §B.6) as dated lines when the parent sheet next annexes; the account is not restated here |

**OPEN, each naming what closes it:**
1. **PT-1 hydrostatics + buckling verification** — closes on the faired lines (§1.6) inside the PT-1 model; §1.3's checks are design-stage readings until then.
2. **PT-0 measured numbers** — close at HP-6; §7.4 prices any outcome in one minute.
3. **Vitals node room list, final** — the 44-node count closes when fit-out sheets place every sealed/soundproof room on the grid (§6.2 row 2 discipline).
4. **Library question bank + allowance list** — Ebenezer's own settings; the gate (§5) is built to receive them, and they are his to write, not engineering's to invent.
5. **Crew-phase branding lines** (off-ship gear issue, §6.1) — close when the crew is built, in the crew phase, on the Chairman's standing order ("not the crew yet — the ship").
6. **The §6.2 row-7 sweep of this phase** — the second checker's unknowns walk of this sheet; its findings open Phase 3.

*End of Detailed Design Phase 2 DRAFT. Filed 2026-11-28 under the standing authorization, the corrected No-Guessing Gate, and the Explainable-Tech Rule. Companions: `nitestep-detailed-design-phase1-DRAFT-2026-11-28.md`, `nitestep-engineering-program-DRAFT-2026-11-28.md`, `nitestep-bill-sheet-DRAFT-2026-11-27.md` (Annex B), `thread-imports/IMPORT-003B-record.md`.*

---

## ERRATA — DATED 2026-11-28 (appended by Detailed Design Phase 5; the text above stands as filed)

**The §8 total line of this file is mis-added.** Phase 5 re-derived every §8 line from its own section build-up, twice (by hand from the build-ups, and by independent summation). Every line checks exactly:

- Scantling reconciliation delta (§1.5): 269.9 m³ × 4,000 kg/m³ = 1,079,600 kg × 43.75 = **47,232,500.00** ✓
- Weld-length schedule (§2.2): 4,844,160 + 8,169 + 145,325 + 133,616 + 1,756,000 = **6,887,270.00** ✓
- Emergency Buoyancy System (§4.4): 1,230,000 + 750,000 + 540,000 + 380,000 = **2,900,000.00** ✓
- Vitals Alert System fit (§3.5): 299,200 + 132,000 + 68,000 = **499,200.00** ✓
- Gift-shop autonomous package (§3.6): **185,000.00** ✓
- Library question gate + dedication panel (§5): 28,500 + 18,000 = **46,500.00** ✓
- PT-0 plate-order execution delta (§7.1): 44,843.75 − 22,968.75 = **21,875.00** ✓
- Phase-2 engineering: 1,850 h × 32.00 = **59,200.00** ✓

**The eight lines sum to 57,831,545.00 REE — not the 57,831,780.00 printed as the §8 total.** The mis-added line is the §8 total line itself: it overstates the sum of its own lines by **235.00 REE**. No priced line in this file changes; the correct Phase 2 created total is **57,831,545.00 REE**. The running account is restated on the corrected figure in the Annex C addendum appended to `nitestep-bill-sheet-DRAFT-2026-11-27.md` (also dated 2026-11-28), which shows the arithmetic both ways. This closes the open reconciliation item recorded in Annex C §C.2.


---
**CORRECTION — 2026-11-28 (Victor, main chat):** the name "Kisha" for Ebenezer's mother is REMOVED. That was Victor's Earth wife's name, carried in by the old thread — it is not the name of Vyctor's wife / Ebenezer's mother. Her name is UNKNOWN and stands unwritten until Victor gives it. The library dedication stands — dedicated to his mother — with her name left blank. Everywhere this file says "Kisha" for her, read: his mother, name unknown.
