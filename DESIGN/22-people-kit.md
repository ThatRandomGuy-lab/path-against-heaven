# 22 · The people kit (L1.1, L1.3)

Every person is a short description. The fight figure and the portrait are both built from it, so they always match. Code: `project/scripts/core/person_look.gd` (parts), `body_shape.gd` (bodies); list: `project/data/parts.json`; test: `test_parts.gd`; sheets: `tests/render_bodies.gd` → `DESIGN/shots/kit/`. Your own look (creation, coming of age, saves): `DESIGN/25`, test `test_look.gd`.

## Slots
| Slot | Count per gender | On the figure | In the portrait |
|---|---|---|---|
| Body | sliders | all 16 pieces, stretched | neck and shoulders |
| Hair | 12 | head, back hair | front and back layer |
| Robe | 8 | the other 14 pieces | robe layer |
| Face | 8, each as youth, adult and old | too small to see | face layer |
| Eyes | 8 | – | eye layer |
| Beard (men, from 18) | 4 | – | beard layer |
| Marks | 5 | – | marks layer |
| Jewellery | 4 | – | top layer |
| Own parts | the 12 special people | when large enough | top layer |

Hair, eye, skin and robe colours change in code. Paint robes teal, hair solid blue (`DESIGN/18`).

## Bodies
One painted body is stretched row by row in the shader, so no body costs Buzz and every robe fits. Three painted bodies stay the source: man, woman, young woman.

| | |
|---|---|
| Shapes | slim, normal, strong, heavy, old |
| Sliders before 18 | height, shoulders, weight, muscle, up to 70% |
| Sliders from 18 | also waist, hips; for women bust |
| Male youth | the man's body, narrower and shorter until 18 |
| Age | follows the share of the **lifespan** (`DESIGN/26`): the face ages in slow fades, hair greys from 48%, the body thins and bends in the last 30%. A 200-year-old elder with 500 years to live still looks young |

Checked: 1,200 random bodies keep every joint in its socket; 2,000 random people have only parts that exist, and nobody under 18 has an adult body, face or beard.

**Known:** when a very heavy person is hit hard, a small corner shows at the belt. Dash afterimages keep the normal body width.

**In the game:** the ten villagers of Willow Ferry (L1.10) and the hero (L2): creation, home page, town, character screen, events and fights. Other fighters still use the F1 figures.

**The body is looks only.** A tall or heavy hero is hit in the same place and moves the same as before.

**The fighter's hair and clothes** have one painted version per figure. The portrait shows the chosen hairstyle, the fighter only its colour. The robe colour is the sect's, or your own cloth.

## Portraits (L1.2 and L1.4)
Pictures: `DESIGN/shots/kit/portraits_36.jpg` (all combinations), `portraits_game.jpg` (as the game draws them).

| | Man | Woman |
|---|---|---|
| Hair | topknot, half-up, long and loose, high ponytail, wild, short | high bun, long and loose, side braid, high ponytail, half-up bun, wavy |
| Face | calm, rough, sharp, gentle, old | calm, proud, gentle, plain, old |
| Youth face | calm, rough | calm, proud |
| Robe | village clothes, disciple's robe | same |

- All parts are painted over one approved head per gender, so they fit without moving anything.
- Layers from back to front: back hair, face with neck, iris, robe, front hair. The older list with separate eye, mark, beard and jewel layers stays the goal; those are not painted.
- Code: `PersonLook.portrait()` picks the layers, `PersonPortrait` shows them (whole, or only the head for lists).
- A part that isn't painted yet is replaced by a painted one, always the same for that person.
- **Under 18 only a youth face is drawn.** Somebody whose face has no youth version yet borrows another youth face, always the same one, and shows their own from 18. An adult face is never shown for a youth. Without any youth face the kit portrait stays empty and the old painted youth portrait stands in.
- The code finds youth faces by their file names; nothing to list in `parts.json`. The first ten villagers are all adults.
- Every face has its own youth, mature, middle-aged and old version since L2 (`DESIGN/26`).
- Tools: `tools/portrait_parts/kit_guides.py` (drawn guides), `kit_cut.py` (cutting), `kit_sheet.py` (check sheet).
