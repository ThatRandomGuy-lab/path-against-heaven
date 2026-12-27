# Local ComfyUI — Path Against Heaven
Tested 2026-12-27 on the owner's RTX 4060 (8 GB), ComfyUI 0.50.0. This is an **experimental local workflow**, not a new style lock or an approved asset. `art/style_lock.json` → `recipes.manhua` remains the source of truth. Use the local route for repeatable zero-credit tests before considering paid generation.

## Model and parameters
| Setting | Value |
|---|---|
| Model | WAI-illustrious-SDXL v17 |
| Civitai model/version | 827184 / 2883731 |
| Style-lock model | `urn:air:sdxl:checkpoint:civitai:827184@2883731` |
| Checkpoint relative to ComfyUI checkpoints directory | `Illustrious/Illustrious_WAI_v17.safetensors` |
| Local checkpoint SHA-256 | `F116B0C78FF441467B0CDC8F1936E1ED18EA31E9997C7B132B1B8DB533F0BD04` |
| Sampler / scheduler | Euler ancestral (`euler_ancestral`) / `normal` |
| Steps / CFG | 28 / 6 |
| VAE | Checkpoint's bundled VAE |
| LoRA | None |
| Batch | 1 |
| Prompt | Locked manhua prefix and negative, then asset-specific additions |
| Cost | Local GPU, no API nodes or Buzz |

Use local MCP / ComfyUI at the user's configured loopback address (default `http://127.0.0.1:8188`). Do not expose the server publicly. Each agent must have its own working local MCP client, or run the graph through ComfyUI; syncing Git does not connect MCP automatically. No checkpoint binaries, credentials, machine-specific paths or generated images belong in Git.

## Reproduce the chest-layer test
1. Pull this branch or the merged settings. Copy `project/art/rigs/m_c1/chest.png` into ComfyUI input as `pah_m_c1_chest.png` (or upload through MCP).
2. Open [chest_repaint.api.json](chest_repaint.api.json) in ComfyUI, or submit the API graph via local MCP. UI layout is auto-generated. Set node 1 to the local checkpoint if the relative filename is different; verify the hash before substitution.
3. Confirm node 2 points at that PNG. The workflow composites the source onto a neutral backing, scales to 768×680, encodes, samples (seed 98702, denoise 0.52), decodes, scales back to 277×245, then restores source alpha using JoinImageWithAlpha.
4. Validate the graph before queuing. Output is an experimental RGBA layer; review on the rig at game scale before any production integration. For another part, change source image and the original canvas dimensions on nodes 4 and 12 along with proportionate multiples of eight on node 6; update prompts and seed as appropriate.
5. Keep raw tests outside the game repository, and never overwrite an approved rig without owner review.

### Observed results
The chest workflow passed local validation with no warnings/errors and completed without API credits. The source and result were both 277×245; 1,902 alpha samples differed by one 8-bit level at most (rounding), preserving the mask to within one level. The result retained teal fabric despite a burgundy prompt, with red accents and altered trim/fasteners; it needs visual and rig-alignment review, and is not a successful color replacement. For strict pixel-identical alpha, restore the original alpha channel losslessly during the approved asset-processing step.

Earlier full-rig img2img test: 688×1232, same checkpoint/recipe, seed 98701, denoise 0.38, same sampler/steps/CFG. Pose and broad style were retained but requested indigo was not achieved, and the hair/embroidery changed. Neither test is production-ready. Low denoise better preserves identity; higher denoise may cause structural drift. Treat a color-change-only request as a separate mask/color-control problem.

## Team use
ChatGPT/Codex, Claude Code and Gemini can all read this file and the exact API graph from Git. Use the existing locked style recipe for new art. Verify the actual output against the original game's specific rig part, not just generic manhua examples. Coordinate through the existing project approval process; never alter the locked recipe based on an experimental sample.
