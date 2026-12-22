# 34 · Sixty lives (L4a)

**Status:** decided 2026-12-23 under your full control (versions 1 to 3). Code: `project/scripts/core/souls.gd`, texts `souls_text.gd`.
**What you notice:** people train, travel, break through, grow old and die without you. When you leave a long seclusion, the world has gone on.

## 1. Who lives
| Who | How many | Where they come from |
|---|---|---|
| The 12 written people | 12 | `People.LIST`. They follow their own growth plan and cannot die while their story is open. |
| Townsfolk (Willow Ferry, Qinghe City) | 40 | `Town.folk`. Mortals with a trade; when one dies, somebody follows. |
| **New:** cultivators | 25 at the start, 18 to 34 later | six in each of the three sects, seven wanderers |

Together 77. They share one kind of data: name, birth, look, nature (the five pairs of the persona: righteous/ruthless, calm/hot, honest/cunning, proud/humble, loyal/free), realm, place, purse, wounds, goal with its reason, biography. The six town traits are turned into the five pairs, so there is only one kind of nature.

Newcomers are always adults (18 or older).

## 2. A month of a life
Every soul has its own dice: the seed is the life, the person and the month. The same life always tells the same story.

1. Old age is checked first. 2. Wounds heal. 3. The most urgent goal wins (the old one keeps a small advantage). 4. The goal does its work for a month.

| Goal | Urgent when | A month of it |
|---|---|---|
| **heal** | wounded | the wound heals twice as fast |
| **flee** | home burned, raided, or beasts at the border, and too weak | goes to a safe place |
| **live** | less than a sixth of the lifespan left | forces a breakthrough or looks for a longevity fruit |
| **break** | the bar is full (and for a great realm: the pill is paid) | the attempt |
| **earn** | the pill is not paid, or the purse is empty | stones by realm |
| **train** | always, more for the proud and the calm | progress by root |
| **travel** | the free, the curious, the stuck | trips with luck, wounds, meetings, death |
| **befriend** | the loyal, the lonely | a bond with somebody at the same place (used by L4b) |

### Numbers
- **Months for one layer of Qi Condensation** by root (1 to 5 elements): 4, 6, 9, 13, 18. Foundation, one stage: 40, 60, 95, 150, 240. Core ×3.2, Nascent Soul ×8.
- **Great breakthrough:** Foundation 35 % (+7 % per step of a better root, +3 % per layer over 10), Core 30 %, Nascent Soul 18 %. The pill costs 300, 1,500, 6,000 stones. Failure: 12 to 20 % death, else a wound of half a year or a layer lost. After three failures they give up.
- **Lifespan:** the game's own (120, 250, 500, 1,000), ±10 % per person.

## 3. Nobody is alone, no place empties
- Each spring the sects take in new disciples until they have six to ten people of their own. A new wanderer appears when fewer than six are left.
- Rank follows realm: servant, outer (from the 5th layer), inner (Foundation), elder (Core).

## 4. What you see
- **After a time skip** (seclusion, long travel): "While you were away": the five weightiest things, the rest on request. Weight = how big it is × how near it is × whether you know the person.
- **People here:** at every place the cultivators who are there today, with portrait, realm and mood. You can greet them, and they tell you what they are doing and why. Their life can be read as a short biography.
- **World page (F9):** everybody, with goal and reason; counts of realms and deaths. For testing, and nice to read.

## 5. Long seclusion (a.9, proposal from Guixu)
Built in a light form: after three years in a row behind a closed door, the heart grows dull: progress falls by a tenth each further year, down to 60 %. Any journey, talk or fight wakes it again. Foundation needs no new condition.

## 6. Done when
60 people live 100 years without the world emptying; a month costs less than 5 ms; the recap reads well.
