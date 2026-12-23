# 40 · Love, children, legacy (L6)

**Status:** decided 2026-12-23 under your full control, on the base of `DESIGN/21` (approved by you). Code: `kin.gd`, `love.gd`, `children.gd`, `legacy.gd`, texts `ink/events/love.ink`, `ink/events/children.ink`.
**What you notice:** people fall in love, with you and with each other. Children grow up and take after both parents. And when you die, the world goes on, and so do you, in another skin.

## 1. The rules that nothing can switch off (`Kin.can_love`)
Every romantic word, gesture, scene, wedding and night asks this one function first, for you and for all others:
1. both are **18 or older** on that very day;
2. **not related**: parents, children, brothers and sisters, grandparents, uncles, aunts, cousins, step-parents, step-children and step-siblings, through all heirs;
3. not somebody whom one of the two has **raised**, or took as a **disciple before the age of 18**;
4. not one of the 12 written people, not the four disciples of the story;
5. man and woman (your decision of 2026-12-22);
6. both alive, both **want** it. Nobody can be forced, bought or drugged into it. A *no* is final for two years, and pressing on costs the friendship.

An old soul in a young body changes nothing. Before you are 18, no choice, no text and no look in the game is romantic. The checks are tested first (`test_kin.gd`), before any scene is written.

## 2. How love grows
Every adult soul has a heart for a few others: `heart {id: 0..100}`. About one in four walks the Dao alone and never will.
It grows by time together, fitting natures, charm, danger survived side by side, true words; it falls by absence, lies, insults, and rivals.

| Stage | From | What you can do |
|---|---|---|
| Friends | opinion +25 | walk together (once in ten days) |
| Something in the air | heart 25 | a personal gift, a walk at night |
| Courting | heart 50 | say what you feel |
| Lovers | said and answered | nights (18+ switch), cultivate together, meet the family |
| **Dao companions 道侣** | heart 75, both ask | wedding, a shared home, children, inheritance |

**Natures:** the proud want to be won, the humble need to be asked, the cunning test you, the hot-blooded ask you themselves, the calm say it once.
**More than one:** possible if the persons accept it. A loyal nature does not. Whoever hears of another one through rumours (`DESIGN/35`) is hurt more than whoever is told by you.
**The end:** quarrels, a farewell, a door that stays closed. Some become friends again, some become enemies.
**Cultivating together 双修:** a joint seclusion: +20 % to +45 % for both by fitting roots, less when repeated. With the 18+ switch off it is a meditation, hand on hand, and nothing else.

## 3. Among the others
The same rules and the same heart. Couples form, marry, have children, part, and sometimes kill for it. About one marriage in a year in the whole world is told in the recap.

## 4. Children
- **How:** Dao companions or lovers who both wish for a child. You are asked first, and you can say *not now* for ever. Cultivators seldom conceive: some years pass.
- **Who:** gender by chance, look and nature from both parents with a little of its own, spiritual root rolled between the parents (a mutated root can be inherited), the name is given by you.
- **Growing up:** scenes at about 1, 5, 8, 12 and 15 years. What you choose shapes nature, skill and what the child thinks of you. A parent who is never there has a child who knows it.
- **Portraits:** none before 15 (a toy, a wooden sword, a pair of small shoes stand for the child). From 15 to 17 the plain youth faces, clothed, as for the hero. From 18 like everybody.
- **From 18** a child is a soul like all others, with goals, friends and loves of its own.

## 5. When you die
| You go on as | Condition | What comes with you |
|---|---|---|
| **your child** | 15 or older. Younger: the family raises it, and the years pass until it is 15 | home, half of the stones, all named artifacts, one manual, the gem, your name, your enemies |
| **your disciple** | an adult whom you took as disciple | one manual, a third of the stones, one named artifact, the gem, half of your enemies |
| **a stranger** | always possible | twenty years later somebody finds your grave: one manual, one artifact, the gem, and a story |

The world goes on: the same people, sects, prices, grudges. Everybody remembers the dead hero: friends light incense and help the heir, enemies ask for payment. Your deeds are still told, now under your old name. The family tree keeps every hero.
**The gem** finds the next one. Whoever holds it remembers a little of all who held it before.

## 6. Acting from afar
- **Letters:** to anybody you know. An answer comes after the days the road takes. It keeps a friendship warm.
- **Gifts by courier.**
- **Sponsor a disciple:** a monthly sum for somebody young; they rise faster and do not forget it.
- **A price on a head:** money to the Bounty Hall in Wanbao. Somebody strong enough will try. If it comes out, everybody knows it was you.

## 7. Scenes
| Id | When | About |
|---|---|---|
| `love_walk` | first walk | the first evening that is about nothing |
| `love_rain` | heart 25 | a roof too small for two |
| `love_gift` | heart 40 | they give you something they made |
| `love_asks` | hot or proud nature, heart 50 | they say it first |
| `love_word` | you say it | the answer |
| `love_no` | heart too low | a gentle no, and what you do with it |
| `love_family` | lovers | an elder of theirs wants to see your hands |
| `love_wedding` | companions | three bows, one cup, one string |
| `love_far` | long absence | a cold lamp |
| `love_other` | a rumour has reached them | "Is it true?" |
| `love_rival` | somebody else courts them | a duel, or a talk |
| `love_danger` | wounded, you or they | at the bed |
| `love_quarrel` | natures that clash | a broken bowl |
| `love_part` | heart below 20 | the end, as friends or not |
| `love_old` | one of you is old, the other is not | hair turning white alone |
| `love_death` | they die | after the funeral |
| `love_wish` | companions | "I would like a child." |
| `love_night`, `love_night_2`, `love_wedding_night` | 18+ switch on, both 18+ | adult scenes: sensual and warm, clear consent, the light goes out before the most explicit part |
| `child_birth`, `child_word` (1), `child_question` (5), `child_sword` (8), `child_secret` (12), `child_road` (15) | by age | growing up |
| `child_absent`, `child_lost`, `child_proud` | by what you did | what children keep |
| `heir_funeral`, `heir_enemy`, `heir_friend`, `heir_secret` | after a succession | what the dead leave |

## 8. Done when
- `test_kin` finds no way around the rules in 100,000 random pairs, also after three generations;
- 200 years without a player: families live on, nobody marries a relative, nobody under 18 appears in any of it;
- a life goes from 15 to death and on to a child, a disciple and a stranger, three times in a row, with saving and loading.
