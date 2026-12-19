# M0 Tech Prototype — Report (2026-12-19)

**Status: complete. Awaiting your playtest and approval (the milestone gate).**

## Builds

| Build | File | Notes |
|---|---|---|
| Android (debug, arm64, signed) | `builds/path-against-heaven-m0-debug.apk` | 30 MB, Godot 4.8 Mobile renderer |
| Windows | `builds/windows/path-against-heaven.exe` | single exe, PCK embedded |
| Linux | `builds/linux/path-against-heaven.x86_64` | single binary |

**Main menu options:**

- **Duel: Rival Disciple**
- **Hunt: Spirit Wolf**
- **Both at once**
- **Run device benchmark**

## Risk verdicts

| Risk | Verdict | Evidence |
|---|---|---|
| Ink on Godot 4 in GDScript | ✅ **Go with inkgd** (godot4 branch) | Tags, variables, choice gates, external functions and the `adult_ok` age/consent guard all pass on 4.8. `.ink` files compile with the npm inkjs compiler, so the .NET build of Godot isn't needed. |
| Cut-out rigs from AI art | ✅ **Go, with caveats** | A semi-automatic slicer (background removal, polygon masks, patching) produces a 9-part human rig and a 7-part quadruped rig. Procedural poses (idle, run, jump/fly, 3-hit attack, cast, ultimate, hit, stun, dash, death) render correctly. **Caveats:** shoulder joints show a cut edge (production needs a shoulder-cap overlay); each body template takes about 30 minutes of hand-tuned masks (templates are shared, so this is acceptable); a robe overlay generated separately does not line up with the inner body, so cloth pieces must be cut from the same image or hand-aligned. |
| Simulation performance | ✅ **Go** | 300 T1 + 3,000 T2 NPCs plus a 12×150 market: monthly tick p95 **2.1 ms** on desktop (target < 50 ms). The phone number comes from your device run (benchmark button). |
| Saves | ✅ **Go** | Versioned JSON with migration (v1→v2 tested); world + 3,300 NPCs = 233 KB, save 11 ms, load 9 ms. |
| Art cost | ⚠️ **Rescaled** | Real rate is about 3.5–4 Buzz per image; you raised the beta cap to about 6,500 Buzz. Batch 0 spent **49 / 60 Buzz**. |

## Combat slice: what's in it

- **Arena:** side view with horizontal movement, jumping and **flight** (hold jump in the air; it drains qi).
- **Resources:** HP, qi, stamina (3 dodge charges), divine sense, plus a shield and buffs.
- **Weighty duel base:**
  - telegraphed wind-ups;
  - a 3-hit combo with a lunging finisher;
  - dodge with invincibility frames (shown as transparency, with an "Evade" pop-up);
  - hit-stun and knockback;
  - super armour during the ultimate.
- **Tale of Immortal-style layer:**
  - **Technique barrages:**
    - Sword Qi Fan (5 blades);
    - Falling Sword Rain (8 swords with ground telegraphs);
    - Nine Heavens Thunder (ultimate: 3 telegraphed bolts);
    - Scorching Palm;
    - Frost Lotus Ring (slows);
    - Divine Sense Spike (homing, stuns).
  - **Flying swords:** 3 swords orbit the player and auto-attack. The Swords button launches them all at once.
  - **Auto-cast on cooldown:** per technique, set in the AI settings panel.
  - **Categories with their own buttons:** art, ultimate, movement, mind, sword.
- **Free collection:** 12 techniques, 3 saved loadouts of 6 slots, swapped mid-fight with **Q** or the Swap button (3 s cooldown).
- **Auto-battle:**
  - toggle with **T** or the Auto button;
  - 4 behaviour presets;
  - a **rules editor** (IF condition THEN action; add, remove, toggle and cycle rules);
  - a **priority list** for techniques;
  - **Auto-resolve**, which instantly simulates the rest of the fight with the same rules.
- **Enemies:**
  - a **Rival Disciple** (tinted copy of the base rig; its own loadout, a flying sword and AI);
  - a **Spirit Wolf** (bite, Pounce, and a Moon Howl that enrages it);
  - **both at once** (2-on-1, with each foe scaled down).
- **Controls:**

  | Input | Controls |
  |---|---|
  | **Keyboard** | A/D move, Space/W jump (hold to fly), J strike, K/Shift dodge, 1–6 techniques, Q swap, T auto, Esc AI panel |
  | **Gamepad** | stick, A/X/B, LB/RB/Y/D-pad for techniques, Back for auto, Start for settings |
  | **Touch** | floating stick (left 40% of the screen), push up to jump or fly, double-tap to dodge, action cluster on the right |

## Bot results (headless, both sides on AI, 8 seeds per mode)

| Mode | Player win rate | Avg fight length |
|---|---|---|
| Rival | 5/8 | 21 s |
| Wolf | 8/8 | 18 s |
| Both | 1/8 | 18 s |

- Fights are deterministic for a given seed.
- Every fight resolves.
- The presets change behaviour.
- **Balance is first-pass only:** the wolf is too easy and 2-on-1 is too hard. Tuning happens in M1 with the balance bot.

## Known issues / deferred to M1–M2

- The afterimage is a plain rectangle; it should be a ghost copy of the rig.
- Visual effects are simple primitives; real effect art comes in the ink-and-parchment theme pass.
- The touch layout hasn't been tested on a real phone: button sizes and positions need your feedback.
- Fights are short (around 20 s). Whether "weighty" should mean longer, around 40 s, is your call after playing.
- The rival is a recolour of the player's body; real enemy art comes in Batch 1.
- Raw art (`art/raw`) isn't in git. A private GitHub repo would protect it against a container reset.
