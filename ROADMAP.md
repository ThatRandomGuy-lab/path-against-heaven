# Path Against Heaven: Roadmap

Plan-first process: every phase is a question round, then a written design doc, then your approval, before anything is built.

| Phase | Topic | Status |
|---|---|---|
| 1 | Foundation | ✅ approved (`DESIGN/01-foundation.md`) |
| 2 | Identity: title, tone, premise, art style, 18+ scope | ✅ approved (`DESIGN/02-identity.md`) |
| 2b | **Combat prototype** (one rigged fighter vs one enemy; de-risks the art pipeline) | ✅ delivered as part of M0 (`DESIGN/M0-report.md`) |
| 3 | World: map, regions, sects, realms, cosmology | ✅ approved (`DESIGN/03-world.md`) |
| 4 | Characters | ✅ approved (`DESIGN/04-characters.md`) |
| 5 | Plotline: acts, routes, endings | ✅ approved |
| 6 | Systems: cultivation, combat, lifespan, Dao, economy, difficulty modes | ✅ approved |
| 7 | Events: story beats, world events, encounters, quests, scenes | ✅ approved |
| 8 | Art and audio asset plan | ✅ approved |
| 6b | Combat v2: top-down ToI-style action RPG (`DESIGN/06b-combat-v2.md`) | ✅ approved |
| 6c | Combat v2.1: reference adoption (`DESIGN/06c-combat-v2.1-references.md`) | ✅ approved; M0c built |
| 9 | Production milestones, build, test, release | ✅ approved (`DESIGN/09-production.md`) |

## Combat prototype passes (from your playtests)
| Pass | Focus | Status |
|---|---|---|
| M0b–M0c | Top-down ToI combat, duel layout, companions, auto-battle | ✅ |
| M0d | Aimed attacks only, invited allies, clean ground, window/menu | ✅ |
| M0e | Dissolving bodies, readable text, projectile per form × element, solid props | ✅ |
| M0f | Painted loot icons + 70 painted projectile paths (Anima), pure-qi path | ✅ approved ("combat looks good for now") |
| M0g | Animation pass: rig v2, flowing keyframed motion, 3-hit chains, technique animations, impact feedback, painted-frame demo (`DESIGN/M0g-report.md`) | ✅ reviewed ("combat looks better now") |
| M1a | Cultivation life loop + greybox character creation (3 origins) + animation polish (`DESIGN/M1a-report.md`) | ✅ playtested |
| M1a.1 | Playtest revisions: Hunt with 5 hunting grounds + kings, 4 new beasts on cut-out rigs, materials, market/sect store, loot magnet, combat stats, seclusion slider, passive cultivation (`DESIGN/M1a1-report.md`) | ✅ playtested ("all feel right") |
| M1a.2 | Breakthrough pity, easier + shorter hunts | ✅ built (included in M1b) |
| M1b | Painted world map (starter five regions), click-to-travel, locations with qi density, caves + seclude anywhere, town markets, Ink event player + director + journal, travel ambushes, Beast Tide world event, 18+ toggle + guard + 2 test scenes, 16 illustrated events (`DESIGN/11-m1b-world-map-events.md`, `DESIGN/M1b-report.md`) | ✅ playtested |
| M1b.1 | Foundation quality, heart demon by Dao heart + items, flying treasures, basic equipment, character screen, tavern/Chronicle, full UI/HUD polish (`DESIGN/12-m1b1-polish.md`, `DESIGN/M1b1-report.md`) | ✅ playtested (8 notes → M1b.2) |
| M1b.2 | **Cultivator identity + world content** (`DESIGN/13-m1b2-identity-world.md`), three builds: **2a** five-element roots with per-element purity, 12 mutated roots, 14 physiques + 10 bones (3 awakenings, skills, auras), 8 special eyes, 4 cursed physiques (curable doom), 9 attributes, training, root-testing ceremony, inspection, bug fixes · **2b** 11-slot paper doll + artifacts, body forging path (9 stages), demonic methods (devour, sacrifice, plunder, body seizing), karma/impurity/infamy, bounty hunters · **2c** ruins, mission boards, bounty board, Xuesha raids, ~16 events, stat-gated options | 2a ✅ playtested · 2b ✅ playtested (+ playtest fixes, talent functions, `DESIGN/14`, `DESIGN/M1b2b-report.md`) · 2c ⏳ approved as one combined build: free creation with 4 starts + 12-point Choice, black seed for all, QC in ~25 min, auto dodges telegraphs, keys 1–5 in auto, Settings on title, plus the world content (`DESIGN/15-m1b2c-starts-pace-world.md`) |
| M1b.3 | **Living sects** (`DESIGN/19-m1b3-living-sects.md`, your r2 notes): bigger text, homes instead of origins, examination sets rank by root, hidden root, allowance, real sect tasks, deep NPCs, new art and motion in the game | 🟡 parts A–D built, playtest build 1 out; next F1 fighters and portraits, E people, then playtest build 2 |
| M1c+ | Remaining M1 core systems (arts collection/loadouts, treasures, crafts, market, NPC tiers, karma/fortune, legacy, settings) in playable sub-builds | ⬜ |
| M2 | Character art round: final protagonist + cast; full painted frame sets per design (~270 frames ≈ 1,100 Buzz each, paint-over pipeline), rig v2 for the rest; beasts + enemy attack sprites | ⬜ |

## Ideas / Backlog
- Heavenly flames: capture and refine natural flames (with M1c alchemy)
- Soul clone / avatar (Nascent Soul)
- Restrictions craft (with formations)
- Reincarnation memories: the mortal's past-life memories unlock arts and attributes each realm
- Ancient bloodlines with 1–9 stars (researched, not picked yet)
- Voluntary body seizing at Nascent Soul (the death escape comes in M1b.2b)
- The black seed mutating the mortal's root (story beat; the only road to Chaos for the mortal)
- Rebindable keys for the new V/B/Z/C skills
- Android port (set aside 2026-12-19; Godot export + touch pad from M0 kept in git history)
- Gamepad support
- Character LoRAs if tag consistency drifts; AI-generated music
- Deep sect management (territory, diplomacy, wars)
- Separate combat-difficulty slider; cloud save sync
- 5-stage companion routes (Meet → Trust → Personal quest → Bond → Vow) layered over the open-ended event pools
- Fate of the Jiuchong Sect Master; the full purpose of the seed (sequel)
- 4 more origins after launch: massacre survivor, fallen genius, demonic-path orphan, Heaven-chosen Dao
- Per-preset protagonist CG variants (after the art pipeline is proven)
- Painted enemy attack sprites (wolf claws, Moonfall crescent, hit impacts, boar charge dust, venom glob, boulder): with the monster art round
- Skill slots Q/E/R/F unlocked by learning manuals (unlocked for beta, your M1a note)
- Crafting with beast materials (tusks, venom sacs, feathers, hides, pelts): with M1c crafts
- Reroll the Thundercloud Cliffs ground texture if it reads too busy
- Gender-aware event illustrations (e.g. the roadside fire with Lan Qiu or Shen Ye), once player looks are final (M2)
- Spirit veins, sect founding and formation arrays as better cave options (later realms)
- Cloud Boat icon (when it becomes obtainable); reroll the iron sword icon speck; a plated Qi Restoring Pill dish
- UI: animated transitions between screens, sound for buttons (with the CC0 audio pass)
- Optional rerolls: earth spell (reads as a golden drill), palm fan clutter at the cast
- M2 note: appearance customization vs painted frame sets (each look needs its own frames) → propose appearance presets
- Later realms 5–9 (Spirit Transformation → Dao Origin) and other worlds beyond Liufang
- 4 more origins' casts (rival, villain, mentor) when those origins are added
- Switch scenes from sensual-fade to fully explicit (your call, later)
