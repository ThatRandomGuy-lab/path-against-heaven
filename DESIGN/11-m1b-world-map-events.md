# M1b: world map, travel, places and the event system (✅ approved 2026-12-20)

**Built on:** the approved Phase 3 (world), Phase 6 (time and travel), Phase 7 (events, director, 18+ rules) and Phase 9 (M1 scope).
**Your answers (question round, 2026-12-20)** are in the table below. Anything marked *proposed* is my default; change it at approval if you want.

## 0. Already done: M1a.2 fixes (from your M1a.1 playtest)

| You said | Done |
|---|---|
| Minor breakthrough too punishing | Each failed attempt adds **+15%** to the next try, and the bonus resets on success. An injury no longer lowers the chance; it still halves your gains while it lasts. The breakthrough screen shows the bonus. |
| Hunts too hard and too long | **Beast damage is halved** on every ground; kings stay hard. Hunts have **3 packs on a smaller map** (5/7 of the old size), about 1–2 minutes. Insight per hunt stays the same as before. |
| Side effect (your call: accept) | Lives reach Foundation sooner: genius 24.6, demonic 27.3, mortal 51.9 (was 26.3 / 31.5 / 55.1). The balance targets moved with it. |

## 1. Your decisions

| Topic | Decision |
|---|---|
| Regions | **Starter five:** Qinghe Kingdom, Yunmu Mountains, Xuezhao Marsh, Baishou Forest, Wanbao City. The other 7 regions come with later content. |
| Map | **Painted ink map, click to travel** (Tale-of-Immortal style). Your token walks the road while days pass, and events can fire on the way. |
| Hunting grounds | **Spread by theme:** Baishou Forest Edge in Baishou Forest; Iron-Tusk Hills in Qinghe; Rockfall Ravine and Thundercloud Cliffs in the Yunmu Mountains; Mistvenom Marsh at Xuezhao's edge. |
| Caves and qi | **Caves are places, and you can seclude anywhere.** Seclusion speed is the location's qi density. |
| Seclusion outside a cave | Same speed, but **far more interruptions** (beasts, robbers, curious cultivators). |
| Events | **About 25 greybox Ink events**, each with **its own painted illustration**. |
| Encounters | **All four:** travel ambushes, ruins and secret caves, missions and bounties, world events. |
| Ruins | **Event chain plus 1–3 real fights** (rooms, traps and riddles as choices; guardians as fights; treasure at the end). |
| Shops | **In towns and sects:** you travel to shop, and prices and stock differ by place. |
| 18+ | **Guard plus 2 test scenes:** the 18+ toggle and the age/consent guard wired into the event player, plus two scenes you can decline. |
| Split | **Two builds:** M1b first, then M1b.2. You playtest in between. |
| Early hunts (asked during the build) | **Sect training grounds:** the genius and the demonic start at Qi Condensation 1 far from any low ground, so Xuanji keeps a **Beast Garden** and Xuesha the **Blood Pens** (QC 1–6, members only, no king). |

## 2. The map

- **One painted map** of the eastern Liufang continent holds the starter five (ink-wash style, generated, ~10–20 Buzz with rerolls).
  - Roads, location nodes, region names and your token are drawn on top by code, so places can be added later without new art.
  - The other 7 regions sit in the mist at the map's edge as unexplored shapes until their content arrives.
- **Travel:**
  - Click a location to see its route, the days it takes and the danger, then go.
  - Your token walks the road and the calendar runs.
  - Each **leg** (node to node) can roll a travel event.
- **Travel time** (approved in Phase 6):
  - Inside a region: 1–6 days a leg.
  - Between regions: 2–8 weeks.
  - Flying treasures shorten it later.
- **On the road you cultivate passively at 20%** of seclusion speed (meditating while you walk; your choice). At the cave the rate stays 40%.

### Locations (greybox: 4–5 per region)

| Region | Band | Locations (qi density) |
|---|---|---|
| **Qinghe Kingdom** (mortal start) | QC 1–8 | Qingxu Sect: your servant hut, a cave (1.0) · Qinghe City: market, inn, tavern (0.6) · Willow Ferry village (0.7) · **Iron-Tusk Hills** (hunting ground, 0.9) · Old Shrine (ruin, M1b.2) |
| **Baishou Forest** | QC – CF | **Forest Edge** (hunting ground, 1.0) · Hunters' Camp: small market, buys materials well (0.8) · Spirit Spring (rare event spot, 2.0 while it lasts) · Deep Forest (closed: "beyond your realm", for later) |
| **Yunmu Mountains** (genius start) | QC 8 – FE | Xuanji Sect: your golden-disciple cave (1.0), sect store · Cloudmist Town: market (0.7) · **Rockfall Ravine** (1.0) · **Thundercloud Cliffs** (1.2) · Hermit's Peak (find a cave by event) |
| **Xuezhao Marsh** (demonic start) | FE – CF | Xuesha Sect: your inner-disciple cave (1.0), sect store · Puppet Village: dark market (0.7) · **Mistvenom Marsh** (hunting ground at the edge, 1.0) · Blood Altar (ruin, M1b.2) |
| **Wanbao City** | all | Grand Market: biggest stock, best prices for materials; auctions later (0.6) · Quiet Rooms: rent a cultivation room (1.2) · Bounty Board (M1b.2) · Tavern: rumours (0.6) · Pleasure House (18+ test scene) |

- **Starting caves are 1.0** (confirmed). Cultivation was balanced on that, and the origin's advantage already sits in its root.
- **Better places:**
  - Rented Quiet Rooms (1.2, stones per month).
  - Found caves (1.1–1.5, by events).
  - Short-lived spots such as the Spirit Spring (2.0).
  - Spirit veins, sect founding and formation arrays come later.

## 3. Places and screens

- **At a location** you see a location screen with its actions:
  - Seclude here (open air, or a room or cave if you have one)
  - Hunt (hunting grounds)
  - Market (towns)
  - Sect store (your own sect)
  - Rest
  - Talk or rumours (tavern)
  - Map (travel)
- **Your cave** is the same cave screen as now, at its location. You can own more than one cave and seclude in any you own or rent.
- **Open-air seclusion:** same speed, but the interruption chance is ×3. Interruptions become real events (a curious beast, a thief eyeing your pouch, a passing cultivator).
- **Markets:**
  - Every town has a market; your sect store is at your sect.
  - Stock and prices differ by place:
    - Wanbao has everything and buys materials at +25%.
    - The Hunters' Camp buys materials at +15%.
    - Small towns have less stock.
  - The cave's market buttons are removed: you travel to shop.
  - **A travelling peddler** (your choice) visits your cave now and then (about once every 2–4 months, for a few days). He sells a few basic pills and quick items at +30% prices, and buys materials at −20%.

## 4. Event system

- **Event player:**
  - An illustration, novel-style prose, and 2–4 choices.
  - Gated choices (realm, art, item, stat, origin) show greyed out with a hint.
  - An outcome can:
    - start a fight (the real combat scene, then back into the story);
    - give or take items, stones, insight or materials;
    - injure you;
    - cost time;
    - set flags;
    - move you to a place.
- **Ink:** events are Ink scripts with the tags approved in Phase 7 (`id`, `region`, `weight`, `cond`, `once_per_world`, `cooldown`, `cg`, `adult`). The inkgd runtime was proven in M0.
- **Triggers:** travel leg, entering a location, the monthly world tick, seclusion interruption, rest.
- **Director:** follows the Phase 7 rules:
  - Filter by conditions, multiply by weight, then pick.
  - Raise interesting events after quiet months.
  - Suppress repeats of the same type.
  - Respect the **event density** setting (Calm ×0.6, Normal ×1, Eventful ×1.5), added to the settings menu.
- **Journal:** active missions with deadlines (M1b.2), rumours heard, and the **Chronicle**, your life written as short prose from the log.
- **18+:**
  - An **18+ toggle** in the settings menu, off by default, asked once on first launch.
  - The **age/consent guard** (`adult_ok`) runs before any adult knot. If the toggle is off or the guard fails, the scene is skipped with neutral text.
  - Two test scenes, both clearly adult characters, both decline-able, sensual and fading at the peak as approved:
    - a courtesan at the Wanbao Pleasure House;
    - a travelling cultivator met on the road.
  - Their illustrations are suggestive, not explicit, matching the approved style until you switch scenes to explicit (backlog).

## 5. Encounters

| Type | M1b or M1b.2 | How it plays |
|---|---|---|
| **Travel ambushes** | M1b | Rogue cultivators or bandits on a road. You can talk, pay, flee (a speed check) or fight. The fight is a small road arena with 1–3 human cultivators scaled to the region's band. They drop their real inventory. |
| **World events** | M1b | Rumours arrive 1–2 months before, then the event, then its aftermath. **Baishou Beast Tide:** beasts flood the Qinghe border; hunts give double cores; Willow Ferry asks for defenders; prices rise. **Xuesha raids on Qinghe roads:** more ambushes, dark-market goods. |
| **Ruins and secret caves** | M1b.2 | Event chains with 1–3 guardian fights and a treasure (manual, pill or cave abode): Old Shrine (Qinghe), a collapsed cave abode (Yunmu), the Blood Altar (Xuezhao). |
| **Missions and bounties** | M1b.2 | Sect mission board: hunt, gather, deliver, escort, for contribution points spent at the sect store. Wanbao bounty board: wanted rogue cultivators, as a fight plus a reward. Deadlines in game time. |

## 6. The ~25 events

**M1b (16):**
1. The ferryman's toll (travel, Qinghe)
2. A village begs for help against a boar (enter, Qinghe → fight)
3. Spirit herb under a sleeping beast (Forest Edge)
4. The hunters' tale: where the king sleeps (Hunters' Camp)
5. The elder's test (Xuanji Sect, genius)
6. The hermit's chess game: win a cave (Hermit's Peak)
7. The puppet master's offer (Puppet Village)
8. A Wanbao pickpocket (Wanbao)
9. Ambush: a rogue demands a toll (travel, any)
10. Ambush: bandit cultivators at the pass (travel, Yunmu or Xuezhao)
11. Open-air seclusion: a curious beast
12. Open-air seclusion: a thief eyes your pouch
13. Rest: the black seed stirs (mortal only)
14. World event: Baishou Beast Tide (rumour → event → aftermath)
15. 18+ test: the Pleasure House (Wanbao, decline-able)
16. 18+ test: a travelling cultivator (road, decline-able)

**M1b.2 (~10):**
- 3 ruin chains (Old Shrine, collapsed cave abode, Blood Altar)
- 4 mission templates (hunt, gather, deliver, escort)
- 2 bounties
- the Xuesha raids world event

## 7. Art (per-event illustrations: your choice)

| Item | Buzz (estimate) |
|---|---|
| Painted world map (ink style, 2–3 tries) | 10–20 |
| 16 event illustrations for M1b (WAI-illustrious for scenes with people, DreamShaper for places; 2 tries each) | 80–130 |
| 10 event illustrations for M1b.2 | 50–80 |
| Location backdrops for the location screen (one per location type: town, sect, wilds, camp, city) | 10–15 |
| **Total** | **≈ 150–245** of the remaining ~18,700 |

## 8. Tasks

| # | Task | Size |
|---|---|---|
| b.1 | World data: regions, locations, roads, qi, services; save v4 (position, caves owned/rented, rumours, journal, event state) | M |
| b.2 | Painted map and map screen: nodes, roads, route preview, token travel, time passing | M |
| b.3 | Location screen and cave integration; seclude anywhere; open-air interruptions | M |
| b.4 | Markets per town (stock and prices), sect store at your sect, hunting grounds as places | S |
| b.5 | Ink event player UI: illustration, prose, choices, gates, external functions, fight hand-off and return | L |
| b.6 | Trigger pools, director, event density setting | M |
| b.7 | Travel ambush arena (1–3 humans with real inventories) | S |
| b.8 | World events: monthly tick, rumours, Beast Tide | M |
| b.9 | Journal and Chronicle | S |
| b.10 | 18+ toggle, first-launch prompt, age/consent guard in the player, 2 test scenes | S |
| b.11 | Write the 16 M1b events in Ink, plus the linter | L |
| b.12 | Art: map, 16 illustrations, location backdrops | M |
| b.13 | Balance bot (travel time, density, road passive), tests, builds, report | M |

**M1b.2** (after your playtest): ruins, missions and bounties, the Xuesha raids world event, ~10 events and their art.

## 9. Risks and impact

- **Pace:** travel costs time, and you age on the road.
  - The balance bot will include travel. If lives grow too slow, the road passive or travel times can be tuned.
  - Shopping now needs a trip, which matters most for the Foundation Pill.
- **Writing volume:** 16 events is about one writing session. The ~150 events of M2 follow the approved writing order.
- **Map art:** generated maps can come out cluttered. Roads and nodes are drawn by code, so a plain painted landscape is enough.
- **Scope:** M1b is large, about 13 tasks. M1b.2 holds the content-heavy encounter types so you get a playable map sooner.
