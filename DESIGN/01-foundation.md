# Phase 1: Foundation (✅ approved 2026-12-19)

> **Superseded in part by `06b-combat-v2.md` (approved 2026-12-19):** Platforms are now **PC only** (Windows and Linux); Android is set aside in the backlog. Combat is a **top-down 3/4 action RPG with bullet elements** (Tale of Immortal-like), not a side-view arena. Locations are hybrid: explorable action maps for hunting grounds, dungeons and secret realms; arenas for event fights; illustrated scenes for towns and sects. Controls: mouse + keyboard only.

Project folder: `games/path-against-heaven/` (title chosen in Phase 2).
The previous game is archived at `games/xianxia-v1-archive/`. Only proven tech may be reused from it: the save system pattern, the Civitai art pipeline, the Android build know-how and the balance-bot approach. No design, story or names are carried over unless re-approved.

## Decisions

| # | Topic | Decision |
|---|---|---|
| Q1 | Relationship to Er Gen | **Inspired, all original.** Er Gen-style mechanics and feel, with an original world, cast, names and lore. No canon characters, places or terms. |
| Q2 | Tonal model | **Renegade Immortal:** cold, ruthless, lonely path; slow grind; loss, karma, defying Heaven. |
| Q3 | Old build | Archived; tech may be reused. |
| Q4 | Engine | **Godot 4** (GDScript). |
| Q5 | Genre | **Open-world xianxia RPG.** Story RPG plus 2D action. Free roaming: the main story is optional and can be ignored. Random world events, destiny and fortune (fateful encounters, treasures, calamities) drive emergent play. |
| Q6 | Visual style | **2D illustrated** (painted backgrounds, portraits, CGs; AI-generated with a consistent style guide). |
| Q7 | Scope | Long-term: full epic to the peak realm. **First release: mid-size**, up to Nascent Soul or Spirit Severing, about 8–12 h. |
| Q8 | Distribution | **Personal Android APK + PC (Windows/Linux).** No store builds, so 18+ content needs no store censoring. |
| Q9 | World presentation | **Painted world map** you travel freely across; locations open illustrated scenes, events, shops and fights. |
| Q10 | Combat | **Real-time action**, with an AI auto-battle option. |
| Q11 | Time | Hard lifespan is the main mode: every action and journey costs time, and you can die of old age. Soft lifespan is an easier difficulty. |
| Q12 | Death | **The player chooses at the start** (difficulty or path modes, detailed in Phase 6). |
| Q13 | Battle view | **Side-view arena** over the location's painted background. Fighters are 2D cut-out rigs built from layered AI art and animated in Godot, with flying swords, spells and particle VFX. |
| Q14 | Orientation and controls | **Landscape.** Phone: virtual joystick plus technique buttons. PC: keyboard/mouse and gamepad. |
| Q15 | Auto-battle | Toggle mid-fight; auto-resolve much weaker foes; configurable AI (aggression, allowed techniques, pill and flee thresholds). Not restricted for bosses. |
| Q16 | Text | **English, novel-like prose** for scenes and events. |

## Derived technical plan (proposed)
- **Godot 4.x stable**, 2D, landscape at 1920×1080 base resolution with `canvas_items` stretch; safe-area aware UI for phones.
- **Data-driven content:** realms, techniques, items, events and dialogue live in JSON/Resource files, not hard-coded, so writing and balancing don't need code changes.
- **Scenes:** `WorldMap` (travel, time cost, events), `Location` (illustrated scene plus actions), `Battle` (side-view arena), `Dialogue/Event` (prose and choices), `Cultivation` (seclusion, breakthroughs), plus menus.
- **Saves:** JSON in `user://`, versioned with migrations from day one. Multiple slots.
- **Builds:** Godot headless export from this container, to Android APK (debug, then release-signed) and Linux/Windows.
- **Testing:** headless Godot test runner plus an automated balance bot like before.

## Biggest risks (flagged now)
1. **Real-time cut-out combat from AI art.** AI images aren't layered, so each fighter must be split into body parts (head, torso, arms, legs, weapon) and rigged. **Mitigation:** a small combat prototype early, with one rigged fighter versus one enemy, before committing the whole art pipeline. Fallback: simpler "paper puppet" or particle-heavy duels.
2. **Open world plus hard lifespan plus optional story** can feel aimless or punishing. Mitigation: careful pacing design in Phases 5–6, and the destiny and event system as guidance.
3. **Scope.** Mid-size is still large for a solo project. Strict milestones in Phase 9.
4. **Tooling here:** Godot isn't installed in this container yet (Java and the Android SDK are present). It needs installing and export templates, about 1 GB of downloads from GitHub.

## Next: Phase 2, Identity
Title and tagline, tone details, the protagonist's core premise (one line), art style specifics, 18+ content scope (explicit level, allowed kinks, forbidden list), and the safe-for-work toggle.
