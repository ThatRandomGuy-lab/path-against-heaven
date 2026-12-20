# M1b report: world map, travel, places and events

**Status:** built, all 11 test suites pass, ready for your playtest.
**Design:** `DESIGN/11-m1b-world-map-events.md` (approved).
**Art spend:** 99 Buzz this pass. The project total is 1,366 charged, plus 4 still waiting for a refund, out of 20,000.

## Builds (PC)

| Build | File |
|---|---|
| Windows | `builds/path-against-heaven-m1b-windows.zip` |
| Linux | `builds/path-against-heaven-m1b-linux.tar.gz` |

- Saves from M1a.2 still load: your cultivator wakes in their origin's sect cave.
- On first launch the game asks once about 18+ content. It is off unless you turn it on, and you can change it in Settings.

![screens](../art/m1b_screens.jpg)

## What you can do now

| Feature | How it works |
|---|---|
| **World map** | A painted ink map of the eastern Liufang continent with the starter five regions: Qinghe, Baishou, Yunmu, Xuezhao and Wanbao. The seven later regions sit in the mist at the edges. 19 places, roads labelled with their travel days, and your red seal as the token. |
| **Travel** | Click a place to see its route, days and danger, then travel. Your token walks the road leg by leg while the calendar runs. You cultivate at 20% on the way, and an event can fire on any leg. A journey saved on the road continues where it stopped. |
| **Places** | Each place has its own screen: a painted backdrop, its qi density, and only the actions it offers. These are seclusion, hunting, the market, your sect store, Quiet Rooms, the tavern, the Pleasure House (18+) and rest. |
| **Caves and seclusion** | Your starting cave is at qi 1.0. You can seclude anywhere at the place's qi, but in the open the interruption risk is ×3, so you are stopped more than twice as often (measured over 40 one-year seclusions: 20 interrupted in the open vs 9 in a cave). Wanbao's Quiet Rooms rent for 40 stones a month at qi 1.2. Winning the Hermit's Peak chess game gives you a qi-1.5 cave. |
| **Markets** | Shops are in towns and sects, and you travel to shop. Wanbao is the cheapest and pays +25% for materials. The Hunters' Camp pays +15% for materials. Small towns stock less. Your sect store is at your sect. The **travelling peddler** stops at your starting cave every 2–4 months for 5 days, at +30% prices. |
| **Hunting grounds** | The grounds are spread by theme: Baishou Forest Edge, Iron-Tusk Hills (Qinghe), Rockfall Ravine and Thundercloud Cliffs (Yunmu), Mistvenom Marsh (Xuezhao). There are also the two new **sect training grounds** (QC 1–6, members only): Xuanji Beast Garden and Xuesha Blood Pens. |
| **Events** | **18 illustrated Ink events.** Each has its own painted picture, novel-style prose and 2–4 choices. Choices you can't take yet are greyed out with the reason. Fights start the real combat and the story continues after it. |
| **Director** | It picks events by trigger (travel leg, entering a place, rest, tavern, interrupted seclusion), by place and by condition. After quiet months it raises the odds, it avoids repeating the same kind of event, and it follows the **event density** setting (Calm / Normal / Eventful). |
| **Road ambushes** | Rogue cultivators and bandits on the road. You can pay, talk, flee or fight. The fight is a small arena in the region's look. Human foes scale to you but never drop below the region's danger, and they drop their real inventory. |
| **World events** | Every world event is rumoured first, then happens, then leaves an aftermath. **Baishou Beast Tide:** hunts on the Qinghe border give double cores, Qinghe prices rise 20%, and Willow Ferry begs for defenders. The town remembers whether you came. The **Spirit Spring** sometimes runs with qi (2.0) for three months, and the Baishou hunters can show you how to wake it. |
| **Journal** | Rumours you have heard, missions (from M1b.2), and the **Chronicle**: your life's milestones, year by year. |
| **18+** | A toggle (asked once, off by default) and the age/consent guard in the event player. The two test scenes, Yue Lan at the House of Drifting Lanterns and a wandering cultivator at a roadside fire, are adults (27 and 29/31), consensual, can be declined, and fade at the peak. **Your cultivator must be 18 or older:** new lives start at 15–16, and the director offers no adult event before 18. |

## The 18 events

![events](../art/m1b_events.jpg)

| Where | Events |
|---|---|
| Qinghe | The Ferryman's Toll · Boars in the Fields · The Defence of Willow Ferry (Beast Tide) |
| Baishou | The Herb Under the Sleeping Wolf · Stories Around the Hunters' Fire |
| Yunmu | The Elder's Test (genius only) · The Hermit's Chess Game |
| Xuezhao | The Puppet Master's Offer |
| Wanbao | A Hand in Your Sleeve · Talk Over Wine (any tavern) · The House of Drifting Lanterns (18+) |
| Roads | A Toll on the Road · Bandits at the Pass · A Fire on the Road (18+) |
| Seclusion / rest | A Beast in the Night · A Thief at the Edge of Your Senses (open air) · A Knock on the Cave Door (disciples) · The Black Seed Stirs (mortal, rest) |

## Decision made during the build (your answer)

- **Sect training grounds.** The genius and the demonic start at Qi Condensation 1, but the grounds near them are QC 7–12 and QC 10–15. You chose training grounds: Xuanji's Beast Garden and Xuesha's Blood Pens (QC 1–6, members only, no king).

## Balance (cultivation pace, with travel)

The balance bot now walks to its hunting ground and back, and the mortal walks to Qinghe City to buy the Foundation Pill and Qi Gathering Pills.

| Origin | Reaches Foundation at | M1a.2 (no map) |
|---|---|---|
| Genius | 25.8 | 24.6 |
| Demonic | 28.2 | 27.3 |
| Mortal | 60.3 | 51.9 |

- **Play time:** 48–64 minutes per Qi Condensation life.
- **Why the mortal is slower:** shops and hunting grounds now cost travel. The mortal is back near M1a's original 60–90 target.

## Tests

11 suites pass:

| Suite | Covers |
|---|---|
| `test_world` | Map data and roads, shortest routes, qi by place, road passive, markets and prices, Quiet Rooms, Beast Tide, peddler, open-air interruptions, training grounds, save v4 and migration |
| `test_events` | Every event played 10 times with random choices (180 plays, no dead ends), locked choices, the 18+ toggle and age guard, director filters, cooldowns and once-only events |
| `test_travel_flow` | A real journey on the map screen |
| Earlier suites | The M1a and M1a.1 checks |

- The **Ink build tool** (`tools/inkc/ink_build.js`) compiles the events and refuses to build if:
  - a tag is unknown;
  - an event has no title or picture;
  - a condition uses an unknown name;
  - **an adult event never calls the age/consent guard** (checked: it fails as intended).

## Known limits

- Event art comes from WAI-illustrious. A few pictures are close rather than exact (the hermit sits at a table without visible stones; the ferry under the Beast Tide shows no beasts).
- Each event has one picture. Gender-specific pictures (the roadside fire) show the scene without the person.
- You can't choose other characters' looks yet. Player-specific art waits for the final protagonist designs in M2.

## Next

1. **Your playtest of M1b.** Travel between regions, seclude in the open and in a cave, shop in two towns, meet a few events. If you enable 18+, a cultivator of 18 or older can visit the House of Drifting Lanterns.
2. **M1b.2** (already designed):
   - ruins as event chains with guardian fights;
   - sect mission boards and the Wanbao bounty board;
   - the Xuesha raids world event;
   - about 10 more illustrated events.
