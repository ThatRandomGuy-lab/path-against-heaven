# 27 · Your five notes on build 4

State: **decided with you 2026-12-22, built the same day** (playtest build 5). Pictures: `DESIGN/shots/kit/scenes_27.jpg`, `people_27.jpg`.

## Your notes and decisions
| # | Note | Decision | State |
|---|---|---|---|
| 1 | No portrait on the Name page | A landscape stands in the frame; your face first appears on the Look page | ✅ |
| 2 | A mutated root should count at the sect examination | By rarity (table below) | ✅ |
| 3 | Some art is not polished yet | Kit parts cleaned: collars, hair tufts, ears, jaw lines | ✅ |
| 4 | Elders and sect people from mix-and-match art, in all events and plotlines | The 12 named people get parts of their own; everybody else is mixed. Event pictures are an empty place with the people and you in front | ✅ |
| 5 | Next phase | Qinghe City first; starts with its own question round | ⬜ |

Later the same day (you): "recreate place using mix and match". So wrong or missing places are built from pictures we already have. No Buzz.

## Mutated roots at the examination
| Root | Rarity | Rank | Gift |
|---|---|---|---|
| Fused (illusion, lightning, ice, wind, poison, magma, gravity) | rare | One step higher than the number of elements gives | As for one element fewer |
| Dark, light, space, time | very rare | Always inner disciple; an elder speaks up | The best one |
| Chaos | legendary | Always inner disciple; the head of the sect comes to look | The best one |

- After a lost test you drop one rank, as before. A mutated root is never sent home for losing.
- The mutation can be hidden at the stone, like the number of elements. Then the sect treats you as a plain root.
- Other sects and the hunters can still find out later, as with every hidden root.

## People from parts
- **The twelve** keep what makes them known: their own hair, robe, beard or mark (Old Liu's straw knot and red nose, Fang Ji's black cap, Ku Rong's crown of thorns, Granny Mei's bone needle). These parts never turn up on anybody else.
- **New parts for everybody:** servant, inner disciple and elder robes in each sect's colours, four beards (from 24 or 30 years on), veil, mask and eye patch.
- **They grow old like you.** Elders with a long lifespan stay the same for decades; Old Liu does not. Nobody in this list is ever drawn younger than 18.
- The hero stands beside them with the current face, hair and robe.
- Foes with a name show their kit face in the fight as well.
- The 12 single paintings are gone from the game. They stay in the project history.

## Places by mix and match
A place is: **one base picture + pieces + light.** All of it is text in `project/data/places.json`, so a new place costs nothing.

| Part | What it does |
|---|---|
| Base picture | 31 empty places in `project/art/events/ev_*.jpg`; can be mirrored |
| Pieces | Arch, lantern, baskets, candle, banner, cage (`project/art/pieces/`), at any spot and size |
| Colour | Turn the hue, more or less colour, a tint, brighter or darker: a green jade hall becomes a red one |
| Light | The same light falls on the people in front, so they belong there |

45 places are defined, and 34 events have a cast list. A cast line says who stands there: gender, age, sect, rank, face, hair, beard, mark. "The sect here" and "my sect" are filled in while you play.

Pictures without people, beasts and monsters stay as they were.

## Tools
| Tool | Job |
|---|---|
| `tools/portrait_parts/kit_cut3.py` | Cuts the own hair, robes and beards |
| `tools/portrait_parts/kit_marks.py` | Veil, mask, patch, red nose, claw scars |
| `tools/portrait_parts/kit_ears.py` | One clean pair of ears and a smooth jaw line for the women's faces; run after `kit_cut`, `kit_cut2`, `age_cut` |
| `tools/event_places.py` | Makes the places and the pieces |
| `project/tests/render_scenes.gd` | Draws every event scene, to look at them all at once |

## Checked by tests
Every event scene finds its place and its people; nobody is drawn under 18 except a hero who is; own parts stay with their owner; ranks and gifts for every kind of root (`test_scenes`, `test_people`, `test_look`, `test_exams`).
