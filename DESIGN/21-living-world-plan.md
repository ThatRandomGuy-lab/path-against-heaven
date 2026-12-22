# 21 · The new plan: a living world made from parts (2026-12-22)

State: **draft, waiting for your approval.** Nothing in it is built yet. Where it disagrees with an older design doc, this one wins.

## The game in one line
**You live the life of a cultivator in a world that goes on without you, and when you die your heir or disciple carries on.**

Two rules follow from that:
1. **The world makes the story.** We write people, places and text pieces, not acts.
2. **Everything is built from parts.** People, buildings and places use the same kits, so new content always matches.

## Your decisions
| Topic | Decision |
|---|---|
| Heart of the game | Life of a cultivator |
| Story | No fixed story. People act every month; the game turns what happens into events, using text pieces we write. Works offline, no AI while you play |
| Old plot (reborn formation master, black seed, sect villains, Heaven's harvest) | Hidden secrets to find or ignore |
| Direction | Fully free: the game never tells you your goal |
| The 12 written people, 60 scenes | Stay as special people, rebuilt from the kit with one or two parts only they have |
| World | 300 or more people with their own lives; five regions first, seven later |
| What people do | Rise and die · bonds · crime and revenge · power struggles |
| Regions | Continent map, then travel (time and danger, loading picture), then you **walk** through the region, 2–3 minutes across |
| Fights | On the spot, with today's combat |
| Buildings | Built from a parts kit. Entering one opens a painted room and menu |
| Time | Walking takes time: 1 minute = 1 day. Other actions cost days as today |
| Figures | Seen from the side, turning left or right |
| Bodies | Youth, adult, old, big and strong, heavy. Free sliders in creation |
| Death | Play on as heir or disciple. With neither, a stranger finds your legacy years later |
| Romance | Man and woman, both 18+. Any generated adult who wants to, plus 2 companions with written routes. Several partners are possible, and personality decides who accepts it |
| Children | Grow up in the world, take after both parents, playable from 15–16 |
| Adult scenes | Explicit text with portraits in the first finished version |
| New features for version 1 | Alchemy and crafting · allies in fights |
| Built features | All stay; they get better explanations |
| Sound | Basic sound early |
| Audience | Decided later. We keep the door open to share it |

## Version 1 is finished when
- [ ] all five regions can be walked, each with its own look, built from the kits;
- [ ] 300 people live, love, fight, rise and die there for 200 years without the world breaking or emptying;
- [ ] a life can go from 15 to death and on to an heir, a disciple or a stranger;
- [ ] alchemy, crafting and allies work;
- [ ] romance, children and the 2 companions work, with all age and family checks tested;
- [ ] nothing in the old art style is left on screen;
- [ ] there is music and sound everywhere;
- [ ] you have played it and said yes.

**Not in version 1:** founding your own sect, becoming elder or sect master, the other seven regions, the other six companions, front and back views, adult pictures, live AI text, Android.

## How we keep our direction
New ideas go to **Ideas / Backlog** in the roadmap first. We look at that list together only between milestones. If an idea goes in, we say what moves out or gets later.

## Milestones
Each one ends in a build you play. The next starts after your yes.

| # | Milestone | You can play | Size |
|---|---|---|---|
| **L1** | **Test region** | A small walkable piece of Qinghe: about 10 people and 5 buildings, all from parts | M |
| **L2** | **People kit**, new character creation, first sounds | Make your cultivator with sliders; everyone in the game is built from parts | L |
| **L3** | **Building kit** and the whole of Qinghe | One full region with town, village, sect and wild land | L |
| **L4** | **Living world**: 60 people, then 300 | People act on their own and events grow out of it | XL, split into L4a–L4d |
| **L5** | **Allies, alchemy, crafting** | Friends fight beside you; make your own pills and gear | L |
| **L6** | **Romance, children, legacy** | Love, family, death and the next life | L |
| **L7** | **Four more regions**, the secrets, 2 companions | The full first map | XL, one build per region |
| **L8** | **Finish**: last old art replaced, sound, balance, help texts | Version 1 | L |

L4 in steps: **a** monthly life of 60 people · **b** bonds, grudges and memory · **c** events from text pieces · **d** power struggles, then 300 people.

## L1 in detail
| # | Task | Priority | Needs | Size |
|---|---|---|---|---|
| 1.1 | Slot list for people: which parts sit on which bone, in which order, for figure and portrait. One file describes a person | High | – | S |
| 1.2 | **Painting test 1, people:** 3 hairstyles, 3 faces, 2 robes per gender, for portrait and figure | High | 1.1, your OK for the cost | M |
| 1.3 | Body shapes by stretching today's bodies: old, strong, heavy, and the sliders with safe limits | High | 1.1 | M |
| 1.4 | "Make a person" tool, and a sheet showing every hair with every face and robe | High | 1.2, 1.3 | M |
| 1.5 | **Painting test 2, buildings:** roofs, walls, doors, gate, fence, lanterns, signs, all from one angle | High | your OK for the cost | M |
| 1.6 | Five buildings from those parts: home, shop, tavern, clinic, village gate | High | 1.5 | M |
| 1.7 | Walking area at Willow Ferry: camera, solid walls, walking behind houses, click a known place to go there | High | – | L |
| 1.8 | Fights on the spot: beasts and bandits in the wild part; villagers flee or help | High | 1.7 | M |
| 1.9 | Clock: 1 minute = 1 day, morning to night light; stops in menus | Medium | 1.7 | S |
| 1.10 | 10 people with a daily routine; walk up to one and talk | Medium | 1.4, 1.7 | M |
| 1.11 | Tests, screens at all text sizes, Windows build, checklist | High | all | M |

**You decide after L1:** does the look hold together, is walking fun, is left and right enough, is the clock speed right.

## The two kits
**People.** One skeleton, already working: 16 pieces and all movements. Each piece becomes a slot that can be swapped, and the portrait uses the same list, so figure and portrait always match. Target per gender: 12 hairstyles, 8 faces, 8 eye sets, 8 robes, plus beards, scars, marks and jewellery. Hair, eyes, skin and cloth change colour in code. That is 6,144 different people per gender before colours and extras. A person also ages: grey hair and older faces.

**Buildings.** All pieces are painted from one angle, on one grid, in one light: walls, roofs, doors, windows, stairs, fences, signs, lanterns. Each sect gets its own colours and a few pieces only it has (Qingxu plain wood, Xuanji jade halls, Xuesha dark red). A place is a list of pieces, so a new shop or sect needs no new painting.

**No new whole-picture characters are painted** from now on. Today's 22 portraits stay in the game until the kit replaces them.

## The living world
- **300 people** have a face, personality, goals, opinions and memories. Up to 3,000 more exist only as numbers and become full people when you meet them. The first prototype ran this load at about 2 ms per month on a desktop.
- **Each month** everyone picks an action that fits their nature: train, work, court, steal, take revenge, compete for a seat.
- **An event** needs three things: something that happened, people with a reason, and a text piece that fits. Example: *Wen Zhao failed his breakthrough because you sold him a bad pill. He is proud and hot-blooded. Two years later he waits on the road.*
- **You hear about it** by seeing it, through friends, tavern rumours or the Chronicle.
- The journal lists what you know, never what you should do.

## Hard rules, checked in code
- Nobody has romance, sex or marriage before 18, neither you nor generated people. Your hero starts at 15–16, so at that age the sliders are only height, shoulders and weight; adult body options open at 18. Youth parts never appear in adult scenes.
- No romance between relatives. The family tree is kept across heirs, step-parents and step-children included. *Added by me:* also none with somebody you raised, or took as a disciple before they were 18.
- Forced content exists only on optional dark paths, behind the switch that is off by default.

## Filled in by me: tell me if any is wrong
| Topic | My choice |
|---|---|
| The 2 companions | **Hua Yeying** ♀ (31, appraiser and information broker) and **Ye Wuhen** ♂ (35, the assassin who doesn't kill you). Both already belong to Wanbao City, inside the first five regions |
| Bai Ruxue and Chi Yao | Also on the old list of 8, but you chose no romance with the 12. They stay as friends or enemies for now |
| First test place | Willow Ferry, the quiet village in Qinghe |
| Walking and lifespan | An hour of walking costs about two months of life. The clock stops in menus, talks and fights |
| Secret realms and hunting grounds | Stay separate places with their own entrance in the region |
| Current saves | Will stop working at L2 or L3. I'll tell you before it happens |

## Risks
| Risk | What we do |
|---|---|
| Walkable regions are the largest new work | L1 is small on purpose. If it isn't fun, the old plan with region maps you click still works |
| Building parts may not fit together; AI painting is weak at exact angles | Painting test 1.5 first. Backup: paint parts over simple 3D or drawn guides, which worked for hair and robes |
| Free sliders can break robes | Safe limits, and the sheet from 1.4 checks the ends |
| Generated events feel the same after a while | Many short pieces with conditions, a no-repeat memory, and a test that counts repeats over 100 lives |
| "Fully free" can feel aimless | The world comes to you: visitors, enemies, offers. We watch this at the L4 playtest |
| Paint budget | About 16,000 Buzz left. The older estimate for the full redo was 4,600–5,100; buildings come on top and get a price after test 1.5. Each batch is priced and approved first |
