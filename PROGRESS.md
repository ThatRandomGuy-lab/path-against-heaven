# Progress

**Last updated:** 2026-12-29 · **Stage 1 of 4, on the way to playtest build 8.** Evening light in all towns and text style B ("like a web novel") approved by you. Version 1 at about 55 % (estimate).

## Stage 1 · A perfect first hour
| Part | Status |
|---|---|
| X1 check of all art parts, X2 Chinese parts | ✅ 57 buildings and 31 things repainted, all scenes checked. Still to do: the two statues, the straw doll, the tent, the side streets |
| V2 places | ✅ all 24. The 20 that are not clickable towns were made anew from our parts (`tools/places/wild.py`, 0 Buzz), with moving air |
| V7 small faults | ✅ title without key help, map labels free, "Show Qi" beside the legend |
| Notes on build 7 (`DESIGN/59`) | ✅ realms, techniques page, tasks page, hair and clothes on portraits · 🔨 voice of the text: 14 of 22 event files in style B |
| N8 four cuts in creation | 🔨 portraits done, the fighting figure is missing |
| V1 main page | ✅ the place fills the screen, slim panels, "Cultivate" page |
| V3 arenas | ✅ all eight, with a storm for the tribulation |
| Local modular visual refresh (`DESIGN/60`) | Four combat outfit combinations from existing cuts. Lacquer navigation and combat HUD, shaded hub edges, richer trails and new foreground layers in three locations. |
| Refined parts for 1080p (`DESIGN/62`) | 🔨 in the game (`c34e759`, not merged): faces, hair, 21 robes, ten fighting outfits, four beasts, 95 weapons and fists, icons, places, buildings. Techniques, fight floors and fight props too. Paused by you on 2026-12-28; missing: items, menu art, nine scene props |
| T techniques | 🔨 one art at birth, aptitude for weapons, nine new arts with icons, jade slips, sect arts, mastery, a fourth slot. Missing: training an art in seclusion, aptitude in creation, mastery looks |
| Bugs from the outside review (`Path-Against-Heaven-Claude-Code.md`, 1.1 to 1.4) | ✅ four confirmed and fixed (`test_review`), 1.4 without a choice of backups |
| N movement and clothes · H first hour · C cultivation · E enemies · G money · X3 to X8 · sound · 8 missing faces | ⬜ |

**How the new look is made:** our own flat Chinese drawing → light by rule → the painter goes over it → cut along our own outline → our real signs back (`tools/scene_kit/repaint.py`, `cut_buildings.py`, `repaint_things.py`, `draw_chinese.py`, `exchange.py`). Town grounds from parts: `tools/places/town_dusk.py`. Whole backgrounds from the painter were tried and thrown away (skyscrapers, Mount Fuji).
**Buzz:** 1,410 in stage 1 so far, 6,592 of 20,000 in all (2026-12-24: 180 for the icons of the nine new arts; the cap of that batch was 120, but parallel runs do not see each other's spending).

## Where we stopped (2026-12-23, 08:45 UTC)
You asked to stop all work and to upload everything. The last commit that was tested as a whole is **`d5354b1`** (52 of 54 suites green, the other two: see below). Everything after it is newer and not tested as a whole.

| Part | State | What is missing |
|---|---|---|
| Playtest build 7 | **exported 2026-12-23** from `d5354b1` with two tiny fixes (title line, one mood name) | your notes |
| Clickable Hunters' Camp, Cloudmist, Puppet Village (`frontier*.gd`, `town_voices.gd`) | half finished, not reviewed | finish the places, tests, contact sheets |
| Clickable sects and Wanbao (`town_sects.gd`, `sect_life.gd`, `sect_menus.gd`) | half finished, not reviewed; only Qingxu has a picture | Xuanji, Xuesha, Wanbao. `test_town` is green again (2026-12-23) |
| Companions (`ink/events/companions.ink`) | Hua Yeying's scenes 1 to 8 written, not reviewed | `hua_9`, `hua_10`, all ten of Ye Wuhen |
| Great days (`DESIGN/drafts/days.ink`) | draft, not in the game | rest of the days, hidden places, the door of the secret realm |
| **One look (V, `DESIGN/43`)** | planned; look chosen by you; samples of three places, the main page and one arena | everything; comes after build 7 and before L7 goes on |
| Sound (`sound.gd`, `tools/sound/`) | code and source list only, **no sound files yet** (the raw downloads, 343 MB, stayed on the cloud machine; `tools/sound/sources.json` names every source) | everything else in `DESIGN/jobs/SOUND.md` |
| Your own sect (P1, `DESIGN/42`, `own_sect.gd`, `sect_panel.gd`) | works, 21 checks green | scenes, balance, a look at the screens |

**Small open points:** `test_faces` fails for one unknown mood in `nights.ink` ("tears"); `test_crowd` was only too slow while other work was running (28 ms a month, limit 16; the limit is raised in the newer files). The job descriptions for the unfinished parts are in `DESIGN/jobs/`, so that any session can go on from there.

## Decisions log
- 2026-12-29: **Hidden errors fixed, tests stricter (asked for by you).** Base `096ec38` plus changes that are not committed yet. The old test runner let script and shader errors pass; five kinds were hidden, all are fixed. A suite now fails on any engine error, and full logs are kept. **All 66 suites pass: 2,229 checks, 0 engine errors.** Your save folder is unchanged. Speed: `souls` 28.6 ms (target 25) and `crowd` 26.9 ms (target 16) are inside their limits but miss their targets; `bullets` 7.47 ms meets its target of 8. The packed Windows game was played from a new life to "Continue" and through the opening fight. A real `.exe` could not be built, because the export templates are not installed. Waiting for the review by Codex (`DESIGN/61`, last part).
- 2026-12-28: **Tests repaired (you).** All 66 suites pass, for the first time including `life_balance_world` with all 360 lives (about 14 minutes, six homes at once). `crowd` failed once at 41.8 ms (limit 40) while many suites ran together, and passed alone at 35.5 ms. Speed limits are wider because this PC varies: `souls` 40 ms (was 25), `bullets` 12 ms (was 8); the old numbers stay as printed targets, and both miss them today. The whole old game (`5bb0ed7`) is just as slow, so the new art is not the cause (`DESIGN/61`). Way to Foundation with typical play: still 138 to 157 minutes, target 20 to 30.
- 2026-12-28: **Fight floors and fight props are new.** Each region has a painted floor of its own (forest, autumn hills, ravine, marsh, jade garden, blood pens, frosty cliffs, storm rock, desert). Duels stand on carved platforms: sect ring, life-and-death ring, tribulation altar. 22 new or rebuilt props (swords in stone, bamboo, spider lilies, crystals, sect statues, war flags and more), most put together from parts the game already had. The Haigu Desert duel is now in a desert; before it used the hills. 0 Buzz (`arena.py`, `arena_ground.py`, `arena_cut.py`, `arena_mix.py`). Tests: 61 of 65 suites pass. `look` and `talent_events` fail as before. `bullets` and `souls` miss their speed limits today; with the old fight file `bullets` was just as slow (9.0 to 10.1 ms, new 7.2 to 9.1 ms), so the PC was slower. `life_balance_world` not run (too long in one piece; it can run in parts, `DESIGN/61`).
- 2026-12-28: **Techniques, hair and faces finished after your "go on".** All 19 finger and 19 spell pictures are painted anew and in the game (0 Buzz; `spell_again.py`, `spell_mix.py`). Painted projectiles were drawn upside down in fights: corrected in `bullets.gd`. The last nine women's hairstyles, the moustache, the goatee and the pointed beard follow the sheet (`ref_hair.reside`, `beards.py`). The eight women's faces now differ in jaw, chin, eyes, brows and nose (`true_women.SHAPE`). Tests: 63 of 65 suites pass (`bullets` only when run alone: it measures speed); `look` and `talent_events` fail as they did before this work; `life_balance_world` hit the 15-minute limit with no result, as before.
- 2026-12-28: **People now use the original reference itself (the user: "still look weird, use the original referrence").** Seven men's hairstyles, the ears, the cheek line and the look of the neck are cut straight from the mature sheet. 22 older men's styles and 16 women's styles keep their buns, crowns, tails and braids but wear the sheet's cap and long hair. One new style: "Loose under a gold clasp" (`tools/hd_parts/ref_cells.py`, `ref_hair.py`).
- 2026-12-28: **The first corrected face shape was scrapped by the user ("goofy").** All 28 men and 32 women now come straight from the user's two mature sheets with their own jaw, eye size and neck; nothing is stretched or repainted (`tools/hd_parts/true_heads.py`, `true_women.py`).
- 2026-12-28: **Scenes and faces corrected after your notes** (`DESIGN/62`): narrower heads, lower hairlines and jaws with a corner, as on your mature sheet; people are lit by the place, turn to each other and throw a shadow; inner disciples wear a painted robe of their sect.
- 2026-12-28: **Claude is art director for a while (you)**, with free use of the local ComfyUI (0 Buzz). New parts have twice the pixels; adult faces take the mature look of your two sheets; parts only, no whole pictures (`DESIGN/62`).
- 2026-12-28: Between two ages only the skin of a face fades; eyes, brows and mouth always come from one face. The Silvermane Wolf King has his own silver figure.
- 2026-12-27: **Tests can no longer touch your saves** (approved by you). `tools/run_tests.sh` uses a throwaway profile and stops if that fails; `test_look` and `test_review` refuse to run any other way. Proved with decoy saves; 63 of 65 suites green, the other two are the known outdated tests.
- 2026-12-27: **Baseline measured** (`PAH-P1-00`, plan approved by you; `DESIGN/61`). 63 of 66 suites green, no regression from the art refresh found. Two tests are outdated and one speed limit is too tight. The tests could delete the saves `life1` to `life3`; see the next entry. Waiting for the review by Codex.
- 2026-12-26: **Local art, sprites, UI and HUD refresh** (`DESIGN/60`). Reused the plain and embroidered rig pieces for creation outfits and carried those outfits into the preview and combat. Used the existing lacquer, brass, gravel and scene parts for the interface and playable views. 0 Buzz spent. Changes kept local at the owner's request.
- 2026-12-26: **AI Team workflow set (you):** Gemini researches → Codex plans → you approve → Claude Code builds and tests → Codex reviews → Claude Code fixes → you approve → commit and merge (`AGENTS.md`, `AI-TEAM-STATUS.md`). The launcher is in `PAH-AI-Team/`.
- 2026-12-26: **DeepSeek removed (you).** In OpenCode, Sonnet takes its kind of work. Older entries that name it stay as history.
- 2026-12-26: **A decision of yours from 2026-12-23 that existed only on your PC:** the twelve story people age, die and are followed by successors (design first). Not yet placed in the five stages of `DESIGN/56`.
- 2026-12-25: **Outside review** (your file `Path-Against-Heaven-Claude-Code.md`): only its four suspected bugs were taken into build 8, because they were real and one put saves at risk. Its other parts wait for your word; stage 1 stays as agreed.
- 2026-12-25: **Balance finding** (18 lives for each way to play): nobody dies before Foundation, but 3,700 to 6,700 spirit stones are left over and lives with content hunt only 2 to 7 times. Goes into G1 and G2.
- 2026-12-24: An art that is broken off before it is released gives its Qi back and is ready again after one second.
- 2026-12-24: **Evening light in all towns** and **text style B** approved by you.
- 2026-12-23: **Xianxia check** (`DESIGN/58`), all corrections go into stage 1: Japanese and Nordic parts in the art are replaced; clothes 短褐, 劲装, 道袍 / 襦裙, wanderer with bamboo hat; from Foundation flying sword and hand seals; face and fated encounters are new. **Common realm names (your decision):** Spirit Transformation, Void Refinement, Body Integration, Mahayana, Tribulation Transcendence, then Immortal Ascension as the threshold. Still nothing built; stage 1 waits for your word.
- 2026-12-23: **Movement and clothes** (`DESIGN/57`) go into stage 1, one sample first. Four cuts of clothes for each gender in character creation, the rest in the game; the robe you wear will be seen. **You said: wait for my response.** So stage 1 has not begun.
- 2026-12-23: **Topic 12, order of work, agreed** (`DESIGN/56`): five stages, each a slice of every topic and a build you play. Moved out of version 1: divine beasts, escape of the soul, 1,000 people, your own sect (switched off). You play the builds; for version 1 you look for others.
- 2026-12-23: **Topic 11, high realms, agreed** (`DESIGN/55`): second body, own domain and own arts, tearing space, the threshold; one realm for each update after version 1; at most three loved ones can be lifted up; more realms above Dao Origin in the upper realm. Measured: 18 ms a month with 240 people; six Nascent Souls after 60 years (too many).
- 2026-12-23: **Topic 10, death and heirs, agreed** (`DESIGN/54`): last year, will, last words, scroll of a life with a gallery in the main menu; the grave becomes a place and later a secret realm; from Nascent Soul the soul can flee, at most twice; reincarnation later.
- 2026-12-23: **Topic 9, money and crafts, agreed** (`DESIGN/53`): stones can be absorbed with a monthly limit; crafts as a way of life; your own shop with a hired person; about one in five careless lives dies before Foundation, careful ones hardly ever.
- 2026-12-23: **Topic 8, love and adult scenes, agreed** (`DESIGN/52`): scenes from written parts for the living world, own routes for special people; two settings, sensual and explicit; no theme forbidden inside the fixed lines (18+, no relatives, no animals); a household of several as a way of life; dark scenes only on optional paths with their own switch.
- 2026-12-23: **Topic 7, sect life, agreed** (`DESIGN/51`): you ask a master and they decide, a master can also make an offer; a different life in each sect, Qingxu first; one small duty a year that can be paid off; leaving and betraying are possible, with a price.
- 2026-12-23: **Topic 6, main story, agreed** (`DESIGN/50`): the man in grey acts in the world and may once take the face of somebody close to you (no love scenes from then on); decisions return; waiting costs. **Second story, your idea:** the founder of Jiuchong and a lover from the upper realm cut the road to save this world; the gem is the hidden key. **Immortal Ascension is the highest realm of the lower realm;** the upper realm is a second world, the last great update.
- 2026-12-23: **Topic 5, people, agreed** (`DESIGN/49`): deeper first, then 500 and 1,000 people, measured each time; offline game with regular updates, nothing online; close people chosen by the game and by you; great events that change the world, a sect can be destroyed for ever, rarely and with signs.
- 2026-12-23: **Topic 4, fights and enemies, agreed** (`DESIGN/48`): 13 archetypes on top of living people; 20 beasts from Chinese myth; the Flood Dragon lives in the world and can become a true dragon; six divine beasts, one of each, killable only at the highest realms; five choices after a fight; revenge depends on nature. Taming after version 1.
- 2026-12-23: **Topic 3, cultivation, agreed** (`DESIGN/47`): cultivation methods with a price, demonic ones open to all; focus steady, forced or comprehend; bottlenecks hardly before Core Formation; worst root three times the years of the best at the same real time; dantian picture.
- 2026-12-23: **Topic 2, first hour, agreed** (`DESIGN/46`): six pages before the opening; story life or free life (the story can be met later through a rumour); unlimited rerolls with a Fortune bonus for accepting your fate; the gem is an object with a page of its own; a plain beginner guide teaches. Never "swordsman": sword cultivator 剑修.
- 2026-12-23: **Audit of the whole game, topic by topic** (`DESIGN/45`). Nothing is built until the topics are agreed. **Topic 1, techniques, is agreed** (`DESIGN/44`): weapon and element aptitudes decide the start; 40 base arts with many versions; four mastery steps; four skill slots that open slowly; arts can be stolen, die out and return. Creating your own arts comes after version 1.
- 2026-12-23: **Buzz:** "never mind on buzz just keep generate image/art. buzz is not a problem dont skip on it." So no more asking before a batch; still dry first, logged and reported. New paintings still only become parts.
- 2026-12-23: **One look for the whole game** (your decision): fights, places and main page get the look of the story scenes and the title. New milestone **V** (`DESIGN/43`), after playtest build 7 and before L7 goes on. No game file changed yet; the samples are in `DESIGN/samples/43-one-look/`. Version 1 grows by about one milestone, so the share that is done falls from about 80 % to about 70 % (estimate).
- 2026-12-23: **L6 Love, children, legacy built** (`DESIGN/40`): one function (`Kin.can_love`) stands before everything romantic: 18+ on both sides, no blood, step or foster family, nobody raised or taught as a child, never the twelve or the four disciples; tested with 100,000 random pairs over four generations. 32 scenes of love and family and 3 adult nights (18+ switch; sensual, the light goes out before the most explicit part: *my choice*, `DESIGN/21` allows more explicit text). After death you go on as child, disciple or stranger in the same world.
- 2026-12-23: **Golden Core and Nascent Soul built** (`golden_core.gd`): a common root needs about 72 years from Foundation to Core and 167 more to Nascent Soul. Late Foundation takes longer than before. A body takes only six Qi Gathering Pills a year in full.
- 2026-12-23: **L5 Allies, crafts, resources built** (`DESIGN/39`; `party.gd`, `craft.gd`, `nature.gd`, `goods.gd`, `craft_panel.gd`, `craft_game.gd`): up to two friends fight beside you with their own face and art, are wounded, die or go home after 60 days; 38 recipes in three crafts, nine grades, five qualities; three small games of about 15 seconds or "Trust your hands"; pills with a halo work half as strong again; excellent pieces get a name and remember their fights; herbs and ores in eleven places run low and grow back; hunting grounds can be hunted empty; a third of the people have a craft, teach, can be robbed of a recipe, and move the prices in Qinghe; people buy pills they need. *Filled in by me:* all numbers. An alchemist of the third grade earns about 90 spirit stones a month in the test.
- 2026-12-23: **A gap found and being closed:** you could never rise above Foundation Establishment, but chapters 3 and 4 of the main story begin at Core Formation and Nascent Soul. `DESIGN/31` wrongly said "built". Part G of `DESIGN/39` adds the Golden Core (nine grades) and the Nascent Soul.
- 2026-12-23: **L4e Three hundred** (`DESIGN/38`, `crowd.gd`): about 240 cultivators in full, 42 townsfolk, the 12, and a crowd of about 2,600 cultivators and 100,000 mortals as numbers; a stranger you speak to becomes a person, forgotten people step back. Three worlds of 200 years: 234 to 256 people, no sect above 45 % of all power, no empty region, 9 ms a month, a save of about 0.5 MB. Long absences end with a sum; "Skip to the end" no longer freezes. Snapshots every ten years for finding bugs.
- 2026-12-23: **L4d Sects and the Heavenly Dao** (`DESIGN/37`, `sects.gd`, `contest.gd`): treasury, name, head, two factions, succession; the Grand Competition every third year and the Gathering of Geniuses every tenth, with you in the ring; rivals for the strong, blows for the overgrown; rankings. Two scenes: two cups of tea, the new head.
- 2026-12-23: **L4c Events from lives** (`DESIGN/36`, `arcs.gd`, `ink/events/souls.ink`): 24 scenes with living people (feud, bet, debt, betrayal, guard, farewell, funeral ...), about 3 to 4 in a year, never the same person twice with the same scene. The annals of the world name every year and can be searched (`annals.gd`).
- 2026-12-23: **L4b Memory, grudges, rumours** (`DESIGN/35`, `bonds.gd`, `deeds.gd`): people remember what you did, grudges have three levels, stories travel along the roads and change on the way, your name differs from place to place.
- 2026-12-23: **Scene kit finished** (`DESIGN/33` §2): 100 scenes from 164 parts; no whole painting is left in the game. 94 old pictures deleted (they are in the git history). 381 of the 500 Buzz for it. Settings: moving pictures on/off, event text step by step or all at once.
- 2026-12-23: **AGENTS.md corrected:** it said that no picture may be bought at all. Your words were: "you can create new image but it need to turn into mix and match part." So: parts only, `dry` first, at most 6,000 Buzz for version 1.
- **Buzz:** 4,556 before this session + 245 (story paintings, replaced since) + 381 (scene kit) = **5,182 of 20,000**; 626 of the 6,000 for version 1.
- 2026-12-23: **L4a Sixty lives built** (`DESIGN/34`, `scripts/core/souls.gd`): 25 cultivators live month by month beside the 12 and the 40 townsfolk: eight goals with a reason, training by root, breakthroughs, journeys, wounds, death, newcomers every spring. Six test worlds of 100 years: 34 to 36 alive, 41 to 62 deaths, no sect under six, a month costs about 1 ms, the same life tells the same story after loading. In the game: "Cultivators here" with portrait, talk and biography; "While you were away" after a seclusion; F9 shows everybody. *Filled in by me:* all numbers; a heart that grows dull after three years behind a closed door (at most -40 %).
- 2026-12-23: **Everything from parts, and faces that change (you: "i want all art, cg and image is from mix and match creation … also i want all characters to have ever changing expression"):** `DESIGN/33`. New paintings are raw material only. Faces: every painted face is split once into skin, brows, eyes, iris and mouth (`tools/portrait_parts/face_split.py`), 32 moods as numbers (`scripts/core/mood.gd`), 1,600 paragraphs carry a mood tag, faces react in talks, shops, auctions and fights, everybody blinks. No Buzz. The Sovereign is made from parts too. Scenes: kit in progress (limit 500 Buzz).
- 2026-12-23: **All 139 events and about 475 short lines rewritten** in the new style with the new secrets, by six writers from one brief, checked by a tool that compares choices, locks, numbers and effects with the old text. The scenes of the 12 people are 70 to 80 % longer than before; they are read paragraph by paragraph now. *Filled in by the writers and kept:* Wen Zhao was the seventh body of the Patriarch, eight years ago; 852 name tablets in Fang Ji's cellar; Bo knocked at the door and Xue Lang held it shut; Old Liu says Ning Yu's name only after you know it.
- 2026-12-23: **Reading:** text comes paragraph by paragraph (click, Space or "Read on"); choices come after the last one; a fight starts only when you have read the lines before it.
- 2026-12-23: **All art by mix and match (you):** "i want all art, cg and image is from mix and match creation not from new image generation". No image is generated any more, no Buzz is spent any more. The 26 story pictures painted earlier the same day leave the game and are rebuilt from our own parts (`tools/places/story.py`).
- 2026-12-23: **Full control up to version 3 (you):** "i give you full access to create till version 3. You can use sub agents as you wish. Make sure to read novel on wuxiaworld to learn about writing style". The order stays: S → L4a … L8 (version 1) → P1–P5 (version 2) → A1–A3 (version 3). *Not changed by this:* the Buzz limit of 6,000 (you gave it for version 1; you will be asked before more is spent), nothing is published, keys stay secret, 18+ and family rules.
- 2026-12-23: **Full control for all of version 1 (you):** "i give you full access to create till version 1". Details are decided by the agent and written down here. Fixed limits: up to 6,000 Buzz, nothing is published anywhere, keys stay secret, 18+ and family rules. A build to play after S, L4a, L4e, L6, L7 and at the end.
- 2026-12-23: **New main story (you: "completely new story … a unique gem that can help cultivation", "the fall, then rebirth", "Three disciples", silent gem):** `DESIGN/32`. Replaces the black seed and `DESIGN/05`. It can be ignored completely. The 12 people keep names and faces and get new secrets.
- 2026-12-23: **New writing style (you: "the way you write feel weird and awkward … learn from xianxia novels"):** `DESIGN/30` Part 0, measured against official translations; technique only, nothing copied. Every event is rewritten.
- 2026-12-23: **Playable opening built** (`scenes/prologue.gd`): nine pages, two fights with the Sovereign's power (won or lost, the story goes on), skip button, your answers to the tea and to the disciples come back in chapters 2 and 3. *Filled in by me:* the young man in grey says "the other three"; that is a clue that there was a fourth.
- 2026-12-23: **Story art:** 245 Buzz (batches 14a, 14b, 14c: 26 scenes, two pictures each, the best one used, 9 repeated because the picture missed its subject). 4,801 of 20,000 spent; 245 of the 6,000 for version 1.
- 2026-12-23: **Writing guide updated (you)** after comparing with Tale of Immortal (technique only, no text copied): different voices with a wit budget, open emotion and rank, two text lengths, lines that follow the relationship, awe at big moments (`DESIGN/30` §3.5, §4.6–4.9, §5.5). No event in the game has been rewritten yet.
- 2026-12-23: **New roadmap from your feature list, approved by you the same day** (wars and clans in version 2). 125 features placed in three versions (`ROADMAP.md`, `DESIGN/31-feature-map.md`). L4 now has five steps, a to e. Approved with it: sect wars, territory, diplomacy, spies, clans and ecology are version 2; eras, fate and rebirth version 3; servers, time while the game is closed, and photo mode are left out. No game code changed; L3.1f is done (build 6), so your playtest notes come next.
- 2026-12-19: Restarted from scratch; the old game was archived to `games/xianxia-v1-archive/`.
- 2026-12-19: Phase 1 approved (see `DESIGN/01-foundation.md`), plus an early combat prototype.
- 2026-12-19: Phase 2 approved: *Path Against Heaven* (see `DESIGN/02-identity.md`). Folder renamed. No age gate. Combat prototype moved to after Phase 3.
- 2026-12-19: Phase 3 approved: Liufang Continent, 12 regions (all full depth), 9-realm ladder (release cap Peak Nascent Soul), factions, own-sect founding (see `DESIGN/03-world.md`). Prototype deferred again; going straight to Phase 4.
- 2026-12-19: Phase 4 approved: everyone simulated, ages follow realms, protagonist starts at 15–16 with hard 18+ locks on all romance and sexual content, 3 origin casts, rival Jin Tianyu/Tianyao, the Heaven-Envoy, 8 companions with full agency (see `DESIGN/04-characters.md`).

- 2026-12-19: Phase 5 drafted (`DESIGN/05-plot.md`): layered truth (Heaven is someone → a parasite world), Jiuchong fell to war plus betrayal, the traitor became the Envoy, mortal = the seed's formation master, Old Liu a loyal servant, Gatewardens keepers of the formation, karma + Dao heart paths, attention meter, open-ended companions, consent-based harem, a double solitary reward, choice of legacy or restart at death, the Envoy unmasks as the cliffhanger.

- 2026-12-19: Phase 6 drafted: action-based time, seclusion plus active cultivation, origin roots, tribulation fights, free art collection with 3 quick-swap loadouts, 5 combat resources, graded/refined/bonded treasures, 4 crafts, bond-scaled dual cultivation (18+ locked), spirit stones + contribution + barter plus a full dynamic market, tiered NPC sim (300/3,000), medium sect management, 3 difficulty modes, slots + autosave.

- 2026-12-19: Phase 7 drafted: Ink-authored events, weighted pools + director, hidden fortune + seed, destiny threads, 4 world-event types, faction boards + NPC quests, subtle consequences + Chronicle, 4 adult scene categories under strict 18+/consent/toggle rules, ~870 events, vertical-slice-first writing order.

- 2026-12-19: Phase 8 drafted: WAI-illustrious + style lock, tag/seed consistency, script-sliced Skeleton2D rigs, 3,000 Buzz beta (balanced split, 5 batches), layered protagonist kit (youth SFW / adult stages), CC0 audio, procedural ink UI.

- 2026-12-19: Phase 9 drafted: M0 tech prototype (Godot+APK, Ink, rig combat, sim bench, saves, Batch 0 art) → M1 core systems → M2 vertical slice → M3 Beta 1 → M4–M6 act betas → M7 release; milestone gates with builds and reports; local git now.

- 2026-12-19: M0 gate feedback: Android set aside (PC only); combat to become a top-down 3/4 action RPG with bullet elements, like Tale of Immortal (left/right-flip figures, mouse-aimed element × form basic attack, random art affixes, bullets grow with realm); auto skills off by default (per-skill toggle); hybrid fighting locations (action maps + arenas); tiles + painted props; mouse + keyboard only. Draft `DESIGN/06b-combat-v2.md`; proposed milestone M0b.

- 2026-12-19: Combat v2 approved; docs 01/06/08/09 annotated; M0b started.

- 2026-12-22: r2 playtest: 7 notes → **M1b.3 Living Sects** (`DESIGN/19`). Origins removed; home picked on the map; sect rank from the root, a strong test raises it one; the root can be hidden (skill check, consequences); joining stays possible later; tasks are real trips; allowance collected monthly; ~4 deep NPCs per sect; text 40% bigger; polish before new content.

- 2026-12-22: Story without origins approved: every hero is the reborn formation master of the Jiuchong Sect; the sect you join decides who hunts you (Fang Ji / Qin Wuya / Ku Rong).

- 2026-12-22: "Do step 2&3 first": F1 and E before the playtest-1 fixes. People (`DESIGN/20`): the 12 suggested characters; a People list plus visits; 5 scenes each = 60; personality for you and them (5 pairs, starts neutral, changes people and special choices, never fight numbers). Portrait batch 9c: 64 of 70 Buzz.

- 2026-12-22: **New direction** after nine question rounds (`DESIGN/21`, approved by you the same day): a living world without a fixed story, 300+ people, walkable regions, people and buildings from parts kits, heir or disciple after death, explicit text in version 1, new ideas wait in the backlog. The first build is a small test region. Forbidden list unchanged; new checks for family ties and for people you raised.

- 2026-12-22: **Places are clicked, not walked** (you): a town is one picture, clicking a building opens its menu, wild places work the same way, fights stay in the arena. Every place lists the people in it with name and portrait. The walking area, the walking clock and fights on the spot are dropped from the plan.

- 2026-12-22: "build Willow Ferry this way" (you): five buildings, menus with the owner's portrait, ten villagers. *Filled in by me:* the clinic's fee stays below the price of a healing pill; villagers grow old and are followed by others; the old page stays behind "Cultivate & tasks".

- 2026-12-22: **L2 started** (you): the executor builds the main tasks, the orchestrator paints, polishes and reviews. First task: character creation with parts and sliders (`DESIGN/25`). Your look changes only through events. Old saves start fresh. Not taken over: waist, hips and bust sliders before 18 (hard rule); muscle opens instead. Art approved: 16 Buzz youth faces, 48 fight figures, up to 60 faces and hair, up to 12 ground for Qinghe City.

- 2026-12-22: **Portrait art, round 2** (64 Buzz): youth faces (2 per gender, plain, clothed), 3 more hairstyles and 2 more faces per gender. Now 6 hairstyles and 5 faces per gender. The cutting tool also cleans the older faces: no loose blue strands, no dark edges at the neck, no gap between jaw and long hair. Sheet: `DESIGN/shots/kit/portraits_l2.jpg`.

- 2026-12-22: **Fight figures, round 2** (24 of the 48 Buzz): 5 more hairstyles for each of the three bodies and a village outfit in the same pose, so all moves and body shapes keep working. Hanging hair falls over the back and swings. Sheet: `DESIGN/shots/kit/fighters_l2.jpg`. In fights as soon as character creation is merged. Tools: `fighter_hair_guide.py`, `fighter_hair_cut.py`, `fighter_village_guide.py`, `fighter_village_fix.py`, then `fighter_rig.py` with `figures/<rig>_village.json`.
- 2026-12-22: **Pacing checked against build 2** (executor): nothing got slower in L1. A life with all its content takes the test player about 141 minutes to Foundation in both versions, the core loop alone 25 to 30. The 20 to 30 minute target is for the core loop only (your decision), but this test still compares it with full lives. Biggest part: sect tasks, about 60 minutes. The 3,900 stones left over are partly because the test player never buys gear. Open for you: is one to two hours with content right?

- 2026-12-22: **Willow Ferry polished** (no Buzz): boards with brush writing over the doors (杂货 shop, 酒馆 tavern, 医馆 clinic), a wine banner, a new village gate with its name 柳渡, a roof colour per building, and the shop window is clear. Tool: `tools/building_parts/signs_gate.py`. Picture: `DESIGN/shots/kit/willow_ferry_l2.jpg`.
- 2026-12-22: **Qinghe City's ground is painted** (8 of the 12 Buzz): canal, city wall, drum tower, two paved streets; the skyline is made from our own roofs. It is only the picture (`project/art/towns/qinghe_city.jpg`). Its shops, people and menus come with the next town step and need your answers first. Preview with a few buildings: `DESIGN/shots/kit/qinghe_city_preview.jpg`.

- 2026-12-22: **Character creation is in the game** (executor, reviewed and merged): a Look page with hair, face, clothes, body and Random; portrait and fighter change at once; the coming-of-age page at 18; events can change the look (`look_set`). Old saves are listed but start fresh.
- 2026-12-22: **Looks change with age** (you: "instead changing face at 18, I want appearance to change as character ageing"): driven by the share of the lifespan, four adult looks per face with slow fades, grey hair, a breakthrough makes you younger, 15 to 18 you grow bit by bit (`DESIGN/26`). 128 of the 140 Buzz. *Kept as a hard rule:* the face before 18 is always a youth's and is never blended with an adult one, so that one step stays. All eight faces now have a youth version and can be chosen at creation.
- 2026-12-22: The cutting tool was at fault for small damage on some men's faces (a notch in a brow, pale spots on the ears, dark patches under the brows of one face). Fixed, all faces cut again.
- 2026-12-22: **Your five notes on build 4** (`DESIGN/27`): no portrait on the Name page; mutated roots count at the examination by rarity; kit parts cleaned; the 12 named people and every event scene are made from parts; Qinghe City comes next. Event pictures are an empty place with the people and you in front.
- 2026-12-22: "recreate place using mix and match" (you): places are one base picture plus pieces plus light, written in `project/data/places.json`. New places cost no Buzz.

- 2026-12-22: **Qinghe City** (`DESIGN/28`, two question rounds): three districts, 14 places, 30 people, trade as the reason to come. Made by mix and match from paintings we already had: **0 of the 60 Buzz spent**. *Filled in by me, please check:* the numbers for prices, auction, law and requests in `DESIGN/28`.

## L3 status (Qinghe region)
| Task | Status |
|---|---|
| 3.1a Qinghe City: three districts, 14 places, 30 people, shops split up | ✅ in the game (`DESIGN/shots/kit/qinghe_city.jpg`) |
| 3.2 A picture of its own for every place on the map, by mix and match (`DESIGN/29`, 0 Buzz) | ✅ in the game (`DESIGN/shots/kit/places.jpg`) |
| 3.1b Prices that move, with reasons, and the guild's price board | ✅ in the game |
| 3.1c Auction with live bidding, and a proud loser on the road | ✅ in the game (`DESIGN/shots/kit/auction.jpg`) |
| 3.1d City lord's hall, the law, and work for the city | ✅ in the game (`DESIGN/shots/kit/law.jpg`) |
| 3.1e Small wishes of the thirty (2 or 3 a month) | ✅ in the game (`DESIGN/shots/kit/wishes.jpg`) |
| 3.1f Tests, balance, **playtest build 6** (`DESIGN/L3-playtest6.md`) | ✅ out; waiting for your notes |

**Checks (2026-12-22, 3.1a):** 37 test suites pass (the bullet test alone, 5.6 ms, limit 8.0); the town test now has over 5,000 checks. 24 of 24 screen scans pass with the three districts and all 14 menus. The balance suites were not run again: no price or rule changed.

**Checks (2026-12-22, 3.2):** all 35 suites and the look test pass; the town test checks that every place has its own picture. The new `places` screens pass at 140, 168 and 190% text, normal and wide. The bullet test and balance suites were not run again: no rule and no fight changed.

**Checks (2026-12-22, 3.1b):** all 36 suites pass, with the new price test (4,228 checks). The life simulations pass: all six home towns, 20 of 20 lives reach Foundation in each group, at 20 to 22 years. The city screens pass at 140, 168 and 190% text.

**Checks (2026-12-22, 3.1c):** all 37 suites and the look test pass, with the new auction test (13,152 checks). The city screens pass at 100, 140, 168 and 190% text. No shop price and no fight rule changed, so the life simulations were not run again.

**Checks (2026-12-22, 3.1d):** all 38 suites and the look test pass, with the new law test (255 checks). The city screens pass at 140, 168 and 190% text. The life simulations were run again, because the gate can now stop a life with a bad name. All six home towns pass, and 20 of 20 lives reach Foundation in each group.

**Checks (2026-12-22, build 6):** all 39 suites pass, with the new wishes test (1,247 checks), and the look test. The bullet test passes alone (4.4 ms, limit 8.0). 24 of 24 screen scans pass (three text sizes, two window widths). The life simulations pass again; the test players do not use the auction, the city's work or the wishes, so only your play can tell if those pay too much or too little. The Windows file was started on Linux only. No Buzz spent.

## L2 status (people kit)
| Task | Status |
|---|---|
| 2.1 Character creation: parts, sliders, Random, coming of age (`DESIGN/25`) | ✅ |
| 2.2 Portrait art: 6 hairstyles and 4 faces per gender, each face at five ages | ✅ |
| 2.3 Fighters: 6 hairstyles, village clothes, sect robe, grow, go grey and bend | ✅ |
| 2.4 Ageing for you and the villagers (`DESIGN/26`) | ✅ |
| 2.5 Willow Ferry polish, Qinghe City's ground | ✅ (the city itself is L3.1) |
| 2.7 Your notes on build 4 (`DESIGN/27`): Name page, mutated roots, clean parts, named people and event scenes from parts | ✅ |
| 2.6 First sounds | ⬜ needs a question round |
| **Playtest build 4** (`DESIGN/L2-playtest.md`) | ✅ your five notes are done |
| **Playtest build 5** (`DESIGN/L2-playtest5.md`) | 🔨 out; waiting for your notes |

**Checks (2026-12-22, build 5):** 37 test suites pass (the bullet test alone, 6.5 ms, limit 8.0), new: `test_scenes` for the event scenes. 24 screen scans pass (three text sizes, two window widths). The three balance suites pass: the core loop takes 22 to 31 minutes to Foundation by root, a typical life with all its content 133 to 153. The Windows file was started on Linux only. No Buzz spent on places.

**Checks (2026-12-22, build 4):** 36 test suites pass (the bullet test alone, on an idle machine); `test_age` walks all eight faces through whole lives. 24 screen scans pass (three text sizes, two window widths, the new pages included). The three balance suites pass with the same numbers as before (240 lives with content, none stalled; plain play 26–30 minutes to Foundation). The Windows file was started on Linux only, with an 88-year-old life. Known: at the largest text the equipment tab needs a little scrolling for its last label.

## L1 status (test region)
| Task | Status |
|---|---|
| 1.1 Parts list and person description (`DESIGN/22`) | ✅ 94 parts listed, none painted for the kit yet |
| 1.3 Body shapes and sliders | ✅ no Buzz spent |
| 1.4 Make-a-person tool | ✅ portraits: 36 combinations, any hair, skin, eye and cloth colour (`DESIGN/shots/kit/portraits_game.jpg`). Figures keep one hairstyle and one robe until they are painted |
| 1.2 Painting test 1, people | ✅ portraits: per gender 3 hairstyles, 3 faces (one old), 2 robes. 92 of 140 Buzz spent; 8 of that were repaints. Fight figures came with L2 |
| 1.5 Painting test 2, buildings | ✅ 32 parts from 9 paintings, 36 of 70 Buzz (`DESIGN/23`) |
| 1.6 Five buildings from parts | ✅ approved (`DESIGN/shots/kit/buildings.jpg`); in the game |
| 1.7 Willow Ferry as one picture (`DESIGN/24`) | ✅ ground painted for 12 of 12 Buzz; buildings light up with their name |
| 1.8 Menus: shop, tavern, clinic, homes, gate, ferry; willow woods with a boar fight | ✅ |
| 1.10 Ten villagers who change places, grow old and are followed by others | ✅ they only talk for now |
| 1.11 Tests, screens, balance | ✅ |
| **Playtest build 3** (`DESIGN/L1-playtest.md`) | 🔨 waiting for your notes |

**Checks (2026-12-22, build 3):** 34 suites and three balance suites pass; `test_town` plays every menu and 300 years of villagers. 18 screen scans pass (three text sizes, normal and wide window). The bullet test passes alone (7.4–8.0 ms, limit 8.0) but fails when the machine is busy. The Windows file was started on Linux only, and showed a save in Willow Ferry correctly.

**Watch (from the world simulation, not a failure):** a typical life with all its content reaches Foundation after about 132–153 minutes, with 3,300–4,400 spirit stones unspent. Build 2 was the same; the 20–30 minute target is for the core loop only. To look at when alchemy and crafting (L5) give money a use.

## M1b.3 status (Living Sects, `DESIGN/19`)
| Part | Status |
|---|---|
| A Bigger text (Small / Normal / Large), friendly spars without spoils, common forging materials, clean icons | ✅ |
| Motion polish for the new fighters (branch `art-redo`) | ✅ 3 rounds, in the game |
| B Homes: six homes on the painted map (creation page 2) | ✅ |
| C Examination: the root sets the rank, a strong fight raises it one, the root can be hidden | ✅ |
| D Monthly allowance, task trips, promotions, joining after 20 | ✅ |
| **Playtest build 1** (`DESIGN/M1b3-playtest1.md`) | ✅ out; your notes come with build 2 |
| F1 New fighters, motions and portraits in the game: youth and adult looks (switch at 18, checked in code), nine sect robes, foes in their own colours | ✅ |
| E People (`DESIGN/20`): 12 characters, 60 scenes, talk / spar / gift / help / enemy, visits, personality | ✅ |
| **Playtest build 2** (`DESIGN/M1b3-playtest2.md`) | 🔨 waiting for your notes |
| F2 Rest of the art redo | ⬜ each step priced and approved first |

**Build 2 checks (2026-12-22):** 31 test suites, the bullet test (7.2–8.0 ms, limit 8.0) and three balance suites pass; every choice in the 60 scenes is played by a test; screens checked at three text sizes on normal and wide windows; the Windows file was started on Linux only, not on a Windows PC.
**Art budget:** about 4,556 of 20,000 Buzz spent (ageing, batches 12a to 12d: 128; event places 13a: 120 of 120; sect people 13b: 132 of 200).

**Art for the build 4 notes (2026-12-22):** painted on Civitai (batches 13a and 13b), cut and in the game. The rented GPU was dropped (too much handwork; its lists `gpu13*`/`gpu14*` and `tools/gpu_*.py` stay as a prompt collection).

**Watch at the playtest (ageing):** a quick life reaches Foundation at about 21, and then lives to 250, so its first wrinkles come after 55. Only slow or long lives see much ageing on the hero.
**Watch at the playtest:** few lives reach inner disciple by promotion (7 of 120 simulated typical lives); outsider tasks pay only 3–6 spirit stones.
**Known leftovers:** plain cloth behind a raised arm on the new male fighter; the pause, loadout and auto panels in fights are still plain grey; the market list is long (idea: tabs); sound has no milestone yet.

## M0b status
| Task | Status |
|---|---|
| b.1 Top-down movement, Y-sort, camera | ✅ |
| b.2 Mouse aim + element × form basic arts | ✅ 7 forms × 9 elements |
| b.3 Ultimate/movement/slots/flying swords, auto toggles off, loadout screen | ✅ |
| b.4 Affix system + loot | ✅ 15 affixes, drops |
| b.5 Bullet engine + enemy patterns + 2,000-bullet benchmark | ✅ 3,092 bullets 6.2 ms |
| b.6 Action map + 3 packs + boss with bullet phase | ✅ |
| b.7 Top-down arena duel + AI/auto-battle in 2D | ✅ |
| b.8 Art Batch 0b (ground + props) | ⚠️ 60/60 Buzz; ground/trees failed (character model), see report |
| b.9 PC builds + report | ✅ `DESIGN/M0b-report.md` |

- 2026-12-19: M0b built: top-down combat (element × form, affixes, bullet engine, Baishou map, CF boss, arena), all tests pass, PC builds. Art lesson: WAI-illustrious can't do ground textures/trees (adds people; needs 'no humans'; still poor for flat textures).

- 2026-12-19: You supplied 8 reference screenshots (a modern xianxia duel game + Tale of Immortal). Adopted: ink-wash field + bold VFX, reference skill bar (LMB/RMB/Q/E/R/F/Space/Shift + 1–5 items), duel-layout HUD everywhere, flee by chance, up to 3 companions + Take Over, swarms + giant bosses, domains/summons, zoom by fight type, ink shader + small ink test. Draft `DESIGN/06c-combat-v2.1-references.md`; proposed milestone M0c.

- 2026-12-19: Combat v2.1 approved with the fall rule changed: if you fall it is a defeat and companions try to flee with you (success = badly wounded, failure = enemy's choice). M0c started.

## M0c status
| Task | Status |
|---|---|
| c.1 Reference skill bar (LMB/RMB/Q/E/R/F/Space/Shift, 1–5 items, ward + Neutralize) | ✅ |
| c.2 Duel-layout HUD everywhere + damage labels | ✅ |
| c.3 Flee (X, chance, consequences) | ✅ |
| c.4 Companions (≤3, F1–F3, G Take Over, you-fall rule) | ✅ |
| c.5 Swarms + giant Wolf King | ✅ |
| c.6 Set pieces (blade screen, sunburst, glyphs 五/九, summon, ink domain) | ✅ |
| c.7 Zoom by fight type + ink ground/prop shaders | ✅ |
| c.8 Ink-wash art test (14/15 Buzz) | ✅ |
| c.9 Tests (6 suites) + PC builds + `DESIGN/M0c-report.md` | ✅ |

- 2026-12-19: M0c built and tested. Biggest remaining gap: real character art (still the tinted M0 rig).

- 2026-12-19: M0c playtest feedback: bullets = aimed skills only (bosses: one radial ultimate), no creatures in props, allies only invited + situational, cleaner ground (plain wash + sparse decals, 4 Buzz), maximized window + dropdown menu + window controls. Recorded in `06c` §11; M0d (revision pass) started.

- 2026-12-19: M0d done: aimed attacks everywhere (bosses: one radial ultimate), den removed, allies invited-only + situational friend, clean ink-wash ground (decals + code-drawn tufts), maximized window, dropdown menu, pause menu with display/minimize/quit. `DESIGN/M0d-report.md`.

- 2026-12-19: M0e done: bodies dissolve, readable dark-ink HUD text, projectile art per form × element (+ element trails, painted showpieces), props solid + block projectiles + always behind, depth-sort root cause fixed. Tree regeneration failed twice; one complete ink pine salvaged. `DESIGN/M0e-report.md`.

- 2026-12-19: M0e playtest feedback: drops need real item art (not squares); spell/martial projectiles must be Civitai-painted, not code-drawn. Model availability tested via cost-only requests (see `DESIGN/06c` notes in M0f report): usable on-site = Xianxia map icon (SD1.5), Chinese Dragon, Chinese Ink, Game tree, Cultivation World (Anima). Not served: Taoist, Chinese illustration, Chinese weapons, Game Item UI, Chinese architecture; Game icon Institute XL accepted but jobs hung in "preparing" (cancelled, 4 Buzz refund expected).
- 2026-12-19: M0f decisions: loot icons = DreamShaper XL (10 icons, approved, cut-outs cleaned per review); effects = Anima + Cultivation World LoRA for everything (~9 Buzz/sprite floor); option C = one sprite per path, in the "glowing weapon" style (the blade glows with its element, small wisps, faint trail; no huge flame mass); every path gets a sprite incl. form-only (new element "none" = pure qi) and element-only (spell). Enemy attack sprites deferred to the monster-art round.

- 2026-12-19: M0f done: painted loot icons (10) and all 70 painted projectile paths (6 forms × 9 elements, 6 form-only, 10 spells) in the Anima glowing-weapon style; 710 Buzz this pass, 863 project total. `DESIGN/M0f-report.md`.

- 2026-12-20: M0f playtest: combat approved for now; characters look stiff when attacking/casting. Next-phase decisions: M0g animation pass first (rig v2 with hands/elbows, held weapons, hair+sash+apron springs, hip twist; smooth and flowing style; 3-hit chain per form; technique animations per type; idle/run/hurt/death/dash/ward/flee; hit-stop, screen shake with toggle, swing arcs, afterimages+dust; GIF previews; beasts later). Then M1 with the cultivation life loop first, delivered as playable sub-builds, with greybox character creation for all 3 origins. Draft: `DESIGN/06d-animation-m0g.md`.

- 2026-12-20: M0g built (`DESIGN/M0g-report.md`): 42 painted frames in game for the hero's sword clips; the rest on rig v2. M0g design approved and built (rig v2, keyframed flowing animation, chains, techniques, states, impact feedback). Preview review: far arm looked disconnected and off-colour (darkened copy), a foot vanished behind the other leg mid-run, weapons not truly gripped. Answer: frame-by-frame CG. Pilot: prompt-only frames fail (WAI makes reference sheets, poses ignore prompts, identity drifts); ControlNet is not served; **paint-over (img2img, strength 0.6) of rig renders works** (connected far arm, real grip, both legs). Decision: demo set now (sword chain, idle, run, hurt, dash = 42 frames at 12 fps, hilt-only sources, blade overlaid live so element blades still work), full frame sets for the final protagonist design in M2 (~270 frames ≈ 1,100 Buzz per design). Sword angles fixed (no lag on a held weapon).

- 2026-12-20: M0g reviewed: "combat looks better now"; still a bit clunky here and there (to fix in the next phase). Budget raised to 20,000 Buzz. The 3 floating lines = the hero's orbiting flying swords (code-drawn placeholder). Next phase: M1a (question round started).

- 2026-12-20: M1a question round: classic xianxia lifespans (QC 120 / FE 250 / CF 500 / NS 1000; Yan Shiqing → ~480), cave residence hub, time-lapse seclusion, 1–2 h per QC life, root by Fate roll (3 rerolls, +fortune) or free Choice within origin, shadow-self heart demon, fix all 4 clunky spots (painted↔rig, turning/start-stop, moving while attacking, hit reactions) + painted orbiting swords, full painted sets wait for M2. Draft: `DESIGN/10-m1a-cultivation-loop.md`.

- 2026-12-20: M1a design approved and built (`DESIGN/M1a-report.md`): creation, cave residence, seclusion time-lapse, breakthroughs, store/pills, train fights at your realm, Foundation tribulation (lightning + shadow self), old age/death, save v3, animation polish, painted orbiting swords. Balance bot: FE ages genius 25.8 / demonic 28.9 / mortal 59.2; ~55–68 min per QC life.

- 2026-12-20: M1a playtest: monsters-only training (humans only in special events/ruins/world events); NPCs drop their actual inventory; town market for all + sect store for disciples by origin; auto-collect loot; Q/E/R/F unlocked for beta (unlock-by-manual later); combat stats panel; seclusion slider/typed duration; passive cultivation at the cave whenever days pass (40%); seclusion pace OK. New beasts: Iron-hide Boar, Venom Serpent, Thunder Hawk, Stone-arm Spirit Ape (cut-out rigs per body type), own hunting grounds with mixed populations, realm bands; beast drops stay cores + stones. Draft: `DESIGN/10b-m1a1-revisions.md`.

- 2026-12-20: M1a.1 approved and built (`DESIGN/M1a1-report.md`): Train → Hunt (5 hunting grounds with realm bands and mixed beast populations, a beast king per ground), Iron-hide Boar / Venom Serpent / Thunder Hawk / Stone-arm Spirit Ape on cut-out rigs (quad, body chain, bird, brute) with their behaviours (charge + self-stun, spit + poison puddles, dive + lightning, boulders + slam + enrage), beast materials (sell at the market; crafting later), kings respawn after a year with halving insight, beast damage now follows the ground (bug: it ignored scaling). Balance bot: genius 26.3 / demonic 31.5 / mortal 55.1; 55–68 min per QC life. 156 Buzz.

- 2026-12-20: M1a.1 playtest: "all feel right" except (1) minor breakthroughs too punishing and (2) hunts too hard/long (QC6 took minutes in Baishou; died at lower levels). M1a.2 answers: +15% chance per failed attempt (resets on success), injury no longer lowers the chance; beast damage halved (kings unchanged); 3 packs on a 5/7-size map; insight per hunt kept. Side effect accepted ("accept faster lives"): FE at genius 24.6 / demonic 27.3 / mortal 51.9; balance targets moved. Probe: hunts cost the auto-battler 4–32% HP in 16–41 s. Builds `builds/path-against-heaven-m1a2-*`.
- 2026-12-20: M1b question round: starter five regions (Qinghe, Yunmu, Xuezhao, Baishou, Wanbao); painted map, click to travel; grounds spread by theme; caves are places AND you can seclude anywhere (open air = far more interruptions); ~25 greybox Ink events with per-event painted art; all four encounter types (ambushes, ruins, missions/bounties, world events); ruins = event chain + 1–3 fights; shops in towns and sects; 18+ toggle + guard + 2 decline-able test scenes; split into M1b and M1b.2. Draft: `DESIGN/11-m1b-world-map-events.md`.

- 2026-12-20: M1b design approved ("Approve, start building"): 20% passive cultivation on the road; a travelling peddler visits the cave now and then (basic pills/quick items at +30%, buys materials at −20%); all starting caves at qi 1.0. Building M1b.

- 2026-12-20: M1b build question: genius/demonic start at QC1 with no low ground nearby → answer "Sect training grounds" (Xuanji Beast Garden, Xuesha Blood Pens; QC 1–6, members only, no king).

- 2026-12-20: M1b built (`DESIGN/M1b-report.md`): painted map (img2img over a layout sketch, 4 Buzz), 19 places, click-to-travel with 20% road passive, place hub with backdrops, seclude anywhere (open air ×3 risk), Quiet Rooms, per-town markets, peddler, sect training grounds, Ink event player + director (density setting, drought fix, repeat suppression, cooldowns, once-only), 18 illustrated events (WAI, 95 Buzz incl. rerolls), road ambush arena, Beast Tide + Spirit Spring world events, journal + Chronicle, 18+ first-launch prompt + toggle + age/consent guard (also: no adult events before the cultivator is 18). Ink build tool lints tags, conditions and the adult guard. Balance with travel: genius 25.8 / demonic 28.2 / mortal 60.3; 48–64 min per QC life.

- 2026-12-20: M1b playtest (9 points): pity → +20%; foundation quality grades (cracked/flawed/standard/superior/perfect) from Dao heart & state, accumulated base, pills/items/place; affects power/HP, speed, later breakthroughs, lifespan; repair + rebuild; heart demon scaled by Dao heart + incense/Pure Heart Pill now; flying travel by treasure only; basic equipment now (character screen with equipment, stats, realm, manuals, companions); Chronicle moves to the character screen (milestones only), the tavern gives rumours/events; UI/HUD polish before the next phase: mix style (painted big screens, clean combat HUD), all screens, HUD extras (painted skill icons, minimap, enemy bars, battle log), Auto-battle button; art cap 1,000 Buzz ("don't skip on Buzz"). Draft: `DESIGN/12-m1b1-polish.md`.

- 2026-12-20: M1b.1 approved ("Approve, start building"), delivered as two builds (M1b.1a systems, M1b.1b UI/HUD polish + art); foundation numbers as proposed.

- 2026-12-20: M1b.1a built (`DESIGN/M1b1a-report.md`): pity +20%, foundation quality (5 grades, forecast on the breakthrough screen, mending pill, shatter and rebuild), heart demon scaled by Dao heart + incense + Pure Heart Pill, basic equipment (4 slots, 3 grades, stock per town, drops, selling), flying treasures (×0.5 / ×0.33 travel days), character screen (7 tabs, C), tavern rumours from world state, milestone-only Chronicle, clickable Auto-battle button. 12 suites pass; balance 25.8 / 27.6 / 60.0.

- 2026-12-20: M1b.1b built (`DESIGN/M1b1-report.md`): painted UI theme (paper panels in lacquered-wood frames, wood buttons, EB Garamond + brush headings), title + creation art, new hub layout (portrait card, big backdrop, grouped seal tiles), item icons on all item buttons, framed event art, map legend, settings in the pause menu; combat HUD rework (portrait, painted skill icons with cooldown sweeps, minimap, battle log, target frame, bars + realm badges over every foe, styled Auto button). Icon pilot chose Anima for skills. 391 Buzz (cap 1,000). Wind Anklets became Feather Charms (art kept producing feet).

- 2026-12-20: M1b.1 playtest (8 notes): demonic and every origin use normal five-element roots; mutated roots (Lightning, Ice, Wind, Dark, Light, Poison, Space, Time + Magma, Gravity, Illusion, Chaos from research) by parent-element fusion; 14 physiques + 10 bones with passives and 3 awakenings; Extended 9 attributes (Comprehension, Body, Divine Sense, Dao Heart, Fortune, Charm, Soul, Qi Control, Vitality) shown as numbers + grade words; demonic methods (devour, blood sacrifice, root/bone plunder, body seizing) open to any origin, costs karma + impurity + attention + bounty hunters, no dark gate; 11-slot drag-and-drop paper doll; slider contrast and auto-battle seek bugs. Merged into M1b.2 (3 builds 2a/2b/2c, ≤2,500 Buzz, separate rerolls 3/2/2, new game required). Design: `DESIGN/13-m1b2-identity-world.md`.

- 2026-12-20: M1b.2 approved. Research pass (Martial Peak, Renegade Immortal, Apotheosis, Perfect World, BTTH, Against the Gods, Eternal Supreme) → you added special eyes (8, gaze skill on N) and cursed physiques (4, curable doom) to 2a, body forging (9 stages) to 2b; backlog: heavenly flames, soul clone, restrictions craft, reincarnation memories. Illusion root takes Fire as a third parent. Design §13.

- 2026-12-20: M1b.2a built (`DESIGN/M1b2a-report.md`): five-element roots with per-element purity, 12 mutations by fusion / Heaven-born / Chaos, 9 new combat elements with painted paths, 14+4 physiques, 10 bones, 8 eyes with 3 awakenings and 36 skills on V/B/N, auras, curable dooms, 9 attributes in every formula, Train, attribute pills, root-testing ceremony with fate tablets and separate rerolls, Talents tab, inspection, slider and auto-battle fixes, save v5 (new game required). 13 suites pass; balance 25.1 / 30.4 / 55.4. 1,463 Buzz.

- 2026-12-20: M1b.2a playtest (12 notes): bigger text (+20% + setting), expand to wide screens, dark ink on parchment, combat summary on Overview, centred "Continue", no duplicate window buttons, event foes scale with your realm, clean grounds, pity +25%; Foundation from QC10 (+6 quality per layer, grade caps 10–11 Standard / 12–13 Superior / 14–15 Perfect; accept faster, rushing costs quality); curse deadlines grow with realm; every root, physique, bone and eye gets unique functions in cultivation, world/events, combat and crafts. Design `DESIGN/14-m1b2a-playtest-talent-functions.md`, approved as one build (2b).
- 2026-12-21: M1b.2b built (`DESIGN/M1b2b-report.md`): all 12 playtest fixes; Foundation from QC10 with grade caps; curse deadlines by realm; root functions (element switch, generating combos, clashes, resist/weak, place affinity) and a unique function per talent; 11-slot drag-and-drop paper doll with 7 artifacts on Z/C (second artifact slot at Foundation + DS 40); Spoils panel; demonic arts (Sutra, Graft Canon, Soul-Transfer Lamp) with devour, capture, plunder + graft, blood altar, Soul Lamp escape; karma / impurity / infamy; bounty hunters and bone diggers; body forging (9 stages, 4 baths, forged talents). Added a female hero portrait (was always male). Deviations: Medicine King [W] = pill price/strength until herbs exist; mastery functions wait for the arts phase; event functions in 2c. 14 suites / 305 checks pass; 160 Buzz.
- 2026-12-21: Tooling. The project now lives in the private GitHub repo `ThatRandomGuy-lab/path-against-heaven` (branch `main`); pull before work, push after reviewed milestones. OpenCode setup for working on your PC (`OPENCODE-SETUP.md`, `AGENTS.md`, `.opencode/agents/`): `pah-orchestrator` (Opus 5.5 high) asks question rounds, writes DESIGN/ROADMAP/PROGRESS and Ink story text, does the final review and commits; `pah-executor` (DeepSeek V4.1 Flash max) does a read-only review pass with pushback on M/L tasks, then builds and reports; it cannot commit, push or edit the plan files, and paid art runs ask you first. `tools/civitai_gen.py` reads `CIVITAI_API_KEY` on your PC and runs on Windows.
- 2026-12-21: M1b.2b playtest (6 notes): creation's left column covered by the Origin column; scrap origins for freedom; Settings on the title, Display out of the title; Qi Condensation in 20–30 min; auto-battle should avoid tribulation lightning; keys 1–5 dead in auto. Answers: **one combined build with 2c**; origins → **4 starts** (Qingxu servant, Xuanji disciple, Xuesha disciple, Wanderer) with no power limits; **black seed for everyone**, stronger for weaker roots; Choice = **12 talent points**, leftover points → attributes; creation as **5 step pages**; pace QC 25 / FE 30 / CF 35 / NS 40 min via **faster base cultivation only**; auto **dodges every telegraph + dashes**; warning circles **element-coloured, darker**; keys 1–5 always work; Settings button on the title, window mode only in Settings; **new game required** (save v6); art cap **up to 877 Buzz** (rest of M1b.2's 2,500). Design `DESIGN/15-m1b2c-starts-pace-world.md`, approved.
- 2026-12-22: Continued M1b.2c in Claude Code from GitHub (OpenCode had paused 1.7/1.8 waiting for a change; you confirmed **no change, continue**). Your answers: auto **holds its ultimate while a lunge winds up**; tribulation auto-dodge **kept, judged at playtest**. 1.8 merged and finished (see DESIGN/15 build log). 1.7 built: creation as 5 step pages; `Ui.dropdown` no longer widens to its longest item (the root cause of the 2b overlap).
- 2026-12-22: **Naming rule:** world-building, plot, events and names use xianxia / donghua / manhua terms (glossary `DESIGN/16-xianxia-glossary.md`). "Ruins" became **secret realms**: Ancient Shrine Secret Realm 古祠秘境, Fallen Immortal's Cave Abode 陨仙洞府, Blood Altar Secret Realm 血坛秘境; boards are the sect **Mission Hall** (contribution points) and Wanbao's **Bounty Hall**. Secret realms: keep progress on defeat, seal for a year then reopen with a smaller reward, Blood Altar warned not blocked, the abode is a qi 1.3 cave. Mission Hall: pay = contribution + some stones; missed deadline −10; a Contribution Exchange (store keeps stone prices); servant promotion at 100 contribution + QC 5 + the outer-disciple examination. Bounty Hall: named targets once per life; wanted cultivators may claim; your notice can be withdrawn for stones or forged away (gamble). Xuesha raids every 3–5 years; undefended villages burn; captives buyable only with the dark toggle; Xuesha disciples can lead raids. Root pace floor 1.4× for now. Entrance examination: yearly per sect, age ≤ 20, one try per sect per year, servant below QC 5 / outer from QC 5. Talents in events: Heavenly Eye hints under choices; Dragon Bone kings yield 35/50%; Tyrant/Fiend intimidation (Body/Divine Sense 22, else 50/50, failure = angrier foes); 1–2 stat options per old event.
- 2026-12-22: **Xianxia proofread** of all player text (two read-only passes: UI/HUD/data 165 changes + 15 global rules; story/world 98 changes; 汉字 all correct except 帝体 → 古帝体; no content breaches). Your names: HP → **Vitality**, the Vitality attribute → **Life Force**, sect store → **Treasure Pavilion** 藏宝阁, bag → **Storage Ring**, quick items → **Pouch**, realms "Qi Condensation, 6th Layer" / "Foundation Establishment, Early Stage", **Truth-Seeing Eye**, **Black Market**, **rogue cultivator**, **core disciple**, **spar**; Loadout → Technique Set. Content-rule fix: "Lead the raid" (takes captives) goes behind the dark toggle like buying captives, because coercive content may only live on the toggled dark path. Design `DESIGN/17-proofread.md` (+ appendices), approved; glossary `DESIGN/16` extended.
- 2026-12-22: **Xianxia writing guide** drafted (`DESIGN/30-xianxia-writing-guide.md`): general xianxia / donghua / manhua craft for storylines, events, dialogue, pacing and tropes, plus PAH house rules (glossary, Ink conventions, worked Ink event, adult-scene rules linked to `ADULT_WRITING_QA_PROMPT.md`, event QA checklist). Your choices: repo doc, general craft + PAH specifics, project adult rules + QA prompt link, full reference with worked examples. Glossary `DESIGN/16` links to it.

## Open questions
- 2026-12-22: **Art style change started** (`DESIGN/18`): you want a 2D manhua look for everything, mix-and-match creation, the full redo after the M1b.2c playtest. Style test 8a: 80 Buzz. **You picked C** for everything; Large mix-and-match, robe by sect and rank, fighter fully matches. Parts pilot 8b + 8c: **88 Buzz**, passed. Second pilot 8d: **80 Buzz**, male and female parts cut out, recoloured in code and assembled ✅. Fighter test 8e: **8 Buzz**, the repainted figure works with the existing rig and animations ✅ (you: a female fighter is the first job of the redo; today women fight with the male body). Female fighter 8f: **12 Buzz**, first version works with all animations; slender at 15–17, curvier only from 18 ✅. Main cast: 14 portraits, **84 Buzz** ✅. Clean fighter rigs for male, female 18+ and female 15–17, **8 Buzz** ✅ (in `art/rigs_c`, not in the game yet). Hidden trousers for the three fighters (batch 9b), **24 of 40 Buzz** ✅; painted grip hands rejected, the spear grip is solved in code. Total spent 3,876. Full redo about 4,600–5,100 Buzz, after the playtest.
- None blocking. **M1b.2c r2 is out for playtest** (`builds/path-against-heaven-m1b2c-r2-windows.zip`: name boxes and creation paging from round 1; report `DESIGN/M1b2c-report.md`, checklist `DESIGN/M1b2c-playtest.md`). Waiting for your notes. Next: fix the notes, then the 2D manhua art redo (`DESIGN/18`), female fighter first. Sound is still missing and has no milestone yet.
- Proposed in 2a, still to confirm at your next playtest: eyes get 1 Fate reroll; Choice mode allows minor talents only; Mortal difficulty cripples instead of killing on a cursed doom.
- All design phases 1–9 approved. M0 tech prototype in progress.

## M0 status
| Task | Status | Result |
|---|---|---|
| 0.1 Godot 4.8 + Android/PC export | ✅ | debug APK 28 MB (arm64, signed), Linux + Windows builds; build-tools 36.1.0 installed |
| 0.2 Git + layout | ✅ | repo on GitHub (private, `main`) since 2026-12-21; .gitignore/.gitattributes |
| 0.3 Ink runtime | ✅ | inkgd (godot4 branch) works on 4.8: tags, vars, gates, externals, 18+ guard; inkjs compiler via npm |
| 0.4 Art Batch 0 (≤50 Buzz) | ✅ | 45 Buzz: Bai Ruxue canon #1, Tuoba Lie (red-hair reroll), Qingxu gate bg, protagonist test, rig bodies; real rate ≈3.5–4 Buzz/image → beta cap raised to ~6,500 |
| 0.5 Rig pipeline | ✅ | bg removal + polygon slicing + patching → 9-part cut-out rig; procedural idle/run/attack/cast/hit/dash/death verified by rendered frames |
| 0.6 Combat slice | ✅ | weighty duel + ToI layer (barrages, flying swords, auto-cast, categories), 12 techniques, 3 loadouts, jump/flight, rival + spirit wolf + both; touch/keyboard/gamepad |
| 0.7 Auto-battle | ✅ | toggle, 4 presets, gambit rules editor, priority, auto-resolve; bot: all fights resolve, deterministic |
| 0.8 Sim benchmark | ✅ | 300 T1 + 3,000 T2 + 12×150 market: tick p95 2.1 ms desktop; on-device bench button in APK |
| 0.9 Save/load | ✅ | versioned JSON + migration, 233 KB, 11 ms save / 9 ms load |
| 0.10 Prototype report | ✅ | `DESIGN/M0-report.md` |

Notes: Civitai doesn't return seeds, so the generator now sets explicit seeds (Batch 0 canons have no seed; consistency relies on tags). Rig art: shoulder joints need a cap overlay piece in production. Female rig template moved to Batch 1. Raw art (art/raw) is not in git; back it up via GitHub when ready.
Note for M1: T1 relation keys become strings after JSON; use string NPC ids.
- Art budget: beta cap raised to **20,000 Buzz** on 2026-12-20 (was ~6,500; originally 3,000), staged in batches; do not skimp on art where it improves the game. Spent so far on this project: about 3,384 Buzz logged (+4 cancelled, refund expected; up to ~10 more may be unlogged from the split icon run). M1b.2b: 160 (6a items 64, 6b figures + events 38, 6c rerolls 14, 6d female figure 7, 6e forged icons 30, 6f female portrait 7). M1b.2a: 1,463 (5a fx pilot 126, 5c fx 441, 5b icons 760, 5f icon rerolls 130, 5d/5e stone and tablet 6). Earlier: Batch 0: 49, 0b: 60, 0c_env: 16, 0d_ink: 14, 0e_decals: 4, 0f_trees_vfx: 10, 1a fx style test: 6, 1c trees: 6, 1d fx retry: 2, 1f icons: 10, 1e Anima test: 11, 1g/1h option-C pilots: 27 + 18, 1i weapons stage: 252, 1j body-arts stage: 261 + 27 rerolls (palm metal, palm earth, fist ice), 1k spells: 81 + 9 reroll (blood orb), 1l frame-by-frame pilot: 56 prompt-only + 24 paint-over, 1m painted-frame demo: 168 (42 frames), 2a beasts: 60, 2b grounds: 60, 2c ground/icon rerolls: 30, 2d icon rerolls: 6, 3a world map: 4, 3b events + backdrops: 79, 3c/3d event rerolls: 16, 4p icon pilot: 54, 4a UI kit: 40, 4b icons: 244, 4c–4e rerolls: 53.
- Risk: ~870 events (≈15–20 writing sessions); Ink runtime on Godot 4 GDScript (inkgd) is unproven, decide in the tech prototype.
- Risk: full dynamic market plus 3,000-NPC sim on phones; benchmark early in production.
- Risk: writing volume (prologues, act branches, 8 event pools, 5 duels, ending matrix), to be sized in Phase 9.
- Risk: scope has grown (12 full regions, 8 companions, sect management, everyone-simulated NPCs); to be sized in Phase 9.

## Forbidden list
- Always: no minors in any romantic or sexual content, no incest, no bestiality. All such characters are clearly adults (18+).
- Protagonist is 15–16 at start: no romance, flirting, sexual content or dual cultivation until 18; both participants must be 18+ (enforced by an age check in code).
- User-specified: non-consensual / coercive content only on optional dark paths, behind an off-by-default toggle. Sex scenes stay sensual (fade at peak) until you switch to explicit.

## M0f status (painted loot + painted projectiles)
| Task | Status | Result |
|---|---|---|
| f.1 Loot system: real drops (manuals by grade, spirit stones, beast cores, pills, talismans, spirit herbs) + pickup | ✅ | `combat_world.gd` `_drop/_pick`; drops slide off props |
| f.2 Loot icons (DreamShaper XL, 10 Buzz) cut + cleaned | ✅ | `project/art/items/*.png`, `tools/icon_cut.py` + `tools/icons/loot.json` |
| f.3 Effect model comparison (DreamShaper vs Anima) | ✅ | Anima chosen |
| f.4 Painted sprite render path (`sprite_fx.gdshader`, per-path `combo_<form>_<element>`) | ✅ | `bullets.gd`, `arts.gd` |
| f.5 Form-only path (element "none" = pure qi) | ✅ | menu + tests |
| f.6 Option C pilot (4 sprites in game: fire sword, pure sword, fire spell, water fist) | ✅ | 45 Buzz |
| f.7a Stage 1: weapons (sword/saber/spear × 10 paths, 28 sprites) | ✅ | 252 Buzz, 28/28 usable; auto flip/level in `tools/fx_cut.py`; tip-anchored, per-form sizes |
| f.7b Stage 2: body arts (fist/palm/finger × 10, 29 sprites, cap 290) | ✅ | 288 Buzz incl. 3 rerolls; sprites keep 'up' up when flying left; needles get a minimum thickness |
| f.7c Stage 3: spells (9 sprites, cap 90) | ✅ | 90 Buzz incl. 1 reroll; orb spells padded + solid |
| f.8 Verify all 70 paths in game, builds, `DESIGN/M0f-report.md`, commit | ✅ | `builds/path-against-heaven-m0f-*`; 6 suites pass |

## M0g status (animation pass)
| Task | Status | Result |
|---|---|---|
| g.1 Rig v2 (16 parts: pelvis/chest split, hands, hair/sash/apron, back arm, weapon socket) | ✅ | `tools/rigs/m_v2.json`, slicer: dark masks, subtract+inpaint, copies, attach points |
| g.2–g.4 Keyframed Catmull-Rom library, overlapping action, cross-fades, springs, held weapons | ✅ | `scripts/combat/rig_anim.gd`, `cutout_rig.gd` |
| g.5–g.7 3-hit chains ×7 forms, 8 technique types + items, all states | ✅ | GIF previews in `art/anim_previews/` |
| g.8 Hit-stop, screen shake (+ pause-menu toggle), swing arcs, afterimages + dust | ✅ | real-time only; determinism test passes |
| g.11 Painted-frame demo (42 frames, paint-over) | ✅ | 168 Buzz; `project/art/frames/hero_sword/`, `tools/frame_cut.py`, frame player in `actor.gd` |
| g.9–g.10 Review, tests, builds, `M0g-report.md` | ✅ | builds `builds/path-against-heaven-m0g-*`; awaiting your review |

## M1a status (cultivation life loop)
| Task | Status | Result |
|---|---|---|
| a.1–a.2 Cultivator, calendar, lifespan, cultivation rules, save v3 | ✅ | `scripts/core/cultivator.gd`, `cultivation.gd`, `life.gd`, `save_system.gd` |
| a.3 Character creation (origins, Fate/Choice root, difficulty, death mode, slots) | ✅ | `scenes/create.gd` |
| a.4–a.6 Cave residence, seclusion time-lapse + interruptions, breakthroughs, store/pills | ✅ | `scenes/residence.gd` |
| a.7 Train fights at your realm, rewards, fatigue, injuries | ✅ | life mode in `combat_world.gd` / `combat.gd` |
| a.8 Foundation Pill + tribulation arena (3 lightning waves + shadow self) + outcomes | ✅ | |
| a.9 Old age, decline, death screen, death modes (legacy stub) | ✅ | |
| a.10 Animation polish (dissolve, flip-turn, lean/skid, leg speed, legs under attacks, heavy stagger, painted orbiting swords) | ✅ | |
| a.11 Balance bot | ✅ | `tests/test_life_balance.gd` (all targets pass) |
| a.12 Tests, builds, report | ✅ | 8 suites pass; `builds/path-against-heaven-m1a-*` |

## M1a.1 status (playtest revisions)
| Task | Status | Result |
|---|---|---|
| r.1 Hunt-only training: grounds, mixed packs, kings, realm bands, danger factor; humans kept for events + sandbox | ✅ | `combat_world.gd` (`GROUNDS`, `_build_ground`), `life.gd`, Hunt dialogs in `residence.gd` |
| r.2 NPCs drop their actual inventory | ✅ | `NPC_KIT` / `_make_inventory` |
| r.3 Town market for all, sect store for disciples (by origin) | ✅ | |
| r.4 Loot magnet + collect all on victory | ✅ | |
| r.5 Q/E/R/F unlocked for beta | ✅ | unlock-by-manual later |
| r.6 Combat stats panel | ✅ | |
| r.7 Seclusion slider + typed length with unit | ✅ | |
| r.8 Beast art + rigs (boar quad, serpent chain, hawk bird, ape brute) | ✅ | 60 Buzz; `art/rigs/{boar,hawk,ape,serpent}`, `tests/render_beasts.gd` |
| r.9 Beast behaviours, kings, drops + materials, poison puddles | ✅ | difficulty probe `tests/probe_grounds.gd` |
| r.10 Four new grounds: painted textures + prop sets | ✅ | 96 Buzz incl. rerolls; `art/props/{hills,ravine,marsh,cliffs}`, new "prop" recipe |
| r.11 Balance bot, tests, builds, report | ✅ | 8 suites pass; `builds/path-against-heaven-m1a1-*`; `DESIGN/M1a1-report.md` |

## M1a.2 status (playtest fixes)
| Task | Status | Result |
|---|---|---|
| Breakthrough pity (+15% per failure, reset on success; no injury penalty on the chance) | ✅ | `Cultivation.minor_chance`, `Life.minor_breakthrough`, breakthrough dialog |
| Easier, shorter hunts (beast damage ×0.5, 3 packs, 5/7 map) | ✅ | `CombatWorld.GROUNDS`, `_build_ground`; probe: 4–32% HP |
| Balance targets moved (your call) and tests | ✅ | 8 suites pass; builds `builds/path-against-heaven-m1a2-*` |

## M1b status (world map, travel, places, events)
| Task | Status | Result |
|---|---|---|
| b.1 World data + save v4 | ✅ | `scripts/core/world_map.gd`, `world.gd`, `life.gd` (places, caves, markets, world clock), `save_system.gd` v4 |
| b.2 Painted map + map screen + travel | ✅ | `scenes/world_map.gd`; `art/map/liufang_east.jpg` (4 Buzz) |
| b.3 Place hub, seclude anywhere, open-air interruptions | ✅ | `scenes/residence.gd` |
| b.4 Markets per town, sect store at the sect, peddler, grounds as places, sect training grounds | ✅ | `WorldMap.MARKETS`, `CombatWorld.GROUNDS` |
| b.5 Ink event player (illustration, prose, gated choices, fight hand-off) | ✅ | `scripts/ui/event_panel.gd` |
| b.6 Director + event density | ✅ | `scripts/core/director.gd` |
| b.7 Road ambush arena | ✅ | `CombatWorld.ENCOUNTERS`, `_build_encounter` |
| b.8 World events: Beast Tide, Spirit Spring, rumours | ✅ | `scripts/core/world.gd` |
| b.9 Journal + Chronicle | ✅ | hub Journal |
| b.10 18+ toggle, first-launch prompt, age/consent guard, 2 test scenes | ✅ | `boot.gd`, `game_settings.gd`, `event_panel.gd` |
| b.11 18 events in Ink + build/lint tool | ✅ | `project/ink/events/*.ink`, `tools/inkc/ink_build.js` |
| b.12 Art: map, 18 illustrations, 7 backdrops | ✅ | 99 Buzz; `project/art/events`, `project/art/backdrops` |
| b.13 Balance bot with travel, tests, builds, report | ✅ | 11 suites pass; `builds/path-against-heaven-m1b-*`; `DESIGN/M1b-report.md` |

## M1b.1 status (systems + UI/HUD polish)
| Task | Status | Result |
|---|---|---|
| p.1 Pity +20% | ✅ | `Cultivation.PITY_STEP` |
| p.2 Foundation quality (grades, effects, forecast, mending, shatter/rebuild) | ✅ | `cultivation.gd`, `life.gd` |
| p.3 Heart demon (Dao heart, incense, Pure Heart Pill) | ✅ | `Life.heart_demon_mult`, `tribulation_opts` |
| p.4 Basic equipment (slots, stats into combat, stock, drops, selling) | ✅ | `scripts/core/gear.gd` |
| p.5 Flying treasures and travel speed | ✅ | `Life.travel_mult`, map |
| p.6 Character screen (7 tabs) | ✅ | `scripts/ui/character_panel.gd` |
| p.7 Tavern rumours, milestone Chronicle | ✅ | `Life.tavern_rumours`, `Cultivator.chronicle` |
| Auto-battle button (your point 3) | ✅ | `scenes/combat.gd` |
| M1b.1a tests, build, report | ✅ | `tests/test_m1b1.gd`; `builds/path-against-heaven-m1b1a-*` |
| p.8 UI kit art + theme | ✅ | `tools/ui_kit.py`, `scripts/ui/ui_theme.gd`, `project/art/ui/` |
| p.9 Combat HUD rework | ✅ | `scripts/ui/combat_hud.gd`, enemy bars in `actor.gd` |
| p.10 Hub/map/events/dialogs/menus/creation reskin | ✅ | `residence.gd`, `world_map.gd`, `event_panel.gd`, `boot.gd`, `create.gd`, `pause_menu.gd` |
| p.11 Icon art (22 skills/forms, 26 items/gear) | ✅ | `project/art/icons/`, `project/art/items/`, `tools/skill_icons.py`, `tools/icons/m1b1.json` |
| p.12 Tests, builds, report | ✅ | 12 suites pass; `builds/path-against-heaven-m1b1-*`; `DESIGN/M1b1-report.md` |

## M1b.2 status (identity + world content) · 2a playtested, 2b built (awaiting playtest)
| Task | Status | Result |
|---|---|---|
| a.1–a.2 Save v5 (new game required), talent data model, five-element roots with per-element purity, 12 mutations | ✅ | `scripts/core/talents.gd`, `cultivator.gd`, `save_system.gd` |
| a.3 Nine new combat elements (poison, magma, gravity, illusion, dark, light, space, time, chaos) | ✅ | `arts.gd`, `actor.gd`, `combat_world.gd` |
| a.4–a.5b 14 physiques + 4 cursed (+4 mastered), 10 bones, 8 eyes; 4 stages; 36 awakened skills on V/B/N with auto-battle use; auras; doom clocks and cures | ✅ | `talents.gd` (SKILLS), `CombatWorld._talent_skill`, `Life.awaken / master_curse / _doom_month` |
| a.6–a.7 Nine attributes in every formula; growth; Train (4 actions); attribute pills + cures in stores | ✅ | `scripts/core/attributes.gd`, `Life.hero_stats / train`, `residence.gd` |
| a.8–a.10 Root-testing ceremony + fate tablets + separate rerolls; Talents tab; inspection; slider (bug 6); auto-battle seek (bug 7) | ✅ | `scenes/create.gd`, `character_panel.gd`, `combat_hud.gd`, `ui_theme.gd`, `brain2d.gd` |
| a.11 Art: 63 projectile paths, 76 talent/skill icons (+13 rerolls), test stone, fate tablet, slider seal | ✅ | 1,463 Buzz; `project/art/fx/gen`, `project/art/icons/{talents,skills}`, `project/art/ui` |
| a.12 Balance (by root tier), tests (13 suites), builds, report | ✅ | FE ages 25.1 / 30.4 / 55.4; hunts 6–25% HP; `builds/path-against-heaven-m1b2a-*`; `DESIGN/M1b2a-report.md` |
| f.1 2a playtest fixes: text size +20% + setting, wide screens fill, dark ink, Overview combat summary, centred Continue, no window buttons, event foes by your realm, clean grounds, pity +25%, icon import | ✅ | `ui.gd` (fs, fit_stage, fill), `ui_theme.gd`, `game_settings.gd`, `combat_world.gd` (_relabel_by_player, _ground_props) |
| f.2 Foundation from QC10 (+6/layer, caps Standard / Superior / Perfect); curse deadlines by realm | ✅ | `cultivation.gd` (foundation_cap), `life.gd` (can_major, foundation_forecast), `talents.gd` (yin_deadline, BURN_LOSS) |
| f.3 Root functions (element switch, 5 combos, clashes, resist/weak, place affinity) + a unique function per talent | ✅ | `talents.gd` (FUNCTIONS, cycle_combos), `life.gd`, `actor.gd`, `brain2d.gd`, `world_map.gd` (PLACE_ELEMENTS) |
| b.1–b.2 11-slot gear (~40 items), 7 artifacts with Z/C skills, drag-and-drop paper doll (male/female figure) | ✅ | `gear.gd`, `character_panel.gd` (SlotBox/GearCell/BagArea), `life.gd` (equip, slot_open) |
| b.3–b.5 Spoils panel, demonic arts (Sutra, Graft Canon, Soul Lamp), devour / capture / plunder + graft / blood altar / Soul Lamp escape, karma / impurity / infamy, bounty hunters, bone diggers | ✅ | `demonic.gd`, `residence.gd` (_open_spoils, _open_altar), `ink/events/demonic.ink` |
| b.6b Body forging: 9 stages, 4 baths, Golden Skeleton / Golden Blood / Forged Divine Body, masters Burning Blood and Severed Yin | ✅ | `forging.gd`, `residence.gd` (_open_forging) |
| b.6 Art: 32 item icons, paper-doll figures, 6 event paintings (4 as dialog banners), 3 forged-talent icons, female hero portrait, 5 rerolls | ✅ | 160 Buzz; batches 6a–6f |
| b.7 Tests (14 suites, 305 checks), balance, builds, report | ✅ | FE ages patient 24.8 / 29.8 / 55.7, rush 20.2 / 24.1 / 36.9 (max Superior); `builds/path-against-heaven-m1b2b-*`; `DESIGN/M1b2b-report.md` |
| 2b playtest | ✅ | 6 notes → `DESIGN/15` |
| 2c (combined, `DESIGN/15`): stage 1 your notes (1.1–1.8), stage 2 world content (2.1–2.10) | ✅ built 2026-12-22, awaiting playtest: 1.1–1.6 ✅, **1.8 ✅** (QC lives 23–27 min by start, 21–32 by root tier; Foundation Pill 300; Blood places ×1.12 for Sutra users); **auto holds its ultimate during lunges ✅** (lunge hits 9 → 0); **1.7 creation pages ✅** (5 pages, start cards, point shop, summary; no overlap at 100–140% text, 1920 and 2520 wide). Stage 1 done. Stage 2: **2.1 ✅**, **2.2 secret realms ✅**, **2.3 Mission Hall ✅**, **2.4 Bounty Hall ✅**, **2.5 Xuesha raids ✅**, **2.6 entrance examination ✅**, **2.7 talent event functions ✅**, **2.8 Ink events ✅**, **2.9 art ✅** (108 Buzz); 2.10 balance, tests, builds, report next | build log in `DESIGN/15` |
