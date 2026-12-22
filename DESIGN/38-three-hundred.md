# 38 · Three hundred, and the crowd behind them (L4e)

**Status:** decided 2026-12-23 under your full control. Code: `project/scripts/core/crowd.gd`, changes in `souls.gd`, `deeds.gd`.
**What you notice:** a sect is no longer six people. There are always new faces, and any stranger can become somebody.

## 1. Who lives in full
About 240 cultivators with a name, a face and a goal (three sects with about 58 each, about 66 without a sect), 42 people of the towns, the 12 written people: close to **300**.
Never more than 320 cultivators: once a year, those whom you never met, who have no close friend and hold no office, step back into the crowd.

## 2. The crowd: people as numbers
Every place has a crowd: `mortals`, `qi` (Qi Condensation), `found` (Foundation). About 2,600 cultivators and 100,000 mortals at the start.
Once a year:
- one mortal in a thousand finds a spiritual root; most of them go to the sect of the region, and to a sect with a good name more often;
- old age and accidents take their part; a few reach Foundation;
- a burned village loses a fifth of its people, a beast tide takes cultivators of Qinghe;
- each number is pulled slowly towards what the place can feed, so nothing dies out and nothing explodes.

**What it does:** a sect with many disciples earns more and stands higher in the rankings. The text of a place says how many people live there.

## 3. A stranger becomes a person
In every town, camp and sect: **"Speak to somebody you do not know"**, once in ten days. A number becomes a person: name, face, nature, goal. From then on this person lives in the world like all the others, remembers you, and may stand before your door one day.

## 4. Long absences
- The recap shows the five weightiest things, and then **the sum**: how many broke through, died and came.
- Of old news the light ones are forgotten first, so that after a hundred years the great names are still there.
- "Skip to the end" no longer freezes the picture: the years run by while the world is counting.

## 5. For finding bugs
The page of the world (F9) can write a **snapshot** of the whole life into `user://snapshots/`. The game also writes one every ten years and keeps the last five.

## 6. Limits
| | Limit |
|---|---|
| One month of the world | under 12 ms on the build machine |
| A save file | under 1.5 MB |
| 200 years without a player | no dead region, no sect above 60 % of all power, people between 220 and 330 |
