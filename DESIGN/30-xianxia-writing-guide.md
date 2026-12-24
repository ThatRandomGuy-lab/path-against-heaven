# 30 · Xianxia, Donghua & Manhua Writing Guide

**Status:** working reference, 2026-12-22 · **Owner:** lead writer and every agent that writes story text.

**Update 2026-12-23, second (you: "the way you write feels weird and awkward … search some xianxia novels and learn from it"):** new **Part 0** below. It wins over every older rule and example in this guide. All events in the game are being rewritten to it.

**Update 2026-12-23 (you):** more weight, rank and awe; clearly different voices; two text lengths; short lines that follow the relationship. New: §3.5, §4.6–4.8, §5.5. It applies to new text and to rewrites. On 2026-12-23 you asked for the rewrite of the whole game.

**Your choices (2026-12-22):** repo doc in `DESIGN/` **(you)** · general craft + PAH specifics **(you)** · project adult rules linked to the QA prompt **(you)** · full reference with worked examples **(you)**. Fill-ins are *proposed*.

**Read with:**

| File | What it gives you |
|---|---|
| `AGENTS.md` | Hard content rules, Ink/GDScript pitfalls, commands, git rules. |
| `DESIGN/16-xianxia-glossary.md` | Fixed names, terms, ranks, realms, UI names and their Chinese. |
| `DESIGN/07-events.md` | Event pools, director, fortune, destiny threads, adult scene categories. |
| `DESIGN/32-main-story.md` | The main story: the gem, the three disciples, chapters, everybody's secret. (`DESIGN/05` is the old plot.) |
| `DESIGN/04-characters.md` | Companions, rivals, villains, mentors, age rules. |
| `C:\Users\Muham\.claude\ADULT_WRITING_QA_PROMPT.md` | Adult prose, two-track voice, 5-point voice profiles, explicit-mode QA. |

**How to use it:** Part I is the craft (any xianxia project). Part II is the Path Against Heaven house rules and the checklist. Where this guide and `AGENTS.md` disagree, `AGENTS.md` wins.

---

## Style B — like a web novel (2026-12-24, your decision; wins over everything below)

You read our events in build 7 and said: "text feel too prose and bookish instead the usual xianxia feel". You chose sample B.

1. **Short paragraphs.** One to three sentences, most of them under twelve words. A shock stands alone in its own line.
2. **Strength first.** Whoever could fight you gets their realm in the first lines, and you react to it. Use `{foe("...")}` so that text and fight agree.
3. **Your own thoughts** in «angle marks» (shown slanted): you count, you sneer, you are afraid, you are greedy. One to three in a scene.
4. **Half of the text is speech.** People boast, threaten, beg and lose face openly. "You are courting death!"
5. **Description: two sentences for a whole scene,** and only what matters.
6. **Numbers.** Layers, spirit stones, years, days. "Twenty? That is two months of cultivation!"
7. **Words of the genre,** a different one each time: a cold snort · killing intent · spiritual pressure · cupped fists · Senior, Junior, Fellow Daoist, this old man · trash, a toad that wants to eat swan meat · eyes but does not see Mount Tai · face.
8. **Crowds** answer with gasps and short shouts.
9. **End on a gain, a threat or a question.**
10. **Not everything shouts.** Love scenes, grief and the main story use rules 1 to 3 and 6, but stay calm. One scene, one loud person.
11. **A third shorter** than before. If a sentence only paints a mood, cut it.

**Technique:** a line with `# mood:` starts a new click. Lines without a tag belong to the line above and appear together with it, so three short lines are one click. After a rewrite run `python3 tools/inkc/skeleton.py <file>`: it shows every effect or choice that got lost.

---

## Part 0 — How it must sound (2026-12-23; where it disagrees with style B, style B wins)

**Why:** you said the writing felt "weird and awkward". So five chapters of official xianxia translations (by Er Gen, on wuxiaworld.com) were read and measured against our own events. Only the technique was studied; no sentence, name or plot may be taken from them.

| | The novels | Our events before | Now |
|---|---|---|---|
| Middle sentence | 11–12 words | 6–10 | **10–13, flowing** |
| One-sentence paragraphs | about 1 in 5 | often, as a punchline | only for a blow |
| Feelings | named: fear, joy, shame, anger | hidden behind small gestures | **named, with one sign in the body** |
| Narrator | serious; explains rank and stakes | ironic; a clever last line | **serious, clear, never winks** |
| Speech | says what it means; titles; open threats and thanks | riddles and dry jokes from everybody | **says what it means** |
| Comparisons | few: thunder, ice, mountains | many: kitchens, vegetables, laundry | **at most one in a scene, and never from a kitchen** |

### 0.1 Fourteen rules

1. **The narrator is sincere.** He never makes fun of the world, the people or the hero. No irony, no aside, no proverb at the end.
2. **Let sentences flow.** Join short ones: "He looks at your robe, sees that it is a servant's, and his smile disappears." Fragments only at a blow or a shock.
3. **Name the feeling.** "Fear appears in his eyes." "Her face turns pale." "His heart pounds." One feeling and one sign for each person in a scene. The reader must never guess what somebody feels, unless that person is hiding something important.
4. **Tell the reader what matters.** Who is this? Which realm? What is the thing worth? What happens if you lose? One plain sentence each, at the moment the reader needs it.
5. **People say what they mean.** They greet, they give their name and sect, they ask, thank, threaten, beg and swear openly. Only a schemer talks around a thing, and then the narrator shows that he is scheming.
6. **Rank is in every exchange.** Titles, bows, cupped fists, who sits and who stands, who speaks first.
7. **Strength is felt.** Before anybody fights, the pressure of the stronger one is there: the air grows heavy, knees bend, talk dies.
8. **The crowd speaks.** At a public moment two or three short voices tell us how big it is. "Is that Senior Brother Zhao?" "He is at the eighth layer!" "That servant is finished."
9. **The hero reacts and resolves.** One honest reaction in the narration (a chill, a beating heart), and the resolve in the choice the player takes. Never decide for the player what they believe.
10. **Comparisons are big and few.** Mountains, thunder, ice, blades, tigers, the sea. A frightening elder is not a cook.
11. **Humour belongs to a person.** A greedy merchant, a boaster, a coward, a drunk: funny because they are in deadly earnest. One such person in a scene. The narrator does not join in.
12. **A treasure has five steps:** it looks worthless → one sign is wrong (warm, heavy, it drinks blood) → you test it → it shows what it is → you hide it, because people kill for less.
13. **Open with time, place and a person; end with a change or a threat.** "On the third night the rain stops." … "From that day on, nobody in the hall calls you a servant again."
14. **Simple words.** A reader whose first language is not English must understand every sentence at once.

### 0.2 Words of the genre
Use them where they fit, never two in one paragraph: cups his fists · flicks his sleeve · a cold snort · narrows his eyes · draws a cold breath · cold sweat · killing intent · his expression changes · the blood leaves his face · in the blink of an eye · in the time it takes an incense stick to burn · within ten breaths · kowtows · "This disciple greets Elder Fang." · "This junior" (to a much stronger stranger) · "this old man" (an elder about himself) · "Many thanks, Senior."

**Set phrases, one in several scenes, and by the right person:**

| Phrase | Who says it, and when |
|---|---|
| "You are courting death!" | the arrogant, openly insulted |
| "You have eyes, but you cannot see Mount Tai." | a follower defending his lord; or an apology: "I had eyes, but…" |
| "There is always a higher mountain, and a heaven beyond heaven." | an elder warning a proud youth |
| "A frog at the bottom of a well." | the well-travelled about the narrow |
| "The strong eat the weak. It has always been so." | the ruthless, as an excuse; the weak, in despair |
| "A cultivator's revenge is not late after ten years." | somebody beaten, leaving |
| "The mantis stalks the cicada, and the oriole is behind it." | the one who watched and waited |
| "Kill the chicken to frighten the monkeys." | a cold leader |
| "Once you ride the tiger, it is hard to climb down." | somebody trapped by his own deed |
| "Fortune is found in danger." | gamblers, treasure hunters |
| "A master for a day is a parent for life." | disciples and masters, in earnest |
| "Heaven never closes every road." | comfort |
| "The green hills do not change, the rivers flow on. We will meet again." | a farewell between people of the road |

### 0.3 Out
- Household comparisons for people and power ("the way a cook looks at vegetables", "like a lamp being carried into another room").
- Objects with moods ("the gate sounds pleased"), except the gem and artifacts with a spirit.
- The clever last line, and "..., which is worse", "..., which makes it worse", "You let him wonder".
- A person who answers a plain question with a riddle, except old masters testing a disciple, once.
- A speaker who jokes about his own grief.
- Lists of odd little details. One detail, and it must mean something.

### 0.4 Before and after

**A recruiter in the street** (`recruit_xuanji`)

> *Before:* The street goes quiet for a palanquin of white jade. It stops, and a steward in Xuanji silk steps down onto a carpet that somebody unrolls for him. He looks at the crowd the way a cook looks at vegetables. "You. You have opened your meridians. Without permission, I assume."

> *After:* A palanquin of white jade comes down the street, carried by four cultivators whose feet do not touch the ground. The crowd falls silent, and people kneel on both sides. "The Xuanji Sect!" somebody whispers. "The strongest sect in the Yunmu Mountains!"
> A steward in blue silk steps down. His cold eyes pass over the kneeling youths one by one, and then they stop on you. "You have already begun to condense Qi," he says, and for the first time there is interest in his voice. "Stand up. What is your name?"

**An old servant who hides his grief** (`old_liu_1`)

> *Before:* "Master," he says. Then he looks again, at your face, your hands and your shoes, and something goes out of him, like a lamp being carried into another room. "Ah. No. Sun was in my eyes. Go on through." The sun is behind him.

> *After:* The old man opens his cloudy eyes, and his whole body trembles. "Master!" he cries, and falls to his knees in the dust. Then he sees your face clearly. The joy in his eyes slowly turns to disappointment. "Forgive this old man. I have drunk too much," he says hoarsely, and he turns away so that you will not see his tears.

**A comic person who is in deadly earnest** (a merchant)

> *Before:* "For that price? My ancestors would climb out of their graves."

> *After:* The fat merchant clutches his chest, and his face twists with pain. "Eight spirit stones? Young Master, you are cutting the flesh from my bones! Ten! For ten I will weep, but I will sell!"

### 0.5 What eight more novels do (second reading, 2026-12-23)
First chapters by eight different authors were read. They sound different, and they all do these things. Our game speaks to "you" in the present tense; that stays.

| | What they do | How it looks in our game |
|---|---|---|
| **1** | **The hero thinks in plain words.** Short thoughts in quotation marks or as a plain sentence: he counts, plans, is afraid, is greedy. | You look at the jade slip again. *Two hundred spirit stones. That is three years of a servant's wages.* (In Ink: `_like this_` is not possible; write "you think" or a plain sentence.) |
| **2** | **The narrator explains why a thing matters**, in one or two calm sentences, right where it appears. "The reason was simple." | A Foundation Pill is worth more than a village. Without one, nine of ten cultivators stay in Qi Condensation until they die. |
| **3** | **Exact numbers.** Age, layer, years, price, days. Everybody who enters gets one. | He is nineteen, and he already stands at the ninth layer of Qi Condensation. |
| **4** | **A robe changes a face.** Somebody is rude, sees the colour of a robe or a token, and turns pale. | The guard's hand is already on your collar when he sees the jade token at your belt. |
| **5** | **Three to five crowd voices in a row**, each with its own opinion; first contempt, later shock. | "A servant wants to take the test?" "Let him, I need a laugh." |
| **6** | **Cause and effect of feelings are said.** Why somebody is moved, angry, ashamed. | She has saved this pill for a whole year. That is why you cannot take it. |
| **7** | **A bet, a date or a promise** carries the reader on. | "In three months, on the examination ground. If you lose, you leave the sect." |
| **8** | **Beautiful places first, then the poor corner of them** where the hero lives. | Cranes circle over halls of jade. Then the path turns, and there are the servants' huts. |
| **9** | **Small gifts with a known worth** show who loves whom. | She presses half of her monthly spirit stones into your hand. |
| **10** | **The last line opens a door**: a kick at the door, a stranger's cold voice, a light in the sky. | — |

**Measured (eight authors):** middle sentence 10 to 14 words, middle paragraph 25 to 40 words, a quarter of the paragraphs have one sentence, a third to a half contain speech, up to one "!" in a hundred words.

**Contractions:** the narrator and people of rank do not use them ("do not", "it is"). Rough people, servants among themselves and drunks may.

### 0.6 Check before you save
1. Read it aloud. Does it sound like one calm storyteller?
2. Does the reader know who is stronger, what is at stake and what everybody feels?
3. Is there a joke from the narrator? Cut it.
4. Is there more than one comparison? Cut one.
5. Would a reader with simple English stop at any word? Change it.

---

## Part I — The craft

### 1. What makes it xianxia

Xianxia is not Western fantasy with Chinese names. Three engines drive it. If a scene touches none of them, it is probably generic fantasy wearing a robe.

| Engine | What it does on the page | In Path Against Heaven |
|---|---|---|
| **Cultivation** | Power is a ladder of named realms. Your rung decides what you can do, who respects you, how long you live and what you fear. A breakthrough must change the story. | Qi Condensation → Foundation Establishment → Core Formation → Nascent Soul; layers, stages, foundation grade, tribulations. |
| **Face** | Status is public. Being underestimated, praised, shamed or exposed makes people act. Face-slapping is a payoff, not filler. | Young masters, sect rank, Senior/Junior Brother/Sister, entrance examinations, auctions, rumours. |
| **Heaven and the Dao** | The order of the world is a character. Tribulations, fate, karma, heart demons and the Dao judge every choice. | The torn sky, Heaven's attention, karma, Dao heart, the gem, the fall of Jiuchong. |

**Donghua / manhua flavour:**

- Show before you explain: light, pressure, a snapped jade token, a crowd going quiet.
- One scene, one strong feeling: pride, humiliation, greed, fear, warmth, spite.
- Short units. Turn the scene every few paragraphs: arrival → insult → offer → reversal → cost.
- Witnesses matter. A feat with no witness is a rumour; with witnesses it becomes a name.
- Named moves, artifacts and places land after the reader has seen them cost something once.

**Ask before every scene:**

1. Who holds power here, and who wants what they have?
2. What does each choice cost?
3. What is different by the last line — a flag, a debt, a wound, a name?

**Not this:**

| Avoid | Write instead |
|---|---|
| Western fantasy furniture: ruins, dungeons, guilds, mana, goblins | secret realm, trial, Mission Hall, Qi, realm guardians (`DESIGN/16`) |
| System words in dialogue: XP, HP, loadout, loot | cultivation base, Vitality, Technique Set, Spoils (`DESIGN/16`) |
| Piles of literal Chinese idioms | one clean English image, used sparingly |
| Modern filler: "okay", "no worries", "basically", "you got this" | "Fine." "Agreed." "As you say." "We'll see." |
| Free power-ups | every gain has a cost, a debt or a hunter |
| A villain who waits in a room | a villain who acts on the world clock |

### 2. Storylines

#### 2.1 The engine: the coolness loop

Most xianxia scenes run on the same loop. Use it in arcs; vary the surface.

| Beat | Job | Worked example (`qingxu_credit`, Qingxu servant start) |
|---|---|---|
| **Setup** | Show the rule that will be broken | The herb harvest you hauled is credited in the Outer Affairs ledger to Senior Brother Zhao. |
| **Pressure** | Make the wrong visible and costly | Zhao says it to your face, pleasantly, in front of the servants' hall: "I supervised. Supervision is contribution." |
| **Underestimation** | Someone with power judges you wrongly | A servant has no contribution and no standing. |
| **Turn** | The player picks a stance | Fight him; bring the steward your harvest tallies (Comprehension 20); read him with the Truth-Seeing Eye; or let it go. |
| **Payoff** | Status moves | Contribution points, the ledger rewritten, Zhao exposed — or Dao heart from patience. |
| **Higher threat** | The next rung appears | Zhao remembers. The steward notices you. Someone above the steward notices the ledger. |

Rules:

- **Earn the payoff.** The reversal tastes good only if the pressure was real. Let the arrogant character win first sometimes.
- **Underdog, not author's pet.** Wins come from a shown method: a talent, a tally kept, a stat, a price paid.
- **Pause after the win.** Show the change in other people's eyes. One witness line beats a paragraph of victory narration.
- **Vary the loop.** A face-slap can be quiet (a line crossed out of a ledger) or public (a training ground full of silent servants). Sometimes the higher threat wins.

#### 2.2 The escalation ladder

| Scale | Stakes | Xianxia material | PAH anchor |
|---|---|---|---|
| **Personal** | Survive the day, keep dignity, keep a roof | Chore ledger, a bully, a debt, a first pill | Servant rank, cave abode, dreams from the gem |
| **Sect / local** | Belonging, rank, examinations | Entrance exam, Mission Hall, training ground, Beast Garden | Qingxu / Xuanji / Xuesha exams; sect life events |
| **Region** | Wealth, safety, reputation | Markets, auctions, secret realms, tolls, beast tides | Wanbao City, Ancient Shrine Secret Realm, Blood Altar Secret Realm, Willow Ferry |
| **World** | Kingdoms, sects, clan wars | Raids, wars, beast tides, disasters | Xuesha raids, Tiexue clan war, Haisha League (`DESIGN/07` §5) |
| **Heaven** | The rules of life and death | Tribulation, the torn sky, a fallen great sect | Chapter 4, the Tianhen, Nascent Soul |

Escalate by **widening the circle of who is affected**: a personal insult becomes a sect rumour, a bounty, a clan feud, a regional war. A Foundation Establishment cultivator's problems should not be a chore ledger.

#### 2.3 Arc shapes

- **Serialised arc:** hook → complication → midpoint turn → price → payoff/new hook (3–6 beats). Every arc ends on a changed status: a rank, a debt, a revealed secret, a new enemy, a dead mentor.
- **Mystery layers:** answer one question and plant a bigger one. PAH: three disciples killed their master → they had a reason → there was a fourth.
- **Plant-payoff:** plant one concrete detail a scene or an act before it matters. A name scratched out of a stone tablet → the man in the grey robe. A name in a ledger → a grudge years later. A stranger's kindness → a door that opens.
- **One step forward, one wound:** a victory opens a new problem; a shortcut leaves a mark.
- **Downbeats are part of the rhythm:** a meal, a peddler, a drunk gatekeeper's story, a small kindness. *Grim with warmth* (`DESIGN/02`), never grim without contrast.

#### 2.4 Rivals, villains and allies

- **Rivals mirror the hero's path.** Give them wins, a life off-screen and a reason to care. PAH: Jin Tianyu/Tianyao (Heaven's favourite), Zhou Hao (grudge from below), Xiao Chengfeng (the talent you replaced), Xue Lang (demonic suspicion).
- **Villains move on the world clock.** Elder Fang Ji sells servants; Qin Wuya's mark grows; Ku Rong's harvest date approaches. They act through agents and traces. They do not wait in a room to monologue.
- **Factions are people, not alignments.** A sect is a workplace, a school, a court and a family with factions inside it. Nobody is evil every hour of the day.
- **Companions have full agency** (`DESIGN/04`): they disagree, leave, change and can die. Never write them as rewards.

#### 2.5 The cheat with a price

- The hero's treasure is the **Heaven-Mending Gem** (`DESIGN/32`). It is silent: it never speaks, jokes or explains. It grows warm or cold, shows dreams, and gives memories back piece by piece.
- It mends what is broken, so it gives the most to the worst roots. It draws Qi from everything around it, and that is noticed.
- Every shortcut leaves a trace: attention, karma, a hunter, a debt, a heart demon.
- **Test:** if the gem were removed, would the scene still be interesting? If not, rewrite the scene.

#### 2.6 Pacing a life

- Cycle: tension → release → reflection → new tension. Never stack two giant reveals without a beat between them.
- A Great fortune brings a hunter or a bill (`DESIGN/07` §3). A public win brings a rumour and a different greeting next time.
- Quiet events are content: a tavern drink, a peddler's visit, a ferryman's story. They make the loud beats land.
- Respect the director: event density, cooldowns, `once_per_world` (`DESIGN/07` §2).

### 3. Events

#### 3.1 The six-part event

1. **Hook** — place + motion + problem in the first line.
2. **Pressure** — one voice or fact that forces a stance.
3. **Choice** — 2–5 stances, each with a cost.
4. **Consequence** — visible, immediate, tied to the choice.
5. **Echo** — log, rumour, flag, item, injury, relationship, later event.
6. **Exit** — end on a changed fact. Never an empty "END".

**First lines do the heavy lifting:**

| Weak | Stronger | Why it works |
|---|---|---|
| You are walking down the road when a man asks for help. | Three figures in white and blue stand across the road where it narrows between the pines. Their swords are already drawn. (`bounty_hunters`) | Specific, threatening, in motion. No throat-clearing. |
| A cultivator tries to sell you a pill. | The pill seller's sleeve is stained with alchemy soot, and his price is too low for an honest pill. "For a fellow Daoist," he says. "Three spirit stones." | Detail creates suspicion; dialogue applies pressure. |
| You enter a secret realm and find a treasure. | The gate seals behind you with a sound like a gravestone settling. Ahead, someone else's footprints are already in the dust. | Sound, danger, a rival implied. |
| An old man asks you for help on the road. | An old man sits on the milestone with his hat over his face and one boot missing. His Qi is thin — then it turns over, slow and deep, like something large breathing under ice. | Contrast, mystery, a concrete picture. |

#### 3.2 Choice design

| Principle | Rule | In Ink |
|---|---|---|
| **Stance, not a menu** | Every label is something the hero would say or do, in-world. | `[Sit at the front where the spray is worst]` |
| **Show the gate** | Locked options stay visible, so the player learns what a stronger cultivator could do. | `+ {attr("charm") < 20} [§lock:Charm 20§Trade him a story for the crossing] -> END` |
| **Every gate has two halves** | For each gated option, add the mirrored locked choice. | `{attr("body") >= 30} [Force the door (Body 30)]` + `{attr("body") < 30} [§lock:Body 30§Force the door] -> END` |
| **Fate hint** | A poetic omen of the outcome, shown only to the Heavenly Eye talent (`heaven_eye`). Never a stat line or a guarantee. | `[§fate:sore ribs and a grateful keeper§Wrestle it down]` |
| **Walk away** | Always offer patience or refusal; sometimes it is the wisest path. Reward it in Dao heart or insight, not nothing. | `[Let it go]` → `~ dao(0.03)` |
| **Two axes** | Karma and Dao heart judge different things. A kind choice can be weak; a ruthless one can be effective. | `~ dao(...)`, `~ infamy(...)` |
| **Real trade-offs** | Pay stones, spend days, take injury, lose the chance, make an enemy. | `~ money(-10)`, `~ wait(1)`, `~ injure(6)` |
| **Dark stays dark** | Coercive content never hides in a normal choice. Dark path + dark toggle + age guard only. | `{dark and ...}`, `# kind: dark` |

**Choice budget for a typical event:**

- 1 bold / direct option
- 1–2 stat-gated options (with their mirrored locks)
- 0–1 talent-gated option, only when the talent truly matters
- 1 walk-away or patience option
- a fight only when the fight itself says something about the stakes

A full worked event is in §8.3.

#### 3.3 Ten recurring xianxia event shapes

| Shape | Structure | Must have | Trap to avoid |
|---|---|---|---|
| **Arrogant young master / face-slap** | Public sneer → test of worth → reversal → witnesses react | Real stakes; witnesses | Idiot villain; hero wins by fiat |
| **Market bargain / hidden treasure** | Cheap item → someone wants it badly → gamble on its value | Real risk; limited stones | Hero knows everything for free |
| **Secret realm opening** | Sealed place opens → trials and guardians → rival contender | A timer; a price at the gate | Loot room with no danger |
| **Beast tide / village in danger** | Mortals need help → defend, flee or exploit → visible aftermath | Named people; a cost for leaving | Faceless victims |
| **Mission Hall / Bounty Hall** | Pay and rank → the notice is not the whole truth → proof and reputation | Pay that matters; deadline; a twist | "Go kill X" with no story |
| **Hidden master / hermit test** | Ordinary request → test of character or insight → gift or lesson | The test hidden in plain sight | Old man exposition dump |
| **Rival duel** | Public challenge → stakes of face, item or promise → relationship changes | A rival who can win | Rival exists only to lose |
| **Seclusion / heart demon** | Inner pressure → vision, temptation or fear → clarity or deviation | Stakes tied to this hero's path | Generic dark aura |
| **Karmic return** | An old deed returns as a person → they need, hate or blame you → pay or collect | A real past flag or destiny thread | Moral spelled out by the narrator |
| **Rogue's opportunity** | Easy gain with a moral fork → gain vs karma/infamy → consequence | Real upside; real temptation | "Kick the puppy" with no upside |

#### 3.4 Weak → strong event rewrite

**Weak:**

> You meet a beggar in the market. He asks for spirit stones. You can give him some or walk away.

**Stronger:**

> The beggar sits against the Wanbao Pavilion wall with a chipped jade slip in his lap, and two disciples in pavilion robes pretending not to watch him.
> "Three spirit stones, young Immortal," he says, not looking up. "Not for rice. For the slip. I'd rather sell it cheap than let them take it."
> + [Buy the jade slip (3 spirit stones)] → he presses it into your hand and is gone before you can ask what is on it.
> + {attr("divine_sense") >= 20} [Read it before you pay (Divine Sense 20)] → one line of old sword intent sits under the dust; this is worth a real price.
> + [§fate:the disciples will remember your face§Tell the disciples the slip is already yours]
> + [Walk on]

**Why it works:** a concrete picture and a wrongness (two disciples pretending not to watch), a hidden value (the slip), a pressure that starts before the player acts, and four stances that each cost or risk something.

#### 3.5 Two lengths

A text the player meets ten times must be quick. A scene they meet once may take its time.

| | Common event (has a cooldown) | Key scene (`# once`, a person's scene, exam, realm, breakthrough) |
|---|---|---|
| Before the first choice | 1–2 paragraphs, about 50 words in all | 2–5 paragraphs, about 150 words |
| One paragraph | 10–25 words | up to 50 words |
| Choice label | 2–6 words, plus the requirement | up to 12 words |
| After a choice | 1 short paragraph | 1–3 paragraphs |
| Details | one good one | several, each doing a job |

These are targets, not limits for the lint. On 2026-12-23 the middle paragraph in our events was 27 words and the middle choice 7, for every kind of event alike.

- Cut in this order: the second comparison, the clever closing line, stage business (peeling, splicing, leaning), then the weather.
- A short choice is still a stance: "Kneel", "Draw your sword", "Name the thief". Never "Accept", "Confirm" or "Continue".
- A common event may have 2–3 different openings, so that it does not repeat word for word.

### 4. Dialogue

#### 4.1 Address and intent

Xianxia dialogue differs from modern speech mostly in **address** and **economy**, not in big words.

1. **Use the glossary's address forms:** Fellow Daoist, little friend, Senior/Junior Brother/Sister, Young Master, Elder, Sect Master, Patriarch. Use them to show rank and intimacy, not in every line.
2. **Register follows power and relationship.** An elder says "little friend" when testing you and your name when serious. A young master calls a servant by rank or nothing at all. A friend uses your name.
3. **Keep modern filler out.** No "okay", "guys", "cool", "honestly", "basically", "no worries", "you got this". Translate the intent: "Fine." "Agreed." "As you say." "We'll see."
4. **Contractions and fragments are welcome.** Real people speak in them. The setting only changes the words, not the humanity.
5. **Politeness can carry the threat, for some people.** It belongs to the cunning and the very powerful. The proud, the hot-tempered and the grieving threaten openly (§4.6). Pleasant ones: "I supervised. Supervision is contribution." / "The river does not care how strong you are. Neither do I."
6. **Let the weak speak with dignity.** Mortals are not props. They can be brave, stubborn or right without being clever: most speak plainly, and most are afraid of cultivators.
7. **Don't give everyone the same wit.** Build a voice card and hold it. The wit budget is in §4.6.

#### 4.2 Voice card (5 points, from the QA prompt)

For every main character, fix:

1. **Register** — formal ↔ casual.
2. **Profanity budget** — none / mild / heavy / only-when-broken.
3. **Anatomy vocabulary** — adult scenes only; permission is fixed, attitude follows the story stage.
4. **Power stance** — dominant / equal / submissive / switching; commands, requests or pleas.
5. **What they'd never say** — slang, endearments, begging, a particular formality.

The rule from `ADULT_WRITING_QA_PROMPT.md`: **narration is free and blunt; dialogue is locked to each character's voice card.** The same word can land as contempt early and as confession later — keep the word, change the attitude around it.

#### 4.3 Archetype speech patterns

| Archetype | Sounds like | Example | Never |
|---|---|---|---|
| **Sect elder / master** | Measured; tests; explains little | "Sit. Before you answer, listen to your own breath." | Modern slang; eagerness |
| **Arrogant young master** | Status-obsessed; specific public threats | "My uncle keeps the Mission Hall ledger. Break my teeth and you'll be counting grain until your hair turns white." | Empty "do you know who I am"; cackling |
| **Righteous sword cultivator** | Plain, exact; keeps their word | "I said I would come. I came." | Clever irony; casual betrayal |
| **Rogue / merchant** | Transactional; tests honesty; practical | "Fifty stones, and I'll forget I saw you." | Free gifts without a reason |
| **Demonic cultivator** | Patient, predatory; treats people as assets | "The sect is not particular about whose blood. Only that it is generous." | Evil for evil's sake; cackling |
| **Mortal** | Plain; dignified; weighs risk | "The river does not care how strong you are. Neither do I." | Cultivation jargon |
| **Rival / peer** | Needling; proud; respects strength | "You finally learned to hit properly." | Blind hatred with no code |
| **Companion** | Locked voice card; warmth or efficiency under pressure | Write each one by her or his own card. | Every companion sounding alike |
| **Spirit beast** | Simple, sensory, old or instinctive | "The forest is loud. You are loud too." | Mortal politics; modern idiom |

#### 4.4 Dialogue rewrites

| Weak | Better | Why |
|---|---|---|
| "I would like to request assistance regarding a matter of great importance." | "Fellow Daoist, please help me! My son took the herd up the north path yesterday, and only the herd came back." | Open need, real stakes. |
| "Take your hand off my sword. You have until I finish this cup to decide." | "Take your hand off my sword," he says coldly. "I will not say it a second time." | An open threat; no pose. |
| "Seven-year blood-root. Two is robbery." | "Senior has good eyes! This is a blood-root of seven years. Twenty spirit stones, and not one less." | Flattery, fact, price. |
| "Keep it. I only did what the sect would have paid me for." | "Please keep it. I helped you because it was right, not for a reward." | Says what the hero means. |
| "Four hundred spirit stones. If anyone here has five, speak now." | "Four hundred spirit stones!" The hall falls silent. It is more than an outer disciple earns in ten years. | The crowd and one fact show how much it is. |
| "It's okay, it's not your fault." | "You held the gate alone for an hour. Forty people are alive because of you." | Comfort through the deed. |

#### 4.5 Line-level rules

- Narration outside quotes; dialogue inside them. Quotes belong to the speaker's voice card.
- Keep lines short: 1–2 sentences. One speaker per paragraph.
- Use plain tags: "he says", "she asks". Cut adverb tags; let the line carry the tone.
- `—` for interruption and `...` for trailing off; use both sparingly and the same way every time.
- Event prose house style: present tense, second person ("you").
- No `&` in narration or labels. Choice labels are sentence-case actions.
- The outcome should add something; do not repeat the choice label back as narration.

#### 4.6 Different voices

**The test:** cover the names. If two people could swap their lines, rewrite one of them.

Add these five to the voice card of §4.2. They matter in every scene, not only in adult ones:

6. **Sentence length:** clipped, plain, or long and formal.
7. **Address:** what they call people above, beside and below them.
8. **Temper:** what they do when crossed: shout, go cold, bargain, beg, leave.
9. **Humour:** none, dry, warm or cruel. Most people: none.
10. **Want and secret:** what they want in this scene, and what they will not say aloud.

**Wit budget:** at most one witty speaker in a scene, and at most one clever line in a common event. Wit is a trait of a few people, such as Granny Mei. It is not the voice of the world.

| Who | How they talk | Refusing you | Angry |
|---|---|---|---|
| **Sect elder** | Formal, complete sentences; states, never argues | "You have not earned the right to ask." | "Three years of teaching, and this is what you bring before me. Kneel." |
| **Proud senior disciple** | Commands; speaks of rank and family | "A servant does not bargain with me." | "You dare lay a hand on me? Do you want your whole hall punished?" |
| **Hot-tempered cultivator** | Loud, direct, no hidden meaning | "No! Ask me again and I'll throw you out myself!" | "You killed my brother! Draw your sword!" |
| **Cunning cultivator** | Pleasant, indirect; every favour has a price | "I would love to help. What a pity my memory is so poor." | "I see. Then I was wrong about you. I am seldom wrong twice." |
| **Honest swordsman** | Few words, no irony | "No. I gave my word." | "Enough. Outside." |
| **Villager** | Plain, careful, a little afraid | "Forgive me, Immortal. If I give you the grain, we don't eat." | "Kill me, then! You've taken everything else!" |
| **Merchant** | Numbers, flattery, bargaining | "For that price? My ancestors would climb out of their graves." | "Guards! This one doesn't pay!" |

**Say it out loud sometimes.** Grudges, oaths, grief and gratitude are spoken openly in this genre. "You saved my life. Until I repay it, my sword is yours" is not too much. Hidden feeling is for people who have a reason to hide it.

**Phrases to ration.** "As if" and "laughs" each stand about 32 times in our events. Also watch: "for a long moment", "without looking up", "says pleasantly", "you'll do", and "..., which is worse".

#### 4.7 Lines that follow the relationship

For the living world (L4) people need short lines, 8–20 words, chosen by **what happened**, **who they are to you** and **their nature**. Write one line for each nature, never one line for all. The placeholders are filled in by the game.

| What happened | Hot | Calm | Proud | Cunning |
|---|---|---|---|---|
| **You killed their sworn brother** | "{name} was my brother! Today you answer for it!" | "{name} is dead by your hand. I have come to settle it." | "You killed one of mine. I will not have it said that I let you live." | "I drank to {name} last night. Tonight I thought we might drink together." |
| **You saved their life** | "I owe you my life! Tell me who to fight!" | "I have not forgotten that day. Call, and I will come." | "Do not think I need saving twice. But I pay my debts." | "A life is an expensive thing to owe. Let us settle it early." |
| **You owe them spirit stones** | "Where are my spirit stones? I've waited long enough!" | "The month has passed. I would like to be repaid." | "Must I ask you like a beggar? Pay what you owe." | "No hurry. I only mentioned the debt to two or three people." |
| **You passed them in realm** | "Again? Wait for me! I'll catch up, I swear it!" | "Your Qi is deeper than mine now. Well done." | "Foundation Establishment. ... Heaven must be blind." | "Senior now, is it? I always said you were a friend of mine." |
| **You broke your word to them** | "Liar! You looked me in the eye and swore it!" | "You gave me your word. I will not ask for it again." | "I trusted you once. That was my shame, not yours." | "Oh, I'm not angry. I am only going to remember it." |

- Always name the person or the deed, so that the player knows which old act has come back.
- A calm person's line may be the most frightening, but only because the hot one next to it shouts.
- Deeds keep their weight: no jokes about a death from the person who mourns it.

#### 4.8 Which rules of the QA prompt hold outside adult scenes

`ADULT_WRITING_QA_PROMPT.md` was written for adult scenes in modern settings. In ordinary PAH scenes:

| Rule in the prompt | Here |
|---|---|
| Speech sounds like a real person talking; every voice its own | **Holds.** |
| No clipped movie-trailer lines | **Holds**, and matters most: one clipped line in a scene, not five |
| No recycled lines; no adverbs propping up weak lines; nobody knows what they cannot know | **Holds.** |
| Filler words, slang, contractions everywhere | **Only for those it suits.** Villagers and friends, yes. Elders and formal speech, no. Never modern filler |
| Very plain narration, no metaphors | **Softened.** Plain words, but one clear image per paragraph is welcome, and big moments may have grandeur |
| Titles replaced by names or labels | **Does not hold.** Titles are face: "Elder Fang", "Senior Brother Zhao" |

#### 4.9 Rewrites of our own events

See §0.4. The events in the game are the examples now.

### 5. Donghua & manhua rhythm

#### 5.1 Cold open (donghua)

- The first two lines are the first 30 seconds: sound, image, problem.
- Give Qi a body: air tightening, a splicing rope going still, frost on a cup, a lantern guttering.
- Set-piece: slow down with short lines, show the effect on the place and the watchers, name the move once. No numbers.
- Spectator beat: one witness reaction after a feat. One line is enough.
- Episode hook: end on a reversal, a price, an arrival or a question. Never on "you sleep".
- After the storm: let people eat, bind wounds, trade stories. Warmth makes the next threat matter.

#### 5.2 Panel rhythm (manhua)

- One paragraph = one panel. 1–4 sentences, one beat each.
- Every choice is a panel turn: set the image, then ask.
- Reaction shots: one sentence, not a survey of every face.
- Concrete sound: "The table cracks." "A bell clangs from the terraces below, three short strokes." No onomatopoeia walls.
- Write for the illustration: give the event CG a picture to draw (a figure on a ridge, red lanterns on black water, a gold-robed youth holding a root up to a lantern).

#### 5.3 Fights on the page

Six beats: **intent → first clash → reversal → cost → last exchange → aftermath.**

- Before: say what winning buys and what losing costs.
- During: 1–3 exchanges in an event. Concrete images; show the enemy's feeling through action. ("The ape throws you into the lotus pond and goes over the far wall.")
- After: a permanent change — injury, loot, flag, reputation, a promise.
- Never narrate Vitality, damage numbers or percentages. Show bodies and objects.
- `# fight:` runs the real battle. `{won: ... - else: ...}` must tell two different stories, not the same story with a win/lose switch.

#### 5.4 Coolness beats (爽点)

| Beat | Feeling | How to earn it | Caution |
|---|---|---|---|
| Hidden strength / underdog reveal | Satisfaction | A real put-down, then a clear method | Not effortless every time |
| Face-slap | Vindication | Public witnesses; the powerful lose something real | Don't reuse one target or one crowd |
| Breakthrough under pressure | Thrill | Failure is costly; the breakthrough changes the rules for you | Needs risk and the world's rules |
| Public recognition | Pride | An examiner, elder or rival names it | Rare; not every innkeeper gasps |
| Revenge paid back | Catharsis | The earlier wrong was planted and remembered; payback changes things | Don't repeat the original wrong verbatim |
| Rescue / loyalty | Warmth | We care about the people before the fight | Companions are not trophies |
| Clever one-up | Delight | The clue was on the page earlier | No mind-reading |
| Temptation taken or refused | Character | Both choices are real and cost something | No moralising narrator |

#### 5.5 Awe

Cultivators defy Heaven. The big moments must feel bigger than the people in them: a breakthrough, a tribulation, a released pressure, an old master, the opening of a realm, the torn sky.

1. **Stillness first.** The birds stop. The lamps lean away. People kneel before they know why.
2. **Scale.** Compare it with mountains, seasons and lifetimes, not with household things.
3. **One grand image,** then a plain sentence. Never three images in a row.
4. **The body answers:** knees, breath, blood in the mouth.
5. **A witness of rank** reacts. When an elder stands up, everybody understands.
6. **No joke until it is over.** Warmth and humour come back in the aftermath.

> The clouds above the peak turn, slowly, around a single point. The point is you.
> On the terraces below, three hundred disciples go to their knees. Not one of them was ordered to.
> The first lightning falls.

Keep this for real peaks. If every pill brings thunder, thunder means nothing.

### 6. Tropes: use and abuse

| Trope | What it's for | Use it well | Avoid |
|---|---|---|---|
| Arrogant young master | Quick social pressure | Specific leverage; let him win sometimes; a bigger fish follows | Mustache-twirling; the same insult every time |
| "You dare?" / "Courting death!" | Genre spice | Once in a while, at a real provocation | The default line for every enemy |
| Face | Status stakes | Public stakes; quiet and loud reversals | Turning every conflict into face |
| Auction | Wealth, knowledge, rivalry | Items that matter; limited stones; a rival who bids | An auction where everything is affordable |
| Secret realm | Adventure and treasure | Timer, guardians, rival parties, a price | Loot piñata |
| Lucky encounter | Turn of fortune | Attach a hunter, debt or obligation | Free power-up |
| Old master / hermit | Teaching, mystery, warmth or loss | Human first; test before gift | Exposition dispenser |
| Jade beauty | Charm and romance | Her own want and voice card | Ornament; damsel only |
| Harem | PAH: consent-based (`DESIGN/04`, `07`) | Each person a full character; every participant agrees | Trophies; jealousy-only comedy |
| Tournament / exam | Public ladder, cast showcase | Each opponent a style and a reason | Endless brackets; no stakes |
| Betrayal | Raise the stakes | Plant motive and clues | Shock for its own sake |
| Golden finger | Mystery engine | Rules and costs; never a vending machine | A new convenient power every act |
| Beast tide / calamity | World stakes | Named places and people; aftermath persists | Faceless monster waves |
| Tribulation | Character test | Personal: Dao heart, shadow self, fear | Pure damage check |
| Demonic path | Temptation and cost | It works and it corrupts; consequences simulate | "Evil is ugly"; no temptation |
| Idioms / proverbs | Flavour | One clean English image, rarely | Piling on chengyu translations |

**Word swaps for PAH (`DESIGN/16`):**

| Don't write | Write |
|---|---|
| ruins, dungeon | secret realm |
| lair, house, base | cave abode |
| treasure, legacy (what a master leaves) | inheritance |
| restricted area | forbidden ground |
| boss, dungeon monster | realm guardian |
| zone | hunting ground |
| bag, inventory | Storage Ring |
| quick items | Pouch |
| loadout | Technique Set |
| loot | Spoils |
| HP | Vitality |
| XP, base | cultivation base |
| skill | Awakened ability |
| array | Formation |
| chess | Go |
| sect store | Treasure Pavilion |
| dark market | Black Market |
| Kirin | Qilin |
| Golden Disciple | core disciple |
| exchange pointers | spar |

Also flagged in the proofread: gentleman, pockets, customer, tea-house, slave cart, herb store, "boy"/"girl" for adults, "young outer disciple" → plain age-free wording.

---

## Part II — Path Against Heaven house rules

### 7. Terms, naming and canon

- **Glossary is law.** Use `DESIGN/16` for every place, rank, realm, item, system and UI name. Add new names to `DESIGN/16` first.
- **Realm format:** "Qi Condensation, 6th Layer"; "Foundation Establishment, Early Stage" (Early / Middle / Late / Peak Stage). `QC` / `FE` / `CF` / `NS` only in tight HUD chips and tables, never in sentences. "Foundation" alone only for the foundation grade.
- **Money is always "spirit stones"** in dialogue, labels and results: "Pay fifty spirit stones". "Stones" only for real rocks.
- **Gender address:** use Ink's `male` variable: `{male: Senior brother|Senior sister}`.
- **Wolf king rule:** a pack's leader is a "wolf king" (lower case: "the wolf king of this pack"); a named beast king is title-cased ("the Silvermane Wolf King"). The combat enemy stays "Alpha Wolf".
- **Adults are never "boy" or "girl"** ("a youth of about twenty"). Captives and dark-path characters get no age words at all.
- **Event ids (knot names) are never renamed for wording** — saves and the director refer to them. Change the title, not the id.
- **Lore anchors:** the four chapters follow the realms (`DESIGN/32`): 1 "The Statue" (Qi Condensation), 2 "The Fourth Name" (Foundation Establishment), 3 "What the Mirror Saw" (Core Formation), 4 "The Man Who Holds Up the Sky" (Nascent Soul). Every life carries the Heaven-Mending Gem.
- **Tone:** grim with warmth (`DESIGN/02`). Cold cultivators, loss, lifespan pressure, and real kindnesses inside it.
- **No content rule is a style suggestion.** See §9.

### 8. Ink event conventions

#### 8.1 Header tags

| Tag | Purpose | Example |
|---|---|---|
| `# id:` | Same as the knot name; never renamed | `# id: ferry_toll` |
| `# title:` | Journal title | `# title: The Ferryman's Toll` |
| `# trigger:` | When it can fire: `enter`, `travel`, `mission`, `realm`, `seclusion`, `tavern`, `rest`, `service` | `# trigger: travel` |
| `# location:` / `# region:` | Where it can fire | `# location: willow_ferry` |
| `# weight:` | Selection weight | `# weight: 10` |
| `# cond:` | Condition expression | `# cond: infamy >= 30` |
| `# cooldown: N` | Days before it can repeat | `# cooldown: 720` |
| `# once` | Once per save/world | `# once` |
| `# cg:` | Event illustration id | `# cg: ev_ferry_toll` |
| `# kind:` | Director/journal colour: `place`, `ambush`, `world`, `mission`, `fortune`, `story`, `fight`, `rumour`, `bounty`, `adult`, `dark`, `realm`, and for Qinghe City `law`, `job`, `wish` | `# kind: fortune` |
| `# adult` | 18+ event; the body must call `adult_ok(...)` (lint-checked) | `# adult` |
| `# dark` | Dark-path marker; pair with a dark condition or `{dark}` choice | `# dark` |

#### 8.2 Rules that keep the scripts valid

- **Choice gates and their mirrored locks:**
  - `+ {stones >= 3} [Pay the three spirit stones]`
  - `+ {stones < 3} [§lock:You need 3 spirit stones§Pay the three spirit stones] -> END`
  - `+ {attr("body") >= 30} [Force the door (Body 30)]`
  - `+ {attr("body") < 30} [§lock:Body 30§Force the door] -> END`
  - `+ {talent("truth_eye")} [Look at him properly (Truth-Seeing Eye)]`
  - `+ {attr("charm") >= 22 or talent("dragon_bone")} [Calm it ({talent("dragon_bone"): True Dragon Bone|Charm 22})]`
  - its mirror: `+ {attr("charm") < 22 and not talent("dragon_bone")} [§lock:Charm 22§Calm it] -> END`
- **Hints:** `[§fate:<omen>§<label>]` is an outcome hint shown only to the Heavenly Eye (`heaven_eye`). Locked choices use `§lock:<requirement>§<label>`.
- **Side effects:** `~ money(n)`, `~ give("item", n)`, `~ insight(frac)`, `~ injure(days)`, `~ wait(days)`, `~ dao(delta)`, `~ cp(n)`, `~ infamy(n)`, `~ setflag("name")`, `~ rumour("...")`, `~ log("...")`.
- **Readouts:** `{flag("name"): ... | ...}`, `{won: ... - else: ...}`, `{chance(p): ... - else: ...}`.
- **Fights:** write `# fight: <encounter>` on a line of text, never bare on the knot's first line (it becomes a knot tag and the fight never starts). Then `{won: ... - else: ...}` or `-> <after_knot>`.
- **Mirror every gate.** Add the locked echo for the inverse of each stat/resource gate. For compound gates, mirror the whole condition.
- **Build/lint:** `node tools/inkc/ink_build.js`. Full tests: `bash tools/run_tests.sh` (Git Bash on Windows). See `AGENTS.md` for pitfalls.

#### 8.3 Worked Ink example (original, not compiled)

> Example only: the ids, CG name and encounter name are placeholders. It shows the full house pattern — tags, hook, pressure from two sides, four stances, mirrored lock, fight with two outcomes, and echo.

```ink
// Example: a face-slap event with a real price. Replace example_* with real ids.
=== example_blood_root ===
# id: example_blood_root
# title: The Last Blood-Root
# trigger: enter
# location: wanbao_city
# weight: 8
# cooldown: 360
# cg: ev_example_blood_root
# kind: place
The herb stall at the mouth of Wanbao Grand Market has one blood-root left, shrivelled and pushed to the back of the tray. A young master in gold-stitched robes is already holding it up to the lantern.
"Two spirit stones," he tells the old woman, "and be grateful I don't take the stall." Then he notices the mud on your boots and smiles. "Ah. A fellow Daoist. Tell her what this weed is worth. And tell her true, or I'll have your tongue for lying."
+ {attr("comprehension") >= 22} [§fate:a fair price, and a name the market remembers§Name the root's true grade and its price (Comprehension 22)]
    "Seven-year blood-root, fire-natured," you say. "Twenty spirit stones to anyone who knows what they are holding. Two is robbery."
    The row has gone quiet. The young master's smile thins, and he sets the root down very carefully, as if it might bite him.
    The old woman sells it to you for twelve. She tucks the coins away and looks at you once, hard. "If you ever need a door open in this market, ask for Auntie Su."
    ~ money(-12)
    ~ give("spirit_herb", 1)
    ~ setflag("auntie_su_friend")
    ~ log("Named the true grade of a blood-root in Wanbao Grand Market and paid Auntie Su a fair price.")
    -> END
+ {attr("comprehension") < 22} [§lock:Comprehension 22§Name the root's true grade and its price]
+ [Call it robbery and let your Qi do the talking]
    You step in close enough that he can feel the difference between a market bully and a cultivator. "Put it down," you say. "Then pay her, or draw."
    The young master's face goes through three expressions. The fourth one is anger. # fight: example_market_fight
    {won:
        He ends on the cobbles with a split lip and no appetite for the root. Auntie Su sells it to you for twelve, and the story of the young master who lost his smile is worth more than the herb.
        ~ money(-12)
        ~ give("spirit_herb", 1)
        ~ setflag("auntie_su_friend")
        ~ log("Beat a market young master over the price of a blood-root in Wanbao.")
    - else:
        He puts you down with a ring of spirit force and steps on your hand. "Weed," he says, and drops two spirit stones on the stall out of spite.
        ~ injure(6)
    }
    -> END
+ [§fate:he will remember you, and so will his master§Wait outside until he leaves, then follow him]
    You let him buy the blood-root for two spirit stones, then follow the gold thread of his robe through the evening crowd to a teahouse where an older cultivator is waiting. The older man turns the root over once and goes very still.
    "Where," he asks the young master, "did you find a seven-year root in a mortal stall?"
    You leave before they see you. But you know the young master's face now — and he has not seen yours.
    ~ setflag("followed_young_master")
    ~ rumour("A gold-robed young master bought a blood-root for two spirit stones in Wanbao. Someone behind him was asking where it came from.")
    -> END
+ [Walk on. The market has a hundred stalls and you have your own road]
    You leave them to it. Behind you the young master's laugh carries once across the row, and then the crowd closes over the stall like water.
    ~ dao(0.01)
    -> END
```

**Why this works:**

- **Hook:** place + a small wrong (one shrivelled root, pushed to the back) in the first line.
- **Pressure from two sides:** the old woman's need and the young master's public challenge. The player is pulled in before choosing.
- **Four stances:** a stat-gated face-slap, a direct fight, a patient follow, a clean walk-away. Each changes state or rewards a different path.
- **Real cost:** losing the fight injures you and hands the root to the bully; the win is not free either (12 spirit stones, an enemy made).
- **Gates shown:** the Comprehension 22 option and its exact mirrored lock.
- **Omen:** the `§fate:` hint describes the shape of the outcome, not a promise.
- **Echo:** item, flag, log, rumour and Dao heart. The world remembers.
- **Terms:** Wanbao Grand Market, spirit stones, Qi, fellow Daoist, young master — all from `DESIGN/16`.

### 9. Adult scenes in PAH

#### 9.1 Hard rules (from `AGENTS.md`, `DESIGN/02`, `DESIGN/07` §8)

- **Every participant in romantic or sexual content is clearly an adult (18+).** Age checks live in code (`adult_ok(...)`); the 18+ toggle must be on. Off → neutral skip.
- **The protagonist starts at 15–16.** No romance, flirting, sexual content or dual cultivation until 18. No adult treats the protagonist romantically or sexually before 18.
- **Never:** minors, loli/shota, anything depicted or implied under 18, ageplay, incest, bestiality. Spirit beasts may be companions or mounts, never sexual.
- **Current mode: sensual, fade at the peak** until the user switches the project to explicit. The 18+ on/off toggle stays.
- **Non-consensual or coercive content only on optional dark paths**, behind the off-by-default dark toggle: `{dark}` in Ink, `GameSettings.dark` in code. Never required to finish the game.
- **Non-dark adult scenes:** every participant agrees; harem/group scenes require every companion's acceptance (`DESIGN/07` §8). Always give the player a decline.
- Dark-path scenes still obey the adult-age rule and the toggle. Those two rules never bend.

#### 9.2 Writing the scene (current fade mode)

- **Charge comes from voice and small physical specifics**, not from rushing: a sash knot more complicated than any formation, a laugh against a neck, a lantern guttering, a choice said aloud.
- **Keep power honest on non-dark paths.** Both people want to be there. A courtesan, companion or stranger can set terms: "Tea first. Everything else, only if we both wish it." (Yue Lan, `pleasure_house`).
- **Fade on a sensory beat**, not on "they had sex". Then give one concrete morning-after detail and an echo (`dao`, `wait`, `log`, a rumour, a changed greeting).
- **No personality swap at the door.** The morning after still uses each character's voice card.
- **Put adult ages on the page** for new NPCs ("She is perhaps twenty-seven..."). Generated NPCs must pass the age check. Never leave an age to guesswork.
- **Xianxia adult material in scope:** dual cultivation (bonded, consensual; mechanics in `DESIGN/06`), Dao companions and route milestones, Wanbao's pleasure houses, travelling cultivators, demonic seducers and seductresses, corruption and seduction arcs, dark-path scenes behind the toggle.
- **Never on a non-dark path:** coercion or coercion by power, drug-induced compliance, "she has no choice", or a bargain that removes someone's ability to refuse.

#### 9.3 When the project switches to explicit

`C:\Users\Muham\.claude\ADULT_WRITING_QA_PROMPT.md` becomes binding for all adult prose and dialogue:

- **Two-track voice:** narration free, blunt and explicit; dialogue locked to each character's 5-point voice profile.
- **Crude anatomy is the narration default;** no euphemisms and no `"shaft"` in sexual acts (use cock, dick and similar direct words).
- **No fade, cut-away, summary or skip** once a sex scene is in motion.
- **Vocabulary permission is fixed; attitude follows story stage.** Keep the word, change the framing.
- **Keep structural keys, flags, numbers and paths untouched** when editing Ink or JSON; output valid Ink/JSON.
- **Run Mode A** for rewrites and **Mode B** (4-pass audit) for route or chapter QA.

### 10. Event QA checklist (before you submit)

- [ ] Hook: the first two lines give place, motion and a problem.
- [ ] Every choice is a stance with a cost; none is strictly best.
- [ ] At least two choices change state (flag, item, relation, world, next scene).
- [ ] Every stat/resource gate has its mirrored `§lock:` line; the requirement is exact and matches glossary wording.
- [ ] `§fate:` hints are omens on normal choices, never guarantees.
- [ ] Talent gates show something about the hero's eye, body, bone or root — not a generic win button.
- [ ] `# fight:` sits on a text line; `won` and `else` tell two different stories; injury and loot fit the fight.
- [ ] Echo: at least one of `log`, `rumour`, `setflag`, `dao`, `infamy`, item, injury, relationship.
- [ ] Gender address uses `{male: ...|...}` where it comes up.
- [ ] Terms, realm formats, prices and names match `DESIGN/16` ("spirit stones", "cave abode", "secret realm", "Vitality", "cultivation base").
- [ ] No modern filler, no `&` in labels or narration, no "boy"/"girl" for adults, no age words for captives.
- [ ] Voices: with the names covered, every speaker can still be told apart; at most one witty speaker (§4.6).
- [ ] Rank shows in how people address each other, and in who may refuse whom.
- [ ] Length fits the kind of event (§3.5); no closing one-liner after every paragraph.
- [ ] Big moments have awe, and no joke at the peak (§5.5).
- [ ] Tone is grim with warmth: at least one human detail; no moralising narrator.
- [ ] Adult/dark: `# adult` calls `adult_ok(...)`; 18+ toggle respected; dark content behind `{dark}`/toggle; every participant clearly 18+.
- [ ] Ink lints clean (`node tools/inkc/ink_build.js`); full tests pass before calling a task done.
- [ ] `# id`, tags, `# cg` and `# kind` are valid and fit the director's pools; the id never changes.

### Quick card: thirteen rules

1. Cultivation is the ladder; face is the currency; Heaven is the order to defy.
2. Earn the face-slap: real pressure first, a shown method, witnesses after.
3. Start on the problem. Cut the walk there.
4. Every choice is a stance and a price.
5. Show the gate and mirror the lock.
6. Threats fit the speaker: the cunning stay quiet, the proud command, the hot-tempered shout.
7. A feat needs a witness; a victory needs a cost; a shortcut needs a hunter.
8. One paragraph = one panel; one scene = one strong feeling.
9. Write for the illustration and the ear: concrete picture, spoken line.
10. Xianxia words, natural speech, grim with warmth. Adult and dark content only by the rules.
11. Cover the names: you must still know who is speaking.
12. Common events are short; big scenes get room.
13. Heaven, elders and breakthroughs inspire awe. No jokes at the peak.
