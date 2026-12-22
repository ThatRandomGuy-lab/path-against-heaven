# 18 · Art style change: 2D manhua (draft, 2026-12-22)

State: **style test done, waiting for your pick.** Nothing in the game changes until this doc is approved.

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

## Mix and match: how it has to work *proposed*
Separately generated parts do not line up. Instead: one base head and body per gender, drawn straight on; each hair, robe and face is **painted over that same base**, then cut out. Pilot first: 1 gender, 3 hairs, 3 eye sets, 2 robes. If the pilot looks patchy, fall back to finished portraits with colour choices.
The hero starts at 15–16: creation portraits stay fully clothed and non-sexual, and are never used in adult scenes.

## Open
1. Which style: A, B, C, or C with B for villains and big moments?
2. The order and Buzz cost of the full redo: planned after the pick and the parts pilot.
