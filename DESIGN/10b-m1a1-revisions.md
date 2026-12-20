# M1a.1 Revisions from your M1a playtest — Design (2026-12-20)

**Status: draft, awaiting your approval.** It covers your 9 points and 4 new beasts.

## 1. Your points → changes

| # | You said | Change |
|---|---|---|
| 1 | Train = monsters only; cultivator NPCs only in special cases | **Train becomes "Hunt"**: hunting grounds with beasts only. Human fighters (rival, rogues, casters, elder) are kept for events, ruins and world events (M1b+) and the combat sandbox. |
| 2 | NPCs drop what they carry | Every human fighter gets a real **inventory**: their own manual (form, element, grade), carried pills and talismans, a spirit-stone pouch, and materials. On defeat they drop **exactly that**, no random rolls. Weapons and treasures join it when the treasure system arrives (M1c). |
| 3 | No sect store before joining a sect | **Town market for everyone.** A **sect store** only for sect disciples: genius (Xuanji) and demonic (Xuesha). The mortal servant (Qingxu) has no access until promoted (a later event). Details in §4. |
| 4 | Auto-collect loot | Drops **fly to you** within ~220 px, and everything left on the field is **collected when the fight ends**. |
| 5 | Skill slots only after learning | Kept unlocked for beta. Noted for the arts-collection block (M1c): Q/E/R/F fill from learned manuals. |
| 6 | Show my stats | A **Combat stats** block at the cave. Details in §5. |
| 7 | Slider / typed seclusion time | A **slider** (1 day to 100 years, log scale) plus a **number box with a unit** (days / months / years) and the expected gain. |
| 8 | Passive cultivation at the cave | Whenever days pass while you live at the cave (rest, recovery, returning from hunts, market trips) you cultivate at **40% of seclusion speed**. Time still moves only with actions. |
| 9 | Pace is fine | Seclusion pace unchanged. Items, artifacts and events will reshape it later. |

## 2. Four new beasts (cut-out rigs, procedural animation like the wolf)

| Beast | Body rig | Behaviour | Drops |
|---|---|---|---|
| **Iron-hide Boar** | quadruped | Telegraphed **charge** (heavy knock-back; stuns itself if it hits a tree or rock), **tusk sweep**, takes 25% less damage | core, tusks, stones |
| **Venom Serpent** | **spine chain** (head + ~8 segments + tail, slithers in a wave, coils) | **Poison spit** in arcs that leaves poison puddles for 4 s, **lunge bite** | core, venom sac, stones |
| **Thunder Hawk** | **bird** (body, two flapping wings, tail; flies with a ground shadow) | Circles at range, **telegraphed dive** along a line, **calls lightning** on you | core, thunder feathers, stones |
| **Stone-arm Spirit Ape** | **brute biped** (long arms) | **Hurls boulders**, **ground-slam shockwave**, **enrages** below 30% HP (faster, reddened) | core, ape hide, stones |

- **Kings:** each ground has a **beast king**: bigger, much tougher, with one extra move.
- **Art:** one painted reference per beast (WAI-illustrious; side view; same style as the wolf), cut into rig parts.
- **Attack effects:** reuse the painted M0f spells (poison, rock, lightning).
- **Drops (your choice):** cores and stones as before. The materials sell at the market and are kept for crafting later.

## 3. Hunting grounds (own ground each, mixed populations, realm bands)

| Ground | Band | Population | King |
|---|---|---|---|
| **Baishou Forest** (existing) | QC 1–5 | wolves 60%, boar 20%, hawk 10%, serpent 10% | Silvermane Wolf King |
| **Iron-Tusk Hills** | QC 4–9 | boar 55%, wolves 20%, ape 15%, hawk 10% | Iron-hide Boar King |
| **Rockfall Ravine** | QC 7–12 | ape 50%, boar 20%, hawk 15%, serpent 15% | Stone-arm Ape King |
| **Mistvenom Marsh** | QC 10–15 | serpent 55%, ape 15%, hawk 15%, boar 15% | Venom Serpent Queen |
| **Thundercloud Cliffs** | QC 14 – Foundation | hawk 50%, ape 25%, serpent 25% | Thunder Hawk Lord |

- **Open world:** beasts have fixed levels for their ground, so you can hunt anywhere and danger is the limit.
- **Train → Hunt:** pick a ground (its band and main beasts are shown), then a normal hunt or **challenge the king**.
- **Art:** each new ground gets its own painted ground texture and props: hills, ravine rocks, marsh reeds and pools, cliff stones and pines.

## 4. Stores

| Store | Who | Stock |
|---|---|---|
| **Town market** | everyone | Qi Gathering 30, Meridian Healing 60, **Foundation Pill 480** (rare outside sects), battle quick items |
| **Sect store** | genius, demonic | the same at sect prices (Qi Gathering 25, Healing 50, **Foundation Pill 300**) + the sect-only **Layer-Crossing Pill** |

- The mortal's dearer Foundation Pill is checked by the balance bot (the target stays ~60–90).

## 5. Combat stats (cave panel)

| Stat | What it does |
|---|---|
| HP | how much damage you can take |
| Qi | pays for techniques |
| Power | damage multiplier |
| Basic art | damage per hit, hits per second, range |
| Element effect | on-hit effect (burn, slow, chain…) |
| Movement speed | |
| Dash stamina | |
| Realm tier | bigger, stronger shots against lower realms |

Each stat also shows how injuries and old-age decline change it right now.

## 6. Tasks

| # | Task | Size |
|---|---|---|
| r.1 | Hunt-only Train (grounds, mixed spawns, kings, realm bands); humans kept for events and the sandbox | M |
| r.2 | Human inventories + exact drops | S |
| r.3 | Town market + sect store by origin | S |
| r.4 | Auto-collect loot (magnet + end-of-fight sweep) | S |
| r.5 | Combat stats panel | S |
| r.6 | Seclusion slider + typed duration | S |
| r.7 | Passive cultivation at the cave (40%) | S |
| r.8 | Beast art: 4 painted references (+ variants) → 4 rigs (quadruped, spine chain, bird, brute) | L |
| r.9 | Beast behaviours (charge, spit and puddles, dive and lightning, boulders, slam, enrage) + kings + drops | L |
| r.10 | 4 hunting grounds (ground + props art) and map builder | M |
| r.11 | Balance bot update, tests, builds, report | S |

**Buzz estimate:** about 150–250 (beasts about 50–80, grounds about 50–80, rerolls), against 1,111 spent of 20,000.
