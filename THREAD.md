# THYLORA — the whole thread (Lanes Board)

Updated every session, in the same commit as the work (see `CLAUDE.md` §1).
Last update: 2026-12-30 ET · custody 1070 / ledger 1070 · Pass the Lyht, the picture fee and the way in, drafted and tested

| # | Lane | Where it lives | Status | Moved this session | Next action | Needs from Chairman |
|---|---|---|---|---|---|---|
| 1 | **Family lines (4)** — FF, FM, MF, MM | `lineage/` · `/lineage` | **BUILT · names already in backend** | Correction: names live in `genealogy_research_intake` (FAMILY_RESTRICTED): father, mother, both maternal grandparents, possible paternal grandparents + 1 obituary source (2026-10-03) | Add a private least-privilege adapter for `genealogy_research_intake`; current public-repo input is empty and sensitive names must not be copied here | Authorized private credential path and restricted test fixture; never use a public read or service-role key |
| 2 | **Canada → Memphis clue** | `docs/LINEAGE-CANADA-MEMPHIS.md` · Canada Desk | **FAMILY_TOLD, 6 tests ready** | Full breakdown + counterarguments | Run Test 1 on the maternal Wright/Harris line (Covington · Memphis · Mississippi) | Whose great-grandmother: the Chairman's or Eddie Ree's? |
| 3 | **Research building + people** | `lineage/lib/researchers.js` | **BUILT** | 10 researchers, all different silhouettes, credited, labelled world characters | Upgrade art from the Chairman's two reference images | Re-attach the two pictures (not received this session) |
| 4 | **Sources ("millions")** | `lineage/lib/sources.js` · The Vault | **127 collections** | US, Canada, Tennessee/Memphis, pre-1870, church, DNA | Keep adding; each holds thousands–billions of records | — |
| 5 | **Backend worker** | `.github/workflows/root-house-worker.yml` | **SCHEDULE VERIFIED · run 10 passed 70/70 tests** | Worker ran successfully but read 0 named people from public-repo `family.json`, yielding 0 leads and 0 provider errors | Connect restricted backend intake through a private least-privilege path; do not publish family names | Private access approval/credential design |
| 6 | **Backend database** | `db/lineage/0001–0002` | **VALIDATED locally, not applied** | 10 tables, RLS on all, grade guard, append-only credits | Apply to `thylora-dash` | Held Chairman action |
| 7 | **Tea Table (STEEPED)** | Root House · Parlor | **BUILT** | Nightly game, Elder cards feed the family lines | Play it; bring back the first Elder answer | — |
| 8 | **Monster Night** | Parlor | **LISTED** | Dracula, Frankenstein, Bride, Conjuring 2 + Black horror lineage | — | Age calls on R-rated picks |
| 9 | **The Window (our TRL)** | `rae-link/lib/countdown.js` · RAE Link tab | **FORMAT + RULES BUILT** | Show clock, 6 segments, vote rules, tests | `rael_votes` migration | Pick the name; studio, hosts |
| 10 | **First post** | `docs/FIRST-POSTS.md` | **3 drafts** | Rebuilt around "people first" | Pick A, B or C | Pick one |
| 11 | **RAE Link media network** | `rae-link/` · WR-RAELINK-001 | Built, held | — | Apply backend; choose providers | B1–B7 in WR-RAELINK-001 |
| 12 | **Store + memberships** | `public-site/store.html` | Live surface, purchase buttons gated | — | Connect checkout | Payment provider |
| 13 | **Shows** (Bramble + Wick, Dividend Circle, Green Milk) | `app/` World Shows, Story Studio | Development · Ygodo show draft 1 | `docs/YGODO-SHOW-AND-LESSONS-1040.md` | Character bibles → pilots | Casting decisions |
| 14 | **Money** (ledger, payouts, GAME-BET-001) | `rae-link/lib/ledger.js`, `app/sports-betting.*` | Built, held | — | Payout provider (highest-cost open decision) | Provider + legal |
| 15 | **Operating logic** (ask the next question, preserve source, evidence trail, no frozen system) | `app/` Continuity, `CLAUDE.md` | **Now written into every session** | `CLAUDE.md` full-thread rule + Prime Directive | Keep enforcing | — |
| 17 | **Spine Forward check-in** | `SPINE.md` · `/spine` · `scripts/spine-forward.mjs` | **READ_OK · aggregate-only** | Main-branch check returns department count 68 through a narrowly scoped RPC; no row-level data or business records | Keep report separate from product-task execution; build a dedicated authorized product worker | No GitHub secrets needed for this report |
| 18 | **World: people, companies, economy (Our World only)** | `world/registry.json` | **SEEDED** | Backend already holds 118 active personnel, 67 departments, 6 market companies, 326 master-ledger rows — repo registry is a small mirror | Feed the spine from backend tables | — |
| 19 | **First image** | `world/image-queue.json` IMG-001 | **QUEUED** | Brief written, waiting in the back | Produce once references arrive | The two reference pictures |
| 20 | **World value chains** (raise → kill → sell meat + skin → tan → make → sell) | backend `thylora_world_value_chain` | **BUILT · 1 chain, 10 steps** | Policy THY-POLICY-WORLD-LAYER-ECONOMY-BOUNDARY-643 LOCKED; CHAIN-CATTLE-HIDE-001 seeded, all OPEN | Name herder/butcher/tanner; record first hide sale; mark ECON-COMMODITIES PARTIAL (update timed out twice) | REE smallest unit · what one hide sells for |
| 21 | **Earth family in staff table** | backend `thylora_department_personnel` (7 rows, INVITED_NOT_ACCEPTED) | **HELD** | Untouched; excluded from worker counts | Move to an Earth-invitations list if the Chairman says so | Keep as invitations, or move out? |
| 22 | **REE value + Ma Sweet banknote** | backend `currency_visual_registry` REE-VALUE-ANCHOR-PROPOSAL-654 | **PROPOSED** | 1 REE ≈ 1 EUR buying power; 100 minor units; name idea "sweet"; blue note, her portrait and clothes, her people on the back | Chairman confirms anchor + unit + that her note IS the REE note | Yes/no on all three |
| 23 | **Ma Sweet (great-grandmother, came out of Canada)** | backend `genealogy_research_intake` GEN-MAT-MASWEET-001 (FAMILY_RESTRICTED) | **FAMILY_TOLD · photo received** | Recorded; nation UNVERIFIED | Census + Tennessee death-certificate tests once side and name are known | Kid Wright's mother or Hester Harris's? Her given name? |
| 24 | **Thread sync** | backend `thylora_thread_handoff_bus` THY-HANDOFF-654-MASWEET-REE-SYNC | **POSTED** | Rule: read both heads before writes · obey ledger guard · claim lanes on the bus · proposals stay PROPOSED | Every thread reads the bus first | — |
| 16 | **Dashboard** | `thylora-executive-dashboard` master `7165b23` live, branch equal · records 828–850 · gate runs 721136af, 0f3e9aba, 7f1e8d9e, c9ee2bb6, d6242ff4, e9f90e50, ab7b1470 | 🟢 **LIVE · witnessed on the Chairman's iPad, Dec 27, 9:22 AM ET** | Custody 1037 and 1039: old-copy notice, build check once a minute, iPad edges ready on the branch, tests 301 of 301; QYRISV and reference-read repair written and tested, not applied; THYLORA reviews 13 and 14 leave the pass to the Chairman | Gate run, apply, push, read back once he says yes; office picture first, on his word | Yes to the update |
| 25 | **Opportunity & Collaboration Department** (15 lanes L01–L15) | `workrooms/WR-OPP-COLLAB-675.md` · backend `WR-OPP-COLLAB-675` | **DESIGN_ACTIVE · 15 lane cards in backend** | Custody 675 captured verbatim; 15 cards with 18 fields each; 15 custody movements; 4 gap rows; ChatGPT review (provisional) | L01 internal dry-run packet; L03 packet templates; L10 hotel checklist | Which rail is canonical for off-storefront orders; release of one offer when ready |
| 26 | **Rail-independent orders + Cash App** | `db/opp-collab-675/` · MATH-ORDER-CUSTODY-675 (PROPOSED) | **DDL VALIDATED locally, HELD** | Live read: Stripe live account has 0 charges; Cash App Pay is turned on in Stripe but has never been used (B2C/US/USD only); Shopify has 1 witnessed sale (the Chairman's own) | Read the account's merchant category code (MCC); apply DDL only after Chairman approval | Approve DDL; choose the canonical rail |
| 27 | **Medical-practice systems (L11)** | backend L11 · GAP-675-04 | **BLOCKED: MISSING_INPUT** | Searched custody: the Chairman's pain-practice journey is not recorded anywhere | Capture his words, then build the 10-stage map | The journey in his own words |
| 28 | **Expansion 676 (17 lanes + 2 recovered)** | `workrooms/WR-SPINE-EXPANSION-676.md` · backend `WR-SPINE-EXPANSION-676` | **ALL 17 MOVED · evidence key move_677** | Every task verified and written; 17 custody movements; 5 gaps; 2 proposed math rules; recipe + 675-verify recovered as tasks | Per-lane next action in the workroom file | See blockers column there |
| 29 | **Family accounts (Loochy)** | `db/family-accounts-677/` (HELD) | **Chairman account OPEN (pending review, 0) · child accounts BLOCKED** | Custodial design validated locally; name-lock drift fixed in 2 family profiles | Apply DDL; open child accounts as pending review | IDENTITY/RIGHTS: written consent from each child's parent · LEGAL: Loochy counsel review |
| 30 | **Veyra ↔ REE** | backend EXP676-VEYRA | **Option A recommended** | Veyra = spoken word for REE amounts; no second currency; conflict GAP-677-01 found | Chairman lock | — |
| 31 | **THE NIGHTSTEP vessel** | backend EXP676-VESSEL · THY-VESSEL-NIGHTSTEP-001 | **CANON RECOVERED · 15-row test matrix** | Pressure-hull contradiction (GAP-677-04); "VELMORA" unsourced (GAP-677-02) | NS-001 build sheet | — |
| 32 | **Investigation 001 (Mexica/Aztec), Baltimore Office** | `workrooms/INV-001-AZTEC-PACKET.md` · backend EXP676-AZTEC packet_678 | **8-PAGE PACKET + 21-ROW CRITIQUE** | Packet written and read back; NEYRA excluded; Britain/Russia bureaus not invented | Opening v2 with the 4 fixes; ingest Exhibit 001 | Exhibit 001 source (which museum, exact caption) |
| 33 | **Continuity + math-display gates** | backend THY-POLICY-*-678 (LOCKED) | **5 POLICIES LOCKED** | Name exclusion, identity separation, Baltimore origin, math-display gate, 9 prechecks | Add raise/lower/falsifier columns (GAP-678-05, held DDL) | — |
| 34 | **Jordan-style serial provenance (OPP675-L16)** | backend WR-OPP-COLLAB-675 | **DESIGN_ACTIVE** | Staged evaluation → adoption → performance; no contact, no value claims | Transfer-log shape + S0 check on one concept unit | — |
| 35 | **Passport/avatar control** | backend GAP-678-04 | **OPEN (preserved, not solved)** | Recorded by Chairman order | — | — |
| 36 | **Execution Fabric (system-wide)** | `workrooms/WR-EXEC-FABRIC-680.md` · backend `WR-EXEC-FABRIC-680` | **APPLIED 968 (Chairman approved) · backward sweep done: 237 items → 204 CAPTURED, 20 BLOCKED, 9 ASSIGNED, 4 refused; 96 ACTIVE labels unproven** | CAPTURED→ASSIGNED→EXECUTING→EVIDENCED→VERIFIED/BLOCKED; label ≠ execution; world personnel never execute Earth work; 9 gaps | Apply `db/execution-fabric-680` | Approve DDL; lock the GAP-680-09 reading |
| 37 | **Blockage taxonomy** | backend THY-POLICY-BLOCKAGE-TAXONOMY-680 | **LOCKED** | Backend UP; transport intermittent; repo secrets missing; RLS silent-empty risk on 283 tables; worker dead loop | Report every failure by layer | GitHub secrets (typed into GitHub, never chat) |
| 38 | **Autonomy worker** | `db/execution-fabric-680/WORKER_FIX.md` | **DEAD LOOP · fix spec HELD** | Last success 2026-10-02; 3 orphan runs; text counted as progress | Deploy the 7 changes after approval | Approve the function deploy |
| 39 | **MunzyMuur + transcript-name lock** (custody 681) | backend FAB680-01 | **ASSIGNED** | Canonical; closed to contributor correction; earlier spellings marked superseded | Lock row + override list | — |
| 40 | **Ripple record (backward + forward)** | backend `THY-SPINE-RECOIL-960-EXEC-FABRIC` · `thylora_change_impact_queue` #1–12 · `workrooms/WR-RIPPLE-960.md` | **LIVE · first impact rows ever** (ripple law existed since 2026-08-30 with 0 rows) | 12 targets: schema, 214-row backward sweep, worker, cron, QYRIS, dashboard handoff, ambassadors, bridge, market, factory, law, code gate | Run backward sweep the moment fabric lands | Approve the migration prompt |
| 41 | **Earth → REE bridge** | backend `WR-EARTH-REE-BRIDGE-960` | **DESIGNED, one-way** | REE minted only from witnessed net Earth revenue at the 827 design reference (1 REE = 2 USD-equivalent, reference only); no redemption, no Earth buyers | First third-party sale = entry #1 | May REE also come from world production? Refund window and tax reserve: OPEN_AMOUNT |
| 42 | **World stock market** | backend `thylora_world_market_*` · GAP-960-03 | **WAITING · opening money** | On the Finance screen; 6 private companies, 0 listings, 0 quotes; share counts OPEN_AMOUNT | Draft share-issuance rule options | Who decides share counts and par value in REE |
| 43 | **Factory intake** | backend `business_factory_sessions` · GAP-960-05 | **WAITING** | 2 sessions; nothing flows in automatically | Intake rule: every new product and world business opens a factory session | — |
| 44 | **Code gate (THY-CODE-GATE-001)** | backend `thylora_code_gate_runs` | **FIRST PASS** | Fabric DDL: 59 laws addressed, 6 weaknesses shown fixed | Every future migration goes through it | Confirm the Ambassador of Code seat (GAP-960-07) |
| 45 | **Bank accounts / control** | GAP-960-06 | **LEGAL boundary** | AI cannot hold or sign bank accounts; dual control proposed | Read-only feed + agent reconciliation | Name the human or LLC that signs |
| 46 | **Name drift MunzyMuur / MuusyMuur** | GAP-960-04 | **DECIDED 968: keep both as generations (Z = newer)** | 681 vs 840 | — | Which spelling is the city? |
| 47 | **Ambassador of Code seat** | backend `thylora_department_personnel` THY-AMB-CODE-001 | **SEATED 968** | Chairman authorized; enforces code gate + check-in/out | World name: naming desk | — |
| 48 | **Family name lock** | backend gate THY-NAME-NORMALIZE-FAMILY-001 (names live only in backend) | **EXTENDED 968** | Six grandchild spellings + voice variants locked | Wire gate into every reply path | — |
| 49 | **Trust → holding LLC → operating LLCs** | backend WR-TRUST-BANKING-968 | **DESIGNED** | Grandchildren steward, trust owns; dual-control banking locked | Form holding LLC, EIN, account | 🔴 Name estate attorney + CPA |
| 50 | **REE from world output + national currencies** | backend WR-REE-SOURCES-968, policy THY-POLICY-WORLD-NATIVE-REE-968 | **LOCKED policy · values OPEN** | Two REE sources; reserve-backed nation currencies | Atlas nations → reserve baskets | — |
| 51 | **Certification + warning marks** | backend WR-CERT-MARK-968 | **DESIGNED** | QR-live seal, revocable; certifier separate from seller | Naming desk | 🔴 Pick names |
| 52 | **Bet-slip announcer booth** | backend WR-BETSLIP-BOOTH-968 | **DESIGNED** | We never take bets; licensed score feed | Choose feed | — |
| 53 | **Maker serial + story** | backend WR-MAKER-SERIAL-968 | **DESIGNED** | Every piece serialized, maker meets buyer | First product | — |
| 54 | **Dashboard room with team** | handoff THY-HANDOFF-968-CLAUDE-TO-MUUSY-DASHBOARD-ROOM | **HANDED TO MUUSY** | Chairman assigned Muusy | Muusy builds room | — |
| 55 | **Agents work while Chairman is away** | GAP-968-06 · `db/autonomy-fabric-970/` · code gate 81f43191 | **RUNNING (partial)** | Deployed 970: cron job 10 every 5 min makes an hourly proven-state report and a separate verifier checks its SHA-256 on a later tick; first report FAB-AUTO-REPORT-20261205-21 VERIFIED; last success moved 2026-11-10 → 2026-12-05 21:20Z; evidence is append-only | Still open: type the 469 WAITING_EXTERNAL blockers, retries 2/6/18 min, idle-receipt volume in job 5 (worker v114 owned by other threads) | 970 |
| 56 | **Warehouse** | backend `warehouse_zones` | **NOT READY (0 zones)** | Checked | Build zones from factory/store products | — |
| 57 | **World clock drives daily life** | WR-WORLD-LIFE-972 · `db/world-life-972/` · cron job 11 | **LIVE** | Deployed 974 on Chairman approval: 249 people move through the 33-hour native day; measured work hours become timesheets | Next: each person's own plans and daily context (sick child, etc.) instead of fixed shifts | 974 |
| 58 | **No stall on the Chairman / ACTIVE means proven** | WR-NO-STALL-972 · scheduled worker | **READY, PAUSED** | 22 internal items assigned to the scheduled worker; worker created but paused because it has no backend connector | Chairman adds the Supabase connector to the scheduled task, then turns it on | 974 |
| 59 | **Chairman hard gates** | WR-CHAIRMAN-GATES-974 · CLAUDE.md §4 | **LOCKED** | 13 gates every agent loads at check-in | — | 974 |
| 60 | **Idea ledger** | `IDEA-974-01..50` | **CAPTURED** | 50 ideas from 974 routed to departments | Departments pick them up one at a time | 974 |
| 61 | **Our companies** | dashboard `/company.html` · backend employment and accounts | 🟢 **LIVE** | 210 named workers, eight companies funded, 8 supplier links | First payday check; supplier prices | — |
| 62 | **C&W shop floor + help package** | `/company.html` · `docs/WORLD-PACKETS-1042.md` 3 | 🟢 **LIVE, practice cars** | Head here now, two people a car, only worked time counts | Customer screen; labour price | Walk one car through |
| 63 | **Prekalu's + Torvelle** | `/company.html` · `docs/WORLD-PACKETS-1043.md` 1 | 🟢 **PREKALU'S LIVE** | His name for the chain; 20 people, its own shop floor, separate from C&W | Trademark office search | Keep or change Torvelle |
| 64 | **Ask Ersatz case 1, treaties, heritage** | backend continuity 860 · private file | **READY, NOT SENT** | 9 questions, 7-step road, 3 scripts, treaty memo, record plan | Receipt and repair papers; tree file | His word before anything goes out |
| 65 | **Green Milk** | private file | **DRAFT 1** | Reopened by custody 1042; set about 1949 | Family answers four questions | His lines |
| 66 | **Juke joint · seed relaunch · picture laws** | `docs/WORLD-PACKETS-1042.md` 5, 6, 7 | **DRAFTED** | 1939 room, nine-shot relaunch, five additions | Sources for road and prices; seed clip | Re-attach the seed video |
| 67 | **Social media desk** | `/social-desk.html` · `docs/WORLD-PACKETS-1043.md` 2 | 🟢 **LIVE, nothing posted** | Three team checks replace his yes on ordinary posts | Connect Metricool; remake the news video with the right date | Sign in to Metricool; open the doors |
| 68 | **Guest cookbook, show, comic** | private file | **HELD by the Chairman** | Show set out start to finish, scene, pay path, letter | Money terms, short agreement | Say when we are ready |
| 69 | **His voice, full size** | private file · `docs/WORLD-PACKETS-1043.md` 3 | 🟢 **IN USE** | Guide with his own lines, 12 words | Use it in every caption | Tell us which lines sound like him |
| 70 | **The house runs itself** | `/house.html` · `docs/WORLD-PACKETS-1044.md` 1, 2 | 🟢 **LIVE** | Hourly pay office, 12 self-checks, 17 daily rounds counted twice, department people put on payroll | Give the batch-named department rows their own names, then hire them | — |
| 71 | **Two calendars** | `/calendar.html` · Day House | 🟢 **LIVE** | Earth holidays and our days on one page; wrong weekdays refused | Names for months and weekdays | Keep RaeLynk Day on June 5? |
| 72 | **Start with your names · family stories** | `/roots.html` · `/family-stories.html` | 🟢 **LIVE** | Free record steps by birth year; each person's own words saved as told | First outside family walks through it | — |
| 73 | **Picture questions + newsroom makeover** | backend `thylora_picture_questions` | **24 QUESTIONS LOCKED** | No picture without sourced, second-checked answers | Newsroom answers, then his word to make pictures | — |
| 74 | **The starters: after the Super Bowl** | `docs/WORLD-PACKETS-1044.md` 8 | **PLANNED TO FEB 15, 2027** | Dates and what must be true at each one | Rosters and four commissioners | — |
| 75 | **Our money sign** | dashboard `js/ree.js` · backend REE-VISUAL-001 | 🟢 **LIVE**, smaller one on the branch | Smaller than the number 1, line from the top point to the bottom point, one size on every screen | Match it to his original picture | Send the original picture again |
| 76 | **Full staff, 25-hour week, bonus** | `docs/WORLD-PACKETS-1046.md` 1 to 3 | **WRITTEN, NOT ON** | 1,364 people planned, same weekly wage, two weeks' bonus | Database save needs his yes | Say go |
| 77 | **Names, songs, council, Post Watch, buying stories** | `docs/WORLD-PACKETS-1046.md` 5 to 12 | **DRAFT 1** | Six songs, seven names, four council seats | Move into the backend | Pick names |
| 78 | **The Hum (music room), aboard The NightStep** | `/music-room.html` · dashboard master `7de625c` | 🟢 **LIVE, no song made yet** | Built, reviewed, gated, read back; 393 of 393 | Ship build sheet; read back EI-SONG-0001 | First tap; keep the name? |
| 79 | **Our own ogre: Mossroe** | `docs/WORLD-PACKETS-1060.md` 1 | **FIRST SCENE** | Real animal, both sides, the land, the first scene | Next scene | Yes to the giant beaver? |
| 80 | **Reports, our world first** | `scripts/report-balance-gate.mjs` · L76 | 🟢 **GATED** | Edition 06 passes; Edition 05 is held by the same gate | Use it on every report | Read Edition 06 |
| 81 | **The Quiet Answer · One More Blanket** | `docs/WORLD-PACKETS-1060.md` 2, 3 | 🟢 **NAME LOCKED** / story told plain | His yes to the name | Trademark check; full script | Who knows first on the boat |
| 82 | **First post and January 1** | `docs/WORLD-PACKETS-1060.md` 5, 6 | **HELD** | Transmission 01 found as his first one | Source or change its health lines | Transmission 01 or the trip riddle first? |
| 83 | **The World Paper: twelve equations** | `play/src/paper/paper.mjs` · `docs/WORLD-PACKETS-1061.md` · backend `thylora_papers` | 🟢 **LIVE** | Gate 19 of 19; register gives serials and both clocks; READY refuses without two looks | Second look at EI-PPR-0001 and 0002; Edition 07 on stills | — |
| 84 | **Ready scenes in the Picture Room** | `/picture-room.html` · dashboard master `864dfd0` | 🟢 **LIVE, no picture made** | Six scenes written and waiting; a tap fills the box and makes nothing | Read back the first one he makes | His tap |
| 85 | **Monster Chasers** | EI-PPR-0001 edition 3 · `docs/WORLD-PACKETS-1063.md` §2 | 🟢 **THIRD DRAFT** | Veronica Peete tells it; the big man is Jost Danyub (tentative); the badges not matching is the joke now; movie prompt written | Two looks; storyboard | Is Jost Danyub the right name for the big man? |
| 86 | **Stillwall Round, the doll house** | `play/src/house/` · EI-PPR-0002 | **REPLACED BY LANE 92** | Turns, lifts, talks; plan, survey, cost, trucks, 363 ways out tried; caught its own mistake | Steel, foundation, pipes, wires, side views, Earth engineer, second check on prices | Tie the house down, or let water in low? |
| 87 | **Looking is part of the work (the weakness)** | L79 · backend register | 🔴 **98 waiting for a second look** | The paper door refuses a maker who grades itself | Work the 98 down, oldest first | — |
| 88 | **Questions waiting on the Chairman** | backend `thylora_questions` · L80 | 🟢 **LIVE** | Six answered at 1063 and closed | Bring the open ones back every reply | His answers |
| 89 | **Hearthwick and Plumbline Yard (our Lowe's and Home Depot)** | `docs/WORLD-PACKETS-1063.md` §3 | 🟢 **NAMED, TENTATIVE** | Two companies registered; how each one works is written | First shelf through the goods gate; trademark search | His pick of the names |
| 90 | **Equations: Everybody Survives, the Nice Equation, the clean lens** | backend `thylora_math_equation_registry` · §4 to §6 | 🟢 **WRITTEN** | Survival joined to Life First; the Nice Equation worked with a real record, 1924 to 2018 | He shows it to The Syx | — |
| 91 | **The health report, edition 07** | not in this repository | **WRITTEN, HELD** | Information only, 8 pages, 10 new parts on how things work | Four pictures, a reader who works with blood, his word | — |
| 92 | **Stillwall 48, the real house** | private paper EI-PPR-0002 edition 4 · `docs/WORLD-PACKETS-1064.md` §1 | 🟢 **DRAFT, NOT LIVE** | Rectangle again, true size, real light, 225 escape tries | Steel, foundation, price check, two looks | His word if he loves it, so it locks |
| 93 | **Tynymuur, the little world** | backend `thylora_miniworld_registry` · §2 | 🟢 **CREW NAMED, TENTATIVE** | Scale set at one inch to the foot; five people; pay by the hour with sources | Time the first little house | His pick on the name |
| 94 | **Love lock and Kypt Nyght** | backend `thylora_history_chronicle` · §3 | 🟢 **LOCK LIVE** | The lock is on; five moments he loved are locked with their real times | Lock the next one the minute he says it | His pick on the name |
| 95 | **Dashboard housekeeping** | dashboard repository | **HELD** | Written and tested | One yes, then push | His yes |

## Why the "one topic" problem kept coming back — and the fix
Chat memory resets between sessions, so a promise made in chat dies with the chat.
The fix is a file the system reads every time: **`CLAUDE.md`** (full-thread rule +
Prime Directive) and **this board**, updated in every commit. It stays fixed because it
lives in the repo, not in a conversation.

### Session 976 (Chairman turn 976, 19,844 chars, captured verbatim)
- 61 Chairman item ledger — LIVE: ITEM-976-01..50 written, every item has a named world doer + 2 checkers; IDEA-974-01..50 re-seated (0 items without a person, was 50).
- 62 Agents talking — FOUND: 112 of 125 handoff-bus rows PENDING; MUUSY last backend write custody 900 (Nov 16). Bus repair + gates G14–G21 written in CLAUDE.md §5; backend batch awaiting Chairman approval prompt.
- 63 Abya Yala Library — DRAFTED: room WR-ABYA-YALA-976 (pending approval write).
- 64 Batch epochs — DRAFTED: EA-STANDARD-EPOCH-976 (upgrade closes the batch; short code LINE-EPOCH-BATCH-ITEM).

### Session 983 (Chairman turn 983, 28,157 chars, captured verbatim; ChatGPT wrote 977–982 overnight; custody 979 absent, ledger 979 present — gap preserved)
- 65 Agents see the same backend — ROOT CAUSE FOUND: world-life tables have row security on with zero read policies, so connections signed in as the Chairman (ChatGPT bridge) read them as empty. Fix (3 read policies) blocked by the session safety check; Chairman can paste it.
- 66 Laws L22–L35 — in CLAUDE.md §6; backend write awaiting Chairman approval prompt.
- 67 Dashboard release-control PR — building on branch claude/release-control-983 in thylora-executive-dashboard.

## Session 984 (Mon Dec 7 2026, 12:28 PM ET · EA day 142, Aethon 4:28)

- Lane 68 · Laws L36–L43 (LAWS-984) — 🟢 written to backend + CLAUDE.md §7.
- Lane 69 · ITEM-984-01…39 — 🟢 39 items, each with doer + 2 checkers (31 ASSIGNED, 8 EVIDENCED).
- Lane 70 · Seats — 🟢 Odessa Mercer (Medicine Questions Writer), Rosalind Quill (Idea Return Keeper).
- Lane 71 · Shopify drafts (Family Memory Painting, Family Roots Report) — 🔴 waiting: Shopify connector signed out.
- Lane 72 · PR #43 dashboard release control — 🟢 open, watched; held SQL waits on Chairman.
- Lane 73 · Agents see the world clock — 🔴 3 read policies waiting for Chairman paste in SQL editor.
- Lane 74 · Handoff bus — 3 new rows (ack 9 Claude rows, LAWS-984 to all agents, MUUSY dates); 118 PENDING total.

## Session 989 (Dec 8 2026 · EA day 142)

- Lane 75 · Schema gap report — 🟢 docs/STORE-BUILD-989.md (tables, sales truth, gaps, features→columns).
- Lane 76 · Held migration 989 (profile trigger, catalog link, FKs, fulfillment, public catalog, cart signals) — 🟢 written + validated; 🔴 waits Chairman apply.
- Lane 77 · Our own website sells — 🟢 PR #44: Available now + Buy → ersatzreality.com.
- Lane 78 · Product checklist, formats, description template, day-by-day plan — 🟢 in the doc.
- Lane 79 · 37 lost shopping carts — routed (ITEM-989-07), webhook deploy held.
- Lane 80 · ITEM-989-01…16 — 🟢 16 items, doer + 2 checkers (10 ASSIGNED, 6 EVIDENCED); ideas 988-06…10 each have a doer.

## Session 991 (Wed Dec 9 2026, 3:19 PM ET · EA day 143, Vell 22:19)

- Lane 81 · The Carry, Stage-1 (The NiteStep) — 🟢 LANDED: `thylora_product_realization_registry` row a88b6277…, key THY-NITESTEP-NS500-A1; count 108 → 109; read back 1 row; running account 704,107,284.25 REE. Standing CARRIED-UNPROVEN until a second seat finds it unaided.
- Lane 82 · The Carry, Stage-2 (P1-0, P1-2 … P1-10) — 🔴 STOPPED: the manifest names every destination UNKNOWN; none invented. ITEM-991-02…11 BLOCKED (MISSING_INPUT) until the Chairman names the tables.
- Lane 83 · Apply-shaped SQL in the carry (all-sports build, warehouse step 4) — not applied; separate gated jobs. sports_team_registry already holds 121 teams.
- Custody/ledger 991 (Chairman turn) and 992 (checkout); ten-part gate 0 errors; ITEM-991-01…11 with doer + 2 checkers.
- Session 993: Chairman asked to redo the carry if needed. Read back: registry 109, exactly 1 ship row, repo carry folder unchanged → NOT redone (a rewrite would duplicate the proof row). Custody/ledger 993 + checkout 994, gate 0 errors.

## Session 995 (Wed Dec 9 2026 · EA day 143)

- Lane 81 · Ship — 🟢 second seat done: Muusy verified 109 rows, 1 ship row, 704,107,284.25 REE.
- Lane 82 · Stage-2 — 🟢 LANDED: ten `thylora_*_registry` tables, 26 files, 26/26 sha256 match (docs/CARRY-AND-HELD-SQL-995.md).
- Lane 84 · 983 activation guard — 🟢 applied; probe held.
- Lane 85 · 983 invites + guardian approvals — 🟢 applied; purge not scheduled (retention DRAFT, ITEM-995-08).
- Lane 76 · 989 migration — 🟢 GAP 1, 2, 6 applied (profiles 1 → 2); 🔴 GAP 3 + GAP 4 stopped, money path (ITEM-995-05, -06).
- Lane 73 · World clock for agents — 🟢 3 policies applied; Chairman session reads 249 / 2,731 / 87.
- Custody/ledger 995 (Chairman) and 996 (checkout); gate 0 errors.

## Custody 1037 and 1039 (Sun Dec 27 2026)

- ITEM-1037-01 · Four prompts applied to the system — 🟢 `THY-WORK-METHOD-FOUR-1037` active and on the boot list; 4 working prompts, 19 points with the missing part beside each (record 847). Not yet run on a product.
- ITEM-1037-02 · Name for Benin City — five on the board, Ygodo tentative (record 849); waits for the Chairman; off every screen.
- ITEM-1037-03 · Report on Benin and the continent — 🟢 `docs/BENIN-AND-THE-CONTINENT-1037.md` (record 848); second checks open.
- ITEM-1037-04 · Dashboard errors and polish — ready, waits for the Chairman (record 850).

## Custody 1040 (Sun Dec 27 2026)

- ITEM-1040-01 · QYRISV and reference panel repair — 🟢 on, read back as tested (gate 3706d0a4).
- ITEM-1040-02 · Dashboard and app hold still, castle picture restored — 🟢 live; the Chairman's iPad is the last check.
- ITEM-1040-03 · Our world right now — 🟢 live on the front page and Our World; reads the life engine every minute.
- ITEM-1040-04 · Finance shows the real books — 🟢 live for the Chairman; every company value is open.
- ITEM-1040-05 · Studio screen — 🟢 live; 26 crew in 8 departments, every idea with who holds it.
- ITEM-1040-06 · Workers get paid — 🟢 done in custody 1041, ITEM-1041-04.
- ITEM-1040-07 · THYLORA leads — moving; repair authority recorded (record 852).
- ITEM-1040-08 · Warehouse — 🔴 empty: 0 zones, 0 stock, 0 orders in the record. Next to build.
- ITEM-1037-02 · Ygodo (Benin City) — 🟢 ruled; WORD-YGODO-001, MIRROR-PLACE-YGODO-001 (record 853).
- SHOW-1040-01, LESSON-1040-01 to 03 — draft 1 in `docs/YGODO-SHOW-AND-LESSONS-1040.md`; second checks open; not posted, not sent.

## Custody 1041 (Sun Dec 27 2026)

🟢 Live: dashboard master `312debc`; gates 06ded694, 714e4973, 45b01060; checkout record 859. Packets: `docs/WORLD-PACKETS-1041.md`.

- ITEM-1041-01 · Office designer, Level 21 — 🟢 live; sign-in opens the office only after the Chairman approves it.
- ITEM-1041-02 · The glass between us and our world — 🟢 live; numbers from continuity record 339.
- ITEM-1041-03 · Our money first, dollars, euros, exchange sheet — 🟢 live; the drawn sign waits for his eye.
- ITEM-1041-04 · C&W accounts and wages — 🟢 on; 641 time sheets paid, 111,377.66 (REE); pay run every hour.
- ITEM-1041-05 · Picture rules and the castle yard planned again — written; names, date and position open.
- ITEM-1041-06 · Waiting Area and prisons — written.
- ITEM-1041-07 · Animal School lesson one — 🟢 live; 12 proposed species wait for his word.
- ITEM-1041-08 · C&W branches, our quick-service chain — written; five names to search.
- ITEM-1041-09 · Trust mark — written; nothing sent.
- ITEM-1041-10 · Serial shape and batches — written.
- ITEM-1041-11 · The Bringback House paperwork — written; no contact made.
- ITEM-1041-12 · Green Milk — 🔴 the version he loved, from before custody 562, is to be found first.
- ITEM-1041-13 · Learning to run a business — outline written.

## Custody 1047 (Mon Dec 28 2026)

🟢 Money sign live: dashboard master `14cf50a`; gate 9c796beb; THYLORA review 29 said it can go live. Packet: `docs/WORLD-PACKETS-1047.md`. Records 872, 873.

- ITEM-1047-02 · Full staff, no set hours, bonus of four weeks — 🔴 written; waits on the database confirm box.
- ITEM-1047-03 to 15 · Word school, music door, dance, story help desk, skits, two-person show, children, book stories, sound walk, magazine, island, story door, digital shelf — 🟢 each has a team and two checkers; first drafts written; no offer sent.
- ITEM-1047-16 · Post Watch checker — 🟢 assigned, from outside the posting house.
- ITEM-1047-17 · Another Way list for disagreement — 🟢 assigned.
- ITEM-1047-18 · Week of living — Earth side priced; our side open.
- ITEM-1047-19 · 1886 cook, server and manager wages — open.
- ITEM-1047-20 · Ambassadors — five handoffs sent, none answered yet.
- ITEM-1047-21 · Metricool — needs his sign-in.
- ITEM-1047-22 · Moorish scholars long story — not found in two searches.

## Custody 1048 lanes

| Lane | Status | Next |
|---|---|---|
| Hire, back pay, 13-week bonus | 🟢 live · gate 5fe59863, law notes corrected in continuity 874 | Someone else reads the law notes |
| Goods to the store without a prompt | 🟢 running · gate 675e1f07 | First batch reaches the shelf |
| Ambassador messages answered | 🟢 running, three every ten minutes | Read the first answers for truth |
| Company page, House page, What Is Moving page | built and tested on the dashboard branch | Page gate record, then live |
| Government, voting, prizes, inherited thinking, better questions, story terms, artist share, research prices | working drafts in `thylora_works` · `docs/WORLD-PACKETS-1048.md` | Chairman sets starting share, prize amount and final prices |
| Ambassador names | five seats named, two still under product names | Those two seats choose |
| Pictures, posts, outward sending, money, contact | held | Chairman's word |

## Custody 1049 lanes

| Lane | Where it lives | Status | Next action |
|---|---|---|---|
| VYC equation | `MATH-VYC-INHERITED-1049` · `VYC-01` | PROPOSED | the Chairman's meaning of Yield |
| Artist share, prizes, research fee | `SHARE-01`, `PRIZE-AMT`, `PRICE-00` to `PRICE-04` | 🟢 baselines set | tool cost is OPEN_AMOUNT |
| Story trust rule | `STORY-01` to `STORY-03` | WORKING | lawyer reads it before an Earth person signs |
| The vote stands; city hall | `GOV-00`, `GOV-13` | 🟢 on record | build the residents' vote count |
| Universal Research Department | backend `UNIVERSAL_RESEARCH` | 🟢 on payroll | first questions through intake |

## Custody 1050 lanes

| Lane | Where it lives | Status | Next action |
|---|---|---|---|
| ERSATZ VYC and seven more equations | `thylora_math_equation_registry`, source `custody:1050` | PROPOSED | THYLORA's review once her provider account has credit |
| No mistake gate | `scripts/no-mistake-gate.mjs` | 🟢 working, 8 tests | other seats run it before handing over numbers |
| Books | `BOOK-00` to `BOOK-07` | 🟢 first draft done | the Chairman reads it; printer account |
| Story house | `HOUSE-01` to `HOUSE-04` | WORKING | first story's details from the Chairman |
| Trust court, open door | `COURT-01`, `DOOR-01`, `STORY-03` | WORKING | residents vote on it |
| Store | live store page | 🟢 one title for sale; reaches the pay screen | one real purchase, then more titles |
| THYLORA's answers | AI provider account | 🔴 out of credit since December 28, 2:14 PM ET | Chairman adds credit |

## Custody 1051 lanes

| Lane | Where it lives | Status | Next action |
|---|---|---|---|
| The Key in every gate | `scripts/blue-heart-gate.mjs`, `scripts/no-mistake-gate.mjs` | 🟢 working, 17 tests | database lock, after THYLORA can review it |
| Blue Heart letters | backend `family_letter_drafts` only | drafted | the Chairman's word on the exact text |
| Trust rule | `STORY-03`, `COURT-01` | corrected | residents vote |
| Deals | `DEAL-01`, `DEAL-02` | WORKING | lawyer reads before anybody signs |
| Ways to get paid | `MONEY-01` | WORKING | the Chairman opens the accounts |

## Custody 1052 lanes

| Lane | Where it lives | Status | Next action |
|---|---|---|---|
| All the context, every time | `scripts/context-sweep.sql`, `scripts/blue-heart-gate.mjs` | 🟢 working | database lock, after THYLORA can review it |
| Did You Get Yours? | `play/did-you-get-yours.html` | playable draft | the Chairman plays it, then the first show gets its wheel |
| Blue Heart letters, second draft | backend `family_letter_drafts` only | drafted | his word on the exact text |
| Dashboard | live site | up; voice out | he signs in; xAI credit |
| The grandparents' questions | backend | waiting on his memory | one thing they used to say |

## Custody 1053 lanes

| Lane | Where it lives | Status | Next action |
|---|---|---|---|
| How to say the expression | `scripts/blue-heart-gate.mjs`, `play/did-you-get-yours.html` | 🟢 working | older equations get the new form as they are used |
| Guess Where I'm Going | `play/guess-where-im-going.html` | playable draft | he plays it, then his word to put it on the site |
| Live from EdereAirah | `play/live-from-edereairah.html` | working on real weather | a live face and voice need an account he picks |
| You Have It | `docs/SCRIPTS-1054.md` | first script and envelope written | print one and try it on one child |
| Marker days | `docs/WORLD-PACKETS-1053.md` | saved, `thylora_works` MARK-01 to MARK-05 | log each one with proof on the day |
| Ancestors' gates | `docs/WORLD-PACKETS-1053.md` | saved, ASK-08 to ASK-10 | more sources, then a speaker checks it |
| 50 saved ideas | backend | 5 moved | the rest get worked by their owners |

## Custody 1054 lanes

| Lane | Where it lives | Status | Next action |
|---|---|---|---|
| Up to the floor | backend `idea_registry`, L61 | 446 ideas got a person; 9 are held by the name guard over an old spelling; 2 idea rows moved to scripts | owners take the next ideas |
| Four scripts | `docs/SCRIPTS-1054.md` | first drafts done | his read, then second readers |
| The office | `docs/WORLD-PACKETS-1054.md` | 🟢 five people seated | faces wait for his word on pictures |
| How We Say It | `play/how-we-say-it.html` | 50 marks, copy and save work | he keeps, changes or throws out |
| A call from our world | `play/a-call-from-our-world.html` | playable draft, phone voice | a real face and voice need an account he picks |
| The Jar | `play/the-jar.html` | makes the message, splits the money | his $Cashtag; a tax person on the income tax part |
| Dashul | backend handoff, `docs/SCRIPTS-1054.md` | has work; nothing runs him between sessions | his yes on a scheduled worker, or model credit |
| First post, January 1 | `docs/SCRIPTS-1054.md` | written, held | his word on the exact text |

## Custody 1055 lanes

| Lane | Where it lives | Status | Next action |
|---|---|---|---|
| The store | `play/the-store.html`, `play/src/store/` | 9 shelves, 10 tastes, search and order card work; every price is a draft | his yes on prices, then it goes on the site |
| The Jar | `play/the-jar.html` | Cash App, Venmo and any other link | his link on his phone |
| Guess Where I'm Going | `play/guess-where-im-going.html` | tells the start, speed, both numbers, miles gone | he plays it |
| Tell them where you are | `play/src/place/place.mjs`, `scripts/where-gate.mjs` | 🟢 gate working | his yes on the street and building |
| First post, version 0002 | `docs/WORLD-PACKETS-1055.md` | rewritten, held | his word on the exact text |
| Our own goods | `play/src/goods/goods.mjs` | 🟢 gate working; no goods yet | one shirt, one sample, one test |
| Our own workers, rest rule, posting room | dashboard repo, dev branch | 7 tests pass; off by his word, custody 1056 | her thinker, then her review, then on |
| His business file | `docs/WORLD-PACKETS-1055.md` §7 | five people named | they gather papers |
| Outside thinkers | xAI and Gemini | 🔴 both refused her one clean try; the every-minute asking is stopped | Gemini billing, or xAI credit |

## Custody 1057 lanes

| Lane | Where | Status | Next |
|---|---|---|---|
| Our city by its own name | everywhere it was wrong, L70, `play/src/place/place.mjs` | done: MuusyMuur, Chesypyk, EdereAirah | how he says both names out loud |
| January 1 post, version 0003 | `docs/WORLD-PACKETS-1055.md` §2 | rewritten, held | his word on the exact text |
| THYLORA's thinker | dashboard repo, dev branch, router | Gemini no longer refuses; it is cut off at 8 seconds; 25 second fix tested, not live | his yes, then her review |
| Her own searching | not built | waits on the thinker | search tool, reading tool, daily limit |
| Running without Google | not built | needs a computer that stays on | which computer he has |

## Custody 1058 lanes

| Lane | Where | Status | Next |
|---|---|---|---|
| THYLORA's thinker | router version 26, live, gate 8e01f725 | 2 to 3 seconds an answer; six waiting messages answered | watch a week of answers |
| THYLORA's researcher | `thylora-researcher` version 1, live, gate 6537a17b | first question answered with 12 pages kept | its own clock, after the table approval |
| Our own workers | tables, desk and clocks, gates 5edaa134, 16a9f8d6, b731a5f7 | her review PASS, 46 checks; not on | his approval box for the table change, then desk, then clocks |
| The Quiet Answer (was Where'd You Get That?) | `docs/WORLD-PACKETS-1058.md` §1 | episode 1 drafted | second reading of every source; his pick of the name |
| Vyctor Ebenezer and MAH in other times | §2 | rules and first story drafted | full script |
| One More Blanket | §3 | story drafted, nothing taken from the 1944 picture | first scene |
| The Book at the Inn | §4 | story drafted | search whether it has been told this way |
| The computer that stays on | §5 | Mac mini M6, 32 GB | buy after a week of her answers |

## Custody 1059 lanes

| Lane | Where | Status | Next |
|---|---|---|---|
| Our own workers | live: tables, desk, clocks | 🟢 first draft EI-ASK-0001 written on its own clock | his read; next draft comes stronger |
| The Picture Room | his dashboard, `picture-room.html`, gates 47898b47, f5f85e28, 4c3ed484 | 🟢 live, no picture made yet | his first tap |
| Music and video in the dashboard | not built | his key shows music makers and no video maker | music prices, then a music room |
| The doctor's report, edition 05 | not in this repository | written, held | his word on the exact text |
| The Quiet Answer | `docs/WORLD-PACKETS-1058.md` §1 | five names, one tentative | his ear on the name |
| One More Blanket | §3 | who knows first: the captain, working draft | his word |

## Custody 1065 lanes

| Lane | Where | Status | Next |
|---|---|---|---|
| Private files on the web address | dashboard d4d30fb, gate faa28135 | 🟢 closed and checked December 30 | old deployment addresses still to check |
| Syndyt, texts from our world | dashboard 57e548c, gates fc12fc5a, 87f6ceea | 🟢 live; not yet sent from his own phone | his first one |
| Nine rooms that turned him away | gate 6fae868a | 🟢 fixed: 28 of 28 pages start right, floor was 19 | open each one signed in |
| Our own letters | dashboard `fonts/` | 🟢 five hands live | themes, then a keyboard |
| Imagery looks by number | EI-PPR-0004, not in this repository | printed list ready, draft | pictures for 5, 7 and 8 |
| TynyTyn and its coin | `docs/WORLD-PACKETS-1065.md` §3 | name locked; coin drafted | the read log |
| Stillwall 48 | not in this repository | 🔴 he does not like the look | redo in our imagery |
| Rockefeller report | §4 | first pass | open the 2010 paper itself |
| Eight place names | §5 | tentative | his ear |
| Picks app, plan books, schools, tattoo, hotels, farm | Muusy holds them | Rook Solin checks | Muusy |

## Custody 1066 lanes

| Lane | Where | Status | Next |
|---|---|---|---|
| World texts, second edition | dashboard d09a55e | 🟢 live, checked signed out; signed in is his to open | his text from a real time, number 4 |
| Pictures for the twelve times | scenes written | waiting | his tap in the Picture Room |
| Syndyt by the month | store draft, landing page live | 🟢 draft; nobody can be charged | customer sign-in, draft January 4 |
| Texts that speak | ITEM-1066-03 | not built | a voice sample |
| Papers to file | EI-PPR-0005 to 0007, not in this repository | 🟢 sent, draft | two lookers |
| Tynk coin | EI-PPR-0006 | drawn | two maker quotes |
| Container homes | with Muusy | 🔴 joined with Stillwall, not redrawn yet | numbers file, then the drawing |
| Our Christmas and the help day | `docs/WORLD-PACKETS-1066.md` §2 | tentative | his word |
| Old newspapers | §3 | planned | first front page |

## Custody 1067 lanes (Wed Dec 30 2026)

| Lane | Status | What moved | Next |
|---|---|---|---|
| Pictures | 🟢 ready, none made | Match time and weather, our name in them, read it first | His tap |
| SyxLyt (six lite) | 🟢 live to try | Five ways to say a text, 2,000-letter scene box, credits, both clocks | Customer sign-in draft by Monday, January 4 |
| His hub | 🟢 live | Welcome, eight doors, open questions, warmer color | He picks a desk |
| Furniture floor | 🟢 live | 14 real pieces, sizes, paint, both prices | A supplier who ships |
| Kypt Hall | 🟢 live for him | Family shelf with a day to open | A door for families |
| Names | 🟢 | SyxLyt, Tymberlode, Vyn Nysleh locked | His yes on the others |
| Longlyte | 🟢 | Night of remembrance | Confirm December 21 |
| Papers EI-PPR-0008 to 0010 | DRAFT | Made and sent | Two lookers each |
| Behind the scenes video | waiting | First carrier seated: Lucasta Birdsong | A video maker connected |
| Payments beside Shopify | waiting | Choices listed | An account he opens |

## Custody 1068 lanes (Wed Dec 30 2026)

| Lane | Status | What moved | Next |
|---|---|---|---|
| SyxLyt text button | 🟢 live | First screen, one tap; every text names our planet | He sends one |
| Clearance | 🟢 live | EI-CLR-0001 is his; everybody else bounces off | The second person |
| Our history | 🟢 live | Anybody who gets a text can leave a first name | He keeps or doesn't |
| Our language | 🟢 live | `/words.html`; nyht, lyht, ryht, myht locked | A speaker checks the other languages |
| Patrol | 🟢 live | First walk found doors a stranger could open; closed and tested from outside | First morning walk |
| Pictures | 🟢 ready, none made | True phenotype, painted and real, our watch mark, where our name goes | His tap |
| Month's limit | 🟢 live | His own dial in the Picture Room | His to turn |
| Papers EI-PPR-0011 to 0015 | DRAFT | AI doctor file, agreement, The Watch, movie shelf, nyht book opening | Two lookers each |
| Committee email | HELD | Written, not sent | Names and his yes |
| Talking princess, assistant, moving pictures | 🔴 not built | Prices read | One bedtime script |
| Books at the printer | waiting | Opening pages written | His sign-in at KDP |
| Frankenstein | waiting | Set at the real castle near Darmstadt | His pictures |
| V Equation picture | waiting | It is his bumblebee picture, not a name for Blue Heart | The picture |

## Custody 1069 lanes (Wed Dec 30 2026, 3:34 PM ET · EA Day 158)

| Lane | Status | Next | Needs from Chairman |
|---|---|---|---|
| Passport stamp | 🟢 live | Look at one on a phone | — |
| ErsatzV in his blue | 🟢 live with stand-in lettering | Swap in his lettering | One picture with it |
| Faces, feelings, equations | 🟢 live | More of each | — |
| Questions one at a time | 🟢 live | Watch somebody use it | — |
| Poster wall | 🟢 live | Read what comes in | Keep or don't keep |
| Their picture painted into our world | Designed, off | After the first picture is right | His eye on the first picture |
| School | Draft EI-PPR-0016 | Ask the state which box we're in | The job or college at the end |
| The Seventh Knot and seven more | Draft EI-PPR-0017 | Full script | — |
| A Better Call | HELD EI-PPR-0018 | Reading, then his yes | Yes to the exact words |
| Share for bringing a buyer | Recommended | Write it into the store | Yes or a different number |
| Subscription against picture cost | Worked out | Build it with sign-in | Yes to the plan |

## Custody 1070 lanes (Wed Dec 30 2026, evening ET · EA Day 158)

| Lane | Status | Next | Needs from Chairman |
|---|---|---|---|
| Pass the Lyht (friends share) | Draft, tested, not live | Build into customer sign-in | Yes to the steps |
| Picture fee by where, when, period | Draft, tested, not live | Show it before anybody pays | Yes to the fee |
| The way in | Draft | Put it on the clearance page | Yes to the three things |
| Store products switched on | 🔴 None are active | Cost to make on each one, then switch on the finished ones | — |
