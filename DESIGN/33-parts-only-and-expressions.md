# 33 · Everything from parts, and faces that change

**Status:** ordered by you on 2026-12-23: "i want all art, cg and image is from mix and match creation not from new image generation. you can create new image but it need to turn into mix and match part. also i want all characters to have ever changing expression based and situation."

## 1. The rule
**No picture in the game is one whole painting.** A newly painted image is raw material only: it is cut into parts, and the game puts every scene together from parts. A part must be usable in at least two scenes (a statue or the gem may be special, but the sky, the floor and the light around it are not).

Not affected: item and skill icons (each one is a single part already), the parchment and frames of the menus, ground textures, fight effects.

## 2. Scene kit
### Parts, in `project/art/scene/`
| Kind | What it is | See-through |
|---|---|---|
| `sky_*` | a whole sky: night, dawn, day, dusk, storm, blood red, snow, torn | no |
| `far_*` | far things that stand on the horizon: mountain ranges, forest line, city roofs, sea of clouds, water | top |
| `ground_*` | the floor from the horizon to the front: stone terrace, path, grass, snow, marsh, wooden floor, cave floor, tiles, street, water | top |
| `wall_*` | the back wall of a room: wood, stone hall, cave, palace, cell, shelves, window | no, or windows |
| `obj_*` | one thing: pillar, lantern, table, altar, statue, throne, gate, pavilion, pagoda, hut, tree, rock, stele, cart, boat, cage, bed mat, screen, fire bowl, banner, gem, cups, lamp, straw doll … | around it |
| `fx_*` | light and air: flame, smoke, mist, rays, moon glow, sparks, snow, embers, lightning | yes, some are added as light |

### A scene, in `project/data/places.json`
```json
"sc_tianhen_top": {"light": [0.7, 0.8, 1.0], "layers": [
  {"p": "sky_night"}, {"p": "fx_sky_crack", "at": [340, 300], "add": true, "move": "pulse"},
  {"p": "far_peaks", "at": [340, 640], "s": 1.0, "grade": {"light": 0.6}},
  {"p": "ground_terrace", "at": [340, 994]}, {"p": "obj_pillar_man", "at": [340, 900], "s": 0.8}]}
```
`at` = middle of the lower edge in a picture of 680 × 994 (portrait) or 1920 × 1080 (`"wide": true`). `s` size, `flip`, `a` see-through, `grade` (turn, sat, tint, light: exists), `add` = light, `move` = `drift` (clouds, mist), `flicker` (flames), `sway` (banners, lanterns, trees), `pulse` (gem, magic), `rise` (smoke, embers, sparks), `fall` (snow, leaves), `twinkle` (stars). People stand in front, as today.

Scenes are alive: slow, small movements. A setting turns them off.

### What is replaced
All `ev_*`, `sc_*`, `op_*` pictures, the title and creation backgrounds, the two notice boards and the cards. The town and map places are mixed already; they move over to the richer parts later, place by place.

### Built (scene kit)
164 parts in `project/art/scene/`, 100 places in `project/data/places.json`, 381 Buzz. Sheets: `DESIGN/shots/scenekit_1.jpg` to `_8.jpg`.

| To do this | Use |
|---|---|
| Add a scene | A recipe in `places.json` (all keys of a layer: head of `scripts/ui/place_view.gd`). Then `python3 tools/scene_kit/edges.py`, `test_scene_kit`, and look: `tests/render_kit.gd -- <folder> [folk] <name>` |
| Play an event somewhere else | `"scenes": {"event": "place"}` in the same file |
| Show a place in a menu | `PlaceView.named("place", size, focus)` |
| Stop the movement | `PlaceView.set_moving(false, get_tree())` |
| Cut or draw a part again | `tools/scene_kit/cut.py` (list: `cuts.json`), `fx.py` (light and air), `drawn.py`. New part files: run the import, set `mipmaps/generate=true` in their `.import`, import again |

## 3. Faces
All painted faces of one gender have brows, eyes and mouth in the same places. So every face is split once by a tool:

| Part | What the game does with it |
|---|---|
| `skin` | the face without brows, eyes and mouth |
| `brow` | each brow turns and moves: angry, worried, surprised, one raised |
| `eye` (lids, lashes, white) and `iris` | the upper lid slides over the eye: narrowed, tired, closed; or opens wide. Everybody blinks |
| `mouth` | corners go up or down, left or right; for open mouths a painted part takes its place |
| extra | tears, welling eyes, sweat drop, blush, anger vein, dark brow shadow, pale skin, blood at the mouth |

Works for every face, every age, both genders, and everybody made from parts: you, the 12, the villagers, foes, event people.

### Moods
calm · smile · joy · laugh · sad · weep · angry · rage · cold · proud · fear · shock · pain · tired · shame · think · suspicious · resolve · dead calm (Ning Yu)

### Who decides the mood
1. **Events:** every paragraph has a mood for everybody in the picture. `tools/inkc/moods.py` reads the text ("fear appears in his eyes") and writes `project/data/moods.json`; a tag `# mood: who=mood` in the Ink file wins over it. The face changes when the paragraph appears.
2. **Talk, shops, people:** from what they say and from what they think of you.
3. **Your own face:** wounds, a full bar, a breakthrough, old age, the last fight.
4. **Fights:** the faces of you and your foe follow health, hits, the ultimate and the end.
5. **Always:** blinking, small glances, a slow breath.

Text comes paragraph by paragraph (click, space or "Read on"), so the face goes with the words. A setting shows whole pages instead.

## 4. Costs
Raw images for parts come out of the 6,000 Buzz. Scene kit: at most 500. Open mouths and extras: at most 60.
