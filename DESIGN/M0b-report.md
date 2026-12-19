# M0b Top-down Combat Prototype — Report (2026-12-19)

**Status: complete — awaiting your playtest and approval (milestone gate).**

## Builds (PC only)

| Build | File |
|---|---|
| Windows | `builds/path-against-heaven-m0b-windows.zip` (single exe) |
| Linux | `builds/path-against-heaven-m0b-linux.tar.gz` |

In the menu you pick an **Element** (9) and a **Form** (7), then a mode:

- **Explore: Baishou Forest hunting ground** (action map):
  - 3 enemy packs:
    - spirit wolves and a Wolf Alpha at the den;
    - a Rogue Disciple (Fire + Sword) with a wolf;
    - a Tide Adept (Water + Spell) with 2 wolves.
  - The **Rogue Elder (Core Formation)** boss at the shrine clearing, with a bullet-hell phase below 50% HP.
- **Event duel: Rival Disciple** (top-down arena; the rival is Lightning + Finger, with a flying sword and dodges).
- **Bullet stress test** (boss spirals and rings non-stop; you can't die).
- **World-sim benchmark.**

**Controls:**

| Key | Action |
|---|---|
| WASD | move |
| Mouse | aim |
| Left click (hold) | basic art |
| Right click | ultimate |
| Space | movement art |
| 1–4 | techniques |
| R | flying swords |
| Q | swap loadout |
| L | loadout and Auto toggles |
| Tab | auto-battle |
| Esc | AI settings / auto-resolve |

## What was built (combat v2)

| # | Task | Result |
|---|---|---|
| b.1 | Top-down movement | 8-direction WASD, Y-sorted figures with ground shadows, collision with solid props and map bounds, elliptical arena wall, camera follow with mouse lead |
| b.2 | Element × form basic art | All **7 forms × 9 elements** work: Sword crescents, Saber cleaves, Spear pierce lines, Fist bursts with a 3rd-hit knockback, Palm 5-shot cone, Finger needles, Spell orbs. Elements: burn, slow, crit and armour break, poison and heal, knockback and stun build-up, chain, chill and freeze, speed and push, life steal with HP cost. Enemies use the same rule. |
| b.3 | Skill layout | **Ultimate** on right click (Nine Heavens Thunder / Ten Thousand Swords), **movement art** on Space (Cloud Step dash / Shadow Blink), **4 technique slots**, **flying swords** on R, 3 loadouts. **Nothing fires by itself**: every skill and the flying swords have an Auto toggle in the loadout screen (L), OFF by default. |
| b.4 | Random affixes | 15 affixes (+projectiles, pierce, bounce, homing, split, size, qi refund, haste, life steal, burn, chain, crit, execute, damage). Rolls by grade (Mortal 0–1 … Jiuchong 4–5); mastery gating is implemented. Enemies drop **manuals with rolled affixes**; pick them up and equip them as your basic art. |
| b.5 | Bullet engine | Packed-array storage with engine-batched drawing. **3,092 live bullets step in 6.2 ms** (p95) on the logic side. Enemy bullets have a white core, a coloured body and a dark outline for readability; your bullets are additive and lighter. Patterns: aimed shots, fans, rings, spirals, delayed mines and telegraphed area strikes. |
| b.6 | Action map | 4,200 × 2,800 hunting ground: a ground shader (forest palette, painted detail, dappled light, a winding dirt path), props from Batch 0b, 3 packs with pack aggro and leashing, a 2-phase boss. |
| b.7 | Arena and AI | Top-down arena for event duels. A new 2D AI handles spacing, strafing, bullet dodging, technique priority and boss phases. Auto-battle keeps its 4 presets, IF/THEN rules (new condition: "bullets about to hit me"), priority list and auto-resolve. |
| b.8 | Art Batch 0b | **60 / 60 Buzz** (see the art issues below) |
| b.9 | Builds and report | Windows and Linux builds, this report |

## Bot results (headless, auto-battle)

| Test | Result |
|---|---|
| Idle player, nothing toggled | **0 skills and 0 flying swords fired**. Switching Auto ON for slot 1 makes it fire. |
| Arena duel, Fire + Sword | 6/6 wins, average **36 s** |
| Arena duel, Lightning + Finger | 6/6 wins, 46 s |
| Arena duel, Water + Spell | 5/6 wins, 48 s |
| Arena duel, Earth + Palm | 2/6 wins, 56 s (Palm is weak; tune in M1) |
| Boss (Core Formation elder) | reaches the bullet-hell phase every run; the auto-player wins at 48–60 s with about 60 of 420 HP left (2 seeds) |
| Same seed twice | identical results |

## ⚠️ Art issue that needs your decision

The art model (WAI-illustrious) is an **anime character model**. In Batch 0b:

- **What worked:** the props log, shrine, wolf den and pillar.
- **Textures:** all 3 ground textures came out as scenes with people in them.
- **Trees and bush:** the 2 trees and the bush came out as people lying on the ground.
- **The fix attempt:** adding the "no humans" tag stopped the people, but the texture still came out as a perspective scene and the tree's edges were clipped by the image border.
- **What the build uses for now:**
  - the ground is generated in code from that render's moss detail plus noise;
  - the forest uses one tree with faded edges, repeated.

So Baishou looks repetitive. Environment art needs a different approach (a question follows).

## Known issues

- Figures are still the side-view rig; moving up or down uses the same run cycle (ToI does this too).
- The afterimage is a plain rectangle, and the effects are simple shapes.
- Balance is first pass: Palm forms are weak, and the boss is tough for Qi Condensation.
- The wolf den image includes a sleeping white wolf, which can read as an enemy.
- `art/raw` (generated originals) is still not in git. A private GitHub repo would protect it.
