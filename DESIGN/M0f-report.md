# M0f Painted Art Pass — Report (2026-12-19)

**Status: complete. Awaiting your playtest.**

## Builds (PC)

| Build | File |
|---|---|
| Windows | `builds/path-against-heaven-m0f-windows.zip` |
| Linux | `builds/path-against-heaven-m0f-linux.tar.gz` |

**What to try:**
- **Hunt mode:** kill wolves and the Wolf King to see the painted drops and walk over them to pick them up.
- **Any element × form** from the menu, including **None (pure qi)** and **Spell**. Each shows its own painted projectile.

## Your 2 points, and what changed

### 1. Drops show what they are
- Defeated enemies now drop **real loot**, each with a **Civitai-painted icon** (DreamShaper XL, 10 icons, 10 Buzz). Each icon bobs over a ground glow in its grade colour.

  | Drop | Icon | From | Pickup |
  |---|---|---|---|
  | Martial manual | mortal bamboo scroll / spirit jade scrolls / earth jade tablet / heaven cloud book / jiuchong orb, by grade | wolves 30%, elites and bosses always | new art in your collection (affixes shown) |
  | Spirit stones | blue crystal | every enemy (3–300) | stone counter |
  | Beast core | swirling core | beasts 40%, alpha and Wolf King always | core list |
  | Vitality Pill | red pill bottle | humans 25% | +1 to the quick slot |
  | Talisman | red-seal paper | humans 20% | +1 to a random talisman slot |
  | Spirit Herb | herb sprig | humans 20% | alchemy material counter (used from M1) |

- **Cut-outs cleaned to your review:**
  - The talisman keeps its full paper.
  - The scroll's white backdrop is gone.
  - Floor shadows are removed under the stone, pill, jade tablet and cloud book.
  - The pocket inside the green scroll's ribbon is removed.

  Tool: `tools/icon_cut.py` + `tools/icons/loot.json`.
- Drops never land on a rock or under a tree; they slide clear of the prop.

### 2. Spells and martial arts are painted, not code-drawn
- **Model test.** Only some of the 11 models you found can run on Civitai's on-site generator. Each was checked with a cost-only request.

  | Status | Models |
  |---|---|
  | **Usable** | Game Icon Xianxia Map, Chinese Dragon, Chinese Ink Painting, Game tree model, **Cultivation World (Anima)** |
  | **Not served** | Taoist, Chinese style illustration, Chinese weapons, Game Item UI, Chinese architecture |
  | **Hung** | Game icon Institute XL: accepted, but jobs sat in "preparing" for 27 min. Cancelled; 4 Buzz refund expected. |

- **Model choice (yours): Anima + Cultivation World LoRA** for every effect. It paints one clean weapon per image; DreamShaper XL painted whole scenes.
- **Style (yours): option C, "glowing weapon".**
  - Every path has its own sprite `combo_<form>_<element>`.
  - The weapon itself glows with its element: small wisps and a faint trail, no huge flame mass.
- **Every path is covered, including standalone ones:**
  - **Form only:** sword only, fist only and so on. This is the new element choice **"None (pure qi, form only)"**: steel weapons with a faint white qi glow.
  - **Element only:** Spell + Fire and so on. Spell + None is a pure qi orb.

  | Stage | Sprites | Buzz | Status |
  |---|---|---|---|
  | Pilots | glowing fire sword, pure sword, fireball, water fist | 45 | ✅ in game |
  | 1 Weapons | sword / saber / spear × 10 paths (28 new) | 252 | ✅ approved |
  | 2 Body arts | fist / palm / finger × 10 paths (29 new) | 288 (incl. 3 rerolls) | ✅ |
  | 3 Spells | 9 element spells + pure qi orb (9 new) | 90 (incl. 1 reroll) | ✅ |

- **In game:**
  - Sprites are drawn tip-first at the hit point, sized per form: swords about 190 px, spears about 240 px, fists, palms and spells about 110–130 px. Size still grows with realm and affixes.
  - Missing sprites fall back to the code shapes.
- **Tools:**
  - `tools/fx/make_fxC_batch.py` builds the prompts.
  - `tools/fx_cut.py` removes the backdrop and un-mixes it from soft edges. It also applies the flip list and levels diagonal sprites automatically.
  - `tools/fx/review.py` makes raw review sheets; `tools/fx/ingame_sheet.py` with `tests/render_paths.gd` makes in-game sheets.

## Fixes along the way
- **Round spells.** Orb spells (water, blood, pure qi) are padded so they draw at about 55 px at the front of the shot. Their dark interiors stay solid.
- **Upside-down sprites.** Sprites flying leftward used to draw upside-down. They are now mirrored so their "up" stays up (hands, tassels). Thin finger-qi needles get a minimum thickness.
- **Parallel batches lost manifest entries.** Two batches that ran at once overwrote each other's manifest. The generator now merges entries under a file lock, and the 10 lost icon entries were rebuilt from the Buzz log.

## Buzz
- **This pass: 710 Buzz charged.** A 4 Buzz refund is expected for the hung icon jobs.

  | Item | Buzz |
  |---|---|
  | Style and model tests | 25 |
  | Tree retry | 6 |
  | Loot icons | 10 |
  | Pilots | 45 |
  | Weapons | 252 |
  | Body arts (incl. 3 rerolls) | 288 |
  | Spells (incl. 1 reroll) | 90 |

- **Project total: 863 Buzz** of the ~6,500 beta cap.

## Tests
- 6 suites pass, with new checks:
  - the pure-qi path fights;
  - pure-qi manuals are named;
  - every form × element shoots its own shape.

## Known weak spots (cheap rerolls if you want them, ~9 Buzz each)
- Earth spell: a small rock with a long amber trail. It reads more as a golden drill than a boulder.
- Palm form: 5 palms in a fan pile into a dense bouquet right at the cast, then separate.
- Saber + earth amber sits close to fire orange (the rock chips tell them apart).

## Next
1. **Your playtest of M0f.**
2. **Character art round (the biggest visual gap):** the hero, rival, elder and wolves are still the tinted M0 rig. Enemy attack sprites (claws, Moonfall) come with that round.
3. **M1 core systems**, after you approve the combat prototype.
