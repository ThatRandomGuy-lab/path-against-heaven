# M1b.2a playtest: fixes, Foundation from QC10, and real talent functions (✅ approved 2026-12-20: one build, 2b)

From your 12 notes on build 2a and the question round of 2026-12-20. Your answers are marked **(you)**; my fill-ins are marked *proposed*.

---

## 1. Fixes (notes 1–3, 5, 6, 8, 9, 11, 12)

| # | Note | Fix |
|---|---|---|
| 1 | Text too small | **+20% by default (you)**, plus a **Text size** setting with 100%, 120% (default) and 140%. It applies to every screen: hub, dialogs, character screen, creation, map, events and the combat HUD. |
| 2 | Bars left and right on wide screens | **Expand the view (you).** Backgrounds and the battlefield fill the whole width, so you see more of the fight. Panels stay centred, and HUD pieces stick to the screen edges. Nothing is stretched. |
| 3 | Light text on parchment | All text on parchment uses **dark ink**. Secondary text (descriptions, hints) is dark brown instead of pale tan, and the body font is a little heavier. Coloured names (talents, elements) are darkened until they meet a readable contrast. |
| 5 | Basic stats belong on Overview | A **Combat summary** block at the top of Overview: Attack (power), HP, Qi, Defence (damage taken −), Crit chance and damage, Move speed, Divine Sense pool, flying swords. The Combat tab keeps the full detail. |
| 6 | Victory button off-centre, wrong words | The result banner and buttons are centred. The button reads **"Continue"** after a fight on the map or a hunt, and **"Back to <place>"** when you fought where you stand. It uses the painted button style. |
| 8 | Maximize/Minimize/Quit duplicate the window's own buttons | **Removed from the hub and map top bar.** Display mode stays in Settings. Quit stays in the pause menu and the main menu. |
| 9 | Events show "Foundation Establishment" foes to a low-level player | Event and ambush foes get a **realm label and tier from your own realm**, within the region's range: a bandit is "QC 6" if you are QC 5, never a fixed "Foundation 1". The Rogue Elder stays a fixed duel boss, but only appears from QC 12. Event text names realms relative to you. |
| 11 | The fighting ground is cluttered | **Props at the edges, clear centre (you).** Trees and rocks frame the edges, plus 2–3 large landmarks per ground. The fighting space and the path stay open, and there are about half as many small decals. |
| 12 | Failed-breakthrough bonus | **+25%** per failed attempt in a row (was +20%). |
| — | The Heavenly Fiend Body emblem showed as a white square | Fixed: the emblem's import is repaired. A test now checks that every talent and skill icon loads in the exported build. |

## 2. Foundation from Qi Condensation 10 (note 10; you: both points and grade caps; accept faster lives)

- **When:** you can attempt the Foundation tribulation at **QC 10–15**, once your layer bar is full.
- **Points:** the layer adds to the foundation score: QC10 +0, then **+6 per layer** (QC15 +30). This is on top of Dao Heart, overfull bar, pills, place and fate.
- **Grade caps by layer:**

| Layer | QC 10–11 | QC 12–13 | QC 14–15 |
|---|---|---|---|
| Best possible grade | Standard | Superior | Perfect |

- **The choice:** rushing at QC10 is years faster but gives at most a Standard foundation. Waiting for QC15 is the road to Perfect.
- **The screen:** the breakthrough screen shows the cap and the points for your layer.
- **Balance (you: accept faster):**
  - the bot plays two policies and reports both: **rush** (break through at QC10) and **patient** (wait for QC15);
  - the patient path keeps today's targets;
  - the rush path is measured, not forced.

## 3. Curses: deadlines grow with realm (note 7)

| Curse | In Qi Condensation | Each major breakthrough | Cure (unchanged) |
|---|---|---|---|
| Severed Yin Meridians | death at **age 40** (was 25) | Foundation: age 100 · Core: 220 · Nascent: 450 | Sun-Flame Fruit, or body forging stage 8 |
| Calamity Poison Body | erosion **2% per year** (was 4%) | halves the rate, and the erosion so far drops by half | sealing pills, the serpent core |
| Heaven-Envied Body | Jealousy wave at Foundation | **failing it is no longer death**: it costs 5 years and you retry | survive it |
| Burning Blood Body | lifespan **−25%** (was −40%) | Foundation −15%, Core −10% | Frost Spirit Jade, or forging stage 6 |

The Talents tab and hub show the current deadline, and rumours keep pointing to the cure.

## 4. Real functions for roots and talents (note 4; you: all four areas)

Every talent keeps its stat passives and its awakened skill, and gains **at least one unique function**. In the tables:
- **[C]** = cultivation, **[W]** = world and events, **[F]** = combat mechanic, **[A]** = arts and crafts.
- Functions that use crafts (alchemy, refining, formations) are stored now and switch on with the crafts phase (M1c). Everything else is built in this pass or in 2c (events).

### 4.1 Roots (you: all four)

- **Element arts and the five-element cycle [F][A]:**
  - **Switch your basic attack to any element in your root** (Arts tab). A mutation counts too.
  - **Generating pairs** in your root unlock a passive combo (*proposed*):

    | Pair | Combo |
    |---|---|
    | Wood → Fire | your burns last 50% longer |
    | Fire → Earth | Earth hits leave a short burning patch |
    | Earth → Metal | Metal armour-break lasts twice as long, +5% crit |
    | Metal → Water | Water shots pierce one more foe |
    | Water → Wood | Wood's heal-on-hit is doubled |

  - **Clashing pairs** (Wood⊣Earth, Earth⊣Water, Water⊣Fire, Fire⊣Metal, Metal⊣Wood): techniques cost **+5% qi per clash**.
  - A many-element **Pseudo root** gets the most combos: the "trash root" is slow but versatile.
- **Place affinity [C]:**
  - Every place gets an element: Qingxu Fire, Iron-Tusk Hills Earth, Baishou Wood, Willow Ferry Water, Thundercloud Cliffs Metal/Lightning, Mistvenom Marsh Poison/Water, Xuesha Blood, and so on. The map and the hub show it.
  - **Secluding where the element is in your root:** speed **×(1 + 0.3 × that purity ÷ 100)**.
  - **Where the place's element overcomes your main element:** ×0.85.
- **Craft affinity [A]** (stored now, used in the crafts phase):
  - Fire → alchemy heat control;
  - Metal → artifact refining;
  - Wood → spirit-herb growing;
  - Earth → formations;
  - Water → talisman ink.
  - In this pass, **body-forging baths** (build 2b) already use it: a Fire root does better in flame baths, Water/Ice in cold pools, Metal/Lightning in thunder baths, Wood in beast-blood baths.
- **Elemental resistance [F]:**
  - you take **−15%** from attacks of your own elements;
  - you take **+15%** from the element that overcomes your main element.
  - Beasts get elements: wolves Wood, boars Earth, apes Earth, serpents Poison, hawks Lightning, Xuesha cultivators Blood.

### 4.2 Physiques

| Physique | Unique function (*proposed*) |
|---|---|
| Primordial War Body | **[C]** Battle cultivation: no fight-fatigue penalty on battle insight, and +50% insight from kings. |
| Vajra Body | **[F]** Cannot be stunned or knocked down while above 50% HP. **[A]** Body forging costs half the materials, and failed stages do not injure. |
| Medicine King Body | **[W]** Pill sense: spirit herbs drop twice as often, and pills cost −20%. **[A]** Alchemy success + (crafts phase). |
| Thunder Body | **[C]** Tribulation feast: surviving a tribulation fills 50% of your next bar; lightning that hits you in combat restores qi. **[W]** Thundercloud Cliffs count as your element. |
| Tyrant Body | **[F]** Rage meter: taking damage fills it; full rage makes your next 5 hits knock foes down for +30%. **[W]** Intimidation options in events. |
| Immortal Physique | **[C]** Qi vortex: the place's qi counts ×1.25 in seclusion, and failed minor breakthroughs never injure you. |
| Nine Yang Physique | **[F]** A heat aura burns adjacent foes. **[C]** Fire places ×1.3. **[W]** Yang-yin harmony bonus with a Nine Yin partner (companions phase, 18+ rules apply). |
| Nine Yin Physique | **[F]** A chill aura slows adjacent foes. **[C]** Water/Ice places ×1.3. **[W]** The mirror of Nine Yang (companions phase, 18+ rules apply). |
| Innate Sword Body | **[F]** Sword-intent stacks: every 10 sword hits grant one stack (pierce + crit, up to 3). **[A]** Sword manuals gain mastery twice as fast. **[W]** Comprehends sword marks in ruins (2c). |
| Heavenly Fiend Body | **[F]** +5% lifesteal always. **[C]** Devour and sacrifice yield more, with less impurity (2b). |
| Ethereal Soul Body | **[W]** Soul sight: sees spirits and ghosts (exclusive event options), and can scout ahead in ruins (2c). **[F]** Divine Sense attacks ×1.5. |
| Ancient Emperor Physique | **[W]** Imperial presence: human foes 2+ minor realms below you may **surrender before an ambush**, and you take their pouch without a fight. +NPC favour. |
| Chaos Body | **[A]** Switch your basic attack to **any of the five elements**, even ones outside your root, at 60 purity. **[C]** Every place counts as your element. |
| Innate Dao Embryo | **[C]** Enlightenment: insight events are twice as common, and each gives +1 Comprehension. **[A]** Basic-art mastery from fights ×2. |
| Severed Yin / Calamity Poison / Heaven-Envied / Burning Blood | As before, plus place affinity: Water/Ice, Poison (the marsh), any, Fire. |

### 4.3 Bones

| Bone | Unique function (*proposed*) |
|---|---|
| Jade Marrow Bone | **[C]** Purity: impurity purges ×2, and pills +25%. **[A]** Graft success +. |
| Kirin Bone | **[W]** Auspicious: about once a year a **fortunate encounter** event (rare herb, treasure cache, a hermit's gift). Loot +15%. |
| True Dragon Bone | **[W][F]** Dragon might: beasts of a lower tier deal −20% to you, and 25% of them flee instead of fighting. Beast kings can be awed into **yielding a core without a fight** once per king (2c event). |
| Sword Bone | **[F]** Last stand: once per fight, below 30% HP, the bone sword emerges and your next 3 hits deal ×3. |
| Dao Bone | **[C]** A failed minor breakthrough loses no base, and Dao Contemplation training is twice as effective. |
| Rebel Bone | **[F][C]** Defiance: every 10 points of Heaven's attention give +1% power (cap +25%), and tribulation lightning is weaker. **[W]** "Defy" options in events. |
| Fiend Bone | **[A]** Graft success +10%, impurity cap +30 (2b). |
| Phoenix Bone | **[F]** Rebirth Flame once per fight (awakened); Nirvana once per life (as built). |
| Immortal Bone | **[C]** Ascension sense: +10 foundation quality at every major breakthrough. Lifespan +. |
| Supreme Bone | **[F]** An innate Supreme Technique (as built). **[W]** Bone diggers covet it (2b events). |

### 4.4 Eyes

| Eyes | Unique function (*proposed*) |
|---|---|
| Spirit-Seeing Eye | **[W]** Qi sight: the map shows each place's true qi and element, and once a month a **hidden spot** (herbs or a cache) sparkles somewhere nearby for you to collect. |
| Hawk-Spirit Eye | **[W]** Sees ambushes coming on the road: you may **avoid a travel ambush** (take a detour, +1 day). **[F]** Longer range. |
| Truth-Seeing Eye | **[W]** Sees through lies and disguises: exclusive event options ("the merchant's jade is fake"). **[F]** Immune to illusions; reveals stealthy foes. |
| Heavenly Eye | **[W]** Glimpse of fate: event choices show a hint of their outcome (fortune or danger). Inspection +20. |
| Sun-Moon Eyes | **[F]** Gaze alternates burning and freezing. **[C]** Fire and Water places both count as your element. |
| Fiend Eye | **[W]** Intimidation options; weaker foes flee (as built). |
| Double Pupils | **[F][A]** Copy: after defeating a human cultivator, **learn their basic art** (their form and element as a manual). Inspection always full. |
| Annihilation Eye | Implant only (2b). |

### 4.5 Where they show
- The **Talents tab** lists each talent's functions next to its passives.
- Event options that need a talent show it: "[Truth-Seeing Eye] …". The Ink syntax is `§need:talent:truth_eye§`.

---

## 5. Builds and order (*proposed*)

Build 2b now holds three things:
- these fixes;
- the talent functions;
- the approved 2b content: paper doll, artifacts, demonic methods, body forging, bounty hunters.

You chose **one build** (2b) for all of it. My two-build proposal, kept for reference:

| Build | Contents |
|---|---|
| **2b-1** | All fixes (§1), Foundation from QC10 (§2), curses (§3), root and talent functions that need no new systems (§4: combat, cultivation, place affinity, resistance, element switching, map hidden spots, ambush avoidance, Copy) |
| **2b-2** | Paper doll + artifacts, demonic methods, body forging (with the craft-affinity baths), bounty hunters, bone diggers |

Event-based functions (exclusive options, fortunate encounters, beast-king yielding) come with the events in 2c, as planned.

**Art for 2b-1** (*proposed*, about 60 Buzz):
- a hidden-spot sparkle;
- element glyph markers for places;
- rerolls of the remaining prop clutter.

## 6. Risks
- **Wide screens** touch every screen's layout; each one gets a screenshot check at 16:9 and 21:9.
- **Foundation from QC10** shortens lives; the bot now reports the rush and patient paths separately.
- **Many unique functions** means many small rules. Each gets a test, like the 36 skills did.
