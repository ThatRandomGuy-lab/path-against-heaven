# Job: write project/ink/events/love.ink and project/ink/events/children.ink (L6)
Repo /home/user/games/path-against-heaven. Read first, completely: DESIGN/30-xianxia-writing-guide.md Part 0 (the law of style); DESIGN/40-love-children-legacy.md; DESIGN/36-events-from-lives.md §2 (the soul functions). As models of sound, form and quality: project/ink/events/souls.ink (read at least eight scenes, soul_quarrel, soul_blamed, soul_factions, soul_seat among them) and the header of project/ink/events/main.ink. Mood names: project/scripts/core/mood.gd.

Same rules of craft as in souls.ink: header lines (`# id`, `# title`, `# trigger: soul`, `# cg`, `# kind: people`), a mood tag on every paragraph, 150 to 300 words before the choices in 3 to 5 paragraphs, 3 or 4 choices, results of 40 to 110 words, every result with effects and a `~ log(...)`, at least two places in every event that differ by the person's nature, generated people (never a fixed name, gender or sect; test every sentence with both genders), own words only. Death and grief without gore.

## What is new
| Function | Gives |
|---|---|
| `soul("child")` | "daughter" / "son" (the person is your child) |
| `soul("parent")` | "mother" / "father" (you) |
| `soul("role")` | what you are to the dead hero: "daughter", "son" or "disciple" |
| `soul("spouse")` | "wife" / "husband" (what this person is to you) |
| `soul("name1")`, `"name2"`, `"name3"` | three names for a newborn child |
| `soul("other")` | love_rival: the rival. love_other: the other one you love. child_*: the other parent. heir_*: the name of the dead hero |
| `soul_is(x)` | `lover` `spouse` `loved` (either of the two) `shares` (would accept somebody else beside them) `hurt` (this person is wounded) `girl` `close` (the child is close to you) `mother` (you are the mother) `both` (the other parent is alive) `son` (you are the child of the dead hero, not the disciple) `stranger` (you only found the grave) |
| `soul_do(x)` for love | `warm` `warmer` `cool` `cold` (the heart) · `lover` · `spouse` · `part` (in anger) · `part_friends` · `refused` (they have said no: final for two years) · `told` (they know the truth now) · `wish_yes` `wish_no` (a child) |
| `soul_do(x)` for children | `name1` `name2` `name3` · `kid_love` `kid_cold` `kid_skill` · `kid_righteous` `kid_ruthless` `kid_calm` `kid_hot` `kid_honest` `kid_cunning` `kid_proud` `kid_humble` `kid_loyal` `kid_free` (nature) |
The old ones (`favour`, `respect`, `insult`, `betrayal`, `heal`, `get`, `pay`, `insight`, `duel` …) work with adults, not with children under 18. Fights `# fight: soul_duel` / `soul_spar` are possible in love_rival (against the rival: write `~ soul_do("rival_foe")` on the line before the fight) and heir_enemy.

## Hard rules (nothing overrides them)
- The code lets love scenes happen only between adults (18+) who are not related. Write them so that this is always clear: grown people with a past, work, scars, opinions. Never "boy", "girl", "young", "childlike", "innocent" for a loved one, never anything about youth as an attraction, no teacher and pupil talk, no "little sister / little brother" as an address between lovers.
- Consent: both want it, and it shows. A no is accepted at once, and the text respects both. No force, no drugs, no trick, no price.
- These scenes hold hands, kiss at most, and end. No nights: those scenes are written by somebody else.
- Scenes with children are about being a parent, warm, funny, sad, without a single ambiguous word. Children are never beaten, never in fights, never described by their body. In `child_road` (15 years) and all the others the child is simply a child.

## love.ink: these 16
`love_walk` (cg forest_herbs or spring_path; the first day that is about nothing), `love_rain` (a roof too small for two), `love_gift` (they give you something they have made themselves), `love_asks` (they say it first: choices yes → `lover`, not yet, no → `refused`), `love_word` (you have decided to speak; they say yes: the choices are HOW you say it, all lead to `lover`), `love_wait` (you speak, and they are not sure yet; choices: wait patiently `warm`, make a joke of it, be hurt `cool`), `love_no` (you speak, and the answer is no: alone on the path of the Dao, or a heart that is elsewhere; `refused`; choices are what you do with it), `love_family` (an elder of their sect wants to look at your hands), `love_wedding` (three bows, one cup, a red string; ends with `spouse`; let the player choose the vow), `love_far` (they are far away; a cold lamp, a letter; cg room_night), `love_other` ("Is it true?" soul("other") is the name; if soul_is("shares") it can end well; honest, lie, end one of the two), `love_rival` (soul("other") courts them, too), `love_danger` (a bed, a bowl of medicine; soul_is("hurt") = they lie there, otherwise you do), `love_quarrel` (a broken bowl), `love_part` (the end; as friends or not), `love_old` (hair turns white alone: soul_is("old") = they are the old one, otherwise you), `love_death` (after the funeral, alone; no dialogue with the dead), `love_wish` ("I would like a child.": yes, not now, never).
(That is 18 knots; all of them.)

## children.ink: these 14
`child_birth` (choose one of three names; the father waits outside, or you are the mother and you hold it; soul_is("mother")), `child_word` (1 year: the first word, and it is not the one you hoped for), `child_question` (5: "Why does the moon follow us?" and then a harder one), `child_sword` (8: a wooden sword and a broken jar), `child_secret` (12: a lie, or a stolen thing, and who is ashamed), `child_road` (15: the root is tested, a bag by the door; what you give along), `child_absent` (you were never there, and it is told to you), `child_proud` (grown up: has broken through; you stand in the crowd), `child_lost` (grown up and dead; the empty room), `heir_funeral` (you stand at the grave of soul("other"); soul("name") is somebody from here who has come; different for son or daughter, disciple, stranger), `heir_friend` (somebody who loved the dead one offers you a hand: help, money `get`, or a story), `heir_enemy` (somebody whom the dead one wronged: {soul("why")}; pay, fight, bow), `heir_secret` (years later somebody tells you something about soul("other") that was in no story), plus `child_other` (5 to 12 years, a quarrel of the two parents before the child; soul("other") is the other parent) which is only used if you find it good: leave it out if it is weak.

Set the places with `# cg:` from project/data/places.json (names in "places"). The scenes happen where the player is, so neutral places.

Afterwards: `mkdir -p /tmp/inkout_l && INK_OUT=/tmp/inkout_l node tools/inkc/ink_build.js`, and a Node player as before (every choice, both genders, all natures, all combinations of the soul_is answers that can happen) without errors, holes or stray symbols. test_proofread.gd has a list of forbidden words (`ink_banned`): respect it; the word for a cultivator without a sect is "rogue cultivator".
Edit only the two files. No git changes, no Godot, no web, no spending. Save after every few events.
Report short: events, words, checks, functions you miss, mistakes you have found in my rules.
