# Proofread pass B — story and world text

State: repo at `0371b0e` (after the 11-commit pull: secret realms, Mission Hall, Bounty Hall, Xuesha raids). Read-only review: no repo file was edited.
Base glossary: `DESIGN/16-xianxia-glossary.md` (names fixed there are kept). Lead's starting glossary used for the rest (spirit stones, insight, cave abode, storage pouch, Senior Brother, Fellow Daoist, …).

## Files read in full (current code)

| Group | Files |
|---|---|
| Ink events | `project/ink/events/`: `main.ink`, `qinghe.ink`, `baishou.ink`, `wanbao_road.ink`, `yunmu_xuezhao.ink`, `demonic.ink`, `realms.ink`, `missions.ink`, `bounties.ink`, `raids.ink` (+ `events_index.json`) |
| World / life text | `project/scripts/core/world_map.gd`, `world.gd`, `life.gd` (all narrative lines), `secret_realm.gd`, `missions.gd`, `bounties.gd`, `director.gd`, `demonic.gd`, `forging.gd` |
| UI text in scope | `project/scripts/ui/event_panel.gd`, `project/scenes/boot.gd` |
| Adjacent (services labels / road text live here) | `project/scenes/world_map.gd` (place panel, road lines, travel log lines), `project/scenes/residence.gd` (read for cross-checks only) |

Table legend — type: `term` (xianxia / glossary word), `grammar`, `consistency`, `address`, `wording` (modern/Western word that breaks the mood), `clarity`, `content-safety`. "(optional)" = low priority, lead can drop it. ⚠ = a test asserts this string, or part of it, so the apply task must sync the test. `¦` stands for the Ink alternative separator `|`.

---

## 1. Top 10 most important changes

1. **The Hermit's "chess" is Go** — `yunmu_xuezhao.ink:39, 46, 55` and `world_map.gd:73`. The event describes black and white stones, a living group and a great dragon: that is Go / weiqi (围棋), not chess. The title is player-facing (rebuild `events_index.json`).
2. **"Truth Eye" → "Truth-Seeing Eye"** — `realms.ink:51, 52`. The talent's name is "Truth-Seeing Eye" (`talents.gd:371`), like "Spirit-Seeing Eye". ⚠ `test_realms.gd:110, 116` check the substring "Truth Eye" and must be updated with it.
3. **Spirit stones everywhere money is named; one lock-hint wording** — every "N stones" price or reward in dialogue, choice labels and results becomes "N spirit stones" (rows 1, 4, 5, 11, 12, 16–18, 24, 26, 28–30, 47–49, 62, 83, 89–94); lock hints unify to "You need N spirit stones" (currently 4 variants: "You have fewer than 3…", "You do not have 20…", "You need 12…", bare "80 spirit stones").
4. **Bag → pouch / storage pouch** — "purse" (6 places) and bare "pouch" become "pouch" / "storage pouch" (`wanbao_road.ink:35, 275, 287`; `yunmu_xuezhao.ink:97`; `raids.ink:74`; `realms.ink:305, 322`; `missions.gd:319` "in your bags").
5. **Rank and system names from DESIGN/16** — "servant" → "servant disciple", "points of contribution" → "contribution points" (`missions.ink:39`, `missions.gd:265`).
6. **"boy of about twenty" → "youth of about twenty"** (`wanbao_road.ink:15`) and **"a young outer disciple" → "an outer disciple"** (`raids.ink:122`): adult or age-ambiguous words cleaned up for the 18+ rules ("boy" for a 20-year-old; a dark-path captive called "young").
7. **"Died: %s." → "Died of %s."** (`life.gd:1242`). Death causes are "old age: your lifespan ran out at 80", "the Heavenly Tribulation"… → the Chronicle showed "Died: old age: your lifespan ran out at 80." (double colon). `demonic.gd:199` already writes "Died of %s".
8. **Modern/Western words in events** — "gentleman"/"pockets" (`wanbao_road.ink:121`), "sword-bearers" (:167), "water-woman" (:185), "wolf alpha" (`baishou.ink:13, 17, 30`), "cross hands" (`yunmu_xuezhao.ink:14, 26`), "customer" (`bounties.ink:34`), "slave cart" (`raids.ink:72`), "tea-house" (:210), "herb store" → "herb storeroom" (`realms.ink:173`).
9. **Full names at first mention / proper-name capitals** — "the Pavilion" → "the Wanbao Pavilion" (`wanbao_road.ink:16`, matches :75); market names in `world_map.gd` ("Qinghe City Market", "Hunters' Camp Trading Fire", "Cloudmist Market", "Puppet Village Dark Market", "Travelling Peddler"); realm band labels spell out "Foundation Establishment".
10. **Title-screen help line** — `boot.gd:142`: label case aligned with the loadout panel / HUD ("Basic Art", "Divine Art", "Mystical Ability", "movement art", "Ward") and the unlisted keys added (V/B/N talent arts, Z/C artifacts, `controls.gd:13-14`).

---

## 2. Change table

### `project/ink/events/qinghe.ink` (unchanged file from before the pull)

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 1 | qinghe.ink:13 | `"Three stones to cross, young immortal,"` | `"Three spirit stones to cross, young Immortal,"` | term | spirit stones on first mention; "Immortal" is a title, capitalised like the same event's L24, 46, 78 |
| 2 | qinghe.ink:18 | `The Willow Ferry ferryman says Baishou's beasts grow restless; one wolf drank at the river like an ox.` | `The ferryman at Willow Ferry says the beasts of Baishou Forest grow restless; one wolf drank at the river like an ox.` | grammar | "Willow Ferry ferryman" is clumsy; the journal rumour should carry the full region name |
| 3 | qinghe.ink:20 | `§lock:You have fewer than 3 spirit stones§Pay the three spirit stones` | `§lock:You need 3 spirit stones§Pay the three spirit stones` | consistency | all other lock hints read "You need N spirit stones" |
| 4 | qinghe.ink:47 | `We can pay twenty-five stones. It is all the village has.` | `We can pay twenty-five spirit stones. It is all the village has.` | term | first mention of the reward; glossary money → spirit stones |
| 5 | qinghe.ink:52 | `The headman presses a cloth bundle of stones into your hands` | `The headman presses a cloth bundle of spirit stones into your hands` | term | same reason |

Note: the title "The Defence of Willow Ferry" stays — British spelling is the project's house style (`defence` in `attributes.gd`, `combat_world.gd:700`, `character_panel.gd:165`).

### `project/ink/events/baishou.ink` (unchanged file)

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 6 | baishou.ink:13 | `sleeps a wolf alpha` | `sleeps the pack's lead wolf` | wording | "alpha" is modern animal-behaviour jargon; xianxia says lead wolf / pack leader. Flags the enemy name "Wolf Alpha" to pass A |
| 7 | baishou.ink:17 | `The alpha's ear twitches` | `The lead wolf's ear twitches` | consistency | follows row 6 |
| 8 | baishou.ink:30 | `The alpha is on its feet before you finish the breath.` | `The lead wolf is on its feet before you finish the breath.` | consistency | follows row 6 |
| 9 | baishou.ink:64 | `telling the newcomers about the wolf king.` | `telling the newcomers about the Wolf King.` | consistency (optional) | a title; matches "Silvermane Wolf King" in L68 |
| 10 | baishou.ink:65 | `[Buy the fire a round and listen]` | `[Buy a round for the fire and listen]` | grammar | "buy the fire a round" reads awkwardly in English |
| 11 | baishou.ink:71 | `Thirty stones and I'll draw you the way, and the moon times.` | `Thirty spirit stones and I'll draw you the way, and tell you which night.` | term | spirit stones; "the moon times" is unclear |
| 12 | baishou.ink:72 | `[Pay her thirty stones]` | `[Pay her thirty spirit stones]` | consistency | matches the lock hint at L78 ("You need 30 spirit stones") |
| 13 | baishou.ink:75 | `drop a core into the water` | `drop the beast core into the water` | term | "beast core" is the term at L71 and L76 |

### `project/ink/events/wanbao_road.ink` (only `sect_summons:300` changed in the pull)

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 14 | wanbao_road.ink:15 | `The thief is a boy of about twenty` | `The thief is a youth of about twenty` | content-safety | 20 is an adult; avoid "boy" under the 18+ wording rules; "youth" is the xianxia word |
| 15 | wanbao_road.ink:16 | `for half what the Pavilion charges` | `for half what the Wanbao Pavilion charges` | consistency | first mention of 万宝阁 (Wanbao Pavilion); matches L75 |
| 16 | wanbao_road.ink:16 | `give you ten stones and me a beating` | `give you ten spirit stones and me a beating` | term | spirit stones |
| 17 | wanbao_road.ink:18 | `counts out ten stones` | `counts out ten spirit stones` | consistency | follows row 16 |
| 18 | wanbao_road.ink:23 | `[Buy a Sharp Edge Talisman for 12 stones]` | `[Buy a Sharp Edge Talisman for 12 spirit stones]` | consistency | matches the lock hint on the next line |
| 19 | wanbao_road.ink:35 | `your purse is lighter` | `your pouch is lighter` | consistency | glossary bag → storage pouch; "purse" is a Western money bag |
| 20 | wanbao_road.ink:49 | `a ruined shrine north of Qinghe City glows at night` | `a ruined shrine north-west of Qinghe City glows at night` | consistency (optional) | map: ancient_shrine (0.10, 0.645) is north-west of qinghe_city (0.33, 0.77) |
| 21 | wanbao_road.ink:53 | `the old shrine north of Qinghe City glows at night` | `the old shrine north-west of Qinghe City glows at night` | consistency (optional) | same as row 20 |
| 22 | wanbao_road.ink:73 | `who come for the music and not only the rest.` | `who come for the music and not only for the rest.` | grammar | missing "for" in the parallel phrase |
| 23 | wanbao_road.ink:79 | `[Ask whether she would spend the night with you (30 stones)]` | `[Ask whether she would spend the night with you (30 spirit stones)]` | consistency | ⚠ keep the prefix "Ask whether": `test_events.gd:84, 96, 100` press the choice by it |
| 24 | wanbao_road.ink:119 | `[Pay the twenty stones]` | `[Pay the twenty spirit stones]` | consistency | L118 already says "twenty spirit stones" |
| 25 | wanbao_road.ink:121 | `He bows like a gentleman and steps aside. "May your road be smooth, and your pockets fuller next time."` | `He bows with a scholar's courtesy and steps aside. "May your road be smooth, and your pouch fuller next time."` | wording | "gentleman" and "pockets" are Western/modern; pouch is the bag term |
| 26 | wanbao_road.ink:123 | `§lock:You do not have 20 spirit stones§Pay the twenty stones` | `§lock:You need 20 spirit stones§Pay the twenty spirit stones` | consistency | standard lock hint and choice wording |
| 27 | wanbao_road.ink:167 | `two sword-bearers in mismatched armour` | `two sword cultivators in mismatched armour` | wording | "sword-bearer" is not a xianxia or common English term |
| 28 | wanbao_road.ink:168 | `"Fifty stones, or your bones,"` | `"Fifty spirit stones, or your bones,"` | term | spirit stones |
| 29 | wanbao_road.ink:169 | `[Pay fifty stones]` | `[Pay fifty spirit stones]` | consistency | same |
| 30 | wanbao_road.ink:173 | `§lock:You do not have 50 spirit stones§Pay fifty stones` | `§lock:You need 50 spirit stones§Pay fifty spirit stones` | consistency | standard lock hint |
| 31 | wanbao_road.ink:185 | `You draw. The water-woman smiles.` | `You draw. The water cultivator smiles.` | wording | "water-woman" reads like a creature |
| 32 | wanbao_road.ink:190 | `is in their packs now, and now it is yours.` | `is in their packs, and now it is yours.` | grammar | doubled "now" |
| 33 | wanbao_road.ink:208 | `wandering cultivator, no sect, no fixed abode, no manners.` | `rogue cultivator, no sect, no fixed abode, no manners.` | consistency | one term for 散修; the toll log (L151) already says "rogue cultivator" — lead please confirm rogue vs wandering |
| 34 | wanbao_road.ink:210 | `a tea-house in Cloudmist` | `a teahouse in Cloudmist` | grammar | bounties.ink spells "teahouse" |
| 35 | wanbao_road.ink:227 | `Shared a fire and a blanket with a wandering cultivator on the road.` | `Shared a fire and a blanket with a rogue cultivator on the road.` | consistency | follows row 33 |
| 36 | wanbao_road.ink:248 | `You finish your seclusion with its core in your hand.` | `You finish your seclusion with its beast core in your hand.` | term | beast core |
| 37 | wanbao_road.ink:275 | `a hand reaching for the pouch at your side.` | `a hand reaching for the storage pouch at your side.` | term | glossary bag → storage pouch |
| 38 | wanbao_road.ink:287 | `you are lighter in purse and in spirit.` | `you are lighter in pouch and in spirit.` | consistency | pouch |
| 39 | wanbao_road.ink:303 | `A senior gives each disciple a pill for their patience.` | `A senior brother gives each disciple a pill for their patience.` | address (optional) | the xianxia address for an upperclassman; "a senior" is acceptable too |

### `project/ink/events/yunmu_xuezhao.ink` (unchanged file)

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 40 | yunmu_xuezhao.ink:14 | `or cross hands with my attendant.` | `or exchange pointers with my attendant.` | wording | 切磋 = "exchange pointers" in English xianxia (use "spar" if the lead prefers plain English) |
| 41 | yunmu_xuezhao.ink:26 | `[Cross hands with the attendant]` | `[Exchange pointers with the attendant]` | consistency | follows row 40 |
| 42 | yunmu_xuezhao.ink:27 | `Her palms already shine with tide qi.` | `Her palms already shine with water qi.` | term (optional) | her element is water (`combat_world.gd` caster); "tide qi" is not a standard term |
| 43 | yunmu_xuezhao.ink:39 | `# title: The Hermit's Chess Game` | `# title: The Hermit's Game of Go` | term | the game is Go / weiqi 围棋 (black and white stones, a living group L52, a great dragon L57), not chess; title is player-facing |
| 44 | yunmu_xuezhao.ink:46 | `a stone chessboard` | `a stone Go board` | term | follows row 43 |
| 45 | yunmu_xuezhao.ink:55 | `from a hermit at chess.` | `from a hermit at Go.` | consistency | follows row 43 |
| 46 | yunmu_xuezhao.ink:77 | `I buy blood, friend.` | `I buy blood, Fellow Daoist.` | address (optional) | xianxia address |
| 47 | yunmu_xuezhao.ink:77 | `sixty stones a bowl.` | `sixty spirit stones a bowl.` | term | first mention; spirit stones |
| 48 | yunmu_xuezhao.ink:79 | `You leave with sixty stones` | `You leave with sixty spirit stones` | consistency | follows row 47 |
| 49 | yunmu_xuezhao.ink:84 | `(a Binding Talisman, 40 stones)` | `(a Binding Talisman, 40 spirit stones)` | consistency | matches the lock hint "You need 40 spirit stones" |
| 50 | yunmu_xuezhao.ink:97 | `with your purse lighter` | `with your pouch lighter` | consistency | pouch |

Note: "Golden Disciple {name}" (L14), "Patriarch" (L14, 18, 29, 33) and "Heaven-grade, truly." (L29) are kept — they match DESIGN/03–05 (Patriarch Qin Wuya; golden disciple) and "Heaven-grade" is safe for any root the player rolled. Glossary additions are proposed in §4.

### `project/ink/events/demonic.ink` (+1 rumour line in the pull)

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 51 | demonic.ink:54 | `You carry something rare in you, friend.` | `You carry something rare in you, little friend.` | address | 小友 = "little friend", older cultivator to a younger one (same as realms.ink:204) |
| 52 | demonic.ink:70 | `His sack holds other people's gifts, cut out and dried.` | `His sack holds other people's talents, cut out and dried.` | clarity | "talent" is the game's word (L71, L75) |

The new rumour at L76 ("The Wanbao Bounty Hall has a notice up for a bone digger called Hu…") is correct and fits 挖骨胡 and the Bounty Hall — no change.

### `project/ink/events/realms.ink` (new)

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 53 | realms.ink:51 | `[Look through the riddle with your Truth Eye]` | `[Look through the riddle with your Truth-Seeing Eye]` | consistency | talent name is "Truth-Seeing Eye" (`talents.gd:371`). ⚠ `test_realms.gd:110, 116` assert "Truth Eye" → change to "Truth-Seeing Eye" |
| 54 | realms.ink:52 | `Your Truth Eye sees the answer burned into the grain` | `Your Truth-Seeing Eye sees the answer burned into the grain` | consistency | same as row 53 |
| 55 | realms.ink:86 | `someone long ago left a jade box and a pouch of stones.` | `someone long ago left a jade box and a pouch of spirit stones.` | term (optional) | spirit stones |
| 56 | realms.ink:153 | `[Sweep the corridor with your divine sense (Divine Sense 22)]` | `[Sweep the corridor with your Divine Sense (Divine Sense 22)]` | consistency | capitalise the attribute name, as the label already does |
| 57 | realms.ink:154 | `Your divine sense finds the pressure formation under every third tile.` | `Your Divine Sense finds the pressure formation under every third tile.` | consistency | same |
| 58 | realms.ink:173 | `the master's herb store, mostly dust` | `the master's herb storeroom, mostly dust` | clarity | "store" is the shop word (sect store); this is a storage room |
| 59 | realms.ink:305 | `and the keeper's purse.` | `and the keeper's pouch.` | consistency | pouch |
| 60 | realms.ink:322 | `Their purses and pills are yours.` | `Their pouches and pills are yours.` | consistency | pouch |

Kept as is (test-coupled, all good English): "Incense fire" (47), "will not open again for a year" (93), "Comprehension 22" (46), "Body 22" (55, 58), "Sit before the door…" (59), "remnant soul" (203), "qi 1.3" (211), "The bronze puppet…" / "Three hundred years…" (188, 203, 204), "apes have moved back" (215), "Foundation Establishment" (243), "Turn back while you can" (253).

### `project/ink/events/missions.ink` (new)

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 61 | missions.ink:39 | `"A servant with a hundred points of contribution and five layers of Qi Condensation.` | `"A servant disciple with a hundred contribution points and five layers of Qi Condensation.` | consistency | DESIGN/16: "Servant disciple" (杂役弟子) and "contribution points" |

Rest of the file reads clean. "Dao Heart 20" lock (58) and "Comprehension 20" lock (63) are test-coupled — keep.

### `project/ink/events/bounties.ink` (new)

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 62 | bounties.ink:11 | `"The hall is offering three hundred? I am insulted. Sit, or draw."` | `"The Bounty Hall is offering three hundred spirit stones? I am insulted. Sit, or draw."` | term | full name and spirit stones on first mention in the event |
| 63 | bounties.ink:34 | `Or are you a customer?` | `Or are you a buyer?` | wording | "customer" is modern commercial English |

### `project/ink/events/raids.ink` (new)

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 64 | raids.ink:17 | `"Senior brother! The elders want thirty heads from this one. Help us, or stand aside."` | `"{male: Senior brother!¦Senior sister!} The elders want thirty heads from this one. Help us, or stand aside."` | address | a female Xuesha disciple is addressed as Senior Sister (师姐); `male` is already an Ink variable (main.ink:54) |
| 65 | raids.ink:51 | `"Suit yourself, senior brother." The ropes go on filling.` | `"{male: Suit yourself, senior brother.¦Suit yourself, senior sister.}" The ropes go on filling.` | address | same as row 64 |
| 66 | raids.ink:72 | `Freed a slave cart of the Xuesha raiders on the Qinghe road.` | `Freed a cart of captives from the Xuesha raiders on the Qinghe road.` | wording | "slave cart" is blunt modern Western phrasing; the event says captives |
| 67 | raids.ink:74 | `The cart is gone, and so is your purse.` | `The cart is gone, and so is your pouch.` | consistency | pouch |
| 68 | raids.ink:107 | `§lock:80 spirit stones§Ransom a family` | `§lock:You need 80 spirit stones§Ransom a family` | consistency | standard lock hint |
| 69 | raids.ink:122 | `a young outer disciple from some minor sect` | `an outer disciple from some minor sect` | content-safety | no sexual content here, but the captive can be sacrificed or used with the Soul Lamp; drop "young" to avoid any age reading |
| 70 | raids.ink:124 | `§lock:120 spirit stones§Buy a captive cultivator` | `§lock:You need 120 spirit stones§Buy a captive cultivator` | consistency | standard lock hint |

Kept as is (test-coupled): `[Lead the raid]` (35), `[Ransom a family and send them home (80 spirit stones)]` (101), `[Break the cages]` (108), `[Buy a captive cultivator (120 spirit stones)]` (120).

### `project/scripts/core/world_map.gd`

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 71 | world_map.gd:10 | `"band": "Qi Condensation 8 – Foundation"` | `"band": "Qi Condensation 8 – Foundation Establishment"` | consistency | full realm name |
| 72 | world_map.gd:11 | `"band": "Foundation – Core Formation"` | `"band": "Foundation Establishment – Core Formation"` | consistency | full realm name |
| 73 | world_map.gd:12 | `"band": "all realms"` | `"band": "All realms"` | consistency | capitalised like the other bands |
| 74 | world_map.gd:53 | `"closed": "Beasts of Foundation and Core Formation rule here. Beyond your realm (later content)."` | `"closed": "Spirit beasts of Foundation Establishment and Core Formation rule here. Beyond your realm (later content)."` | consistency | "spirit beasts" + full realm name |
| 75 | world_map.gd:73 | `"desc": "A lonely peak with an old pine and a stone chessboard."` | `"desc": "A lonely peak with an old pine and a stone Go board."` | consistency | follows "chess" → "Go" (row 43) |
| 76 | world_map.gd:131 | `"name": "Qinghe City market"` | `"name": "Qinghe City Market"` | consistency | proper name, like "Wanbao Grand Market" |
| 77 | world_map.gd:133 | `"name": "Hunters' Camp trade fire"` | `"name": "Hunters' Camp Trading Fire"` | grammar | "trade fire" reads like a command; it is the trading fire of baishou.ink:63 |
| 78 | world_map.gd:135 | `"name": "Cloudmist market"` | `"name": "Cloudmist Market"` | consistency | proper name |
| 79 | world_map.gd:137 | `"name": "Puppet Village dark market"` | `"name": "Puppet Village Dark Market"` | consistency | capitalise; "dark" vs "black" is a lead decision (see questions) |
| 80 | world_map.gd:143 | `"name": "Travelling peddler"` | `"name": "Travelling Peddler"` | consistency | proper label |

All region names, `zh` characters and all 22 location descriptions are correct and read well (see §3 for the 汉字 check; the three secret realm descriptions read well and use "cave abode", "guardians", "Foundation Establishment" correctly).

### `project/scripts/core/world.gd`

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 81 | world.gd:55 | `Hunters swear the hidden Spirit Spring in Baishou runs with qi again.` | `Hunters swear the hidden Spirit Spring in Baishou Forest runs with qi again.` | consistency (optional) | full region name |
| 82 | world.gd:135 | `Your hut there is ashes; it will take a month to rebuild.` | `Your hut there lies in ashes; it will take a month to rebuild.` | grammar | missing verb |

Tide and raid rumours/news/log lines (25, 30–31, 38–39, 83, 89–90, 100–101) read correct and consistent; no change.

### `project/scripts/core/life.gd` (narrative lines only)

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 83 | life.gd:315 | `gave up their pouch (%d stones).` | `gave up their pouch (%d spirit stones).` | term | spirit stones |
| 84 | life.gd:516 | `A caravan guard swears the old shrine north of Qinghe City glows at night.` | `A caravan guard swears the old shrine north-west of Qinghe City glows at night.` | consistency (optional) | same map fact as rows 20–21 |
| 85 | life.gd:1242 | `c.add_log("Died: %s." % cause, true)` | `c.add_log("Died of %s." % cause, true)` | grammar | causes are "old age: your lifespan ran out at 80", "the Heavenly Tribulation", "the Calamity Poison Body: …", "Severed Yin Meridians: …" → "Died: old age: …" has a double colon; `demonic.gd:199` already writes "Died of %s". `test_life.gd:112` checks `cause_of_death.begins_with("old age")` (unchanged) |

Everything else in `life.gd` (tavern rumours, Spirit-Seeing Eye lines, Kirin luck, curse warnings, insight/Qi deviation/beast/messenger lines, breakthrough and tribulation lines, item results, fight result lines, death line) reads correct; "a lost purse" (406) stays on purpose — it is a literal money purse someone lost, not a cultivator's bag; "Broke through to %s." (674) and "Liufang Year %d, %s, day %d" (103) are test-coupled and stay. "base" is the chalk/UI short form of cultivation base — propose in §4.

### `project/scripts/ui/event_panel.gd`

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 86 | event_panel.gd:133 | `"An encounter"` | `"An Encounter"` | consistency | fallback title in Title Case like every event title |

No change to "Continue" (204) — `test_realms.gd:184` checks `pick.text == "Continue"`. "You now hold a cave at %s" (289) is acceptable under DESIGN/16 ("Your cave" in short UI text).

### `project/scripts/core/secret_realm.gd`

No changes. The three blurbs (16, 18, 20) read well. The Enter button labels ("sealed, opens in N days", "continue: N passed", "(reopened)") are test-coupled and clear enough.

### `project/scripts/core/missions.gd` (messages; titles are pass A)

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 87 | missions.gd:265 | `Passed the outer-disciple examination of the %s: no longer a servant.` | `Passed the outer-disciple examination of the %s: no longer a servant disciple.` | consistency | DESIGN/16 rank name |
| 88 | missions.gd:319 | `"%d / %d in your bags"` | `"%d / %d in your storage pouch"` | term | glossary bag → storage pouch (not test-asserted) |

All other messages read correct ("Mission complete: …", "Mission: %d of %d …", "The caravan is lost…", "A mission ran out of time…", chore and exchange lines; test-coupled strings untouched).

### `project/scripts/core/bounties.gd` (messages; target names/blurbs are fine)

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 89 | bounties.gd:107 | `A Wanbao physician buys it for 300 stones.` | `A Wanbao physician buys it for 300 spirit stones.` | term | spirit stones |
| 90 | bounties.gd:129 | `Paid the Bounty Hall %d stones to quietly withdraw your notice.` | `Paid the Bounty Hall %d spirit stones to quietly withdraw your notice.` | term | spirit stones |
| 91 | bounties.gd:130 | `A clerk takes your stones and your notice comes down from the board.` | `A clerk takes your spirit stones and your notice comes down from the board.` | term | spirit stones |
| 92 | bounties.gd:138 | `"a corpse costs %d stones"` | `"a corpse costs %d spirit stones"` | term | spirit stones |
| 93 | bounties.gd:154 | `You walk out with half your own bounty (%d stones).` | `You walk out with half your own bounty (%d spirit stones).` | term | ⚠ keep "stamps the claim" (`test_bounties.gd:118`) |
| 94 | bounties.gd:162 | `"Bounty: %s — last seen at %s (%d stones)"` | `"Bounty: %s — last seen at %s (%d spirit stones)"` | term | ⚠ keep the name and "last seen at" (`test_bounties.gd:50, 48`) |

"last seen at %s" (54), "pays %d spirit stones" (91), "your own %s" (111), "…spirit stones on your head" (164), "remembers" (136), "doubled" (157) are test-coupled and stay.

### `project/scripts/core/demonic.gd`

No changes needed in the messages; "Righteous sects have posted a bounty on you in Wanbao City…" (32, test-coupled "bounty"), the spare/kill/capture/devour/graft/sacrifice/Soul Lamp lines and the monthly news line all read correct.

### `project/scripts/core/forging.gd`

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 95 | forging.gd:9 | `"where": "a Fire place (Qingxu Sect)"` | `"where": "a Fire-element place (Qingxu Sect)"` | clarity | "Fire place" reads as "fireplace"; matches the map's "element Fire" wording |
| 96 | forging.gd:10 | `"where": "a Lightning place (Thundercloud Cliffs)"` | `"where": "a Lightning-element place (Thundercloud Cliffs)"` | clarity | same |
| 97 | forging.gd:11 | `"where": "a Water place (Willow Ferry, Cloudmist Town, the Spirit Spring, the marsh)"` | `"where": "a Water-element place (Willow Ferry, Cloudmist Town, the Spirit Spring, the marsh)"` | clarity | same |

Messages stay readable; "beast-blood bath" (12) is test-coupled (`test_demonic.gd:119`) and fine.

### `project/scenes/boot.gd`

| # | file:line | current text | proposed text | type | reason |
|---|---|---|---|---|---|
| 98 | boot.gd:142 | `WASD move · mouse aim · LMB basic art · RMB/Q/E techniques · R divine art · F mystical ability · Space movement · Shift ward` + second line | `WASD move · mouse aim · LMB Basic Art · RMB/Q/E techniques · R Divine Art · F Mystical Ability · Space movement art · Shift Ward` + second line with `V/B/N talent arts · Z/C artifacts` added before `L loadout` | consistency | match the labels in `loadout_panel.gd:51, 65-67` and `combat_hud.gd:296`, and list the keys defined in `controls.gd:13-14` that the help line omits |

The title 逆天之路 (Path Against Heaven, boot.gd:38) is correct; the adult prompt (173–178) and the old-save notice (71) are clear and keep the 18+ wording intact — no change.

### Adjacent: `project/scenes/world_map.gd` (place panel / road text, for the lead to route to pass A)

Not in my file list but the services labels and road text live here; flagged only:

- L165–170 services labels are lower case mixed ("tavern (rumours)", "inn (rest)", "pleasure house", "Quiet Rooms for rent (qi %.1f)"); consider "Tavern (rumours)", "Inn (rest)", "Pleasure House", "Quiet Rooms for rent".
- L198/200/201/251/309/319/341: road/travel lines read well ("You age %.2f years on the road and cultivate at %d%% while walking.", "A flying treasure (Wind-Riding Sword: Cloudmist, Wanbao) would halve the journey.", "Your Hawk-Spirit Eye", "Saw an ambush coming and took a detour.", "Arrived at %s."); no change needed. `render_starts.gd:118, 127` assert "your hut here: 1.0" and "Route: 2 days" — do not touch those formats.
- `_band_text` (209–210) prints "Qi Condensation 1–8" / "Qi Condensation 1–Foundation" — could spell "Foundation Establishment" like row 71–72, but it is pass A's UI text.

---

## 3. 汉字 check

Existing Chinese in scope — every character is correct simplified Chinese and fits its meaning:

| Name | 汉字 | Where | Verdict |
|---|---|---|---|
| Qinghe Kingdom | 清河国 | world_map.gd:8 | ✓ 清河 "clear river" + 国; fits the mortal river kingdom |
| Baishou Forest | 百兽林 | world_map.gd:9 | ✓ 百兽 "hundred beasts" + 林; fits |
| Yunmu Mountains | 云幕山 | world_map.gd:10 | ✓ 云幕 "cloud curtain" + 山; fits the cloud-wrapped peaks |
| Xuezhao Marsh | 血沼 | world_map.gd:11 | ✓ 血 "blood" + 沼 "marsh"; 2 characters where the others have 3, but it reads well as a proper name (血沼泽 would be plainer; not needed) |
| Wanbao City | 万宝城 | world_map.gd:12 | ✓ 万宝 "ten thousand treasures" + 城 |
| Ancient Shrine Secret Realm | 古祠秘境 | secret_realm.gd:15, realms.ink:8 | ✓ (DESIGN/16) |
| Fallen Immortal's Cave Abode | 陨仙洞府 | secret_realm.gd:17, realms.ink:115 | ✓ (DESIGN/16) |
| Blood Altar Secret Realm | 血坛秘境 | secret_realm.gd:19, realms.ink:232 | ✓ (DESIGN/16) |
| The Red-Silk Thief | 红绸盗 | bounties.gd:21, bounties.ink | ✓ (DESIGN/16) |
| Bone-Digger Hu | 挖骨胡 | bounties.gd:24, bounties.ink | ✓ (DESIGN/16) |
| Qingxu / Xuanji / Xuesha sects | 清虚宗 / 玄机宗 / 血煞宗 | DESIGN/16, comments | ✓ |
| Title screen | 逆天之路 | boot.gd:38 | ✓ "the road against Heaven" |

Notes (not errors):
- 血沼 (Xuezhao, the marsh) and 血煞 (Xuesha, the sect) differ by one character and sound close in pinyin. That is consistent everywhere; just be aware players may mix them up.
- `Xuanfeng Peaks` in DESIGN/03 is 悬峰 (2 characters, no 山). Fine as a name; consider 悬峰山 if it ever gets a label.

Chinese that exists only in docs and should be in DESIGN/16's names table (see §4): 万宝阁 (Wanbao Pavilion, DESIGN/03), 流放大陆 / 流放门 / 铁血原 / 飘岛海 / 骸骨漠 / 悬峰.

Proposed 汉字 for story names that have none yet (all optional, for DESIGN/16; a native check is welcome):

| Name | Proposed 汉字 | Meaning / fit |
|---|---|---|
| Wanbao Pavilion | 万宝阁 | Already in DESIGN/03; used in wanbao_road.ink:75 |
| Ten-Thousand-Lantern Street | 万灯街 | 万 "ten thousand" + 灯 "lantern" + 街 "street" |
| House of Drifting Lanterns | 浮灯楼 | 浮 "drift" + 灯 "lantern" + 楼 "storeyed house" (fits "three storeys") |
| Cloud-Washing Terrace | 洗云台 | 洗云 "washing clouds" + 台 "terrace" |
| Plum Blossoms in Three Variations | 梅花三弄 | The real guqin piece (梅花三弄) |
| guqin | 古琴 | Already pinyin in the text; standard |
| Go (the game) | 围棋 | For the hermit's game |
| Golden Disciple | 金传弟子 | Xuanji's titled disciple (DESIGN/03, 04); lead to confirm against 真传弟子 "core disciple" in DESIGN/16 |
| Outer Affairs Steward | 外事管事 | The steward in missions.ink:39 |
| Elder Mo | 莫长老 | yunmu_xuezhao.ink:13 |
| Yue Lan | 月兰 | "moon orchid"; fits the lantern house |
| Lan Qiu | 兰秋 | "orchid autumn" |
| Shen Ye | 沈夜 | surname 沈 + 夜 "night" |
| Ma Ju | 马菊 | surname 马 + 菊 "chrysanthemum" |
| Willow Ferry | 柳渡 | 柳 "willow" + 渡 "ferry crossing" |
| Iron-Tusk Hills | 铁牙山 | 铁牙 "iron tusk" + 山 |
| Hunters' Camp | 猎户营 | 猎户 "hunters" + 营 "camp" |
| Spirit Spring | 灵泉 | 灵 "spirit" + 泉 "spring" |
| Cloudmist Town | 云霭镇 | 云霭 "cloud mist" + 镇 "town" |
| Rockfall Ravine | 落石涧 | 落石 "falling rocks" + 涧 "ravine" |
| Thundercloud Cliffs | 雷云崖 | 雷云 "thundercloud" + 崖 "cliff" |
| Hermit's Peak | 隐士峰 | 隐士 "hermit" + 峰 "peak" |
| Xuanji Beast Garden | 玄机兽园 | 兽园 "beast garden" |
| Mistvenom Marsh | 毒瘴泽 | 毒瘴 "poison miasma" + 泽 "marsh" |

---

## 4. NEW TERMS (proposed additions to DESIGN/16)

Cultivation jargon that appears in story/world text and is not yet in the glossary. "Already in use" means the English word is in the game text; the 汉字 is the addition.

| Term (use in game) | 汉字 | Where it appears | Note |
|---|---|---|---|
| Qi | 气 | everywhere | already in use |
| spiritual qi / spirit qi | 灵气 | world_map.gd:51, world.gd:49 | "spirit qi" and "spiritual qi" both appear; pick one (propose "spirit qi") |
| dantian | 丹田 | qinghe.ink:109, life.gd:519, 734, 744 | keep pinyin, lower case (standard in English xianxia) |
| meridians | 经脉 | events, life.gd | already in use |
| qi deviation | 走火入魔 | life.gd:641, 643, 687 | already in use; standard translation |
| insight (cultivation progress, XP) | 感悟 | events, life.gd, missions | already in use; add to DESIGN/16 |
| cultivation base ("base" in short UI) | 修为 | life.gd "+%d base", events "base" | propose: "cultivation base" in full sentences, "base" in chalk/UI |
| seclusion | 闭关 | events, life.gd | already in use |
| formation | 阵法 | wanbao_road.ink:91, realms.ink:142, 154, 177 | already in use; ⚠ unify with residence.gd:990 "spirit-gathering array" → "formation" |
| spirit-gathering formation | 聚灵阵 | realms.ink:211 | the Fallen Immortal's cave abode formation |
| spirit herb | 灵草 | baishou.ink:12, missions.gd:35 | already in use |
| beast core | 妖丹 | baishou.ink:71, 75, 76; wanbao_road.ink:248; world.gd:29 | "core" short form is fine after first mention |
| spirit beast | 灵兽 | world_map.gd, events | already in use; "demonic beast" (妖兽) not used yet |
| beast king | 兽王 | life.gd, tavern rumours | already in use |
| spiritual root / root | 灵根 | qinghe.ink:108 ("Slow roots go deep"), raids.ink:100 | already in use |
| jade slip | 玉简 | realms.ink:205, 211 | standard xianxia term |
| jade token | 令牌 | missions.ink:70 | sect identity token |
| paper crane | 纸鹤 | wanbao_road.ink:300 | message talisman |
| storage pouch | 储物袋 | events (rows 37, 19, 50, 59, 60; missions.gd:319) | from the lead's starting glossary; add to DESIGN/16 |
| remnant soul | 残魂 | realms.ink:203 | already in DESIGN/16 ✓ |
| Heavenly Tribulation / tribulation | 天劫 / 雷劫 | life.gd:1188–1189, 1211 | already in use; 雷劫 for the lightning waves |
| golden core / Foundation | 金丹 / 道基 | Realm names are fixed English (DESIGN/16 rule) | no change; listed for completeness |
| Dao heart | 道心 | ✓ DESIGN/16 | |
| heart demon | 心魔 | ✓ DESIGN/16 | |
| righteous sect | 正道宗门 | demonic.gd:32, world_map.gd:28 | standard xianxia contrast to the demonic sects |
| demonic path / demonic art | 魔道 / 魔功 | demonic.gd, DESIGN/13 | already in use |
| rogue cultivator | 散修 | wanbao_road.ink:208, 227, 151 | choose ONE of "rogue cultivator" / "wandering cultivator" (row 33) |
| Fellow Daoist | 道友 | wanbao_road.ink:118 | add to DESIGN/16 address row |
| little friend | 小友 | realms.ink:204, demonic.ink:54 (row 51) | older cultivator to a younger one |
| Senior Brother / Senior Sister / Junior Brother / Junior Sister | 师兄 / 师姐 / 师弟 / 师妹 | raids.ink:17, 51 (rows 64–65), missions.ink:39 | DESIGN/16 has senior brother / senior sister; add junior forms and the gender rule |
| Patriarch | 老祖 | yunmu_xuezhao.ink:14, 18, 29, 33 | Xuanji's head (Patriarch Qin Wuya, DESIGN/04–05); contrast "Sect Master" 宗主 (Xuesha's Ku Rong) |
| Sect Master | 宗主 | ✓ DESIGN/16 row ("sect master") | |
| Elder | 长老 | ✓ DESIGN/16 | |
| Golden Disciple | 金传弟子 (proposed) | yunmu_xuezhao.ink:14 | Xuanji's titled disciple (DESIGN/03, 04); add to names table — lead to confirm wording |
| Outer Affairs Steward | 外事管事 | missions.ink:39 | sect office that runs the outer-disciple examination |
| Outer-disciple examination | 外门考核 | missions.ink:31, 34 | title "The Outer-Disciple Examination" |
| Mission Hall / contribution points / Contribution Exchange / Bounty Hall | 任务堂 / 贡献点 / 贡献兑换 / 悬赏堂 | ✓ DESIGN/16 | "Mission complete" and "Mission: N of M" are the report lines |
| "Heaven-grade" | 天级 | yunmu_xuezhao.ink:29 | Elder Mo's praise for talent, deliberately not tied to the root tier name (any root can roll the Xuanji start) |
| black market (now "dark market") | 黑市 | world_map.gd:137, residence.gd:721, 953 | lead to decide "dark market" vs "Black Market" |
| battle insight | 战斗感悟 | life.gd:1111 | fine as is |
| Plum Blossoms in Three Variations | 梅花三弄 | wanbao_road.ink:75 | real guqin piece title |
| guqin | 古琴 | wanbao_road.ink:74 | already in the text |
| Go | 围棋 | yunmu_xuezhao.ink (rows 43–45) | replaces "chess" |

Also to add to DESIGN/16's names table (they exist in DESIGN/03 but not in 16): Wanbao Pavilion 万宝阁, Liufang (Continent) 流放大陆, Liufang Gate 流放门, Tiexue Plains 铁血原, Piaodao Sea 飘岛海, Haigu Desert 骸骨漠, Xuanfeng Peaks 悬峰.

---

## 5. Content-rules check (report only)

**Result: no breaches found in the current text.** Details:

- **18+ scenes** (`wanbao_road.ink`: `pleasure_house` / `pleasure_house_night`, `road_cultivator` / `road_cultivator_night`):
  - Every participant is clearly an adult: Yue Lan "perhaps twenty-seven" with `adult_ok(age, 27)`; the road cultivator "about twenty-nine" (female) / "about thirty-one" (male) with `adult_ok(age, 29)`.
  - The protagonist's age is checked twice: `director.gd:41` never offers adult events under 18 or with the toggle off; `event_panel.gd:411-413` `_x_adult_ok` requires `GameSettings.adult and int(a) >= 18 and int(b) >= 18`. `test_events.gd:86–108` check all three cases (toggle off, under 18, both adults).
  - Consent wording is intact and reversible ("Tea first. Everything else, only if we both wish it."; "If either of us changes our mind on the way upstairs, we say so, and that is the end of it."; choice "Change your mind"; "If not, I'll sleep on my side of the fire and think no less of you."; separate choice "sleep on your own side"). None of my proposals touch these lines or the guard.
  - Both scenes fade at the peak ("…" / "The lantern by the bed gutters…"), per the current "sensual" rule.
  - ⚠ `test_events.gd:86` requires the 18+ off branch to contain "refills your cup instead" and not "sandalwood" (L91/L104) — untouched.
- **No incest, no bestiality** anywhere in the text. No non-consensual or coercive sexual content.
- **Non-sexual dark content**: sacrifices, devouring, grafting, captives (Xuesha start, Blood Altar, Puppet Village) are violence/slavery themes with no sexual content. Observations, not breaches:
  1. `raids.ink:35` "Lead the raid" (captives, "one of them is yours to keep") is available to any Xuesha Sect start **without** the dark toggle. DESIGN/15 §6 (user-approved) specifies this. It is a dark path but not behind the toggle — flagging in case you want the dark toggle to gate it too.
  2. `puppet_offer` (`yunmu_xuezhao.ink:91`): a jar "screams in a child's voice" — horror imagery, no minor character in romantic/sexual content, no breach. Kept.
  3. `pickpocket` (`wanbao_road.ink:15`): "a boy of about twenty" — an adult (20), not sexual; wording changed to "youth" (row 14) so the word "boy" never describes an adult.
  4. `raids.ink:122`: "a young outer disciple" captive (dark toggle only) — no sexual content, but the captive can be sacrificed or used with the Soul Lamp body-swap; propose dropping "young" (row 69).
  5. `bounties.ink:33`: Bone-Digger Hu "is short and cheerful" — short stature is not a minor indicator (per the rules) and there is nothing sexual; fine.
  6. `realms.ink:290`: "a younger adept" — relative age, no sexual content; fine.
  7. Minors appear only in non-sexual scenes: the children cheering in `qinghe.ink:51`. Fine.
  8. `road_cultivator` passes 29 to `adult_ok` for both genders while the male variant is "about thirty-one": still an adult, no weakening; cosmetic only.

---

## 6. Test coupling (apply task must know)

Only **one** proposed change breaks a test as written:

- Rows 53–54 ("Truth Eye" → "Truth-Seeing Eye"): `project/tests/test_realms.gd:110` and `:116` look for the substring "Truth Eye".

Everything else avoids test-asserted substrings. Strings tests assert that must NOT be reworded:

| Test | Strings to keep |
|---|---|
| test_events.gd:84, 96, 100, 86, 97, 101 | choice prefix "Ask whether"; "I would like that"; "refills your cup instead"; no "sandalwood" in the 18+ off branch |
| test_events.gd:67 | disabled choice text keeps the `(reason)` bracket (event_panel.gd:179) |
| test_m1b1.gd:138 | Chronicle milestone begins with "Broke through" (life.gd:674, 869) |
| test_life.gd:112, 122 | death cause begins with "old age" (life.gd:579); date begins "Liufang Year 2" (life.gd:103) |
| test_realms.gd | "Incense fire" (realms.ink:47); "will not open again for a year" (:93); "Comprehension 22" (:46); "Body 22" (:55, 58); begins "Sit before the door" (:59); "Truth Eye" (:51–52 — the one change); "remnant soul" (:203); "qi 1.3" (:211); "The bronze puppet" / "Three hundred years" (:188, 203, 204); "apes have moved back" (:215); "Foundation Establishment" (:243); begins "Turn back" (:253); "Enter Ancient Shrine Secret Realm", "sealed, opens in 360 days", "continue: 3 passed", "(reopened)" (secret_realm.gd:66–69); `pick.text == "Continue"` (event_panel.gd:204) |
| test_missions.gd | "+8 contribution"; "8 / 100 contribution"; "Qi Condensation 5"; "Dao Heart 20" (missions.ink:58); "2 of 3" (missions.gd:185); begins "Mission complete" (missions.gd:154); "ran out of time" (missions.gd:236); "already taken" (missions.gd:280) |
| test_bounties.gd | "last seen at" (bounties.gd:54); "The Red-Silk Thief"; "pays 300" (bounties.gd:91); "your own True Dragon Bone" (bounties.gd:111); "600 spirit stones on your head" (bounties.gd:164); "stamps the claim" (bounties.gd:154); "remembers" (bounties.gd:136); "doubled" (bounties.gd:157) |
| test_raids.gd:83, 112, 134, 142 | begins "Lead the raid" (raids.ink:35); begins "Buy a captive" (:120); begins "Ransom" (:101); begins "Break the cages" (:108) |
| test_demonic.gd:104, 119, 121, 161 | news contains "bounty" (demonic.gd:32); blocker contains "beast-blood bath" (forging.gd:12), "Spirit Wolf Pelt", "Foundation" |
| render_starts.gd:118, 127, 99 | map panel contains "your hut here: 1.0", "Route: 2 days" (scenes/world_map.gd); hub text contains "The black seed" and "your hut" |

Build step after any Ink edit: `node tools/inkc/ink_build.js` rebuilds `project/ink/events.ink.json` and `project/ink/events_index.json` (event titles such as "The Hermit's Game of Go" are read from the index by `event_panel.gd:132`). `project/tests/render_m1b1a.gd:25` feeds the old "at chess" log line only for a screenshot; harmless to leave, cosmetic to sync.

---

## 7. Cross-file flags for pass A / the lead

1. **HP vs Vitality conflict.** The starting glossary says "HP → Vitality", but "Vitality" is already the name of an attribute (`attributes.gd:10`, 生机), and "HP" is the health bar in ~20 player strings (`character_panel.gd:148, 163, 276, 280, 289, 366`, `residence.gd:324, 709, 791, 1155, 1157`, `attributes.gd:13, 20`, `talents.gd` txt lines, `gear.gd:78`, `life.gd:448, 1191`, `ai_panel.gd:8`). Recommend keeping "HP" (or saying "health") and resolving the glossary entry — must be one decision across both passes.
2. **"sect store" vs "Treasure Pavilion".** DESIGN/16 uses "sect store" (Servant disciple row; "spent at the sect store") and "Contribution Exchange"; the lead's starting glossary says sect shop → Treasure Pavilion. Current text: `missions.ink:70` "The sect store will serve you now", `life.gd:520` "Sect stores sell it", `residence.gd:220` "Sect store · %s", `scenes/world_map.gd:166` "your sect store". "Treasure Pavilion" appears nowhere in code.
3. **"dark market" vs "Black Market".** `world_map.gd:137`, `residence.gd:721, 953` ("Puppet Village dark market"). Standard English and xianxia is "black market" (黑市); "dark" ties to the dark-path toggle. Pick one.
4. **"spirit-gathering formation" (realms.ink:211) vs "spirit-gathering array" (residence.gd:990)** — unify to "formation".
5. **"ruins" leftover in talent text** — `talents.gd:453` ("scouts ruins (2c events)") under the naming rule (secret realm). Pass A's data.
6. **"Wolf Alpha"** enemy name (`combat_world.gd:59`) vs prose "lead wolf" (rows 6–8) — align or revert the prose.
7. **"Heaven-grade"** (`yunmu_xuezhao.ink:29`) is intentional generic praise, not the "Heavenly single root" tier (`talents.gd:10`) — do not "fix" it to a root name.
8. **Title case for market names** — `MARKETS` names feed both the hub buttons (`residence.gd:218`) and the map services line (`scenes/world_map.gd:165`).
9. **Titles fixed in DESIGN/15:** "Red Robes at the Village", "Slavers on the Road", "The Cages of Puppet Village", "The Caravan's Last Stretch" — kept so docs and code agree; "Slavers" is the only Western-sounding one (see questions).

---

## 8. Questions for the lead

1. **HP glossary entry** — keep "HP" (recommended) or rename to something other than the Vitality attribute?
2. **"sect store" or "Treasure Pavilion"** — DESIGN/16 says "sect store"; your starting glossary says "Treasure Pavilion". Which is fixed?
3. **"dark market" or "Black Market"** (row 79 and residence.gd:721, 953)?
4. **"rogue cultivator" or "wandering cultivator"** for 散修 (rows 33, 35)?
5. **"Golden Disciple"** — keep as Xuanji's title and add 金传弟子 to DESIGN/16? Or change to "core/true disciple" (真传弟子, already DESIGN/16's row for "Core disciple")?
6. **"Slavers on the Road"** — keep the DESIGN/15 title, or rename (e.g. "Captive Takers on the Road")?
7. **"exchange pointers"** (切磋, rows 40–41) — use it, or plain "spar"?
8. **Go instead of chess** (rows 43–45, 75) — confirm; it changes the event title in `events_index.json` (the `cg` id `ev_hermit_chess` stays).
9. **"This pass" scope** — should the test update for "Truth-Seeing Eye" (`test_realms.gd:110, 116`) ship with the apply task (recommended), or should "Truth Eye" be left?
10. **Lead raid without the dark toggle** — deliberate (DESIGN/15 §6) or should it also require the dark toggle?

---

## 9. Counts

**Totals:** 98 change rows (9 marked optional), 0 汉字 corrections (all existing Chinese correct; 24 additions proposed), 2 content-safety wording rows, 1 test-breaking change (rows 53–54 "Truth-Seeing Eye").

By type:

| Type | Rows | % of 98 |
|---|---|---|
| consistency | 48 | 49% |
| term | 23 | 23% |
| grammar | 8 | 8% |
| wording (modern/Western → xianxia) | 7 | 7% |
| clarity | 5 | 5% |
| address | 5 | 5% |
| content-safety | 2 | 2% |
| 汉字 | 0 | — |

By file:

| File | Rows |
|---|---|
| `project/ink/events/wanbao_road.ink` | 26 |
| `project/ink/events/yunmu_xuezhao.ink` | 11 |
| `project/scripts/core/world_map.gd` | 10 |
| `project/ink/events/baishou.ink` | 8 |
| `project/ink/events/realms.ink` | 8 |
| `project/ink/events/raids.ink` | 7 |
| `project/scripts/core/bounties.gd` | 6 |
| `project/ink/events/qinghe.ink` | 5 |
| `project/scripts/core/life.gd` | 3 |
| `project/scripts/core/forging.gd` | 3 |
| `project/ink/events/demonic.ink` | 2 |
| `project/ink/events/bounties.ink` | 2 |
| `project/scripts/core/world.gd` | 2 |
| `project/scripts/core/missions.gd` | 2 |
| `project/ink/events/missions.ink` | 1 |
| `project/scripts/ui/event_panel.gd` | 1 |
| `project/scenes/boot.gd` | 1 |
| `project/ink/events/main.ink` | 0 (no player text) |
| `project/scripts/core/director.gd` | 0 (no player text) |
| `project/scripts/core/secret_realm.gd` | 0 |
| `project/scripts/core/demonic.gd` | 0 |

Test-coupled rows (⚠, 4 rows): 23, 53, 93, 94. Only rows 53–54 need a test edit (`test_realms.gd:110, 116`); rows 23, 93, 94 keep the asserted substrings.

Out of scope but seen while reading (pass A): `talents.gd:453` "scouts ruins (2c events)"; `residence.gd:990` "spirit-gathering array"; `residence.gd:721, 953` "dark market"; `combat_world.gd:59` "Wolf Alpha"; HP strings listed in §7.
