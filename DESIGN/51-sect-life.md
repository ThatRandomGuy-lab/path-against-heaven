# 51 · Sect life (milestone S2)

**Status:** agreed with you on 2026-12-23. Not started (see `DESIGN/45`).

**One sentence:** a sect is a home with rules, a master, friends and enemies, and life in each sect is different.

**Today:** ranks, examinations, factions and contests work. Daily tasks are five errands, hunts, an escort and a raid, each with one scene that repeats; the three sects feel alike; there is no master; between core disciple and head of a sect there is hardly anything.

## 1. Master and disciple 师徒
- **You choose, they decide.** From outer disciple on you may ask any elder (living people). They look at birth, aptitudes, name, deeds, nature and their own enemies. They say yes, no, or "prove yourself" with a task.
- **A master can also make you an offer,** when you did something they saw. You may refuse; some are offended.
- A master teaches arts and a method, protects you, demands loyalty and has enemies who become yours. A master can die, fall, be expelled, or betray you.
- Fellow disciples 师兄弟 under the same master: rivals or family.
- Later you are the master: the living people ask you.
- Rule in code: no romance between a master and somebody taken as a disciple before 18 (`Kin.can_love`).

## 2. Tasks grow from people
A real person needs something, for a reason, with a consequence. Built from the state of the world (a debt, a theft, an illness, a feud, a birth). The five errands remain only as small paid work.

## 3. Three different lives
| Sect | Rules | Main activity | Way up |
|---|---|---|---|
| **Qingxu** 清虚宗, poor, righteous | share, do not harm mortals | protect villages, repair the sect, heal | help and patience |
| **Xuanji** 玄机宗, strong, scheming | a favour must be returned; never lose face | intrigue, formations, reading the stars | favours, secrets, the right side |
| **Xuesha** 血煞宗, blood and fear | the weaker serves; no mercy inside | duels, hunts for blood, puppets | beat the one above you, watch your back |

Dark content of Xuesha stays behind the dark-path switch where it is cruel. Each has its own colours, robes, buildings and daily scenes (`DESIGN/43`). **Built one after the other, Qingxu first.**

## 4. Without a sect 散修
Black markets, teams for one hunt, map sellers, more freedom, no protection. Hard, but not empty.

## 5. Elder 长老
Own disciples, a seat in the council of elders 长老会, votes on war, peace, punishment and the next head. The bridge to leading a sect (`DESIGN/42`).

## 6. Duty and leaving
- **One small duty a year,** or pay it off with stones or contribution. In a long seclusion it is paid by itself, if you can.
- **Leaving openly:** costs respect; you give back the sect's arts by oath, or keep them and are a thief.
- **Betrayal:** hunters for years, a price on your head, but another sect may welcome you.

## 7. Tasks
| # | Task | Size | Needs |
|---|---|---|---|
| S2.1 | Master: ask, decide, offer, teach, betray | L | T7, W1 |
| S2.2 | Tasks from people | L | W1 |
| S2.3 | Qingxu life | L | S2.1, S2.2 |
| S2.4 | Xuanji life | L | S2.3 |
| S2.5 | Xuesha life | L | S2.3 |
| S2.6 | Rogue life | M | S2.2 |
| S2.7 | Elder and council | M | S2.1 |
| S2.8 | Duty, leaving, betrayal | M | S2.1 |
