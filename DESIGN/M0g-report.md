# M0g Animation Pass — Report (2026-12-20)

**Status: built. Awaiting your review of the painted-frame demo.**

## Builds (PC)

| Build | File |
|---|---|
| Windows | `builds/path-against-heaven-m0g-windows.zip` |
| Linux | `builds/path-against-heaven-m0g-linux.tar.gz` |

**To see the painted demo:**
- choose **Form: Sword** (any element);
- your hero's idle, run, dash, hurt and 3-hit sword chain play as painted frames;
- the blade is drawn live in your element.

Every other form, technique and character uses the upgraded cut-out rig.

## What changed

### 1. Rig v2 (all human fighters)
- **16 parts:**
  - a pelvis/chest split, so the body twists;
  - wrists on both arms and a full back arm;
  - ponytail, sash tails and front apron on springs;
  - a weapon socket.
- **Motion:** a keyframed animation library in the smooth, flowing style you chose. Motion is spline-interpolated, with overlapping action (arms trail the body, hands trail the arms), cross-fades between states, and a shoulder that turns into strikes.
- **3-hit chain for each of the 7 forms:** sword, saber, spear, fist, palm, finger and spell.
- **Technique motions:**
  - **8 technique types:** flying swords, sword rain, spell seal, support, summon, divine rise, domain kneel and slam;
  - **2 quick-item motions:** a talisman flick and a pill to the mouth.
- **States reworked:** idle, run, hurt (recoils away from the hit side), death (buckle → kneel → fall into the ink dissolve), dash, blink, ward, stun and flee.

### 2. Impact feedback
- **Hit-stop:** 30–80 ms when a hit involves your character or is heavy. A cooldown stops rapid fire from stuttering, and swarm chip damage never freezes.
- **Screen shake:** heavy hits, divine casts and boss slams only. Pause menu: **Screen shake On/Off**, saved between runs.
- **Swing arcs:** an ink-brush smear along the weapon tip or striking fist, in the element colour.
- **Dashes:** afterimages that are snapshots of the posed figure, and dust when a dash stops.
- **Real-time play only.** Auto-resolve and bots stay deterministic, and a test checks this.

### 3. Your review → painted frames (frame-by-frame CG)
You found three problems in the rig previews:
- the far arm looked disconnected and off-colour;
- a foot vanished mid-run;
- weapons weren't really held.

They all came from the placeholder art, which was never drawn to be animated: the far arm is hidden in it, and the only hand is a fist gripping the robe.

**Frame-by-frame pilot (80 Buzz):**

| Method | Result |
|---|---|
| Prompt-only frames | ❌ WAI paints reference sheets (front/side/back views, face close-ups); poses ignore the prompt; the face changes between images |
| ControlNet pose guidance | ❌ not served by Civitai's on-site generator (the field is silently dropped) |
| **Paint-over** (our rig pose → WAI repaint, strength 0.6) | ✅ connected far arm, a real grip, both legs visible, same hero |

**Demo set (your choice A, 168 Buzz):** 42 painted frames at 12 fps.

| Clip | Frames |
|---|---|
| Sword chain (3 hits) | 19 |
| Idle | 6 |
| Run | 8 |
| Dash | 4 |
| Hurt | 5 |

- **Grip:** each frame is painted from a render that shows only the **hilt**, so WAI paints a hand truly wrapped around a handle.
- **Blade:** drawn live from the guard, so fire, ice and other element blades still work. The sword angles were fixed (the blade no longer lags the fist).
- **Clean cut-outs:**
  - a fixed canvas and foot anchor for every frame (no jitter);
  - white flood fill plus floor-shadow and enclosed-pocket passes (highlights are kept);
  - white un-mixed from the edges, so there's no halo on light or dark ground.
- **Under the frames:** the cut-out rig keeps animating invisibly underneath, supplying the blade overlay, swing arcs, afterimages and hit timing.
- **Projectiles:** they now fade in over their first stretch of flight, instead of appearing run through the body.

Previews:
- `art/anim_previews/M0g_painted_demo.mp4` (in game);
- `M0g_painted_clips.gif` (the 7 clips);
- `M0g_chains.gif`, `M0g_techniques.gif` and `M0g_states.gif` (the rig).

## Known limits
- **Rig/painted switch:** going from painted frames to rig motion (techniques, other forms) switches art style with a visible pop. Full frame sets come with the final protagonist design in M2.
- **Boil:** each painted frame is repainted on its own, so small details (folds, highlights) shimmer slightly frame to frame, like hand-drawn boil.
- **Saber and spear on the rig:** they still use the placeholder back arm.

## Buzz
- **This pass: 248** (pilot 80 + demo 168).
- **Project total: 1,111** of the ~6,500 beta cap.
- **Estimate for M2:** a full frame set per final character design is about 270 frames, roughly 1,100 Buzz.

## Tests
- All 6 suites pass, with new checks:
  - every form has its 3-hit animation chain;
  - every human technique maps to a motion;
  - every move samples to finite values;
  - the chain cycles 0-1-2-0 and resets after a pause;
  - hit-stop and shake never run in headless simulations;
  - determinism holds.

## Tools added
- `tools/rig_preview.py` (draw-order preview + exploded sheet).
- `tools/anim_gif.py`, `anim_grid.py` and `anim_sheet.py`.
- `tools/frame_cut.py`.
- `tools/civitai_gen.py`: paint-over jobs (`init_image`, `strength`), large bodies sent from a file, and a manifest lock.
- Tests: `tests/render_anim.gd`, `render_pose.gd`, `render_frames.gd`, `render_frames_ingame.gd`, `render_frames_zoom.gd` and `render_demo_gif.gd`.

## Next
1. **Your review of the painted demo.**
2. **M1a question round:** the cultivation life loop plus greybox character creation (3 origins).
