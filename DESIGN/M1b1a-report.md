# M1b.1a report: systems (build 1 of 2)

**Status:** built, all 12 test suites pass. The UI/HUD polish and art (M1b.1b) follow in build 2.
**Design:** `DESIGN/12-m1b1-polish.md` (approved). No Buzz was spent on this build.

## Builds
- `builds/path-against-heaven-m1b1a-windows.zip`
- `builds/path-against-heaven-m1b1a-linux.tar.gz`

![screens](../art/m1b1a_screens.jpg)

## Your points done in this build

| # | You asked | Done |
|---|---|---|
| 1 | Failed breakthrough +20% | Each failed minor breakthrough adds **+20%** to the next try (e.g. 59% → 79% → 95%), and the bonus resets on success. |
| 2 | Foundation quality | **Five grades:** Cracked, Flawed, Standard, Superior, Perfect. Details below. |
| 3 | No Auto-battle button | A clickable **Auto-battle: On/Off (T)** button in every fight. It stays in sync with the T key. The HUD redesign comes in build 2. |
| 4 | Weaker heart demon | Your **Dao heart** scales the heart demon (×1.25 at 0.8, ×1.0 at 1.0, ×0.8 at 1.2). **Heart-Calming Incense** makes it a further 15% weaker. The **Pure Heart Pill** adds +0.05 Dao heart. The breakthrough screen shows the demon's strength. |
| 5 | Flying travel | **Flying treasures:** the Wind-Riding Sword (×0.5 days; Cloudmist 840, Wanbao 798) and the Cloud-Piercing Sword (×0.33; Wanbao 2,394). The map shows "N days flying (M walking)". Anyone can fly with one, whatever their realm. |
| 6 | Chronicle not in the tavern | The **Chronicle** moved to the character screen and keeps only milestones (no "Arrived at"). **The tavern** costs a 3-stone drink and gives 1–2 fresh rumours from the world's state (tide, spring, kings, prices, places to come), with a 40% chance of a tavern event. |
| 7 | Character tab | The **character screen (C)** works from the place hub and the map. It has seven tabs: Overview, Combat, Equipment, Arts, Items, Companions, Chronicle. Pills, combat stats and the basic-art choice moved there. |

## Foundation quality

**What sets the grade** (your choice):
- Dao heart: −20 … +20.
- Your state: injured −15, old age −15, a qi deviation in the last year −10.
- An overfull bar: 100% → 150% gives 0 … +25.
- A Foundation-Tempering Pill: +15.
- The place's qi: (qi − 1) × 20.
- Fate: ±10, plus 2 per point of fortune.

| Score | Below −15 | −15 to 0 | 0 to 20 | 20 to 40 | 40 and up |
|---|---|---|---|---|---|
| Grade | Cracked | Flawed | Standard | Superior | Perfect |

**What each grade changes:**

| | Cracked | Flawed | Standard | Superior | Perfect |
|---|---|---|---|---|---|
| Power and HP | ×0.8 | ×0.9 | ×1.0 | ×1.1 | ×1.2 |
| Foundation cultivation | ×0.8 | ×0.9 | ×1.0 | ×1.15 | ×1.3 |
| Breakthrough chances | −15 | −7 | 0 | +7 | +15 |
| Lifespan | ×0.9 | ×0.95 | ×1.0 | ×1.05 | ×1.1 |

- **The breakthrough screen** shows your forecast grade and what makes it up, and how to improve it.
- **Repair:** a Foundation-Mending Pill (Wanbao, 1,425 stones) raises the grade by one, up to Superior at most.
- **Rebuild:** "Shatter your foundation and rebuild it…" is on the breakthrough screen, at your own cave.
- **Tested:**
  - A rushed, injured, unsettled breakthrough gives a Cracked foundation.
  - Dao heart 1.2, a 150% bar, the tempering pill and the hermit's cave give a Perfect one (score 70; lifespan 275).

## Basic equipment

| Slot | Mortal | Spirit | Earth |
|---|---|---|---|
| Weapon (named after your form) | +5% power | +12% | +20% |
| Robe | +8% HP | +15% HP, −5% damage taken | +25% HP, −10% |
| Accessory | — | +25% qi regen, +6% crit, or +8% move | +50% qi regen, +10% crit, or +14% move |
| Flying treasure | — | travel ×0.5 | travel ×0.33 |

- **Sources:**
  - Qinghe sells mortal gear; Cloudmist and Puppet Village add some spirit pieces.
  - Wanbao sells all spirit gear and both flying swords.
  - Rogue and caster cultivators carry gear sometimes, and it drops; the rival and the elder carry better.
  - Beast kings drop an earth piece 30% of the time.
- **Selling:** spare gear sells for 40%; the gear you are wearing never does.
- **Equipping:** new gear is equipped automatically if the slot is empty; otherwise equip it in the character screen.

## Balance
- **Foundation ages** with +20% pity: genius 25.8, demonic 27.6, mortal 60.0.
- **Play time:** 50–64 minutes per Qi Condensation life.

## Tests
- **12 suites pass**, including the new `test_m1b1.gd` (30 checks):
  - pity;
  - foundation grades and effects, mending, shattering;
  - heart demon scaling;
  - buying, wearing, stats, selling and drops of gear;
  - flying;
  - tavern rumours and the Chronicle;
  - every character tab.

## Next: build 2 (M1b.1b)
The UI/HUD polish and art (up to 1,000 Buzz, as approved):
- **Big screens:** painted ink-and-parchment.
- **Combat HUD:** a clean, modern layout with:
  - a portrait, HP, qi and stamina bars;
  - painted skill and item icons with cooldowns;
  - the Auto button;
  - a target frame and bars over every enemy;
  - a minimap and a battle log.
- **Also covered:** the reskinned hub, map, events, dialogs, menus and creation screen.
