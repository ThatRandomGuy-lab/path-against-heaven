# 24 · Towns you click (L1.7–L1.10)

State: **built 2026-12-22, Willow Ferry is the first one.** Pictures: `DESIGN/shots/kit/town.jpg`.

## What you see
One picture of the town. A building lights up with its name under the mouse; a click opens its menu, with the person who runs it beside it. The strip on top shows date, age, realm, money and injury. Buttons below: Cultivate & tasks (the old page with everything about you), People, Character, Journal, Settings, World map, Save & menu. Anything special today (a letter, a task, the peddler) appears as a button at the top right.

| Place | Menu |
|---|---|
| Shop | Buy and sell. Dearer than the city (×1.15) and pays less (×0.9) |
| The Moored Boat (tavern) | Wine and rumours for 3 spirit stones; a bed to rest |
| Clinic | Treatment: 8 spirit stones + 1 per 3 days of injury, 45 at most, 3 days in bed, healed. Also healing and vitality pills |
| Village homes | Who is at home; your own room if you live here |
| Village gate | World map, or the footpath into the willow woods |
| Ferry landing | World map; the ferry pilot and the fisher work here |
| Willow woods (wild place) | Boar tracks: a fight in the arena, new tracks after 60 days |

Looking around and talking cost no time. After a Xuesha raid the houses are black for a year, and shop and tavern are shut. The clinic stays open.

## The ten people
Shopkeeper, tavern keeper, village doctor, village head, ferry pilot, fisher, farmer, weaver, gate guard, herb gatherer.
- Name, gender, look, age and nature (kind, gruff, nosy, shy, merry, proud) come from dice of their own, so every life has its own ten and nothing else in the game changes.
- All are adults (23 or older when they first appear).
- The first three are always at work. The other seven are somewhere else on 2 to 6 days out of 10.
- They grow old and die between 68 and 90. A new adult takes over the work, and tells you if you knew the one before.
- For now they only talk: a greeting in their own way, a line about their work, and what worries the village (beast tide, raid, fire). Goals, memory and friendship come with L4.

## For the next town
1. Paint its ground without buildings (`tools/building_parts/guide_town.py` draws the guide), 1920×1080 in `project/art/towns/`.
2. Add it to `Town.TOWNS`: picture, spots (building, x, ground y, size), names, wild place.
3. Give the place a market in `WorldMap.MARKETS`.

Code: `scripts/core/town.gd` (data, people, clinic), `scripts/ui/town_view.gd` (the picture), menus in `scenes/residence.gd`. Checks: `tests/test_town.gd`, screens group `town`.
