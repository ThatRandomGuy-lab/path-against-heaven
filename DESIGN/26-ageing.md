# 26 · Looks change with age (L2, part 2)

State: **decided with you 2026-12-22, built the same day.** Follows character creation (`DESIGN/25`). A whole life on one page: `DESIGN/shots/kit/ageing_male_l2.jpg`, `ageing_female_l2.jpg`.

## Your decisions
| Topic | Decision |
|---|---|
| Why | No sudden new face at 18: appearance changes as the character ages |
| What drives it | The share of the lifespan that is used up, not the years |
| Breakthrough | A longer lifespan makes you look younger again, never younger than a young adult |
| Stages | Young adult, mature, middle-aged, old. Every face has its own four. Up to 140 Buzz with repaints |
| 15 to 18 | Height, shoulders and build grow bit by bit |

## The one fixed step
Before 18 the face is always a plain youth face; from 18 it is always a clearly adult one. The two are never blended, at any age. Waist, hips and bust stay closed until 18. The step at 18 is kept small in other ways: the body has already grown, and each face has its own youth version, so it is the same person.

## The four adult looks
Between two looks the picture fades slowly from one to the next, so there is no day on which the face changes.

| Look | Share of lifespan | Mortal (80) | Qi Condensation (120) | Foundation (250) | Core Formation (500) |
|---|---|---|---|---|---|
| Young adult | from 18 to 22% | to 18 | to 26 | to 55 | to 110 |
| Mature | 38% | 30 | 46 | 95 | 190 |
| Middle-aged | 54% | 43 | 65 | 135 | 270 |
| Old | 78% | 62 | 94 | 195 | 390 |

- **Hair** turns grey from 48% to 85%.
- **Body** grows thinner and bends from 70% on, as before.
- A breakthrough changes the lifespan, so the share drops and the look goes back by itself. Nothing extra is stored in the save.

## 15 to 18
Height, shoulders, weight and muscle start a little below your sliders at 15 and reach them at 18, a tiny step at a time. A youth's limits (70%) still hold.

## Who ages
You and everybody made from the people kit (the ten villagers, later all others). The 12 painted main characters keep their portraits until they move to the kit.

## Art
| | Pictures | Buzz |
|---|---|---|
| Test: one man, one woman | 5 | 20 |
| Mature, middle-aged, old for the other faces | 19 | 76 |
| Youth version for the 4 faces without one | 4 | 16 |
| Repaints: three middle-aged women (now painted from their mature look, so they can only get older) and one old woman's mouth | 4 | 16 |
| **Total** | 32 | **128 of 140** |

Each older picture is painted over the young adult one, so it stays the same person and the lines meet when it fades. Tools: `tools/portrait_parts/age_guides.py`, `age_cut.py`. File names: `face_<id>_mature`, `_middle`, `_old`, `_youth`, each with `_iris`.

## Done when
1. No age between 15 and death shows a jump, apart from the one step at 18.
2. A test walks both genders and all faces through whole lives: under 18 only youth faces, from 18 never one.
3. A breakthrough makes an older face younger, never below young adult.
4. Creation offers all faces, each with its own youth version.
5. Creation, page, town, events and fights show the same age.

## As built
| What | Where |
|---|---|
| Which look at which age, the fade, grey hair, growing up | `PersonLook.stage()`, `faces()`, `hair_colour()`, `figure()` |
| Clothes and hairstyle of the fighter | `Looks.fighter()`, `Looks.dressed()`: village clothes until you join a sect, then its robe |
| Whole lives, step by step | `tests/test_age.gd` (8 faces, 5 lifespans, 2,000 steps each) |
| The sheets | `tests/render_age.gd` (`WHO=male` or `female`) |

- The biggest step anywhere after 18 is 4% of a fade, too small to see.
- At 18 a woman's fighter changes from the youth figure to the adult one. The man's figure is the same one all his life and only grows.
- The painted eyebrows of old men and women are grey; between middle-aged and old they fade along.
- The shared old face from `DESIGN/22` is no longer used in the game.
