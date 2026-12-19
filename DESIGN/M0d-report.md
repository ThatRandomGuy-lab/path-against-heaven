# M0d Revision Pass — Report (2026-12-19)

**Status: complete. Awaiting your playtest.** Design changes are recorded in `06c-combat-v2.1-references.md` §11.

## Builds (PC)

| Build | File |
|---|---|
| Windows | `builds/path-against-heaven-m0d-windows.zip` |
| Linux | `builds/path-against-heaven-m0d-linux.tar.gz` |

## Your 5 points, and what changed

### 1. "Bullet element" = aimed skills

Everyone now aims and shoots at a target, and enemies no longer spray rings or spirals:

| Who | Old attack | New aimed attack |
|---|---|---|
| Wolf Alpha | ring | Moon Howl: 3 aimed sonic waves |
| Tide Adept | ring | Tide Volley: 3 water orbs at you; Tide Mines are telegraphed strikes around your position |
| Rogue Elder | rings and spirals | Blood Palm Volley (5 orbs in a line), Crimson Lance (a fast 3-needle shot), aimed Blood Fan, Corpse Palm strike |
| Silvermane Wolf King | double rings | Silver Howl: an aimed cone of moon waves, plus sweep, stomp and summoned cubs |

- **One radial ultimate per boss, once per fight below 30% HP:** the elder's **Blood Lotus Bloom** (血) and the King's **Moonfall** (月). Tests confirm each fires at most once.
- **Your radial skills are now aimed:**
  - Frost Lotus Ring → **Frost Lotus Cone**.
  - **Sunburst Spear Array:** 16 golden swords gather in a halo behind you, then all fly at your target.

### 2. No creatures in backgrounds

- The wolf-den prop (it had a white wolf painted in) is removed.
- Environment prompts exclude animals and people.

### 3. Allies only when invited or when the situation fits

| Setting | Behaviour |
|---|---|
| Default | you fight **alone** |
| "Companions travelling with you" (0–3) | the companions you've invited fight beside you |
| "Situational help: a friend happens to be nearby" | **Han Ze** joins on his own when a boss engages or you drop below 50% HP. This is a stand-in for the world simulation deciding who helps you (friends, sect mates, debts). |

### 4. Cleaner battleground

- A plain pale ink-wash ground with soft washes and a lot of open space.
- **Sparse ink-brush grass tufts** drawn in code, plus **8 pebble and moss decals** cut from the new art.
- Trees and bamboo only along the edges and in 3 corner groves, 5 rocks, and the shrine at the boss clearing.
- Duel rings have 6 edge props.

### 5. Window and menu

- **The game starts maximized** (with its title bar) and scales to fit, so the HUD no longer gets cut off at the bottom.
- **The menu uses dropdowns** for battle, element, form, companions, situational help and realm, plus a **Start battle** button.
- **Display mode** dropdown (Maximized / Windowed / Fullscreen / Borderless fullscreen), **Minimize** and **Quit game**.
- **Esc in battle** opens a pause menu: Resume, Loadout & Auto toggles, Auto-battle settings, Return to menu, Display, Minimize, Quit.

## Tests

- **6 suites pass**, including the new checks:
  - each boss uses its ultimate at most once;
  - no allies join unless invited;
  - the friend joins when you are in trouble.

**Auto-battle duels vs the rival:**

| Build | Wins | Average time |
|---|---|---|
| Fire + Sword | 4/4 | 32 s |
| Lightning + Finger | 4/4 | 35 s |
| Water + Spell | 4/4 | 75 s |
| Earth + Palm | 2/4 | 106 s |

**Bosses:**
- The Wolf King with 2 companions falls in 36–38 s.
- The elder died too fast once its rings were gone, so its **HP was raised from 1,500 to 2,600**.

## Buzz

- This pass: 4 (pebble and tuft decals).
- **Project total: 143.**

## Still open

- **Character art:** the hero, companions and enemies still use the grey placeholder rig. Real figures are the biggest visual gap.
- **Balance:** Palm forms are weak, and boss tuning is still first pass.
