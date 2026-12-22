# 36 · Events grow from lives (L4c)

**Status:** decided 2026-12-23 under your full control. Code: `project/scripts/core/arcs.gd`, texts `project/ink/events/souls.ink`. Builds on `DESIGN/34`, `35`.
**What you notice:** an insult becomes a feud, then a duel, then a death. Every scene has a person with a name, a face and a reason.

## 1. How it works
At a quiet moment (at home, or when you arrive somewhere), at most once in 20 days, the game looks who has something to do with you: `Arcs.due(life)` goes through the table below, picks the most urgent event whose condition fits a living person, and plays it. The text asks for the person: `{soul("name")}`. What you choose is remembered by them (`DESIGN/35`) and changes what comes next.

Against repeats: every event has a waiting time per person and in general, and the text has variants by nature.

## 2. Ink functions
| Function | Gives |
|---|---|
| `soul("name")` | the full name; `"given"` only the given name |
| `soul("he")`, `"him"`, `"his"`, `"He"`, `"His"` | the right pronoun |
| `soul("title")`, `"realm"`, `"age"`, `"sect"`, `"place"` | "Outer Disciple of the Qingxu Sect", "Qi Condensation, 9th Layer", 27, …, the place where you are |
| `soul("why")` | the reason of the grudge as a whole sentence: "You mocked him in front of others." |
| `soul("other")`, `"other_he"`, `"other_his"`, `"other_him"` | the second person of the event |
| `soul("n")` | the sum in question (spirit stones) |
| `soul("rumour")` | the story as it is told here |
| `soul_is(x)` | true if: `proud humble calm hot honest cunning righteous ruthless loyal free` (their strongest sides) · `friend` · `sworn` · `stronger`, `weaker` (a whole realm) · `same_sect` · `feud` (blood feud) · `old` (last quarter of life) · `first` (you have never spoken) |
| `soul_do(x)` | what they remember: `favour respect rescue insult betrayal harm peace` · `kill` · `heal` (uses your pill) · `pay` (you pay `n`) · `get` (you get `n`) · `sworn` · `disciple` · `rival` · `insight` (they gain) · `luck` (their next breakthrough) · `die` (they die in peace) · `leave` · `other_favour`, `other_insult` … (the second person) · `duel` (the two fight, without you) |
| `soul_can(x)` | `pill` (you carry a Meridian Healing Pill) · `pay` (you have `n` stones) |
| `# fight: soul_duel`, `# fight: soul_spar` | a real fight with this very person; afterwards `won` |

## 3. The events
| Id | Who comes, and when | What it is about |
|---|---|---|
| `soul_warning` | resentment or worse; first sign | a message: they have not forgotten |
| `soul_ambush` | after the warning, when they dare it | they stand before you, with their reason |
| `soul_mercy` | you beat somebody with a blood feud | they lie before you: kill, spare, heal |
| `soul_avenger` | a friend of somebody you killed | the name of the dead, and a sword |
| `soul_rival_bet` | same sect, near your realm, proud | a bet before everybody: in three months |
| `soul_rival_day` | 90 days later | the day of the bet |
| `soul_rival_wall` | the rival is stuck | pride, and a request that costs everything |
| `soul_drink` | opinion from +20 | wine at night, and a true word |
| `soul_loan` | a friend who needs a pill | "Lend me …" |
| `soul_debt` | a year after the loan | who pays, and who does not |
| `soul_sworn` | opinion from +75 | three bows before Heaven |
| `soul_guard` | friend or elder before a breakthrough | guard the door for seven days |
| `soul_farewell` | a friend at the end of life | what stays |
| `soul_traitor` | a cunning friend without money | somebody has paid for your secret |
| `soul_wounded` | a wounded stranger where you are | help, or pass by |
| `soul_pupil` | much weaker than you, humble or honest | "Please teach me!" |
| `soul_senior` | much stronger than you, calm or righteous | a test, and a word that opens a door |
| `soul_blamed` | a false story about you is told here | somebody wants justice from the wrong person |
| `soul_thanks` | your good name has reached this place | somebody has walked far to see you |
| `soul_quarrel` | two people here hate each other | they stand before each other, and you stand between them |
| `soul_funeral` | a friend has died | incense, and the question how |
| `soul_feast` | a friend or somebody of your sect has risen a realm | presents, envy, a toast |

## 4. Why did this happen?
Every event says its reason in the text. The person's page shows the memories behind it, and the journal keeps the line.
