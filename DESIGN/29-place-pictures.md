# 29 · A picture for every place (L3.2)

State: **done 2026-12-22 (you: "recreate place using mix and match").** Sheet: `DESIGN/shots/kit/places.jpg`. Cost: **0 Buzz**.

## What changed
Before, places of the same kind shared one old painting: all three sects showed the same picture, and so did every hunting ground. Now each of the 23 places on the map has its own, made from the same building kit as Willow Ferry and Qinghe City, and the Willow Woods have one too. It is shown on the place's own page, behind it, on the "choose your home" map, and in events that have no scene of their own.

| Region | Places and what you see |
|---|---|
| Qinghe Kingdom | **Qingxu Sect** (blue roofs, herb terraces, pines), Qinghe City, Willow Ferry, **Iron-Tusk Hills** (ochre hills, stone tusks), **Qinghe Outskirts** (a hut by the rice fields), **Ancient Shrine** (grey stone and moss) |
| Baishou Forest | **Forest Edge**, **Hunters' Camp** (lodge, tents, fire, hides), **Spirit Spring** (glowing pool), **Deep Forest** (huge trunks, small lights) |
| Yunmu Mountains | **Xuanji Sect** (jade walls, gold roofs, peaks in cloud), **Beast Garden** (walled valley in blossom), **Cloudmist Town** (mist, a hall on the peak above), **Rockfall Ravine**, **Thundercloud Cliffs**, **Hermit's Peak** (old pine, Go board), **Fallen Immortal's Cave Abode** (the glowing seal) |
| Xuezhao Marsh | **Xuesha Sect** (dark red stone, black roofs, blood moon), **Blood Pens**, **Puppet Village** (poor huts at dusk), **Mistvenom Marsh**, **Blood Altar** |
| Wanbao | **Wanbao City** (night, lanterns, towers) |

## How it is made
1. `tests/render_plans.gd` draws every building plan (`scripts/core/building.gd`) as a cut-out.
2. `tools/places/pictures.py <place>` puts a picture together: sky, hills or stone pillars, mist, drawn trees and rocks, a painted ground in new colours, the buildings, and one light over everything. Lamps and windows glow at night.
3. A new place = one short function in that file. `test_town` fails when a place on the map has no picture or shares one.

Houses stand at the same heights as in the clickable towns, so any of these places can become clickable later without a new picture.

## Kept and dropped
- The eleven older paintings had more detail but another style than the people and towns. They are out of the game and stay in the git history (commit `31b2c7e`, `project/art/backdrops/`) if you want one back.
- Event scenes keep their painted places (`DESIGN/27`).

## Fixed on the way
- Long place names take two lines with large text.
- The campfire traveller (Lan Qiu or Shen Ye) can now be seen.
- Four lines began with a stray space after the quotation mark.
