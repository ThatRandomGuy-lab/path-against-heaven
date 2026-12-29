# 62 · Refined parts (art pass, 2026-12)

The user made Claude temporary art director, with free use of the local ComfyUI, to repaint the kit as finer parts for 1080p.
Status: **in the game, committed as `c34e759` on `ai/phase-1-baseline`, not merged.** Paused by the owner on 2026-12-28. Checked by eye on 2026-12-29; small faults to repaint are listed at the end of `DESIGN/61`.

## Rules of this pass
| Rule | Why |
|---|---|
| Parts only, never whole pictures | The user's rule of 2026-12-23 |
| New parts have twice the pixels of the kit (portrait 1248×1824 for a 624×912 frame) | Sharp at 1080p; `rects` in `faces.json` stay in 624×912 |
| Adult faces follow the mature look of the user's two sheets | "I like mature vibe art" |
| Youth faces are the old ones; an adult face is never shown before 18 | Hard content rule |
| Clothes take designs from the user's costume photos, never the models' faces | Real people |
| Every set is looked at for plain or generic pieces, and those are painted again | The user's request |

## What is in
| Set | Contents |
|---|---|
| Faces | 7 men and 8 women, each in 4 adult ages. Noble, sly, rough and sharp women keep their own eyes, nose and mouth on an older head |
| Hair and robes | New styles and 21 painted robes. Robes marked `"cut": true` in `parts.json` are drawn in their painted colours; `cloth` is the colour of the small fighter |
| Fighting art | 57 swords, sabers and spears, 38 fists and palms |
| Fighters | Five outfits for each gender (sect, noble, demon, warrior, wander) in `art/rigs/<rig>/outfits/`; `"fight"` in `parts.json` ties a robe to one. The far arm has its own picture |
| Beasts | Wolf, boar, ape and hawk; a silver copy for the Silvermane Wolf King (`rigs/wolf_king`) |
| Icons | Forms, skills and talents |
| Places | New skies, ranges, floors, walls and props; recipes made by `tools/hd_parts/places_hd.py` |
| Buildings | New wall and roof sets in `art/buildings/parts.json` |

## Decisions
- `"own": true` still means "belongs to one named person". The new flag for a robe with its own painted colours is `"cut"`.
- Skulls are trimmed to the kit's outline above the ears (`skull.py`), so every old hairstyle still fits.
- Between two ages only the skin fades; eyes, brows and mouth come from one face, so they never look double.
- Measured against the mature sheet, three things were off. Heads are now drawn at 95% width (`PersonLook.SLIM`) and hairlines come down 24 rows (`tools/hd_parts/ripen.py`, also for the older hairstyles). Widening the jaws was tried and scrapped by the user.
- Adult faces are cut whole from the two sheets: `true_heads.py` (men) keeps the face's own outline and only fills in skull, ears and neck; `true_women.py` makes the women out of the same faces (slim jaw, thin brows, no frown, small nose, full lips). Both write take 10 for `faces.py`.
- Hair comes from the sheet too (`ref_hair.py`): seven styles whole, and its cap for 22 men's and 16 women's styles; the old bun, crown, tail or braid stays on top. Ears and cheek line are the sheet's (`true_heads.ears`). An iris shows a brighter tone of its colour, not a paler one (`PersonLook.iris_colour`). Order: `true_heads.py`, `true_women.py`, `faces.py`, `eye_scraps.py`, then `install.py people old_hair ref_hair collars mipmaps`.
- The women share their source faces, so each has a shape of her own: `true_women.SHAPE` (jaw, chin, eyes, brows, nose). The jaw is changed inside `true_heads.head` (`JAW`), so the neck stays straight.
- Fingers and spells: paint (`sets.py`, `spell_again.py`), cut (`set_cut.py`), finish (`spell_mix.py`), `install.py arts`. A painting faces right with its top up; the game turns it.
- Fight floors: `arena_ground.py` draws an even guide (a free painting puts one big object in the middle), `arena.py paint` paints over it, `arena_cut.py` makes it repeat without a seam. Which floor, props and light a region has: `GROUND_LOOK` in `combat_world.gd`. Platforms: `ring` (sect, death, storm).
- Fight props: `arena_mix.py` builds them from parts in `art/scene` and `art/fx/gen`. A prop picture may be finer than its `size` in `props.json`; the game scales it.
- The hair throws a shadow on the skin (`face_part.gdshader`). In scenes `PersonPortrait.stand()` turns the head a little, lights it from the middle of the picture and adds a soft shadow (`standing.gdshader`).
- Inner disciples wear a painted robe of their sect (`Looks.INNER`); servants, outer disciples and elders keep theirs.
- Installed parts are imported with mipmaps, so that they stay smooth when drawn small.
- `test_age` and `test_parts` were written for 4 faces and 10 robes. They now accept more, and a face without its own youth picture grows up from another one.

## How to make more
Scripts are in `tools/hd_parts/`; paintings go to `art/raw/hd1/` (not in git).
1. Paint, look, set failures aside in `rejected/`, cut.
2. `python tools/hd_parts/install.py people icons arts scene buildings`, `rigs.py`, then `places_hd.py install`.
3. `godot --headless --import`, `install.py mipmaps`, import again.
4. `bash tools/run_tests.sh`, then look at the render scripts.

## Not made yet
- Props that failed: jade pool, ginkgo, demon throne, Naihe bridge, dragon pillar, immortal gate, jade slips, spirit spring, spirit crystals.
- Items, menu art, world map.
- Eight more beasts are painted and cut, but the game has no such enemies yet (fox, tiger, bear, hound, qilin, ox, crane, phoenix).
