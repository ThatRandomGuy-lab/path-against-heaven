# M1b.2: Cultivator identity + world content (✅ approved 2026-12-20, with the research additions in §13)

From your M1b.1 playtest notes (1–8) and the question round of 2026-12-20. Your answers are marked **(you)**. Where you left a detail open I propose a value, marked *proposed*; change anything at approval.

**Scope (you: merge into M1b.2):** this phase now holds two halves:
- **Identity:** spiritual roots and mutated roots, special physiques and bones, 9 attributes, demonic cultivation, 11-slot paper-doll equipment;
- **World content** (planned earlier): ruins, sect missions, the Wanbao bounty board, Xuesha raids, events.

It also includes the two bug fixes (**you: with the next phase**). Delivery is **three builds (you)**: 2a, 2b and 2c, with a playtest after each. The Buzz cap is **2,500 (you)**.

---

## 1. Spiritual roots (your notes 1–2)

### 1.1 The model (you: per-element purity)
Every cultivator rolls a normal five-element root: **Metal, Wood, Water, Fire, Earth**. This covers the player of every origin and every NPC. The demonic Blood root is removed.

Each element in the root has its own **purity, from 1 to 100**. The number of elements sets the **tier**:

| Elements | Tier | Speed × (*proposed*) |
|---|---|---|
| 1 | Heavenly root (天灵根) | 2.0 |
| 2 | Earth root (地灵根) | 1.4 |
| 3 | Human root (人灵根) | 1.0 |
| 4 | Pseudo root (伪灵根) | 0.6 |
| 5 | Pseudo root, five-mixed | 0.45 |

**Formulas:**
- **Seclusion speed:** tier × purity factor of your *best* element. The purity factor is 0.3 + purity × 0.01, so 15 → 0.45, 50 → 0.8 and 90 → 1.2.
- **Art matching:**
  - an art whose element is in your root gets **+30% × that element's purity ÷ 100** (Fire 82 → +25%);
  - an art whose element is not in your root gets **−10%**.

**The screen shows a root test, one bar per element:**
```
Fire   ■■■■■■■■□□  82
Wood   ■■■■□□□□□□  41
Water  ■■□□□□□□□□  18      Human root · speed ×0.95 · fights with Fire
```

### 1.2 Mutated roots (you: all of them + my search)
My search turned up the classic rule from *A Record of a Mortal's Journey to Immortality*: mutated roots (变异灵根) form when two or three of the five elements fuse. They cultivate about as fast as a Heavenly root. Other novels put the **Chaos root** at the very top.

**You chose: parent-element fusion, rare and tiered, and you fight with the mutation.**

**Fusion mutations.** If you roll the parent elements, there is a small chance they fuse. The fused root has fewer elements, so it is faster. The mutation's purity is the higher parent's purity + 10.

| Mutation | Parents | On-hit effect (*proposed*) | Art |
|---|---|---|---|
| Lightning 雷 | Earth + Water | chains to 2 more foes | ✅ exists |
| Ice 冰 | Metal + Water | chill stacks → freeze | ✅ exists |
| Wind 风 | Wood + Water | faster shots, strong knockback | ✅ exists |
| Poison 毒 | Wood + Earth | stacking poison (stronger than Wood's); poison immunity | new |
| Magma 熔 | Fire + Earth | leaves burning ground; melts armour (defence −) | new |
| Gravity 重 | Earth + Metal | pulls and slows; heavy hits knock down | new |
| Illusion 幻 | Water + Wood + **Fire** | foes briefly lose track of you; a mirror decoy | new |

> **Change to flag:** you picked "Illusion (Water + Wood)", but Wind already uses Water + Wood. I added **Fire** as a third parent, so Illusion is a rarer three-way fusion. When a root holds all three, the Illusion check runs first.

**Heaven-born mutations.** These have no parents. They are rolled on their own and replace your strongest element.

| Mutation | Rarity | On-hit effect (*proposed*) |
|---|---|---|
| Dark 暗 | very rare | life drain; blinds (the foe's shots spread wider) |
| Light 光 | very rare | +30% against demonic, impure and undead foes; cleanses your debuffs |
| Space 空 | legendary | shots ignore 30% of defence; short blink on dodge |
| Time 时 | legendary | slows the foe's attacks and cooldowns; your cooldowns tick faster |
| Chaos 混沌 | legendary+ | **only from a five-element root fusing whole.** Every hit carries a random element's effect, and every art matches. |

Chaos coming out of the "worst" root fits the game's theme: against Heaven.

- **Rarity (you: rare, tiered), per new life:**
  - fusion mutations about **4%** in total;
  - Dark or Light about **0.8%**;
  - Space or Time about **0.2%**;
  - Chaos about **0.05%**.
  - The genius gets **×6** on all of these.
- **Fighting (you: the mutation):** your basic attack and matching arts use the mutated element. For art matching, a mutation also counts as each of its parents at half the bonus. Chaos matches everything at its purity.
- **Blood** is no longer a root. It stays as the element of **demonic arts** (§4): with the Blood Devouring Sutra you can switch your basic attack to Blood, which has lifesteal (*proposed*).

### 1.3 Roots by origin

| Origin | Root roll |
|---|---|
| Talentless Mortal | 4–5 elements, purity 5–30 each. **No mutation at creation** (*proposed*): the black seed can mutate the root later as a story beat, and a five-element root is the only road to Chaos. |
| Sect Genius | 1 element, purity 80–100, mutation chances ×6 |
| Demonic Cultivator | **fully random (you):** 1–5 elements weighted 5 / 15 / 30 / 30 / 20%, purity 5–100 each |
| NPCs | the same world distribution as the demonic origin; sect disciples lean better |

The origin blurbs change to match. For example, Demonic becomes: "A Xuesha inner disciple. Your root is whatever Heaven gave you; your appetite is your own."

The old demonic "+40% battle insight (harvest)" moves to the Blood Devouring Sutra (§4).

---

## 2. Special physiques and bones (your note 3)

**You chose:**
- rolled at creation, weighted by origin;
- 14 physiques and 10 bones;
- passives plus 3 awakenings;
- NPCs have them too, and they can be stolen.

### 2.1 How they work
- **Slots:** you hold **one physique and one bone** at a time. Most lives start with none in one or both slots.
- **Stages:** Dormant (from birth) → **Awakened** (on reaching Foundation) → **Great Perfection** (Core Formation) → **Ultimate** (Nascent Soul).
  - Dormant gives passives only.
  - Awakened adds a **combat skill**: the physique's on **V**, the bone's on **B** (*proposed*).
  - Each later stage upgrades both the passives and the skill.
  - Core Formation and Nascent Soul cannot be reached yet. Their stage data is built and tested through debug; you will play those stages when the realms arrive.
- **Rarity rolls (*proposed*):**
  - **Physique:** none 70%, minor 18%, rare 10%, legendary 2%.
  - **Bone:** none 75%, minor 15%, rare 8.5%, legendary 1.5%.
  - **Genius:** at least one rare or better is guaranteed (physique: none 30%, minor 20%, rare 40%, legendary 10%).
  - **Demonic:** Heavenly Fiend Body and Fiend Bone have ×3 weight.
  - **Mortal:** normal odds, but the result is **hidden ("???") until it awakens at Foundation**. The sect's testers missed it (*proposed*).
- **Gaining one later:** bloodline treasures, events, the black seed (story), or plundering (§4). A gained or stolen physique or bone starts Dormant, then catches up one stage per month until it matches your realm (*proposed*).
- **Covetous NPCs:** showing a rare physique or bone can bring **bone-digger ambushes**. If you lose the fight, it is taken (*proposed*). The thief then appears on the bounty board, carrying your bone, so you can hunt them down and take it back.

### 2.2 Physiques (14)

| Physique | Tier | Dormant (passives) | Awakened skill (FE) | Great Perfection / Ultimate |
|---|---|---|---|---|
| Primordial War Body 大荒战体 | minor | each kill in a fight +2% power (max +20%); battle insight +20% | **Battle Frenzy:** attack speed +30% for 6 s | stacks to +30% · Frenzy also heals per kill |
| Vajra Body 金刚不坏体 | minor | Body +6; damage taken −8%; injuries 30% shorter | **Vajra Shell:** −70% damage for 4 s | −12% · Shell reflects 20% |
| Medicine King Body 药王体 | minor | pill effects +25%; poison resistance 50% | **Herb Heart:** healing pills also restore qi | pills +40% · immune to poison |
| Thunder Body 雷电之体 | minor | tribulation lightning −25%; Lightning arts +15% | **Thunder Step:** your dash leaves a chain-lightning trail | lightning −40% · Step stuns |
| Tyrant Body 霸体 | rare | Body +8; HP +10%; knockback resistance 30% | **Tyrant's Roar:** shockwave stun; foes' power −15% for 6 s | HP +20%, unstoppable while attacking · Roar grants 2 s of super armour |
| Immortal Physique 仙灵体 | rare | cultivation speed ×1.15; Vitality +6 | **Immortal Light:** heal 25% over 5 s and cleanse | breakthroughs +5% · lifespan +20% |
| Nine Yang Physique 九阳之体 | rare | Fire arts +15%; HP regeneration; immune to burn | **Blazing Sun:** burning aura for 6 s | Fire +25% · a weak aura is always on |
| Nine Yin Physique 九阴之体 | rare | Water and Ice arts +15%; Qi +15%; immune to chill | **Frost Moon:** freezing ring | Qi +25% · the ring freezes solid |
| Innate Sword Body 先天剑体 | rare | Sword and Saber forms +15%; Qi Control +6; +1 flying sword from FE | **Sword Intent:** your next 5 attacks pierce and crit | +25% · Intent lasts 8 attacks |
| Heavenly Fiend Body 天魔之体 | rare | demonic method yields +30%; impurity gain −30%; heart demon −10% | **Fiend Form:** lifesteal 20% and power +20% for 8 s, then an HP cost | yields +50% · no HP cost |
| Ethereal Soul Body 空灵之体 | rare | Divine Sense +8; Soul +8; resists illusions and soul attacks | **Soul Storm:** soul needles that ignore defence | DS +15 · the needles seek |
| Ancient Emperor Physique 帝体 | legendary | Charm +6; Dao Heart +4; foes of your realm deal −8% | **Emperor's Domain:** foes at or below your realm are slowed 30% and take +15% damage | treats foes one minor realm higher as equals · the Domain also suppresses one major realm above |
| Chaos Body 混沌体 | legendary | no element-mismatch penalty; every element matches at 60 purity; cultivation ×0.85 in QC (the classic slow start); Heaven's attention ×1.3 | **Chaos Qi:** for 8 s, every hit applies every element effect | the slow start becomes ×1.25 · Chaos Domain |
| Innate Dao Embryo 先天道胎 | legendary | Comprehension +12; art mastery ×1.5; insight events more often | **Dao Resonance:** technique cooldowns −30% for 8 s | breakthroughs +5% · Resonance lasts 12 s |

### 2.3 Bones (10)

| Bone | Tier | Dormant (passives) | Awakened skill (FE) | Great Perfection / Ultimate |
|---|---|---|---|---|
| Jade Marrow Bone 玉髓骨 | minor | Vitality +6; impurity purges ×2; Charm +4 | **Jade Purity:** cleanse yourself and gain a small shield | ×3 purge · immune to impurity from pills |
| Kirin Bone 麒麟骨 | minor | Fortune +6; better loot; more fortunate events | **Kirin's Blessing:** a guaranteed crit and a loot burst on the next kill | Fortune +10 · Blessing twice |
| True Dragon Bone 真龙骨 | rare | Body +8; HP +15% | **Dragon Claw:** a heavy rending strike | HP +25% · a Dragon Roar is added |
| Sword Bone 剑骨 | rare | crit +5%; crit damage +20% | **Bone Sword:** draws a bone-white sword wave | crit damage +40% · the wave splits |
| Dao Bone 道骨 | rare | Comprehension +8; breakthroughs +5%; heart demon −10% | **Dao Seal:** silences a foe's skills for 4 s | −20% heart demon · the Seal hits an area |
| Rebel Bone 反骨 | rare | +15% damage against higher-realm foes; tribulation lightning −15%; Heaven's attention +10% | **Defy Heaven:** for 6 s, the more attention you carry, the stronger you hit | +25% · Defy also heals |
| Fiend Bone 魔骨 | rare | demonic arts +20%; impurity cap +30; graft success +10% | **Fiend Grip:** drains HP and qi from a foe | +30% · drains in an area |
| Phoenix Bone 凤骨 | rare | Fire +10%; **Nirvana:** once per life, survive death at 50% HP | **Rebirth Flame:** once per fight, revive at 30% | Nirvana recharges every 50 years · revive at 50% |
| Immortal Bone 仙骨 | legendary | lifespan +15%; tribulation success +10%; qi regeneration +20% | **Immortal Aura:** you and allies regenerate qi and HP | lifespan +30% · the Aura is permanent |
| Supreme Bone 至尊骨 | legendary | all 9 attributes +4; the bone diggers' favourite target | **Supreme Technique:** one innate divine ability rolled at birth (Supreme Palm, Light or Seal) | all +8 · the technique evolves |

---

## 3. Attributes and stats (your note 4; you: Extended 9)

### 3.1 The sheet

**Talents** (from birth, rarely change):
- spiritual root;
- physique, with its stage;
- bone, with its stage.

**Attributes** (9, they grow over a life). The effects are *proposed*, counted per point above or below the birth average of **15**:

| Attribute | What it does |
|---|---|
| **Comprehension** 悟性 | art mastery speed +2%; breakthrough chance +0.2%; insight events more often; riddle checks |
| **Body** 体魄 | max HP +1%; physical-form damage (sword, saber, spear, fist, palm) +0.4%; damage taken −0.2% (cap −30%); injuries heal faster; graft success |
| **Divine Sense** 神识 | **Faint in QC (you):** spot ambushes (avoid them or strike first), sense hidden treasure, inspect others. **Full at FE:** flying swords = 1 + DS ÷ 25; the second artifact slot opens at DS 40; soul attack range |
| **Dao Heart** 道心 | replaces today's 0.8–1.2 Dao heart (15 → ×1.0, 48 → ×1.2). Cultivation speed, breakthroughs, heart demon, foundation quality, impurity resistance |
| **Fortune** 气运 | **hidden**, shown only as a word. Loot, good-event weight, the foundation fate roll, a small crit bonus |
| **Charm** 魅力 | buy prices −0.3% and sell prices +0.3% per point (cap 20%); NPC favour; event options (romance options later, 18+ only) |
| **Soul** 魂力 | soul attack and defence; damage against your heart demon; illusion resistance; needed for body seizing |
| **Qi Control** 控气 | technique qi cost −0.5% (cap −30%); qi regeneration +1%; crit +0.1%; spell and finger damage +0.4%; cooldowns −0.3% |
| **Vitality** 生机 | lifespan +0.4%; HP regeneration; injury recovery; graft success |

**Standing:**
- **Karma**, from −100 to +100;
- **Heaven's attention** (already in the game);
- **Impurity**, from 0 to 100 (§4);
- **Infamy**, the bounty heat (§4);
- **Reputation**: righteous and demonic, plus contribution points per sect from missions.

**Derived combat stats**, shown on the Combat tab:
- HP, Qi, Qi regeneration;
- Attack, Defence;
- Crit chance, Crit damage;
- Move speed;
- Soul attack and Soul defence;
- flying swords, artifact slots.

**Display (you: numbers + grade words):**
- **Attributes** are shown as a number plus a grade word: 0–9 Poor · 10–19 Ordinary · 20–34 Good · 35–49 Excellent · 50–69 Outstanding · 70–89 Peerless · 90+ Heaven-defying.
- **Fortune** is shown only as a word: Ill-starred · Unlucky · Ordinary · Lucky · Blessed · Heaven-favoured.

### 3.2 Starting values (*proposed*)
Each attribute is rolled from 8 to 22 (average 15). Then the origin, physique and bone bonuses are added:
- **Mortal:** Body +3 (years of chores), Soul +4 (the reincarnated soul);
- **Genius:** Comprehension +8, Qi Control +4;
- **Demonic:** Soul +4, Body +3, Dao Heart −3.

### 3.3 Growth (you: all four)
- **Breakthroughs:** each QC layer adds +1 to 2 attributes (weighted by your arts) and +0.5 Vitality. Foundation adds Body +6, Soul +6, Divine Sense +10 (it fully opens), and +3 to everything else.
- **Training actions** are a new "Train" group in the hub. They cost days, and passive cultivation runs at the road rate while you train:
  - **Body Tempering** raises Body. It needs Tempering Herbs or beast blood and carries a 10% chance of a minor injury.
  - **Divine-Sense Meditation** raises Divine Sense and Soul.
  - **Dao Contemplation** raises Comprehension and Dao Heart. It works better at scenic places, sects and the Spirit Spring.
  - **Qi Circulation** raises Qi Control.
  - **Diminishing returns:** training and pills cannot push an attribute past the realm's soft cap (QC 35 · FE 60 · CF 85 · NS 110). Events and physiques can.
- **Pills and treasures**, sold in stores:

| Item | Effect |
|---|---|
| Enlightenment Tea | Comprehension +2 |
| Soul-Nourishing Jade | Soul +2, Divine Sense +1 |
| Tempering Bath Herbs | Body training ×2 |
| Jade-Face Pill | Charm +2 |
| Qi-Thread Pill | Qi Control +2 |
| Longevity Fruit | Vitality +3 |
| Purification Pill | Impurity −20 |

- **Events and choices:** event outcomes raise or lower attributes, and events can check them (§7).

---

## 4. Demonic cultivation (your note 1)

**You chose:**
- all four methods;
- all four costs;
- any origin can fall, and the demonic origin starts on the path;
- no dark-content gate: consequences come through karma and the other costs. The dark toggle stays for non-consensual sexual content, which is not part of this phase.

### 4.1 Demonic arts (knowledge you learn)

| Art | Unlocks | Where to get it |
|---|---|---|
| **Blood Devouring Sutra** 血噬经 | Devour, Blood Sacrifice, Blood basic attacks, +40% battle insight from kills | The demonic origin starts with it. Others: Xuesha store, Puppet Village dark market, Blood Altar ruin. |
| **Heaven-Stealing Graft Canon** 窃天接骨典 | Root, physique and bone plundering | Blood Altar ruin; rare dark-market lot |
| **Soul-Transfer Lamp Art** 魂灯夺舍术 | Body seizing | Bone-digger bounty reward; Xuesha inner vault (a mission) |

### 4.2 Spoils after a fight
After a fight with human cultivators (bandits, rogue cultivators, bounty hunters, rivals, ambushers), a **Spoils** panel lists each defeated cultivator. It shows their realm, root, physique and bone as far as your Divine Sense can read them. For each one you choose:
- **Spare:** karma +3.
- **Kill:** a normal loot drop.
- **Capture:** needs a Binding Talisman; you take a captive.
- **Devour:** needs the sutra.
- **Plunder:** needs the canon.

### 4.3 The four methods (*proposed* numbers)

| Method | Gain | Cost |
|---|---|---|
| **Devour cultivation** | 35% of the victim's current layer bar as base (it scales with their realm) | impurity +8 (+20 for a higher realm than yours); karma −5; attention +; infamy + |
| **Blood sacrifice** at an altar (Xuesha Sect pens in 2b, the Blood Altar ruin in 2c) | mortal captive: a small burst · cultivator captive: about one full layer of base | impurity +12; karma −15 for a mortal, −10 for a cultivator; attention ++; infamy ++ |
| **Plunder root, physique or bone** | take theirs: a root replaces yours with purity −10 for rejection; a physique or bone replaces yours and starts Dormant | Graft success = 40% + 0.5% × Body + 0.5% × Vitality + 0.3% × Dao Heart − 10% per realm above you, +15% with a Marrow-Setting Pill. **Failure:** months of injury, impurity +20, the part is lost. Karma −20, attention ++. |
| **Body seizing** | **Escape from death (playable now, *proposed*):** with the lamp art, a prepared Soul Lamp, a captive host and Soul ≥ 50, dying moves you into the host. You take their root, physique, bone and age, and drop to their realm or one realm lower. **Voluntary seizing** arrives with Nascent Soul. | karma −30; attention +++; impurity +30 |

Mortal captives can be bought at the Puppet Village dark market and taken in Xuesha raids (2c).

### 4.4 The four costs
- **Karma (−100 … +100):**
  - righteous NPCs and sects react in events;
  - righteous sect stores refuse you below −40;
  - your heart demon grows stronger and takes your victims' faces;
  - Light-element foes deal more damage to you.
  - Good deeds raise it.
- **Impurity (0 … 100):**
  - breakthrough chance −0.3% per point;
  - foundation quality −0.3 per point;
  - heart demon +0.5% per point;
  - **above 40, a failed breakthrough can cause a qi deviation.**
  - **Purge it** with Purification Pills, Dao Contemplation, seclusion at high qi (−2 per month at density ≥ 1.2), a Light root, or the Jade Marrow Bone.
- **Heaven's attention:** grows faster (+ … +++ per act), so tribulations get harsher.
- **Infamy and bounty hunters:**
  - each act adds infamy, and it decays slowly every month;
  - **above 30**, righteous sects post a bounty on you: you appear on the Wanbao board, and **bounty-hunter ambushes** join the travel events;
  - the hunters grow stronger as infamy rises;
  - killing hunters adds infamy, while laying low lets it fall.

---

## 5. Equipment: 11-slot paper doll (your note 5)

**You chose: 11 slots, with a full-body figure and drag & drop.**

```
        [Head]
[Pendant]      [Artifact 1]
[Robe]  FIGURE [Artifact 2]   ← opens at FE with Divine Sense ≥ 40
[Belt]         [Ring 1]
[Boots]        [Ring 2]
[Weapon]       [Flying]
                              BAG GRID → (all owned gear, filter by slot)
```

### 5.1 Slots and what each one gives (*proposed*)

| Slot | What it gives |
|---|---|
| Head (hairpin, crown) | Divine Sense, Soul |
| Robe | HP, Defence |
| Belt | Qi, Qi Control |
| Boots | move speed, stamina regeneration |
| Weapon (follows your basic attack form) | Attack |
| Pendant | Dao Heart, qi regeneration |
| Rings ×2 | crit, Fortune, Charm |
| Flying treasure | travel time |

- **Grades:** Mortal, Spirit and Earth. Flying treasures keep their Heaven grade.
- Today's 15 items map into the new slots. In total there are about **40 items**.

### 5.2 Artifacts
Artifacts are bonded magic treasures, each with an active skill on **Z** or **C** (*proposed*). Auto-battle uses them too. The first 7:

| Artifact | Skill |
|---|---|
| Purple-Gold Bell | stun ring |
| Mirror of Reflection | reflects bullets for 2 s |
| Mountain Seal | a falling seal that hits an area |
| Spirit-Swallowing Gourd | absorbs projectiles and turns them into qi |
| Prison Pagoda | traps one foe for 3 s |
| Thousand-Needle Box | a needle fan |
| Soul Banner (demonic) | wraiths. It is charged by Devour and Sacrifice. |

### 5.3 Interaction
- **Drag** from the bag to a slot to equip, and back to unequip.
- **Right-click** to quick-equip.
- **Hover** to compare: a tooltip shows the stat changes in green and red.
- The figure is a **new painted full-body hero**, male and female.

---

## 6. Bug fixes (your notes 6–7)

- **Seclusion slider:**
  - a 14 px track with a gold rim and a red fill;
  - a painted seal grabber;
  - tick labels: 1 day · 1 month · 1 year · 10 years · 100 years.
- **Auto-battle stuck:**
  - in hunts and encounters, when nothing is within reach, auto-battle now follows the hunting path to the nearest remaining pack, avoiding props;
  - a test checks that a hunt finishes with no input.

---

## 7. My suggestions (you: all four)

- **Root-testing ceremony.** This replaces today's root panel at creation.
  1. A test stone lights up element by element. A mutation crackles as its parents fuse.
  2. Then two fate tablets flip over: the physique and the bone.
  3. **Rerolls (you: separate counts):** 3 for the root, 2 for the physique, 2 for the bone, plus +1 hidden Fortune in Fate mode.
  - **Choice mode** (*proposed*): you pick a root within your origin's limits, and a physique and bone of minor tier or none. There is no Fortune bonus.
- **Divine-sense inspection.** Hover a foe in combat, or the subject of an event, to read their realm, root, physique and bone:
  - your Divine Sense ≥ theirs + 10: everything;
  - within ±10: realm only;
  - otherwise: "???".
  - Plunder choices depend on this.
- **Stat-gated event options.** A new Ink syntax, `§need:comprehension:25§`, shows locked options with what they need.
  - I'll retrofit about 15 options into the existing 18 events, and the new events use it from the start.
  - In ruins, rooms test Comprehension (riddles), Divine Sense (traps), Body (sealed doors) and Charm (a guardian spirit).
- **Awakened physique auras.**
  - An awakened physique shows a soft aura under you: red for Tyrant, gold for Emperor, grey mist for Chaos, and so on.
  - It flashes when the skill fires.
  - The auras are procedural, so they cost no Buzz.

---

## 8. World content (planned in `11-m1b-world-map-events.md`, now in build 2c)

- **3 ruins**, each an event chain with 1–3 guardian fights, stat-gated rooms and a treasure at the end:
  - **Old Shrine** (Qinghe);
  - a **collapsed cave abode** (Yunmu), which can become your cave;
  - the **Blood Altar** (Xuezhao), with a sacrifice altar and the Graft Canon.
- **Sect mission boards:** hunt, gather, deliver and escort templates.
  - They have deadlines in the journal and pay **contribution points** to spend at the sect store.
  - The mortal's board holds servant chores, which pay small contribution and can earn a promotion.
- **Wanbao bounty board:**
  - 2 bounties: the Red-Silk Thief, and Bone-Digger Hu, a plunderer carrying a stolen physique you can take;
  - **you**, once your infamy is high enough.
- **Xuesha raids** world event:
  - more ambushes on Qinghe roads;
  - villages to defend;
  - captives and dark goods at Puppet Village.
- **About 16 new events:**
  - 3 ruin chains;
  - 4 mission templates;
  - 2 bounties;
  - raids;
  - bone-digger ambush;
  - captive merchant;
  - first devour;
  - graft;
  - Soul Lamp;
  - awakening.

---

## 9. Saves (you: new game required)
- Save version **5**.
- On Continue, M1b.1 saves show a clear notice: "made before the new root and attribute rules: start a new life". They are not deleted.

---

## 10. Art (≤ 2,500 Buzz, *proposed* split)

| Item | Buzz |
|---|---|
| 9 new element projectile sets (Poison, Magma, Gravity, Illusion, Dark, Light, Space, Time, Chaos) × 7 forms, Anima | ~720 + rerolls ≈ 850 |
| 14 element icons for the root test | ~60 |
| 24 physique and bone icons + 24 awakened-skill icons | ~480 |
| ~40 gear icons + 7 artifact icons and skill icons | ~260 |
| Full-body figures (male, female) | ~30 |
| Test stone + fate tablets | ~30 |
| 3 ruin backdrops + ~12 event illustrations | ~100 |
| §13: 8 eye + 4 cursed-physique icons, 12 skill icons | ~240 |
| §13: 9 body-forging stage icons + 1 forging illustration | ~50 |
| **Planned total** | **~2,100** |

The remaining ~400 is reserve for rerolls.

---

## 11. Tasks

**Build 2a: identity systems** (size: XL)

| # | Task | Size |
|---|---|---|
| a.1 | Save v5 and the data model: per-element root, physique and bone with stage, 9 attributes, standing; the new-game notice | M |
| a.2 | Root rolls, fusion, Heaven-born roots, origin limits, tiers, art matching | M |
| a.3 | 9 new combat elements: on-hit effects and projectile hookup | L |
| a.4 | Physiques and bones: data, passives, awakening at breakthroughs | M |
| a.5 | 24 awakened skills on V and B (auto-battle uses them), stage upgrades, auras | L |
| a.5b | §13: special eyes (8, skills on N) and cursed physiques (4, doom clocks, cure routes) | M |
| a.6 | Attributes: derived stats, effects in every formula, grade words, growth on breakthroughs | M |
| a.7 | Training actions + attribute pills in stores | M |
| a.8 | Creation: root-testing ceremony, fate tablets, separate rerolls, Choice mode | M |
| a.9 | Character screen: talents, attributes, standing, derived stats; divine-sense inspection | M |
| a.10 | Bug fixes: the slider and the auto-battle seek | S |
| a.11 | Art: elements, icons, stone and tablets | L |
| a.12 | Balance (hunt probe + life bot by root tier and physique), tests, builds, report | M |

**Build 2b: equipment + demonic path** (size: L)

| # | Task | Size |
|---|---|---|
| b.1 | 11-slot gear model, ~40 items with attribute bonuses, 7 artifacts on Z and C | L |
| b.2 | Paper doll: figures, drag & drop, quick equip, compare tooltips, bag grid | M |
| b.3 | Transient cultivator NPCs with roots, physiques and bones; the Spoils panel | M |
| b.4 | The 3 demonic arts; Devour, Sacrifice (Xuesha pens), Plunder and graft, Soul Lamp escape | L |
| b.5 | Karma, impurity, infamy: effects, purging, bounty-hunter ambushes, bone-digger events | M |
| b.6 | Art: gear and artifact icons, figures, 4 demonic scene illustrations | M |
| b.6b | §13: body forging path (9 stages, materials, bath places, forged talents) | M |
| b.7 | Tests (graft, devour, karma, escape, forging), demonic balance bot, builds, report | M |

**Build 2c: world content** (size: L)

| # | Task | Size |
|---|---|---|
| c.1 | 3 ruin chains with guardian fights and stat-gated rooms | L |
| c.2 | Sect mission boards (4 templates, contribution points, journal deadlines) | M |
| c.3 | Wanbao bounty board (2 bounties + you) | S |
| c.4 | Xuesha raids world event | M |
| c.5 | Stat-gated retrofit of the existing events + the new events | M |
| c.6 | Art: ruin backdrops and illustrations | S |
| c.7 | Balance, tests, builds, report | M |

---

## 12. Risks
- **Scope:** this is the biggest phase so far. The three builds keep each playtest focused, and 2a can be playtested on its own.
- **Balance:** roots, 9 attributes and 24 physiques and bones touch every combat and cultivation number.
  - The hunt probe and the life bot re-tune everything around the birth average of 15.
  - A fully random demonic root makes demonic pacing swing a lot. The bot reports by root tier, not one number.
- **Controls:** new keys are V and B (physique and bone) and Z and C (artifacts). All are rebindable later in settings.
- **CF and NS stages** are designed and built, but only reachable through debug until those realms exist.
- **Art consistency:** 63 new projectile paths in the Anima style. The approach is the same as M0f's, which you approved.
- **Content:** sacrifice, plunder and body seizing are written as genre violence with consequences. No sexual content is in this phase; the 18+ and dark toggles and the age guard are unchanged.

---

## 13. Research additions (you: approved 2026-12-20)

You asked me to check other series for root, bone and physique ideas. I looked at Martial Peak, Renegade Immortal, Apotheosis, Perfect World, Battle Through the Heavens, Against the Gods and Eternal Supreme. **You picked** special eyes, cursed physiques and body forging. Names below are our own: genre archetypes, not copies.

**Placement (you):** eyes and cursed physiques go into **2a**, next to physiques and bones. Body forging goes into **2b**, with training and the paper doll.

### 13.1 Special eyes (a third talent slot)
- **Where the idea comes from:** an implanted eye (Martial Peak) and double pupils (Perfect World).
- **Stages:** same as physiques. Dormant → Awakened (FE) → Great Perfection → Ultimate.
- **Gaze skill key:** **N** (*proposed*), next to V and B.
- **Rarity (*proposed*):** none 88%, minor 6%, rare 5%, legendary 1%.
- **Getting one later:** an eye can be **implanted or stolen** with the Graft Canon in 2b, or given by an event (a dying cultivator's gift).

| Eye | Tier | Dormant (passives) | Awakened gaze skill |
|---|---|---|---|
| Spirit-Seeing Eye 灵视之眼 | minor | sees qi flows: senses hidden treasure; +10 to inspection; reveals stealthy foes | **Qi Sight:** marks foes' weak points (+15% damage taken) for 6 s |
| Hawk-Spirit Eye 鹰灵眼 | minor | +15% projectile range; +10% crit against far targets | **Hawk Lock:** your next 3 shots home in |
| Truth-Seeing Eye 破妄之眼 | rare | immune to illusions; sees through disguises in events | **Dispel Gaze:** strips a foe's buffs, shields and stealth |
| Heavenly Eye 天眼 (a third eye on the brow) | rare | Divine Sense +10; inspects as if DS +20 | **Heaven Gaze:** a piercing beam |
| Sun-Moon Eyes 日月瞳 (one gold, one silver) | rare | Fire and Ice/Water arts +12% | **Sun-Moon Gaze:** burns and freezes in a cone |
| Fiend Eye 魔眼 (demonic ×3 weight) | rare | demonic arts +10%; foes' morale −: weaker foes sometimes flee | **Terror Gaze:** foes in front are feared for 2 s |
| Double Pupils 重瞳 | legendary | crit +10%; inspection always full; immune to illusions | **Pupil Light:** a beam that ignores defence |
| Annihilation Eye 灭世魔瞳 (a dead god's eye; implant only, never born) | legendary | Soul attack +30%; **costs** impurity +1 per month unless Soul ≥ 40 | **Annihilation Gaze:** heavy area damage, long cooldown |

### 13.2 Cursed physiques (a new tier)
- **Where the idea comes from:** Battle Through the Heavens' poison body, and the classic "severed meridians" trope.
- **What they are:** huge power with a **fatal flaw**.
- **Odds:** they share the physique roll at **2%** (*proposed*). The physique roll becomes: none 70, minor 18, rare 8, cursed 2, legendary 2.
- **Curable doom (you):**
  - each curse has a **deadline**, and you die when it runs out unless you **cure** or **master** it;
  - a mastered curse becomes a **legendary** physique;
  - the countdown shows on the Talents panel, and rumours point to the cure.
  - *Proposed:* on Mortal difficulty the doom cripples you instead of killing you (the physique is lost and you are badly injured).

| Cursed physique | Power | Doom | Cure / mastery routes | Mastered form |
|---|---|---|---|---|
| Severed Yin Meridians 九阴绝脉 | Water and Ice arts +25%; Qi +25% | yin cold builds: **death at age 25** | a Sun-Flame Fruit (rare: peddler, Wanbao, ruins in 2c) · body forging stage 8, meridians (2b) | **Nine Yin Sovereign Body:** Qi +40%, freezing aura |
| Calamity Poison Body 厄毒之体 | Poison arts +30%; your hits poison; poison immunity | poison erosion: **max HP −4% per year; death at 100%** (about 25 years) | Poison-Sealing Pills pause it for a year each · devour the Mistvenom serpent king's core (mastery) | **Poison Sovereign Body:** poison aura, no erosion |
| Heaven-Envied Body 天妒之体 | cultivation speed ×1.3; all attributes +3 | Heaven's attention ×2; the first major tribulation adds a **Jealousy wave**, and failing it means death on every difficulty | **survive your Foundation tribulation** (mastery) | **Heaven-Defying Body:** attention ×0.8, tribulation damage −20% |
| Burning Blood Body 焚血之体 | power +20%; Fire +15% | blood burns life: **lifespan −40%** | a Frost Spirit Jade (rare) halves it · body forging stage 6, blood (2b), masters it | **Golden Crow Blood Body:** power +30%, HP regeneration |

### 13.3 Body forging path (2b)
- **Where the idea comes from:** forging the body like an artifact (Apotheosis), and the forged golden skeleton and golden blood (Martial Peak).
- **What it is:** a hub "Forge Body" action with **9 stages**. Each stage needs:
  - beast materials (pelts, tusks, venom sacs, feathers, cores) and Tempering Herbs;
  - a bath at a fitting place: flame, thunder at the Thundercloud Cliffs, beast blood, or a cold pool;
  - **a pain check:** Body + Dao Heart + Vitality against the stage's difficulty. Failing costs weeks of injury, and the materials are lost.

| Stage | Realm needed | Gain |
|---|---|---|
| 1 Skin · 2 Flesh · 3 Sinew | QC | Body +3 each; HP +4% each |
| 4 Bone (**Golden Skeleton**) | FE | Body +4; damage taken −5%. **Counts as a minor bone if you have none**, otherwise your bone +1 stage |
| 5 Marrow | FE | Vitality +4; HP regeneration |
| 6 Blood (**Golden Blood**) | FE | Body +4; regeneration; **cures Burning Blood**. Counts as a minor physique if you have none |
| 7 Organs · 8 Meridians · 9 Divine Body | CF+ | Stage 8 **cures Severed Yin Meridians**. Stage 9 counts as a legendary physique if you have none |

This gives the talentless mortal a road to build what Heaven denied them.

### 13.4 Parked in the backlog (you)
- **Heavenly flames:** capture and refine rare natural flames (with M1c alchemy).
- **Soul clone / avatar:** a second body (Nascent Soul).
- **Restrictions craft:** seal and restriction arts (with formations).
- **Reincarnation memories:** the mortal's past-life memories surface each realm, unlocking arts and attributes.

Not picked this time: **ancient bloodlines with 1–9 stars**. They stay out unless you bring them back.

### Sources
- Martial Peak: [Yang Kai (fandom)](https://martial-peak-mp.fandom.com/wiki/Yang_Kai), [Yang Kai (Baidu)](https://baike.baidu.com/en/item/Yang%20Kai/653729)
- Renegade Immortal: [Wang Lin cultivation (fandom)](https://renegade-immortal-xian-ni.fandom.com/wiki/Wang_Lin/Cultivation_Explanation), [Lore & wiki](https://renegadeimmortal.onrender.com/)
- Apotheosis: [Luo Zheng's divine forge](https://foro3d.com/en/2026/january/luo-zhengs-divine-forge-in-apotheosis.html)
- Perfect World: [Shi Yi (fandom)](https://perfect-world-novel.fandom.com/wiki/Shi_Yi)
- Battle Through the Heavens: [Bloodlines and flames (fandom)](https://battle-through-the-heavens.fandom.com/wiki/Category:Bloodlines)
- Against the Gods: [Baidu](https://baike.baidu.com/en/item/Against%20the%20Gods/978735)
- Eternal Supreme: [MangaUpdates](https://www.mangaupdates.com/series.html?id=182943)

