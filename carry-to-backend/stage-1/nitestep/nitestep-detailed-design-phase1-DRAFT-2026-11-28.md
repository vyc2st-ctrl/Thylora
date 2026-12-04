# NITESTEP — DETAILED DESIGN, PHASE 1

**DRAFT — 2026-11-28. Paper engineering only: test plans, grid numbers, one equation set, one control-trace table. No imagery, nothing built, nothing cut.**

Written under the Chairman's standing authorization of 2026-11-28 (engineering moves; do not wait on him), continuing `nitestep-engineering-program-DRAFT-2026-11-28.md` (cited below as "the Program") and priced through `nitestep-bill-sheet-DRAFT-2026-11-27.md` **Annex B** (the titanium chain: plate at **43.75 REE/kg**, ore traced to the KEMYT coast ilmenite at 0.64 REE of ore inside each kilogram of plate). Bound by the gates of 2026-11-28: the corrected No-Guessing Gate (never invent over a record; where the record is silent, CREATE and trace the creation to its origin) and the Explainable-Tech Rule (every line traces to a function).

**Marks:** RECORD = stands in the record (Blueprint NS-500-A1 or the Chairman's rulings). EARTH-TRACED = real-world figure/principle, source named. CREATED = engineering's design where the record is silent, derivation shown. CREATED-WITH-TRACE = a price created under the gate, its origin chain printed or cited to Annex B. OPEN = not yet closable, with what closes it named.

**Phase 1 closes three of the Program's open items** (§6 of the Program): the PT-0 coupon program is specified and priced with its outcome branches pre-computed (§1); the master grid is drawn to numbers (§2); the motion equation is produced (§3). The full control-trace table for the bridge, studio, and owner's deck is at §4. The Chairman's caution rides over the whole phase, as it rides the Program: **no breaching holes in the work — coupons and models are broken so the ship never is.**

---

## 1. PT-0 COUPON PROGRAM — PROVING THE ALLOY'S TWO NUMBERS

### 1.1 What stands on these numbers

The hull design (Program §2.3, Annex B §B.2) leans on two CREATED design properties of our graphene-reinforced titanium:

- **Yield strength σ_y = 1,650 MPa** — sets the shell thickness: t = P_d · R ÷ σ_allow, with design pressure P_d = 50.3 MPa (1.25 × the 40.2 MPa ambient at the 4,000 m rating, EARTH-TRACED physics), cluster radius R = 3.4 m, σ_allow = σ_y ÷ 1.5 = 1,100 MPa → membrane need 0.155 m, design shell **0.15 m**.
- **Density ρ_alloy = 4,000 kg/m³** — sets the hull mass: 2,422 m³ of structural composite × 4,000 = **9,688,000 kg**, priced in Annex B at 43.75 REE/kg = **423,850,000 REE** (the structural line inside the 431,152,163 REE hull total; running build account 598,396,820 REE).

PT-0 exists to prove or correct these two numbers **on coupons, before any hull plate is cut** (Program §3, stage PT-0). If the coupons correct them, §1.5's pre-computed branches move the thickness, the mass, and the price by arithmetic that is already on this page — nobody discovers the cost later, and nobody argues with a coupon.

### 1.2 The coupon set (CREATED — test design)

All coupons are cut from production-route plate: same sponge, same alloying, same rolling as hull plate will see, so the test proves the *supply chain*, not a laboratory special. Weld coupons are welded by the production welders, on the production procedure, because the hull is only as strong as its welds.

| Coupon family | Count | What each coupon is | What it proves |
|---|---|---|---|
| Tensile | 36 | Standard flat tensile specimens — 12 base metal (longitudinal), 12 base metal (transverse), 12 cross-weld | σ_y and ultimate strength, both rolling directions, and across the weld |
| Fracture toughness | 24 | Compact-tension specimens, base + weld + heat-affected zone | Resistance to crack growth (acceptance value §1.3) — a hull must tear slowly or not at all, never unzip |
| Fatigue | 48 | S–N specimens at 4 stress levels × 12 | The endurance curve — every dive is one pressure cycle; the ship's life is counted in these cycles (Program §3, PT-1 consumes this curve) |
| Creep | 18 | Sustained-load specimens on heated racks, 1,000 h minimum run | That the alloy does not slowly stretch under a load it will hold for months submerged |
| Weld qualification | 60 | The production welders' own joints: tensile + bend + impact sets per welder per position | That THESE hands, on THIS procedure, produce joints that carry the base metal's numbers |
| Seawater exposure | 24 | Immersion + crevice specimens in flowing seawater | That the sea does not eat the boundary between tests |
| **Total** | **210** | Average blank 2.5 kg → **525 kg** of production plate | |

### 1.3 Test sequence and pass/fail readings (CREATED acceptance criteria, stated before any coupon is cut)

Sequence: (1) plate identity + provenance sheet per coupon (Annex B chain — every coupon traces to its plate, its ingot, its sponge lot); (2) tensile + impact first (fast, cheap, kills a bad lot early); (3) fracture + fatigue; (4) creep racks run in parallel from day one (they are the long pole — 1,000 h ≈ 42 days); (5) weld qualification last, on plate that has already passed, so a weld failure is a weld failure and not a plate failure wearing a disguise.

| Reading | PASS | FAIL — and what happens |
|---|---|---|
| Yield, tensile set | Mean ≥ 1,650 MPa **and** no single coupon below 1,600 MPa | Branch table §1.5 applies at the measured mean — the design re-sizes by formula, not by meeting |
| Density | 4,000 ± 100 kg/m³ | §1.5 density sensitivity applies at the measured value |
| Fracture toughness | K_IC ≥ 90 MPa√m (CREATED acceptance value) in base, weld, and HAZ | Weld procedure and plate route reworked and re-couponed; hull design does not proceed on a brittle boundary at any yield number |
| Fatigue | S–N curve delivered (a curve is the deliverable, not a single pass number); design point: ≥ 400 MPa at 10⁷ cycles | PT-1's lifetime model consumes the real curve; if the curve falls short, frame spacing and stress levels re-design in PT-1 — on paper |
| Creep | ≤ 0.1% strain at 1,000 h at design stress | Sustained-load stations (deep moorings, long submergence) re-rated; shell stations near penetrations re-checked in PT-1 |
| Weld efficiency | Weld coupons ≥ 95% of base-metal yield | The welder re-qualifies or the procedure changes; no production weld is made by an unqualified hand — this reading gates people, not just metal |

### 1.4 What PT-0 costs (CREATED-WITH-TRACE)

| Line | Build-up | Total (REE) |
|---|---|---|
| Coupon plate | 525 kg × 43.75 REE/kg (Annex B chain, step 5) | 22,968.75 |
| Machining + laboratory labour | 210 coupons × 6 h average (machine, test, record) = 1,260 h × 32.00 REE/h (the record's skilled band point, as used in Annex B §B.5) | 40,320.00 |
| Creep-rack occupancy | 18 frames × 1,000 h — yard laboratory package rate (CREATED; replaced by the lab's own intake sheet when the laboratory stands up, the same replacement rule as Annex B step prices) | 18,000.00 |
| Provenance sheets | 210 × 11.00 REE (the sheet-labour rate of Annex A/B) | 2,310.00 |
| **PT-0 TOTAL** | | **83,598.75** |

### 1.5 The branches — pre-computed, priced through the Annex B chain

Shell thickness scales inversely with yield at fixed factors: **t_new = 0.15 m × (1,650 ÷ σ_y,measured)**. Structural volume scales with thickness (same 11,963 m² of cluster lateral area, same +35% frames/bulkheads/caps allowance as Annex B); mass at the design density; price at 43.75 REE/kg. The non-structural hull lines (layers 1, 2, 3, 5, 6, 7 = 7,302,163 REE) do not move on a yield branch — they are area- and volume-of-sandwich lines, not membrane lines.

| Branch | σ_allow | Design shell | Structural volume | Structural mass | Structural line | Δ vs base | New hull total (B.2) | New running account (B.6) |
|---|---|---|---|---|---|---|---|---|
| **As designed** (σ_y = 1,650) | 1,100 MPa | 0.150 m | 2,422 m³ | 9,688,000 kg | 423,850,000 | — | 431,152,163 | 598,396,820 |
| **Yield 1,400 MPa** | 933 MPa | 0.177 m | 2,854.5 m³ | 11,418,000 kg | 499,537,500 | **+75,687,500** | 506,839,663 | 674,084,320 |
| **Yield 1,200 MPa** | 800 MPa | 0.206 m | 3,330.25 m³ | 13,321,000 kg | 582,793,750 | **+158,943,750** | 590,095,913 | 757,340,570 |

**What else each branch does — stated now, not discovered later:**

- **Displacement budget (Program §2.3).** Surfaced displacement is RECORD at 14,700 t; the budget's closing line (stores, crew, margins) is ≈ 1,510 t. The 1,400 branch adds **+1,730 t** of structure — it eats the whole margin line and 220 t more. The 1,200 branch adds **+3,633 t** — the budget does not close at all. Either branch therefore forces one of three moves, in this order of preference: (a) PT-1 finds the mass back in the sandwich and casing lines (they carry design fat by intention); (b) detailed design grows the cluster (radius or pressure length) and the displacements are re-derived — a change to RECORD figures, which is the Chairman's to rule, never engineering's to slip past him; (c) stores/endurance trades. The branch price above is the honest metal cost; the displacement consequence is printed beside it so the ruling, if it comes, is made with both numbers in view.
- **Rescue/command sub shells (Annex B §B.3).** Their titanium shell metal stands at 742,000 REE per boat. *If* detailed design shows those shells membrane-governed, they scale by the same factor: 1,400 branch → 874,500 per boat (**+397,500** across the three boats); 1,200 branch → 1,020,250 per boat (**+834,750**). Their scantlings are not yet designed, so this is a pre-computed factor, not a moved price — it applies automatically the day the scantling lands (OPEN — closes in detailed design phase 2).
- **Station pods (Annex B §B.3) do NOT move.** The pod shell (12 mm against a membrane need under 5 mm, Program §4.3) is set by buckling and impact margin, not by membrane yield — a yield branch does not re-size it. Stated so nobody pads the pod line with the hull's branch.
- **Good news is banked, not spent.** If coupons come back *above* 1,650 MPa, the shell does **not** thin: buckling, not membrane yield, sets the floor under the thickness (Program §2.3), and the surplus is held as margin until PT-1's buckling model — fed with PT-0's real numbers — says what it is worth.
- **Density sensitivity (the second number).** If density returns at 4,400 kg/m³ with yield intact: thickness unchanged, mass +968,800 kg, structural line **+42,385,000 REE**, and the same displacement-budget conversation as the 1,400 branch, at half its size. The general rule, for any measured pair: **price moves as (1,650 ÷ σ_y) × (ρ_measured ÷ 4,000) × 423,850,000 REE** — one line of arithmetic that any future coupon report can be priced through in one minute.

---

## 2. THE MASTER GRID, TO NUMBERS

*The grid law (Import 003, Program §2.6): a window seen from outside is the exact room inside — same position, size, orientation. This section makes the grid numeric so every drawing, model, and image can be checked against numbers instead of taste.*

### 2.1 The coordinate system (CREATED — extends Program §2.6)

- **x** — metres aft of the bow tip: x = 0 (bow) to x = 152.4 (stern). (RECORD length 152.4 m.)
- **y** — metres from the centreline: port negative, starboard positive. Beam 21.3 m (RECORD) → y = ±10.65 at the casing's widest.
- **z** — metres above the keel: z = 0 (keel) to z = 16.5 surfaced / 12.8 submerged (RECORD heights; the 3.7 m difference is the retracted crown, Program §2.5).
- **Stations** every 7.62 m (25 ft): St 0 at x = 0 through St 20 at x = 152.4 — the hull-form summary of §2.2 is read at these.
- **Ring frames** in the pressure cluster every 0.70 m across the pressure length (200 frames) — the spacing PT-1's buckling model works to.

### 2.2 Hull-form lines summary (CREATED design on RECORD dimensions)

Casing half-breadth and casing top height at each station (the outer form — free-flood casing, Program §2.1; the pressure cluster inside it is constant-section, §2.3, which is why the yacht's taper lives in the casing and the submarine's strength does not):

| Station | x (m) | Half-breadth (m) | Casing top z (m) | Form note |
|---|---|---|---|---|
| St 0 | 0.0 | 0.4 | 9.8 | Bow tip — raked stem |
| St 1 | 7.62 | 4.6 | 12.4 | Bow flare rising |
| St 2 | 15.24 | 7.8 | 14.6 | |
| St 3 | 22.86 | 9.6 | 15.8 | |
| St 4 | 30.48 | 10.4 | 16.3 | |
| St 5–13 | 38.1–99.06 | **10.65** | **16.5** | Parallel middle body — full beam, full height |
| St 14 | 106.68 | 10.5 | 16.4 | |
| St 15 | 114.3 | 10.1 | 16.1 | Stern taper begins |
| St 16 | 121.92 | 9.4 | 15.6 | |
| St 17 | 129.54 | 8.4 | 14.8 | |
| St 18 | 137.16 | 7.0 | 13.8 | Pump-jet ducts fair in below the waterline |
| St 19 | 144.78 | 5.2 | 12.6 | |
| St 20 | 152.4 | 2.8 | 11.4 | Stern end — terrace edge / beach-club transom |

This is a lines *summary* — station values for checking form and placing systems. The full faired offsets table is phase-2 work (OPEN — closes when the lines are faired in detailed design phase 2; nothing in this phase depends on finer offsets).

### 2.3 The 4-hull cluster, placed (CREATED — Program §2.1 made numeric)

| Item | Number |
|---|---|
| Hulls | 4 cylinders, 2 × 2 cluster |
| Radius (each) | 3.4 m |
| Pressure length | x = 6.2 m to x = 146.2 m (140 m) |
| Centres — transverse | y = ±3.6 m (port pair / starboard pair) |
| Centres — vertical | z = 3.6 m (lower pair), z = 9.4 m (upper pair) — centre spacing 5.8 m, hulls tangent-nested |
| Cluster overall width | 14.0 m (y = −7.0 to +7.0) — inside the 21.3 m beam; the space outboard of the cluster is the saddle-tank volume of §2.4 |
| Cluster overall height | 12.6 m (z = 0.2 to 12.8) — exactly the submerged height: submerged, the casing's crown is retracted and the cluster *is* the ship's height |
| Lateral area (check) | 4 × 2π × 3.4 × 140 = 11,963 m² — the Annex B figure, re-derived |
| Inter-hull passages | Cross-connecting trunks at x = 40, 76, 112 m (three stations), each a pressure-tight passage with hatches both ends — how crew move between hulls without leaving the boundary |

Deck soles (CREATED; decks are horizontal planes cutting the cluster — a room exists where its deck plane meets hull volume, which is how a 2 × 2 cluster carries six full decks):

| Deck | Sole z (m) | Lives in | RECORD function (Blueprint NS-500-A1) |
|---|---|---|---|
| Deck 0 | 1.0 | Lower hulls, lower plane | Tanks / Ballast / Storage |
| Deck 1 | 3.15 | Lower hulls, upper plane | Engineering / Systems |
| Deck 2 | 5.30 | Between-hulls plane + lower-hull crowns | Crew quarters / Bridge |
| Deck 3 | 7.45 | Upper hulls, lower plane | Entertainment / Dining / Galley (+ the studio, §2.5) |
| Deck 4 | 9.60 | Upper hulls, upper plane | Guest suites / Lobby |
| Deck 5 | 11.75 | Upper hulls' crown plane | **Owner's deck — Ebenezer's** (§2.5) |
| Deck 6 | casing deck, z ≈ 13.2–16.5 | Casing (surface only) | Helipad / Communications |

Clear headroom ≈ 2.05 m at the cluster's working planes (submarine practice, stated plainly) — except where a room is given a double-height cut through the plane above inside an upper hull: the studio (§2.5) and the owner's library carry those cuts, and the window table (§2.5) shows them, so the outside view and the inside volume stay the same room.

### 2.4 Tank arrangement, to numbers (CREATED arithmetic on RECORD displacements)

Main ballast: submerged − surfaced displacement = 23,900 − 14,700 = **9,200 t** of seawater = **8,976 m³** at 1.025 t/m³ (Program §2.2). The split:

| Tank | Position (x) | Side / place | Volume (m³) | Notes |
|---|---|---|---|---|
| MBT-1P | 20–50 m | Port saddle, outboard of cluster | 1,246 | Vents at its top (§4, DIVE lever) |
| MBT-1S | 20–50 m | Starboard saddle | 1,246 | |
| MBT-2P | 50–95 m | Port saddle, midships | 1,246 | Largest flood group — midships tanks flood last in the sequence, keeping trim through the dive |
| MBT-2S | 50–95 m | Starboard saddle | 1,246 | |
| MBT-3P | 95–130 m | Port saddle, aft | 1,246 | |
| MBT-3S | 95–130 m | Starboard saddle | 1,246 | |
| MBT-Bow | 6–20 m | Bow, inside casing below cluster | 750 | Floods first — takes the bow down in order |
| MBT-Stern | 130–146 m | Stern, inside casing | 750 | |
| **MBT total** | | | **8,976** | = the Program's required volume, to the cubic metre |
| Trim tank FWD | 18–26 m | Centreline, Deck 0 | 120 m³ (≈ 123 t) | Trim system (§3, §4) |
| Trim tank AFT | 126–134 m | Centreline, Deck 0 | 113 m³ (≈ 116 t) | Fwd + aft ≈ 239 t of transferable water = the ±1% variable ballast of Program §2.2 |
| HP air flasks | Along MBT-2 group | Inboard of saddle tanks | — | Feed the EMERGENCY BLOW (§4); flask pressure gauged at the panel |
| H₂ / O₂ tanks (fuel-cell plant) | External, x 60–90 m | Outboard of cluster, inside casing | — | Program §1.4 — outside the pressure boundary by design |
| Battery room | x 50–80 m | Deck 0, centreline | ≈ 80 MWh bank | Program §1.4 |

### 2.5 The window ↔ room table (the grid law, enforced deck by deck)

Every aperture in the casing or cluster, mapped to the exact room inside. "Dive-rated" apertures are pressure viewports in the cluster shell — they exist in both modes. "Surface-only" apertures are casing glazing: magnificent on the surface, closed and flooded behind when she dives, and **no room's only light depends on them** — every occupied room's dive-rated viewport is in its row.

| Deck | Outside band (x, side, z) | Exact room inside | Mode |
|---|---|---|---|
| 0 | **None** | Tanks / ballast / storage — the outside at this level is saddle-tank fairing and casing with no apertures, so the grid law holds by absence: the outside promises nothing, the inside hides nothing | — |
| 1 | Viewport pair, x = 66 and 84 m, both sides, z ≈ 4.2 | Engineering control room (port pair) / systems monitoring room (starboard pair) — the watch sees the sea state at their own station | Dive-rated |
| 2 | Bridge viewport band, x = 10–20 m, forward, z ≈ 6.4 | **The Bridge** — forward in the between-hulls plane; its band is the ship's eyes surfaced and at periscope depth | Dive-rated |
| 2 | Capsule viewports, x = 40–120 m, both sides, z ≈ 5.6, one per cabin at its frame centre | Crew capsule-cabins 01–20 (Program §4.2) — each viewport is its cabin's own, at the cabin's centre frame | Dive-rated |
| 3 | **Studio band, x = 55–85 m, starboard, z ≈ 8.0–9.6 (double-height)** | **THE NIGHTSTEP STUDIO** — placed: Deck 3, starboard upper hull, x = 55–85 m, sole z = 7.45, its window band cut through the Deck 4 plane inside the hull so the set's back wall is this band. When a viewer outside sees this band lit, they are looking at the studio set itself — the room the show is filmed in, at its true size and heading | Dive-rated |
| 3 | Dining band, x = 55–85 m, port, z ≈ 8.0 | Dining room — mirror position to the studio across the centreline | Dive-rated |
| 3 | Galley band, x = 88–100 m, port, z ≈ 8.0 | Galley — small viewports; the cooks work in the same light the outside shows | Dive-rated |
| 3 | Entertainment band, x = 100–125 m, both sides, z ≈ 8.0 | Entertainment lounge / cinema room | Dive-rated |
| 4 | Suite viewports, x = 35–125 m, both sides, z ≈ 10.2, one per suite at its frame centre | Guest suite-capsules 01–18 (Program §4.2) — as with crew cabins, one viewport per suite, at its centre | Dive-rated |
| 4 | Lobby band, x = 128–140 m, both sides, z ≈ 10.2 | Guest lobby — the aft gathering space its band lights | Dive-rated |
| 5 | **Owner's band, x = 30–130 m, both sides, z ≈ 12.3** | **EBENEZER'S FLOOR** — placed: Deck 5, both upper hulls + the plane between them, x = 30–130 m, sole z = 11.75. Suite forward (x = 30–60), office (x = 60–72), library (x = 72–100, double-height cut, books to the walls), dance floor aft (x = 100–130). The band is continuous because the floor is one floor — his. Every metre of it seen from a harbour is a metre of his rooms, in order | Dive-rated |
| 5 | Terrace glazing, x = 130–146 m, aft, z ≈ 12.3–14 | Owner's terrace — opens to the casing in surface mode (Program §2.1); submerged, the terrace is casing space, evacuated under the §2.5 interlock, and the owner's floor seals at x = 130 | Surface-only |
| 6 | Comms room glazing, x = 58–68 m, forward of the pad, z ≈ 15 | Communications room under the helipad's forward edge | Surface-only |
| 6 | The helipad itself, x = 62–92 m, z = 16.5 | No room — a working deck. It carries **ErsatzReality Studios** lettered across the pad (Import 003 lock; Annex B §B.5 livery). Submerged it folds flush into its well (Program §2.5, step 3) and the outside shows a closed casing line — the grid law for a deck: what the surface shows open, the depth shows shut, and both are the same plate | Surface-only |

---

## 3. THE MOTION EQUATION

*Her surfacing, diving, and trim, as one equation set, from the Program's own numbers. Locked format: the equations exactly, how they read, what every symbol means, and what they are saying, last.*

**The equations:**

> M_b = Δ_sub − Δ_surf = 9,200 t, carried in V_MBT = M_b ÷ ρ_s = 8,976 m³
>
> F_z = g · (ρ_s · V − W − M_b) + F_planes = 0 at the hover
>
> M_trim = g · (m_f · d_f − m_a · d_a) = 0 when she lies level

**How they read:** "Em-bee equals delta-sub minus delta-surf — the ballast she takes aboard is her submerged displacement minus her surfaced displacement, nine thousand two hundred tonnes of sea, carried in a main ballast volume of that mass divided by the sea's density, eight thousand nine hundred seventy-six cubic metres. Eff-zee equals gee times — the sea's density times her submerged volume, minus her own weight, minus the ballast aboard — plus the force of her planes; at the hover, eff-zee is zero. Em-trim equals gee times — the forward trim mass times its distance forward, minus the aft trim mass times its distance aft; when she lies level, em-trim is zero."

**What every symbol means:**
- **M_b** — the mass of seawater in her main ballast tanks, in tonnes.
- **Δ_sub** — her submerged displacement, 23,900 tonnes (RECORD).
- **Δ_surf** — her surfaced displacement, 14,700 tonnes (RECORD).
- **V_MBT** — the main ballast tanks' total volume, 8,976 m³ (§2.4).
- **ρ_s** — the density of seawater, 1.025 tonnes per cubic metre (EARTH-TRACED standard).
- **F_z** — the net vertical force on the ship, in newtons.
- **g** — gravity's acceleration, 9.81 metres per second squared (EARTH-TRACED).
- **V** — her submerged volume — the water she pushes aside when she is fully under.
- **W** — her own weight, everything that is hers: hull, plant, people, stores.
- **F_planes** — the vertical force her stern planes make by pushing water as she moves.
- **M_trim** — the pitching moment trying to tilt her bow up or down.
- **m_f, m_a** — the water mass sitting in her forward and aft trim tanks (§2.4: 120 m³ and 113 m³ — about 239 tonnes of water she can move between them).
- **d_f, d_a** — how far forward and aft of her centre those tanks sit.

**What they are saying:** She does not dive by magic and she does not rise by hope. She dives by taking the sea aboard — exactly the difference between the two displacements the blueprint printed, held in tanks this phase has now numbered to the cubic metre. She hovers when three things balance to zero: the water she displaces, her own weight plus the sea she carries, and the push of her planes — which is why a stopped ship trims on ballast alone and a moving ship can fly level on her planes. And she lies level when the water forward and the water aft pull equally — a balance her trim pumps adjust by moving tonnes between two tanks, which is the whole secret of her poise, written in one line. Every number in the set is either printed on the Chairman's blueprint or derived on this page from numbers that were.

---

## 4. FULL CONTROL-TRACE TABLE — BRIDGE, STUDIO, OWNER'S DECK

*The Chairman's button rule (Program §1.6), completed for the main controls of the three command spaces. Every control traces: control → actuator → function. A control with no row does not get fitted. (The plant control room's reactor table stands in Program §1.6 and is extended in phase 2; the galley, engineering-local, and deck-station panels likewise extend in phase 2 — OPEN, named here so the table's boundary is honest.)*

### 4.1 Bridge / control room

| Control | Actuator it drives | Function it performs | Trace / interlock note |
|---|---|---|---|
| DIVE lever | Vent valves at the top of all 8 MBTs (§2.4) | Vents open → air escapes → tanks flood in sequence (bow first, midships last) → she submerges | Cannot move until the muster interlock (below) reads complete |
| EMERGENCY BLOW switch (guarded) | HP air flasks → blow valves into all MBTs | Air forces ballast out → she rises at maximum rate | Flask pressure gauge sits beside the switch and traces to the flasks themselves; guard prevents casual actuation, never authorised actuation |
| Trim pump controls (FWD/AFT) | Trim pumps + transfer valves between the §2.4 trim tanks | Moves water fore–aft → sets her angle or levels her (the M_trim line of §3, worked by hand) | Tank level gauges read the same water the pumps move |
| Depth-keeping selector (AUTO/MANUAL) | Stern plane + rudder actuators (X-configuration) | AUTO holds ordered depth/heading; MANUAL gives the planes to the helm | Mode is indicated at the helm and logged; the F_z line of §3 is what AUTO is solving, continuously |
| Helm (planes + rudder wheel/yoke) | Hydraulic actuators → stern planes and rudders | Depth, pitch, and heading while moving | In MANUAL only; actuator position indicators trace to the surfaces themselves, not to the wheel |
| Propulsion telegraph (PORT/STBD motor) | Motor controllers → 2× 55 MW propulsion motors → pump-jet rotors | Sets shaft speed per propulsor — thrust, both modes | Either motor alone holds 18 knots submerged (Program §1.2); the telegraph cannot demand more than the switchboard can give — the limit is indicated, not discovered |
| Thruster lever | Retractable bow + stern thruster motors (4) | Sideways push for docking and station-keeping, surfaced | Thrusters retract flush for submerged running; the lever is dead until the thrusters report deployed — position first, power second |
| Mast control panel (per mast) | Hydraulic rams in the sail | Raises/lowers periscope, communications, and snorkel masts; lowers them flush for deep running | A mast not fully down blocks the dive past periscope depth — indicated at the DIVE lever |
| Snorkel / diesel start | Snorkel mast + emergency diesel | At periscope depth or surfaced: charges batteries, runs hotel load with reactors shut down | Interlocked to mast position — the diesel cannot start against a lowered mast |
| Casing hatch panel | Casing hatch actuators + dogs | Opens/closes and dogs the casing hatches (terraces, dive bay, terrace line) | Every hatch reports OPEN / SHUT / DOGGED; the dive sequence (§2.5 of the Program) reads this panel |
| Muster & casing-clear panel | Muster sensors + capsule seal indicators ship-wide | Verifies every soul is inside the pressure cluster and every capsule sealed before a dive | **The dive interlock:** the DIVE lever is mechanically dead until this panel reads complete — the Program's §2.5 step 2 in hardware |
| Capsule release status board | Release circuits of the 38 cabin-capsules (Program §4.3) | Shows every capsule SEALED / RELEASED / AWAY | Release itself is worked from inside each capsule (two-face handles); this board watches, it does not launch — nobody can eject a cabin from the bridge |
| Station pod launch (per station) | Pod release + buoyancy system at that station | Launches one station pod (bridge, plant, galley, deck stations) | Interlocked: a pod cannot launch with its hatch unsealed |
| Anchor windlass control | Windlass motor → anchor chain | Anchoring in harbour depths, surfaced | Chain counter traces to the chain, not the motor turns |
| Helipad panel | Pad lighting, fold mechanism, hangar lift | readies the pad, folds it flush for a dive, strikes the aircraft below | Pad-folded indication feeds the transformation sequence; **ErsatzReality Studios** lettering is on the pad plate this panel folds |
| Light discipline switch (SURFACE / SUBMERGED) | All exterior lighting circuits | SUBMERGED kills every exterior light — zero light signature (RECORD) | One switch, whole ship; its position is part of the dive checklist |
| Security panel | Mast radar + thermal sensors → displays; anti-boarding fittings; non-lethal defense layer (Program §4.6) | Watches the approaches, locks the waterline hatches from inside, works the non-lethal layer | Sensor → panel → response, every step indicated; the panel's first offered move is always *leave* — planes and ballast |
| Fire panel | Zone detectors → boundary cooling + extinguishing per zone | Detects, locates, and fights fire by zone | Zone map on the panel is the ship's own grid (§2) — a fire is reported by its coordinates |
| Comms panel (internal) | Ship's internal circuits → every crewed space | Orders and reports inside the ship | Separate from the external set (below) so an external failure can never silence the ship's own voice |
| External comms + nav lights | Radio/satellite sets; navigation light circuits | Talks to harbours, escorts, and the world; shows her lights surfaced | Escort link is a standing circuit during every test dive (Program §3 — never-alone law) |

### 4.2 The Studio (Deck 3, x = 55–85 m, starboard — §2.5)

| Control | Actuator it drives | Function it performs | Trace / interlock note |
|---|---|---|---|
| Broadcast chain power | Studio power distribution → cameras, sound desk, lighting desk | Brings the whole broadcast chain live in one action | Fed from the main switchboard through a labelled breaker (Program §1.3) — the studio's power traces to the plant like everything aboard |
| Camera position controls (per camera) | Fixed rail/dolly mounts on the set's grid | Moves each camera along its mounted track to its marked positions | Cameras move on mounts, never freehand — the set's geometry is the grid's (§2), so a POV shot can be re-found exactly |
| Set lighting desk | Set luminaires + the studio window-band dimmers | Lights the discussion set; dims the viewport band so the sea is backdrop, not glare | The dimmers work the same band §2.5 maps — the light the harbour sees is this desk's work |
| Sound desk | Microphones → mix → record + broadcast feeds | The show's sound: "all the Ersatz of the day," captured clean | Every channel labelled with the seat it serves |
| Studio-to-bridge circuit | Internal comms (bridge set, §4.1) | The studio talks to the bridge — depth, weather, ship's state — without leaving the set | A show that films on a working ship takes its facts from the bridge, live |
| Set screen control | The set's display screen + feed selector | Shows the ship's own pictures: outside cameras, the grid, the sea | Feed sources are the ship's security/outside cameras (§4.1) — the audience sees what the ship sees |

### 4.3 The Owner's Deck (Deck 5 — Ebenezer's, §2.5)

| Control | Actuator it drives | Function it performs | Trace / interlock note |
|---|---|---|---|
| Owner's master panel (suite) | Suite lighting, climate, and call circuits | The owner's floor answers to its owner: light, air, and a call to any crewed space | Call circuits land on the internal comms panel (§4.1) — the owner's call is a ship's circuit, not a bell in a void |
| Terrace door control | Terrace pressure door at x = 130 m | Opens the floor to its terrace in surface mode | **Dive interlock:** the door cannot open unless the ship is surfaced, and the muster panel (§4.1) reads this door's seal before any dive — the owner's floor seals like every capsule aboard |
| Library lighting scenes | Library luminaires (double-height space) | Reading light by zone among the stacks | Zones follow the library's grid positions (§2.5) |
| Dance floor panel | Floor lighting + the floor's sound feed | The dance floor's light and music | Sound feed traces to the ship's audio distribution; volume limits are set at the panel, not argued with |
| Owner's capsule release (suite) | The owner's suite-capsule release gear (Program §4.3/§4.7 — the suite is the largest cabin-capsule aboard) | Seals and, in the last resort, releases the owner's capsule — worked from inside, handles on two faces, like every capsule | The bridge board (§4.1) watches its state; it cannot be worked from the bridge |

---

## 5. PHASE 1 — PRICES CREATED AND WHAT STAYS OPEN

| Item | Price (REE) | Mark |
|---|---|---|
| PT-0 coupon program (§1.4) | 83,598.75 | CREATED-WITH-TRACE — plate through the Annex B chain; labour at the record's rates |
| Master grid + lines summary + control-trace engineering (§2, §4) | 76,800.00 | CREATED-WITH-TRACE — 2,400 naval-architecture hours × 32.00 REE/h (the record's skilled band point, Annex B §B.5) |
| **Phase 1 created total** | **160,398.75** | Lands on the running account as a dated line when the parent sheet next annexes; the account itself (598,396,820 REE, Annex B §B.6) is not restated here |

**OPEN, each naming what closes it:**
1. **The alloy's measured numbers** — close with the PT-0 coupon report; §1.5 prices any outcome in one minute.
2. **Rescue/command sub scantlings** — close in detailed design phase 2; the §1.5 scaling factor is pre-computed and waiting.
3. **Full faired offsets table** — closes in phase 2 lines fairing; §2.2's station summary carries this phase.
4. **Plant-room, galley, engineering-local, and deck-station control tables** — extend §4 in phase 2, same rule, same format.
5. **Welding consumables** (carried from Annex B) — close with the weld-length schedule, which the §2.3 frame spacing (0.70 m × 200 frames × 4 hulls) now makes computable in phase 2.
6. **Displacement-budget ruling, only if a PT-0 branch fires** — §1.5 lays out the three moves; move (b) touches RECORD displacements and is the Chairman's to rule.

*End of Detailed Design Phase 1 DRAFT. Filed 2026-11-28 under the standing authorization, the corrected No-Guessing Gate, and the Explainable-Tech Rule. Companions: `nitestep-engineering-program-DRAFT-2026-11-28.md`, `nitestep-bill-sheet-DRAFT-2026-11-27.md` (Annex B).*
