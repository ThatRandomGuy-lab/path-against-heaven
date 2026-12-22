# 18 · Art style change: 2D manhua (draft, 2026-12-22)

State: **style C locked (you), parts pilot passed.** The full redo needs your approval of the plan below and starts after the M1b.2c playtest.

## Your answers (you)
| Question | Answer |
|---|---|
| Line style | Test both, then choose |
| Scope | **Everything**: characters, events, NPCs, fighters, backdrops, map, icons, effects |
| Character creation | **Mix and match parts** (hair, eyes, face, robe) |
| Timing | Style test now; the full redo is its own milestone after the M1b.2c playtest |

The references set the **drawing technique only**: crisp dark outlines, cel shading, clear colour. They are other games' and comics' art, so no character, costume, logo or layout is copied, and the reference files are not stored in this repo.

## Style test (batch 8a, 80 of 90 Buzz)
Sheets in `DESIGN/shots/style-test/`. Recipes in `art/style_lock.json`, marked TEST (the locked recipe is unchanged).

| Style | Good | Problems |
|---|---|---|
| A Clean (`test_cel`) | Neat lines, easy to cut into parts | Chalk-white skin, almost no shading, empty backdrop, colours lost |
| B Bold ink (`test_ink`) | Dramatic; strong villains and backdrop | Faces in shadow, most colours lost, weak for everyday portraits |
| **C Refined (`test_mix`)** *lead's recommendation* | Closest to the references: natural skin, hair shine, rich colour, dark outlines | Lines sometimes too soft (Bai Ruxue); weapons and buildings still drift from Chinese designs |

## To fix before locking
- Firmer outlines on every portrait, so none slide back to the old airbrushed look.
- Real Chinese weapons (jian, dao). Prompts alone did not fix this: try a weapon reference picture or paint-over.
- Women must read clearly as adults, with mature faces that match their written age.
- Backdrops must keep the sect's own look (Xuanji: jade halls).

## Decisions (you, 2026-12-22)
| Topic | Decision |
|---|---|
| Style | **C Refined for the whole game.** Recipe `manhua` in `art/style_lock.json` |
| Scope | Everything redrawn |
| Creation | Mix and match, **Large**: 12+ hairstyles, 8 faces, 8 eye sets, 8 robes per gender, plus scars, marks and jewellery; colours changed in code |
| Robe in play | Your **sect and rank** set it; you can switch back to the robe you chose |
| Fighting figure | **Full match**: every hairstyle and robe is also drawn and rigged for combat |

## Parts pilot (batches 8b + 8c, 88 of 90 Buzz)
Sheets 6 and 7 in `DESIGN/shots/style-test/`.

| Try | Result |
|---|---|
| Paint over the base at strength 0.35 (eyes) | ✅ Perfect alignment, eye sets usable at once |
| Paint over the base at 0.5 (hair, robes) | ❌ Aligned, but nothing changed |
| Rough guide shape, then 0.6 | ◐ New shapes, aligned, but flat and stiff |
| **Second pass over that at 0.72, detailed prompt** | ✅ Full style C quality, still aligned |
| Assembly (robe + hair + eyes from different pictures) | ✅ Reads as one drawing. Needs clean cut-outs and one shared skin tone |

**Method for the full set:** base → guide (`tools/portrait_parts/guides.py`, free) → pass 1 (0.6) → pass 2 (0.72) → cut-out. That is 8 Buzz per hair or robe, 4 per eye set.

**Still unproven:** cutting hair out cleanly, recolouring in code, faces with different shapes under every hairstyle, the female base, and the fighting-figure match.

## Full redo: rough size *proposed*
| Part | Buzz (rough, with redos) |
|---|---|
| Creation parts, both genders | 900 |
| Fighting figures to match (the largest job in work hours) | 500 |
| Named and generic NPCs | 300 |
| Events (42), backdrops (14), start cards, map, title | 400 |
| Beasts, ground, props | 300 |
| Items and icons (about 170) | 1,000 |
| Combat effects (about 120) | 1,100–1,600 |
| UI pieces | 100 |
| **Total** | **about 4,600–5,100** of the 16,300 left |

Order *proposed*: creation parts → fighting figures → NPCs and events → backdrops, map → beasts → items and icons → effects → UI. Each step is dry-run and approved on its own.

**Main risk: "Full match" with "Large".** 12 hairstyles and 8 robes per gender must each move in idle, run, dash, attacks, cast and hurt. One hairstyle and one robe get rigged and judged first; if that is too slow, the fighter falls back to a rough hair shape plus colours.

The hero starts at 15–16: creation portraits stay fully clothed and non-sexual, and are never used in adult scenes.
