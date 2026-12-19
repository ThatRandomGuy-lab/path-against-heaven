# M0e Polish Pass — Report (2026-12-19)

**Status: complete. Awaiting your playtest.**

## Builds (PC)

| Build | File |
|---|---|
| Windows | `builds/path-against-heaven-m0e-windows.zip` |
| Linux | `builds/path-against-heaven-m0e-linux.tar.gz` |

## Your 5 points, and what changed

### 1. Defeated characters leave the field
- When a fighter falls, the body collapses, fades and dissolves in an ink puff, then disappears. Nothing stays on screen.

### 2. Readable text
- Everything drawn over the battleground is now **dark ink with a light paper outline**: the loot and kill feed (bottom-right), fight title, timer, names and realms, skill and key labels, the Quick and Run labels, and the flee arrows.
- **Damage numbers:**
  - **red** on enemies;
  - **violet** on you and your allies;
  - light labels (Evade, Neutralize, Shield) are darkened.

### 3. Every attack shows what it is
- **Weapon forms shoot their weapon:**

  | Form | Projectile |
  |---|---|
  | Sword | **swords** |
  | Spear | **spears** |
  | Saber | **curved saber blades** |
  | Fist | **fist bursts** |
  | Palm | **palm prints** |
  | Finger | qi needles |

- **Pure spells shoot their element:**

  | Element | Projectile |
  |---|---|
  | Fire | fireballs |
  | Water | droplets |
  | Lightning | zigzag **bolts** |
  | Ice / metal | **shards** |
  | Wind | blades |
  | Earth | **rocks** |
  | Wood | **leaves** |
  | Blood | blood drops |

- **The element adds a trail:**
  - **fire + sword = flaming swords** (flame aura and trail);
  - lightning sparks; water spray; frost mist; leaves for wood; blood mist; metal glints.
- **Techniques and enemies follow the same rule:**
  - your Sword Qi Fan fans out your own weapon;
  - Frost Lotus Cone shoots **ice shards**;
  - Divine Sense Spike is a violet needle;
  - the Sunburst array fires **golden spears**;
  - wolves and the Wolf King strike with **claw slashes**;
  - the elder throws **blood palm prints** and a **blood spear**;
  - the King's howl sends **moon crescents**.
- **AI-painted showpieces:**
  - **Nine Heavens Thunder** strikes with painted violet lightning;
  - the **Meteor Talisman** drops a painted **fireball** on its target;
  - **Ten Thousand Swords** opens with a **giant spirit sword** slamming down;
  - **Falling Sword Rain** shows swords plunging into their rings.
- **Blending:** all effects use normal blending with outlines, because glowing (additive) effects washed out to white on the pale ground.

### 4. Tree tops
- The fade is gone. I tried 2 regeneration rounds (7 takes), and the environment model kept cropping canopies or adding backdrops.
- I recovered **one ink pine with a complete canopy** from the earlier ink test, keyed out by colour; it's crisp, with no blur.
- **The map uses that pine** (varied by flipping and scaling) plus bamboo and rocks. **More tree variety** is an open item; it needs a different generation approach.

### 5. Props vs characters
- **Prop art is always drawn behind characters.**
- **Trees, rocks, bamboo and the shrine are solid obstacles:**
  - everyone must walk around them, and the AI steers around them;
  - **they block projectiles**, which shatter with a spark.
- **Root cause of your screenshot fixed:** each character's limbs were on their own depth layers, which broke depth sorting. Characters now draw as one unit.

## Tests
- 6 suites pass. New checks:
  - defeated enemies vanish;
  - a tree trunk blocks a projectile;
  - nobody can stand inside a tree;
  - six form × element combinations produce the right projectile shape;
  - fire + sword carries a flame trail.

## Buzz
- **This pass: 10** (trees and showpieces).
- **Project total: 153.**

## Still open
- **Tree variety:** only one complete tree type so far.
- **Character art:** still the grey placeholder rig; the biggest remaining visual gap.
- **Balance:** Palm forms and boss tuning.
