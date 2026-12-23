# 43 · One look (milestone V)

**Status:** planned, not started. You chose the look on 2026-12-23 ("yeah i like picture row 1", "look nice, put this changing art into upcoming plan").

## 1. The goal
The game has three art styles today: the story scenes and the title (rich colour, strong light, deep backgrounds), the fights (pale paper, black ink trees) and the place pictures (flat and simple). **Everything gets the look of the story scenes and the title.**

Pictures in `DESIGN/samples/43-one-look/`: `three_styles.jpg` (the three styles), `places_before_after.jpg`, `mainpage_before_after.jpg`, `arena_before_after.jpg`.

## 2. Rules
0. **Chinese, not Japanese and not Nordic** (`DESIGN/58` §2). The Xuanji sample uses a hall that is a Japanese shrine: do not copy it.
1. **Mix and match only.** Every picture is put together from parts (`project/art/scene`). A new painting may only become a new part. Buzz: first try without; if a part is missing, the price is shown first and it stays inside the limit you gave.
2. **Same light everywhere:** one clear light source, dark frame in front, haze in the distance, a little colour in the shadows.
3. **Things move:** leaves, mist, clouds, rain, lightning, embers. The setting for moving pictures turns this off.
4. **The rules of the fights do not change** through the look. The closer camera is the one exception and is tested by itself (§4).
5. Text must stay readable on every picture, at all three text sizes and on wide screens.

## 3. Order of work
| Step | What | Size | Needs |
|---|---|---|---|
| **V1** | **Main page:** full picture, slim panels, gold for the main action. Character, journal and "Cultivate" take over what leaves the page | M | – |
| **V2** | **Place pictures:** 21 of the 23 places of the map (3 exist as samples); Willow Ferry and Qinghe City come in V5 | L | V1 |
| **V3** | **Fight arenas:** forest (finish the sample), hills, ravine, marsh, cliffs, blood pens, beast garden, duel ground, three secret realms; a dark storm sky for the tribulation | L | – |
| **V4** | **Fight display and signs:** wood and dark panels instead of grey boxes; the ink circle and the black word signs become glowing Qi; companions no longer look alike | M | V3 |
| **V5** | **Willow Ferry and Qinghe City:** richer roofs and walls, evening and night, rain and snow, smoke, a few standing people | L | V2 |
| **V6** | **Small pages:** portrait background of the place you are in, equipment figure in the same clothes as the portrait, item cards in shops, quiet and gold buttons everywhere | M | V1 |
| **V7** | **Small faults:** title still says "greybox build" and shows key help; "Show Qi" covers the place name on the map, labels overlap; opening text runs over the moon; fighters get squeezed thin in some moments | S | – |
| **V8** | Tests, speed check, before-and-after sheets, Windows build for you | S | all |

V7 is small and can be done first. After V1 and V2, and again after V3, you get pictures to judge before I go on.

## 4. What has to be tested
- **Speed.** Not measured on a normal graphics card yet. In the slow test machine the old and the new forest ran about the same. You will be asked to look at the frame rate in the build.
- **Closer camera** (1.0 instead of 0.72 in hunts): enemies come into view later. Check ambushes and beast kings; if it is unfair, 0.85.
- **Red warning circles** must stay clear on green, brown and dark ground.
- **Size of the download:** pictures are built from parts at run time (as `place_view.gd` does), not saved as big files.

## 5. How the samples were made
- Places: `python3 DESIGN/samples/43-one-look/scenes.py` writes the three pictures to `art/raw/one_look` (`make.py` is the small composer). In the game they become recipes in `project/data/places.json`.
- Main page: `main_page_sample.gd.txt`, only a drawing: buttons do nothing, the blue bar and "3 cultivators" are example values.
- Arena: `arena.patch` for the project plus the files in `arena/` (ground shader, tree shader, light, grass, list of props). Made for commit `fc14a3c`; switched on by the variable `DH=1`. It is a sample, to be built properly. The six prop pictures are cut from `obj_tree_broad`, `obj_tree_pine`, `obj_rock`, `obj_crag`, `obj_reeds`, `obj_herb` to the heights in `arena/props.json`.

## 6. Effect on other milestones
- **L7** builds more clickable towns and sects. Its half-finished pictures (Qingxu Sect, Hunters' Camp) are in the flat style, so V1 and V2 come **before** L7 goes on. Otherwise they would be made twice.
- **L8** had "last old art": that part moves here.
- Playtest build 7 does not wait for this. It shows the old look.
