# 35 · Memory, grudges and rumours (L4b)

**Status:** decided 2026-12-23 under your full control. Code: `project/scripts/core/bonds.gd` (memory, ties, grudges), `deeds.gd` (rumours, reputation). Builds on `DESIGN/34`.
**What you notice:** people know what you did, or only think they do. You can insult somebody in one town, meet the result in another, and read how it got there.

## 1. Memory
A person keeps up to 14 memories: the day, what happened, who did it, how heavy it was, one sentence. Heavy ones stay longest.

| Kind | Weight | Example |
|---|---|---|
| favour | +6 to +15 | you gave stones, shared an insight |
| rescue | +30 | you healed a wound, saved a life |
| respect | +5 | a good spar, for the proud a lost one too |
| insult | −15 | mockery before witnesses counts double for the proud |
| defeat | −6 | beaten in earnest |
| betrayal | −45 | a broken promise, a sold secret |
| harm | −30 | robbed, wounded in earnest |
| murder | −80 | you killed somebody they loved |

The opinion of you is their first impression (how well your natures fit) plus the memories. Good and bad fade by a tenth each year, except a blood feud.

## 2. Ties
Friend (+50), sworn sibling (+80 and a rescue), master and disciple, rival (same sect, near the same realm, both proud), enemy (−50). They hold between all people, not only with you.

## 3. Grudges
| Level | From | What they do | Fades |
|---|---|---|---|
| **Slight** | −8 | cold words, worse prices of friends | after a year |
| **Resentment** | −25 | speaks ill of you: a new rumour; asks for a duel | after six years |
| **Blood feud** | −70, or a killed friend | comes to kill you, or sends somebody | never, unless you make peace |

A grudge becomes a goal: **revenge**. They train until they dare it, then they travel to the other one, and it comes to a fight. Between others this happens without you; against you it knocks at your door as an event (L4c).

## 4. Rumours
A **deed** is something others saw: a rescue, an insult, a duel, a robbery, a great breakthrough. It is known where it happened. Every month it may travel to the neighbouring places on the road; the heavier it is, the faster. On each step it can change (one in eight): it is told too big, too small, or of the wrong person. It is forgotten after some years.

What you hear in a tavern or from people is what is known **there**, with the version that arrived there.

## 5. Reputation
For every place: the sum of the deeds that are known there about you, as they are told there: goodness and might. It gives a word: *unknown, a kind stranger, a benefactor, a hero* · *a troublemaker, feared, a demon* · *a nobody, promising, famous*.
It changes how strangers greet you and is quoted: "Are you not the one who…?" For a sect the place of the sect counts.

## 6. What you can do with somebody
Greet · give spirit stones · heal a wound (a Meridian Healing Pill) · spar · ask for news · mock · make peace · (dark paths on:) attack and rob. All of it is remembered, by them and by those who saw it.

## 7. Where you read it
- On a person's page: what they remember about you, their ties, and the line of a rumour with its way: "Heard in Qinghe City, from Willow Ferry".
- Character screen, page *Companions* becomes *Bonds*: friends, rivals, enemies, and your name in every place.
