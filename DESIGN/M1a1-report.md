# M1a.1 report: revisions from your M1a playtest

**Status:** built, all 8 test suites pass, ready for your playtest.
**Design:** `DESIGN/10b-m1a1-revisions.md` (approved).
**Art spend:** 156 Buzz this pass. Project total is 1,267 charged, plus 4 still waiting for a refund, out of 20,000.

## Builds (PC)

| Build | File |
|---|---|
| Windows | `builds/path-against-heaven-m1a1-windows.zip` |
| Linux | `builds/path-against-heaven-m1a1-linux.tar.gz` |

Saves from M1a still load. The new material pouch and king records start empty.

## Your 9 points

| # | You asked | Done |
|---|---|---|
| 1 | Training = monsters only; cultivators only in special cases | **Train is now Hunt.** You pick a hunting ground, then a normal hunt or a fight with its beast king. Grounds have beasts only. Human fighters (rival, rogues, casters, elder) are kept for events, ruins and world events (M1b) and for the combat sandbox. |
| 2 | NPCs drop their actual inventory | Each cultivator NPC carries a kit (their manual, a pouch of stones, pills, talismans, herbs). When they die, that kit is exactly what drops. (Done in the first half of this pass.) |
| 3 | No sect store before joining a sect | Everyone has the **town market**. The **sect store** appears only for sect disciples (Genius → Xuanji, Demonic → Xuesha). It is cheaper and has the sect-only Layer-Crossing Pill. A mortal servant pays market prices (Foundation Pill 480 instead of 300). |
| 4 | Auto-collect loot | Loot within about 220 px flies to you. Everything left on the field is collected when you win. |
| 5 | Q/E/R/F unlocked for beta | All four stay unlocked. Unlocking them by learning manuals is listed for later. |
| 6 | Show my stats | A **Combat stats** panel in the cave shows HP, power, qi, your basic art's damage, rate and range, element effects, and condition penalties (injury, old age). |
| 7 | Seclusion by slider or typed length | A slider from 1 day to 100 years, plus a number box with a days/months/years unit. |
| 8 | Passive cultivation at the cave | Whenever days pass at the cave (resting, recovering, coming back from a hunt), you cultivate at 40% of seclusion speed. The log shows the gain. |
| 9 | Seclusion pace is fine | Unchanged. Items, artifacts and events will change it later. |

## New beasts (cut-out rigs per body type)

![beasts](../art/anim_previews/m1a1_beasts.gif)

| Beast | Rig | What it does | Drops |
|---|---|---|---|
| **Iron-hide Boar** | quadruped (4 legs, tail) | **Charge** in a straight line with heavy knock-back. If it rams a tree or rock it **stuns itself** for 1.6 s, which is your opening. Also a **tusk sweep**. Takes **25% less damage**. | stones, core, Iron Tusk |
| **Venom Serpent** | **body chain**: a painted head plus a tapering painted body that slithers in S-curves, head raised | **Venom spit** arcs onto you and leaves a **poison puddle for 4 s** (damage while you stand in it). Also a **lunge bite** that poisons. | stones, core, Venom Sac |
| **Thunder Hawk** | **bird** (body, two flapping wings, tail), flies above its shadow | **Dive** along a line, nose down, and **calls lightning** on your position (3 marked strikes). | stones, core, Thunder Feather |
| **Stone-arm Spirit Ape** | **brute** (long arms, legs) | **Hurls boulders**, **ground slam** (arms overhead, then a shockwave that stuns), **swipe**. **Enrages** below 30% HP: faster, stronger, reddened. | stones, core, Spirit Ape Hide |

- **Kings** are bigger, much tougher, and have one extra move:
  - Boar King: stomp.
  - Ape King: boulder rain.
  - Serpent Queen: venom rain (six puddles).
  - Hawk Lord: lightning storm.
  - The Silvermane Wolf King now rules Baishou Forest at that ground's level.
- **Drops:** cores and stones as you chose. Each beast also drops its **material** (pelts too, for wolves). Materials go into a pouch. You can sell them at the market (6–14 stones each) or keep them for crafting later.
- **Art:** each beast came from one painted WAI-illustrious reference in the wolf's style, cut into rig parts. The serpent is a painted head plus a tiled painted body strip that bends along a curve.

## Hunting grounds

![grounds](../art/m1a1_grounds.jpg)

| Ground | Band | Beasts (mix) | King |
|---|---|---|---|
| Baishou Forest | QC 1–5 | wolves 60%, boar 20%, hawk 10%, serpent 10% | Silvermane Wolf King |
| Iron-Tusk Hills | QC 4–9 | boar 55%, wolves 20%, ape 15%, hawk 10% | Iron-hide Boar King |
| Rockfall Ravine | QC 7–12 | ape 50%, boar 20%, hawk 15%, serpent 15% | Stone-arm Ape King |
| Mistvenom Marsh | QC 10–15 | serpent 55%, ape 15%, hawk 15%, boar 15% | Venom Serpent Queen |
| Thundercloud Cliffs | QC 14 – Foundation | hawk 50%, ape 25%, serpent 25% | Thunder Hawk Lord |

- **Mixed packs:** each ground has five pack spots. Each spot rolls its beast from the ground's mix, so Baishou is mostly wolves with the odd boar, bird or snake.
- **Open world:** beasts have fixed levels for their ground. You can hunt anywhere, and danger is the limit.
  - The Hunt list marks each ground as "your level", "below you: little insight" or "DANGEROUS: above your realm".
  - Insight scales with the gap: up to ×1.4 on a higher ground, down to ×0.3 far below you.
- **Kings:** a slain king is replaced after about a year ("a new king claims the ground"). Each new king of the same ground teaches half as much as the last. This stops monthly king farming.
- **Look:** each new ground has its own painted ground texture and colour wash, plus its own props:
  - Hills: wind-bent pines, an autumn shrub, ochre rock spires.
  - Ravine: dead trees, mossy stone pillars, boulders, rubble.
  - Marsh: swamp trees, reeds, lotus pools.
  - Cliffs: cliff pines, crags with pines, standing stones.

![hunt screens](../art/m1a1_hunt_ui.jpg)

## Difficulty check (auto-battle probe)

`tests/probe_grounds.gd` sends the auto-battle hero through every ground at the bottom, middle and top of its band, and through every king fight. It ran 3 seeds each, with the hero walking from pack to pack.

| Fight | Typical result for the auto-battler |
|---|---|
| Hunt, bottom of the band | wins; loses about 20–70% HP |
| Hunt, top of the band | easy; loses about 0–35% HP |
| King, top of the band | wins most fights; loses about 80–110% HP, so it needs pills. The Ape King is the hardest: 1 win in 3. |
| King, 2 layers above | 2–3 wins of 3; loses about 45–85% HP |

The auto-battler dodges well, so a human player may find these fights harder. Tell me which grounds feel off.

**Bug fixed on the way:** beast attacks used to ignore the fight's scaling (only beast HP scaled). Now every beast's damage follows its ground, and enrage raises it further.

## Balance (cultivation pace)

The balance bot now hunts at the ground that suits its realm and sometimes challenges that ground's king.

| Origin | Reaches Foundation at | Target | M1a |
|---|---|---|---|
| Genius | 26.3 | 24–28 | 25.8 |
| Demonic | 31.5 | 30–40 | 28.9 |
| Mortal | 55.1 | 60–90 | 59.2 |

- **Play time:** 55–68 minutes per Qi Condensation life (target 1–2 h).
- The mortal is at the low edge of the test's tolerance (55–95), as in M1a. I left it alone because you said the pace felt right.

## Art used this pass (156 Buzz)

| Batch | Buzz | Content |
|---|---|---|
| 2a beasts | 60 | 12 beast references + 3 serpent rerolls |
| 2b grounds | 60 | 4 ground textures, trees, first props and icons. The trees and textures were usable; most props came out as full scenes. |
| 2c reroll | 30 | Props with a new "prop" recipe (die-cut object on white, no scenery) and new icons |
| 2d icons | 6 | Fur pelt and leather hide icons. The tusk icon is a horn cut out of an earlier image. |

## Smaller changes

- Beast death poses: quadrupeds slump instead of rearing back; the ape falls flat.
- Hawks dive nose-down.
- Kings show a fixed realm one above their ground's band.
- The quick battle pill is renamed **Qi Restoring Pill**. Before, it shared the name "Qi Gathering Pill" with the cultivation pill.
- The market shows "Sell materials" at the top of the list.

## Tests

- 8 suites pass.
- New checks in `test_life.gd` cover:
  - Hunts take a ground, and grounds hold beasts only.
  - All four new beasts appear, and each ground's king waits in its lair.
  - Danger factor and home ground.
  - Kings respawn after a year.
  - Materials go to the pouch and sell at the market.
  - Boar armour, ape enrage, hawk flight, and serpent puddles that poison.

## Known limits

- The beasts' attack effects reuse the existing painted spells and code-drawn shapes. Painted enemy attack sprites wait for the monster art round (backlog).
- The Thundercloud Cliffs texture is busy, but it is drawn faintly under the wash. It can be rerolled if it bothers you.
- Material crafting comes with M1c (crafts).

## Next

1. **Your playtest of M1a.1.** Hunt in two or three grounds, try one king, sell some materials.
2. **M1b question round:** world map, travel, locations with qi density, the Ink event player and the director. Human cultivators come back there, in events and ruins.
