# M0c Reference-Style Combat Prototype — Report (2026-12-19)

**Status: complete. Awaiting your playtest and approval (milestone gate).** Design: `06c-combat-v2.1-references.md`.

## Builds (PC)

| Build | File |
|---|---|
| Windows | `builds/path-against-heaven-m0c-windows.zip` |
| Linux | `builds/path-against-heaven-m0c-linux.tar.gz` |

**Menu settings:** Element (9), Form (7), **Companions 0–3**, **Realm** (Foundation 1, or Qi Condensation 12 with the Mystical Ability locked).

**Modes:**
- **Hunt: Baishou Forest** — wolf packs, a rogue disciple, a tide adept, and the **giant Silvermane Wolf King**, who summons cub swarms.
- **Duel: Rival Disciple** — zoomed in.
- **Life-and-Death Duel: Rogue Core Formation Elder** — bullet-hell phase.
- **Bullet stress test**, **world-sim benchmark**.

**Controls:**

| Key | Action |
|---|---|
| WASD | move |
| Mouse | aim |
| LMB | basic art (element × form) |
| RMB / Q / E | techniques |
| R | Divine Art (fills from damage dealt and taken) |
| F | Mystical Ability |
| Space | movement art |
| Shift (hold) | ward |
| 1–5 | quick items |
| Tab | swap loadout |
| T | auto-battle |
| X (hold) | run |
| F1 / F2 / F3 | companion commands: Focus / Guard Me / Fall Back |
| G | Take Over (control another party member) |
| L | loadout screen |
| Esc | AI settings |

## What changed from M0b (your reference screenshots)

| # | Task | Result |
|---|---|---|
| c.1 | Reference skill bar | LMB · RMB/Q/E · R Divine Art (charge meter, no cooldown) · F Mystical Ability (locked below Foundation) · Space movement · **Shift Ward**: absorbs 70%, and a block within 0.18 s of a hit **Neutralizes** it and refunds qi · **1–5 quick items**: Vitality Pill, Qi Gathering Pill, Sharp Edge / Binding / Meteor talismans. Flying swords are now a technique. Every slot has **Auto, OFF by default**. |
| c.2 | Duel-layout HUD everywhere | Top-left: your name in brush script, realm, Vitality with Shield overlay, Qi, status glyph icons (火 冰 缓 破 盾 墨…). Top-right: boss or target. Top-centre: fight title and timer. Bottom: skill bar with glyph icons and cooldowns, quick items, companion command strip, **逃 Run** button with live flee %, and the loot/kill feed. Flee arrows at the arena edges. Damage labels: Crit "!", **Breach**, **Shield N**, **Neutralize**, **Reap**, Evade. |
| c.3 | Fleeing | Hold X for 1.5 s (twice as fast at a flee edge). Chance comes from movement art, speed ratio, realm gap and low HP; it was 57% against the wolf pack. Failure: 0.8 s stumble and a 5 s lockout. Success: 10% chance to drop a spare manual, and a grudge message. |
| c.4 | Companions | Up to 3 test allies (Iron Spear, Tide Healer, Wood Fist) with their own element × form, techniques and AI. F1/F2/F3 commands; **G Take Over**. **If you fall it's a defeat and your companions try to flee with you** (rescued, or captured). If you fall alone, it's a defeat. |
| c.5 | Swarms + giant boss | **Silvermane Wolf King** (about 3.5× wolf size, 5,200 HP): Moon Claw Sweep, Earthshaker Stomp (telegraphed ring), Silver Howl (double 24-orb rings). **Call of the Pack** summons 10–16 cubs (peaks of 19–26 on screen). Phase 2: Moonfall Spiral. |
| c.6 | Set-piece effects | **Myriad Blade Screen** (a row of 7 spectral swords that hang, then fly), **Sunburst Spear Array** (16 golden swords radiate out, plus 8 homing), **calligraphy combo glyphs**: the 5th and 9th consecutive basic hits stamp **五 / 九** with a gold brush smear for ×3 / ×5 bonus damage. **Spirit Wolf Summoning** (a translucent ally for 12 s). **Ink Mountain Domain** (an ink-swirl field: allies +20% damage and double qi regen; enemies slowed and their wards broken). Seal glyphs 雷 剑 日 墨. |
| c.7 | Zoom + ink look | Hunts at zoom 0.72 (0.85 and boss-framed when a boss engages). Duels at 1.15. The ground uses new **ink-wash textures** (pale ground with grass tufts, ink earth); props get an ink shader (palette plus brush outline). |
| c.8 | Ink art test | **14 / 15 Buzz** (environment model). Ground textures and bamboo are excellent; rocks are usable. The ink trees came with mountain backdrops (not used), so the DreamShaper trees go through the ink shader instead. |
| c.9 | Tests and builds | 6 suites pass; Windows and Linux builds |

## Bot results (headless, auto-battle)

| Test | Result |
|---|---|
| Idle hero, nothing toggled | 0 techniques and 0 flying swords fired by themselves ✔. Auto ON for RMB makes it fire ✔ |
| Ward | perfect timing: Neutralize (0 damage) ✔; late: took 9 of 30 ✔ |
| Quick item, Divine Art charge, domain, summon expiry, companions, Take Over | ✔ |
| Hero falls with companions / alone | rescued-or-captured roll ✔ / defeat ✔ |
| Duel vs rival, Fire + Sword | 4/4 wins, 37 s |
| Duel vs rival, Lightning + Finger | 4/4 wins, 44 s |
| Duel vs rival, Water + Spell | 4/4 wins, 68 s |
| Duel vs rival, Earth + Palm | 1/4 wins, 118 s (Palm still weak; tune in M1) |
| Wolf King vs party of 3 | swarm and phase 2 every run. It was killed in 19–30 s at 3,000 HP, so it was **raised to 5,200 HP**. |
| Same seed twice | identical results ✔ |

## Buzz

- **Project total: 139.** Batch 0: 49, 0b: 60, 0c_env: 16, 0d_ink: 14.
- The beta cap is about 6,500.

## Known issues / next

- **Character art:** characters still use the M0 grey disciple rig, tinted, which reads poorly next to the reference games. **Real character art is the biggest visual gap.** Proposed next batch: hero, 3 companions, rival, elder and the Wolf King as proper figures (character model, ~40–60 Buzz).
- **Bullet readability:** white-core bullets on the pale ink ground are a little low-contrast. Boss bullets are now saturated blue and violet; more tuning needed.
- **Visual polish:** the glyph smear is a simple shape; the afterimage is a plain rectangle.
- **Balance:** Palm forms, boss HP, and companion strength in hunts.
- **Not in git:** `art/raw` is still not committed (no GitHub repo yet, as you chose).
