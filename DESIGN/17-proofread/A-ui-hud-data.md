# Pass A — xianxia glossary + proofread of UI, HUD and game data

Read-only proofread of player-facing text in GDScript and data, at main `0371b0e` (stage 1 finished, stage 2: secret realms, Mission Hall, Bounty Hall, Xuesha raids).
Scope: `scenes/*.gd`, `scripts/ui/*.gd`, `scripts/core/*.gd` player-visible data and messages, `scripts/combat/*.gd` visible strings.
Not in this pass: Ink story text (pass B), code identifiers, comments, tests, design docs.
Base glossary: `DESIGN/16-xianxia-glossary.md` (kept; nothing already fixed there is reversed). Everything below is an **addition or refinement** to it, unless marked "change".

---

## 1. Proposed glossary additions / changes to DESIGN/16

### 1.1 Realms, layers and ranks

| Term (use) | Instead of | 汉字 | Notes | Reason |
|---|---|---|---|---|
| **Qi Condensation, 6th Layer** | Qi Condensation 6 | 炼气六层 | `Cultivation.realm_label(1, n)` → `"Qi Condensation, %s Layer"` with ordinal (1st, 2nd, 3rd, 4th …). Short chip in the HUD seal only: `QC, 6th Layer`. | 层 = layer; "Nth Layer" is how English donghua/novel translations render Qi Condensation layers (ISSTH, Renegade Immortal, Martial Peak). |
| **Foundation Establishment, Early Stage** (also Middle / Late / Peak Stage) | Foundation Establishment Early | 筑基初期 / 中期 / 后期 / 巅峰 | `realm_label(realm>=2, layer)` → `"%s, %s Stage"`. One comma format for every major realm. | 初期/中期/后期/巅峰 = early/middle/late/peak stage in every common translation; the comma keeps realm and grade apart. |
| Realm names (keep) | — | Qi Condensation 炼气 · Foundation Establishment 筑基 · Core Formation 结丹 · Nascent Soul 元婴 · Mortal 凡人 | Add the 汉字 beside the realm names in docs/data. | Standard xianxia ladder. |
| **Foundation Establishment** (full name) | "Foundation" used as the realm name | 筑基 | "Foundation" alone stays only for the *grade* ("a Standard Foundation") and in tight HUD chips such as the locked-slot label `(Foundation)`. In prose, dialog and titles always write Foundation Establishment. | One name per concept; today both the realm and the grade are called "Foundation". |
| **QC / FE / CF / NS** (keep) | — | — | HUD chips, seals and tables only; never in sentences. | Tight 14 px chips need the short form. |
| **Servant disciple / Outer disciple / Inner disciple** (DESIGN/16, apply) | "Qingxu servant", "Xuesha disciple" | 杂役弟子 / 外门弟子 / 内门弟子 | Start names become: `Qingxu servant disciple`, `Xuanji outer disciple`, `Xuesha inner disciple`, `Wanderer`. "servant" alone is fine in a sentence ("no longer a servant"). | DESIGN/16 already fixes the rank names; the four start names lag behind. |
| **Difficulty names** Mortal / Cultivator / Heaven-Defier | "Heaven" (raw id capitalised) | — | Use the display names everywhere; never `difficulty.capitalize()`. | `residence.gd:637` currently prints "On Heaven difficulty". |

### 1.2 Body, stats and cultivation terms

| Term (use) | Instead of | 汉字 | Notes | Reason |
|---|---|---|---|---|
| **Qi-Blood** | HP (and the lead's candidate "Vitality") | 气血 | The health bar and every "HP" in visible text: `Qi-Blood 420 / 420`, `Max Qi-Blood`, `Qi-Blood +8%`, `Qi-Blood regeneration`. Code ids stay `hp`. | **Changed from the lead's candidate.** "Vitality" is already the 生机 attribute (`attributes.gd:8`, Longevity Fruit "Vitality +3"), so HP → Vitality would give two different stats one name. 气血 (the body's qi and blood) is the standard xianxia health pool. If "Vitality" is still preferred for HP, then rename the attribute Vitality (生机) to "Life Force" in the same pass. |
| **Qi-Blood Pill** (short "Qi-Blood") | Vitality Pill / "Vitality" quick item | 气血丹 | `Arts.ITEMS` `pill_vitality`. | Keeps the pill named after what it restores; removes the clash with the Vitality attribute. |
| **Restore Qi-Blood** | Restore Vitality | 补血术 | `Arts.TECH.heal` (key Q/E technique). | Same reason as above. |
| **Vitality** (attribute, keep) | — | 生机 | Unchanged; it is now the only thing called Vitality. | |
| **Qi** (capital Q in all player text) | "qi" lower-case | 气 / 灵气 | Qi bar, Qi density, Qi cost, Qi regeneration, Qi 1.0, "thread of Qi". Lower-case only in code ids. | 灵气 is the standard term; the text currently mixes both cases. |
| **Cultivation base** | "base" alone; "Cultivation" as a bar label | 修为 | Bar: `Cultivation base 45 / 100`; gains: `+12 cultivation base`; rate: `2.35 cultivation base/day`. | 修为 = cultivation base in translations; "base" alone is code jargon. |
| **Battle insight** (keep) | — | 感悟 | Already in use ("Insight here: ×1.2 of normal"). | Good as is. |
| **Spiritual root** | "Root" alone | 灵根 | Always "Spiritual root: …" in labels (residence, inspect panel, spoils); "root" alone only inside sentences. | Character screen already says "Spiritual root"; hub says "Root:". |
| **Dao Heart** (capitalised as the attribute) | "Dao heart" when naming the attribute | 道心 | DESIGN/16 fixes Dao heart 道心; capitalise it wherever the attribute is named. | One spelling for the attribute. |
| **Spoils** | "Loot" | 战利品 | Use "spoils" ("Spoils of battle", "Spoils +15%", "Spoils, fortunate events"). | Game already uses Spoils; "loot" is modern game slang. |
| **Formation** | "array" | 阵法 | e.g. "spirit-gathering formation". | 阵/阵法 is translated "formation" in xianxia. |
| **Spirit beast**, **Beast king** (keep) | — | 灵兽 / 兽王 | Already in use. | |
| **Karma** 因果, **Impurity** 杂质, **Heaven's attention**, **Heart demon** 心魔 (keep) | — | — | Existing terms; no change. | |
| Nine attributes (keep) | — | Comprehension 悟性 · Body 体魄 · Divine Sense 神识 · Dao Heart 道心 · Fortune 气运 · Charm 魅力 · Soul 魂力 · Qi Control 控气 · Vitality 生机 | Checked — all correct and fitting. | |

### 1.3 Places, shops and items

| Term (use) | Instead of | 汉字 | Notes | Reason |
|---|---|---|---|---|
| **Treasure Pavilion** | sect store | 藏宝阁 | The sect's stone-priced shop (`has_sect_store`, `sect_store_here`, `_open_store("sect")`). Exit: "Treasure Pavilion · Qingxu Sect". The **Contribution Exchange** 贡献兑换 (DESIGN/16) stays the contribution-point counter. | Lead's candidate accepted; 藏宝阁 is the usual xianxia name for a sect's goods hall, and it separates cleanly from the Contribution Exchange. |
| **Market** titles title-cased | "Qinghe City market", "Cloudmist market" | 坊市 | `Qinghe City Market`, `Cloudmist Market`, `Puppet Village Dark Market`, `Wanbao Grand Market`, `Hunters' Camp Market`, `Travelling Peddler`. | Proper names; mixed case today. |
| **Hunters' Camp Market** | "Hunters' Camp trade fire" | 坊市 | — | "trade fire" is not English. |
| **Pouch** | Quick items | 储物袋 | Combat quick items 1–5 and the heading `Pouch 1–5`; "Carried into battle (pouch, keys 1–5)"; "pouch item". | Lead's candidate accepted; 储物袋 is the standard storage pouch, "Pouch" is short and clear in the HUD. |
| **Storage Ring** | "Your bag" | 储物戒 | The Equipment tab's bag of spare gear (drop target, hint text). | Lead's candidate (storage ring / storage pouch); ring avoids two different things called pouch. If "Storage Pouch" is preferred, keep quick items as "Quick Pouch" instead. |
| **Quiet Room** (keep) | — | 静室 | Wanbao's rented rooms. | Already consistent. |
| **Cave abode** 洞府 with "your cave" allowed in short UI (DESIGN/16, keep) | — | — | "cave abode" stays in full names and prose ("Fallen Immortal's Cave Abode", "Sect cave"). | Confirmed: no change needed to the existing cave strings. |
| **Secret realm** 秘境 (DESIGN/16, apply to leftovers) | "ruins" | 秘境 | Two leftover talent-function strings still say "ruins". | DESIGN/16 rule. |
| **Spirit-root Testing Stone** | "Root-testing stone", "the testing stone" | 测灵石 | Name of the creation stone (widget label + Fate mode button). | 测灵石 is the stock item; one name in both places. |
| **Qilin** | Kirin | 麒麟 | `Qilin Bone` (talent, cn 麒麟骨), `Qilin's Blessing` (skill), `Qilin's luck` (news/log). Gear already has `Qilin Ring`. | 麒麟 read in Mandarin is Qilin (Kirin is the Japanese reading); one romanisation for one creature. |
| **Treasure Pavilion** (above), **Travelling Peddler** (title case) | — | — | — | |
| **Grade** words (keep) | — | Mortal 凡品 · Spirit 灵品 · Earth 地品 · Heaven 天品 · Jiuchong 九重 | "Jiuchong" stays to match the fixed `Jiuchong Heaven Sect 九重天宗`. Write `<Grade>-grade` as an adjective (`Mortal-grade weapon`, `spirit-grade manual`). | Consistency with the fixed sect name. |
| **Equipment** | "gear" in text | 装备 | Use Equipment in sentences too (the UI tab is already "Equipment"). | One word per concept. |
| **Talent tiers** Minor / Rare / Legendary / Cursed / Mastered / Forged (keep, always capitalised) | lower-case in dropdowns | — | Rarity labels; clear and standard in donghua/manhua. | |
| **Talent stages** Dormant / Awakened / Great Perfection / Ultimate (keep) | — | 沉睡 / 觉醒 / 大圆满 / 极致 | "Great Perfection" = 大圆满 (a real cultivation term). | |
| **Root tiers** Heavenly single root / Earth-grade dual root / Human-grade triple root / Pseudo root of four / five elements (keep) | — | 天灵根 / 地灵根 / 玄灵根 / 伪灵根 | Already reads as xianxia. | |

### 1.4 Arts, systems and labels

| Term (use) | Instead of | 汉字 | Notes | Reason |
|---|---|---|---|---|
| **Technique Set** | Loadout | 功法组合 | "Technique Set 1 of 3", tabs "Set 1/2/3", pause "Technique Set & Auto toggles (L)", help "Tab swap technique set"; float text on Tab: `Set 2`. | Lead's candidate accepted; 功法 = technique, set = 组合. |
| **Technique** (keep) | — | 功法 / 术法 | RMB/Q/E techniques; "Technique priority". | |
| **Divine Art** (keep) | — | 神通 | R, charge-based. | |
| **Mystical Ability** (keep) | — | 秘术 | F, unlocks at Foundation Establishment. | |
| **Movement art** (keep), **Ward** (keep) | — | 身法 / 守 | Space / Shift. | |
| **Awakened ability** | "Awakened skill", "skill" | 觉醒神通 | Talent abilities on V/B/N and artifact actives: "Awakened ability: Vajra Shell …"; `Gear.describe` → "ability: Purple-Gold Bell (cooldown 14s)". | "skill" is the generic gamey word; "ability" matches Mystical Ability. |
| **Auto-battle** (keep) | — | (自动战斗) | Kept as the UI control name (HUD badge, button, T, AI panel, help). It is the clearest label for a control and breaks no mood. | Lead's open question answered: keep. |
| **Artifact** 法宝, **Flying treasure** 飞行法宝, **Spirit stones** 灵石 (keep/confirm) | — | 法宝 / 飞行法宝 / 灵石 | DESIGN/16 has spirit stones; add artifact and flying treasure as fixed terms. | 法宝 = artifact / magic treasure. |
| **Delusion-Breaking Eye** (or keep English "Truth-Seeing Eye" and change cn to 真视之眼) | "Truth-Seeing Eye" against cn 破妄之眼 | 破妄之眼 | Recommended: keep the stronger 破妄之眼 and the 破 glyph, rename the English to "Delusion-Breaking Eye". Alternative: keep English, cn → 真视之眼. | English and 汉字 should say the same thing; 破妄 = break delusions. |
| **Ancient Emperor Physique** → cn 古帝体 | cn 帝体 | 古帝体 | Alternative: English → "Emperor Physique" and keep 帝体. Recommended: adjust the cn so the English name (used in the talent list and functions) stands. | 帝体 alone is just "Emperor Physique"; 古帝体 = Ancient Emperor body. |
| **Realm layer / stage short forms** | — | — | `QC 6` is banned outside chips; band labels: `Qi Condensation, Layers 4–9`; `Qi Condensation, Layer 14 – Foundation Establishment`. | One format. |
| **Region band / stance fields** (`world_map.gd:8-12`, not currently drawn) | "Foundation", "Qi Condensation 1–8" | — | Bring in line with the new format if/when shown. | Data consistency only. |
| **Difficulty** names (keep) and **Mortal/Cultivator/Heaven-Defier** | — | — | — | |

---

## 2. Change table

Type key: **term** (xianxia word), **consistency** (one name / spelling / format), **grammar** (English), **汉字** (Chinese characters).
Global rules (G) apply to every visible string; the tables below list the concrete rows and add lines for things the rules do not cover. Rows marked *(unused)* sit in handlers with no caller.

### 2.1 Global replace rules

- **G1 `HP` → `Qi-Blood`** in every visible string (ids stay `hp`). Sites: `attributes.gd:13,20`; `talents.gd:261,267,276,297,319,322,325,340,355,444,460,461,465`; `gear.gd:78`; `life.gd:448,1191`; `character_panel.gd:148,163,276,280,289,366`; `residence.gd:324,709,791,1155,1157` (plus unused `_open_stats`/`_open_forging` twins); `ai_panel.gd:8`. Shield/Shield text, damage floats and bars have no "HP" word, they stay as they are.
- **G2 "Vitality Pill" / quick "Vitality" → "Qi-Blood Pill" / "Qi-Blood"**: `arts.gd:102` (and its `short`). Keep id `pill_vitality`.
- **G3 lower-case `qi` → `Qi`** wherever it is the energy in text. Sites: `residence.gd:214,216,408,466,505,538,990`; `character_panel.gd:202,211,230,287,366`; `world_map.gd` (scene) `155,162`; `combat_hud.gd:156`; `missions.gd:274,306`; `combat_world.gd:1917`; `life.gd:330,451,825`; `affixes.gd:19`; `gear.gd:80,81`; `attributes.gd:19`; `event_panel.gd:289`. (Not the `qi` inside code ids and not "qi density" keys.)
- **G4 `Sect store` / `sect store` → `Treasure Pavilion` / `Treasure Pavilion` (or "the Pavilion")**: `cultivation.gd:23,25,28`; `residence.gd:229,651,912,984`; `world_map.gd` (core) `166`; `life.gd:520`; `event_panel.gd` none; Ink `events/missions.ink:70` (pass B); DESIGN/16 lines 21 and 26 note text. `residence.gd:984` "Your sect store sells most of this cheaper" → "The Treasure Pavilion sells most of this cheaper".
- **G5 `Loadout` → `Technique Set`** (short `Set` in float text): `loadout_panel.gd:45,48`; `pause_menu.gd:25`; `boot.gd:142`; `actor.gd:408`; `character_panel.gd:511`; `residence.gd:1172` (unused).
- **G6 `Kirin` → `Qilin`**: `talents.gd:335,337,413,463`; `life.gd:406,407`.
- **G7 `Loot` → `Spoils`**: `attributes.gd:16`; `talents.gd:337,463`.
- **G8 "Awakened skill(s)" / `skill:` → "Awakened ability/abilities" / `ability:`**: `character_panel.gd:261,294`; `gear.gd:91`; `loadout_panel.gd` untouched ("Techniques").
- **G9 realm label format** comes from `Cultivation.realm_label` (2.13); every hand-written realm string is in 2.12 / 2.14.
- **G10 bare `base` → `cultivation base`** in readable text: `residence.gd:327,408,466,505,538,554,559,765`; `character_panel.gd:145,202`; `life.gd:730,825` + the `+%d base` messages in `life.gd` (1075, 1160, 1236, 1241 …; pass B mirrors its Ink wording).
- **G11 `at QC %d` → `at Qi Condensation, %dth Layer`** style: `residence.gd:621,636,641`; `character_panel.gd:153`; `combat_world.gd:155,287`.
- **G12 `ruins` → `secret realms`**: `talents.gd:451,453`.
- **G13 `gear` → `equipment`** in sentences: `character_panel.gd:356,556`.
- **G14 grade hyphenation**: `gear.gd:394` (character_panel), `character_panel.gd:498`, `missions.gd:273` → `Mortal-grade weapon`, `spirit-grade`.
- **G15 typographic minus**: use `−` (U+2212) for numbers in text; a few strings still use ASCII `-`: `affixes.gd:20`, `character_panel.gd:148,285,287,366`, `talents.gd:293,305,444,460,461,464` (the files mix both).

### 2.2 Title / boot (`scenes/boot.gd`)

| file:line | current | proposed | type | reason |
|---|---|---|---|---|
| boot.gd:12 | `Life-and-Death Duel: Rogue Core Formation Elder` | `Life-and-Death Duel: Rogue Elder (Core Formation)` | grammar | Word order; matches the enemy name "Rogue Elder". |
| boot.gd:71 | `Your saved life was made before free creation (M1b.2c). Start a new life to play it; the old save is kept, not deleted.` | `Your saved life was made before free creation. Start a new life to play it; the old save is kept, not deleted.` | term | Build code in player text. |
| boot.gd:99 | `None (pure qi, form only)` | `None (pure Qi, form only)` | consistency | G3. |
| boot.gd:103 | `Foundation Establishment 1` / `Qi Condensation 12 (Mystical Ability locked)` | `Foundation Establishment, Early Stage` / `Qi Condensation, 12th Layer (Mystical Ability locked)` | consistency | G9. |
| boot.gd:142 | `Space movement · Shift ward` | `Space movement art · Shift ward` | consistency | Same name as the loadout panel ("Movement art"). |
| boot.gd:142 | `1-5 quick items · Tab swap loadout · T auto-battle · X (hold) run` | `1–5 pouch items · Tab swap technique set · T auto-battle · X (hold) flee` | term | Pouch, Technique Set; "run" clashes with WASD running, the mechanic is fleeing (HUD says "X Flee"). Also en dash 1–5. |
| boot.gd:142 | `L loadout · Esc pause menu` | `L technique set · Esc pause menu` | term | G5. |
| boot.gd:47 | `%s · greybox build` | keep | — | Dev build tag; fine to keep until release naming. |

### 2.3 Character creation (`scenes/create.gd`)

| file:line | current | proposed | type | reason |
|---|---|---|---|---|
| create.gd:247 | `Every life begins at fifteen or sixteen: a mortal youth on the first rung of Qi Condensation. Your looks come with the M2 art round.` | `Every life begins at fifteen or sixteen: a mortal youth on the first rung of Qi Condensation. (Portrait art comes in a later art pass.)` | grammar | "M2 art round" is dev jargon. |
| create.gd:326 | `Fate: the testing stone decides` | `Fate: the Spirit-root Testing Stone decides` | term | Name the stone once (测灵石) and reuse it. |
| create.gd:418 | `0 · no %s` (→ "no physique", "no bone", "no eyes") | `0 · none` | grammar | "no eyes" reads as blindness; "none" is clear under each tablet. |
| create.gd:421 | `"%s · %s (%s)" % [cost, d.name, d.tier]` (tier lower-case) | `d.tier.capitalize()` | consistency | Tablet shows "Minor"; dropdown shows "minor". |
| create.gd:751 | `[b]%s[/b] · %s` with raw `gender` ("male"/"female") | `Male` / `Female` | consistency | Other capitalised labels; also `residence.gd:292` and `character_panel.gd:138`. |
| create.gd:756 | `"%s (%s)" % [name, tier]` (tier lower-case) | `tier.capitalize()` | consistency | Sidebar vs tablet. |
| create.gd:844 | `Root-testing stone` | `Spirit-root Testing Stone` | term | 测灵石. |
| create.gd:935 | `an ordinary %s` → `frame` for bone | `ordinary bones` (and `a pair of eyes`) | grammar | "an ordinary frame" is not natural English for a bone slot. |
| create.gd:477 | ` (old rules)` suffix on a save slot | keep | — | Clear enough; optional: "old rules — cannot continue". |

### 2.4 Cave hub (`scenes/residence.gd`)

| file:line | current | proposed | type | reason |
|---|---|---|---|---|
| residence.gd:214 | `Seclude in the open (qi %.1f, risky)` | `Seclude in the open (Qi %.1f, risky)` | consistency | G3. |
| residence.gd:216 | `Seclude in your %s (qi %.1f)` | `Seclude in your %s (Qi %.1f)` | consistency | G3. |
| residence.gd:229 | `Sect store · %s` | `Treasure Pavilion · %s` | term | G4. |
| residence.gd:292 | `Qingxu servant · male` (raw gender) | `… · Male` | consistency | |
| residence.gd:302 | `Cultivation %d / %d` | `Cultivation base %d / %d` | term | 修为. |
| residence.gd:305 | `Root: ` + root name | `Spiritual root: ` + root name | consistency | Character panel says "Spiritual root". |
| residence.gd:324 | `HP %d · Attack ×%.2f` | `Qi-Blood %d · Attack ×%.2f` | term | G1. |
| residence.gd:327 | `Passive cultivation: +%d base.` | `Passive cultivation: +%d cultivation base.` | term | G10. |
| residence.gd:329 | `Peak of Qi Condensation: Foundation needs a\nFoundation Pill and the Heavenly Tribulation.` | `Peak of Qi Condensation: Foundation Establishment needs a\nFoundation Pill and the Heavenly Tribulation.` | consistency | Realm full name. |
| residence.gd:408 | `Here: qi %.1f, %.2f base/day%s.` | `Here: Qi %.1f, %.2f cultivation base/day%s.` | term | G3, G10. |
| residence.gd:466 | `≈ +%d base` | `≈ +%d cultivation base` | term | G10. |
| residence.gd:505 | `%d / %d base` | `%d / %d cultivation base` | term | G10 (line is a status bar; still fits, wraps if needed). |
| residence.gd:517 | `… Foundation needs a Foundation Pill and the Heavenly Tribulation.` | `… Foundation Establishment needs a Foundation Pill and the Heavenly Tribulation.` | consistency | Realm full name. |
| residence.gd:538 | `Keep sealing (extra base is stored, up to 150%)` | `Keep sealing (extra cultivation base is stored, up to 150%)` | term | G10. |
| residence.gd:554 | `Left seclusion after %s: +%d base.` | `+%d cultivation base.` | term | G10 (log line). |
| residence.gd:559 | `%s secluded · +%d base · aged %.1f → %.1f` | `+%d cultivation base` | term | G10. |
| residence.gd:578 | `"ape": "stone-arm apes"` | `"ape": "stone-arm spirit apes"` | consistency | Enemy name "Stone-arm Spirit Ape". |
| residence.gd:582 | `Qi Condensation %d–%s` (and "Foundation" as the upper label) | `Qi Condensation, Layers %d–%d` / `Qi Condensation, Layer %d – Foundation Establishment` | consistency | New realm format; also `world_map.gd` (scene) 208-210. Watch title width at large text sizes. |
| residence.gd:621 | `From Qi Condensation 10 … at QC 10–11 to Superior at 12–13 and Perfect at 14–15` | `From Qi Condensation, 10th Layer … at Layers 10–11 … at 12–13 … at 14–15` | consistency | G9. |
| residence.gd:636 | `Your qi is ready for Foundation (QC %d).` | `Your Qi is ready for Foundation Establishment (Qi Condensation, %dth Layer).` | consistency | G3, G9, full realm name. |
| residence.gd:637 | `On %s difficulty` with `c.difficulty.capitalize()` (gives "Heaven") | map to `Mortal` / `Cultivator` / `Heaven-Defier` | consistency | Prints "On Heaven difficulty". |
| residence.gd:641 | `at QC %d the best possible is %s` | `at Qi Condensation, %dth Layer the best possible is %s` | consistency | G9. |
| residence.gd:644 | `Your heart demon will be ×%.2f as strong (Dao heart %.2f%s).` | `(Dao Heart %.2f%s)` | consistency | Attribute name. |
| residence.gd:651 | `Your sect store sells it for %d stones.` / `Town markets sell it (Qinghe City %d, Wanbao %d stones).` | `Your Treasure Pavilion sells it for %d stones.` / `Town markets sell it (Qinghe City %d, Wanbao Grand Market %d stones).` | term | G4; market name. |
| residence.gd:659 | `… can only be done in your own cave.` | keep | — | Short "cave" allowed by DESIGN/16. |
| residence.gd:664 | `your Dao heart will weaken (−0.05)` | `your Dao Heart will weaken (−8)` | grammar | **Wrong number**: `life.gd` shatter does `add_attr("dao_heart", -8.0)` (the old ±0.05 scale). Also capitalise Dao Heart. |
| residence.gd:695 | `Carried into battle (quick slots 1–5)` *(unused handler `_open_items`)* | `Carried into battle (pouch, keys 1–5)` | term | Pouch; same text in `character_panel.gd:538`. |
| residence.gd:709 | `Curse: poison erosion %d%% of max HP%s.` | `… of max Qi-Blood%s.` | term | G1. |
| residence.gd:749 | `"Root" if part == "root" else Talents.KIND_NAME[part]` | `"Spiritual root"` | consistency | |
| residence.gd:765 | `Devour their cultivation (+%d base; …)` | `(+%d cultivation base; …)` | term | G10. |
| residence.gd:791 | `, HP +%d%%` | `, Qi-Blood +%d%%` | term | G1. |
| residence.gd:825 | `your realm's cap (%d)` etc. | keep | — | fine. |
| residence.gd:837 | `A servant with %d contribution at Qi Condensation %d may sit the outer-disciple examination.` | `… at Qi Condensation, %dth Layer …` | consistency | `MissionHall.PROMOTE_LAYER` = 5. |
| residence.gd:871 | `Contribution Exchange (贡献兑换)` | keep | — | Matches DESIGN/15 §6. |
| residence.gd:881 | `Wanbao Bounty Hall 悬赏堂 · %d spirit stones` | keep | — | Matches DESIGN/16 悬赏堂. |
| residence.gd:912 | `Sect store · %s (disciple prices)` | `Treasure Pavilion · %s (disciple prices)` | term | G4. |
| residence.gd:939 | `Buy %s — %d stones (battle quick item)` | `(pouch item)` | term | Pouch. |
| residence.gd:984 | `Your sect store sells most of this cheaper, plus the sect-only Layer-Crossing Pill.` | `The Treasure Pavilion sells most of this cheaper, plus the sect-only Layer-Crossing Pill.` | term | G4. |
| residence.gd:990 | `a small spirit-gathering array: qi %.1f` | `a small spirit-gathering formation: Qi %.1f` | term | Formation 阵法; G3. |
| residence.gd:1172 | `(The full arts collection and loadouts come in later blocks.)` *(unused `_open_art`)* | `… technique sets …` | term | G5. |
| residence.gd:1178 | `Element of your basic attack (from your root):` | keep ("root" in a sentence) | — | fine. |
| residence.gd:1155,1157,1164,1166,1167 | unused `_open_stats` strings: `−10% power and HP`, `HP %d — how much…`, raw fx keys, `(Qi Condensation 1 → 15 → Foundation)` | apply G1, G9, fx map (see 2.5) or delete the handler | term | Unreachable twin of the Combat tab. |

### 2.5 Character screen (`scripts/ui/character_panel.gd`, unchanged in the pull)

| file:line | current | proposed | type | reason |
|---|---|---|---|---|
| character_panel.gd:138 | `"%s · %s" % [st.name, "male"/"female"]` | `Male` / `Female` | consistency | |
| character_panel.gd:145 | `cultivation %d / %d%s` | `cultivation base %d / %d%s` | term | G10. |
| character_panel.gd:148 | `power and HP ×%.2f · cultivation ×%.2f` | `power and Qi-Blood ×%.2f · cultivation speed ×%.2f` | term | G1; "cultivation ×" means speed. |
| character_panel.gd:153 | `best possible at QC %d: %s` | `at Qi Condensation, %dth Layer` | consistency | G9. |
| character_panel.gd:163 | grid cell `["HP", …]` | `["Qi-Blood", …]` | term | G1. |
| character_panel.gd:172 | `Root: %s` | `Spiritual root: %s` | consistency | |
| character_panel.gd:202 | `Seclusion here: qi %.1f · place ×%.2f · %.2f base/day` | `Seclusion here: Qi %.1f · place ×%.2f · %.2f cultivation base/day` | term | G3, G10. |
| character_panel.gd:211 | `"%s (qi %.1f%s)"` caves | `Qi %.1f` | consistency | G3. |
| character_panel.gd:230 | `techniques cost +%d%% qi` | `… +%d%% Qi` | consistency | G3. |
| character_panel.gd:261 | `Awakened skill: %s (%s) — %s` | `Awakened ability: …` | term | G8. |
| character_panel.gd:276 | `HP %d · Power ×%.2f · Realm tier %.2f` | `Qi-Blood %d · …` | term | G1. |
| character_panel.gd:280 | `robe +%d%% HP` | `robe +%d%% Qi-Blood` | term | G1. |
| character_panel.gd:287-289 | `Technique qi cost ×%.2f · … · HP regeneration %.1f%%/s` | `Technique Qi cost ×%.2f · … · Qi-Blood regeneration …` | term | G3, G1. |
| character_panel.gd:294 | `Awakened skills on V / B / N: ` | `Awakened abilities on V / B / N: ` | term | G8. |
| character_panel.gd:298-301 | `Element %s on hit: %s.` prints raw ids: `armor_break, heal_on_hit, stun_build, poison_stack, ground_burn, pierce_def, vs_impure, time_slow, burn, slow, crit, poison, chain, chill, lifesteal, confuse, blind, cleanse, pull, chaos, crit` | map to readable words: `armour break, heal on hit, stun buildup, poison stacks, burning ground, defence-piercing, +30% vs impure, slows time, burn, slow, critical hits, poison, chain lightning, chill, lifesteal, confusion, blind, cleanse, pull, chaos, critical hits` (one dict beside the key list) | grammar | Today it prints code keys like "armor_break, pierce_def". British spelling to match "Defence". Same list in residence `_open_stats` (unused). |
| character_panel.gd:331 | `Your bag` | `Your Storage Ring` | term | Lead's candidate; avoids "pouch" clash. |
| character_panel.gd:332 | `… a slot onto the bag to take it off. Right-click …` | `… a slot onto the storage ring to take it off. …` | term | Same. |
| character_panel.gd:356 | `Empty. Town markets sell gear; cultivators and beast kings drop it.` | `… sell equipment; …` | consistency | G13. |
| character_panel.gd:366 | `Worn: power +%d%%, HP +%d%%, … qi +%d%%, crit +%d%%, move +%d%%…` | `… Qi-Blood +%d%%, … Qi +%d%%, …` | term | G1, G3. |
| character_panel.gd:394 | `"%s · %s grade %s\n%s"` | `"%s · %s-grade %s\n%s"` | grammar | "Mortal-grade weapon". |
| character_panel.gd:498 | `"%s — %s form, %s grade%s"` | `"%s-grade"` | grammar | G14. |
| character_panel.gd:511 | `The full arts collection, mastery and loadouts arrive in a later block.` | `… technique sets arrive in a later block.` | term | G5. |
| character_panel.gd:538 | `Carried into battle (quick slots 1–5)` | `Carried into battle (pouch, keys 1–5)` | term | Pouch. |
| character_panel.gd:556 | `… with their realm, mood and gear.` | `… and equipment.` | consistency | G13. |
| character_panel.gd:8 | TABS `Arts`, `Items` | keep | — | fine. |
| character_panel.gd:262-265 | `The curse: …` / `Great Perfection / Ultimate: …` | keep | — | already consistent. |

### 2.6 World map (`scenes/world_map.gd`, `scripts/core/world_map.gd`)

| file:line | current | proposed | type | reason |
|---|---|---|---|---|
| world_map.gd(scene):148 | `%s (%s) · %s` with `String(L.kind).capitalize()` → "Ground", "Spot", "Realm" | kind display names: `Hunting Ground`, `Spirit Spot`, `Secret Realm`, `Sect`, `Town`, `City`, `Village`, `Camp` | grammar | "Qinghe Kingdom (清河国) · Realm" reads wrong; "Ground" is not a place kind in English. |
| world_map.gd(scene):155 | `(the spring runs with qi!)` | `(the spring runs with Qi!)` | consistency | G3. |
| world_map.gd(scene):162 | `Your Spirit-Seeing Eye sees hidden qi here (until %s).` | `… hidden Qi here …` | consistency | G3. |
| world_map.gd(scene):166 | `(your sect store)` | `(your Treasure Pavilion)` | term | G4. |
| world_map.gd(scene):170 | `pleasure house` | `House of Drifting Lanterns (18+)` | consistency | The one such service in Wanbao already has a proper name; keeps the 18+ marker. |
| world_map.gd(scene):177 | `"your level"` | `"your realm"` | term | Level → realm. |
| world_map.gd(scene):208-210 | `_band_text`: `Qi Condensation %d–%s` / `Foundation` | as residence.gd:582 | consistency | Same helper duplicated — move to one place. |
| world_map.gd(scene):454 | legend items lack the new glyph `秘` (secret realm) | add `["秘", "secret realm"]` | consistency | New kind `realm` uses 秘 (KIND_GLYPH:6) but the legend never lists it. Legend box 300×138 is full: grow it (e.g. `Rect2(528, size.y - 192, 300, 162)` and shift the ring rows +24). |
| world_map.gd(scene):460 | rings legend `"your level"` | `"your realm"` | term | Same as 177. |
| world_map.gd(core):8-12 | REGIONS `band` "Qi Condensation 1–8", "… – Foundation", "Foundation – Core Formation", `stance` … | new format (`Qi Condensation, Layers 1–8`; `Foundation Establishment`) | consistency | Not drawn today; fix when touched so future region cards match. |
| world_map.gd(core):131-144 | `Qinghe City market`, `Hunters' Camp trade fire`, `Cloudmist market`, `Puppet Village dark market`, `Travelling peddler` | `Qinghe City Market`, `Hunters' Camp Market`, `Cloudmist Market`, `Puppet Village Dark Market`, `Travelling Peddler` | grammar | Proper names; "trade fire" is not English. |
| world_map.gd(core):88-96 | descs of new secret realm locations | pass B | — | Story text. |

### 2.7 Combat HUD (`scripts/ui/combat_hud.gd`)

| file:line | current | proposed | type | reason |
|---|---|---|---|---|
| combat_hud.gd:121 | buff chip `↑` | `增` (or `锐` if it is only the Sharp Edge Talisman buff) | 汉字 | Every other status chip is a Chinese glyph; an arrow is the odd one out. |
| combat_hud.gd:125 | chill chip `冰` | `寒` | 汉字 | 冰 is "ice"; the stack is chill (寒气) — optional. |
| combat_hud.gd:156 | `"%d qi" % p.qi` | `"%d Qi"` | consistency | G3. |
| combat_hud.gd:187 | `Root: %s · %s %d` | `Spiritual root: %s · %s %d` | consistency | |
| combat_hud.gd:328 | `Quick items 1–5` | `Pouch 1–5` | term | Pouch; keys shown already on each slot. |
| combat_hud.gd:369 | `X  Run %d%%` | `X  Flee %d%%` | consistency | Result says "Escaped"; glyph is 逃; "run" clashes with WASD. |
| combat_hud.gd:423 | `(Foundation)` lock chip | keep | — | Tight 76 px chip; allowed short form (glossary 1.1). |
| combat_hud.gd:344 | fallback `it.short` ("Vitality") | comes from Arts.ITEMS after G2 (`Qi-Blood`) | term | — |
| combat_hud.gd:117 | `_short_realm` replaces | works with the new label, add `"Stage"`/`"Layer"` kept | consistency | e.g. "QC, 6th Layer" / "FE, Early Stage"; seal width is auto. |
| combat_hud.gd:305-318 | results `Victory`, `Defeated`, `Stalemate`, `Escaped`, `Carried out by your companions`, `Captured` | keep | — | Clear. |

### 2.8 Loadout panel, pause menu, settings, auto-battle panel

| file:line | current | proposed | type | reason |
|---|---|---|---|---|
| loadout_panel.gd:45 | `%s — Loadout %d of 3 (Tab swaps in battle)` | `%s — Technique Set %d of 3 (Tab swaps in battle)` | term | G5. |
| loadout_panel.gd:48 | `Loadout %d` | `Set %d` | term | G5; tab width. |
| loadout_panel.gd:59 | `(no affixes)` | keep | — | fine. |
| loadout_panel.gd:61 | `Techniques  (Auto = cast automatically when ready; OFF by default)` | keep | — | fine. |
| loadout_panel.gd:65-67 | `R Divine Art (…)`, `F Mystical Ability … [unlocks at Foundation Establishment]`, `Space Movement art` | keep | — | fine. |
| pause_menu.gd:25 | `Loadout & Auto toggles (L)` | `Technique Set & Auto toggles (L)` | term | G5. Updates `test_settings.gd:155` and `render_settings_places.gd:179`. |
| pause_menu.gd:26-27 | `Auto-battle settings`, `Settings`, `Return to menu`, `Quit game` | keep | — | fine. |
| settings_panel.gd:50-113 | `Settings`, `18+ content: On/Off`, `Event density`, `Screen shake`, `Text size`, `Display:` + the two notes | keep | — | Consent/18+ wording unchanged on purpose. |
| ai_panel.gd:8 | `My HP below %` | `My Qi-Blood below %` | term | G1. |
| ai_panel.gd:9 | `Bullets about to hit me` | `Shots about to hit me` | term | "bullets" is an engine word. |
| ai_panel.gd:41 | preset `Conserve` | `Qi-Saving` (optional) | term | "Conserve" alone is not an adjective; clearer as a mode name. |
| ai_panel.gd:60 | `Technique priority (tap ↑ to raise)` | keep | — | fine. |
| ai_panel.gd:69-70 | `Auto-resolve this fight now`, `Close and resume` | keep | — | fine. |
| ai_panel.gd:81-88 | action labels | keep ("Movement art (dodge)", "Raise ward (Shift)", "Basic art") | — | fine. |
| combat.gd:41,53,60 | `Auto-battle: Off  (T)`, `Auto-battle ON`/`Manual`, `Auto-battle: %s  (T)` | keep | — | Auto-battle kept (glossary 1.4). |
| combat.gd:79-82 | `Continue`, `Back to %s`, `Again`, `Menu` | keep | — | fine. |

### 2.9 Combat log, floats and messages (`combat_world.gd`, `actor.gd`, `brain2d.gd`)

| file:line | current | proposed | type | reason |
|---|---|---|---|---|
| combat_world.gd:481 | `title = "Foundation Tribulation"` | `Foundation Establishment Tribulation` | consistency | Realm full name; xianxia 筑基天劫. |
| combat_world.gd:1700 | `Spirit wolf answers!` | `Spirit Wolf answers!` | consistency | Enemy name "Spirit Wolf". |
| combat_world.gd:1917 | `… double qi regeneration; enemies slowed, wards broken.` | `… double Qi regeneration; …` | consistency | G3. |
| combat_world.gd:2212 | `Obtained: %s (quick slot)` | `Obtained: %s (pouch)` | term | Pouch. |
| combat_world.gd:2198 | `Spirit Herb (alchemy material, total %d)` | keep | — | fine. |
| combat_world.gd:2153-2156 | `You fall — your companions carry you out…` / `… fail to escape…` | keep | — | fine (dash is the typographic one). |
| combat_world.gd:1971 | `"Reap +%d"` (lifesteal float) | keep or `Drain +%d` | — | optional; "Reap" is fine. |
| combat_world.gd:2043 | `%s defeated.` | keep | — | fine. |
| actor.gd:408 | `Loadout %d` (float on Tab) | `Set %d` | term | G5; short for a float. |
| actor.gd:467 | success float uses `it.name` | from Arts.ITEMS after G2 | term | — |
| actor.gd:754,815,886 | `Shield %d`, `Breach -%d` | keep (optionally `Breach −%d` with minus sign) | — | fine. |
| actor.gd:897,902,932 | `Tyrant's rage!`, `The bone sword emerges!`, `Rebirth Flame` | keep | — | fine. |
| brain2d.gd:585,588,596 | `The elder's blood boils!`, `The Wolf King rages!`, `<tech>!` | keep | — | fine. |
| actor.gd:742,749,758,762 | `Evade`, `Neutralize`, `Reflect`, `Swallowed` | keep | — | fine. |

### 2.10 Enemies, encounters and grounds (`combat_world.gd` data)

| file:line | current | proposed | type | reason |
|---|---|---|---|---|
| combat_world.gd:58 | `"Qi Condensation 6"` (also 59, 60, 71, 74, 75, 76) | `Qi Condensation, 6th Layer` etc. (use `Cultivation.realm_label`) | consistency | G9. |
| combat_world.gd:61 | `"Foundation Peak · Beast King"` | `"Foundation Establishment, Peak Stage · Beast King"` | consistency | Short realm name in data. |
| combat_world.gd:72,76 | `"Foundation Establishment 1"` | `"Foundation Establishment, Early Stage"` (or Middle Stage if "1" meant the second stage index) | consistency | G9; confirm the intended stage. |
| combat_world.gd:73 | `"Core Formation 1"` | `"Core Formation, Early Stage"` (same question) | consistency | G9. |
| combat_world.gd:155 | sandbox hero `"Foundation Establishment 1"` / `"Qi Condensation 12"` | `"Foundation Establishment, Early Stage"` / `"Qi Condensation, 12th Layer"` | consistency | G9. |
| combat_world.gd:287 | `("Qi Condensation %d" …) / ("Foundation %s" % ["Early", …])` | `Cultivation.realm_label(1, mini(lay, 15))` / `Cultivation.realm_label(2, mini(lay - 16, 3))` | consistency | Hand-built label skips "Establishment" and the new format. |
| combat_world.gd:59 | `Wolf Alpha` | `Alpha Wolf` | grammar | Natural English word order; keep id. |
| combat_world.gd:713 | `Blood Altar · Xuesha cultists` | `Blood Altar · Xuesha cultivators` | term | "cultivators" is the game's word; "cultists" is generic fantasy. |
| combat_world.gd:717 | `Ambush · Xuesha slavers on the road` | keep | — | fine (slavers is plain English and fits the raid event). |
| combat_world.gd:718-719 | `Qingxu Patrol Disciple`, `Village Militia`, `Cage-Keeper`, `Flesh Broker` | keep | — | Flesh Broker matches DESIGN/16 人贩. |
| combat_world.gd:728 | `Examining Senior Brother` | keep | — | Senior Brother per DESIGN/16 师兄. |
| combat_world.gd:1370 | `a.set_meta("rl", [1, int(a.realm_name.get_slice(" ", 2)) …])` | parse the layer from its own variable (`lay`) or store `[1, lay]` before formatting | grammar | **Code dependency:** with "Qi Condensation, 6th Layer", `get_slice(" ", 2)` is "6th" and `int()` gives 0. Must change in the same build as the label. |
| combat_world.gd:709,712,714,723,726,730 | `Self-Styled Shrine Keeper`, `Keeper's Sworn Brother`, `Bronze Guardian Puppet`, `Hu's Apprentice`, `Caravan Raider`, `Raider Adept` | keep | — | good xianxia-adjacent names. |

### 2.11 Techniques, quick items, affixes (`arts.gd`, `affixes.gd`)

| file:line | current | proposed | type | reason |
|---|---|---|---|---|
| arts.gd:54 | `"Restore Vitality"` (id `heal`) | `"Restore Qi-Blood"` | term | Discussed in 1.2. |
| arts.gd:102 | `"name": "Vitality Pill", "short": "Vitality"` | `"Qi-Blood Pill"`, `"Qi-Blood"` | term | G2. |
| arts.gd:103-106 | `Qi Restoring Pill` (Qi Pill), `Sharp Edge Talisman` (Edge), `Binding Talisman` (Binding), `Meteor Talisman` (Meteor) | keep | — | fine. |
| arts.gd:214-217 | manual_name: `Sword Canon`, `Saber Codex`, `Spear Scripture`, `Fist Sutra`, `Palm Manual`, `Finger Art`, `Spell Record` | keep | — | good. |
| affixes.gd:19 | `"+1 qi on hit"` | `"+1 Qi on hit"` | consistency | G3. |
| affixes.gd:20 | `"-15% attack interval"` | `"−15% attack interval"` | grammar | Typographic minus (G15). |
| affixes.gd:21 | `"5% life steal"` | `"5% lifesteal"` | consistency | One word, as in talents ("lifesteal"). |
| affixes.gd:68 | `"[locked] "` prefix | `"(locked) "` | grammar | Bracket tag is code-style; shown in loot messages and the loadout panel. |
| affixes.gd:6-9 | grade `jiuchong` | keep `Jiuchong` | — | Matches Jiuchong Heaven Sect 九重天宗. |

### 2.12 Talents (`scripts/core/talents.gd`, unchanged in the pull)

| file:line | current | proposed | type | reason |
|---|---|---|---|---|
| talents.gd:293 | `(Foundation 100, Core 220, Nascent 450)` | `(Foundation Establishment 100, Core Formation 220, Nascent Soul 450)` | consistency | Realm short names in one sentence. |
| talents.gd:305 | `−15% from Foundation, −10% from Core` | `−15% from Foundation Establishment, −10% from Core Formation` | consistency | Same. |
| talents.gd:335 | `"name": "Kirin Bone"` | `"Qilin Bone"` | consistency | G6; cn 麒麟骨. |
| talents.gd:337 | `Fortune +6; better loot; more fortunate events.` | `Fortune +6; better spoils; more fortunate events.` | term | G7. |
| talents.gd:413 | `"Kirin's Blessing"` | `"Qilin's Blessing"` | consistency | G6. |
| talents.gd:463 | `… brings spirit stones. Loot +15%.` | `… brings spirit stones. Spoils +15%.` | term | G7. |
| talents.gd:451 | `[W] Sword marks in ruins (2c).` | `[W] Sword marks in secret realms.` | term | G12 (and dev marker). |
| talents.gd:453 | `[W] Sees spirits and scouts ruins (2c events).` | `[W] Sees spirits and scouts secret realms.` | term | G12. |
| talents.gd:261,267,276,297,319,322,325,340,355 | HP in `txt` | Qi-Blood (G1) | term | e.g. `HP +10%`, `max HP −2% a year`, `survive death at 50% HP`. |
| talents.gd:444,460,461,465 | HP in FUNCTIONS | Qi-Blood (G1) | term | `above half HP`, `HP +8%`, … |
| talents.gd:445-477 | dev markers `(crafts phase)`, `(arts phase)`, `(2c events)`, `(2c)`, `(companions phase, 18+)` on ~15 FUNCTIONS lines | drop the markers when the feature ships; until then reword to player text ("later", "not yet in this build") or keep hidden until implemented | grammar | These read as internal roadmap notes in the Talents tab. |
| talents.gd:483 | `KIND_NAME = {"physique": "Physique", "bone": "Bone", "eye": "Eyes"}` | keep | — | Column heading for the eye slot; "Eyes: Double Pupils" is fine. |

### 2.13 Core data: realms, items, attributes, gear, forging, demonic (`scripts/core`)

| file:line | current | proposed | type | reason |
|---|---|---|---|---|
| cultivation.gd:148-153 | `realm_label`: `"Qi Condensation %d"` / `"%s %s"` | `"Qi Condensation, %s Layer"` (ordinal) / `"%s, %s Stage"` | consistency | G9 — single source for every realm label. |
| cultivation.gd:23 | `"Qingxu servant"` | `"Qingxu servant disciple"` | consistency | DESIGN/16 rank name. Updates `test_starts.gd:38`. |
| cultivation.gd:25 | `… Chores and no sect store until you are promoted.` | `… Chores and no Treasure Pavilion until you are promoted.` | term | G4. |
| cultivation.gd:28 | `… a sect store and the Beast Garden.` | `… a Treasure Pavilion and the Beast Garden.` | term | G4. |
| cultivation.gd:29 | `"Xuesha disciple"` | `"Xuesha inner disciple"` | consistency | Rank matches "Xuanji outer disciple"; updates `test_starts.gd:40`. |
| cultivation.gd:63 | `plunder a root, physique, bone or eyes` | `plunder a spiritual root, physique, bone or eyes` | consistency | "Spiritual root". |
| attributes.gd:13 | `Max HP, physical-form damage, damage taken, injury recovery, graft success.` | `Max Qi-Blood, physical-form damage, damage taken, injury recovery, graft success.` | term | G1. |
| attributes.gd:16 | `Loot, fortunate events, the foundation's fate roll, a little crit. Hidden: only a word shows.` | `Spoils, fortunate events, the foundation's fate roll, a little crit. Hidden: only a word shows.` | term | G7. |
| attributes.gd:17 | `Prices, NPC favour, event options.` | `Prices, how people warm to you, event options.` | term | "NPC" is dev jargon in a tooltip. |
| attributes.gd:19 | `Technique qi cost, qi regeneration, crit, spell and finger damage, cooldowns.` | `Technique Qi cost, Qi regeneration, crit, spell and finger damage, cooldowns.` | consistency | G3. |
| attributes.gd:20 | `Lifespan, HP regeneration, injury recovery, graft success.` | `Lifespan, Qi-Blood regeneration, injury recovery, graft success.` | term | G1. |
| gear.gd:78 | `"+%d%% HP"` | `"+%d%% Qi-Blood"` | term | G1. |
| gear.gd:80-81 | `"+%d%% qi"`, `"+%d%% qi regen"` | `"+%d%% Qi"`, `"+%d%% Qi regen"` | consistency | G3. |
| gear.gd:91 | `"skill: %s (cooldown %ds)"` | `"ability: %s (cooldown %ds)"` | term | G8. |
| forging.gd:48-62 | blocker strings | keep | — | fine ("Needs Foundation Establishment."). |
| forging.gd:104 | `Your body reaches the %s stage.` | keep | — | fine. |
| demonic.gd:10 | `Plunder a root, physique, bone or eyes` | `Plunder a spiritual root, physique, bone or eyes` | consistency | Shown by `life.gd:787` "It unlocks: …". |
| demonic.gd:157 | `… the red mist rises into you: +%d base.` | `+%d cultivation base.` | term | G10. |
| life.gd:330 | `a thread of qi` | `a thread of Qi` | consistency | G3. |
| life.gd:406-407 | `Kirin's luck…`, `(Kirin Bone)` | `Qilin's luck…`, `(Qilin Bone)` | consistency | G6. |
| life.gd:448 | `Body (HP, physical damage, defence).` | `Body (Qi-Blood, physical damage, defence).` | term | G1. |
| life.gd:451 | `Qi Control (technique cost, qi regeneration, crit).` | `… Qi regeneration, crit).` | consistency | G3. |
| life.gd:520 | `Sect stores sell it, and so does Wanbao.` | `Treasure Pavilions sell it, and so does Wanbao.` | term | G4 (rumour text). |
| life.gd:730 | `You refine the pill: +%d base.` | `+%d cultivation base.` | term | G10. |
| life.gd:825 | `["qi %.1f here" % density, …]` | `"Qi %.1f here"` | consistency | G3 (foundation forecast line). |
| life.gd:1191 | `In Foundation: power and HP ×%.2f, cultivation ×%.2f, …` | `In Foundation Establishment: power and Qi-Blood ×%.2f, cultivation speed ×%.2f, …` | term | G1; realm full name. |
| life.gd:1210 | `you fall back to Qi Condensation 12.` | `… to Qi Condensation, 12th Layer.` | consistency | G9. |
| life.gd:1063-1105, 1160-1221 | `+%d base`, `Battle insight: +%d base` messages | `+%d cultivation base` (G10) | term | Same wording as the Ink pass (sync with B). |

### 2.14 New stage-2 content (`secret_realm.gd`, `missions.gd`, `bounties.gd`, `world.gd`, `event_panel.gd`)

| file:line | current | proposed | type | reason |
|---|---|---|---|---|
| secret_realm.gd:15-20 | three realm names, zh, blurbs (`Ancient Shrine Secret Realm` 古祠秘境 …) | keep | — | Matches DESIGN/16 exactly. |
| secret_realm.gd:66-69 | `%s · sealed, opens in %d days`, `Enter %s (continue: %d passed)`, `Enter %s (reopened)` | keep | — | Clear; "sealed" fits the realm. |
| missions.gd:31 | `"ape": "stone-arm apes"` | `"ape": "stone-arm spirit apes"` | consistency | Same as residence.gd:578 and the enemy name. |
| missions.gd:260 | `need.append("Qi Condensation %d" % PROMOTE_LAYER)` | `"Qi Condensation, %dth Layer"` | consistency | G9; updates `test_missions.gd:53`. |
| missions.gd:273 | `"%s inheritance manual (spirit grade)"` | `"%s inheritance manual (spirit-grade)"` | grammar | G14. |
| missions.gd:274 | `Better quarters: your sect cave's qi 1.0 → %.1f` | `… cave's Qi 1.0 → %.1f` | consistency | G3. |
| missions.gd:306 | `Your sect cave is now qi %.1f.` | `Your cave at the sect is now Qi %.1f.` | grammar | G3; reads as English. |
| missions.gd:35-37 | chores `Tend the spirit herb garden`, `Carry water up the nine hundred steps`, `Copy sutras in the Scripture Pavilion` | keep | — | Good (Scripture Pavilion 藏经阁). |
| missions.gd:109,117,124 | `Cull %d %s at %s`, `Bring %d × %s to the hall`, `Escort a sect caravan to %s`, `Deliver a sealed letter to %s` | keep | — | fine. |
| missions.gd:154,221,236,248 | `Mission complete: …`, `The caravan is lost…`, `A mission ran out of time…` | keep | — | fine. |
| bounties.gd:21-26 | `The Red-Silk Thief` 红绸盗, `Bone-Digger Hu` 挖骨胡 and blurbs | keep | — | Matches DESIGN/16. |
| bounties.gd:54,84,91,107,111,130,154,157,162,164 | bounty messages and journal lines | keep | — | Good English, consistent stones/infamy wording. |
| world.gd:83,89,100,101,135 | Xuesha raid rumours/news (`The Xuesha raids have begun! …`) | keep | — | Matches DESIGN/16 "The Xuesha raids". |
| event_panel.gd:133 | fallback title `An encounter` | keep | — | fine. |
| event_panel.gd:289 | `You now hold a cave at %s (qi %.1f).` | `… (Qi %.1f).` | consistency | G3. |
| event_panel.gd:100,195 | `Continue`, `» choice` echo | keep | — | fine. |
| missions.gd:144,153,265 | `Took a mission at the %s Mission Hall: %s.` etc. | keep | — | fine. |

---

## 3. Chinese-character check

Method: read every `cn` field in `talents.gd`, every seal/glyph in `residence.gd`, `world_map.gd` (scene), `combat_hud.gd`, `create.gd`, `talents.gd` SKILLS, `ui_theme.gd` seals, plus `zh` in `world_map.gd` / `secret_realm.gd` / `bounties.gd`, against the term it belongs to.

### 3.1 Wrong or mismatched — change

| Where | Now | Proposed | Meaning | Why |
|---|---|---|---|---|
| talents.gd:280 `emperor` | `帝体` | `古帝体` | Ancient Emperor Body | English is "Ancient Emperor Physique"; 帝体 alone is just "Emperor Body". (Alternative: change the English to "Emperor Physique" and keep 帝体.) |
| talents.gd:371 `truth_eye` vs English "Truth-Seeing Eye" | `破妄之眼` | keep cn, English → **Delusion-Breaking Eye** (or cn → `真视之眼` if the English stays) | Eye that breaks delusion | English says "truth", cn says "break delusion"; the skill name and glyph 破 go with 破妄. Pick one alignment. |
| combat_hud.gd:121 status chip | `↑` | `增` (or `锐`) | increase / keen | Only non-Chinese glyph in a row of Chinese status seals. |
| combat_hud.gd:125 status chip | `冰` | `寒` (optional) | chill | 冰 = ice; the stacking status is chill (寒气). |

### 3.2 Checked and correct — keep

- **Seals (residence hub)**: 修 cultivate · 破 breakthrough · 练 train · 锻 forge · 歇 rest · 猎 hunt · 市 market · 宗 sect · 货 peddler's cart · 房 rooms · 血 blood altar · 酒 tavern · 灯 House of Drifting Lanterns · 图 world map · 我 character · 录 journal · 设 settings · 存 save. **New in stage 2**: 赏 Bounty Hall · 任 Mission Hall · 秘 secret realm. All correct simplified forms, all fit their action.
- **Map glyphs** (`world_map.gd` scene:6): 宗 sect · 镇 town · 城 city · 村 village · 营 camp · 猎 ground · 灵 spot · **秘 secret realm** — all correct; 秘 replaces the old 墟 (ruin) correctly. New `秘` missing from the legend (see 2.6).
- **Map region names**: 清河国 · 百兽林 · 云幕山 · 血沼 · 万宝城 — correct. New realms: 古祠秘境 · 陨仙洞府 · 血坛秘境 — correct, match DESIGN/16.
- **Sect / place / person names (data)**: 清虚宗 · 玄机宗 · 血煞宗 · 红绸盗 · 挖骨胡 — correct.
- **HUD glyphs**: portrait fallbacks 我 / 人 / 兽 / 王; flee 逃; 守 ward; 法 basic; 神 divine; skill glyphs 扇 雨 霜 神 盾 愈 剑 幕 狼 墨 雷 剑 日; status 墨 盾 火 冰(→寒) 缓 毒 破 晕 缚 怒; talent/artifact glyphs 战 刚 药 雷 霸 仙 阳 月 意 魔 魂 帝 混 道 阴 毒 天 焚 玉 麟 龙 骨 封 逆 噬 凤 灵 尊 视 鹰 破 眼 瞳 恐 重 灭 钟 镜 山 葫 塔 针 幡 — all real characters, correctly used (麟 for Qilin, 噬 for devour, 幡 for banner, 瞳 for pupil).
- **Creation**: 命 on the fate tablet (命 = fate) — fits the "fate tablet" prop. Lock `锁` on locked equipment slots — correct.
- **Attributes cn**: 悟性 体魄 神识 道心 气运 魅力 魂力 控气 生机 — correct (控气 is readable; 御气 would also be attested but no need to change).
- **Talent / physique / bone / eye / skill names**: all cn values read correctly and fit their English names (天王/九阳/九阴/混沌/先天道胎/大荒战体/金刚不坏体/药王体/雷电之体/霸体/仙灵体/先天剑体/天魔之体/空灵之体/九阴圣体/毒尊体/逆天之体/金血/神体/金乌血体; 金骨 玉髓骨 麒麟骨 真龙骨 剑骨 道骨 反骨 魔骨 凤骨 仙骨 至尊骨; 灵视之眼 鹰灵眼 天眼 日月瞳 魔眼 重瞳 灭世魔瞳). Notes: "Vajra Body" vs 金刚不坏体 (cn is fuller, fine); "Immortal Physique" vs 仙灵体 (fine); "Nine Yin Sovereign Body" 九阴圣体 ✓; 反骨 = rebel bone ✓; 至尊骨 = Supreme Bone ✓.
- **Stage-2 Chinese**: 杂役 (servant chores) · 贡献点/贡献兑换 (Contribution Exchange) · 任务堂 · 悬赏堂 · 血煞宗劫掠 · 人贩 — all correct and match DESIGN/15/16.

---

## 4. Summary counts and top 10

### 4.1 Counts

**Change table (section 2) — 216 rows: 165 changes + 51 "keep" (no-change) rows.**

| Type | Rows |
|---|---|
| term (xianxia wording) | 77 |
| consistency (one name / case / format / spelling) | 69 |
| grammar | 17 |
| 汉字 | 2 (in the change table; the fuller 汉字 list is section 3) |
| **Total changes** | **165** |

| Screen / system | Changes | Notes |
|---|---|---|
| 2.2 Title / boot | 7 | help line, sandbox labels, build code in the save note |
| 2.3 Creation (5 pages) | 8 | testing-stone name, dropdown "no eyes", tier case, gender case |
| 2.4 Cave hub (residence) | 37 | largest: store name, Qi base, breakthrough texts, "-0.05" bug |
| 2.5 Character screen | 24 | Qi-Blood, Qi, Storage Ring, on-hit words, Awakened abilities |
| 2.6 World map (scene + data) | 11 | kind labels, legend missing 秘, market names |
| 2.7 Combat HUD | 8 | Pouch, Flee, Qi, 2 status glyphs |
| 2.8 Loadout / pause / AI panel | 6 | Technique Set, HP→Qi-Blood, "Bullets", Conserve |
| 2.9 Combat log / floats / messages | 6 | title "Foundation Establishment Tribulation", Qi, pouch |
| 2.10 Enemies / encounters / grounds | 9 | realm literals, Alpha Wolf, cultists, parse dependency |
| 2.11 Techniques / quick items / affixes | 6 | Qi-Blood Pill, Restore Qi-Blood, locked prefix |
| 2.12 Talents | 11 | Qilin, Spoils, secret realms, HP, clue markers |
| 2.13 Core data (cultivation, attributes, gear, life, missions, …) | 26 | realm_label, start names, attributes, gear, life lines |
| 2.14 New stage-2 content | 6 | 5 are small (realm format, Qi, grade hyphen, spirit apes); bounties/realms need no wording change |

Reached through the global rules (G1–G15) and **not** counted row by row: ~25 lowercase `qi` lines (G3), ~14 HP lines (G1), 5 "Loadout" lines (G5), 3 "sect store" lines, the `+%d base` messages (G10), and realm literals in data (G9).

- Fixes that are **factual bugs**, not style: `residence.gd:664` says "−0.05" where the code does −8 Dao Heart; `residence.gd:637` prints "On Heaven difficulty"; the legend lacks the new 秘 glyph; the Combat tab prints raw engine keys (`armor_break, pierce_def, …`).
- Files with visible text that need **no** change: `settings_panel.gd` (18+ and consent wording left untouched on purpose), `combat.gd`, `game_settings.gd`, `controls.gd`, `ui.gd`, `ui_theme.gd`, `secret_realm.gd`, `bounties.gd`, `world.gd`, `director.gd`, `cultivator.gd`, `forging.gd`, `creation.gd`, `save_system.gd`, `bullets.gd`.

### 4.2 Top 10 (do these first)

1. **HP → Qi-Blood (气血)** — G1 + `arts.gd:54,102`. Rejects the lead's "Vitality" because the Vitality (生机) attribute already exists; everything else stays.
2. **Realm label format** — `Cultivation.realm_label` (`cultivation.gd:148-153`) → `Qi Condensation, 6th Layer` / `Foundation Establishment, Early Stage`; then the hand-written literals (`combat_world.gd:58-76,155,287`, band text in `residence.gd:582` and `world_map.gd` scene 208-210) and the parser at `combat_world.gd:1370` (it reads the layer back out of the label string — it will read 0 after the change).
3. **Sect store → Treasure Pavilion (藏宝阁)** — G4 (9 GDScript strings + `ink/events/missions.ink:70` for pass B + DESIGN/16 notes).
4. **Loadout → Technique Set (功法组合)** — G5; touches `loadout_panel.gd:45,48`, `pause_menu.gd:25`, `boot.gd:142`, `actor.gd:408`, `character_panel.gd:511`.
5. **Quick items → Pouch (储物袋), "Your bag" → Storage Ring (储物戒)** — `combat_hud.gd:328`, `character_panel.gd:331-332,538`, `residence.gd:695,939`, `combat_world.gd:2212`, `boot.gd:142`.
6. **Capitalise `Qi` everywhere** — G3 (~25 lines).
7. **Kirin → Qilin (麒麟)** — `talents.gd:335,337,413,463`, `life.gd:406-407` (gear already has Qilin Ring).
8. **On-hit words in the Combat tab** — map the raw fx keys at `character_panel.gd:298-301` to readable English (armour break, stun buildup, defence-piercing …).
9. **Wrong facts and short realm names** — `residence.gd:664` (−8 Dao Heart, not −0.05), `residence.gd:637` (Heaven-Defier), `combat_world.gd:481` (Foundation Establishment Tribulation), `combat_world.gd:61,72,76,287`.
10. **汉字 alignments** — `talents.gd:280` 帝体 → 古帝体; `talents.gd:371` align "Truth-Seeing Eye" with 破妄之眼 (recommended: English → "Delusion-Breaking Eye"); `combat_hud.gd:121` `↑` → 增; add realm 汉字 炼气 / 筑基 / 结丹 / 元婴 / 凡人 to DESIGN/16.

### 4.3 Test impact (tests hard-code a few of these strings)

| Test | Asserts | Affected by |
|---|---|---|
| `tests/test_starts.gd:38,40` | `STARTS.qingxu.name == "Qingxu servant"`, `STARTS.xuesha.name == "Xuesha disciple"` | item 2.13 start-name changes |
| `tests/test_life.gd:159` | `hw.hero.realm_name == "Qi Condensation 1"` | realm format (also `combat_world.gd:155`) |
| `tests/test_missions.gd:53` | `exam_needs(q).contains("Qi Condensation 5")` | `missions.gd:260` |
| `tests/test_settings.gd:155`, `tests/render_settings_places.gd:179` | pause buttons list contains `"Loadout & Auto toggles (L)"` | 2.8 pause menu |
| `tests/test_realms.gd:135` | **Ink** prose contains `"qi 1.3"` | pass B's Ink edits (pass A does not touch Ink) |
| `tests/test_demonic.gd:161` | `Forging.blocker(flg).contains("Foundation")` | still passes ("Foundation Establishment") |

Update these five tests in the BUILD task together with the wording.

### 4.4 Questions for the lead

1. HP: confirm **Qi-Blood** (气血) — or keep your "Vitality" and rename the Vitality attribute (生机) to "Life Force" in the same pass?
2. Sect store → **Treasure Pavilion**: OK to rename it in DESIGN/16's own notes (lines 21, 26) and in `ink/events/missions.ink:70` (pass B)?
3. Equipment bag → **Storage Ring** (vs "Storage Pouch", which would need the quick-item pouch to be called "Quick Pouch" instead)?
4. Accept the layer/stage format **"Qi Condensation, 6th Layer" / "Foundation Establishment, Early Stage"** and the 5 test updates in 4.3?
5. 汉字: for Truth-Seeing Eye, rename the English to **Delusion-Breaking Eye** (keep 破妄之眼 + 破 glyph) or the cn to 真视之眼? And 帝体 → **古帝体** (keep English) or English → "Emperor Physique" (keep 帝体)?
6. `combat_world.gd` `"Foundation Establishment 1"` / `"Core Formation 1"`: was "1" the first stage (Early) or the layer index (Middle)? The table proposes Early Stage; confirm before BUILD.
7. Pass B sync items seen from this side: Ink uses "sect store" (`missions.ink:70`) and "pouch" for money/loot pouches (now consistent with our Pouch); `test_realms.gd:135` expects Ink "qi 1.3".

