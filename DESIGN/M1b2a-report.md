# M1b.2a report: cultivator identity (build 1 of 3)

**Status:** built; all 13 test suites pass, including the new `test_talents.gd`.
**Design:** `DESIGN/13-m1b2-identity-world.md` (approved), including the research additions in §13.
**Next:** build 2b (paper-doll equipment, artifacts, demonic methods, body forging), after your playtest.

## Builds
- `builds/path-against-heaven-m1b2a-windows.zip`
- `builds/path-against-heaven-m1b2a-linux.tar.gz`

Old M1b.1 saves cannot continue, as you chose. The title screen says so; the files are kept, not deleted.

![screens](../art/m1b2a_screens.jpg)

## Your notes from the M1b.1 playtest

| # | You asked | Done in 2a |
|---|---|---|
| 1 | The demonic origin should roll a normal root; demonic means how you cultivate | The demonic root is **fully random** (1–5 elements, purity 5–100) and the Blood root is gone. The demonic origin starts with the **Blood Devouring Sutra** (+40% battle insight). Devour, sacrifice, plunder and body seizing come in 2b. |
| 2 | Normal five-element roots for everyone; Lightning, Ice, Dark and so on are mutations | Every root is built from **Metal, Wood, Water, Fire and Earth**, each with its own **purity, 1–100**. The number of elements sets the tier: Heavenly single · Earth-grade dual · Human-grade triple · Pseudo. There are **12 mutations** (details below). |
| 3 | Special physiques and bones | There are **14 physiques, 4 cursed physiques, 10 bones and 8 special eyes**. Each has passives, **3 awakenings** and an awakened skill on **V / B / N**. Details below. |
| 4 | Which stats the game should have | **9 attributes**: Comprehension, Body, Divine Sense, Dao Heart, Fortune, Charm, Soul, Qi Control, Vitality. Each shows as a number plus a grade word; Fortune shows only as a word. They feed every formula. |
| 5 | Slot equipment with drag & drop | Planned for **build 2b**, as agreed. |
| 6 | The seclusion slider is nearly invisible | It now has a **thick dark track** with a gold rim, a **red filled part**, a **lacquer-seal handle**, and labels at 1 day · 1 month · 1 year · 10 years · 100 years. The fix applies to every slider in the game. |
| 7 | Auto-battle gets stuck when monsters are far | Auto-battle now **walks to the next pack**, steering around trees and rocks. A probe with no input clears Baishou, the Iron-Tusk Hills and the Blood Pens in 12–21 s each. |
| 8 | Your suggestions | All four are in: **root-testing ceremony**, **divine-sense inspection**, **awakened physique auras**, and **stat-gated event options** (the event options come with the events in 2c). |

## Roots

**How a root is rolled:**

| Origin | Roll |
|---|---|
| Talentless Mortal | 4–5 elements, purity 5–30. No mutation at creation; the black seed may change that later. |
| Sect Genius | 1 element, purity 80–100; mutation chances ×6 (about 24% fused, about 5% Heaven-born) |
| Demonic Cultivator | Fully random |

**Mutations:**
- **Fused from their parents:**
  - Lightning (Earth + Water), Ice (Metal + Water), Wind (Wood + Water), Poison (Wood + Earth), Magma (Fire + Earth), Gravity (Earth + Metal): **1.4%** each when you hold both parents;
  - Illusion (Water + Wood + **Fire**): checked first.
- **Heaven-born** (no parents): Dark and Light 0.4% each, Space and Time 0.1% each.
- **Chaos:** only a five-element root can fuse whole into it.
- **Measured over 100,000 random roots:** about 4% fused mutations, about 0.7% Dark or Light, 0.2% Space or Time, 0.05% Chaos.
- **Fighting:**
  - you fight with your mutation;
  - arts of an element in your root get **+30% × purity**;
  - a mutation's parents get half that bonus;
  - other elements get −10%.

**New element effects in combat:**

| Element | Effect |
|---|---|
| Poison | Stacking poison, up to 5 stacks |
| Magma | Burning ground pools, armour melt |
| Gravity | Pulls foes in, slows, builds stun |
| Illusion | Foes lose track of you; your dodge leaves a mirror image |
| Dark | Life drain; blinds, so the foe's shots stray |
| Light | +30% against demonic cultivators and puppets; cleanses you |
| Space | Ignores 30% of armour; your dodge becomes a free blink |
| Time | Slows foes and their cooldowns; yours tick 15% faster |
| Chaos | Every hit carries a random element's effect |

## Physiques, bones and eyes

- **Rolled at creation**, with separate rerolls: root 3, physique 2, bone 2, eyes 1 (*proposed*, since the eye slot came later).
  - The genius always has a rare-or-better physique or bone.
  - The demonic origin draws demonic talents ×3 as often.
  - The mortal's talents are **hidden ("???") until Foundation**.
- **Stages:** Dormant (passives) → **Awakened at Foundation** (the skill unlocks) → Great Perfection (CF) → Ultimate (NS). CF and NS are built but only reachable through debug.
- **Combat:** auto-battle uses all **36 awakened skills**. The test fights hit every one of them, including the Phoenix Bone's passive revive. An awakened physique glows under you in its colour.
- **Cursed physiques have a curable doom:**

| Cursed physique | Doom | Cure |
|---|---|---|
| Severed Yin Meridians | death at 25 | Sun-Flame Fruit, Wanbao 3,200: it masters the curse into the Nine Yin Sovereign Body |
| Calamity Poison Body | max HP erodes 4% a year | Poison-Sealing Pills pause it |
| Heaven-Envied Body | a fourth, golden Jealousy wave at the Foundation tribulation | survive it to master the body |
| Burning Blood Body | −40% lifespan | a Frost Spirit Jade halves the loss |

  On Mortal difficulty the doom cripples you instead of killing you.
- **Inspection:** hover a foe in combat.
  - With Divine Sense 10 or more above theirs, you read their root, physique, bone and eyes.
  - Within 10 either way, you read their realm only.
  - Below that, you see "???".

## Attributes in play

- **Birth roll:** 8–22 each, plus origin bonuses (mortal Body +3, Soul +4; genius Comprehension +8, Qi Control +4; demonic Soul +4, Body +3, Dao Heart −3). Fate mode adds +5 Fortune.
- **Growth:**
  - every minor breakthrough: +1 to two attributes and +0.5 Vitality;
  - Foundation: Body +6, Soul +6, Divine Sense +10 and +3 to all the rest;
  - **Train** (a new hub action): 1, 3 or 6 months of Body Tempering, Divine-Sense Meditation, Dao Contemplation or Qi Circulation;
  - **pills** (Enlightenment Tea, Soul-Nourishing Jade, Jade-Face, Qi-Thread, Longevity Fruit, Pure Heart Pill +6 Dao Heart).
  - Training and pills stop at the realm cap (QC 35).
- **Effects:**
  - **Charm** moves prices by up to ±20%.
  - **Dao Heart** replaces the old Dao heart: 0 → ×0.8, 15 → ×1.0, 48 → ×1.2.
  - **Body, Qi Control and Soul** shape your combat numbers.
  - **Vitality** lengthens your lifespan.
- **The character screen** has a new **Talents** tab. Overview shows the 9 attributes, with descriptions on hover, and your standing. Combat lists the derived numbers.

## Balance (bot, 20 lives per origin + 40 demonic)

**Median age at Foundation:**

| Origin | Age at Foundation | Target |
|---|---|---|
| Genius | 25.1 | 21–29 |
| Demonic | 30.4 | 24–38 |
| Mortal | 55.4 | 46–90 |

**Demonic, by root tier:**

| Root tier | Age at Foundation |
|---|---|
| Earth-grade dual | 27.7 |
| Human-grade triple | 30.2 |
| Pseudo | 34.4 |

**Hunts:** auto-battle loses 6–25% HP per hunt (target 4–32%); kings are unchanged.

## Art (1,463 Buzz this build; the M1b.2 cap is 2,500, so about 1,040 is left for 2b and 2c)

| Art | Buzz |
|---|---|
| **63 painted projectile paths** for the nine new elements (Anima, the same style as the M0f set), cut and turned to fly right | 567 |
| **40 talent emblems + 36 awakened-skill icons** (Anima); 13 weak ones rerolled to be bolder | 890 |
| **Root-testing stone + fate tablet** (one tablet reroll to remove carved faces) | 6 |
| Slider seal | drawn by script, free |
| Element swatches on the stone | drawn in code, free |

Note: I split the icon batch into three parallel runs to save about 40 minutes. One job may have been in flight when the first run stopped, so up to about 10 Buzz may be unlogged.

## For your playtest
1. Make a few new lives: try **Fate rerolls** and **Choice** mode, and watch the root stone and fate tablets.
2. Open **Character (C) → Talents** and **Overview**.
3. **Train** for a few months, and try a pill.
4. Hunt with **auto-battle** and check it walks to the far packs.
5. Fight a human ambush and **hover a foe** to inspect it.
6. Reach Foundation and see your talents **awaken**: skills on **V / B / N** and the aura.
7. Check the **seclusion slider**.
