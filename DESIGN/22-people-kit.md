# 22 · The people kit (L1.1, L1.3)

Every person is a short description. The walking figure and the portrait are both built from it, so they always match. Code: `project/scripts/core/person_look.gd` (parts), `body_shape.gd` (bodies); list: `project/data/parts.json`; test: `test_parts.gd`; sheets: `tests/render_bodies.gd` → `DESIGN/shots/kit/`.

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
| Sliders before 18 | height, shoulders, weight, up to 70% |
| Sliders from 18 | also muscle, waist, hips; for women bust |
| Male youth | the man's body, narrower and shorter until 18 |
| Age | shows in the last 30% of the **lifespan**: grey hair, thinner, bent back, old face. A 200-year-old elder with 500 years to live still looks young |

Checked: 1,200 random bodies keep every joint in its socket; 2,000 random people have only parts that exist, and nobody under 18 has an adult body, face or beard.

**Known:** when a very heavy person is hit hard, a small corner shows at the belt. Dash afterimages keep the normal body width.

**Not in the game yet.** Fights still use the F1 figures. The kit joins with the test region (L1.10) and creation (L2).
