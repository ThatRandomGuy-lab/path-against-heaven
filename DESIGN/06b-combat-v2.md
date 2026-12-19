# Combat v2: Top-down Action RPG with Bullet Elements (✅ approved 2026-12-19)

From your M0 gate feedback and redesign questions Q1–Q12 (2026-12-19). This doc **replaces §6 "Combat" of `06-systems.md`** and changes parts of Phases 1, 8 and 9 (see §10).

## Your feedback on M0

1. Android is set aside. The game is **PC only** (Windows and Linux) for now.
2. You want fighting to feel like a 2D action RPG, not a fixed side-view duel screen.
3. Automatic skills must be a choice, never on by default.
4. Fighting should be more like Tale of Immortal.

---

## 1. View and movement (Q5, Q9, Q10)

### Camera and projection

- **3/4 top-down**: the ground is seen from above at an angle, and characters are seen from the front and side (like Tale of Immortal or Stardew Valley).
- The camera follows the player smoothly, with a slight lead toward the mouse cursor.

### Character facing

- **ToI-style left/right flip.** Characters move in 8 directions, but the figure only faces left or right, toward the mouse while you're attacking or along the direction of travel otherwise.
- One image per character, so the **M0 cut-out rig pipeline is reused**. The M0 bodies are already three-quarter view.

### Depth, shadows and hitboxes

- Characters are drawn in order of their feet position (Y-sort), so whoever is lower on screen is drawn in front.
- Every figure has a ground shadow.
- **Hitboxes are ellipses at the body footprint.**
- Projectiles travel on the ground plane but are drawn at chest height.

### Flight

- From Foundation Establishment, flying (on a sword or on qi) becomes a **movement state**: faster travel, and you can cross water and chasms on action maps.
- In combat it works as a dash or hover that dodges ground hazards.
- No vertical gameplay layer.

## 2. Controls (Q11): mouse and keyboard only

| Input | Action |
|---|---|
| **W A S D** | move (8 directions) |
| **Mouse** | aim |
| **Left click** (hold to repeat) | **Basic Art**: your element × form attack (§3) |
| **Right click** | **Ultimate** |
| **Space** | **Movement art**: dash, blink or cloud step, with invincibility frames; uses stamina charges |
| **1 – 4** | technique slots |
| **R** | flying swords and treasures: launch command |
| **Q** | swap loadout (3 saved) |
| **Tab** | auto-battle on or off |
| **Esc** | pause / AI settings |

There is no gamepad and no touch for now. The M0 touch pad and gamepad bindings are removed from the build.

## 3. Basic attack (Q3, Q8): element × form

Every character and NPC attacks with **what they cultivate**:

- The **element** comes from your spiritual root and main cultivation art.
- The **form** comes from your equipped Martial Art. A pure caster uses the **Spell** form instead.

### Forms

| Form | Shape (aimed at the cursor) | Range | Feel |
|---|---|---|---|
| **Sword** | sword-qi crescent that flies and pierces 1 target | medium | balanced |
| **Saber / Blade** | wide arc slash in front | short | heavy, cleaves crowds |
| **Spear** | long line thrust, pierces everything on the line | medium-long | precise |
| **Fist** | rapid close bursts, knockback on the 3rd hit | short | fast, combo-like |
| **Palm** | cone shockwave | short-medium | crowd control |
| **Finger** | thin fast needle or beam | long | sniping, low damage per hit |
| **Spell** (no martial art) | element bolt or orb with the element's behaviour | long | caster |

### Elements

These follow the roots in `06-systems.md` §3.

| Element | On-hit behaviour |
|---|---|
| **Fire** | burn (damage over time); spell form explodes in a small area |
| **Water** | slow; spell form arcs like a whip |
| **Metal** | armour break; higher crit chance |
| **Wood** | poison, plus a small heal on hit |
| **Earth** | heavy knockback or stun build-up; spell form leaves a rock pillar |
| *Lightning (variant)* | chains to 2 nearby enemies |
| *Ice (variant)* | stacking chill → freeze |
| *Wind (variant)* | projectile speed, push-back |
| *Blood (variant, demonic)* | life steal; costs a little HP to cast |

**Example:** Fire + Sword gives flaming sword-qi crescents that ignite targets. A Heaven-grade Water root caster with no martial art fires water whips that slow.

NPCs build their basic attack the same way from their simulated root and arts, so every enemy cultivator fights differently.

## 4. Loadout (free collection kept from Phase 6)

**One loadout contains:**

- **Basic Art:** one Martial Art, or none for the Spell form;
- **Movement Art;**
- **Ultimate;**
- **4 technique slots:** arts, mind or divine-sense arts, area spells, shields, heals;
- the **flying-sword and treasure set** (bonded treasures, up to your divine-sense limit).

You can learn any number of arts and save **3 loadouts**, swapped mid-fight with a 3-second cooldown.

*(Change from Phase 6: there were "6 combat technique buttons". Now there is a Basic + Ultimate + Movement + 4 slots, which fits the mouse layout.)*

## 5. Random art affixes (Q2)

**Affix count by grade.** Every manual you find **rolls affix entries** by its grade, and the same art differs from copy to copy:

| Grade | Affixes |
|---|---|
| Mortal | 0–1 |
| Spirit | 1–2 |
| Earth | 2–3 |
| Heaven | 3–4 |
| Jiuchong | 4–5, plus 1 unique legacy affix |

**First affix pool (about 30 entries).** Examples:

| Category | Affixes |
|---|---|
| Projectile | +1/+2 projectiles, pierce +1, bounce, homing, split on hit, return like a boomerang |
| Area | +25% area, lingering field, pull-in |
| Element | +burn, +chill, +chain, +poison duration, element conversion (e.g. becomes Lightning) |
| Economy | qi refund on hit, −15% cooldown, cast speed |
| Sustain | life steal, shield on kill, heal on crit |
| Conditional | +damage vs. stunned, +damage at full HP, berserk below 30% HP |

**Rules:**

- **Mastery** (Novice → Perfected, from Phase 6) unlocks the affix slots. A Novice copy shows its affixes greyed out.
- Affixes can be **rerolled or transferred** later with rare materials, via the refining and alchemy crafts. Details belong to the M1 economy work.
- Each affix is a data entry (JSON) that modifies an art's projectile parameters, so the system is fully data-driven.

## 6. Bullet element (Q7): grows with realm

> **Superseded 2026-12-19** by `06c` §11.1: every attack is aimed. Enemies don't spray rings or spirals; each boss has one radial ultimate per fight.

| Realm | Enemy attacks | Your arts |
|---|---|---|
| **Qi Condensation** | telegraphed single shots, short bursts, melee lunges | 1–2 projectiles |
| **Foundation Establishment** | patterns: fans, lines, rings of 8, delayed mines | affixes multiply shots |
| **Core Formation** | spirals, rings of 16, sword storms; bosses have phases | ultimates fill the screen |
| **Nascent Soul** | **bullet-hell phases** (dense rotating patterns, safe-lane puzzles), Envoy-grade boss patterns | |

**Readability rules:**

- Enemy bullets are high-contrast and colour-coded by element.
- Big attacks are always telegraphed on the ground.
- The player's own effects are drawn semi-transparent during bullet-hell phases, so they never hide enemy bullets.

**Performance:** bullets are batched (drawn by the engine in groups), with a target of **2,000+ active bullets at 60 fps** on a mid-range PC.

## 7. Auto behaviour (Q4): off by default

- **Nothing fires by itself.** This includes the flying swords: by default they orbit and wait for **R**.
- In the loadout screen, each skill, and the flying-sword set, has an **Auto** toggle. Only skills you switch on are cast automatically when ready, and the toggle is saved per loadout.
- **Auto-battle** (Tab) stays a separate choice, with the M0 settings: presets, IF/THEN rules, priority and auto-resolve.

## 8. Where fighting happens (Q6): hybrid

| Place | How you fight |
|---|---|
| **Hunting grounds, dungeons, ruins, secret realms** | **Explorable action maps**: walk the map in real time and fight enemy packs and elites where you meet them; loot drops in the world |
| **Story and event fights** (duels, ambushes, rival duels, tribulations, heart demons) | a top-down **battle arena** opened from the event |
| **Towns, sects, markets** | illustrated scenes, as in Phase 1 |
| **World map** | painted travel map, as in Phase 1 |

**Action maps (Q12): tiles plus painted props.**

- **Ground:**
  - Each region has 3–5 **tileable ground textures** (grass, stone path, sand, marsh mud, snow).
  - A splat shader blends them, so there is no visible grid.
- **Props:** AI-painted props and decorations — trees, rocks, shrines, ruins, bones, banners.
- **Layouts:**
  - Story areas are **hand-laid**.
  - Dungeons and secret realms are **procedurally assembled** from room templates, so they differ every visit.
- Enemies come from the NPC and beast simulation, so the same wolf pack can still be there if you return.

## 9. What carries over from M0

| M0 piece | Status |
|---|---|
| Godot 4.8, PC exports, test runner, git | ✅ kept (Android export dropped) |
| Ink runtime, NPC simulation, saves | ✅ kept unchanged |
| Cut-out rig pipeline and the m_base/wolf rigs | ✅ kept: left/right flip in a top-down world |
| FighterBrain (presets, gambits, priority, auto-resolve) | ♻️ adapted to 2D movement and mouse-style aiming |
| Technique data, loadouts, statuses | ♻️ restructured into element × form, ultimate, movement and 4 slots, plus affixes |
| Side-view arena, gravity/jump, touch pad, gamepad, the 3-hit melee combo | ❌ removed |

## 10. Impact on approved docs

- **Phase 1:**
  - Platforms: **PC only** (Android moves to the backlog).
  - Combat: **top-down 3/4 action** replaces the side-view arena.
  - Locations: action maps are added (hybrid).
- **Phase 6:**
  - §5 Arts: the basic attack is element × form; affixes added; loadout shape changed.
  - §6 Combat: replaced by this doc.
  - §10 NPC sim: the phone performance budget no longer applies; the PC budget is looser.
- **Phase 8 (art):**
  - Rig bodies are 3/4 figures facing one way.
  - **New asset types:** tileable ground textures (about 4 per region), props (about 30–50 per region), arena floors, top-down enemy figures.
  - The background share of the Buzz budget is partly re-split toward tiles and props.
  - Side-view battle backgrounds are no longer needed.
- **Phase 9:**
  - The M0 gate is **not passed**. A new milestone, **M0b: top-down combat prototype**, comes before M1 (§11).
  - Builds are Windows and Linux only.

## 11. M0b: top-down combat prototype (proposed tasks)

| # | Task | Size |
|---|---|---|
| b.1 | Top-down movement: WASD, Y-sort, shadows, footprint collision, camera follow with mouse lead | M |
| b.2 | Mouse aim; Basic Art for **3 forms** (Sword, Palm, Finger) + **Spell**, × **3 elements** (Fire, Water, Lightning) | L |
| b.3 | Ultimate (right click), Movement art (Space), 4 slots, flying swords on R; **auto toggles off by default**; loadout screen with per-skill Auto | M |
| b.4 | Affix system: data-driven entries (~12 for the prototype), rolling by grade, applied to projectiles; a loot drop to test it | M |
| b.5 | Bullet engine (batched) and enemy patterns: shots, fans, rings, spiral; telegraphs; benchmark with 2,000 bullets | M |
| b.6 | Small action map: ground splat + placeholder props, 3 enemy packs (wolves, a rogue disciple, an elite caster) + a boss with a bullet phase | L |
| b.7 | Top-down battle arena for an event duel (rival); auto-battle and AI adapted to 2D | M |
| b.8 | Art Batch 0b (with your approval): ~3 ground textures + ~10 props for the test map; reuse the m_base and wolf rigs | S (~60 Buzz) |
| b.9 | Windows + Linux builds and a report; your playtest gate | S |

## Risks

- **Ground and prop art consistency** from AI generation: tileable textures need a seamless-making step (offset blending) in the art tool. Tested in b.8.
- **Left/right-flip figures moving "up" the screen** can look stiff. ToI accepts this; we add a small bob and lean.
- **Writing and events** are mostly unaffected. Ambush and duel events now open the top-down arena instead.
- **Scope:** action maps add a level-building workload (hand-laid story areas). Procedural assembly keeps dungeons cheap.
