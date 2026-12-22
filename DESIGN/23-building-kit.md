# 23 Building kit (L1.5 and L1.6)
Buildings are put together from painted parts, like people. Picture: `DESIGN/shots/kit/buildings.jpg`.

## How it works
- Every building is painted **straight from the front**, with no slant. That way any wall piece fits next to any other.
- A house is cut at its posts into pieces of one width (176 px). A building is a list of wall pieces, a roof set and small extras.
- The painter follows a drawn guide (`tools/building_parts/guide_house.py`, `guide_pass2.py`). The plan said grey 3D shapes; for a flat front view a drawing does the same job.
- `tools/building_parts/cut.py` cuts the paintings. `project/scripts/core/building.gd` puts them together and knows the ground nobody can walk on.

| Set | Parts |
|---|---|
| Tile house, thatch house (each) | wall: plain ×2, window ×2, door, two ends; roof: left, right, three middles |
| Small pieces | gate, fence, lantern, shop sign (blank), well, barrel, bench, crate |

| Building | Walls | Roof | Width |
|---|---|---|---|
| Home | clay | thatch | 3 |
| Shop | plaster | tile | 3 |
| Tavern | plaster | tile, two floors | 5 and 3 |
| Clinic | clay | tile | 4 |
| Village gate | one piece | tile | – |

## Known
- The basket came out as a plank and is left out. The barrels came out red and are recoloured in code.
- The gate is plainer than the houses.
- The shop sign hides part of a window, and signs are blank: names are written by the game later.
- The well and the fence are cut out but not placed yet.
- Every tile roof is the same blue. Other sets (sect halls, city, palace) are priced in L3.
