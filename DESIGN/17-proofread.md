# 17 · Xianxia proofread of all player text (✅ approved 2026-12-22)

Your request (2026-12-22): proofread every word and sentence the player sees, so the game uses words that exist in xianxia, donghua and manhua; list everything that needs to change.

Your settings: **translated English terms** (not pinyin) · check **xianxia wording, grammar and spelling, consistency, Chinese characters** · **everything the player sees** · HUD in **xianxia names that stay clear** · output as **glossary + change table**.

Marks: **(you)** = your answer · *proposed* = my fill-in.

The full change tables, with `file:line → current → proposed → reason`, are in two appendices:

| Appendix | Covers | Rows |
|---|---|---|
| [`17-proofread/A-ui-hud-data.md`](17-proofread/A-ui-hud-data.md) | Title, creation, cave hub, character screen, world map, combat HUD, technique set, pause menu and Settings, auto-battle panel, combat log, enemies, items, techniques, talents, equipment, forging, demonic arts, secret realms, Mission Hall, Bounty Hall | 165 changes + 15 global rules (~60 more lines) |
| [`17-proofread/B-story-world.md`](17-proofread/B-story-world.md) | All Ink events, place names and descriptions, world events, tavern rumours, life log and Chronicle, help text | 98 changes (9 optional) |

The appendices were written before your answers below; **where they disagree, this doc wins** (§2).

---

## 1. Result in short
- **Chinese characters:** all place, sect and event names are correct. Two fixes in data: 帝体 → **古帝体** (to match "Ancient Emperor Physique"), and the combat buff chip `↑` → **增**. Realm names get their 汉字 in the glossary (炼气 / 筑基 / 结丹 / 元婴).
- **Content check:** no breaches. Both 18+ test scenes have clearly adult characters, the age checks and toggles hold, and consent wording is intact. Two wordings get tightened ("a boy of about twenty" → "a youth of about twenty"; "a young outer disciple" → "an outer disciple").
- **One content-rule fix (not optional):** "Lead the raid" in the Xuesha raids takes captives ("one of them is yours to keep", for the demonic altar), but needs no toggle, while buying a captive in the same file needs the dark toggle. The hard rule is that coercive content lives only on dark paths behind the toggle, so **"Lead the raid" will need the dark toggle too**. Xuesha players without it still have the event's other choices.

## 2. Your naming decisions (they override the appendices)

| Concept | Decision | 汉字 | Replaces in the appendices |
|---|---|---|---|
| Health (HP) | **Vitality (you)** | 气血 | Appendix A's "Qi-Blood" (G1, G2, Restore Qi-Blood) → write **Vitality** instead. "Vitality Pill" and "Restore Vitality" **stay**. |
| The attribute that was "Vitality" | **Life Force (you)** | 生机 | Rename the attribute everywhere it is shown (attribute list, grade words, Longevity Fruit "Vitality +3" → "Life Force +3", talent and item texts that mean the attribute). The code id stays. |
| Sect shop paid in spirit stones | **Treasure Pavilion (you)** | 藏宝阁 | as Appendix A (G4). The Contribution Exchange 贡献兑换 stays. |
| Spare-equipment bag | **Storage Ring (you)** | 储物戒 | as Appendix A |
| Quick items 1–5 | **Pouch (you)** | 储物袋 | as Appendix A |
| Realm format | **"Qi Condensation, 6th Layer" / "Foundation Establishment, Early Stage" (you)** (Middle / Late / Peak) | 炼气六层 / 筑基初期 | as Appendix A; the layer parser in `combat_world.gd` is updated at the same time |
| The eye talent 破妄之眼 | **Truth-Seeing Eye everywhere (you)** | 破妄之眼 (kept *proposed*: "seeing through delusion" is what the eye does) | Appendix A's "Delusion-Breaking Eye" option dropped; events say "Truth-Seeing Eye" (Appendix B) |
| Puppet Village's illegal market | **Black Market (you)** | 黑市 | "Puppet Village Black Market" |
| Cultivators without a sect | **Rogue cultivator (you)** | 散修 | |
| Xuanji's star pupils | **Core disciple (you)** | 真传弟子 | "Golden Disciple" removed |
| Friendly fight between cultivators | **Spar (you)** | 切磋 | Appendix B's "exchange pointers" → "spar" |
| Loadout | **Technique Set** (your first round) | 功法组合 | as Appendix A (G5) |
| Auto-battle | **Auto-battle, kept** *proposed* | 自动战斗 | the clearest name for a control |
| Kirin | **Qilin** *proposed* | 麒麟 | Mandarin reading; the gear already says "Qilin Ring" |
| Loot | **Spoils** *proposed* | 战利品 | already used by the Spoils panel |
| array | **formation** *proposed* | 阵法 | "spirit-gathering formation" 聚灵阵 |
| Spirit qi / spiritual qi | **spirit qi** *proposed*; **Qi** capitalised in UI | 灵气 / 气 | |
| "base" | **cultivation base** in sentences; "base" only in tight UI *proposed* | 修为 | |
| Hermit's "chess" | **Go** *proposed* | 围棋 | black and white stones, a living group, a great dragon |
| Start names | **Qingxu servant disciple · Xuanji outer disciple · Xuesha inner disciple · Wanderer** *proposed* | 杂役 / 外门 / 内门弟子 | matches the rank ladder in DESIGN/16 |

## 3. Also fixed (no decision needed)
- **Every price says "spirit stones"**; lock hints use one wording: "You need N spirit stones".
- **Wrong facts in text:**
  - the Dao Heart cost shows "−0.05" but the game takes 8;
  - "On Heaven difficulty" → "Heaven-Defier";
  - "Died: old age: …" → "Died of old age…";
  - "Foundation Tribulation" → "Foundation Establishment tribulation".
- **The Combat tab shows raw code keys** (`armor_break`, `stun_build`, `pierce_def`, `vs_impure`…) → readable words.
- **Dev notes removed from the Talents tab:** "(2c events)", "(arts phase)", "(crafts phase)", "(companions phase, 18+)".
- **Leftover "ruins"** → secret realms.
- **Modern words in events:**
  - gentleman, pockets, customer, tea-house, slave cart, herb store → xianxia equivalents (Appendix B);
  - "wolf alpha" → **wolf king**, matching the beast kings.
- **Proper names title-cased:** Qinghe City Market, Cloudmist Market, Wanbao Grand Market, Hunters' Camp Market, Travelling Peddler; "trade fire" → Market.
- **The map legend gets the 秘 (secret realm) glyph**, and the box grows to fit it.
- **The title help line** gets the missing keys (V/B/N talent abilities, Z/C artifacts) and the new names.
- **Three dead dialog functions** in `residence.gd` (no callers) that still carry old wording → deleted *proposed*.

## 4. Glossary
I add the approved terms to `DESIGN/16-xianxia-glossary.md` when you approve this doc:
- the decisions in §2;
- address forms: Fellow Daoist 道友, little friend 小友, Senior/Junior Brother/Sister 师兄/师姐/师弟/师妹, Patriarch 老祖 vs Sect Master 宗主;
- jargon: dantian 丹田, meridians 经脉, qi deviation 走火入魔, insight 感悟, jade slip 玉简, beast core 妖丹, artifact 法宝, flying treasure 飞行法宝, righteous sect 正道宗门;
- the missing place names: Wanbao Pavilion 万宝阁, Liufang Continent 流放大陆, Liufang Gate 流放门, Tiexue Plains 铁血原, Piaodao Sea 飘岛海, Haigu Desert 骸骨漠, Xuanfeng Peaks 悬峰.

## Handoff (2026-12-22): the Claude Code cloud session applies this doc
- **You decided:** the cloud session builds P.1–P.3. OpenCode stopped after the approval.
- **The appendices were read on `0371b0e`.** Since then 2.6–2.8 changed several of the same files (`residence.gd`, `combat_world.gd`, `life.gd`, `event_panel.gd`, and most `.ink` files), so their **line numbers are stale**. Match on the quoted current text, not the line.
- **Text the appendices never saw:**
  - `ink/events/exams.ink` and `sect_life.ink`, `scripts/core/sect_exam.gd` (2.6–2.8);
  - the 2.7 hint and option lines in the older events.

  Check those against `DESIGN/16` in the same pass.
- **§2 overrides the appendices.** Most of all: HP → **Vitality** (not "Qi-Blood"), the attribute → **Life Force**, and "spar" (not "exchange pointers").
- **The content-rule fix in §1** ("Lead the raid" behind the dark toggle) is required, not optional.

## 5. Build plan (after your approval)

| # | Task | Size |
|---|---|---|
| P.1 | UI, HUD and data text (Appendix A with §2 overrides), the realm-label format + parser, the HP/attribute rename, 汉字 fixes, legend glyph, Combat-tab readable keys, dead dialogs removed; tests that assert exact strings updated | M |
| P.2 | Story and world text (Appendix B with §2 overrides), Ink rebuilt; "Lead the raid" behind the dark toggle; `test_realms` "Truth-Seeing Eye" check updated | M |
| P.3 | I update `DESIGN/16` (glossary) and review both builds: full diff, tests, screenshots of the cave hub, character screen (all tabs), combat HUD, creation pages, world map at 1920×1080, plus the character screen at 140% text | S |

P.1 and P.2 touch different files, so they can run **in parallel**.

**Acceptance:**
- No "HP", "Loot", "Loadout", "Kirin", "sect store", "dark market", "chess", "ruins" or "Golden Disciple" left in player text (a grep check).
- Every shown realm uses the new format.
- Ink lints clean.
- `bash tools/run_tests.sh` passes.
- Screenshots show no clipped text where strings grew longer.

**Risks:**
- Longer strings, such as "Foundation Establishment, Early Stage", may not fit tight HUD chips. Those keep the short QC/FE form, as Appendix A marks.
- About 6 tests assert exact strings; they are updated in the same tasks.
- Save files store ids, not display names, so no migration is needed *proposed* (checked in P.1).
