# Path Against Heaven | Claude Code implementation checklist

Repository: https://github.com/ThatRandomGuy-lab/path-against-heaven  
Planning basis: external static review of the December 2026 project snapshot. No runtime reproduction or current-branch verification accompanies this document.

## Start here

Paste this into Claude Code from the repository root after copying this file there.

> Read Path-Against-Heaven-Claude-Code.md and the applicable repository instructions. Execute Phase 1 only, starting with 1.0. Verify each suspected defect against the current checkout. Add a failing test before each confirmed fix, implement the smallest compatible change, rerun tests, and update this checklist with evidence. Continue through independent Phase 1 items if one is blocked. Preserve my changes and saves. Report the diff, test results, unresolved decisions and next task. Stop before Phase 2. Do not push, publish, spend credits or start an unrelated rewrite.

For later sessions replace “Phase 1 only, starting with 1.0” with the selected phase and first unfinished ID. Resume from the evidence log. Keep the final stop instruction consistent with the selected phase.

| Phase | Deliverable | Exit condition |
|---|---|---|
| 1 · P0 | Correct simulation and recoverable saves | Reproductions resolved or ruled out, migration and integrated tests recorded |
| 2 · P1 | Believable people and relationships | Pursuit, rumours and social choices follow observable information |
| 3 · P0/P1 | Playable first hour | A new player can reach a meaningful milestone and explain their choices |
| 4 · P1/P2 | Economy, history and generations | One connected regional crisis and succession survive reload |
| 5 · P1 | Release candidate evaluation | Tested build, measured performance and external feedback |
| Backlog · P3 | Expansion options | Separate owner decision after the core loop works |

P0 protects progress, correctness or the ability to evaluate gameplay. P1 supports the first release. P2 adds depth. P3 stays out of the active scope. Phase 3 combat and sound are urgent for the playable demo, separate from Phase 1 correctness fixes.

## Evidence and working rules

The previous review inspected selected functions in six scripts under `project/scripts/core/`. Function names below are search anchors. Other sections use PROGRESS.md, ROADMAP.md, design notes and earlier screenshots. Treat them as design proposals or playtest questions. Existing features may already satisfy them. Do not implement duplicates.

- [ ] Read AGENTS.md, applicable nested guidance, PROGRESS.md, ROADMAP.md and relevant DESIGN documents. Resolve conflicts with current code and record which intended behavior needs owner input.
- [ ] Use a separate working branch when appropriate. Capture the initial revision and dirty files. Leave unrelated changes intact. Use disposable test saves in an isolated user directory. Never migrate the player's only save in place.
- [ ] Prefer existing tests, utilities, data conventions and the project's Godot wrapper. Discover commands locally. Record actual commands and exit status. Do not assume a command succeeded because it printed a summary.
- [ ] Work in small reviewable changes. Pair every persistent field with defaults, serialization, migration and round-trip coverage. Test the normal gameplay caller as well as the helper.
- [ ] Mark [x] only with evidence. Label an item already satisfied, fixed, deferred, blocked or awaiting playtest. Keep deferred and blocked boxes open. A missing runtime means unverified.
- [ ] Preserve offline operation, action-driven time, clickable towns, dedicated arenas, optional narrative and existing content safeguards. Keep paid generation, distribution and major scope changes out of this handoff.

## Phase 1 — Critical correctness and save safety

### 1.0 Establish a baseline

- [x] Record branch, revision, engine version, platform, test runner and export target. Run the unmodified relevant suites, then the full baseline where available.
- [x] Recheck the old report of 52/54 suites at d5354b1. Investigate the historical unknown mood in nights.ink and test_crowd timing separately. Later work may have addressed both. Record original and current budgets and rerun performance tests under comparable load.
- [x] Create reusable fixtures for a seeded world, two save slots, a rival, a patient cultivator and a successor. Capture day, goal, timer, target, injury, realm, layer, progress, money and cause of each transition.

**Pass** — A second run with the same fixture reproduces the baseline. Separate existing failures from regressions introduced by this work.

### 1.1 Revenge timer and cancellation

**Source hypothesis** — In souls.gd, _live decrements goal.left but _revenge sets it back to 2 on the player branch. Trace _choose, Bonds.wants_revenge, make_peace, event resolution and every external goal reset. An external encounter may already end some pursuits.

- [ ] Reproduce with a healthy hostile NPC targeting the player. Prevent the encounter from resolving for 24 monthly ticks. Log goal selection separately from execution so a legitimate repeat decision is visible.
- [ ] Initialize duration once on entry. Define whether the entry month counts. Revalidate target, current grievance, injury and ability to pursue before movement or slander.
- [ ] Clear stale targets on reconciliation, death, succession or loss of eligibility. Permit deliberate persistence following reevaluation. Add exhaustion or a cooldown only if needed for balance.
- [ ] Test player and NPC targets, missing IDs, peace mid-pursuit, severe injury, save/load during pursuit and a resolved encounter.

**Pass** — A finite pursuit reaches a decision point within its configured duration. A reconciled NPC cannot continue the old pursuit. A new valid grudge can trigger a new pursuit.

### 1.2 Patient Qi Condensation progression

**Source hypothesis** — wishes can delay Foundation above layer 10. _train caps progress at 1.0 and is_great plus _rise can route every advancement from layer 10 into Foundation. Check all callers and the player's quality rules first.

- [ ] Start a young, healthy layer-10 NPC with full progress, a pill, more than 30 years left and a temperament targeting layer 13. Verify whether ordinary advancement is reachable without external intervention.
- [ ] Separate “may attempt Foundation” from “chooses Foundation now.” Represent the chosen advancement explicitly through selection, cost, success and failure. Reuse the existing maximum layer and quality thresholds.
- [ ] Permit further legal minor advancement without consuming a Foundation pill. Reevaluate preferred quality under lifespan pressure, injuries and changed resources.
- [ ] Sweep layers 9–15, every root tier, impatient and patient profiles, missing pills, repeated failures and imminent old age. Include a save at full progress.
- [ ] Instrument prolonged full progress with the blocking reason. Exclude terminal realms and deliberate waiting from false alarms.

**Pass** — A controlled successful path reaches 11, 12 and 13 before attempting Foundation. Rushing from 10 remains possible. No character exceeds the legal cap or pays twice.

### 1.3 Breakthrough odds and resource spending

**Source observation** — _break can calculate 0.08 + (3 − 5) × 0.07 = −0.06 for realm 3, root tier 5 with no bonuses. Forced attempts subtract another 0.15. Check which combinations are reachable in generated and inherited lives.

- [ ] Extract or reuse a side-effect-free evaluation returning eligibility, modifiers, effective chance, risk and cost. Run it before consuming a pill or stones.
- [ ] Preserve intended barriers. Clamp valid probabilities to [0,1]. For zero chance, expose the reason and a route to improve it. Do not silently add a universal success floor.
- [ ] Decide separately whether desperate forced attempts can proceed at zero chance. Preserve documented behavior and flag ambiguous policy. Check minor-failure bookkeeping against its formula.
- [ ] Test extreme roots, every supported realm, layers, luck, star bonuses, forced attempts, exact zero and one, insufficient funds, injury, death and successful promotion.

**Pass** — No invalid roll, hidden mandatory payment for an ineligible action or repeated futile purchase. The AI, preview and resolver agree wherever they share rules.

### 1.4 Save integrity and migration (C12–C14)

**Source risks** — save_system.gd uses temporary replacement. load_slot returns an empty dictionary for both absent and malformed input. migrate indexes a version table. Inspect callers, existing set_aside behavior and current schema before editing.

- [ ] Distinguish missing, unreadable, malformed, invalid schema, unsupported future version and failed migration. Preserve existing callers through a compatible wrapper if needed. Never autosave a blank replacement after a load failure.
- [ ] Validate decoded types and required fields. Guard missing migration steps, non-advancing versions, bad return types and newer saves. Migrate a copy. Respect intentionally unsupported historical formats.
- [ ] Write a temporary file, check write status, close and validate it before replacing the primary. Keep a separate validated last-known-good backup. Preserve the primary on failed replacement. Verify actual Windows behavior.
- [ ] Provide recovery choices with dates and slot identity. Keep corrupt originals for diagnosis. Avoid automatic destructive restoration.
- [ ] Test missing and truncated files, valid JSON with wrong structure, failed write/rename, interrupted replacement, backup recovery, unsupported versions and each supported migration chain twice.

**Pass** — After each simulated interruption at least one previously valid save remains recoverable if one existed. A future-version file remains byte-for-byte unchanged. The UI explains the failure.

### 1.5 World seed and save isolation (C04, C15)

**Source risks** — Souls.dice uses hero name and birth date. Several sect definitions and caches are static. A protagonist change can shift unrelated random streams. Static storage alone does not prove leakage.

- [ ] Compare equivalent simulations with only a cosmetic rename changed. Inspect all seeds used for social events, sects, crafting and combat. Distinguish desired heir consequences from accidental reseeding.
- [ ] Persist an immutable world seed before population creation. Use stable subsystem, entity and tick keys. Preserve old deterministic behavior where feasible by retaining legacy seed inputs or versioning the random stream. Document any unavoidable discontinuity.
- [ ] Follow state, in_order, living, OwnSect.sync, SECTS, _all, _at, _learn and _pay. Scope mutable state to its world or invalidate it reliably on load, succession and reset.
- [ ] Load A → B → A in one process using worlds with identical population counts but different names, sects and members. Compare with fresh-process loads. Test death, deletion and replacement with unchanged list size.
- [ ] Compare uninterrupted and save/reload runs over 120 months. Normalize timestamps, irrelevant ordering and transient caches. Compare canonical world data and first divergent event.

**Pass** — No cross-slot members, wages or sects. The world seed survives child, disciple and stranger succession. Unrelated random draws remain stable under identical inputs.

### 1.6 Integration gate

- [ ] Run targeted regressions and the entire available suite on the final combined checkout. Test new game → cultivation → encounter → save → reload → succession → save → reload. Verify late chapter requirements are reachable.
- [ ] Preserve age, kinship, guardianship, consent and optional-content restrictions across saves, identity changes and generations. Test boundary ages and disabled settings. Fail closed on missing eligibility data.
- [ ] Record every unresolved P0, exact failure and rollback procedure. Stop after the Phase 1 report. Do not mark the phase passed with unverified critical behavior.

## Phase 2 — Believable people

Start with one rival, one friend and one master in Qinghe. Use the existing utility AI. Keep detailed histories sparse for distant characters. Avoid requiring a live language model.

### 2.1 Travel, knowledge and rumours (C01, C07)

- [ ] Trace Souls._go, _travel, _revenge, _live and Party.follow. Immediate location assignments can bypass distance. Add origin, destination, departure, arrival, purpose and interrupted travel. Reuse the player map's distances, hazards and realm mobility. Preserve explicit teleportation abilities.
- [ ] Replace pursuit access to q.loc and the player's true location with last sighting, learned date, witness, confidence and expiry. An NPC may investigate a tavern, seek a sect contact, follow a trail or give up. Charge time and costs.
- [ ] Extend Deeds.add/month and the existing town-to-town rumour graph. Separate witnessed facts from hearsay, exaggeration and false blame. Allow correction and investigation. Concealment, disguises and spiritual tracking must respect ability limits.
- [ ] Allow temporary stays for work, healing, study and visits. Do not send an NPC home through an unconditional location reset. Handle unreachable, destroyed or unsafe destinations.

**Pass** — Move the player secretly after a public sighting. A pursuer goes to the old location first unless they gain fresh evidence. Save mid-journey. Reload preserves arrival time, and the traveller cannot act in both places.

### 2.2 Goals and social encounters (C02, C03, C05, C06)

- [ ] Add one durable ambition, a current plan and a reason for the chosen action. Start with a cultivator saving for a pill, seeking ingredients, approaching an alchemist and reconsidering after failure.
- [ ] Use personality, principles, resource reserves, risk, relationships and expected reward. Give immediate survival precedence over ordinary score noise. Keep ±15 variation only where it cannot accidentally override hard constraints.
- [ ] Allow retreat, negotiation, protection, surrender and temporary alliances. Support grief, fear, anger and confidence as temporary modifiers. Reserve lasting personality shifts for significant events.
- [ ] Give elders opportunities to retire, teach or recruit. Add occupational routines, personal possessions, secrets and longer schemes only after the first plan works.
- [ ] In here/_near_you, the known-person bonus exceeds the random range. Reserve discovery opportunities in the 12 visible slots while retaining access to important contacts. Test a crowded sect with 20 acquaintances and 10 strangers.
- [ ] In _meetings, maxi(2, size / 9) controls attempts, despite a comment suggesting an upper bound. Decide the desired density. Weight pairs by shared activity, occupation and prior ties. Measure attempts separately from successful unique encounters.

**Pass** — Under a fixed scenario, the cautious cultivator protects savings, a desperate one accepts a justified risk, and either interrupts the plan for severe injury. Unknown visitors surface in a crowded town.

### 2.3 Memory, trust and reconciliation (C08–C10)

- [ ] Replace positional memory access incrementally with named accessors. Retain event ID, subject, occurrence and learning dates, place, source, witness status, confidence, impact, importance and resolution where needed.
- [ ] Prototype directional affection, trust, respect and fear. Derive gratitude, resentment, familiarity and loyalty from existing records before adding persistent fields. Store active pairs only. A rival can respect the player while distrusting them.
- [ ] In Bonds.give, distinguish repeated gifts from unrelated favour memories in the 180-day window. Test rescue followed by a gift, repeated payments, a suspicious recipient and refusal without losing money.
- [ ] Make public humiliation, private insults, life debts and betrayal have distinct witnesses and consequences. Allow forgiveness without deleting the history. Let friends introduce contacts, rivals compete over resources and companions object to decisions.
- [ ] Compare Bonds.opinion and Legacy._move_memories. The latter sums raw historical values while opinion applies fading. Reuse effective memory weights at succession, excluding first impressions. Preserve permanent memories.
- [ ] Review shared 40% goodwill for child and disciple against different grudge factors. Decide based on prior acquaintance and actual kinship knowledge. Preserve the heir's own friendships and prevent double counting.

**Pass** — Compare a recent favour, a decades-old favour and an enduring grievance across all succession routes. No inherited goodwill from an unrelated forgotten interaction. A false accusation can be corrected without changing the underlying world fact.

## Phase 3 — A first hour worth replaying

Treat timing as a playtest hypothesis. Earlier notes reported roughly 22–31 minutes to Foundation in focused simulations versus 133–153 with content. Reproduce on the current build. Measure actual player time separately from simulated years.

### 3.1 Opening, pacing and cultivation

- [ ] Test Story Life and Free Life, fast character creation, optional prologue, fate rerolls and an understandable incentive to accept a roll. Let sandbox players encounter the story through a rumour later.
- [ ] Aim for a personal choice within 10 minutes, a first art and memorable acquaintance by 20, a dangerous encounter by 35, a sect or independent-path decision by 50 and meaningful breakthrough preparation by 60. Preserve slower exploration.
- [ ] Measure time spent reading, navigating, repeating duties, fighting and waiting. Investigate the earlier estimate of roughly an hour on sect tasks. Remove repetitive errands before increasing cultivation speed.
- [ ] Make weak roots viable through alternate methods, mentorship, crafts and locations. Show estimated years, Qi density, pill tolerance, injury effects, prerequisites and the long-term cost of rushing.
- [ ] Differentiate steady, forced and insight-focused cultivation. Test method restrictions, forbidden shortcuts, recovery, Foundation grades, Golden Core quality and bottlenecks. Let observation, sacrifice or practical mastery provide insight.
- [ ] Give each shipped realm a visible consequence. Qi brings perception, Foundation changes travel, Core brings regional influence, Nascent Soul changes spiritual reach and faction expectations. Keep higher-realm concepts in the backlog.
- [ ] Before seclusion show missed deadlines, ageing and risks. Allow interruption. Afterward lead with personal news and actionable follow-ups, then aggregate statistics.
- [ ] Build one heart-demon trial from an unresolved promise, abandoned friend, lost mentor or fear of death. Offer a neutral fallback and handle missing characters. Scale tribulation mechanics with method and realm.

**Pass** — Players can explain the trade-off between waiting and rushing. A weak-root wanderer and a sect disciple both reach viable advancement paths. The trial references something that actually happened.

### 3.2 Combat, enemy AI and automation

These are playtest requirements. The earlier audit did not execute combat or verify the complete combat code.

- [ ] Inspect combat_world.gd, actor.gd, brain2d.gd, arts.gd, bullets.gd, combat_hud.gd and rig animation code. Trace input → wind-up → cost → hit → recovery. Test cancellation and interrupted-art Qi refunds exactly once.
- [ ] Start with three distinct strategies. Sword rewards precision and movement, body cultivation rewards close-range commitment, formation play rewards positioning. Test each against mobile and durable enemies.
- [ ] Later distinguish saber momentum, fire zones, water redirection, lightning bursts, poison attrition, talisman preparation, beast coordination, illusions and demonic sacrifice. Avoid cosmetic-only variants.
- [ ] Coordinate feet, torso, turns, strikes, sleeves, hair, weapon sockets and recovery. Check clipping and pose continuity on both facings. Use hit reactions, brief hit-stop and synchronized sound without changing deterministic combat outcomes.
- [ ] Make danger readable under maximum effects. Give bosses recognizable patterns, phase changes and counterplay. Use terrain, Qi management, injuries and realm pressure to change decisions. Allow appropriate retreat or surrender.
- [ ] Carry world identity, realm, injuries, equipment and allies into combat and back. Check sparring, escape, victory, defeat, loot and post-fight grudges for duplicate consequences.
- [ ] Give automation conservative, balanced, aggressive, survival and custom policies. Respect perception, reaction delays, consumable limits and manual overrides. Check tribulation dodging, ultimate timing and hotkeys during auto mode.

**Pass** — Compare manual and automated runs with identical builds and encounters. Record damage, time, resources, avoidable hits and escapes. Testers identify threats and explain why they lost. Keep accessibility assists available.

### 3.3 Places, portraits and exploration

- [ ] Compare current renders with DESIGN/shots/kit/qinghe_city.jpg, portraits_l2.jpg and DESIGN/shots/faces_scene.jpg. Earlier samples showed flat layers, similar faces and dense text. Verify newer repaints before spending time on replacements.
- [ ] Keep clickable locations. Pilot Willow Ferry, Qinghe East Market, Qingxu Sect and one arena. Establish shared lighting direction, scale, outlines, palette, ground shadows, depth, Chinese signage and legibility.
- [ ] Add reusable lanterns, smoke, doors, carts, stalls, passers-by and layered ambient movement. Use day, dusk, night, weather and seasonal variants where gameplay time supports them. Link closures, merchant absence and visible damage to state.
- [ ] Vary jawlines, eyes, brows, noses, posture, hairstyles, accessories and occupational clothing. Show age gradually, and ensure the creator, dialogue portrait, inventory and fighter agree on identity and attire.
- [ ] Give story characters unique silhouettes, companions distinctive expressions, leaders recognizable regalia, recurring NPCs curated combinations and background crowds inexpensive variants. Standardize icons and effects by importance.
- [ ] Test rumour-based discoveries, perception-gated caves, temporary secret realms, regional herbs, dangerous routes, competing explorers, old battle sites and abandoned residences. Let old maps become outdated with fair hints.

**Pass** — A returning player recognizes a changed shop, can discover why it changed and can find a substitute. Test portrait recognition without names and review actual game-size captures.

### 3.4 Interface, narrative and audio

- [ ] Keep realm, age, time, location, injury and urgent deadlines visible. Separate urgent notices from the chronicle. Preview time costs, attribute sources, equipment differences, locked requirements and irreversible choices.
- [ ] Link NPC names to profiles and quest destinations to the map. Show last known location with date, known techniques, relationship language, recent shared memories and relevant actions. Add pins, filters, journal search, encyclopedia and dialogue history. Keep hidden facts private.
- [ ] Test consistent keyboard navigation, focus, shortcuts and fewer redundant confirmations. Check large text at 100/140/168/190%, normal and wide windows, long names, color-independent warnings, contrast, shake, flash and effect controls.
- [ ] Give Ink dialogue context from verified relationship, age, status, knowledge and world events. Use concise routine exchanges and longer pivotal scenes. Trim repeated expressions and explanations. Let questions, promises, betrayal and previous appearance changes affect later conversations.
- [ ] Write the same pill request for an elder, rival, merchant and indebted friend. A quoted shortage must match current prices. Giving a pill must deduct actual stock once. Test absent, dead, hostile and unknown speakers and interrupted events.
- [ ] Check current audio assets and licenses. Prioritize UI confirmation, impacts, misses, casting, movement, Qi circulation and breakthrough cues. Then add towns, forests, sect bells, storms, death, character themes and realm ambience.
- [ ] Crossfade locations, vary repeated cues, limit simultaneous effects, offer separate volume buses and preserve visual equivalents for essential sounds. Use silence deliberately.

**Pass** — A new player can locate a person, understand a blocked action, travel, fight and resume a save without coaching. Review muted, reduced-motion and large-text runs separately.

## Phase 4 — A connected world across generations

### 4.1 Economy and environmental consequences

- [ ] Inspect prices.gd, goods.gd, nature.gd, craft.gd and auction.gd together. Prices.sold decays selling pressure and note_sale records the latest total. Test bulk versus split sales at different dates. Decide how quickly the market should recover.
- [ ] Pilot one chain from herbs and beast cores to an alchemist, shop and breakthrough candidate. Consume actual inputs, track stock, price and demand, and prevent double-counting existing abstract supply.
- [ ] Extend to mining, smiths, weapon quality and merchant transport. Make routes, risk, commissions and regional shortages matter. Give bidders real budgets and competing goals. Track item ownership and craftsman reputation.
- [ ] Record currency created by NPC earning, treasure and rewards, transferred through trade, and removed by costs. Check repeated resale, crafting and reward loops. Track wealth concentration and high-realm demand over centuries.
- [ ] Pilot a beast attack reducing mine output. Ore becomes scarce, equipment prices rise, a sect offers a funded commission, hunters respond, and the settlement recovers or declines. Run intervention and no-intervention branches.
- [ ] Add migration, prosperity, local danger, depletion, regrowth, disasters, spiritual veins, visible damage and reconstruction gradually. Require each new consequence to have a cause and an observable signal.

**Pass** — The player can trace a shortage to its cause through prices, dialogue and the commission. Inventory and treasury changes reconcile. Reloading cannot duplicate rewards.

### 4.2 Sect life and politics

- [ ] Complete Qingxu mentorship first. Masters select pupils for their own reasons, offer advice or help, request service and leave meaningful inheritances. Disciples can disagree, compete, leave or eventually teach.
- [ ] Tie allowances and missions to finances, training access to trust and promotion to contribution, ability and relationships. Communicate reasons for rejection, discipline and preference.
- [ ] Test missing-member investigations, contested leadership, master death, rival invitations, betrayal and departure. Preserve consequences for dependants and surviving friends.
- [ ] Differentiate Qingxu discipline, Xuanji research and formations, Xuesha competition and dangerous methods, and independent trade and mobility. Confirm these proposed identities against canon.
- [ ] Let recruitment reflect finances and vacancies. Prototype decline, merger or disappearance only after resolving quests, assets, leadership, travel and surviving members.

**Pass** — The same shortage produces different choices for a disciple and a wanderer. A master's death changes at least one opportunity without blocking all progression.

### 4.3 History, inheritance and identity (C11)

- [ ] Separate bounded rumour storage from durable history. Deeds.add removes oldest entries at capacity. Preserve major causes, witnesses, former names, locations and outcomes in a compact archive. Test eviction with more than the configured limit.
- [ ] Protect references when Souls removes long-dead unknown people. Preserve enough identity for family trees, grudges, inscriptions, ownership and quests. Handle dead quest givers by succession, closure or redirection.
- [ ] Verify Legacy.go_on and as_stranger separately. Earlier rules gave children 50% of stones, disciples 33%, strangers none. Children received eligible gear, others one item. A stranger finding a grave and manual was intentional. Check balance before changing it.
- [ ] Test existing equipment, duplicate manuals, mastery, recipes, cave rights, prior NPC relationships, title changes, heir ageing and automatic saves. Account for every inherited, lost or retained item exactly once.
- [ ] Add wills, competing claims, protected inheritances, stolen treasures, hidden family knowledge and the option to reject a predecessor's beliefs. Give artifacts a creator and ownership chain.
- [ ] Preserve notable NPCs, past protagonists, graves, lineage and master-disciple trees. Allow a lost technique to vanish and be recovered through an authored discovery. Tie landmarks to recorded events.

**Pass** — Run child, disciple and stranger paths from copies of one save. Return to Willow Ferry after 150 years. Verify succession at a shop, a remembered acquaintance, a changed institution and one traceable consequence of the previous life. No dead person performs a normal living action.

## Phase 5 — Engineering, balance and external evaluation

### 5.1 Incremental architecture

- [ ] Keep one authoritative world state for seed, calendar, population, regions and history. Introduce typed NPC records, named memory access, validated goal constants, stable faction IDs and data-driven balance parameters as touched.
- [ ] Extract coordination from Souls.month only after baseline replay tests. Separate simulation, gameplay, Ink context, presentation and persistence. Use explicit events with IDs for cross-system consequences. Do not let UI rendering advance state.
- [ ] Document current monthly order. Proposed order for evaluation is calendar → starting snapshot → environment → knowledge → intentions → contested actions and movement → cultivation → trade → factions → memories → death and succession → story and history → validation → recap.
- [ ] Compare forward and reversed NPC iteration for one scarce pill. Resolve competing intentions using recorded priorities and stable tie-breaking. Preserve intended sequencing and prevent deceased actors from acting later in the tick.
- [ ] Maintain one current status summary with revision, tests, known failures and decisions. Label historical notes clearly. Review AI-generated constants, outdated comments and feature reachability before merging.

### 5.2 Performance and simulation matrix

- [ ] Profile release exports on the development PC and intended minimum hardware. Record hardware, seed, revision, population, wall time and build mode. Separate monthly simulation cost from frame time. A 60 FPS target allows about 16.67 ms per rendered frame.
- [ ] Measure median and 95th-percentile tick time, frame spikes, memory growth, save size, load time, long seclusion and cancellation latency. Investigate regressions before changing thresholds.
- [ ] Profile local population scans, relationship searches, allocations and resource loads. Add indexes or caches only with invalidation tests. Use coarse updates for distant people, bounded batches for long skips and projectile pooling only when measurements justify it.
- [ ] Repeat the following simulations across recorded seeds. Start with a small repeatable set, expand around failures and retain the earliest divergent checkpoint.

| Simulated years | Inspect |
|---:|---|
| 10 | First breakthrough ages, stalled goals, costs and early deaths |
| 50 | Root and realm distributions, friendships, grudges, travel and wealth |
| 100 | Sect concentration, leadership, newcomers, regional vacancies |
| 200 | No-player viability, currency drift, succession and save growth |
| 500 | Historical references, family continuity, resource recovery |
| 1,000 | Optional stress run for leaks, unbounded records and performance drift |

- [ ] Track population by realm and faction, success and mortality by root, time at full progress, unresolved goals, unique relationships, travel time, currency flows, price distribution and history size. Agree acceptable ranges from design and baseline before using them as release gates.
- [ ] Compare active play, uninterrupted seclusion and save/reload at equal simulated dates with matched inputs. Explain intentional differences. Check deterministic combat under identical action streams separately from manual-versus-auto balance.

### 5.3 External playtest and release review

- [ ] Produce a stable local Windows demo with revision and known issues. Test clean install, launch, settings, new game, combat, save, reload and exit on Windows. Record platform gaps honestly.
- [ ] Plan 10–20 independent testers in small rounds. The owner handles invitations and distribution. Observe without coaching. Record confusion, repetitive clicks, time to first decision, first fight, first milestone and where players stop.
- [ ] Ask which NPC they remember, what changed during seclusion, why a rival found them, how an item became expensive and what they would do next. Record answers before explaining systems.
- [ ] Separate crashes, blockers, misunderstood feedback, balance issues and preferences. Prioritize reproducible problems. Retest affected scenarios and the integrated build after changes.
- [ ] Before public distribution, inventory rights and credits for models, generated art, fonts, sound, music and dependencies. Review repository visibility, credentials and spoiler exposure with the owner. Do not change visibility or publish automatically.

**Release evidence** — Archive a build identifier, supported platforms, outstanding risks, regression matrix and anonymized playtest conclusions. Reachability, comprehensibility and enjoyment require different evidence.

## Deferred expansion register

Keep the project focused on memorable people, transformative cultivation and generational continuity. Revisit these only after the relevant phase passes.

| Candidate | Reconsider when |
|---|---|
| 500 then 1,000 detailed NPCs | Existing population produces memorable relationships and long-run budgets hold |
| Walkable open world | Clickable exploration has been tested and a prototype demonstrates clear benefits |
| Sect founding, wars, kingdoms, diplomacy and espionage | Treasury, succession, travel and crisis simulation are stable |
| Divine beasts, taming and large ecosystems | Depletion, predator pressure and regional recovery work |
| Hundreds of arts, expanded companion routes | Existing builds differ tactically and relationships persist reliably |
| Spirit Transformation through Ascension | Each lower realm changes play and has complete progression |
| Upper realm, eras, prophecy and reincarnation | Existing-world continuity and migration survive multiple generations |
| Multiplayer, live AI dialogue, full voice acting | Owner explicitly revisits offline scope, costs, continuity and writing stability |

Potential higher-realm direction in order: environmental influence, spatial travel, body–soul transformation, world recognition, consequential tribulations, then an upper realm with a new hierarchy. Treat these as creative options.

## Handoff and evidence log

Append a row for every completed or blocked task. Split a large task into sub-IDs when resuming across sessions. Keep exact test output in the project's normal reports and link it here.

| Task | Status | Revision and files | Reproduction and test command | Before / after | Remaining risk |
|---|---|---|---|---|---|
| 1.0 | Done, waiting for review | `6f432e5`, `5bb0ed7`; `baseline_fixture.gd`, `test_baseline.gd` | `DESIGN/61-baseline-report.md` | 62 of 65 / 63 of 66 green, no regression found | Two outdated tests; `souls` speed is on its limit; export, Linux and native play not covered |
| 1.1 | Fixed | `souls.gd` `_live`, `_choose`, `_revenge` | `test_review.gd`: hunt of 24 months without a grudge | failed (24 months) / passes (≤ 3) | Peace in the middle of a journey is covered by the same check each month; travel time itself is 2.1 |
| 1.2 | Fixed | `souls.gd` `wishes`, `_break`, `_rise` | `test_review.gd`: patient, 10th Layer, full bar | stuck at 10 / reaches 13, pays no pill | Share of deep Foundations in long runs: see `test_souls` |
| 1.3 | Fixed | `souls.gd` `break_chance` | `test_review.gd`: realm 3, root of five elements | paid for a chance of −6 % / no try, no payment | None known |
| 1.4 | Partly fixed | `save_system.gd`, `boot.gd` | `test_review.gd`, `test_save.gd` | broken save = lost life / the save before it is loaded, broken file kept, newer saves untouched | No choice of backup by date yet; Windows not tested here |

### End each session with this report

- Phase and task IDs completed, already satisfied, deferred or blocked
- Current revision and changed files, with the reason for each change
- Tests run, exact results, skipped checks and comparison with baseline
- Save compatibility, player-visible effects and safe rollback steps
- Open decisions and the first unfinished task for the next session
- Phase gate result and evidence supporting it

### Original finding index

| IDs | Coverage |
|---|---|
| Revenge, delayed advancement, negative odds | 1.1–1.3 |
| C01 travel, C07 return home, target knowledge | 2.1 |
| C02 urgency, C03 visibility, C05 meetings, C06 attempt count | 2.2 |
| C04 random seed, C15 cache isolation | 1.5 |
| C08 gifts, C09 decay, C10 goodwill | 2.3 |
| C11 history eviction | 4.3 |
| C12 invalid loads, C13 migrations, C14 backups | 1.4 |
