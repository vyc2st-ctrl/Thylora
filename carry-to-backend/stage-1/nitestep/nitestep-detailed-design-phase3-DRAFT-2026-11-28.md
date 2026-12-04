# NITESTEP — DETAILED DESIGN, PHASE 3

**DRAFT — 2026-11-28. Paper engineering only: life support, fire + flooding, navigation + communications, the yard sequence updated, and the Phase 2 sweep carried forward. No imagery, nothing built, nothing cut.**

Continues `nitestep-detailed-design-phase2-DRAFT-2026-11-28.md` ("Phase 2"), `nitestep-detailed-design-phase1-DRAFT-2026-11-28.md` ("Phase 1"), and `nitestep-engineering-program-DRAFT-2026-11-28.md` ("the Program"), priced through `nitestep-bill-sheet-DRAFT-2026-11-27.md` **Annex B** (plate at **43.75 REE/kg**; labour at the record's skilled band point **32.00 REE/h**). Bound by the gates of 2026-11-28: never invent over a record; where the record is silent, CREATE and trace the creation to its origin; every system explainable, every control traceable to its function.

**Marks:** RECORD = stands in the record. EARTH-TRACED = real-world figure/principle, source named. CREATED = engineering's design where the record is silent, derivation shown. CREATED-WITH-TRACE = a price created under the gate, its origin chain printed or cited. OPEN = not yet closable, closer named.

**What Phase 3 does:** the Program sized life support in one table (§4.4) and named fire, flooding, navigation, and communications only in passing. Phase 2's §6.2 row-7 sweep — the second checker's walk, *"what is missing that nobody listed?"* — found exactly those four as the ship's unengineered systems. This phase engineers them (§1–§3), folds Phase 2's weld schedule and scantlings into the 12-stage yard plan stage by stage (§4), and works or carries every Phase 2 §8 open item and sweep finding (§5). **One thing this phase deliberately does NOT do:** Ebenezer's library question bank and allowance list are not written here. The gate mechanism stands built (Phase 2 §5); the questions and the names are the Chairman's and Ebenezer's own, and engineering does not invent them. They are carried as an open item for him (§5, item C-4).

**Power check, stated once for the whole phase:** the Program's plant makes ≈ 140 MW electric against ≈ 119 MW full-power demand (110 thrust + 9 hotel). Everything in §1–§3 together draws ≈ **0.48 MW** — itemised per section — and rides **inside the 9 MW hotel load**, which was a design allowance until this phase broke it open. The margin of §1.3 of the Program (≈ 18%) is untouched by this phase.

---

## 1. LIFE-SUPPORT SYSTEMS — MONTHS SUBMERGED, EXPLAINED

*Design case: **116 souls** (RECORD maximum complement — Program §4.1: every system is sized at the maximum, never the standard). Design endurance: **180 days** (RECORD) — the limit is food (Program §1.5), and nothing in this section shortens it.*

### 1.1 The human figures (EARTH-TRACED — NASA's design values)

The per-person rates are not created; they are the values Earth's life-support engineers design to, from NASA's *Life Support Baseline Values and Assumptions Document* (NASA/TP-2015-218570, the standard reference):

| Quantity | Per person per day | At 116 souls per day |
|---|---|---|
| Oxygen consumed | **0.84 kg** | **97.4 kg** |
| Carbon dioxide produced | **1.00 kg** | **116.0 kg** |
| Metabolic water (breath + perspiration) | ≈ 1.8 kg | ≈ 209 kg (recovered as humidity condensate — §1.3) |
| Drinking + food-preparation water | ≈ 3.9 kg | ≈ 452 kg |
| Total water handled (incl. hygiene + laundry) | ≈ 23.4 kg | ≈ 2,714 kg (the loop of §1.3) |

The Program §4.4 already used the 0.84 / 1.0 kg figures; this phase confirms them against the named source and builds the plant on them. No number moves.

### 1.2 Air revitalisation — oxygen made aboard, CO₂ taken out

**Oxygen generation (CREATED plant on the Program's sizing).** The Program sized electrolysers at **120 kg/day** against a 97.4 kg/day demand. The plant that delivers it:

| Element | Design | How it traces |
|---|---|---|
| Electrolyser trains | **3 trains × 60 kg O₂/day** — any two carry the full 120 kg/day design rate; the third is the spare (N+1, the house redundancy law) | Each train splits distilled water with plant electricity: water in → oxygen to the air system, hydrogen out (below). Earth's ISS Oxygen Generation Assembly works on exactly this principle (EARTH-TRACED) |
| Power | Electrolysis costs ≈ 50 kWh per kg of hydrogen (EARTH-TRACED commercial electrolyser figure); each kg of O₂ co-produces 0.125 kg of H₂ → ≈ 6.25 kWh per kg O₂, carried at **6.5 kWh/kg** with losses → 120 kg/day ≈ 780 kWh/day ≈ **33 kW average** | Printed so the air's price in power is a number, not a shrug |
| Water feed | Stoichiometry: 36 kg of water → 32 kg O₂ + 4 kg H₂, so 1.125 kg of water per kg of O₂ → **135 kg/day** of distilled water (§1.3 supplies it) | The air plant drinks from the water plant; both are sized together, on this page |
| Hydrogen byproduct | **15 kg/day** of H₂, routed to the fuel-cell plant's external H₂ store (Program §1.4) | The air plant feeds the backup plant. Nothing is vented that the ship can use; the H₂ line is monitored (§1.5) because hydrogen is also the battery room's hazard gas |
| Stored O₂ reserve | **700 kg** in external HP flasks (≈ 7 days at full demand) + **chlorate oxygen candles** for a further 3 days | Earth's submarines carry exactly this layered answer — generated, stored, and candle oxygen (EARTH-TRACED practice). The reserve covers a dead plant, not a dead ship: with both reactors down, the battery case (Program §1.4) sheds load but never air |
| Distribution | O₂ is bled into the ventilation circulation (§1.5), never piped pure to cabins | Oxygen fraction is held at Earth's sea-level fraction by the monitoring loop (§1.5) — enrichment is a fire hazard, and §2 is written assuming it never happens |

**CO₂ removal (CREATED plant on the Program's sizing).** The Program sized the scrubber plant at **140 kg/day** against 116 kg/day produced:

| Element | Design | How it traces |
|---|---|---|
| Regenerative scrubber plant | **Two alternating sorbent beds** (solid-amine / molecular-sieve class, EARTH-TRACED ISS CDRA principle): one bed adsorbs CO₂ from the cabin air while the other is heated and emptied, then they swap — removal never stops | Sized 140 kg/day = the Program's figure, ≈ 20% over production, so a bed change or a fouled bed is a maintenance event, not an atmosphere event |
| CO₂ discharge | The emptied bed's CO₂ is compressed and discharged overboard. **Stated honestly:** at 4,000 m the sea pushes back at 40.2 MPa, so deep discharge is a compression job — the discharge compressor is sized for full-depth discharge and its draw (≈ 25 kW average, inside the plant figure below) is printed, not hidden. At shallow depth the same job costs almost nothing | A system that only works shallow would be a lie at depth; this one is priced for the deep case |
| Backup scrubbing | **Lithium-hydroxide canisters, 7 days:** LiOH absorbs ≈ 0.74 kg CO₂ per kg (EARTH-TRACED: ≈ 1.35 kg of sorbent per kg of CO₂) → 7 × 116 kg × 1.35 ≈ **1,096 kg of canisters** stocked | The same backup Earth's spacecraft and submarines carry. If the regenerative plant dies, the ship has a week of air to fix it or rise |
| Trace contaminants | Activated-charcoal beds + a catalytic oxidiser (CO and hydrocarbons → CO₂ + water, which the scrubber and condensate loop then handle) | EARTH-TRACED ISS/submarine practice; the oxidiser's output feeds the systems already on this page — no orphan stream |

**Plant power, totalled:** electrolysers ≈ 33 kW + scrubber plant (fans, regeneration heat, discharge compressor) ≈ 55 kW → **air revitalisation ≈ 88 kW average**, inside the hotel load (§0 check).

### 1.3 Water — the budget per soul, and the loop that carries it

**The budget (CREATED design on EARTH-TRACED use rates).** NASA's full-service figure is ≈ 23.4 kg/person/day including hygiene and laundry; a luxury ship that showers its guests properly is designed above the space-station line, and the excess is affordable *because the loop recovers it* — the honest trade, printed:

| Use | Litres per soul per day | Where it goes |
|---|---|---|
| Drinking + food preparation | 4.0 | Consumed; returns as metabolic water (§1.1) |
| Personal hygiene (basin + shower) | 14.0 | Greywater → recycling |
| Laundry (share) | 8.0 | Greywater → recycling |
| Galley + dish (share) | 6.0 | Greywater → recycling |
| Flushing (vacuum heads) | 3.0 | Blackwater → treatment (§1.4) |
| Cleaning + misc. | 5.0 | Greywater → recycling |
| **Gross total** | **40.0** | **116 souls → 4,640 L/day through the loop** |

*The infinity pool is not in this budget and never was: it is a casing space (Phase 1 §2.5 discipline) filled with seawater on the surface and flooded with the casing on a dive. No freshwater soul pays for it.*

**The loop (CREATED plant delivering the Program's ≥ 98% recovery):**

| Element | Design |
|---|---|
| Recycling plant | Greywater + blackwater effluent + humidity condensate (≈ 209 kg/day of breath and perspiration, §1.1) → filtration, membrane, and UV disinfection → potable store. Throughput sized **5,200 L/day** (the 4,640 L/day gross + margin). Recovery **≥ 98%** (Program §4.4 — the blueprint's "100%" already corrected there, not repeated here) |
| Makeup — desalination | Losses at 2% ≈ 93 L/day + electrolyser feed 135 L/day + surface-mode extras → **2× vapour-compression distillers, 500 L/day each** (either alone ≈ 4× the submerged makeup need). They run on plant waste heat with ≈ 20 kW of electrical assist; seawater in, distilled water out, brine overboard — every part traceable |
| Storage | Potable tanks **30 m³** (≈ 6 days at gross use, ≈ 4 months at submerged makeup rate) — the tank is the buffer that makes a plant casualty a repair, not a ration |
| Quality | Product water is tested at the plant panel (the Phase 2 §3.3 water-plant row already reads output and quality there); a failed quality reading diverts product to reprocessing automatically — the panel shows the diversion, the crew does not discover it at a tap |

**Water plant power:** recycling ≈ 45 kW + distiller assist ≈ 20 kW + pumps/UV ≈ 30 kW → **≈ 95 kW average**, inside the hotel load.

### 1.4 Waste handling — every stream has a destination

| Stream | Rate at 116 souls | Handling (CREATED, EARTH-TRACED principles) |
|---|---|---|
| Blackwater | ≈ 350 L/day (vacuum heads at 3 L/soul + flush) | Vacuum collection → treatment plant (membrane bioreactor + disinfection) → treated effluent joins the recycling loop's feed; sludge to the solids stream. Holding **20 m³** for no-discharge periods |
| Greywater | ≈ 4,100 L/day | To the recycling plant (§1.3) — greywater is not waste on this ship, it is tomorrow's shower |
| Food waste | ≈ 0.5 kg/soul/day ≈ 58 kg/day | Macerated, dehydrated, compacted, and **stored aboard**. Stated honestly against Earth's rule (MARPOL Annex V permits ground food waste discharge only at distance from land, and only surfaced traffic thinks in those terms): submerged, nothing leaves this ship; the store is sized for the full 180 days |
| Solid trash | ≈ 1.2 kg/soul/day incl. packaging (CREATED on NASA's ≈ 0.2 kg metabolic solids + packaging) → **≈ 25 t over 180 days** | Compactors + a dedicated Deck 0 store; metal and glass separated for the yard's intake stream on return. Nothing is jettisoned submerged — a design rule, stated as one |
| Medical waste | Small, sealed | Autoclaved in the medical bay, sealed, stored with the solids stream |
| CO₂ (from §1.2) | 116 kg/day | Overboard by the discharge compressor — the one stream the sea takes, because the sea already holds it |

**Waste plant power:** ≈ **30 kW average**. The 45.9 t food store (Program §4.4) and this section's ≈ 25 t of solids store together are the 180-day limit of Program §1.5, now with both halves engineered.

### 1.5 Atmosphere monitoring + ventilation — the ship knows its own air

| Element | Design |
|---|---|
| Continuous analysers | Per cluster hull: O₂ fraction, CO₂ fraction, CO, H₂, refrigerant, pressure, temperature, humidity — duplicated sensors, disagreement reads as a fault (the §3.5 vitals discipline applied to air: two paths, agreement is what is trusted) |
| Where it reads | Engineering/DC panel (Phase 2 §3.1) with a bridge repeater; an out-of-bounds reading raises the same alert ladder as any ship casualty — air is not a quiet failure on this ship |
| Ventilation | Circulation fans per hull move the full cluster air volume through the scrubber/charcoal path continuously; zone dampers are the Phase 2 §3.1 isolation rows — in a fire (§2) the same dampers seal the zone, and §1.2's plant keeps the sealed ship breathing around it |
| Setpoints | O₂ held at Earth's sea-level fraction; CO₂ held below 0.5% (EARTH-TRACED occupational ceiling, NIOSH 8-hour limit — the ship's air is held to a workplace standard, not a survival standard) |
| Power | Fans + analysers ≈ **210 kW** — the honest big load of life support, printed as such: moving air for 116 people through four hulls costs more than making the oxygen does |

**Life-support power, totalled:** air 88 + water 95 + waste 30 + ventilation/monitoring 210 ≈ **423 kW ≈ 0.43 MW**, inside the 9 MW hotel load with the hotel's other services. **Emergency check (Program §1.4 battery case, ≈ 3.4 MW emergency load):** the essential life-support subset — one electrolyser train, the scrubber plant, reduced ventilation, essential water — draws ≈ 0.2 MW and is on the **never-shed** side of Phase 2 §3.1's load-shed order. Air is the last load alive on this ship, by wiring, not by intention.

**Installed mass (design estimate):** ≈ 55 t — absorbed in §4's displacement note.

### 1.6 Life support — price (CREATED-WITH-TRACE)

| Line | Build-up | Total (REE) |
|---|---|---|
| Electrolyser trains | 3 × 850,000 (stack, separators, dryers, controls — plant works package) | 2,550,000 |
| O₂ storage + candle stock | External flask section + 3-day candle stock | 620,000 |
| CO₂ scrubber plant | Two-bed regenerative plant + full-depth discharge compressor + buffer | 1,450,000 |
| LiOH backup stock | ≈ 1,096 kg canisters (7 days, §1.2) | 85,000 |
| Trace-contaminant package | Charcoal beds + catalytic oxidiser | 380,000 |
| Atmosphere monitoring | 4 hulls × analyser sets + distributed sensor fit | 540,000 |
| Ventilation fit | Circulation fans + ducting (the dampers' actuators already stand in Phase 2 §3.1's panel — controls there, iron here, no double count) | 1,180,000 |
| Distillers | 2 × 420,000 vapour-compression units | 840,000 |
| Recycling plant | Filtration + membrane + UV, 5,200 L/day | 1,650,000 |
| Tanks, pumps, plumbing package | Potable 30 m³ + holding 20 m³ + distribution | 780,000 |
| Waste plant | Vacuum collection + treatment + compactors + stores fit | 900,000 |
| **LIFE-SUPPORT TOTAL** | | **10,975,000** |

---

## 2. FIRE + FLOODING — PROTECTION BY ZONE, TRACED TO FUNCTIONS

*What already stands: subdivision bulkheads at x = 40, 76, 112 m in each hull (Phase 2 §1.4) divide the cluster into **16 pressure compartments** (4 hulls × 4); the DC panel works isolation, bilge, and boundary cooling (Phase 2 §3.1); the bridge fire panel reports by grid coordinates (Phase 1 §4.1); the galley hood interlock stands (Phase 2 §3.3). What was missing — and what this section builds — is the detection network, the suppression hardware by zone, the flood-pumping sizing, and the breathing gear. The fire zones are the 16 compartments: a fire is fought inside one compartment's boundaries or it is not fought honestly.*

### 2.1 Detection (every detector traces to the panel that answers it)

| Layer | Design | Trace |
|---|---|---|
| Addressable detection | Smoke + heat + flame detectors in every compartment, every capsule docking bay, and the casing's manned-adjacent spaces; each detector carries its grid address (Phase 1 §2) | Detector → bridge fire panel + DC panel, by coordinates — the panel names the compartment, never just "a fire somewhere" |
| Air-sampling detection | Machinery and plant spaces draw air samples to analysers (the §1.5 sensor discipline, fire-tuned) | Catches a smoulder before it is a flame — the earliest honest warning a sealed ship can have |
| Battery-room H₂ watch | The §1.5 H₂ analysers double as the battery room's fire precursor | Rising H₂ = purge ventilation + watch alert, before any ignition source matters |
| Manual call points | At every trunk hatch and watch station | A human's hand is a detector too; the call point's row is in the panel like every other control |

### 2.2 Suppression — by zone type, because one agent does not fit a ship

| Zone type | System | Why this agent, stated plainly |
|---|---|---|
| Accommodation + capsules' docking decks | **High-pressure water mist** | Fine mist cools and smothers with little water — a compartment can be misted without flooding it or drowning its electrics; safe around people while they escape through the trunks |
| Machinery + plant spaces | **AFFF foam + fixed water spray**, boundary cooling per Phase 2 §3.1 | Fuel and oil fires need a foam blanket; Earth's naval machinery spaces are protected this way (EARTH-TRACED practice) |
| Switchboard + electrical spaces | **Clean-agent (inert-gas) flooding** | Water and foam kill electronics and endanger the people working them; inert gas drops the oxygen fraction below burning while staying breathable long enough to evacuate |
| Galley | Hood wet-chemical system (Phase 2 §3.3 interlock stands) + mist backup | The hood fights the fire at the range; the fuel proves shut before discharge |
| Reactor compartments | Fixed water spray + the compartment's own isolation | The plant's answer is cooling + containment; the SCRAM row (Phase 2 §3.1) is worked first — a shut-down plant is a cooling problem, not a burning one |
| Battery room | Water deluge + purge ventilation | The H₂ watch (§2.1) is the real protection; the deluge is the backstop |

**Boundaries:** the Phase 2 §1.4 bulkheads are fire boundaries as well as flood boundaries — fire-rated trunk doors, and the §1.5/Phase 2 §3.1 dampers seal a burning zone's air so the ship neither feeds it nor breathes its smoke. **Breathing:** EEBD (emergency escape breathing devices) at every berth and watch station — **160 sets** (116 berths + stations + spares) — plus the DC lockers' sets of Phase 2 §3.1. A person escaping a smoky compartment breathes from their own set, not from luck.

### 2.3 Flooding — the pumps are sized against a stated case, not a hope

**The design case (CREATED, arithmetic shown):** a 100 mm-equivalent breach at 10 m of head admits Q = C_d · A · √(2gh) ≈ 0.62 × 0.00785 m² × 14.0 m/s ≈ **0.068 m³/s ≈ 245 m³/h**. Against it:

| Element | Design |
|---|---|
| Bilge/main drainage pumps | **Per hull: 2 × 250 m³/h** — either pump alone out-pumps the design breach in its own hull; both together give ≈ 2× the case |
| Flood sensing | Level sensors per compartment read at the DC panel (Phase 2 §3.1) — the panel shows water rising by compartment and rate, so the fight is aimed |
| The honest limit, printed | A breach far beyond the design case is **not** a pumping problem and this design does not pretend otherwise: it is fought by isolation (the hull seals, Phase 2 §3.1), by the cluster's independence (Program §4.3 — one hull floods, the ship still rises), by the Emergency Buoyancy System (Phase 2 §4), and at the last by the capsules. Pumps fight leaks and small breaches; subdivision fights big ones. Each layer is sized for its own job |

### 2.4 Fire + flooding — price (CREATED-WITH-TRACE)

| Line | Build-up | Total (REE) |
|---|---|---|
| Detection network | Addressable fit, 16 compartments + bays + casing points, air-sampling in plant spaces | 460,000 |
| Water-mist plant | Pumps, accumulators, zone valves, nozzle fit | 890,000 |
| Foam plant | AFFF tanks, proportioners, machinery-space spray fit | 540,000 |
| Clean-agent systems | Switchboard + electrical spaces, inert-gas banks + flooding fit | 610,000 |
| Bilge/drainage package | 8 × 250 m³/h pumps × 95,000 = 760,000 + level sensing 180,000 | 940,000 |
| EEBDs | 160 sets × 1,850 | 296,000 |
| Boundary upgrades | Fire-rated trunk doors + damper rating beyond the structural lines of Phase 2 §1.4 | 720,000 |
| **FIRE + FLOODING TOTAL** | | **4,456,000** |

*Standby power ≈ 15 kW (detection + panels); pump and plant loads draw on the DC bus when worked and sit on the never-shed side of the load-shed order. Installed mass ≈ 30 t (§4 note).*

---

## 3. NAVIGATION + COMMUNICATIONS — AT THE SURFACE AND AT DEPTH, HONESTLY

*The honest frame first, because this is the section where invention would be easiest: **the sea is opaque to ordinary radio.** Seawater's conductivity kills high-frequency radio within centimetres (EARTH-TRACED physics). Everything below is built from what actually crosses that boundary on Earth — and the things that do not cross it are named as not crossing it.*

### 3.1 Navigation

| Regime | Suite | How it traces |
|---|---|---|
| Surfaced | Radar (X + S band), GNSS, AIS, ECDIS electronic charts, gyro compass, echo sounder, speed log | The ordinary full surface suite — she navigates as a ship among ships, and her position is exact |
| At periscope depth | Optronic masts (Program §1.6 mast row): visual + thermal + GNSS + radar-warning on the masthead | A mast fix resets the submerged error (below) — this is why the dive plan schedules mast exposure, and the schedule is a navigation act, not a communications luxury |
| Submerged — the dead-reckoning core | **2× ring-laser inertial navigators** (EARTH-TRACED class: navigation-grade INS drift ≈ 0.01°/h) + **Doppler velocity log** (bottom-track where the bottom is in range; water-track beyond it) + precision pressure depth | INS knows her motion; DVL measures her speed over ground or water; pressure gives her depth exactly. Between them she knows where she is — with an error that **grows with time**, stated next |
| Submerged — position discipline | Charted bathymetry + terrain/gravity matching as a cross-check where charts carry it; escort rendezvous fixes on test dives (Program §3 never-alone law) | **Stated honestly:** there is no GPS at depth, on Earth or here. The design manages drift — INS quality, DVL truth, mast fixes when the plan allows — instead of pretending the problem away. Her submerged position is an estimate with a known quality, and the quality figure is displayed at the helm beside the position |
| Submerged — not hitting things | Forward obstacle-avoidance sonar + depth-keeping on the Phase 1 §4.1 controls | Sonar is her eyes at depth: it traces to the helm displays, and its picture is a panel fact like every other reading aboard |

### 3.2 Communications — what crosses the water, and what does not

| Path | What it does | The honest limit |
|---|---|---|
| **Surfaced / mast up** | Satellite broadband (ship-to-shore, the house's traffic), VHF/UHF radio, the studio's broadcast uplink (the chain itself stands in Annex B §B.5; the satellite path is priced here) | Full two-way, full rate — while a mast or the ship is up. This is the only full-rate state, and the dive plan is written knowing it |
| **VLF receive** (3–30 kHz) | Shore VLF broadcasts penetrate **≈ 20–30 m** of seawater (EARTH-TRACED) — she receives at shallow depth directly, and deeper via a **buoyant cable antenna** streamed astern that floats in the VLF layer while she stays down | **Receive only, low rate** (≈ 450 words/min class). Shore transmitters are shore-sized; no ship carries one. She listens deep; she does not answer deep — on this path |
| **ELF receive** (76–82 Hz class) | ELF penetrates **hundreds of metres** (EARTH-TRACED: the US 76 Hz and Russian ZEVS 82 Hz systems) — a short coded signal reaches her at working depth | **Receive only, and barely a message:** ELF carries a bell-ringer — a few coded characters meaning *"come shallow and listen."* The transmitters are continent-scale ground installations; she carries a receiver, and the receiver is all any vessel can carry |
| **Comms buoy — the two-way answer from depth** | A recoverable buoy on a long cable, released from depth: the buoy rises to just below the surface and works the satellite/radio link while she stays down; she reels it back when done | This is Earth's real answer and it is hers: two-way communication from depth exists, and it is a buoy on a wire — with a wire's limits (speed and manoeuvre restricted while streamed), stated, not hidden |
| **Acoustic link** | Acoustic modems / underwater telephone to the escort, the rescue subs, and released capsules (Phase 2 §3.4 beacons' companion) | Km-scale range, low rate (EARTH-TRACED: acoustic modems reach from hundreds of metres to tens of km as rate falls). Voice-quality near, data-quality far — enough for coordination and rescue, never for conversation |
| **Emergency** | **6× expendable beacon buoys:** released, they surface themselves and transmit distress + position by satellite, needing nothing from the ship after release | Plus the capsules' own beacons (Annex B §B.3). A silenced ship can still call — by letting go of a buoy, not by shouting through water |
| **Internal** | Stands built: Phase 1 §4.1 + Phase 2 §3 — separate from every external path, so no external failure silences the ship's own voice | — |

**Power:** nav + comms ≈ **45 kW** with masts up, ≈ 20 kW deep (receivers and INS are sippers; transmitters are the load, and they mostly work shallow). Inside the hotel load (§0 check).

### 3.3 Nav + comms — price (CREATED-WITH-TRACE)

| Line | Build-up | Total (REE) |
|---|---|---|
| Navigation suite | 2× INS, DVL, obstacle-avoidance sonar, mast sensor fits, ECDIS, radar, surface suite | 3,850,000 |
| Surface comms | Satellite terminals + radio fit (the path for Annex B §B.5's broadcast chain) | 1,240,000 |
| Submerged comms | VLF + ELF receivers, buoyant cable antenna, 2× recoverable comms buoys, 4× acoustic modem sets | 1,680,000 |
| Emergency beacon buoys | 6 × 45,000 | 270,000 |
| **NAV + COMMS TOTAL** | | **7,040,000** |

*Installed mass ≈ 12 t (§4 note).*

---

## 4. YARD BUILD SEQUENCE — UPDATED (THE 12 STAGES, WITH PHASES 1–3 FOLDED IN)

*The yard plan of 2026-11-27 (`nitestep-yard-plan-DRAFT-2026-11-27.md`) stands as the stage order; this section is its engineering update — the same 12 stages, now carrying the numbers the detailed design has produced. The plan's disciplines ride unchanged: a stage closes only on read-back evidence with a second checker's signature; a failed test reopens work under a new batch (serial law); she never trials alone. Where the 2026-11-27 plan marked a thing UNKNOWN or OWED that engineering has since closed, the closure is printed in its stage.*

| Stage | What happens — updated | The numbers it now carries |
|---|---|---|
| **0 — Blueprint lock + yard packet** | The packet is no longer a read-back alone: it is the Program + Phases 1–3 — grid to numbers, offsets faired, every system engineered and priced. The motion equation the plan marked OWED **stands written** (Phase 1 §3). | Grid: 21 stations, 200 frames at 0.70 m (Phase 1 §2). Seven gate files opened as the plan requires |
| **1 — The yard stands up** | Yard, ways, pressure-test facility, intake dock, provenance office — **and the PT-0 laboratory**, which stands up in this stage (Phase 2 §7: signatories are named when the laboratory stands up). Yard construction materials stand UNKNOWN in Annex B — **closer: this stage's own build sheets**, unchanged | PT-0 plate order placed at stage end: **1,025 kg** of plate (Phase 2 §7.1) |
| **2 — Materials + provenance intake** | The titanium chain (Annex B §B.1) becomes the yard's working intake: ore → sponge → plate, every leg sheeted. Weld consumables join intake as a priced stream, no longer UNKNOWN | Filler wire **60,552 kg** at 80.00 REE/kg; argon **16,337 m³** (Phase 2 §2.2). Serial tag stock stands UNKNOWN — **closer: this stage's intake sheets** |
| **3 — Keel + pressure hull** | The cluster is built to Phase 2 §1's scantlings: shell **0.150 m**, ring frames (web 0.42 × 0.055 m, face 0.28 × 0.075 m) at every 0.70 m bay — **800 frames** — bulkheads at x = 40/76/112 m, hemispherical caps at 0.10 m. Welding runs to Phase 2 §2's schedule by class, under HP-5-qualified hands only | Structural volume **2,691.9 m³**, mass **10,767,600 kg** (Phase 2 §1.5 — the +35% allowance replaced by engineered scantlings, **+47,232,500 REE**, printed there). Weld: Class A **6,401 m** (100% UT) · Class B **71,349 m** · Class C **17,494 m** · total **95,244 m**, schedule total **6,887,270 REE** |
| **4 — Transformation machinery + ship systems** | Ballast/trim/HP-air (Annex B §B.4 package), propulsion + power (B.4), escape systems (B.3) — **and the systems this phase engineers**: life support (§1), fire + flooding (§2), nav + comms (§3), Emergency Buoyancy (Phase 2 §4), installed as serialised assemblies in grid order | B.3 **22,671,712** · B.4 **89,300,000** · Phase 3 §1 **10,975,000** · §2 **4,456,000** · §3 **7,040,000** · EMB **2,900,000** (Phase 2) |
| **5 — Pressure testing** | The PT ladder's yard rungs: PT-0 closes at **HP-6** before hull plate is cut (its clock actually starts in Stage 1–2 — the ladder is worked in stage order, not stage boxes); PT-1 simulation on PT-0's measured numbers; PT-2 chamber models to collapse; **PT-3 yard proof** on the completed hulls — strain + acoustic emission at built-in test fittings, **no hole ever cut** (the Chairman's caution) | PT-0 execution cash **105,473.75 REE** (Phase 2 §7.5). Test-operation consumables stand UNKNOWN — **closer: each test plan as it is written** (Annex B), unchanged |
| **6 — Outfitting** | Fit-out per Annex B §B.5 at the engineered intensity (**499,716 h**), the branding schedule worked as its checklist (Phase 2 §6.1), the library gate + Kisha dedication set (Phase 2 §5), vitals nodes placed room by room (§5, item C-3 closes here), the gift shop's autonomous fit (Phase 2 §3.6), and §1–§3's room-side fits (detectors, EEBDs, analysers) | B.5 **44,611,760** · vitals fit **499,200** · gift shop **185,000** · library gate + dedication **46,500** (Phase 2 §8) |
| **7 — Dockside trials** | Systems live alongside: transformation rehearsed end-to-end at the dock (Program §2.5 sequence), life support run at full 116-soul simulation load (breathing machines on the berths — the air plant proves its numbers against §1.1's rates before a person trusts it), fire/flood drills by compartment, comms buoy streamed and recovered in harbour water | Trials log per the plan; the §1.5 setpoints and §2.3 pump case are the pass readings, measured, not hoped |
| **8 — Launch** | Into her home water at the MuusyMuur family harbour (the plan's mooring, RECORD) | **Displacement note, printed:** Phases 2–3 added ≈ **+1,080 t** of structure (Phase 2 §1.5) and ≈ **97 t** of §1–§3 plant (55 + 30 + 12) against the Program §2.3 budget's ≈ 1,510 t closing line → **≈ 333 t of margin remains**. If a PT-0 branch also fires, Phase 1 §1.5's three moves govern in their order — and move (b), touching RECORD displacements, remains the Chairman's to rule |
| **9 — Surface trials (never alone)** | Surface running, escort in reach; nav suite proved against GNSS truth; VLF/ELF reception checked against the shore broadcasts; the studio's satellite path worked live | Trial reports countersigned by the escort coordinator (the plan's rule) |
| **10 — First dive + submerged trials** | **PT-4, unmanned ladder first** — 10% increments to 4,000 m, telemetry to the escort, margin dive 4,400 m — then **PT-5, the crewed ladder** (100 / 500 / 1,500 / 4,000 m). Life support, trim, and quiet proved with people in the loop; the comms buoy streamed from depth; one capsule release rehearsed unmanned at shallow depth | She never dives past what the ladder proved (the plan's rule, the Program's ladder) |
| **11 — The first voyage (the show)** | Out of MuusyMuur, the coast in sight, the dive on camera, the return. Stores loaded per the engineered quantities: food **45.9 t** (Program §4.4), LiOH and candle stocks per §1, solids store empty and waiting for its ≈ 25 t | Voyage provisions stand UNKNOWN in Annex B as a *price* — **closer: this stage's load sheet**, which now has every quantity it needs from §1 and the Program. The Chairman's mid-voyage part (carried as heard, Program §3) is provided for in the voyage plan when PT-5 closes |

---

## 5. PHASE 2 §8 + THE ROW-7 SWEEP — WORKED OR CARRIED, EACH WITH ITS CLOSER

*Phase 2 §6.2 row 7 made the sweep a standing row of every build sheet: a checker who did not write the sheet walks it asking only "what is missing that nobody listed?" Phase 2 §8 item 6 left this phase to open with the sweep's findings. They are worked or carried below — nothing is silently dropped.*

**WORKED in this phase:**

| # | Finding | Worked at |
|---|---|---|
| W-1 | Life support stood as one sizing table (Program §4.4) with no plant behind it — no trains, no reserves, no power, no price | **§1** — full plant: generation, scrubbing, water loop, waste, monitoring, power-checked, priced **10,975,000 REE** |
| W-2 | Fire protection was panels and interlocks (Phases 1–2) with no suppression hardware, no detection network, no breathing gear | **§2.1–§2.2** — detection, suppression by zone, boundaries, 160 EEBDs, priced inside **4,456,000 REE** |
| W-3 | Flooding was isolation + a bilge row with no pumping capacity ever sized against a stated breach | **§2.3** — the 100 mm design case, 2 × 250 m³/h per hull, and the honest limit of pumping printed |
| W-4 | Navigation + communications were a panel and a mast row — the ship had no engineered way to know where she is or speak from depth | **§3** — surface + submerged suites, the honest physics stated, priced **7,040,000 REE** |
| W-5 | The yard plan's stages predated every engineered number — stages carried no scantlings, no weld schedule, no system prices | **§4** — all 12 stages updated with the numbers they now carry |

**CARRIED, each naming what closes it:**

| # | Item (source) | Closer |
|---|---|---|
| C-1 | **PT-1 hydrostatics + buckling verification** (Phase 2 §8.1) — §1.3 of Phase 2's checks are design-stage readings until the model runs | The PT-1 model run on the faired lines + PT-0's measured values; gates Stage 5 |
| C-2 | **PT-0 measured numbers** (Phase 2 §8.2) | HP-6 of the Phase 2 §7.2 ladder; the §7.4 decision page prices any outcome in one minute |
| C-3 | **Vitals node room list, final** (Phase 2 §8.3) — the 44-node count stands | Fit-out room sheets placing every sealed/soundproof room on the grid — closes in **Stage 6** (§4) |
| C-4 | **Library question bank + allowance list** (Phase 2 §8.4) | **The Chairman's / Ebenezer's own — carried open for him, deliberately not engineered.** The gate (Phase 2 §5) is built to receive them; the questions Ebenezer sets and the people Ebenezer allows are his to write, and no sheet of engineering's will invent them |
| C-5 | **Crew-phase branding lines** — off-ship ErsatzReality gear issue (Phase 2 §8.5) | The crew phase, on the Chairman's standing order ("not the crew yet — the ship") |
| C-6 | **Rescue/command sub scantlings** (Phase 1 §5 item 2 — named for Phase 2, and Phase 2's cluster scantlings did not in fact close it; the sweep says so plainly) | The rescue-sub design pass (Phase 4); Phase 1 §1.5's scaling factor stands pre-computed and applies the day the scantlings land |
| C-7 | **Harbour + mooring operations** — how she is berthed, supplied, and turned around at MuusyMuur between voyages (found by this phase's sweep: §4 Stage 8/11 assume it, nobody has engineered it) | A harbour-operations pass (Phase 4), worked with the yard |
| C-8 | **Ship's data-network security** — the panels, servers, and shop/library systems of Phases 1–3 share ship networks nobody has threat-modelled | The Phase 4 comms-fit pass, alongside C-7 |
| C-9 | **HVAC comfort zoning detail** — §1.5 sizes the air plant and circulation; which room holds which temperature is a fit-out question | Fit-out room sheets, Stage 6 — the plant capacity is proven here so the sheets have something to draw on |
| C-10 | **Annex B's standing UNKNOWNs** — yard construction materials, serial tag stock, test-operation consumables, voyage provisions (price) | Unchanged closers, restated in §4 at their stages (1, 2, 5, 11) so the account and the sequence never disagree |

---

## 6. PHASE 3 — PRICES CREATED AND THE RUNNING ACCOUNT

| Item | Price (REE) | Mark |
|---|---|---|
| Life-support systems (§1.6) | 10,975,000.00 | CREATED-WITH-TRACE — NASA BVAD human figures; plant packages at yard works rates |
| Fire + flooding protection (§2.4) | 4,456,000.00 | CREATED-WITH-TRACE — design case arithmetic printed; naval practice anchors named |
| Navigation + communications (§3.3) | 7,040,000.00 | CREATED-WITH-TRACE — Earth physics of seawater radio stated; packages at yard works rates |
| Phase-3 engineering (§1–§5: systems design, yard-sequence update, sweep) | 68,800.00 | CREATED-WITH-TRACE — 2,150 naval-architecture hours × 32.00 REE/h |
| **Phase 3 created total** | **22,539,800.00** | Lands on the running account as dated lines when the parent sheet next annexes |

**The account, for reading (not restated as the sheet's own):** Annex B running total 598,396,820 + Phase 1 created 160,398.75 + Phase 2 created 57,831,780 + Phase 3 created 22,539,800 → **678,928,798.75 REE** of traced build account, before any PT-0 branch moves it. Under the No-Budget Rule this is a sum of traced lines, not a ceiling — it is printed so the Chairman sees the whole ship's account in one place, the way he ordered it: every system, every price, every trace.

*End of Detailed Design Phase 3 DRAFT. Filed 2026-11-28 under the standing authorization, the corrected No-Guessing Gate, and the Explainable-Tech Rule. Companions: `nitestep-detailed-design-phase2-DRAFT-2026-11-28.md`, `nitestep-detailed-design-phase1-DRAFT-2026-11-28.md`, `nitestep-engineering-program-DRAFT-2026-11-28.md`, `nitestep-bill-sheet-DRAFT-2026-11-27.md` (Annex B), `nitestep-yard-plan-DRAFT-2026-11-27.md`.*


---
**CORRECTION — 2026-11-28 (Victor, main chat):** the name "Kisha" for Ebenezer's mother is REMOVED. That was Victor's Earth wife's name, carried in by the old thread — it is not the name of Vyctor's wife / Ebenezer's mother. Her name is UNKNOWN and stands unwritten until Victor gives it. The library dedication stands — dedicated to his mother — with her name left blank. Everywhere this file says "Kisha" for her, read: his mother, name unknown.
