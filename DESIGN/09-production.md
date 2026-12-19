# Phase 9: Production Plan (✅ approved 2026-12-19)

> **Superseded in part by `06b-combat-v2.md` (approved 2026-12-19):** M0 gate not passed (redesign). New milestone **M0b: top-down combat prototype** (tasks in `06b-combat-v2.md` §11) comes before M1. Builds are Windows and Linux only; the APK is dropped.

Decisions from Phase 9, Q1–Q4 (2026-12-19). This doc turns design Phases 1–8 into milestones.

## Working rules

- **Every milestone has a gate.** At the end of each one you get:
  - a debug APK and a Linux/Windows build;
  - a test report: bot runs, performance numbers, event coverage.

  You approve before the next milestone starts.
- **Content decisions still go through questions first.** Names, event text direction and CG concepts are asked before they're written.
- **Git:** a local repo in the project folder, with one commit per task. A private GitHub repo is available any time you ask for one. Until then, work is at risk if this cloud container resets.
- **Buzz:** spent only inside an approved batch cap, and logged in `art/BUZZ_LOG.md`.

## Engine layout (target)

```
path-against-heaven/
  DESIGN/                 design docs (approved)
  project/                Godot 4 project
    scenes/               WorldMap, Location, Battle, Event, Cultivation, Sect, UI
    scripts/              core/ (time, save, rng), sim/ (npc, market, attention, director),
                          combat/ (rig, ai, gambits), systems/ (arts, crafts, treasures),
                          ink/ (runtime bridge, externals)
    data/                 json: realms, roots, arts, items, regions, factions, npcs
    ink/                  .ink sources → compiled .json
    art/ audio/ fonts/
  tools/                  civitai_gen.py, ink lint, coverage bot, balance bot, sim bench
  builds/                 apk + pc exports
```

---

## M0: Tech prototype (no story content)

**Goal:** prove the four biggest risks before any content work.

**Gate:** you play the prototype APK and approve it.

| # | Task | Size | Depends on |
|---|---|---|---|
| 0.1 | Install Godot 4 (headless) and the export templates; configure the Android SDK and a debug keystore; produce a "hello" APK plus a Linux build | M | network (GitHub) |
| 0.2 | Git init, `.gitignore`/`.gitattributes`, folder layout | S | — |
| 0.3 | **Ink runtime test:** inkgd on Godot 4, with a sample event that uses tags, variables, external functions and the `adult_ok` guard. Fallback decision: Godot .NET with GodotInk | M | 0.1 |
| 0.4 | **Art Batch 0** (≤ 50 Buzz): 2 companion portraits, 1 background, 1 side-view rig body, 1 protagonist layer test. Record the real cost per image | S | the Civitai key (already saved) |
| 0.5 | **Rig pipeline:** background removal, mask slicing, Skeleton2D + Polygon2D, then idle/run/attack/hit animations | L | 0.4 |
| 0.6 | **Combat slice:** one fighter vs one enemy in the side-view arena; qi/stamina/HP; dodge; 6-button loadout with swap; touch, keyboard and gamepad | L | 0.5 |
| 0.7 | **Auto-battle:** presets, gambit rules, priority, auto-resolve | M | 0.6 |
| 0.8 | **Simulation benchmark:** 300 T1 + 3,000 T2 NPCs and the 12-region market; monthly tick under 50 ms on a phone (measured in the APK) | M | 0.1 |
| 0.9 | **Save/load:** versioned JSON, one migration test, world plus character list | S | 0.8 |
| 0.10 | Prototype report: performance, Buzz cost, risks, go/no-go for rigs and Ink | S | all |

**Exit criteria:**

- The APK runs on your phone.
- Combat feels responsive.
- Ink works, or the fallback is chosen.
- The simulation tick is within budget.
- The real Buzz rate is known, so the Phase 8 split can be rescaled.

## M1: Core systems (greybox)

Built with greybox art and placeholder text:

- time and calendar, lifespan and ageing;
- realms, layers, roots, seclusion, breakthroughs, a tribulation fight (lightning waves plus the heart-demon duel);
- arts (free collection), mastery, loadouts;
- treasures (grades, refining, bonding);
- alchemy and talismans (refining and formations as a basic version);
- world map travel and locations;
- the Ink event player, the trigger pools and the director;
- fortune, destiny threads, attention meter, karma and Dao heart;
- the market and economy;
- NPC tiers with promotion and demotion;
- journal and Chronicle;
- settings: 18+ toggle, dark toggle, event density, Dao Insight, difficulty modes, death mode.

**Size:** XL, split into about 25 tasks when the milestone starts.

**Gate:** a greybox build where you can live a whole Qi Condensation life.

## M2: Vertical slice content (Beta 1 content)

- **Writing (each block is preceded by a question round):**
  - 3 origin prologues and Act 1 for all 3 origins;
  - Qinghe and Yunmu event pools (~100);
  - minor fortunes;
  - 4 destiny templates;
  - Bai Ruxue and Tuoba Lie pools;
  - rival Duel 1;
  - faction boards for Qingxu, Xuanji and Xuesha.

  About 150 events in total.
- **Art Batch 1** (≈ 700 Buzz): casts, 2 regions, the protagonist kit, rig templates, slice CGs.
- **Audio:** the first ~8 CC0 tracks and an SFX set, plus `LICENSES.md`.
- **UI:** the ink-and-parchment theme pass.

## M3: Beta 1 (QA and release)

- **Bots:**
  - balance bot (progression speed, fortune exploit, loadout exploit);
  - Ink coverage bot;
  - age and consent guard test (every adult-tagged knot is blocked when any participant is under 18 or the toggle is off);
  - save migration test.
- **Performance pass** on your phone.
- **Builds:** a signed debug APK and Windows/Linux builds.
- **Hand-off:** you playtest, and the feedback is triaged into a list.

## M4–M6: Expansion betas, one per act

| Milestone | Content | Art |
|---|---|---|
| **M4 Beta 2** | Act 2 (Frontier): Wanbao, Tiexue, Piaodao and Baishou, 2 companions, first world events, auctions, Old Liu's arc | Batch 2 |
| **M5 Beta 3** | Act 3 (Fallen Sect): Xuezhao, Haigu and Xuanfeng, origin reveals, sect founding and management, 2 companions | Batch 3 |
| **M6 Beta 4 / Release Candidate** | Act 4 (Tianhen): Ruins, Tianhen and Gate, the last 2 companions, rival finale, Envoy cliffhanger, ending matrix and carry-over save | Batch 4 |

## M7: Release 1.0

- polish;
- full regression bots;
- signed release APK and PC builds;
- changelog.

---

## Effort and scope reality check

| Area | Size |
|---|---|
| Systems code (M0 + M1) | ~40–60 tasks across several sessions |
| Events | ~870 in total, of which ~150 in M2; ≈ 15–20 writing sessions overall |
| Art | ~1,900 generations within the 3,000 Buzz cap |
| Overall | The full release is a multi-month project at this pace. Beta 1 (M0–M3) is the first realistic target. |

**Biggest risks, and the milestone that addresses each:**

1. Combat rig quality: M0.5–0.6.
2. Ink on Godot 4: M0.3.
3. Simulation and market performance on phones: M0.8.
4. Writing volume: templates and the batch order.
5. Container resets: git, plus GitHub when you're ready.
