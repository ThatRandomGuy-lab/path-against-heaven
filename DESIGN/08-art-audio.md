# Phase 8: Art & Audio (✅ approved 2026-12-19)

> **Superseded in part by `06b-combat-v2.md` (approved 2026-12-19):** Rig bodies are 3/4 figures facing one way (left/right flip in a top-down world). New asset types: tileable ground textures (about 4 per region), props (about 30–50 per region), arena floors, top-down enemy figures. Side-view battle backgrounds are no longer needed; part of the background budget moves to tiles and props.

Decisions from Phase 8, Q1–Q8 (2026-12-19). Visual direction comes from `02-identity.md`: anime/donghua characters with an ink-and-parchment UI.

---

## 1. Pipeline (Q1–Q2)

### Generation

- **Model:** WAI-illustrious-SDXL (`urn:air:sdxl:checkpoint:civitai:827184@2883731`).
- **Service:** Civitai orchestration, paid in yellow Buzz.
- **Tool:** `tools/civitai_gen.py`, reused from the v1 archive and upgraded as follows:
  - **Job manifest** (`art/manifest.json`): every asset has an id, its prompt blocks, seed, size, status, Buzz cost and output path. Re-runs skip finished assets.
  - **Budget guard:** generation stops at a per-batch cap and logs the Buzz spent in `art/BUZZ_LOG.md`.
  - **Dry-run mode:** prints the prompts and the estimated cost without spending anything.

### Style lock

The recipe is fixed for the whole project:

- a **fixed positive prefix:** "masterpiece, best quality, donghua style, xianxia, Chinese ink wash accents, soft rim light…";
- a **fixed negative prompt;**
- the same sampler, steps and CFG for every image;
- fixed sizes:

| Asset type | Size (px) |
|---|---|
| Portraits | 832×1216 |
| Backgrounds and CGs | 1216×832 |

Any change to the recipe needs approval, because it would break consistency.

### Consistency (reference sheet + fixed tags)

- **Locked tag block per named character:** hair, eyes, build, outfit, marks and colour accents.
- **Canon portrait:** one chosen portrait plus its seed is the reference. Expressions reuse the same seed with only the expression tags changed.
- **Records:** everything is kept in `art/CHARACTER_SHEETS.md`.

### Adult content

- **Adult-tagged prompts always include an adult age tag** ("adult, mature, 25 years old" or similar). Negatives exclude loli, child and young-looking features.
- **The protagonist is 15–16 at the start.** Pre-18 portraits are **not** used in any adult asset. The adult CGs use the adult (18+) protagonist look only, POV or partial.
- **Heavy content stays out of beta CGs:** sensual, fade-at-peak framing (suggestive, lingerie or partial nudity). Explicit CGs stay in the backlog until you switch modes.

## 2. Combat rigs (Q3)

- Generate a **side-view neutral full-body** on a flat background.
- Remove the background with a script (rembg or a chroma key).
- Slice the figure into parts with a **mask template per body type**: head, torso, upper and lower arms, hands, thighs, shins, feet, hair and cloth pieces. Hand-tune the masks once per template.
- Build the rig as a Godot `Skeleton2D` + `Polygon2D` (bone-weighted deformation of cloth and hair).
- Animations: idle, run, dash, 3 attacks, cast, hit, death and fly. Authored once per body template and shared.
- **This must be proven in the combat prototype before rig art is mass-produced.** The fallback is the ink-silhouette style.

> **Update 2026-12-19 (Batch 0):** the real rate is ≈3.5 Buzz per portrait and 4 per single image (Phase 8 assumed 1.5). You chose to keep the scope and **raise the beta cap to about 6,500 Buzz**, so the shares below stay the same and the Buzz amounts scale ×2.17.

## 3. Budget split (Q4–Q5): 3,000 Buzz for the beta (balanced)

- **Planning rate:** about 1.5 Buzz per image including mature surcharges. The real rate is calibrated in Batch 0 (§6).
- **Target:** about 1,900 images, of which about 1,300 make the final selection (roughly 1.5 tries per keeper).

| Category | Share | Buzz | Approx. kept assets |
|---|---|---|---|
| Characters | 25% | 750 | 30 named characters × (portrait + 5 expressions) = 180; procedural NPC part bank ~120; protagonist kit ~120 layers |
| Backgrounds | 25% | 750 | 12 regions × ~8 location types = ~96, plus world map pieces and day/night variants ~60 |
| Event and adult CGs | 20% | 600 | ~120 event CGs (great fortunes, story beats) + ~40 adult CGs (companions, encounters) |
| Combat | 15% | 450 | ~10 body templates, ~40 enemy and beast designs, tribulation and heart-demon art |
| UI, icons, items | 10% | 300 | ~20 UI textures, ~150 item and art icons (generated as sheets, then sliced) |
| Reserve | 5% | 150 | retries and fixes |

- **Spending is staged by batch.** No batch starts without your go-ahead.
- **Running total:** recorded in `PROGRESS.md`.

## 4. Protagonist kit (Q6): layered portrait

- **Template:** a fixed pose template per gender, one for male and one for female.
- **Layers** are generated on the same seed and pose, then aligned and masked:
  - base body and face: 3 per gender;
  - hair: 8;
  - eyes: 6;
  - outfits: 6 per realm tier × 4 tiers;
  - marks: seed glow (4 growth stages), scars, demonic veins.
- **Two age stages:**

| Stage | Ages | Look | Use |
|---|---|---|---|
| Youth | 15–17 | younger face and build | strictly SFW |
| Adult | 18+ | adult look | everything else |

- **Risk:** AI layers may not line up perfectly. Mitigation: generate full portraits per combination for the base and hair (the most visible), and use true layers only for the outfit and marks. This is validated in Batch 0.

## 5. Audio (Q7): CC0 / royalty-free

- **Music:** curated free-licence traditional Chinese tracks (guzheng, erhu, dizi, pipa), with a target of about 20 tracks:
  - one per region mood;
  - battle and boss themes;
  - tribulation;
  - romance;
  - the Envoy.
- **SFX:** CC0 sound from Kenney, Freesound and OpenGameArt, covering sword, qi, lightning, UI brush, ambience.
- **Licences:** `audio/LICENSES.md` lists every file with its source, author and licence. No unclear licences, and no AI music for now (backlog).
- **Network:** downloading depends on which hosts the network allows. If a source host is blocked, I'll ask you to allow it or to upload the files.

## 6. UI (Q8): procedural + generated textures

- A Godot `Theme` with about 20 generated textures: parchment panels, ink-wash borders, seal stamps and scroll ends.
- **Fonts:** OFL-licensed brush and serif fonts (e.g. Ma Shan Zheng for Chinese titles, plus a readable English serif).
- **Shaders:** ink bleed on transitions, paper grain, glowing qi.

## 7. Production batches

| Batch | Content | Buzz cap |
|---|---|---|
| **0. Calibration** | 2 companions + 1 background + 1 rig test body + 1 protagonist layer test; measure the real cost and quality | 50 |
| 1. Vertical slice | 3 origin casts, Qinghe and Yunmu backgrounds, Bai Ruxue and Tuoba Lie, rival, the slice's CGs, protagonist kit, rig templates | ~700 |
| 2. Frontier | Wanbao, Tiexue, Piaodao and Baishou, plus 2 companions | ~700 |
| 3. Fallen Sect | Xuezhao, Haigu and Xuanfeng, plus 2 companions and sect art | ~700 |
| 4. Tianhen | Ruins, Tianhen and Gate, the last 2 companions, the Envoy and the finale | ~700 |
| Reserve | — | ~150 |

## Risks

- **Real Buzz cost per image is unknown** for this recipe. Batch 0 calibrates it, and the split is rescaled if needed.
- **Rig slicing quality** is the art risk with the highest stakes; the combat prototype gates it.
- **Character drift** across hundreds of images: limited by locking the tags and seeds, with LoRAs as a backlog fallback.
- **Content policy:** Civitai's mature-content rules apply on yellow Buzz. Adult prompts always carry adult tags; anything refused is dropped or reworded.
