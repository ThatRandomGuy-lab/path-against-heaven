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

## Second pilot: male and female, cut out and recoloured (batch 8d, 80 of 110 Buzz) ✅
Sheets 8 and 9. Eight finished characters from 3 hairstyles, 5 faces and 2 robes; all hair colours made in code.

**Method for the full set** (`tools/portrait_parts/`, prototype scripts):
1. One bare-head base per gender (male `M-bald-p1`, female `F-bald-p1`). Everything is painted over it.
2. A rough guide with the part's **shape and colour**, on a **bright green backdrop**. Colour must be in the guide: prompts alone do not change it. Green robes need another backdrop colour.
3. Hair is always drawn in **one solid blue**, so it can be cut out by colour and tinted to any colour in code.
4. Pass 1 at 0.55–0.6, pass 2 at 0.62–0.7 with detail words. Faces need one pass (0.55–0.62); above that they turn old or harsh.
5. Cut out, remove green edges, stack: robe, face, marks, hair, jewellery.

Cost: 8 Buzz per hair or robe, 4 per face or eye set.

**Still to solve in production:** hair ties and hairpins as their own layer (they are lost in the cut); skin tinted between fringe strands; a thin gap beside the jaw with long hair; hair behind the shoulders as a second layer; the richer skin shading of the style C portraits.

## Fighter test (batch 8e, 8 of 32 Buzz) ✅ "Full match" is realistic
Sheet and clip: `10_fighter_old_new` (old left or top, new right or bottom).

- The rig's source picture is recoloured into a guide (`tools/portrait_parts/fighter_guide.py`), then painted once at **0.6**. The pose stays exact, so the 16 cuts, all animations and the held weapons work **unchanged**.
- Hair is only in the `head` and `hair_back` pieces; the robe is in the other 14. So **hair and robes combine freely**: 12 + 8 pictures per gender cover all 96 looks, at 4 Buzz each.
- Hair recolours in code, as in the portraits.

**Fix in production:** draw on the green backdrop (pale cloth on white is partly erased); redraw the shoulder cuts once for sleeved bodies (small gaps now); one `hair_back` cut and pivot per hairstyle.

**Gap found:** the game has **one** human fighting body, a man's. Female heroes and every human enemy use it. **(you)** A new female fighter in style C, cut and rigged for all animations, is the **first job of the art redo**.

## Female fighter (batch 8f, 12 of 40 Buzz) ✅ first version
Sheet and clip: `11_female_fighter`. The male figure is slimmed around its spine and the rig's cuts and pivots go through the same warp (`tools/portrait_parts/fighter_female.py`), then she is painted once. She runs and fights with the **existing animations unchanged**.

**Two builds, same closed robe:**
| Build | Ages | Picture |
|---|---|---|
| Slender, athletic | **15–17** | `FIG-f-youth-2` |
| Curvier **(you)** | **18+ only** | `FIG-f-adult-1` |

The switch at 18 follows the portraits' youth/adult rule and must be a check in code. **To finish in the final rig:** cut the hands by skin colour (they take a bit of trouser now), shoulder cuts for sleeves, remove the modern-looking trouser pocket.

## Clean rigs (8 Buzz more) ✅ and the motion pass **(you: "nothing out of place")**
`12_clean_rigs`: male, female 18+, female 15–17. A new cutter (`tools/portrait_parts/fighter_rig.py`, one settings file per figure in `figures/`) replaces the old polygon cuts:
- parts follow the drawn seams; every joint has a rounded overlap, so bends open no gap;
- limbs tuck under the shoulder, cuff, trouser cuff and collar; the body behind the arm and fist is rebuilt;
- no backdrop specks in the hair, no crumbs.

Finished parts are in `art/rigs_c/` and are **not in the game yet**: the playtest build keeps the old figure.

**Still to polish (task A1):** the far shoulder shows a hard point when the arm swings back; a small step on the hip; a sword grip that sits in the fist; feet that slide or sink; stiff in-betweens in every move. Then the rigs go into the game with the switch at 18.

## Hidden trousers (batch 9b, 24 of 40 Buzz) ✅
A single painting has no cloth under the front panel. Second painting per figure without panel and arms: guide from the source (`tools/portrait_parts/under_guide.py`), strength 0.42–0.5. **Lesson:** a hard edge in the guide becomes a garment edge (we got shorts), so blend it; the good adult result, warped, was the best guide for the others. Painted grip hands looked cartoonish and are not needed.

## Main cast (batch 9a, 84 of 100 Buzz) ✅
14 portraits in `DESIGN/shots/cast/main_cast.jpg`; looks and names in `art/CHARACTER_SHEETS.md`. In the game since M1b.3 F1, with 8 more (batch 9c, 64 of 70 Buzz): the hero ×4, Old Liu, Su Wan, Elder Shen Lan, Granny Mei.

**Colours in code (F1):** `project/shaders/look.gdshader` turns the painted teal robe and blue hair into any colour. Nine sect robes (3 sects × 3 ranks), a wanderer's robe, and every human foe come from the same three figures. Paint all later robes in this teal and hair in this blue.

## Creation parts list (your choices of 2026-12-22)
| Part, per gender | Count | Notes |
|---|---|---|
| Hairstyles | 12 | About 8 classic, 4 bold. *Proposed* men: topknot, half-up, long loose, high ponytail, low tail, side braid, warrior braids, crown knot; bold: wild spiky, short messy, wolf tail, half-shaved. *Proposed* women: half-up bun, long loose, side braid, twin loops, high ponytail, low bun, long braid, crown braid; bold: wild long, short wavy, high twin tails, asymmetric cut |
| Faces | 8 | Each with a **youth version (15–17) and an adult version (18+)**, as decided in `DESIGN/08` §4 |
| Eye sets | 8 | Eye colour in code |
| Robes | 8 | Four starts and ranks first; the rest are your own choice |
| Extras | — | Scars and tattoos; forehead and cheek marks; jewellery and hairpieces; beards and make-up. Beards from 18 |
| Cultivation effects | — | Small layers: eye glow and aura by realm, dark veins and red eyes on the demonic path, the black seed's mark |

## Full redo: rough size *proposed*
| Part | Buzz (rough, with redos) |
|---|---|
| Creation parts, both genders | 900 |
| Fighting figures: female body, then 12 hair + 8 robes per gender, NPC and enemy looks | 400 |
| Named and generic NPCs | 300 |
| Events (42), backdrops (14), start cards, map, title | 400 |
| Beasts, ground, props | 300 |
| Items and icons (about 170) | 1,000 |
| Combat effects (about 120) | 1,100–1,600 |
| UI pieces | 100 |
| **Total** | **about 4,600–5,100** of the 16,300 left |

Order: **female fighter (you)** → creation parts → matching fighter hair and robes → NPCs and events → backdrops, map → beasts → items and icons → effects → UI. Each step is dry-run and approved on its own.

**Main risk now: checking.** 12 hairstyles × 8 faces × 8 robes per gender is 768 combinations before colours and extras. A contact-sheet tool must show every hair with every face and every hair with every robe.

The hero starts at 15–16: creation portraits stay fully clothed and non-sexual, and are never used in adult scenes.

## Ink-wash world test (2026-12-23, 0 Buzz): set aside by you
Sheets `DESIGN/shots/style-test/ink_world_town.jpg` (old on top, new below) and `ink_world_event.jpg` (old left, new right). Idea: the people stay in style C, the world around them becomes ink wash. **Style C is still the locked style and nothing in the game has changed.**

- Made from the game's own buildings, stalls, city picture and portrait parts, with a shader for muted colour, broken ink lines, mist and paper. The layout is new: buildings overlap in three depths. Willow, pine and the small townspeople are drawn in code as stand-ins.
- Not solved by this: portraits only face forward, so people cannot look at each other. That needs new art.
- Not tested: speed in the game, clicking, menus on top, night, other towns, text sizes.
- The throwaway scripts are in `ink_world_src/`. They are not part of the game.
