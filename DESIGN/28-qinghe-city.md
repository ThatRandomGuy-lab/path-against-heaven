# 28 · Qinghe City 清河城 (L3.1)

State: **decided with you 2026-12-22 (two question rounds). All parts (a to e) are in the game.** Picture: `DESIGN/shots/kit/qinghe_city.jpg`. Art tool: `tools/building_parts/city.py`.

## Your decisions
| Topic | Decision |
|---|---|
| Layout | Three districts: East Market, Upper Town, Harbour |
| Buildings | Weapon and pill shops, auction house, city lord's hall, pleasure house; plus store, tavern, clinic, homes, gate |
| People | 30, with small requests |
| Why come here | Trade: the best choice in the region, and prices that move |
| Auction | Live bidding against others |
| Prices | Up to about 40% up or down, each with a reason |
| The infamous | Step by step: stares, a fine, arrest |
| Art | By mix and match. Up to 60 Buzz was allowed; **0 was needed** |

## The three districts
| District | Places | From what the ground is made |
|---|---|---|
| **East Market 东市** | Hundred Goods Store 百货铺, Cold Iron Smithy 寒铁铺, Returning Spring Pill Hall 回春堂, Drunken Moon Tavern 醉月楼, Jade Hammer Auction House 玉槌拍卖行, city gate | The painted ground from before |
| **Upper Town 上城** | City Lord's Hall 城主府, clinic, Moon-Viewing Pavilion 望月楼, town houses | An unused painting (tower, moat, stairs), a terrace, trees in blossom |
| **Harbour 清河埠** | Merchants' Guild 商会, Boatmen's Inn 客栈, the quay, Boatmen's Row (homes; your room if you live here) | The river of an unused village painting, a paved quay, junks |

- Three buttons on top switch the district; keys 1 to 3 do the same. Switching costs no time.
- The one long market list is split: goods in the store, gear at the smithy, pills in the Pill Hall, beast materials at the guild. Prices are the same as before.
- "Cultivate & tasks" still opens the old page, with the whole market in one list.

## 30 people
| District | Who |
|---|---|
| East Market (12) | storekeeper, fruit seller, cloth seller, weapon smith, journeyman smith, pill master, pill hall clerk, tavern keeper, storyteller, auctioneer, appraiser, gate captain |
| Upper Town (9) | city lord, hall clerk, city physician, physician's helper, mistress of the pavilion, zither player, scholar, rich widow, gardener |
| Harbour (9) | guild master, guild accountant, innkeeper, cook, harbour master, boat builder, fish seller, dock foreman, river pilot |

Same rules as in Willow Ferry: made by dice of their own, all adults, they move around, grow old, die and are followed by others. Rich people wear better robes.

## b · Prices (in the game)

| Cause | What moves | How much | How long |
|---|---|---|---|
| Xuesha raid | healing pills, talismans up; pelts down | +25 to +40% | while it lasts, then fading over 60 days |
| Beast tide | weapons, armour up; beast materials down | +20 to +35%, −30% | the same |
| Harvest (autumn) good or bad | herbs, vitality pills | −20% or +25% | one season |
| River in flood (spring, some years) | everything that comes by boat | +15% | 30 days |
| You sell a lot of one thing | that material | −4% per piece above five, at most −40% | back to normal in 60 days |

- An arrow and a short reason beside each price. The guild has a board with everything that is unusual now.
- The tavern hints one month early. Listening pays.
- Safety: buying and selling the same thing never makes money on one day. The simulated lives must not reach Foundation earlier because of trade.

**As built** (`project/scripts/core/prices.gd`; shops, board, tavern, traders' talk and tests all read this one list):

| Cause | Exact numbers |
|---|---|
| Raid | Meridian Healing Pill +40% · Vitality Pill and talismans +25% · pelts and hides −25% |
| Beast tide | weapons +35% · robes, boots, belts, hairpins +20% · beast materials −30% |
| Harvest | each year 30% good, 25% poor · good −20%, poor +25% · autumn, then fading over 60 days |
| High water | 30% of the years, 30 days in spring · boat goods +15% |
| All together | never more than 40% up or down |

- Where: the city's shops and the guild, and the village shop and clinic of Willow Ferry. Other regions keep their old prices.
- Selling: "Sell ×5" and "Sell all" buttons. Small lots or one big lot bring the same.
- Harvests and high water use dice of their own, so they never change the rest of a life.
- Checks: 4,228 in `tests/test_prices.gd`, among them 12 years of days with four levels of Charm: the cheapest shop always asks more than the best buyer pays.

## c · Auction (in the game, `shots/kit/auction.jpg`)
- One day every four months, 4 to 6 goods: gear, rare pills, a manual now and then, materials. The list hangs out ten days before.
- Three to five rivals with a face, a purse and a temper: careful, greedy, proud, sly (drives you up and drops out). You raise a little, raise a lot, or stop.
- You can hand in up to two finds of your own; the house keeps 10%.
- Outbid a proud rival by a lot, and about one time in three they wait for you on the road: a fight, or you talk or pay your way out. *(Your choice: "Sometimes an ambush".)*

**As built** (`project/scripts/core/auction.gd`, hall `scripts/ui/auction_panel.gd`):

| | |
|---|---|
| Sale days | day 75, 195 and 315 of each year; you can stay at the inn until the list, and until the sale |
| Goods | spirit-grade gear and artifacts, sometimes earth grade (more often once you reach Foundation); rare pills; a manual; a bundle of materials. The best comes last. No Foundation Pills |
| Bidders | nine regulars per life, 3 to 5 come each time. They grow old, die and are followed by others |
| First price, steps | half of the worth; one step = 5% of the worth; "raise by a lot" = five steps |
| What it costs you | without you things go for about 83% of their worth; step by step you pay about 99%; big raises about 113%, but the careful give up |
| Sly ones | bid against you up to 90% of the worth, then stop smiling and stop bidding |
| Your eyes | a Truth-Seeing Eye reads everybody's limit; Divine Sense 20 sees who is close to the end |
| Your finds | up to two; about 64% of the worth, never above 72%, minus the house's tenth. A shop pays 40%. No sale can beat what a shop asks, so buying to resell does not pay |
| You stay away | the house sells your finds and keeps the money for you |
| The proud loser | only after a big raise against a proud bidder, one time in three, for 40 days: talk (Charm 18 works for sure), pay 40% of the price, or fight two hired blades. Beat them, and that bidder is careful from then on |

Checks: 13,152 in `tests/test_auction.gd`.

## d · The law (in the game, `shots/kit/law.jpg`)
| Infamy | What happens |
|---|---|
| under 30 | nothing |
| 30 to 59 | stares, prices +10%; people talk less |
| 60 to 99 | a fine at the gate, 1 spirit stone per point |
| 100 and more | guards want to arrest you: pay double, talk (Charm), flee, or fight |

- City jobs and good deeds bring infamy down (−5 to −15 each). The tavern and the harbour still deal with you.
- A lost fight means the cells: 60 days and half your spirit stones, never your gear. Infamy −40 after that. *(Your choice: "60 days in the cells".)*

**How it works in the game** (`project/scripts/core/city_law.gd`, events in `qinghe_city.ink`; *numbers filled in by me*):
- The +10% counts only when you buy, only in the city, and the price says so: `(▲ your name)`. What you sell brings the same as always.
- The gate asks when you arrive. After the fine, or after paying double, it leaves you alone for 60 days; after talking or winning a fight for 30; after slipping in by the harbour for 20.
- Fine: pay, turn out your purse if it is too thin (they take what there is, never more), or come in by the harbour (half the time it works, half the time it costs half as much again).
- Arrest: pay double · laugh it off (Charm 25) or say that it is a mistake (a chance that grows with Charm) · run (about half the time you end up in Willow Ferry, and next time they still wait) · hold out your hands · fight. A won fight lets you in, but infamy +15.
- The fine does not mend your name. Only work, good deeds, time and the cells do.

| Work at the City Lord's Hall (each once in 30 days) | Pay | Infamy |
|---|---|---|
| Ten nights on the wall; some nights bring a boat without a light, and a bribe | 10 stones | −5 |
| Clear the river road of robbers (a fight) | 30 stones | −10 |
| Mend the river wall, twenty days | none | −15 |

- Pictures: five new event pictures by mix and match (`tools/places/events.py`): city gate, cells, wall at night, river road, river wall. 0 Buzz.

## e · Small wishes (in the game, `shots/kit/wishes.jpg`)
- Two or three of the 30 have a wish each month *(your choice)*; a small mark in the People list shows who: bring something, carry a letter to another town, find out who steals from the stall, settle a quarrel. One at a time.
- Reward: 3 to 15 spirit stones or a small thing, and they remember it: a friendlier greeting, a small discount, a tip.

**How it works in the game** (`project/scripts/core/wishes.gd`, two events in `qinghe_city.ink`; *numbers filled in by me*):
- **People** lists the wishes of the month first. A red mark means "has a wish", a gold one "waits for you". The mark also shows beside a place's menu. Talk to them to hear it and to promise.
- They wait 90 days. You can say that you cannot do it, at no cost.

| Wish | What you do |
|---|---|
| Bring something (14 people) | hides, bones, a tusk, a feather; they always pay more than the usual price |
| Carry a letter (5 letters) | to Willow Ferry or the Hunters' Camp, then come back and tell |
| Somebody comes at night (8 people) | one night, one clue, three guesses; Divine Sense 18 sees everything |
| Settle a quarrel (12 pairs) | Charm 15, a joke (half the time), five stones on the table, or take a side |

- A good deed also mends your name (infamy −5).
- A friend greets you warmly even when the city looks away, and gives a tip: what sells well now, when the next auction is, who else has a wish. Each friend among the seven traders takes 2% off the city's prices, 6% at most, and the price says so: `(▼ your friends)`.
- When somebody dies, the next one in that job has to get to know you first.
- The city lord never asks. Below infamy 30 everybody may ask you; above it only the tavern, the harbour and your friends.

## The pleasure house
Wine, zither, gossip: three pieces of news for 6 spirit stones (a tavern gives one or two for 3). The door is closed to you until you are 18, checked in code. For now nothing more happens there; adult scenes come with romance (L6), behind the same check.

## Tests
`test_town`: every place in every district can be clicked, opens its menu and closes again; 30 people with different names through 300 years; the split shops sell exactly what the old market sold; the pavilion is closed at 17 and open at 18. `test_prices`, `test_auction`, `test_law`, `test_wishes`: one for each part b to e. Screens group `city`.
