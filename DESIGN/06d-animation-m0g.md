# M0g Animation Pass — Design (2026-12-20)

**Status: draft, awaiting your approval.** No Buzz: everything is cut from the current figure and animated in code.

**Why:** you found the characters stiff when attacking and casting. Causes:
- every form shares one generic arm swing;
- a cast only raises the arms;
- the 9-part rig has no hands, no held weapon, no hip joint and no hair or cloth motion;
- poses are linear blends with no flow between states.

## 1. Your decisions

| Topic | Decision |
|---|---|
| When | M0g, a short pass before M1 |
| Rig upgrades | all four: hands + both elbows, held weapons, hair + robe/sash sway, hips + torso twist |
| Motion style | **smooth and flowing** |
| Basic attack | **3-hit chain per form** (damage and speed unchanged) |
| Impact feedback | hit-stop, screen shake on heavy hits (with an off switch), swing arcs, dash afterimages + dust |
| Techniques | animated **per technique type** |
| Beasts | later, with the monster art round |
| Other states | idle + run, hurt + death, dash + ward + flee |
| Review | animated GIF previews before the build |

## 2. Rig template v2

This becomes the part list that future character art (M2 Batch 1) is cut to.

| Part | Parent | Notes |
|---|---|---|
| `pelvis` | root | belt, hips and apron; the new root joint |
| `chest` | pelvis | upper torso; **twists** against the pelvis (±25°) |
| `head` | chest | |
| `hair_back` | head | hair falling down the back; **spring sway** |
| `arm_up_front` → `arm_lo_front` → `hand_front` | chest | new wrist joint; the **weapon socket** is on `hand_front` |
| `arm_up_back` → `arm_lo_back` → `hand_back` | chest | fully articulated back arm (see the note) |
| `thigh_front` → `shin_front`, `thigh_back` → `shin_back` | pelvis | as now |
| `sash_tail` | pelvis | the black sash tassels; **spring sway** |
| `apron` | pelvis | front robe panel; **spring sway**, swings with the legs |
| `weapon` | hand_front | sword / saber / spear sprite. Grip point and angle are set per weapon. Draws in front of or behind the hand depending on the pose. |

- **Back arm.** The current art only shows a sliver of it behind the body. This placeholder builds it from a darkened copy of the front arm's three parts. Real character art will paint a real back arm.
- **Cut-outs.** Gaps left by cutting the hair, sash and hand are patched with nearby colours, using the same tooling as the M0 rig (`tools/rig_slice.py`, extended).
- **Held weapons.** The painted pure-qi steel sword, saber and spear from M0f. Fist, palm and finger users stay bare-handed. Spell users cast with both hands.

## 3. How the motion works

- **Keyframed pose library**, not hand-coded formulas.
  - Each move is a short list of key poses: angles per joint, body offset and twist. Poses are blended with smooth ease-in-out curves.
  - **Overlapping action:** arms trail the chest by a few hundredths of a second, and hands trail the arms. Motion ripples through the body instead of moving as one block.
- **Flow between states.** Every change (idle → attack → run) cross-fades over about 0.1 s, so there are no snaps.
- **Secondary motion.**
  - Hair, sash and apron are springs. They lag, swing and settle after every move, dash and turn.
  - The body leans into its run speed and turns.
- **Responsiveness stays.**
  - Shots still fire on the click, as now.
  - Each motion has a short lead-in (about 60 ms) and a long flowing follow-through that fits inside the form's attack interval.
  - Chained clicks blend straight into the next swing.

## 4. Basic attack chains (LMB)

Repeated clicks cycle 3 motions. The chain resets after about 0.8 s without attacking.

| Form | 1 | 2 | 3 |
|---|---|---|---|
| Sword | flowing downward diagonal slash | rising return slash with a chest twist | lunging thrust, back arm sweeping back for balance |
| Saber | wide horizontal sweep | backhand sweep with a step | overhead chop, body following the blade down |
| Spear | straight thrust from the hip | sweeping arc at chest height | spinning thrust (shaft turns once in the hands) |
| Fist | front jab | back-hand cross with hip twist | rising uppercut |
| Palm | front palm push | back palm push, front hand drawing back | double-palm push from the waist |
| Finger | front sword-finger point | flick from the back hand | both hands crossing then pointing |
| Spell | front hand flicks the orb out | back hand releases from the hip | two-hand push from a gathered seal |

Weapon forms swing the held weapon, and the painted projectile leaves from the weapon tip or hand.

## 5. Techniques (per type)

| Type | Motion | Techniques |
|---|---|---|
| Flying swords | sword-finger raised, then swept toward the target | Flying Swords, Sword Qi Fan, Myriad Blade Screen |
| Sword rain / storm | sword-finger raised high, then brought down | Falling Sword Rain, Ten Thousand Swords (divine) |
| Spell | gather a two-hand seal at the chest, then release forward | Frost Lotus Cone, Divine Sense Spike |
| Support | seal at the chest with a soft glow, slight rise | Qi Barrier, Restore Vitality |
| Summon | palm turned up and raised, beckoning | Spirit Wolf Summoning |
| Divine | rise into the air, both arms open with an aura, then a hand thrust down or forward | Nine Heavens Thunder, Sunburst Spear Array |
| Domain (mystic) | kneel and press both hands to the ground | Ink Mountain Domain |
| Movement | low lunge with afterimages (Cloud Step); vanish and reappear crouched (Shadow Blink) | Cloud Step, Shadow Blink |
| Items | quick talisman flick / pill to the mouth | quick slots 1–5 |

Human enemy attacks (rival, rogues, casters, elder) use the same library through their form and technique type.

## 6. Other states

| State | Motion |
|---|---|
| Idle | breathing; hair and sash drift; a weapon stance for weapon users |
| Run | counter-swinging arms; robe and hair flutter; lean into speed and turns |
| Hurt | recoil away from the hit side; a stronger stagger on heavy hits |
| Death | buckle, collapse to the knees and fall, flowing into the existing ink dissolve |
| Dash | low lunge with afterimages; dust on the stop |
| Ward | front arm forward in a guard; qi shield pose |
| Flee | turn and run, with a look back over the shoulder |

## 7. Impact feedback

| Effect | Rule |
|---|---|
| **Hit-stop** | A 30–80 ms freeze, scaled by damage. Applies to hits by or on the controlled character, and to heavy hits; swarm chip damage does not freeze the screen. Real-time play only: auto-resolve and bots stay deterministic and unaffected. |
| **Screen shake** | Heavy hits, divine arts and boss slams only. Small amplitude. "Screen shake: on/off" in the pause menu. |
| **Swing arcs** | An ink-brush smear along the weapon tip or fist path, in the element colour, fading in about 0.15 s. |
| **Afterimages + dust** | 3–4 fading ink silhouettes on dashes and Cloud Step; a dust puff on landing and sharp stops. |

## 8. Tasks

| # | Task | Size |
|---|---|---|
| g.1 | Re-slice the hero figure into rig v2 (pelvis/chest split, hands, hair, sash, apron, mirrored back arm, patches) | M |
| g.2 | Keyframe pose library + blending + overlapping action + cross-fades (replaces the formula poses) | M |
| g.3 | Spring secondary motion (hair, sash, apron), lean, twist | S |
| g.4 | Held weapons on the socket, with grip data per weapon | S |
| g.5 | 3-hit chains for 7 forms; projectiles leave from the weapon tip or hand | M |
| g.6 | Technique-type animations (9 types) + items | M |
| g.7 | Idle, run, hurt, death, dash, ward, flee | S |
| g.8 | Hit-stop, screen shake (+ setting), swing arcs, afterimages + dust | S |
| g.9 | GIF previews for your review (7 chains, 9 technique types, states) | S |
| g.10 | Tests (determinism with hit-stop, chain reset, every form/technique animates), builds, `M0g-report.md` | S |

**Out of scope:**
- beasts (later, with monster art);
- new character art (M2);
- gameplay numbers (unchanged).

## 9. Risks

- **The darkened back arm** may read as a "second front arm" in some poses. Mitigation: it draws behind the chest and is darker; final art fixes it properly.
- **Patching behind cut hair and sash** may show seams in extreme poses. Mitigation: overlap margins and limits on how far the springs can swing.
- **Smooth style vs. snappy input.** Shots stay instant and only the follow-through flows, so control is not delayed.

## 10. After M0g

M1 core systems in playable sub-builds:
- **M1a, the cultivation life loop:** time and calendar, lifespan, realms and roots, seclusion, breakthroughs + a tribulation fight.
- **Greybox character creation:** name, gender, 3 origins, and a root roll shaped by origin.

A short M1a question round comes first.
