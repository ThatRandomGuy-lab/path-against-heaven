# 25 · Your own look (L2, part 1)

State: **decided with you 2026-12-22, built on branch `l2-creation`** (see "As built").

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

## As built
| What | Where |
|---|---|
| The rules: what may be set at which age, and what counts as painted | `PersonLook.put()`, `read()`, `choices()`, `tidy()` |
| The hero's look | `Cultivator.look`, `person()`, `set_look()`; shown through `Looks.hero()` and `Looks.layers()` |
| Look page | `scripts/ui/look_page.gd`; fighter in a frame: `person_figure.gd` |
| Coming-of-age page | `scripts/ui/coming_of_age.gd`, `Life.coming_of_age()` |
| Test, pictures | `tests/test_look.gd`; `render_screens.gd` with `ONLY=create` or `ONLY=age` |

**Choices made while building**
- The four groups are tabs, so the page needs no scrolling at the largest text. Each tab has its padlock beside it.
- The look has its own dice. Rolling a new look never changes root or talents, and the other way round.
- "At home" means a place with a cave or room of your own. The coming-of-age page has "Done" (once you moved a slider) and "Keep as it is" (takes every change back).
- In a town your portrait is in the top left corner; a click opens your page. In events it is in the corner of the picture. The equipment tab shows your own fighter.
- You wear your own clothes until you have a rank with a robe. A guest elder and a wanderer keep their own.
- The hero has no beard, marks or jewels; none are painted.
- Damaged or edited looks in a save are cleaned when loaded. If nothing usable is left, the life gets a random look, always the same one.
- Old lives stay listed on the title screen and in the save slots. If you start a new life in such a slot, the old file is renamed `life1_old1.json`, not deleted.

**For event writers.** `look_set("hair_colour", "ffffff")` returns false when refused; `look("hair_colour")` reads. Parts: hair, face, beard, mark, jewel (an id), hair_colour, eye_colour, cloth_colour, skin (0 to 1), and the body sliders (-1 to 1). In `# cond:` tags `look(...)` works in the game, but the word is still missing in `COND_NAMES` of `tools/inkc/ink_build.js`.

**Open**
- On this branch the fighter always has a ponytail and the same clothes, whatever hairstyle you chose. The figure art for that is on `main`; after the merge it needs the hairstyle and robe from `PersonLook.figure()`.
