# 37 · Sects and the Heavenly Dao (L4d)

**Status:** decided 2026-12-23 under your full control. Code: `project/scripts/core/sects.gd`, `contest.gd`. Builds on `DESIGN/34` to `36`.
**What you notice:** sects rise and fall, geniuses appear, and once in a while everybody looks at one fighting ground.

## 1. A sect
Each of the three sects has a **treasury**, a **name** (prestige), a **head**, two **factions** and a **mood**.

| Month by month | |
|---|---|
| Income | fields, tribute and trade by region, more with a good name, more for each elder |
| Spending | the allowance of everybody, buildings, pills for the gifted |
| Rich (over 3,000 stones) | takes in more disciples, raises the allowance by a quarter, pays pills for its best |
| Poor (under 300) | halves the allowance (also yours), takes in nobody, somebody leaves |
| Name | rises with breakthroughs, won contests and good deeds of its people; falls with murders, lost contests and deaths |

**Heads:** Xuanji: Patriarch Qin Wuya. Xuesha: Sect Master Ku Rong. Qingxu: Sect Master 青虚掌门, a generated person of Core Formation. When a head is gone (old age, the story, a duel), the elders choose.

## 2. Power struggles
The two strongest elders with different natures lead the two factions: the *old way* (calm, righteous, loyal) and the *new way* (hot, ruthless, free). Every elder and inner disciple leans to one side by nature and by friends. Their weight is the sum of their power.
- **Quarrel:** when both are nearly equal, they hinder each other: income −15 %, and grudges between members grow.
- **You are asked:** as a member you can stand with one side, or stay out (event `sect_factions`, once in some years).
- **Succession:** when the head is gone, the stronger faction wins with a chance by weight; your voice counts by rank. The loser stays bitter, leaves, or dies in a duel.
- The winner colours the sect: the old way brings a better name, the new way more stones.

## 3. The calendar of a year
| Month | What |
|---|---|
| 2 (spring) | the gates of the sects open: examination |
| 5 (early summer), every third year | **the Grand Competition 宗门大比** of your sect: sixteen disciples, four rounds |
| 8 (late summer), every tenth year | **the Gathering of Geniuses 天骄大会** in Wanbao City: the best eight under sixty from all sects and roads |
| 11 (winter) | the Night of Burning |

Everybody takes part by strength and wish. **You** can take part: real friendly fights against the people whom the lot gives you, others fight among themselves. Prizes: contribution, spirit stones, a pill, a manual, and a name that travels. The winner is spoken of in every town.

## 4. The Heavenly Dao
Heaven wants balance. Once a year it looks at the world.
- **For the strong:** if you stand far above everybody of your age, a **rising genius 天骄** appears: a single root, luck, and pride. He or she has heard of you.
- **Against the overgrown:** a sect that holds more than half of all power is struck: a failed tribulation, a quarrel, a stolen manual.
- **For the empty:** a region with fewer than three cultivators receives travellers.
- Geniuses train half as fast again and break through more easily. They can die like everybody else.

## 5. Rankings 天榜
In Wanbao and in every sect hangs a board: the ten strongest under sixty, the three sects, the most wanted. You can read where you stand.
