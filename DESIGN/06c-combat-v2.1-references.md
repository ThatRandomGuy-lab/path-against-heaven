# Combat v2.1: Reference Adoption (✅ approved 2026-12-19)

Your 8 reference screenshots and reference questions Q1–Q8 (2026-12-19). This builds on `06b-combat-v2.md`, which stays valid: the top-down 3/4 view, element × form, affixes, bullets that grow with realm, auto toggles off by default, hybrid maps.

The references guide **layout, readability and mechanics only**. All art, names and assets stay original.

## 1. Battle look (Q1): ink-wash field + bold VFX

- **Ground and props:** muted ink-wash, in desaturated grey-green with paper grain and soft ink edges, and sparse rocks, trees and bamboo. Battlegrounds stay clean.
- **Effects:** bright and dramatic on top of the ink, so attacks read instantly. Enemy bullets keep their white-core, outlined style.
- **Set-piece effects for the prototype:**

| Effect | Use |
|---|---|
| Summoned sword wall | rows of spectral swords drop and slash |
| Spear halo | a sunburst of golden spears behind the caster that fire outward |
| Calligraphy glyph | a giant brush character (一…九, combo count or art seal) stamps on the target |
| Spirit beast summon | a translucent beast (spirit wolf) fights for a few seconds |
| Ink domain | the arena turns into a swirling ink-wash field (shader); you are buffed, enemies inside are slowed |

- **Damage numbers:** large and red, with labels **Crit**, **Breach** (armour break), **Shield N** (absorbed), **Neutralize** (blocked by a ward), **Reap ×N** (life steal), **Burn / Chill / Stun**.

## 2. Skill bar (Q2): the reference layout

| Key | Slot | Notes |
|---|---|---|
| **LMB** | Basic Art | element × form; hold to repeat |
| **RMB, Q, E** | 3 Techniques | any technique: fan, sword rain, frost ring, spike, **flying swords**, summons and so on |
| **R** | **Divine Art** (ultimate) | charges from damage dealt and taken (a meter, no cooldown); shown as "Spent" until full again |
| **F** | **Mystical Ability** | unlocks at Foundation Establishment (shown locked before); e.g. the ink domain |
| **Space** | Movement Art | dash or blink, stamina charges |
| **Shift** (hold) | **Ward** | raise a qi ward that absorbs hits while draining qi. A block within 0.15 s of a hit **Neutralizes** it and refunds qi. |
| **1–5** | Quick items | pills and talismans: Vitality Pill (heal), Qi Gathering Pill, Sharp Edge Talisman (damage buff), Binding Talisman (roots), Meteor Talisman (area strike) |
| **Tab** | swap loadout | 3 loadouts |
| **T** | auto-battle | presets, rules, priority, auto-resolve: unchanged |
| **X** (hold) | **Run / Flee** | see §4 |
| **F1–F3, G** | companion commands | see §5 |

- **Auto toggles:** every technique, the Divine Art and the companion AI behaviours keep per-slot **Auto toggles, OFF by default**.
- **Flying swords:** no longer a fixed R key. They become a technique you can slot.

## 3. HUD (Q5): duel layout everywhere

| Position | Contents |
|---|---|
| **Top-left** | your name and realm ("Lin Mo · Qi Condensation 7"); Vitality bar (with Shield overlay); Qi bar; buff/debuff icons with stack counts |
| **Top-right** | the boss, or the current target, or the nearest elite: name, realm, HP bar, buff icons. In pack fights it follows your target. |
| **Top-centre** | fight title ("Hunt · Baishou Forest", "Duel · Qingxu Sect training ring") and a timer |
| **Bottom-centre** | skill bar (LMB, RMB, Q, E, R, F, then Space, Shift) with icons, cooldown numbers and AUTO marks |
| **Bottom-left** | Quick 1–5 items with counts; companion command strip (F1 Focus · F2 Guard Me · F3 Fall Back · G Take Over) |
| **Bottom-right** | Run (hold X) with the flee chance shown; loot and kill feed |
| **Sides (duels)** | flee arrows at the arena edges |

## 4. Fleeing (Q6): chance by speed and realm

- **How to flee:** hold **X** for 1.5 seconds, or walk off a **flee edge**.
- **Chance** = 50% + movement-art bonus + (your speed ÷ the fastest enemy's speed − 1) × 50% − 15% per realm stage you're below the strongest enemy − 10% if you're below 30% HP. It is clamped to 5–95% and shown live on the Run button.
- **Failure:** you stumble (0.8 s stun) and pursuers get a free hit window. You can retry after 5 s.
- **Success:** you leave the fight. 10% chance to drop a random non-equipped item. The enemy gets a **grudge** destiny thread, so it may hunt you later. Blood-escape arts guarantee success but cost lifespan.

## 5. Companions in battle (Q7): up to 3, plus Take Over

- **Up to 3 companions** fight with you. Each has their own element × form, techniques and AI (Brain2D).
- **Commands** (apply to all; hold Ctrl for a single companion):
  - **F1 Focus:** attack my target.
  - **F2 Guard Me:** stay close, intercept, use wards and heals on you.
  - **F3 Fall Back:** keep their distance and play defensively.
- **G Take Over:** switch your control to the next companion; the one you leave runs on AI. If **you fall** while companions still stand, control switches automatically.
- **If YOU fall: defeat, and your companions flee with you** (decided 2026-12-19). At HP 0 the fight ends as a loss and your companions grab you and roll the flee check (§4):
  - **Success:** you survive, badly wounded (on hard lifespan this costs years of life).
  - **Failure:** the enemy decides your fate (death, capture or robbery, depending on who they are).
  - **No companions standing:** a normal defeat, and the death rules apply.
- **Companions who fall** are out of that fight. Their fate (wounded or dead) follows the companion-agency rules.
- **Prototype:** 2–3 test companions, built from the base rig with distinct tints and builds.

## 6. Swarms and giant bosses

- **Swarms:** 20–60 small summoned enemies (fox spirits, bamboo soldiers) with lightweight AI (seek, lunge, die in one or two hits) and batched updates. Bosses can summon waves.
- **Giant bosses:** 3–5× player size, with telegraphed body attacks (stomp, sweep), bullet patterns and a summon phase.
- **Prototype:** the Baishou boss becomes a **giant Wolf King** (scaled wolf rig) that summons spirit-wolf swarms. The rogue Core Formation elder stays for the duel test.

## 7. Domains and summons (ultimate tier)

- **Summon:** a spirit beast ally for 8–12 s. It uses the beast rig, translucent and element-tinted.
- **Weapon array:**
  - the sword wall: a line of swords that slam down, then sweep;
  - the spear halo: a radial burst, then homing spears.
- **Ink domain:** a radius of about 450 px around you turns into an ink-wash field for 10 s. Inside it you gain +20% damage and qi regeneration, and enemies are slowed by 30% and lose their ward.

## 8. Zoom by fight type (Q4)

| Fight type | Zoom | Figure height |
|---|---|---|
| **Field and hunt** (action maps, swarms) | 0.72 | about 130 px |
| **Duels and story fights** (arenas) | 1.15 | about 210 px, with the full header |

The zoom blends smoothly when a boss engages.

## 9. Ink-wash production (Q8): shader + small test

- **Ink shader:** applied to the ground and props: desaturation toward a grey-green ink palette, paper grain, darker ink edges (a Sobel filter on alpha), soft vignette.
- **Test batch (~15 Buzz, environment model):**
  - 2 ink-wash ground textures (pale earth, grass wash);
  - 2 ink rocks;
  - 2 bamboo clusters;
  - 1 ink tree.

  We then compare against the shader-only result.

## 10. M0c: reference-style combat prototype (tasks)

| # | Task | Size |
|---|---|---|
| c.1 | Skill bar rework: LMB, RMB/Q/E, R (charge meter), F (locked or test), Space, Shift (ward with Neutralize), 1–5 items, Tab swap, T auto, X run; loadout screen updated | M |
| c.2 | Duel-layout HUD everywhere: top-left/top-right bars with icons, header with title and timer, bottom-left quick items and companion strip, bottom-right Run and feed; damage labels | M |
| c.3 | Flee system: X channel, flee edges, chance formula, consequences (stun, item drop, grudge flag) | S |
| c.4 | Companions: up to 3 allied actors, F1–F3 commands, G Take Over, auto switch when you fall | M |
| c.5 | Swarms (batched light AI) + giant Wolf King boss with stomp, sweep, summon waves | M |
| c.6 | Set-piece effects: sword wall, spear halo, calligraphy glyph, spirit-beast summon, ink domain shader | L |
| c.7 | Zoom by fight type + ink-wash shader on ground and props | S |
| c.8 | Ink-wash art test (~15 Buzz, your approval already given in Q8) | S |
| c.9 | Bots and tests, Windows + Linux builds, screenshots, report and gate | S |

## Impact

- Supersedes the `06b` skill layout (R swords, 1–4 slots, Q swap, Tab auto) and its HUD.
- Adds companions-in-battle and fleeing to Phase 6, and feeds grudge threads into the Phase 7 destiny system.
- **Risk:** the effects (c.6) and companion AI (c.4) are the largest parts.
- **Risk:** a busy screen with 3 companions, swarms and bullets. Mitigation: readability rules (§1) and the ink-muted ground.

---

## 11. Revisions after the M0c playtest (2026-12-19, your feedback and answers)

1. **"Bullet element" means aimed skills.**
   - **Everyone aims.** You, NPCs and beasts all aim and shoot spells and martial arts at a target: flying swords, fire bolts, lightning, palm waves, volleys, beams, cones, and telegraphed strikes at the target's position.
   - **Enemies no longer spray rings or spirals.**
   - **Exception:** each **boss has one all-around ultimate per fight**, its climax (used once, below 30% HP).
   - **Your radial skills become aimed:**
     - Frost Lotus Ring → **Frost Lotus Cone**;
     - Sunburst Spear Array → the spears gather in a halo behind you, then **all fly at your target**.
   - *This supersedes the "bullets grow with realm" table in `06b` §6.* Bosses grow by aiming harder: faster volleys, more projectiles per volley, more telegraphed strikes.
2. **No creatures or people painted into props or backgrounds** (the wolf in the den). Environment art prompts exclude animals and people; the den prop is removed until it can be remade empty.
3. **Allies join when invited or when the situation fits.**
   - **Invited:** companions fight beside you only if you have asked them to travel with you. The default is none.
   - **Situational:** other NPCs may join a fight on their own when it makes sense — a friend nearby, sect mates defending the sect, someone who owes you. The world simulation decides; the prototype demonstrates it with a "Friend nearby" option.
4. **Clean battleground.**
   - A mostly plain pale ink-wash ground with large open spaces.
   - Sparse single grass tufts and pebbles as separate decals.
   - A few trees, bamboo and rocks, kept to the edges and corners.
5. **Window and menu.**
   - The game starts **maximized** (with a title bar) and scales the 1920×1080 layout to fit.
   - The menu uses **dropdowns** instead of click-to-cycle buttons: element, form, companions, situational help, realm, mode.
   - **Display mode** dropdown (Fullscreen / Borderless / Windowed / Maximized), **Minimize** and **Quit** buttons.
   - **Esc in battle** opens a pause menu: Resume, Loadout, AI settings, Display mode, Minimize, Return to menu, Quit.

## 12. Revisions after the M0d playtest (2026-12-19)

1. **Defeated fighters dissolve and leave the field.** No bodies stay on screen.
2. **Readable text:** HUD text over the battleground is dark ink with a light paper outline.
3. **Projectile art follows the attack:**
   - weapon forms shoot their weapon (sword, spear, saber, fist burst, palm print, needle);
   - pure spells shoot their element (fireball, droplet, bolt, shard, wind blade, rock, leaf, blood drop);
   - the element adds a trail (fire + sword = flaming swords);
   - a few AI-painted showpieces for big moves.
4. **Props are always drawn behind characters** and are **solid obstacles** that block movement and projectiles.
