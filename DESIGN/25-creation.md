# 25 · Your own look (L2, part 1)

State: **decided with you 2026-12-22, being built.** The executor builds the code, the orchestrator paints and reviews.

## Your decisions
| Topic | Decision |
|---|---|
| How | Choose parts, move sliders, or press Random. Portrait and fighter change at once |
| Before 18 | Youth faces from the kit (2 per gender), plain and fully clothed |
| Changing it later | Not by hand. Events and other things in the game can change it |
| Old saves | Start fresh with this build |

**Body sliders by age (hard rule, checked in code).** You asked for all sliders from the start. Waist, hips and bust stay closed until 18, because the hero is a minor before that. Instead: **muscle** opens in creation with height, shoulders and weight; the other three open once on the coming-of-age page.

## What you see
**Creation, a new page "Look" after "Name".** Left: the portrait and the fighter, turning left and right, both dressed. Right:
| Group | Choices |
|---|---|
| Hair | every painted hairstyle of your gender, as small pictures; colour swatches |
| Face | every painted face that has a youth version, as small pictures; skin tone slider; eye colour swatches |
| Clothes | cloth colour of your own robe (a sect robe replaces it later) |
| Body | height, shoulders, weight, muscle (a youth's limits); buttons slim, normal, strong, heavy |
| Random | a whole new look; a small lock per group keeps that group |

The gender choice stays on "Name". A new gender rolls a new look. Only painted parts are offered.

**Coming of age.** At the first moment at home after you turn 18, a page opens once: your adult portrait, and the sliders waist and hips, for women bust. "Keep as it is" closes it. The hair, face, colours and your four first sliders stay. Clothed, no romance or scene on this page. If you are away or in seclusion it waits.

**Everywhere else.** The hero's portrait (page, town, character screen, events, fights) and fighter use the look, in the robe of sect and rank. Age shows as in `DESIGN/22`.

**Events.** Ink gets `look_set(part, value)` and a condition to read it, for example hair colour to "ffffff" after a tribulation. It refuses unknown or unpainted parts, and body sliders that are not open at that age. No new event texts in this step.

## Data
`Cultivator.look` = one PersonLook description, saved. Save version goes up; older saves are listed as "from an older version" and cannot be continued, with a clear message, never a crash. They are not deleted.

## Who owns which files
| Orchestrator (art) | Executor (code) |
|---|---|
| `project/art/**`, `project/data/parts.json`, `art/**`, `tools/**`, `scripts/core/building.gd`, `town.gd`, `town_view.gd`, `DESIGN/shots/**` | everything else this page needs, on branch `l2-creation` |

**File names for new art** (frames 624×912, same layers as today):
- Youth faces: `art/people/<gender>/face_<id>_youth.png` and `face_<id>_youth_iris.png`, for man calm, rough; woman calm, proud. Until they exist the code shows today's youth portrait.
- A face without a youth version is not offered in creation.
- New hair and faces only need a file and `"painted": true` in `parts.json`; the code must pick them up without a change.

## Done when
1. A new life can be made with parts, sliders and Random at all three text sizes and on wide windows.
2. A test proves: under 18 no waist, hips, bust or adult face in any path (creation, random, Ink, save file, old data); the coming-of-age page comes once, at 18, not before.
3. The same person appears in creation, page, town, events and fights, before and after 18, and after save and load.
4. Old saves are refused politely.
5. All suites pass; `DESIGN/22` is updated.
