# 44 · Techniques (milestone T)

**Status:** agreed with you on 2026-12-23. Not started: building begins when all topics of the audit are agreed (`DESIGN/45`).

**One sentence:** you begin with a weapon, an element and one skill, and every further art is found, earned, taught or stolen.

**Why:** today all 15 player techniques belong to every new life, there is nothing to learn, and technique sets are reset before every fight.

## 1. Aptitudes 资质
Every person has eleven aptitudes from 0 to 100.
- **Weapon:** sword 剑, saber 刀 (your "blade"), spear 枪, fist 拳, palm 掌, finger 指.
- **Element:** metal, wood, water, fire, earth. These are the purities of the spiritual root that exist already. A mutated root counts as its own element.

| Rule | What |
|---|---|
| Start | The **highest weapon** decides normal attack and stance. The **highest element** decides the first skill. A tie: you choose. 6 × 5 = 30 starts, more with mutated roots |
| Growth | An aptitude grows when you use it: fights, training, a master, insight |
| Hard for the weak | The birth value sets speed and limit. First numbers, to be tuned: limit = birth + 30, at most 100; below 30 you learn at half speed |
| Walls | At 40, 60 and 80 growth stops until something happens: a master, an insight, a fight against somebody better. The game says so openly, so that nobody grinds at a wall |
| Fortune | Heavenly treasures and secret fortunes lift the **limit**. That is the only way for a character born with low sword to enter the way of the sword, and it is a story worth telling |
| Later | **Dao paths** (sword Dao, fire Dao): aptitude 90 or more and three arts of that kind at Perfection. Built together with the higher realms |

The 300 people get aptitudes from their existing seed, so old saves keep working.

## 2. Forty base arts, many versions
A version = base art + element + one rare trait + its own name. ✔ = exists today (15), the other 25 are new. Names are drafts for `DESIGN/16`.

| Kind | Arts |
|---|---|
| **Common, 12** | Five first skills: Flame Qi, Flowing Water Qi, Sharp Metal Qi, Green Wood Qi, Heavy Earth Qi (their shape follows your weapon) · Qi Barrier ✔ · Restore Vitality ✔ · Qi Fan ✔ · Falling Rain ✔ · Divine Sense Spike ✔ · Thousand-Pound Drop · Cloud Step ✔ (movement) |
| **Qingxu Sect, 6** (sword, patience) | Flying Swords ✔ · Myriad Blade Screen ✔ · Returning Crane · Still Mountain Stance · Crane Step (movement) · Ten Thousand Swords ✔ (ultimate) |
| **Xuanji Sect, 6** (stars, seals, illusion) | Frost Lotus ✔ · Star-Falling Seal · Mirror Image · Binding Formation · Shadow Blink ✔ (movement) · Nine Heavens Thunder ✔ (ultimate) |
| **Xuesha Sect, 6** (blood, puppets) | Blood Needle Rain · Blood-Drinking Claw · Bone Puppet · Burning Blood · Blood Mist Step (movement) · Sea of Blood (ultimate) |
| **Rare, 7** | Spirit Wolf Summoning ✔ · Phoenix Palm · Dragon-Elephant Fist · Ten Directions Finger · Sunburst Spear Array ✔ (ultimate) · Ink Mountain Domain ✔ (mystical) · Soul-Calling Bell (mystical) |
| **The Sovereign's, 3** | The First Form · Step Through the Gate (movement) · Nine Mountains Domain (mystical). One for each great memory of the gem |

## 3. Mastery
| Step | Fight | Picture and effect |
|---|---|---|
| Minor mastery 小成 | base strength | simple form |
| Standard mastery 中成 | stronger, the rare trait awakens | larger, more parts |
| Great mastery 大成 | a second effect | second layer, stronger light |
| Perfection 圆满 | the art changes in one clear way | full form, a sign in the sky |

It rises through use, practice in seclusion, a master, and insight.

## 4. In battle
Four skills, and separate slots for ultimate, mystical ability and movement. Slots open slowly: 1 at the start, 2 at the 3rd Layer, 3 at the 7th, 4 at Foundation. Keys: right mouse, Q, E, R for skills, F ultimate, G mystical ability ("take over" moves to F4). **Technique sets are saved.**

## 5. How you get arts
| Way | Where |
|---|---|
| Buy or win | markets, auctions, bounties |
| Earn | contribution in your sect |
| Be taught | a master who trusts you; the gem |
| Find | secret realms, cave abodes, graves |
| **Steal** | watch in secret · take the manual of a defeated enemy · win a disciple's trust and betray it |

Whoever uses a stolen sect art in front of a witness is recognised: grudge, bounty, hunters (uses `bonds.gd` and `deeds.gd`).

## 6. The world has arts too
- Each cultivator knows two to five arts that fit sect, aptitude and age, and fights with them.
- They teach disciples and children, and steal as well.
- **An art can die** with the last person who knows it. The annals tell it. After 50 to 200 years it can return: a cave abode or secret realm with its last master's legacy.
- Never lost: common arts, the Sovereign's arts, everything the main story needs. You can save a dying art by learning or teaching it.

## 7. Pictures
Every base art gets its own picture, put together from **new painted effect parts** (flames, water dragon, lotus, sword ring, seals, ice, lightning, blood, bones, stars, mountains, phoenix ...). The same parts appear in the fight. The four mastery steps are layers. Your order: "never mind on buzz just keep generate image/art. buzz is not a problem dont skip on it": paint as many parts as quality needs; every batch is still tried dry first, logged and reported.

## 8. Tasks
| # | Task | Size | Needs |
|---|---|---|---|
| T1 | Data: aptitudes, base arts, versions, mastery; old saves | M | – |
| T2 | Start: aptitudes in creation, first weapon and skill, slots, saved sets | M | T1 |
| T3 | Picture test: three arts with all four mastery looks, shown to you | M | – |
| T4 | Common arts and Qingxu arts, with pictures | L | T1, T3 |
| T5 | Xuanji and Xuesha arts | L | T4 |
| T6 | Rare arts and the Sovereign's arts | L | T4 |
| T7 | Learning, practising, masters, markets; the Arts page | L | T1 |
| T8 | The 300: know, use, teach; stealing and its price; lost and returning arts | L | T7 |
| T9 | Balance bot, tests, build | M | all |

**Done when:** two new lives with different births feel different in the first fight; no art can be used that was not learned; every art has its own picture; a 200-year test shows arts that spread, die and return.

## 9. Later (option C)
Join two arts into your own. Reward of a high realm, after version 1 is finished and polished.
