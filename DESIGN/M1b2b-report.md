# M1b.2b report: playtest fixes, talent functions, paper doll, demonic path, body forging (build 2 of 3)

Built 2026-12-21 from `DESIGN/14-m1b2a-playtest-talent-functions.md`, which you approved as one build, plus the 2b part of `DESIGN/13-m1b2-identity-world.md`.

## Builds

| Platform | File | Size |
|---|---|---|
| Windows | `builds/path-against-heaven-m1b2b-windows.zip` | 95 MB |
| Linux | `builds/path-against-heaven-m1b2b-linux.tar.gz` | 88 MB |

- **Saves:** 2a saves load. The old single "accessory" slot is emptied and its item goes back to your bag; drag it onto a ring or pendant slot. For the cleanest test, start a new life.
- **Smoke test:** the Linux build ran 25 s with no script errors.

## Your 12 notes from the 2a playtest

| # | You asked | Done in 2b |
|---|---|---|
| 1 | Font too small | Text is **+20% by default**. **Settings → Text size** offers 100% / 120% / 140% and applies to every screen. The combat HUD scales a little less, so it does not cover the field. |
| 2 | Bars left and right on wide screens | Backgrounds, place paintings and the battlefield **fill the whole window**. Panels stay centred; HUD groups stick to the screen edges. Checked at 1920×1080 and 2520×1080 (21:9). |
| 3 | Light text on light paper | All text on parchment uses **dark ink**, and the body font is heavier (600). Coloured names are darkened until they read. |
| 4 | Root, physique, bone and eyes should do real things | Every root and talent now has **unique functions**: 5 generating combos, clashes, resistances, place affinity, element switching, and a function per talent. Details below. |
| 5 | Attack / HP / armour / defence on Overview | Overview opens with a **Combat summary** grid (Attack, HP, Qi, Defence, Crit, Move, Divine Sense, flying swords) and an attributes grid. |
| 6 | Return button off-centre, wrong words | The result box is **centred** and themed. It says **"Continue"** after map or hunt fights, and **"Back to <place>"** when you fought where you stand. |
| 7 | Cursed physique too harsh | Deadlines **grow with realm** (table below). |
| 8 | Maximize / Minimize / Exit duplicate the window's own buttons | **Removed** from the hub and map. Display mode is in Settings; Quit stays in the menus. |
| 9 | Events show Foundation foes to a low-level player | Event and ambush foes **take their realm from yours**: a bandit is "QC 6" when you are QC 5. The Rogue Elder appears only from QC 12. |
| 10 | Foundation from QC10, better beyond, max QC15 | Done, with **grade caps** (below). |
| 11 | Fighting ground cluttered | **Two corner landmarks, two edge rocks and one decal**; the centre stays open. Small decals are halved. |
| 12 | Failed-breakthrough bonus | **+25%** per failed attempt in a row (was +20%). |

## Foundation from Qi Condensation 10

| Layer | QC 10–11 | QC 12–13 | QC 14–15 |
|---|---|---|---|
| Foundation quality points | +0 / +6 | +12 / +18 | +24 / +30 |
| Best possible grade | Standard | Superior | Perfect |

- The **breakthrough dialog** shows both choices (minor layer or Foundation) with the cap and points for your layer.
- **Immortal Bone** adds +10 quality at every major breakthrough.

## Curses

| Curse | In Qi Condensation | After major breakthroughs | Cure / master |
|---|---|---|---|
| Severed Yin Meridians | death at age **40** | Foundation 100 · Core 220 · Nascent 450 | Sun-Flame Fruit, or **body forging, Meridians stage** |
| Calamity Poison Body | max HP −**2%** a year | each realm halves the rate and the erosion so far | Poison-Sealing Pills, the serpent core |
| Heaven-Envied Body | Jealousy wave at Foundation | failing it costs **5 years**, not your life | survive it |
| Burning Blood Body | lifespan −**25%** | Foundation −15%, Core −10% | Frost Spirit Jade halves it; **body forging, Blood stage** masters it |

## Roots: what they do now

- **Element switch:** the Arts tab can switch your basic attack to any element in your root. A Chaos Body can pick any of the five.
- **Generating combos.** Each pair of elements next to each other in the generating cycle turns on a passive:

  | Pair | Passive |
  |---|---|
  | Wood + Fire | burns last 50% longer |
  | Fire + Earth | Earth hits leave burning ground |
  | Earth + Metal | armour-break lasts twice as long, +5% crit |
  | Metal + Water | Water shots pierce one more foe |
  | Water + Wood | heal-on-hit doubled |

- **Clashes:** each overcoming pair in your root makes techniques cost **+5% qi**.
- **Resist / weak:** you take −15% from your own elements and +15% from the element that overcomes yours.
- **Place affinity:** every place has elements, shown on the map and in the hub.
  - Seclusion is faster where the place matches your root; the Talents tab shows the multiplier "here ×n".
  - A place whose element overcomes yours is slower: a Metal place gives a Wood root ×0.85.

## Talent functions (highlights)

Tags: [C] cultivation · [W] world · [F] combat · [A] arts and crafts.

| Talent | Function |
|---|---|
| Primordial War Body | [C] no fight-fatigue on battle insight; beast kings give +50% insight |
| Vajra Body | [F] no stun or knockback above half HP; [A] forging at half cost, failures never injure |
| Medicine King Body | [W] pills cost 20% less; Qi Gathering Pills +50% |
| Thunder Body | [C] surviving a tribulation fills half your next bar; lightning hits restore qi |
| Tyrant Body | [F] rage meter: 5 staggering hits at +30% |
| Immortal Physique | [C] qi vortex in seclusion; failed minor breakthroughs never injure |
| Nine Yang / Nine Yin | [F] burning / chilling aura; [C] Fire / Water places ×1.3 |
| Innate Sword Body | [F] sword-intent stacks (pierce + crit) |
| Heavenly Fiend Body | [F] 5% lifesteal; [C] demonic yields +30%, less impurity |
| Ethereal Soul Body | [F] soul attacks ×1.5 |
| Ancient Emperor Physique | [W] human ambushers may kneel and pay (40%, 60% awakened) |
| Innate Dao Embryo | [C] insight events twice as common, each +1 Comprehension |
| Kirin Bone | [W] about once a year a fortunate encounter brings stones; loot +15% |
| Dragon Bone | [F] lesser beasts deal −20% and a quarter of them flee |
| Sword Bone | [F] last stand below 30% HP: hits ×3 for 4 s |
| Dao Bone | [C] a failed minor breakthrough loses no base |
| Rebel Bone | [F] +1% power per 10 Heaven's attention (max +25%) |
| Jade Marrow Bone | [C] impurity purges ×2, pills +25%; [A] graft success up |
| Phoenix Bone | [F] Rebirth Flame once per fight, Nirvana once per life |
| Immortal Bone | [C] +10 foundation quality at every major breakthrough |
| Spirit-Seeing Eye | [W] a hidden spot glints on the map each month |
| Hawk-Spirit Eye | [W] spot ambushes and take a detour (+1 day) |
| Fiend Eye | [W] weaker foes sometimes flee |
| Double Pupils | [F][A] defeat a human cultivator and copy their basic art |

The **Talents tab** lists every function next to its passives. Functions marked "(2c events)", "(arts phase)", "(crafts phase)" or "(companions phase, 18+)" are stored now and switch on with those systems.

## Equipment: 11-slot paper doll

- **Slots:** head · robe · belt · boots · weapon · pendant · ring ×2 · artifact ×2 · flying treasure.
- **Interaction:** a painted full-body figure (male or female, by your character). **Drag** an item onto a slot, or a slot back to the bag. **Right-click** does the same. **Hover** compares with what you wear.
- **Stats:** gear adds attributes (Divine Sense, Fortune, Charm, Soul…), Qi and Stamina, not only power and HP.
- **Artifacts** each give a skill on **Z** (first slot) and **C** (second slot):

  | Artifact | Skill | Price |
  |---|---|---|
  | Purple-Gold Bell | stunning shockwave | 700 |
  | Mirror of Reflection | reflects shots for 2.5 s | 760 |
  | Mountain Seal | falling-seal blast that stuns | 680 |
  | Thousand-Needle Box | needle fan | 600 |
  | Spirit-Swallowing Gourd | swallows incoming shots for 3 s | 1,100 |
  | Prison Pagoda | seals a foe (stun + silence 3 s) | 1,200 |
  | Soul Banner (demonic) | summons two spirits to fight for you | 1,300 |

- **The second artifact slot** opens at **Foundation Establishment with Divine Sense 40**.
- **Buying gear** puts it straight into a free fitting slot.

## The demonic path

- **Spoils panel:** after every fight against cultivators, each defeated foe comes up in turn.
  - Your divine sense may read their root and talents.
  - **Spare** them (karma +3) or **Kill** them.
  - **Capture** them (costs a Binding Talisman).
  - With the arts: **Devour** their cultivation, or **Plunder and graft** their root, physique, bone or eyes.
- **Demonic arts:** demonic-origin players buy them at the Xuesha Sect store; anyone can buy them at the Puppet Village dark market. Righteous sect stores never sell them.

  | Art | Price | Unlocks |
  |---|---|---|
  | Blood Devouring Sutra | free for the demonic origin, 1,500 at market | Devour and the blood altar; +40% battle insight |
  | Heaven-Stealing Graft Canon | 2,400 | Plunder + graft. Chance = 40% + Body, Vitality and Dao Heart − 10% per realm gap, + Marrow-Setting Pill (240), Jade Marrow and Fiend bones |
  | Soul-Transfer Lamp Art | 4,200 | With a **Soul Lamp** (600), a captive and Soul 50, death moves you into the captive's body |

- **Body after a Soul Lamp escape:**
  - you take the captive's root and talents;
  - your realm is capped at theirs;
  - Body and Vitality start over;
  - karma −30, impurity +30.
- **Blood altar** at the Xuesha Sect and the Blood Pens:
  - offering a mortal gives 30% of a layer;
  - offering a cultivator gives about a whole layer.
  - The Puppet Village dark market sells mortal captives for 120 stones.
- **Costs:**

  | Cost | What it does |
  |---|---|
  | Karma | Below −40, righteous stores refuse you. The heart demon grows with bad karma. |
  | Impurity | Above 40, minor breakthroughs risk qi deviation. It purges slowly in dense-qi caves, and faster with a Light root or Jade Marrow. |
  | Heaven's attention | Raised by demonic acts. |
  | Infamy | At 30 a bounty is posted. It fades by 1 a month. |

- **Bounty hunters** (a travel event at infamy 30+): fight them, pay 300 stones, or run.
- **Bone diggers** (a travel event when you carry a rare talent): if they win, they cut it out. The theft is remembered for the 2c bounty board.

## Body forging (new hub action "锻 Forge body")

Nine stages. Each one needs:
- beast materials and Tempering Bath Herbs;
- the right bath at a fitting place;
- a pain check: Body + Dao Heart + Vitality against the stage, ±10 fate.

Your root helps in matching baths (+10): Fire in flame baths, Metal or Lightning in thunder baths, Water or Ice in cold pools, Wood in beast-blood baths. An attempt takes a month. A failure spends the materials and injures you for 20–40 days; a Vajra Body is never injured and pays half.

| # | Stage | Realm | Bath | Gives |
|---|---|---|---|---|
| 1 | Skin | QC | beast blood (grounds, Hunters' Camp) | Body +3, HP +4% |
| 2 | Flesh | QC | beast blood | Body +3, HP +4% |
| 3 | Sinew | QC | flame (Qingxu Sect) | Body +3, HP +4% |
| 4 | Bone | Foundation | thunder (Thundercloud Cliffs) | Body +4, damage taken −5%, **Golden Skeleton** (your bone if you had none; otherwise your bone grows a stage) |
| 5 | Marrow | Foundation | cold pool | Vitality +4, regeneration |
| 6 | Blood | Foundation | flame | Body +4, regeneration, **Golden Blood** (masters Burning Blood) |
| 7 | Organs | Core | thunder | Body +5, Vitality +3, HP +6% |
| 8 | Meridians | Core | cold pool | Qi Control +5 (masters Severed Yin) |
| 9 | Divine Body | Core | flame | Body +8, Vitality +5, HP +10%, **Forged Divine Body** |

## Art (160 Buzz this build)

- **32 item icons:** new gear, the 7 artifacts, pills, cures and demonic items.
- **Paper-doll figures:** male and female.
- **6 event paintings:** bounty hunters, bone digger, devour, sacrifice, graft, Soul Lamp.
  - The last four appear as **banners** in the Spoils, altar and Soul Lamp dialogs.
- **3 forged-talent icons.**
- **A female hero portrait** for the hub, the character screen and the combat HUD. Until now a female hero showed the male portrait.
- **Rerolls:** 3 icons and 2 event paintings that failed review.

**Spend:**

| | Buzz |
|---|---|
| This build | 160 |
| M1b.2 so far | 1,623 of the 2,500 cap |
| Project total | about 3,384 logged of the 20,000 budget |

## Tests and balance

- **14 suites, 305 checks, all pass.**
- The new `test_demonic` suite has **33 checks**: spoils, devour, capture, plunder, sacrifice, the Soul Lamp, karma / impurity / infamy, hunters, bone diggers, and body forging.
- `test_talents` covers the functions and the paper doll.
- **Balance bot** (20 lives per origin):

  | Origin | Patient (wait for QC 15) | Rush (break at QC 10) | Target |
  |---|---|---|---|
  | Sect Genius | 24.8 | 20.2 | 21–29 |
  | Demonic Cultivator | 29.8 | 24.1 | 24–38 |
  | Talentless Mortal | 55.7 (18/20 reach it) | 36.9 | 46–90 |

  - Rushing is years faster but **never reaches Perfect** (best: Superior).
  - **Demonic Foundation age by root tier:** Earth 27.6, Human 29.2, Pseudo 32.9.
- **Blood-altar economy check:**
  - Mortal sacrifices cost about **400 stones per layer** plus karma, impurity and infamy.
  - Qi Gathering Pills cost about 250 per layer with no downside.
  - So the altar is not an exploit; it matters when stones are short and conscience is cheap.

## Changes from the design (so you are not surprised)

1. **Medicine King [W]:** the design said herb gathering. Herbs do not exist as a world system yet, so it became **cheaper pills and stronger Qi Gathering Pills** for now. Herb gathering comes with crafts (M1c).
2. **Mastery functions:** Dao Embryo, Sword Body and Double Pupils mastery bonuses wait for the arts phase, where mastery levels exist. Double Pupils' **Copy** already works.
3. **Event-based functions** (Tyrant intimidation, Truth Eye, Heaven Eye hints, Fiend Eye intimidation options, Dragon Bone beast-king yielding, Ethereal scouting) **come with the 2c events**, as planned.
4. **Female portrait:** not in the plan; added because the paper doll made the gap obvious.

## Done / next steps

**Done (M1b.2b):** everything in DESIGN/14 plus the 2b part of DESIGN/13.

**Please playtest:**
1. Start a **female** and a **demonic** life; check the portrait, the paper doll (drag, right-click, hover), and text size in Settings.
2. Rush Foundation at QC10 in one life and wait to QC14+ in another; compare the grade caps in the breakthrough dialog.
3. Win an ambush against cultivators. Try Spare, Kill and Capture. With the Sutra, try Devour, then the altar at the Xuesha Sect.
4. Push infamy past 30 (devour and sacrifice) and meet the **bounty hunters** on the road.
5. Forge the **Skin** stage: wolf pelts, a bath herb, then go to the Hunters' Camp.
6. Look at a wide screen if you have one.

**Next: build 2c, world content:**
- ruins (event chain + fights);
- missions and the **bounty board**, where you can hunt your stolen talent;
- raids and stat-gated event options;
- the event-based talent functions.
