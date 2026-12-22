# M1b.2c: free creation, faster Qi Condensation, auto-battle fixes + world content (✅ approved 2026-12-21, proposed fill-ins included)

Source: your 2b playtest (6 notes, 2026-12-21) and the 2c plan in `DESIGN/13-m1b2-identity-world.md` §8.
Delivery: **one combined build (you)**, playtested at the end. Saves: **new game required (you)**, save v6.
Marks: **(you)** = your answer · *proposed* = my fill-in, change anything you like.

---

## 1. Your 6 notes → what changes

| # | Your note | Answer |
|---|---|---|
| 1 | Left column on the creation screen is covered by the Origin column | Creation becomes **step pages (you)**; nothing overlaps at any width (§2.4) |
| 2 | Scrap origins, give the player freedom | **Free build + pick a start (you)** (§2) |
| 3 | Settings in the main menu, remove Display | **Settings button on the title (you)**; **window mode lives only inside Settings (you)** (§4) |
| 4 | Qi Condensation should take 20–30 minutes | **Faster base cultivation (you)**; targets per realm in §3 |
| 5 | Auto-battle should avoid tribulation lightning | **Dodge every telegraphed hit, dash when walking out is too slow (you)**; **warning circles darker and element-coloured (you)** (§5) |
| 6 | Items 1–5 don't work in auto-battle | **Keys always work; auto keeps fighting (you)** (§5) |

---

## 2. Free creation: starts instead of origins

### 2.1 What a start is
A start decides **where your story begins**, not how strong you are.

| Start (you: 4) | Place and cave | Sect | Kit *proposed* | Story cast |
|---|---|---|---|---|
| **Qingxu servant** | Qinghe, servant hut | Qingxu (servant: chores board, no store until promoted) | 20 stones | Qingxu cast (DESIGN/04) |
| **Xuanji outer disciple** | Yunmu, disciple cave | Xuanji (store, mission board) | 120 stones | Xuanji cast |
| **Xuesha disciple** | Xuezhao, Xuesha cave | Xuesha (store, mission board, Blood Pens) | 60 stones + **Blood Devouring Sutra** | Xuesha cast |
| **Wanderer** | Qinghe outskirts, a rented hut (qi 1.0) *proposed* | none; can join a sect through the **sect-entrance trial** event (§6) | 40 stones *proposed* | none at first; takes the cast of the sect it joins *proposed* |

- Root, talent and attribute odds **no longer depend on the start (you)**. The old per-origin odds (genius ×6 mutations, the genius rare guarantee, demonic ×3 demonic talents) are removed.
- The protagonist still starts at **15–16 years old** in every start. The 18+ age checks are unchanged.
- The demonic path stays open to every start, as in 2b. The Xuesha start just begins with the Sutra.

### 2.2 The black seed: everyone carries it (you)
- The seed's boost is **stronger the weaker your root (you)**.
- *Proposed* scale of the seed's growth: pseudo five/four elements ×1.0 · triple ×0.6 · dual ×0.35 · Heavenly single or mutated ×0.15.
- Plot impact: today the seed belongs only to the talentless mortal. From now on **every** protagonist is the seed's host, so the plot's reveals (Heaven is a parasite, the Envoy) apply to every start. I'll annotate `DESIGN/04` and `DESIGN/05`; no story text needs rewriting yet.

### 2.3 Fate roll or Choice with 12 points (you)
- **Fate:** roll as today, with separate rerolls (root 3, physique and bone 2, eye 1). It's free, because luck pays for it.
- **Choice:** spend a **12-point budget (you)**. *Proposed* costs:

| Pick | Cost |
|---|---|
| Root: pseudo five · pseudo four · triple · dual · Heavenly single | 0 · 1 · 3 · 5 · 7 |
| Mutated root (fusion) | +2 on top of its tier; Heaven-born and Chaos are **Fate-only** |
| Physique: none · minor · rare · legendary | 0 · 2 · 4 · 6 |
| Bone: none · minor · rare · legendary | 0 · 1 · 2 · 4 |
| Eye: none · minor · rare · legendary | 0 · 2 · 3 · 5 |
| A cursed physique (instead of a normal one) | **gives back 3** |

- Examples: Heavenly root + minor physique + bone + eye = 7+2+1+2 = 12 ✓. Dual root + rare physique + rare eye = 5+4+3 = 12 ✓. Heavenly root + legendary physique = 13 ✗.
- **Attributes: still rolled, and each unspent point = +3 attribute points you place yourself (you).** An attribute can't go above 25 at birth *proposed*.

### 2.4 Creation as step pages (you)
1. **Name and gender**
2. **Start**: 4 painted cards with a short text
3. **Root**: Fate (the root-testing ceremony) or Choice
4. **Talents and attributes**: tablets or the point shop, then attribute placing
5. **Difficulty, death mode, save slot**, plus a summary of the whole build

- Next and Back buttons are always visible, and the summary page shows everything before you begin.
- Every page uses `Ui.fit_stage()` and `Ui.fs()`, and is checked by screenshots at 1920×1080 and 2520×1080.

---

## 3. Pace: Qi Condensation in 20–30 minutes (you)

| Realm | Target real play time (you) |
|---|---|
| Qi Condensation (start → Foundation) | **~25 min** (bot median 20–30, every start and root tier) |
| Foundation Establishment | ~30 min (target for when it becomes playable) |
| Core Formation | ~35 min |
| Nascent Soul | ~40 min |

- **The lever (you): faster base cultivation only.** That means more qi per day of seclusion, passive and road cultivation. The time-lapse speed, the layer count, the Foundation gate (QC10) and the hunts stay as they are.
- Side effect: Foundation comes at a younger in-game age (today the medians are 24.8 / 29.8 / 55.7). The balance bot's age targets move with it. Lifespans stay classic (QC 120).
- *Proposed* bot targets: median 20–30 min per QC life for each start; a trash-root life with the seed must stay within 35 min; Heavenly root not below 15 min.

---

## 4. Title screen (you)
- A new **Settings** button opens the same Settings panel as the pause menu.
- The **Display** dropdown is removed from the title; window mode is only in Settings.
- *Proposed:* the stale "M1b.1 · greybox build" line reads the build name from one constant ("M1b.2c").
- *Proposed:* Combat sandbox stays where it is (you didn't pick hiding it).

---

## 5. Combat: auto-battle and warning circles
- **Auto dodges every telegraphed hit (you):** tribulation bolts, boss slams, ape boulders, hawk dives, poison puddles. When the warning is shorter than the walk out, it uses **Space (dash) (you)**.
- **Warning circles (you): element-coloured but darker.** Each has a solid rim and fills in as the strike nears: lightning in deep violet, poison in dark green, earth and boulders in dark umber, fire in dark red. *Proposed:* a fill of about 45% opacity with a fully opaque rim, so it reads on pale ink-wash ground.
- **Keys 1–5 always work (you).** Pressing one uses the item without switching auto off. Auto still drinks a pill when HP is low.

---

## 6. World content (2c, already approved in DESIGN/13 §8, adjusted for starts)
- **3 secret realms 秘境** (renamed from "ruins" by you, 2026-12-22; names in `DESIGN/16`): an Ink chain each, with realm-guardian fights, stat- and talent-gated trials and an inheritance. Each opens once a year.
  - **Ancient Shrine Secret Realm 古祠秘境** (Qinghe)
  - **Fallen Immortal's Cave Abode 陨仙洞府** (Yunmu), which becomes your cave (qi 1.3)
  - **Blood Altar Secret Realm 血坛秘境** (Xuezhao), warned but not blocked at Qi Condensation
- **Sect Mission Hall 任务堂:** hunt, gather, deliver and escort, with Journal deadlines; they pay contribution points 贡献点 (plus some stones) for the Contribution Exchange.
  - The Qingxu servant gets chores and can be promoted to outer disciple, which opens the store.
- **Wanbao Bounty Hall 悬赏堂:** the Red-Silk Thief 红绸盗, Bone-Digger Hu 挖骨胡 (who carries a stolen physique) and **you**, once your infamy is high enough.
- **Xuesha raids** world event: more Qinghe ambushes, villages to defend, and captives and dark goods at Puppet Village.
- **New, because of free starts:** a **sect-entrance trial** event chain for Wanderers, one per sect (Qingxu, Xuanji, Xuesha); a test fight and a stat-gated interview *proposed*.
- **The talent event functions deferred from 2b:**
  - Tyrant intimidation
  - Truth Eye
  - Heaven Eye hints
  - Fiend Eye options
  - Dragon Bone (beast kings yield)
  - Ethereal scouting
- **Retrofit:** every existing event that checks `origin` now checks the start or the sect; events also get stat-gated options.
- **Ink text:** about 18 new events (16 planned plus the entrance trials), written by me (the lead), within the content rules. No adult content is planned in this build.

---

## 7. Art (you: up to the 877 Buzz left in M1b.2's 2,500 cap)

| Item | Buzz *proposed* |
|---|---|
| 3 secret-realm backdrops | ~15 |
| ~16 event illustrations (secret realms, halls, bounties, raids, trial) | ~70 |
| 4 start cards for creation page 2 (WAI; the gender-neutral scene, not the hero) | ~20 |
| Wanderer hut backdrop, 2 board backdrops (sect board, bounty board) | ~15 |
| 2 bounty-target portraits (Red-Silk Thief, Bone-Digger Hu) | ~10 |
| Rerolls (about 2× on illustrations) | ~130 |
| **Planned** | **~260** |

- The rest (up to 877) is reserve. I'll only use it if a batch keeps failing, or for a richer pass you OK separately.
- Every batch gets a `dry` cost estimate first and your OK before it runs.

---

## 8. Tasks and build order

| # | Task | Size |
|---|---|---|
| **Stage 1: your notes** | | |
| 1.1 | Keys 1–5 work in auto-battle | S |
| 1.2 | Darker element-coloured warning circles with a rim and fill | S |
| 1.3 | Auto-battle dodges all telegraphs, and dashes when needed | M |
| 1.4 | Title: Settings button, Display only in Settings, build-name constant | S |
| 1.5 | Data: origins → starts, wanderer start and hut, the seed for everyone (scaled), save v6 + notice | M |
| 1.6 | Choice point shop (12 points) and placing leftover points as attributes; Fate rerolls kept | M |
| 1.7 | Creation step pages (5 pages, start cards, summary) | L |
| 1.8 | Pace: faster base cultivation; balance bot to 20–30 min per QC life for each start and tier | M |
| **Stage 2: world content** | | |
| 2.1 | `origin` → start/sect retrofit across the director, events and stores | M |
| 2.2 | 3 secret realms: guardian fights, stat-gated trials, inheritances | L |
| 2.3 | Sect Mission Hall, contribution points, servant promotion | M |
| 2.4 | Wanbao Bounty Hall (2 + you) | S |
| 2.5 | Xuesha raids world event | M |
| 2.6 | Sect-entrance trials (wanderer) | M |
| 2.7 | Talent event functions (the 6 deferred) + stat-gated options | M |
| 2.8 | Ink: ~18 events (I write them; the executor wires and lints them) | L |
| 2.9 | Art (≤ 877 Buzz, dry run first) | M |
| 2.10 | Balance, tests, render checks at 1920×1080 and 2520×1080, builds, report | M |

Order: 1.1 → 1.2 → 1.3 → 1.4 → 1.5 → 1.6 → 1.7 → 1.8 → 2.1 → 2.2–2.7 → 2.8 alongside → 2.9 → 2.10. Each task is reviewed by me before the next starts.

---

## 9. Acceptance
- Creation: no text clipped or overlapped on any page at 1920×1080 or 2520×1080. All 4 starts can be started. Choice blocks anything over 12 points. Leftover points become attributes (max 25).
- Every new life carries the seed, scaled by root tier (unit test).
- Old v5 saves show the new-game notice, and the files aren't deleted.
- Balance bot: median QC life is 20–30 min for every start; trash root ≤ 35 min; Heavenly root ≥ 15 min.
- Auto-battle tribulation test: over 20 seeded tribulations, auto takes at least 70% fewer lightning hits than today *proposed*.
- Keys 1–5 use an item while auto is on, and auto stays on (test).
- The title has Settings and no Display dropdown, and the label reads M1b.2c.
- 2c: every ruin, board, bounty, raid and trial is playable from start to finish. Ink lints clean. The 18+ guard and age checks pass.
- `bash tools/run_tests.sh` passes. Buzz is logged in `PROGRESS.md` and `art/manifest.json`.

## 10. Risks
- **Scope:** one combined build is bigger than 2a or 2b. I keep the tasks small and review each one, so a broken step can't hide until the end.
- **Plot:** a universal seed and a start with no sect touch `DESIGN/04` and `05`. I'll annotate them, and real story changes go to you first.
- **Balance:** removing per-origin odds and speeding up cultivation both move every pacing number. The bot runs after 1.5, 1.6 and 1.8.
- **Wanderer:** there's no sect cast until a trial is passed, so early wanderer lives have fewer story events. The entrance trial fills that gap.
- **Writing:** ~18 Ink events is about 2–3 writing sessions for me.

## Executor review (2026-12-21, stage 1) and answers

Verdict: agree with changes. Measured: today's bot runs 24.8 y / 43 min (genius), 29.8 / 67 (demonic), 55.7 / 58 (mortal). With origins removed, a QC life at today's gain is 82–98 min. Tribulation baseline (20 seeds, auto on): **705 lightning hits**.

| # | Point | Answer |
|---|---|---|
| 1 | "Faster cultivation only" can't bring Qingxu/Wanderer under ~31 min: they must hunt ~6× for the 480-stone market Foundation Pill; the bot also wastes time (secludes at the peak, buys useless qi pills) | **Accepted.** The bot policy is fixed inside 1.8. **(you) The market Foundation Pill drops from 480 to ~300 stones** (sect stores unchanged). |
| 2 | Rolled single roots have purity 5–100, so a low-purity Heavenly root with a ×0.15 seed is the slowest | **Accepted.** **(you) Purity by element count:** single 80–100, dual 40–90, triple 20–80, four or five as today. Bot check: the tier-1 median is no slower than the average. |
| 3 | Seed growth is additive (+0.15 / +0.04 / +1.0), so strong roots gain proportionally more and the order flips | **Accepted.** Growth becomes **proportional** (×factor per insight, minor breakthrough and Foundation; cap 4.0), so a weaker root keeps the bigger boost. Tested at QC15 and at Foundation. |
| 4 | Removing `origin` in 1.5 breaks the Ink and director conditions until 2.1 | **Accepted.** The 4 Ink condition edits, the Ink var `start`/`sect` and the director's COND_NAMES move into **1.5**; no `origin` alias is kept. 2.1 is content only. |
| 5 | The Choice spec has gaps: purity of a chosen root, the fusion cost basis, `annihilation_eye` is implant-only | **Accepted**, *proposed*: a chosen root gets a fixed purity at the top of its band (single 90, dual 75, triple 60, four 45, five 35); fusion = **parents' tier + 2**, one fusion only; pools exclude `implant_only`, `forged` and `mastered`. Leftover points can go to **any** attribute, Fortune included (cap 25). The costs live in pure helpers, tested for every talent id. |
| 6 | Only `strike()` targets are true telegraphs; boulders are projectiles, and dives, charges and lunges are fast body attacks; a strike stays live for `delay + life` | **Accepted, split:** **1.3a** dodges telegraphed strikes and ground hazards (clears `delay + life` and the hit radius + own radius; per-frame, no RNG); **1.3b** dodges fast projectiles (boulders) and lunging beasts (dive, charge, lunge). Same scope as the design, in two verifiable steps. |
| 7 | A working dodge breaks `test_life.gd:126` (it asserts damage was taken during the waves) | **Accepted.** That test counts spawned bolts instead; the new tribulation test uses the 705-hit baseline (pass ≤ 211). |
| 8 | "The same Settings as the pause menu" is wrong: the pause menu is a battle menu without text size | **Accepted.** The title already uses the shared `SettingsPanel` (1.4). In **1.4b**, the cave and the pause menu switch to it. |
| 9 | The creation overlap's root cause: the Save-slot dropdown's longest item forces a 748 px panel | **Accepted** into 1.7 (no fit-to-longest, truncated items, container pages); also checked at text size 140%. |
| R | Wanderer hut: a "rent" cave with no end date expires on day 0, and shattering needs `own` | **Accepted.** New location `qinghe_outskirts` (region Qinghe, roads to Qinghe City and Willow Ferry); the hut is an `own` cave with qi 1.0. |
| R | Old origin attribute bonuses, hidden talents, creation "secret" lines | **(you) Removed.** Starts give no stats; talents are always shown; the secret lines leave the creation screen. |
| R | A servant is in the Qingxu cast but isn't a disciple | **Accepted.** A `rank` field (none / servant / outer / inner) gates the store and the sect summons. The Elder Mo test (`elder_test`) opens for **any Xuanji member**, including a Wanderer who passed the trial *proposed*. |
| R | A flat gain boost would also speed up Foundation, Core and Nascent Soul | **(you) The boost applies to QC only**; each later realm is tuned when it becomes playable. Foundation comes at about 20–23, and QC lasts 2–5 in-game years. |
| R | Player strikes use `strike()` too | **Accepted.** The darker warning palette is for hostile strikes; auto-dodge only reads hostile ones. |
| R | Auto's pill rule only used slot 0 | **Done in 1.1** (the first slot holding a healing item). |
| R | The balance-bot runtime with 4 starts × tiers | **Accepted.** The bot stays under about 60 s, split into a second suite if needed. |

### Lead decision after 1.5 (2026-12-22): seed scale re-tuned
The proposed seed table (×1.0 / 0.6 / 0.35 / 0.15) over-corrects: root speed × seed puts a Heavenly root (2.4 × 0.15 ≈ 0.36) level with trash (0.36 × 1.0), and the 1.5 bot shows Heavenly lives at 92 min vs 74 for triple. Your intent was "weak roots catch up", not "Heavenly is worse". New *proposed* table, applied in **1.8**: five elements ×1.0 · four ×0.9 · triple ×0.7 · dual ×0.5 · single/mutated ×0.35. That gives effective speed ≈ 0.36 · 0.43 · 0.56 · 0.67 · 0.84, so the order stays Heavenly fastest → trash slowest, and the gap shrinks from about 6.7× to about 2.3×. A 1.8 bot check holds the tier order and that ratio.

### Build log
| Task | Result |
|---|---|
| 1.1 Keys 1–5 in auto | ✅ approved: `request_item()` queue, applied after the brain thinks; auto pill = first healing slot; `test_auto_items.gd` (15 checks); all 15 suites pass |
| 1.4 Title Settings | ✅ approved: shared `SettingsPanel` (18+, density, shake, text size, Display), title shows Settings + Quit, label from `BUILD_NAME`. Follow-up 1.4b: cave and pause menu onto the panel (also fixes the cave's text size never reaching 140%), themed render shots, the `ai_panel` "item0" label |
| 1.2 Darker warning circles | ✅ approved: hostile strikes carry `warn_col` (lightning violet, poison green, earth umber, fire/blood red, water/ice blue, metal slate, else 60% darker); fill grows 0.15→0.45 with an opaque rim; poison puddles show the warning while landing and stay dark green; player strikes unchanged; no damage, radius or timing change; `test_warnings.gd` (31 checks), `render_warnings.gd`. Later: the impact ring lingers `delay + 0.14` s (pre-existing) |
| 1.3a Auto-dodge telegraphs + hazards | ✅ approved: `CombatWorld.danger_zones()` (hostile strikes and hazards, no RNG); the auto brain exits every overlapping zone by the shortest safe direction, dashing when walking is too slow, and never paths into a live zone. **Tribulation hits 705 → 0** over 20 seeds; elder slam 17 → 0 hits; poison puddle 7.4% → 0% time inside; deterministic; manual play and enemy AI unchanged; `test_auto_dodge.gd`. Watch at playtest: auto now walks through tribulation lightning untouched |
| 1.3b Auto-dodge fast lanes | ✅ approved: capsule "lane" zones for boulders in flight and for charge/lunge/dive/boulder wind-ups (read from the caster's locked aim), same exit/dash rule. Over 32 forced attacks each: boulder 5 → 0, dive 8 → 0, charge 7 → 0, **lunge 15 → 9, all 9 during the hero's own 0.7 s ultimate lock** (accepted exception; an auto ult policy is a playtest question). Combat3 and balance numbers unchanged |
| test_bullets investigation | ✅ **not a regression**: 5 commits × 5 interleaved runs all measure a median of ~6.5 ms (cloud M0b: 6.2). The check fails only on single OS stalls, because p95 over one 120-frame window is the 6th-worst frame. Fix (in 1.6): the median of 5 batch p95s against the same 8 ms budget |
| Plan change | 1.6 = **logic only** (costs, budget, attribute rules, tests, shim removal); the point-shop screens are built once inside 1.7's step pages, not twice. 1.6 and 1.8 build in parallel worktrees |
| 1.5 Starts (worktree `m1b2c-1.5-starts`) | ✅ approved, merge after 1.3b: `STARTS` (start/sect/rank, stones, kit), Wanderer hut at `qinghe_outskirts` (own cave, qi 1.0, roads 2d/4d), store = sect + rank ≠ servant, grounds by sect, seed for every life with proportional growth (cap 4× base), purity bands, no origin odds/bonuses/hidden talents, Ink and director on start/sect/rank (lint clean), save v6 + notice; `test_starts.gd` (96 checks). Temporary shims: `roll_root(a, b=null)` and `_norm_start` until `combat_world.gd` / `test_auto_dodge.gd` use the new API (cleanup after the merge). Found: the Xuesha-only demonic wares line is dead (cost 0 everywhere) → backlog |
| 1.6 Choice rules (logic) | ✅ merged (3f69377): `Creation` class (budget, costs, pools, purity, validate, attribute placement with cap 25), Begin disabled over budget, 1.5 shims removed (incl. a third caller in the soul escape that would have crashed), batch-median bullet check; `test_creation.gd` (52 checks). Accepted reading: a fusion with extra elements is priced from its expanded parent elements + 2 (Lightning alone 7; Lightning + Fire 5) |
| 1.4b One Settings everywhere | ✅ approved: cave and pause menu open the shared panel (text size hidden in battle, since it would reload the fight); the cave reaches 140%; Esc now closes the pause menu (old bug); `Ui.window_row` removed; `test_settings.gd` (25 checks); themed shots. Later: centre the pause menu on wide screens and trim its empty bottom space |
| 1.8 Pace (OpenCode WIP, finished in Claude Code 2026-12-22) | ✅ approved: QC-only base gain ×10.5 (`REALM_GAIN`); market Foundation Pill 300; new balance bot (`tests/balance_bot.gd`) and tier sweep (`test_life_balance_tiers.gd`). Final tune: seed base four ×0.95 and five ×1.12 (were 0.9 / 1.0); **Blood places count as your element (×1.12) for anyone who knows the Blood Devouring Sutra**, because the Xuesha start's home never matched a five-element root and sat at 30.2 min. Starts: Qingxu 24.9 · Xuanji 22.9 · Xuesha 27.1 · Wanderer 24.5 min. Tiers: Heavenly 20.9 · dual 25.3 · triple 25.5 · four 29.9 · five 31.5 min (×1.51), Foundation at about age 20–22 after 4–6 in-game QC years. Watch: the tier medians move about ±1 min between nearby settings (discrete seclusion chunks), so the 1.5× spread check has little margin. 21 suites / 582 checks pass |
| Auto holds its ultimate (your answer, 2026-12-22) | ✅ in auto-battle the hero does not start its ultimate while a hostile with a fast lane attack (lunge, charge, dive, boulder) is within reach + 120 px and that attack is winding up or comes off cooldown within 0.9 s. Lunge hits **9 → 0** (32 attacks); boulder, dive and charge stay at 0; against two serpents auto still used its ultimate 13 times in 60 s. Manual play unchanged. 21 suites / 584 checks pass |
| 1.7 Creation step pages | ✅ built: five pages (1 Name and gender with the portrait · 2 four painted start cards (placeholder art from earlier rounds) · 3 Root: Fate stone ceremony or Choice elements and fusions with costs · 4 Talents and attributes: Fate tablets with rerolls, or the Choice shop (cost first in each list) and +/− attribute placing with the 25 cap · 5 Difficulty, death mode and 3 save-slot cards). A "Your life" sidebar on pages 3–5 is the full build summary. Back and Next always visible (Back = Menu on page 1, Next = Begin on page 5); Next and the later steps are disabled with the reason while a Choice page is invalid. **Review 9 fixed:** `Ui.dropdown` no longer widens to its longest item (trims with "…" everywhere); the save slot is now 3 wrapping cards; pages and sidebar sit in scroll areas. `render_creation.gd` checks every page in Fate and Choice at 100/120/140% text on 1920×1080 and 2520×1080: nothing taller than its area, nothing sticking out, buttons clear of the parchment (96 checks per size). Shots: `DESIGN/shots/m1b2c/`. 21 suites / 604 checks pass (+20 paging checks in `test_creation.gd`) |
| 2.1 origin → start retrofit | ✅ most of it landed in 1.5 (every event condition, the director and the stores already use start / sect / rank). Finished: the dead origin names (mortal / genius / demonic) removed from conditions and the Ink linter; **stat and talent gates** for stage 2 — conditions may call `attr("body") >= 25`, and Ink options may call `attr(name)` and `talent(id)` (locked options keep the `§lock:` hint); the sect summons no longer smells of "old blood" for Qingxu disciples. +4 checks in `test_events.gd` |
| 2.1b sect grounds | ✅ the Beast Garden and Blood Pens name their sect (`members`), so no origin keys remain anywhere |
| 2.2 Secret realms (your answers 2026-12-22) | ✅ three map locations (秘 markers) with an Enter button; `SecretRealm` keeps each realm's progress. **Your answers:** losing a guardian throws you out injured and **keeps your progress**; the realm **seals for a year** after the inheritance and reopens with a smaller reward; the Blood Altar **warns** a Qi Condensation visitor and offers a way back; the cave abode becomes your cave at **qi 1.3**. Trials: Comprehension 22 or Body 22 (riddle door), Divine Sense 22 (formation corridor), Body 25 (stone door, a bonus Soul-Nourishing Jade), Charm 22 (the blood spirit, a bonus Marrow-Setting Pill and Soul Lamp); each also has a slow or painful way through, and Truth Eye / Heaven Eye / Fiend Eye or Fiend Body options. Inheritances: Sun-Flame Fruit + Foundation Pill + 150 stones · the cave + a spirit-grade manual in a new form + 120 stones · the Graft Canon + Soul Lamp + 200 stones, and the altar works for blood sacrifice. Guardians reuse existing foes under realm names (Self-Styled Shrine Keeper, Bronze Guardian Puppet, Altar Keeper…). Illustrations are placeholders until 2.9. The Ink build now rejects a bare `# fight:` tag on a knot's first line (it silently skipped the fight). `test_realms.gd` (26 checks), `render_realms.gd`. 22 suites / 635 checks pass |
| 2.3 Mission Hall (your answers 2026-12-22) | ✅ each sect's **Mission Hall 任务堂** serves only its own disciples: 3 missions a month, 2 at a time, deadlines in the Journal. Hunts (count your kills of that beast on that ground) and deliveries finish by themselves; gathering is handed in at the hall; an escort ends in a fight on arrival ("The Caravan's Last Stretch"). Only hunting grounds near your level (and their materials) are offered. **Pay:** contribution + about a third in stones. **Missed deadline or lost caravan:** −10 contribution (never below 0). **Qingxu servant disciples** do 3 chores (6–10 days, +5–8 contribution) and sit the **outer-disciple examination** at 100 contribution + Qi Condensation 5: a test fight, then a question gated by Dao Heart 20 or Comprehension 20 (a better gift), and promotion opens the sect store and the board. **Contribution Exchange:** Foundation Pill 120, attribute pills 60–70, a spirit-grade sect manual 150 (Qingxu sword, Xuanji finger, Xuesha palm; once), better quarters (sect cave qi 1.0 → 1.2; 200, once), and the Marrow-Setting Pill (Xuesha only, 40). Contribution is saved with the cultivator. `test_missions.gd` (31 checks). Also fixed a flaky `test_creation` check: it compared the Fortune that includes talent bonuses (Kirin Bone +6), not the rolled attribute |
| 2.4 Bounty Hall (your answers 2026-12-22) | ✅ Wanbao's **Bounty Hall 悬赏堂**: the **Red-Silk Thief** (300 stones) and **Bone-Digger Hu** (500), each **once per life**. Taking a bounty names the place the target was last seen; arriving there plays their event and fight; a loss lets them slip away to another haunt. Hu carries **your own stolen talent** if a bone digger took it (a win gives it back, or 300 stones if the slot has refilled), otherwise a stranger's rare physique, which he really carries in the fight, so the spoils panel can capture him and the Graft Canon can take it. The bone digger's ambush now leaves a rumour pointing at Hu. **Wanted cultivators may still claim.** **Your notice** (infamy 30+, 15 stones a point): pay 20 stones a point to withdraw 20 infamy, or **forge a claim on your own head** (a 100-stone burned corpse from Puppet Village's dealers; Charm or Divine Sense 25 passes, otherwise a 30% gamble; success: infamy −30 and half your own bounty; failure doubles your infamy; once a year). `test_bounties.gd` (21 checks). 24 suites / 687 checks pass |
| 2.5 Xuesha raids (your answers 2026-12-22) | ✅ **The Xuesha raids 血煞宗劫掠**: every 3–5 years (the first 1.5–3 years into a life), 3 months long, rumoured 1–2 months ahead. **Red Robes at the Village** (Willow Ferry, Qinghe Outskirts): defend it (a fight; +40 stones), or as a Xuesha disciple **lead the raid** (karma −8, infamy +8, a mortal captive, pays a raid mission). An **undefended village burns** when the raids end: Willow Ferry's inn is closed for a year, and a hut at Qinghe Outskirts is ashes for a month. **Slavers on the Road** (Qinghe roads, not for Xuesha disciples): fight, slip past (Divine Sense 22) or pay 30. **The Cages of Puppet Village**: ransom a family (80), break the cages (a fight), or, **only with the dark-path toggle on**, buy a captive cultivator (120; a real root and talents, for the altar or the Graft Canon). The Xuesha Mission Hall posts a raid mission (+40 contribution, 30 stones) while the raids last. `test_raids.gd` (32 checks). Root pace: pseudo-five / Heavenly single measured 1.45× over 80 lives per tier (not caused by the raids; also 1.45× with them off); your call: test floor 1.4×, revisit in 2.10 |
| 2.6 Sect entrance examination (your answers 2026-12-22) | ✅ **收徒大典** for Wanderers: each sect holds it once a year at its gate (Qingxu day 60, Xuanji day 150, Xuesha day 240 of the year), rumoured a month ahead, open 10 days; only cultivators aged **20 or younger** with no sect; **one try per sect per year** (another sect may still be tried). A "考" button at the gate shows it, or when it next opens. **Qingxu:** the root-reading crystal (a Heavenly single root earns a Foundation Pill), then a sparring match. **Xuanji:** find the wrong pillar in the formation (Comprehension 22, Divine Sense 22, or sit 10 days for a 50% chance). **Xuesha:** the Blood Pit (wolves and a boar, **no Vitality Pills**, returned afterwards; injures either way); Xuesha disciples are taught the Blood Devouring Sutra. **Pass below QC 5 → servant disciple, from QC 5 → outer disciple**, with a room on the mountain (qi 1.0); your old hut stays yours; a fresh Mission Hall record. `test_exams.gd` (20 checks). 26 suites / 739 checks pass |
| 2.7 Talent event functions (your answers 2026-12-22) | ✅ **Heavenly Eye 天眼:** key choices carry a hidden hint (`§fate:<hint>§<label>` in Ink) that only a Heavenly Eye sees, as a gold "天眼 · …" line under the button (19 hints on events' first screens, more deeper in). **True Dragon Bone:** challenging a beast king, 35% (50% awakened) it yields: take its core and leave (half its stones + a core, half its materials; it lives on and will not yield again for a year) or fight it anyway; lesser beasts in events flee from it (Willow Ferry boars, the sleeping wolves, the night beast). **Tyrant Body / Fiend Eye intimidation** in the human ambushes (toll, bandits, bounty hunters, Xuesha slavers): Body (Tyrant) or Divine Sense (Fiend) 22 makes them back off; below it is a coin flip, and a failure makes the fight 25% harder; the Fiend Eye's fear adds infamy +1. **Truth-Seeing Eye:** always catches the pickpocket, sees the starving toll-taker, the bandit net's flaw, Elder Mo's ledger, the hermit immortal, the puppet master's name, the bone digger coming, the real shrine map. **Ethereal Soul Body:** scouts secret realms (past the shrine boars and the altar cultists, through the abode corridor), the sleeping wolves, the puppet jars' souls, and sees the man in black's face. **Stat options** added to the older events: Charm 20 (ferryman, Ma Ju, the Xuesha woman), Divine Sense 20/22/24 (boars, thief, pickpocket, bone digger), Dao Heart 22 (the black seed), Comprehension 22 (Elder Mo's answer, the hermit's game). `test_talent_events.gd` (31 checks; also checks that no event shows raw § markup). 27 suites / 770 checks pass |
| 2.8 Ink events (your answers 2026-12-22) | ✅ 18 new events in stage 2 (3 secret-realm chains, 2 Mission Hall, 2 Bounty Hall, 3 raid, 3 examination, and these 5), no adult content. **One per start:** *Another Man's Name in the Ledger* (Qingxu servant; once: fight Senior Brother Zhao, show the steward your tallies with Comprehension 20, see through him with the Truth Eye, or let it go; +15 contribution), *A Runaway from the Beast Garden* (Xuanji: wrestle the ape, or calm it with Charm 22 or the Dragon Bone; contribution + stones), *The Blood Tithe* (Xuesha: your own blood for +20, a captive for +30 **only on the dark path**, the Fiend Eye, or refuse with Dao Heart 22), *The Grave Behind the Hut* (Wanderer; once: rebury Old Gu and learn an art in a dream, ask his shade with the Ethereal Soul Body, read the epitaph with Comprehension 22, or rob the grave and fight his shade). **City:** *The Myriad Treasures Auction 万宝拍卖会* (yearly in Wanbao: a Foundation Pill for 260, Enlightenment Tea for 200, or a sealed box for 150 that Fortune, the Truth Eye or the Heavenly Eye turns into two Soul-Nourishing Jades). New Ink externals: `cp(n)`, `captives()`, `give_captive()`. `test_sect_life.gd` (22 checks). 28 suites / 792 checks pass |
| 2.9 Art (your OK 2026-12-22: both batches + up to 60 rerolls) | ✅ **108 Buzz** (planned ~260): batch 7a, 18 event illustrations (72); batch 7b, 3 secret-realm backdrops, the Wanderer's hut, Mission/Bounty Hall board banners, 4 start cards (10); batch 7c, 5 rerolls (26: the garden ape and the escort missed their brief, the Xuesha exam and the shrine looked Japanese, the raid village was calm). Every stage-2 event now has its own painting (no placeholders). A location's own backdrop is used when one exists (`art/backdrops/<location>.jpg`); the halls show their board as a banner; creation page 2 shows the painted cards (`art/cards/start_*.jpg`). Sheets: `DESIGN/shots/m1b2c/art29_*.jpg`. 28 suites / 792 checks pass |
| P.1 Proofread, UI/HUD/data (DESIGN/17 App. A + §2) | ✅ one realm format via `Cultivation.realm_label` ("Qi Condensation, 6th Layer", "Foundation Establishment, Early Stage") + `layer_of` (enemy parser) + `band_text`; HP → Vitality, attribute → Life Force; Treasure Pavilion, Technique Set, Pouch, Storage Ring, Qilin, Spoils, Black Market, start names with ranks; map legend 秘 + kind names; readable on-hit words; Heaven-Defier; Dao Heart −8; dev markers and 3 dead dialogs removed. New `test_proofread.gd` greps the banned words. |
| P.2 Proofread, story/world (App. B + §2) | ✅ all Ink + world/life/missions/bounties/forging text: "spirit stones" everywhere, one lock wording ("You need N spirit stones"), pouch/storage pouch, rogue cultivator, Spar, Go (title "The Hermit's Game of Go"; event id `hermit_chess` kept for saves), Truth-Seeing Eye, Core Disciple (Elder Mo), wolf king (the herb guardian: "the wolf king of this pack"), Fellow Daoist / little friend, Senior brother/sister by gender, "youth of about twenty", "an outer disciple" captive, "Died of …", Qi capitalised in Ink like the UI. **Content fix: "Lead the raid" and the Xuesha raid missions need the dark-path toggle.** |
| P.3 Glossary + review | ✅ DESIGN/16: 测灵石 is the "Spirit-root Testing Stone" everywhere (exam + creation) and a new "Writing rules for events" section (spirit stones, lock wording, address by gender, wolf king, no age words for adults or captives, dark toggle for coercion, Heavenly Eye hints, event ids never renamed). Review fixes: the hub realm seal breaks long labels onto two lines; the character panel breaks after the comma; the combat HUD and overhead labels use `Cultivation.short_realm` ("QC 6", "FE Middle"); every price button says "spirit stones"; the title help lists V/B/N and Z/C on three lines. Shots in `DESIGN/shots/proofread/`. Acceptance grep is `test_proofread.gd` (9 checks). |

## 11. Task 2.10 plan (2026-12-22): balance, checks, build, report

**Your answers (you):**
- Root pace: **keep it, judge at playtest.** No tuning; the floor stays 1.4 (measured 1.49: Heavenly 22.2 min, pseudo-five 33.2 min).
- New content: **measure, fix only extremes.** A second bot plays stage 2 content. Rewards change only if a life leaves 20–30 minutes or stones pile up, and you see the numbers first.
- Work split: the lead plans and reviews, a Sonnet executor reviews the plan and builds, in the cloud session.
- Builds: **Windows zip + playtest checklist.**

| # | Task | Size | Done when |
|---|---|---|---|
| 2.10a | **World-content bot.** Add a `world` mode to `tests/balance_bot.gd` (default off, so today's results stay identical) that also plays missions or chores and the Contribution Exchange, the servant's promotion exam, the Wanderer's entrance exam, secret realms once a year, bounties, and director events, through the game's own functions and `EventPanel`. New suite `test_life_balance_world.gd`: 20 lives per start, the plain bot and the world bot on the same seeds. | L | It prints, per start: median minutes, Foundation age, stones earned by source, stones left at Foundation, contribution, content played, deaths and stalls. The existing balance suites print the same numbers as before. |
| 2.10b | **Tune only extremes.** An extreme is *proposed*: median outside 20–30 min; or median stones left over at Foundation above 900 (3 market Foundation Pills); or one source above 60% of all stones; or fewer than 18/20 lives reaching Foundation. **The user sees the numbers before any reward changes.** | S–M | No extreme left, or the user accepts it. |
| 2.10c | **Test runner timeout.** `tools/run_tests.sh` stops a suite at 150 s, which is too short for the balance suites on a slower PC. Raise it to 900 s. | S | The full run passes with the script as committed. |
| 2.10d | **Play-through check.** Every realm, mission kind, bounty, raid side, exam and stage 2 event is played start to finish by a test; list any that is not and add it. | S–M | A table: content → test that plays it. |
| 2.10e | **Screens** at 1920×1080 and 2520×1080: creation pages, hub, map, Mission Hall, Bounty Hall, an event, character tabs, combat. | M | No clipped or overlapping text. |
| 2.10f | **Windows build** as a release export, smoke-tested; label M1b.2c; `DESIGN/M1b2c-report.md` and a one-page `DESIGN/M1b2c-playtest.md`. | M | The zip is delivered; every acceptance line in §9 is ticked or explained. |

**Found by the lead while writing the checklist (2026-12-22):** `GameSettings.dark` has **no button in Settings**, so "Lead the raid", the Xuesha raid missions and buying a captive cannot be reached in the real game (tests set the flag directly). **Added to 2.10d:** a "Dark path" button beside the 18+ one, **off by default**, saved, with a one-line explanation, and a test that presses it.

Order: a → (numbers to the user) → b → c, d → e → f. Buzz: none.

**Risks**
- **The bot is a model, not a player.** The time each action costs is an estimate (an event 40 s, a mission dialog 10 s *proposed*). The report states them.
- **Random numbers:** world mode must use its own random streams, or the plain bot's results shift.
- **Runtime:** playing Ink events may be slow. Budget: the new suite under 5 minutes.

### Executor review of 2.10a (2026-12-22) and answers
Verdict: agree with changes.

| # | Point | Answer |
|---|---|---|
| 1 | Hunts pay a flat 40 stones and no materials, so income and gathering missions are wrong | **Partly accepted.** The pay is really 100 (40 + 3 cores sold at 20 by `apply_fight`), against about 70 (wolves) to 133 (hawks) from `BEAST_DROPS`: close enough, unchanged. World mode **adds the missing materials** at their real drop chances, for missions and for sale, booked as their own source. No third column. |
| 2 | Each event re-parses the Ink story: 0.5 s | **Accepted.** `EventPanel` keeps its story and resets it. This also removes a pause for the player when a second event plays in the same scene. |
| 3 | The runner's 150 s limit | **Accepted:** 2.10c moves into 2.10a. |
| 4 | Event fights, boards and director picks draw `l.rng` | **Accepted:** content actions use their own stream; `auto_win` is set per fight from the bot. |
| 5 | The arrival order lives only in `residence.gd` | **Accepted:** one core function, used by the scene and the bot. |
| 6 | Settings (event density, toggles) leak in | **Accepted:** pinned, restored, never saved. |
| 7 | A bot that does everything is a completionist | **Accepted: two profiles.** *Typical* takes each optional activity half the time; *completionist* always. Minutes are judged on *typical*; stones and source share on both. |

### 2.10a result (2026-12-22, checked by the lead: 30 suites, same numbers on a second run)
Medians over 20 lives per start; everyone reaches Foundation, no deaths, no stalls.

| | Qingxu | Xuanji | Xuesha | Wanderer |
|---|---|---|---|---|
| Core loop only: minutes | 22.7 | 24.2 | 26.0 | 23.1 |
| Typical (half the content): minutes | 65 | 132 | 150 | 80 |
| Completionist: minutes | 116 | 188 | 227 | 117 |
| Stones left, core / typical / completionist | 58 / 1,058 / 2,734 | 173 / 3,270 / 5,151 | 158 / 3,530 / 5,554 | 138 / 1,291 / 3,008 |
| Largest stone source (typical) | bounties 37% | hunts 52% | hunts 59% | hunts 31% |

**Lead's reading: true direction, exaggerated size.**
- Mission hunts are played **on top of** the normal hunts; a real player lets one count for both (30–42 of the disciples' minutes).
- The bot goes home after every errand, which adds roads and travel events.
- It never buys equipment or most pills, so the surplus is overstated.
- Event time is an estimate (40 s to read, 90 s per fight), and event fights give no loot here.

**2.10b decision (you, 2026-12-22): no tuning.** The 20–30 minutes mean the **core loop only**; content is extra time the player chooses. Stones stay as they are and are judged at the playtest (a full spirit-grade set costs about 2,500, which the bot never buys).

**2.10e review (lead, 2026-12-22):** 64 shots, 1920×1080 and 2520×1080, text 120% and 140%. Layouts hold. Defects sent to the executor: Treasure Pavilion dialog cut off at 140%; map "Character (C)" button off screen at 140%; the map legend covers Mistvenom Marsh; "−-1% damage taken"; "Wanbao City, Wanbao City". Left for the art redo (`DESIGN/18`): the white patch by the boots of the male equipment figure.

### 2.10 closed (2026-12-22)
2.10d: "Dark path" switch in Settings (off by default), extra play-through tests. 2.10e: all five screen defects fixed, `tests/render_screens.gd` scans every screen. 2.10f: Windows build exported and its package run (title, creation, combat: no errors); 30 suites pass on the same code. Delivered with the checklist.

## 12. M1b.2c playtest, round 1 (you, 2026-12-22): fix before you play on
| Your note | Decision | Rules *proposed* |
|---|---|---|
| "Names should be surname and name, like Chinese names" | **Two boxes, surname first, plus a random button.** Letters only. People address you by situation (`DESIGN/16`) | About 60 real surnames including double ones (Ouyang, Sima, Shangguan…); at least 40 given names each for men and women, one or two syllables ("Mo", "Qingyun"). A name you typed is never replaced; an untouched default or random name changes with the gender. An empty box is allowed for one of the two; both empty gives a random name. Old saves: the first word is the surname |
| "Page 3, back to 2, page 3 again: my stats stay the same" | **Going back and returning rolls again, with all rerolls restored** | Fate only. Coming **forward** onto page 3 again rolls a new root; coming forward onto page 4 again rolls new talents and attributes; that page's rerolls refill and its ceremony plays. Going **back** onto a page, or jumping over it with the step bar, changes nothing, so you can look back from page 5 without losing your roll. In Choice nothing you picked or placed is lost. One line on the page says so |
| "Please check all pages" | Every page is tested forward, back, by step bar, and through the menu | Name, gender, start, difficulty, death mode and slot always stay as set; leaving to the menu starts afresh |
