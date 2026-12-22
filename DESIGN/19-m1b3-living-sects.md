# M1b.3 Living Sects

From your r2 playtest (7 notes, 2026-12-22). No new regions or realms until this is done.

## 1. Your notes and decisions
| # | Note | Decision |
|---|---|---|
| 1 | Text too small | Default text **40% bigger**; layouts use the empty paper |
| 2 | Origins make no sense (a heavenly root as a servant) | No origins. **Pick a home on the map**; join a sect through its examination; **the root sets the rank, a strong fight raises it one**; the true root can be hidden; the sect rewards you by root |
| 3 | Sect tasks are one click | Accept → travel → a short trip with an event → hand in |
| 4 | "Spare / Kill" after the examination | Never after a spar, test or examination |
| 5 | Allowance by rank | Collected monthly at the hall, waits up to 3 months |
| 6 | Wolf pelts are far from Qingxu | Early body forging uses common materials sold or found near every home |
| 7 | Polish first | NPCs, art style and animation come before new content |

## 2. Part A: quick fixes
- **Text:** every screen 40% larger than today's default. The setting becomes Small / Normal / Large (Normal = the new size). The combat HUD grows less, so it doesn't cover the fight.
- **Friendly fights** (entrance and outer-disciple examinations, the elder's test, the senior's challenge): no spoils panel, no karma, no body to search.
- **Body forging 1–3** (Skin, Flesh, Sinew): common materials. Later stages keep beast materials from further away.
- The black square behind talent icons goes.

## 3. Part B: a home instead of an origin
Page 2 of creation shows the world map with six homes. Everyone starts at 15–16, Qi Condensation 1st Layer, no sect, one small room (Qi 1.0).

| Home | Region | What it is like | Nearest sect |
|---|---|---|---|
| Qinghe City | Qinghe Kingdom | Safe, a market, weak Qi around it | Qingxu |
| Willow Ferry | Qinghe Kingdom | Quiet, water places, halfway to Wanbao | Qingxu |
| Hunters' Camp | Baishou Forest | Wolves next door, pelts to sell | Qingxu |
| Cloudmist Town | Yunmu Mountains | Rich market, tribute to Xuanji | Xuanji |
| Puppet Village | Xuezhao Marsh | Black market, cruel neighbours | Xuesha |
| Wanbao City | Wanbao | Everything for sale, no law | none |

- Choosing a home shows its Qi, nearby beasts, nearest sect, danger and starting stones. Homes differ in place and money, not in strength.
- Old saves keep their sect and rank; only new lives use homes.
- The Blood Devouring Sutra is no longer a free start: Xuesha teaches it when you join.

## 4. Part C: the examination
**When:** each sect opens once a year, as now. So nobody waits a year for the first one, a **recruiting elder** visits every home within the first two months and invites you to the nearest sect. Wanbao gets all three.

**Steps:** Spirit-root Testing Stone → (show or hide) → the sect's own test → your rank is read aloud.

| Root shown | Rank | Joining gift |
|---|---|---|
| Heavenly or mutated single root | **Inner disciple**, an elder watches you | Foundation Pill, spirit-grade weapon, 100 stones |
| Two elements | Outer disciple | 3 Qi Gathering Pills, 50 stones |
| Three elements | Outer disciple | 1 Qi Gathering Pill, 30 stones |
| Four or five elements | Servant disciple | 10 stones |

- **A strong test raises you one rank** (win with over 60% health, or solve the formation without a mistake). Highest at entry: inner disciple.
- **Losing** still gets a single or dual root in, one rank lower. Others are sent home until next year.

**Hiding the root**
- At the stone: *Let it shine* or *Press your Qi down*. You choose which weaker root to show.
- Check: Qi Control + Divine Sense against the elder. Higher roots are harder to hide. A **Root-Veiling Talisman** (black market) makes it much easier.
- Success: rank and gift of the weaker root, normal attention.
- Failure: the elder notices. He keeps your secret for a price, or tells the hall; your true rank, but a mark against your name.
- Kept secret: rivals underrate you and greedy elders ignore you. Every big breakthrough risks discovery.
- **Reveal it yourself** at any promotion or in front of a rival: the rank and gift you missed, and everyone reacts.

**Joining later:** disciples are taken up to age 20. After that a cultivator can still join: Qi Condensation as an outer disciple through missions, Foundation Establishment as a **guest elder** (客卿).

**Ranks:** servant → outer → inner → core (Foundation Establishment). Promotions use contribution and layer, plus a test.

## 5. Part D: allowance and tasks
**Monthly allowance** at the Mission Hall (keeps for 3 months):

| Rank | Stones | Extra |
|---|---|---|
| Servant | 5 | - |
| Outer | 15 | 1 Qi Gathering Pill |
| Inner | 40 | 2 Qi Gathering Pills, 1 Tempering Bath Herbs |
| Core / guest elder | 100 | 1 Enlightenment Tea |

A single root shown to the sect adds 50%. Servants may meet a bully who wants a share: pay, fight or report it. Numbers are a first guess; the balance bot decides.

**Tasks:** each has a place, a goal there and a hand-in at the hall. At most two at once.

| Task | Where | What you do |
|---|---|---|
| Gather spirit herbs | a hunting ground | find 3 patches; something guards one |
| Carry spring water | Spirit Spring or a river village | a balance test on the way home |
| Find the lost sutra | a town | ask around, follow the trail |
| Mend the formation flag | an outpost on the road | a small puzzle or a fight |
| Deliver a letter | another town | may be opened, stolen or answered |
| Cull, gather, escort | as now | as now |

Every task gets 2–3 possible twists, so repeats differ. Refusing or failing has a small cost.

## 6. Part E: people
About 4 per sect, from the 14 finished portraits where they fit: an elder, a friend, a rival and a hall keeper.
- They have a realm, a mood and an opinion of you, remember what you did, train on their own and grow older.
- They react to your root, rank, a hidden root revealed, and big breakthroughs.
- You can talk, spar, give gifts, ask for help or make an enemy.
- Romance stays locked until 18, both sides, as always.

## 7. Part F: art and movement
Style C portraits, the clean fighters (`art/rigs_c`) and the polished motions go into the game with the switch at 18. The rest of the redo follows DESIGN/18, with a price approved per step.

## 8. Order
| Step | What | Size | Build |
|---|---|---|---|
| A | Quick fixes | S | |
| B | Homes | M | |
| C | Examination, rank, hidden root | L | |
| D | Allowance and tasks | L | **playtest build 1** |
| F1 | New fighters, motions and cast portraits in the game | M | |
| E | People of the three sects | L | **playtest build 2** |
| F2 | Rest of the art redo | XL | per step |

**Risks:** B removes a field that 38 events and the balance bot use; the bot must learn homes and examinations before D's numbers mean anything. C and D together need about 15 new events.

## 9. The main story without origins (proposal, needs your OK)
`DESIGN/04` and `05` give each origin its own secret. Without origins:
- **One secret for every hero:** you are the reincarnated formation master of the Jiuchong Sect, whose seed you carry. Old Liu can recognise you whichever home you choose.
- **The sect you join decides who hunts you:**
  - **Qingxu:** Elder Fang Ji sells "useless" servants to Xuesha as pill material. A weak root is in danger here.
  - **Xuanji:** Patriarch Qin Wuya wants a gifted disciple's body as his vessel. A single root is in danger here, so **hiding it can save your life**.
  - **Xuesha:** Sect Master Ku Rong turns promising disciples into puppets with a false core. He wants to make you the next one, instead of having already done it.
  - **No sect:** the hunters of the Heaven-Chosen rival and the Envoy's eyes find you first.
- The three origin prologues become one short prologue per home.
