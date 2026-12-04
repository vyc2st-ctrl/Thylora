# NITESTEP — DETAILED DESIGN, PHASE 4

**DRAFT — 2026-11-28. Paper engineering only: the rescue/command sub design pass, harbour + mooring operations, the ship's data-network security, and the Phase 3 sweep carried forward. No imagery, nothing built, nothing cut.**

Continues `nitestep-detailed-design-phase3-DRAFT-2026-11-28.md` ("Phase 3"), `nitestep-detailed-design-phase2-DRAFT-2026-11-28.md` ("Phase 2"), `nitestep-detailed-design-phase1-DRAFT-2026-11-28.md` ("Phase 1"), and `nitestep-engineering-program-DRAFT-2026-11-28.md` ("the Program"), priced through `nitestep-bill-sheet-DRAFT-2026-11-27.md` **Annex B** (plate at **43.75 REE/kg**; labour at the record's skilled band point **32.00 REE/h**). Bound by the gates of 2026-11-28: never invent over a record; where the record is silent, CREATE and trace the creation to its origin; every system explainable, every control traceable to its function.

**Marks:** RECORD = stands in the record. EARTH-TRACED = real-world figure/principle, source named. CREATED = engineering's design where the record is silent, derivation shown. CREATED-WITH-TRACE = a price created under the gate, its origin chain printed or cited. OPEN = not yet closable, closer named.

**What Phase 4 does:** Phase 3's §5 carried six items forward. This phase **works three of them**: the rescue/command sub scantlings (C-6 — §1, the item Phase 1 named, Phase 2 did not close, and Phase 3's sweep said so plainly), harbour + mooring operations (C-7 — §2), and the ship's data-network security (C-8 — §3). The rest are carried in §4, each with its closer named. **One thing this phase deliberately does NOT do, again:** the library question bank and allowance list (C-4) are not written here. The gate mechanism stands built (Phase 2 §5); the questions and the names are the Chairman's and Ebenezer's own, and engineering does not invent them.

**Power check:** the subs are separate craft with their own plants (§1.5); the ship-side additions of this phase (rescue seats, harbour umbilical, network fit) draw no underway load beyond panel repeaters already inside the hotel load. The Program's ≈ 18% plant margin is untouched.

---

## 1. RESCUE / COMMAND SUBS — THE DESIGN PASS (closes Phase 3 §5 item C-6)

*What already stands: 2 rescue submarines + 1 command sub (RECORD counts, Blueprint via Program §4.3), the third escape layer, mating to **1,000 m** (Program §4.3, design). Annex B §B.3 priced them as packages: Ti shell 16,960 kg × 43.75 = **742,000** + systems **900,000** = **1,642,000** per rescue boat; command shell 742,000 + systems **1,238,000** = **1,980,000**. What was missing — the item Phase 1 §5 named for Phase 2 and Phase 2 did not in fact close — is the scantling design behind those numbers. This section lands it, reconciles it against the Annex B lines the way Phase 2 §1.5 reconciled the cluster's, and designs the mating system, the crew provision, and the endurance.*

### 1.1 Design basis (every figure traced)

| Item | Figure | Source |
|---|---|---|
| Mating / operating depth | **1,000 m** | RECORD design (Program §4.3) |
| Ambient pressure at 1,000 m | **10.06 MPa** (1,025 kg/m³ × 9.81 × 1,000 m) | EARTH-TRACED physics, arithmetic shown |
| Design pressure P_d | **12.57 MPa** (1.25 × ambient — the Program's own factor discipline) | Phase 1 §1.1 method, applied at this depth |
| Alloy design properties | σ_y = 1,650 MPa · ρ = 4,000 kg/m³ · E = 120 GPa | CREATED (Phases 1–2) — PT-0 proves or corrects all three; §1.2 states what each correction would do to *these* boats |
| Form | Cylinder + hemispherical caps, one class for all three boats | CREATED — the command sub is a rescue boat with a command fit (§1.4); one hull class means one scantling set, one PT path, one set of spares |

### 1.2 Hull + scantlings (CREATED — and the verdict on Phase 1's scaling factor)

| Item | Scantling |
|---|---|
| Pressure hull radius R | **1.6 m** (3.2 m clear diameter — two crew stations forward, rescuees seated aft, a stretcher down the centreline) |
| Cylindrical length | 4.0 m → **overall length 7.2 m** with caps |
| Shell thickness | **0.040 m** (basis below) |
| Ring frames | T-frames of the same alloy at **0.70 m** spacing (the ship's own bay discipline): web 0.25 m deep × 0.040 m, face 0.20 m × 0.050 m; section area (web + face) 0.0200 m², with effective shell 0.0480 m²; **I = 7.35 × 10⁻⁴ m⁴** |
| End caps | Hemispherical, 0.040 m (sphere membrane need = P_d·R ÷ 2σ_allow = 0.009 m; buckling and mating loads govern, as below) |
| Hull volume / displacement | ≈ 49.3 m³ → ≈ **50 t** displacement per boat |

**Checks (same methods as Phase 2 §1.3, so the fleet reads one way):**

| Check | Arithmetic | Reading |
|---|---|---|
| Membrane, cylinder | Need t = P_d·R ÷ σ_allow = 12.57 × 1.6 ÷ 1,100 = **0.018 m**. Built 0.040 m → stress at P_d = 503 MPa | Factor on yield **3.3** ✓ |
| General instability (frame mode, p = 3EI ÷ (R³·L_s)) | 3 × 120 × 10⁹ × 7.35 × 10⁻⁴ ÷ (1.6³ × 0.70) = **92.3 MPa** | Factor on P_d **7.3** ✓ — the surplus is not waste: the frames also carry the mating skirt's point loads (§1.3), the lifting points by which the boat is handled, and docking impact. Stated so the margin has jobs, not just size |
| Frame bay hoop stress | P_d·R·L_s ÷ section = **293 MPa** | Utilisation 0.27 of σ_allow ✓ |

**The verdict on Phase 1 §1.5's pre-computed scaling factor — the reason this item stayed open:** Phase 1 priced a contingency — *if* detailed design showed the sub shells membrane-governed, a PT-0 yield branch would scale their metal by (1,650 ÷ σ_y): +397,500 REE across the three boats at the 1,400 branch, +834,750 at the 1,200 branch. The scantlings now show the opposite regime: **the shells are buckling-governed, not membrane-governed** — the membrane need is 18 mm against 40 mm built, exactly the station pods' case (Phase 1 §1.5), which Phase 1 already exempted on the same evidence. **The yield-scaling factor is therefore RETIRED for the subs, by evidence, and the branch money is not carried.** What governs instead is **E** (the buckling checks lean on it), and that sensitivity is pre-computed in its place: if PT-0 returns E at 100 GPa, p_cr scales by 100/120 → 76.9 MPa, factor 6.1 — **no re-size**; only below ≈ 85 GPa would the frames deepen, priced then through the same chain by the §7.4-style decision page. If σ_y fires a branch, the membrane factor falls (at σ_y = 1,200: factor 2.4 on yield) but nothing re-sizes. One less contingency on the account, closed by a coupon's evidence either way.

**Scantling volume reconciliation (CREATED-WITH-TRACE — the Phase 2 §1.5 discipline, landing the other way):**

| Part | Build-up | Volume (m³) |
|---|---|---|
| Shell (cylinder + caps) | (2π × 1.6 × 4.0 + 4π × 1.6²) = 72.38 m² × 0.040 m | 2.895 |
| Ring frames + end rings | 7 × 0.0200 m² × 9.01 m developed length | 1.261 |
| **Engineered total per boat** | | **4.157 m³ → 16,628 kg** |
| Annex B §B.3 allowance | 16,960 kg | 4.240 m³ |
| **Delta** | **−332 kg × 43.75 REE/kg** | **−14,525.00 per boat → −43,575.00 across the three boats** |

The Annex B figure was set before scantlings existed, at "mating-sub scale"; the engineered figure replaces it, priced, not hidden — and this time it lands *under* the allowance. The delta lands on the running account in Annex C.

### 1.3 The mating system — one interface standard, ship and capsules alike (CREATED)

The Program's sentence is "mating at rescue seats." This design makes one interface serve both cases the third layer exists for — a ship that cannot rise, and a capsule that cannot:

| Element | Design | How it traces |
|---|---|---|
| **The standard interface** | An annular seat, **Ø 1.6 m**, around a **Ø 0.9 m hatch** — the same dimensions on (a) the ship's rescue seats, (b) every cabin-capsule's top hatch flange, (c) the sub's skirt | One seat geometry, one skirt, one set of seals and dogs — a rescue drill rehearsed on any one of them is rehearsed for all. The capsule flange rides inside Annex B §B.3's capsule package (its "hatch + seal set") — stated so it is not priced twice |
| **Ship-side rescue seats (6)** | On the crown of each upper hull at the three trunk stations, **x = 40, 76, 112 m** (Phase 1 §2.3) — the seat hatch drops straight onto the trunk landing, so people move from any hull into the trunk and up. **Grid check, printed:** the seats sit on the hulls' top centreline; Phase 1 §2.5's window table puts Deck 5's band on the sides at z ≈ 12.3 — no aperture is displaced, the grid law holds | Seat = Ti ring + reinforcement pad (area-replacement rule, Phase 2 §1.4), pressure-rated hatch + dogs, seal, equalisation valves |
| **The hatch load, stated** | At 1,000 m the sea presses the Ø 0.9 m hatch with π/4 × 0.9² × 10.06 MPa ≈ **6.4 MN** | The dogs and flange are sized to that number, not to a feeling — this is why the seat is a designed assembly and not a ring welded on |
| **Sub-side skirt** | A transfer skirt beneath the hull (Ø 1.6 m seat face, 0.8 m deep), shell 0.030 m + stiffeners, its own hatch pair (skirt hatch + boat hatch) | Earth's DSRV practice (EARTH-TRACED principle): the skirt is the airlock between two pressure worlds |
| **The mating, walked through** | Approach on thrusters → skirt sets on the seat → seal proven by pressure reading (a seal is a measurement, §3.4 discipline) → skirt water pumped to sea and the skirt space brought to **one atmosphere** — the interiors on both sides are 1 atm worlds, so the transfer is **dry and at one atmosphere**, the skirt and hatches carrying the full 10.06 MPa differential → both hatches open → people move → reverse to leave | Every step is a panel reading on the boat (§1.6); a step that does not read does not happen |

### 1.4 Crew, pilots, and who the boats carry (CREATED provision — the people themselves are the crew phase's)

| | Rescue boat (×2) | Command boat (×1) |
|---|---|---|
| Crew | **2** — pilot + co-pilot/rescue operator, cross-trained so either can fly her or work the skirt | **4** — pilot, co-pilot, mission commander, comms operator |
| Carried | **8 rescuees** seated (2 positions convert to stretchers) | **6 rescuees** seated (the command fit takes the room) |
| Souls per boat | **10** | **10** — one life-support size for the class (§1.5) |
| Role | The working boat: mates, transfers, ferries between a stranded capsule/seat and the surface or the escort | The coordinating boat: holds the ship-link and the acoustic net, directs the rescue boats, carries the commander who talks to the escort — command is a fit (comms + displays + the commander's station), not a different hull |

**Stated honestly, the layer's limit:** three boats × 8–6 seats is a ferry, not an evacuation — a full-ship evacuation is the capsules' job (116 berths, Program §4.2), and it is done before the subs are ever needed. The subs exist for the cases the capsules cannot finish: a capsule stranded below its 600 m launch rating's *ascent* — snagged, fouled, or resting — down to 1,000 m, and a ship held down with her people still in the trunks. For those cases, trips are counted in capsule companies (4 souls) and trunk groups, and the endurance below is sized to work a whole casualty, not one trip.

**Carriage aboard:** all three boats ride in the Deck 0 dive bay (casing, free-flood — Phase 1 §2.5's casing discipline), launched and recovered through the bay doors surfaced or shallow. In a flooded bay a neutrally-trimmed boat displaces the water that would fill its place, so its carriage costs the displacement budget ≈ nothing beyond its trim ballast — printed because the budget's ≈ 330 t of remaining margin (Phase 3 §4, Stage 8) is not silently spent here. The ship-side seats add ≈ 2.7 t against that margin → **≈ 327 t remains**.

### 1.5 Propulsion + endurance — the honest split between swimming and breathing (CREATED)

| Item | Design |
|---|---|
| Propulsion | Battery-electric: 2× ducted thruster pods (main) + 2× vertical/lateral thrusters for the mating hover. **5 kn maximum, 3 kn cruise** — a rescue boat is a careful boat; speed is not her virtue, station-keeping at a seat in a current is |
| Battery | Rescue **600 kWh** · command **800 kWh** (the command fit's extra is endurance for the net, not speed) |
| Swimming endurance | ≈ **9 h at 3 kn cruise** (≈ 27 nm) with the life-support reserve section untouched — she works from the ship or the escort, in their reach, never as a lone ocean boat (the never-alone law applies to her too) |
| Breathing endurance | **72 h for 10 souls**, independent of propulsion: stored O₂ (0.84 kg/soul/day → 25.2 kg for the full case) + CO₂ cartridge scrubbing on the capsule standard (Program §4.3's 72 h), on a reserved battery section the propulsion cannot draw | 
| The split, stated plainly | She can **breathe far longer than she can swim** — 72 h alive on the bottom against ≈ 9 h of swimming. That is the right way round for a rescue boat: her worst case is sitting mated or grounded with people aboard, waiting for the escort's lift, and that case is the one the 72 h is for |

### 1.6 The boats' controls — traced like every panel aboard (the button rule, applied to the subs)

| Control | Actuator it drives | Function it performs | Trace / interlock note |
|---|---|---|---|
| Hover/depth control | Vertical thrusters + boat trim pump | Holds the boat at the seat, motionless, for the mating | Depth reads from the boat's own pressure sensor beside the control |
| Skirt SEAL control | Skirt seal compressor + seal pressure sensor | Seats and proves the skirt seal | **Life-first:** SEALED is a pressure measurement; the equalise control below is dead until it reads |
| Skirt EQUALISE control | Skirt pump + equalisation valves | Drains the skirt space and brings it to 1 atm | Dead until SEALED reads; skirt pressure reads from the skirt, not the valve |
| Hatch release (boat + seat/capsule) | Hatch dogs, both hatches | Opens the transfer path | Dead until skirt pressure = interior pressure on both sides — the 6.4 MN of §1.3 is never argued with by hand |
| Emergency drop-weight | Release gear → drop keel weight | A dead boat rises on dropped weight — the oldest submarine answer there is | Guarded, mechanical backup independent of battery: a boat with no power at all still has this one rising left in her |
| Beacon + acoustic call | Boat beacon + acoustic modem/telephone | Announces the boat and talks to ship, escort, and capsules (Phase 3 §3.2's acoustic path) | Automatic on drop-weight release — a rising boat calls as she rises |

### 1.7 The subs — price (CREATED-WITH-TRACE)

**Systems build-up per boat** (the Annex B systems packages, itemised by this design — the deltas land as dated corrections, the Phase 2 §1.5 / Annex B §B.5 discipline):

| Line | Rescue boat (REE) | Command boat (REE) |
|---|---|---|
| Propulsion package (thruster pods, motors, controllers) | 145,000 | 145,000 |
| Battery bank (600 kWh rescue / in command line below) | 210,000 | — |
| Life support (O₂ store + scrubber, 10 souls × 72 h, §1.5) | 120,000 | 120,000 |
| Mating skirt + transfer gear (§1.3; skirt shell metal rides here, ≈ 680 kg through the chain inside the package) | 165,000 | 165,000 |
| Navigation + comms (INS/DVL class fit, sonar, acoustic modem/telephone, surface set) | 150,000 | — |
| Hydraulics + ballast/trim plant | 95,000 | 95,000 |
| Internal fit (crew stations, 8 rescuee seats / stretcher conversions) | 60,000 | 60,000 |
| Command package (full comms suite + mast, command displays + ship-link, +200 kWh battery, commander's station, 6-seat fit) | — | 310,000 |
| Enlarged battery + nav/comms at command fit | — | 360,000 |
| **Systems total per boat** | **945,000** | **1,255,000** |
| Annex B §B.3 systems line | 900,000 | 1,238,000 |
| **Delta per boat** | **+45,000** | **+17,000** |

| Phase 4 sub lines | Total (REE) |
|---|---|
| Scantling reconciliation delta (§1.2): −14,525.00 × 3 boats | **−43,575.00** |
| Systems reconciliation delta: +45,000 × 2 rescue + 17,000 × 1 command | **+107,000.00** |
| Ship-side rescue seats (§1.3): 6 × 68,000 (Ti ring + reinforcement 210 kg × 43.75 = 9,187.50 · hatch + dogs 41,000 · seal + equalisation set 9,812.50 · fitting labour 250 h × 32.00 = 8,000) | **408,000.00** |
| **SUB PASS TOTAL (lands in §6)** | **471,425.00** |

*The boats' build prices otherwise stand as Annex B §B.3 filed them (1,642,000 / 1,980,000 per boat, moved only by the two deltas above). Their own pressure-proof ladder is a sweep finding (§5, F-1) — the boats are pressure craft and will be proved like pressure craft before anyone rides one.*

---

## 2. HARBOUR + MOORING OPERATIONS — WORKED (Phase 3 §5 item C-7)

*Found by Phase 3's sweep: Stages 8 and 11 assume she is berthed, supplied, and turned around at MuusyMuur between voyages, and nobody had engineered it. This is the design pass; the berth's own build sheet is the closer for its civil detail (§5, F-3).*

| Operation | Design |
|---|---|
| **The berth** | Alongside berth at the MuusyMuur family harbour (RECORD mooring — Phase 3 §4, Stage 8): fendering set to the casing's waterline form (Phase 2 §1.6 offsets), mooring points at the parallel middle body's stations (St 5–13), so her lines land where her form is straight and her saddle tanks are behind the fenders, never on them |
| **Shore power** | Alongside, the reactors shut down and the ship runs on **shore power through a single umbilical** to her switchboard (the Phase 2 §3.1 load-shed panel reads the umbilical as a source like any other) + battery float. A ship that can be dark and quiet in her home port is a ship whose plant rests — and whose harbour neighbours sleep |
| **People on and off** | Gangway to the casing deck at the Deck 6 line; the muster/casing-clear panel (Phase 1 §4.1) works in harbour mode — it counts souls aboard alongside exactly as it does before a dive, so the ship always knows who is hers tonight |
| **Stores + turnaround** | Dock crane → casing hatches → Deck 0 stores by the Phase 2 §3.3 hoists: the Stage 11 load path in reverse for returns (solids store out to the yard's intake stream, Phase 3 §1.4) and forward for loading (food 45.9 t, LiOH and candle stocks, per Phase 3 §1). Turnaround is a checklist worked against the panels, not a scramble: seats' seals sampled, capsule air charges read at the bridge board, flask banks topped by the §3.1 compressors |
| **The boats** | The dive bay opens alongside; the three subs (§1) are lifted or swum out for their own maintenance and proof work (§5, F-1) without dry-docking the ship |
| **What is NOT claimed** | The berth's water depth against her surfaced draft is **OPEN** — her draft is not a RECORD figure and this pass does not invent one (§5, F-3: the berth hydrographic survey closes it, in the berth build sheet) |

**Price (CREATED-WITH-TRACE):** fendering + berth furniture package 520,000 · shore-power cabinet + umbilical + ship-side connection 460,000 · gangway + stores crane pad + berth lighting 300,000 → **1,280,000 REE**. (The berth's civil works — quay, dredging — are the harbour's own build sheet when it is written, not this ship's account; this line is the ship-side and berth-fit equipment the operations above actually use.)

---

## 3. SHIP'S DATA-NETWORK SECURITY — WORKED (Phase 3 §5 item C-8)

*Found by Phase 3's sweep: the panels, servers, shop, and library systems of Phases 1–3 share ship networks nobody had threat-modelled. The design rule is the ship's own subdivision rule, applied to data: **bulkheads, not trust.***

| Layer | Design |
|---|---|
| **Three networks, physically separate** | (1) **Ship-control network** — panels, plant, navigation, vitals logic servers: its own switches and cable runs, connected to *nothing* else aboard. (2) **Ship-services network** — studio, gift shop, library gate: segmented per system, so the shop cannot see the studio's servers and neither can see control. (3) **Guest network** — satellite internet only; no ship system exists on it at all |
| **The one allowed crossing** | Displays that show ship state outside the control network (the studio set screen, Phase 1 §4.2; the galley vitals repeater, Phase 2 §3.3) are fed through **one-way data diodes** — light goes out, nothing comes back. A compromised screen is a dark screen, never a door |
| **Updates** | Software reaches any ship system only as a **signed yard package**, applied alongside, requiring two signatures (Engineer of Record + captain) — the HP discipline of Phase 2 §7 applied to code. Nothing aboard updates itself from the satellite link, ever |
| **The library gate's place** | The gate (§5 of Phase 2) lives on the services network in its own segment; its log writes to the ship's incident log (Phase 2 §3.1 family) — a denied attempt is a log line, and the log is read by a human watch, not merely stored |
| **Logging + watch** | All three networks log to the security control position (the Program's security room); the vitals/alarms path (Phase 2 §3.5) does **not** ride any network a guest or shop system can touch — RED alerts are wired panel-to-panel first, network second |
| **Failure posture** | Every system of Phases 1–3 works with its network cut — panels are local, controls are wired, the ship sails on her own iron. The networks inform; they do not carry the ship |

**Price (CREATED-WITH-TRACE):** segmentation hardware + isolated control-network switches/cabling 385,000 · monitoring + logging station fit (security control) 145,000 · signed-update / yard key package 110,000 → **640,000 REE**.

---

## 4. PHASE 3 §5 — THE REST, CARRIED WITH THEIR CLOSERS

*Worked above: C-6 (§1), C-7 (§2), C-8 (§3). Carried — nothing silently dropped:*

| # | Item (source) | Closer |
|---|---|---|
| C-1 | **PT-1 hydrostatics + buckling verification** (Phase 2 §8.1) | The PT-1 model run on the faired lines + PT-0's measured values; gates Stage 5. Unchanged — Phase 4's sub checks (§1.2) are design-stage readings by the same discipline and join PT-1's verification list |
| C-2 | **PT-0 measured numbers** (Phase 2 §8.2) | HP-6 of the Phase 2 §7.2 ladder; the §7.4 decision page prices any outcome in one minute. §1.2 of this phase adds the subs' reading of the same report: E is their governing number, σ_y is not |
| C-3 | **Vitals node room list, final** (Phase 2 §8.3) — the 44-node count stands | Fit-out room sheets placing every sealed/soundproof room on the grid — closes in **Stage 6** |
| C-4 | **Library question bank + allowance list** (Phase 2 §8.4) | **The Chairman's / Ebenezer's own — carried open for him, deliberately not engineered.** The gate (Phase 2 §5) is built to receive them; engineering will not write his questions or his names |
| C-5 | **Crew-phase branding lines** — off-ship ErsatzReality gear issue (Phase 2 §8.5) | The crew phase, on the Chairman's standing order ("not the crew yet — the ship") |
| C-9 | **HVAC comfort zoning detail** (Phase 3 §5) | Fit-out room sheets, Stage 6 — the plant capacity stands proven (Phase 3 §1.5) |
| C-10 | **Annex B's standing UNKNOWNs** — yard construction materials, serial tag stock, test-operation consumables, voyage provisions (price) | Unchanged closers, at their stages (1, 2, 5/7/9/10, 11). One correction of the list itself, printed in Annex C: welding consumables, carried as UNKNOWN in Annex B, were **closed by Phase 2 §2** and are struck from the open list there |

---

## 5. THE ROW-7 SWEEP OF THIS PHASE — FINDINGS THAT OPEN PHASE 5

*The completeness standard (Phase 2 §6.2 row 7): a checker who did not write the sheet walks it asking only "what is missing that nobody listed?" This phase's findings:*

| # | Finding | Closer |
|---|---|---|
| F-1 | **The subs have no proof ladder.** The ship has PT-0→PT-5; the three boats are pressure craft that will carry people to 1,000 m and have no test program of their own | A sub proof ladder (Phase 5): unmanned proof to the 1,250 m design-pressure depth, crewed ladder, and a mated-transfer rehearsal at a seat — sequenced with the ship's PT-4/PT-5 so the escort and the boats prove together |
| F-2 | **The standard interface (§1.3) is untested as an interface.** Three fleets of hardware (seats, capsule flanges, skirts) share one geometry that no test has yet pressed | An interface proof program on the PT-0 pattern (Phase 5): one seat + one flange + one skirt, pressure-cycled as coupons are — interfaces get coupons too |
| F-3 | **Her surfaced draft is not on record**, and the MuusyMuur berth's depth is unsurveyed — §2's one OPEN | The berth hydrographic survey + the draft figure from PT-1's hydrostatics (C-1), both landing in the berth build sheet |
| F-4 | **The boats' crews** — pilots for three submarines are a selection + training pipeline nobody has scoped | The crew phase (with C-5), on the Chairman's standing order — scoped there, not improvised here |
| F-5 | **A stranded capsule *above* 1,000 m but beyond the escort's reach** — §1.4's honest limit has a geography as well as a depth | Phase 5 operations pass: escort doctrine + the comms-buoy relay chain (Phase 3 §3.2) worked as a search-and-reach plan, with the limit restated, not papered over |

---

## 6. PHASE 4 — PRICES CREATED AND THE RUNNING ACCOUNT

| Item | Price (REE) | Mark |
|---|---|---|
| Rescue/command sub pass (§1.7: scantling delta −43,575.00 · systems delta +107,000.00 · rescue seats 408,000.00) | 471,425.00 | CREATED-WITH-TRACE — §1.2's reconciliation and §1.7's build-ups |
| Harbour + mooring operations fit (§2) | 1,280,000.00 | CREATED-WITH-TRACE — berth packages as itemised |
| Data-network security fit (§3) | 640,000.00 | CREATED-WITH-TRACE — packages as itemised |
| Phase-4 engineering (§1–§5: sub design, harbour + security passes, sweep) | 76,800.00 | CREATED-WITH-TRACE — 2,400 naval-architecture hours × 32.00 REE/h |
| **Phase 4 created total** | **2,468,225.00** | Lands on the running account in **Annex C** of the bill sheet, appended with this phase |

**The account, for reading (the sheet's own consolidation is Annex C):** Annex B running total 598,396,820 + Phase 1 created 160,398.75 + Phase 2 created 57,831,780 + Phase 3 created 22,539,800 + Phase 4 created 2,468,225 → **681,397,023.75 REE** of traced build account, before any PT-0 branch moves it. Under the No-Budget Rule this is a sum of traced lines, not a ceiling — printed so the Chairman sees the whole ship's account in one place, every system, every price, every trace.

*End of Detailed Design Phase 4 DRAFT. Filed 2026-11-28 under the standing authorization, the corrected No-Guessing Gate, and the Explainable-Tech Rule. Companions: `nitestep-detailed-design-phase3-DRAFT-2026-11-28.md`, `nitestep-detailed-design-phase2-DRAFT-2026-11-28.md`, `nitestep-detailed-design-phase1-DRAFT-2026-11-28.md`, `nitestep-engineering-program-DRAFT-2026-11-28.md`, `nitestep-bill-sheet-DRAFT-2026-11-27.md` (Annexes B + C), `nitestep-yard-plan-DRAFT-2026-11-27.md`.*
