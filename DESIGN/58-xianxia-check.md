# 58 · Does everything fit xianxia? (milestone X, stage 1)

**Status:** checked and agreed with you on 2026-12-23. The corrections belong to **stage 1**. Not started.
**This file wins** where an older plan says something else.

## 1. Realm names: the common ones (your decision)
| # | Realm | Chinese | Was |
|---|---|---|---|
| 1–4 | Qi Condensation · Foundation Establishment · Core Formation · Nascent Soul | 炼气 · 筑基 · 结丹 · 元婴 | same |
| 5 | **Spirit Transformation** | 化神 | same |
| 6 | **Void Refinement** | 炼虚 | Void Tribulation |
| 7 | **Body Integration** | 合体 | Yin-Yang Inversion |
| 8 | **Mahayana** | 大乘 | new |
| 9 | **Tribulation Transcendence** | 渡劫 | – |
| → | **Immortal Ascension** | 飞升 | stays the upper limit of the lower realm: the step at the end of realm 9 |

Novels differ in the order of 大乘 and 渡劫; we take this one because the last tribulation leads straight to the ascension.
Upper realm (proposal, common names, to be decided much later): True Immortal 真仙 · Golden Immortal 金仙 · Taiyi Golden Immortal 太乙金仙 · Daluo Golden Immortal 大罗金仙. They replace "Dao Origin".

## 2. Pictures: Chinese, not Japanese, not Nordic
Picture: `DESIGN/samples/58-xianxia/buildings_today.jpg`
| Part | Wrong | New |
|---|---|---|
| `obj_hall` | Japanese shrine with sacred rope and bells | hall on a stone terrace, plaque 匾额, red columns, upturned eaves, incense burner |
| `obj_palace` | Japanese gables and lanterns | Chinese multi-storey tower 楼阁 above clouds |
| `obj_lamp_stone` | Japanese stone lantern | palace lantern 宫灯 or stone lamp with Bagua |
| `obj_altar` | Nordic-looking runes | altar with Bagua and seal script |
| `obj_shrine`, `obj_doll` | mixed style; to be checked | |
| ape, boar | western glowing magic | Chinese cloud and beast patterns, natural fur, spirit light |
Every other part is checked once. **Words for the painter:** no torii, shimenawa, chidori or karahafu gables, tōrō, kimono, runes, western cloak, armour.

## 3. Clothes in character creation
| Cut | Man | Woman |
|---|---|---|
| Humble birth | short hemp clothes 短褐 | short hemp clothes 短褐 |
| Fighter | fitted robe with bound sleeves 劲装 | fitted robe with bound sleeves 劲装 |
| Cultivator | Daoist robe 道袍 | jacket and long skirt with wide sleeves 襦裙 |
| Wanderer | long outer robe, bamboo hat 斗笠 | long outer robe, veiled bamboo hat 帷帽 |

All plain and fully covered (the hero is 15 or 16). Replaces the table in `DESIGN/57` §2.

## 4. Fighting rises with the realm
| Realm | How a fighter moves |
|---|---|
| Qi Condensation | sword in hand, footwork, body |
| Foundation Establishment | on a flying sword 御剑, hand seals 手印, the sword also flies alone |
| Core Formation | floats, sword and robe move by Qi, few gestures |
| Nascent Soul and above | hardly moves; swords, images and the sky fight |

The strikes of `DESIGN/57` N2 are for Qi Condensation. New: hand seals and the flying sword for Foundation.

## 5. Words
| Not | But |
|---|---|
| swordsman | sword cultivator 剑修 |
| alchemists' guild | Alchemist Alliance 丹盟; smiths: Hall of a Hundred Crafts 百工阁 |
| aura that wins a fight | spiritual pressure 威压 |
| will | last words in a jade slip 玉简, and your inheritance 传承 |
| partners in a household | Dao companions 道侣 |
| council | council of elders 长老会 |
| traveller | wanderer, rogue cultivator 散修 |
"Merchants' Guild" 商会 of Qinghe stays: mortals have guilds.

## 6. What was missing
**Face 面子.** Everybody has face in the eyes of others. Giving face (a bow, a gift, yielding), losing it (mocked, beaten before others, refused), taking it (making somebody kneel). Loss of face starts feuds; giving face opens doors. Uses `bonds.gd` and `deeds.gd`. Stage 1: the rule, and four actions. Stage 2: elders, families, contests.
**Fated encounters 机缘.** Rare and never announced, one to three in a life, carried by hidden Fortune (`DESIGN/46` §3): an old man with a worn book, a cave behind a waterfall, a dying beast. Stage 1: the first five.
**Flying on a sword.** Seen on the map and in fights from Foundation, not only a number.

## 7. Checked, fits
Methods with a price, bottlenecks, heart demon, masters, stealing arts, stones as Qi, body seizure, demonic paths, 13 archetypes, 20 beasts, Dao companions, sects, the severed road to the upper realm. **Confirmed by the glossaries read:** cultivation method, bottleneck, insight, Qi deviation, heart demon, tribulation, stones for cultivation, soul leaving the body at Nascent Soul, cave abode, sword intent, rogue cultivator, face, kowtow. The rest comes from knowledge of the genre.

## 8. Tasks (stage 1)
| # | Task | Size |
|---|---|---|
| X1 | Check every art part once; list of wrong ones | S |
| X2 | New parts: hall, tower, lamp, altar, Bagua, plaques, incense burner; exchange in all scenes | M |
| X3 | Boar and ape in Chinese style (with N7) | S |
| X4 | Clothes as in §3 (with N8) | with N8 |
| X5 | Flying sword and hand seals at Foundation; sword flight on the map | M |
| X6 | Words of §5 in the whole game, checked by a test | S |
| X7 | Face: rule and four actions | M |
| X8 | First five fated encounters | M |

**Read:** Wikipedia (Hanfu, List of hanfu) · culturechina.com (garment types) · Immortal Mountain and Wuxiaworld glossaries · Wuxiaworld, cultivation levels of A Pawn's Passage.
