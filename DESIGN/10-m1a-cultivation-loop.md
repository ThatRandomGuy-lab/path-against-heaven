# M1a Cultivation Life Loop — Design (2026-12-20)

**Status: draft, awaiting your approval.** Greybox: placeholder UI and text, no Buzz needed.

**Gate:** you can live a whole Qi Condensation life:
1. create a cultivator;
2. seclude, fight and break through;
3. face the Foundation tribulation;
4. or die of old age trying.

It should take about **1–2 hours**.

## 1. Your decisions

| Topic | Decision |
|---|---|
| Order | Cultivation life loop first; world map + events next (M1b) |
| Delivery | Playable sub-builds, each with a report |
| Lifespans | **Classic xianxia:** Mortal 80, Qi Condensation 120, Foundation 250, Core 500, Nascent Soul 1,000 |
| Hub | **Cave residence screen** (becomes your home/cave later) |
| Seclusion | **Time-lapse**, interruptible, skippable |
| Pacing | One QC life ≈ **1–2 hours** of play |
| Creation | Greybox; all 3 origins; root by **Fate roll (3 rerolls)** *or* **free Choice within the origin** |
| Heart demon | **Shadow self** (your own loadout, darkened) until karma/NPC systems exist |
| Animation | Fix all 4 clunky spots inside M1a, plus painted orbiting swords |
| Art | Full painted sets wait for the final protagonist designs (M2) |

**Canon edit:** Yan Shiqing goes from age 210 to about **480** (Core Formation Peak, lifespan nearly over) to match the classic lifespans.

## 2. Character creation (greybox)

1. **Name and gender.**
2. **Origin:** three cards, each with its start, secret hook and starting root range.
   - Talentless mortal: Qingxu servant.
   - Sect genius: Xuanji golden disciple.
   - Demonic cultivator: Xuesha inner disciple.
3. **Spiritual root.** Pick one of two:

   | Option | Elements | Purity | Trade-off |
   |---|---|---|---|
   | **Fate** | rolled within the origin (up to 3 rerolls) | rolled | **+1 hidden fortune** (better odds in rare events and drops) |
   | **Choice** | you pick, within the origin's limits | the origin's median | no fortune bonus |

   Origin limits:
   - Mortal: 4–5 elements, Trash purity, with the seed multiplier.
   - Genius: 1 element, Heaven purity.
   - Demonic: Blood root, High purity.
4. **Difficulty:** Mortal, **Cultivator** (main) or Heaven-Defier, as in Phase 6.
   - On Cultivator you also choose a **death mode**: legacy continuation, restart, or choose at death.
5. **Start:** age 15–16 (random), Qi Condensation 1. The starting kit depends on the origin: spirit stones, 2 Qi Gathering Pills and one basic manual.

Appearance is a tinted placeholder figure until the M2 art round.

## 3. Time, ageing, lifespan

- **Calendar:** Liufang era year, 12 months of 30 days. The HUD shows the date, your age and the years you have left.
- **Action costs:**

  | Action | Cost |
  |---|---|
  | Fight | ~6 hours |
  | Store, talk | under an hour |
  | Rest | days |
  | Recover from injury | weeks to months |
  | Seclusion | your choice, 7 days to 100 years |

- **Lifespan:** set by your realm (table in §1). It rises the moment you break through.
- **Old age:** the last 10% of your lifespan brings **decline**: slower gains and lower combat stats.
  - On Mortal difficulty decline stays soft: you can live on weakened, and lifespan pills (later blocks) help.
  - On Cultivator and Heaven-Defier you die when your lifespan runs out.
- **Death screen:**
  - shows your age, realm and a short life summary;
  - then applies your death mode. Restart works in M1a; legacy continuation is stubbed until the legacy system arrives.

## 4. Cultivation

- **Realm ladder:**
  - Qi Condensation has 15 layers.
  - Foundation, Core and Nascent Soul each have Early, Middle, Late and Peak.
- **Base per QC layer:** `100 × 1.25^(layer−1)`. Layer 2 needs 100; layer 15 needs ~2,300. The QC total is about 11,000.
- **Seclusion gain per day:** `art rate × root factor × qi density × (1 + array bonus) × Dao-heart stability × seed multiplier`

  | Factor | Values |
  |---|---|
  | Root purity | Trash 0.4, Low 0.7, Mid 1.0, High 1.5, Heaven 2.5 |
  | Mixed roots | × 0.6 for 4–5 elements, × 0.8 for 2–3 |
  | Qi density | cave 1.0 (later: sect caves 1.5, spirit veins 3) |
  | Basic manual | art rate 1.0 |
  | Seed multiplier (mortal) | starts at 1.0, grows with insights and breakthroughs up to about 4 |

- **Active gains:**
  - fights give base scaled by enemy tier (demonic Blood roots harvest double from kills);
  - Qi Gathering Pills;
  - burning spirit stones;
  - occasional insight events during seclusion.
- **Expected Foundation ages** (the balance bot checks these):

  | Origin | Foundation age |
  |---|---|
  | Genius | ~24–28 |
  | Demonic | ~30–40 |
  | Mortal | ~60–90, a real race against the QC lifespan of 120, won by playing actively |

## 5. Seclusion (time-lapse)

- **Starting one:** pick a duration (7 days, 1 month, 1 year, 10 years, up to 100 years, or a custom amount).
- **The time-lapse runs about 4–20 s**, scaled to the length. During it:
  - days and years tick by;
  - the cultivation bar fills and your age rises;
  - Skip jumps to the result.
- **Breakthrough prompt:** when a layer's bar fills, the time-lapse pauses and asks: break through now, or keep sealing?
- **Interruptions** (a small monthly chance; placeholders until M1b events):

  | Event | Effect |
  |---|---|
  | Beast at the cave mouth | a fight |
  | Insight | bonus base, and the mortal seed grows |
  | Qi deviation | injury |
  | Visitor knocks | can't refuse; seclusion ends |

  Heaven's omens come later.
- **Result screen:** years spent, base gained, events, and your new age and lifespan.

## 6. Breakthroughs

- **Minor layers:**
  - chance = `75% − 3% × layer`, plus pill, location and Dao-heart bonuses;
  - failure: lose 10% of the layer's base and suffer an **injury** (gains halved for 30–90 days).
- **Major (QC 15 → Foundation):**
  - needs a **Foundation Pill**: buy it with spirit stones at the residence store, or win it from elite fights;
  - triggers the **tribulation**.
- **Tribulation (a new arena mode):**
  1. **Three waves** of heavenly lightning: telegraphed strikes and chains to ward against or dodge.
  2. The **shadow-self duel:** a dark mirror of you with your loadout, realm and AI.
- **Outcomes:**
  - **Success:** Foundation Early, a lifespan of 250, and Heaven's attention up (tracked now, used later).
  - **Failure on Mortal:** injured, 1–3 years lost.
  - **Failure on Cultivator:** severely injured, 3–10 years lost, possibly a drop to QC 12.
  - **Failure on Heaven-Defier:** falling in the duel can mean death.

## 7. Cave residence hub (greybox)

| Panel | Contents |
|---|---|
| **Left** | Character: name, origin, age / lifespan bar, realm and layer, cultivation bar, root (elements + purity), Dao-heart, injuries, spirit stones. |
| **Centre** | Calendar and a life log ("Year 3, spring: broke through to QC 4"). |
| **Right** | Actions: **Seclude**, **Train** (fight), **Pills & items**, **Breakthrough** (lit when ready), **Store**, **Loadout**, **Save / Load**, **Settings**. |

- **Train** opens the fights we already have:

  | Fight | Difficulty | Rewards |
  |---|---|---|
  | Hunt the Baishou wolves | easy | spirit stones, cores |
  | Spar with the rival disciple | medium | base, good loot |
  | Rogue ambush | hard | manuals, pills |

- **Realm → combat:** your realm and layer set your combat power, HP, qi and how big your attacks are.
- **Saves:** slots plus autosave on seclusion, rest and before tribulations. Heaven-Defier gets one ironman save. Old saves migrate (the save version is bumped).

## 8. Animation polish (your four clunky spots + one more)

| Spot | Fix |
|---|---|
| **Painted ↔ rig switch** | A 0.1 s cross-dissolve between painted frame and rig, starting the rig from the painted pose, so the art style no longer pops. |
| **Turning / start-stop** | A quick turn pose instead of an instant mirror; lean-in when a run starts; a short skid with dust when it stops; leg cycle speed matched to movement so the feet stop sliding. |
| **Moving while attacking** | Rig: legs keep running while the upper body attacks. Painted frames: movement slows sharply during the strike frames, so the body doesn't glide. |
| **Hit reactions** | Recoil away from the hit side with a short knock-back slide, a stronger stagger on heavy hits, a recover pose, and calmer invulnerability flicker. |
| **Orbiting swords** | The 3 code-drawn lines become **small painted swords** in your element (reusing the M0f sprites), with a faint trail. No Buzz. |

## 9. Tasks

| # | Task | Size |
|---|---|---|
| a.1 | Character model, calendar, ageing, lifespan, save integration (+ migration) | M |
| a.2 | Cultivation: realms/layers, roots, gain formula, seed multiplier, Dao-heart stub | M |
| a.3 | Character creation screen (origins, Fate/Choice root, difficulty, death mode) | M |
| a.4 | Cave residence hub + action/time plumbing + store + pills | M |
| a.5 | Seclusion time-lapse + interruptions + breakthrough prompts + result screen | M |
| a.6 | Minor breakthroughs (chance, failure, injury) | S |
| a.7 | Train fights from the hub; realm → combat stats; base and loot rewards | M |
| a.8 | Foundation Pill + tribulation mode (lightning waves + shadow self) + outcomes per difficulty | L |
| a.9 | Old age, decline, death screen, death modes (restart; legacy stub) | S |
| a.10 | Animation polish (§8) | M |
| a.11 | Balance bot: simulated lives per origin → pacing report against the targets in §4 | S |
| a.12 | Tests, builds, `M1a-report.md` | S |

**Out of scope** (later M1 blocks):
- the world map and travel;
- Ink events and the director;
- NPC simulation tie-in;
- the full market;
- crafts;
- treasures;
- karma and Heaven's attention effects;
- legacy continuation.

## 10. Risks

- **Pacing:** the numbers in §4–6 are first-pass. The balance bot and your playtest tune them.
- **Tribulation difficulty:** the shadow self copies your loadout, so it scales with you. Lightning density scales with difficulty mode.
- **Mortal origin:** a slow root can feel grindy. The seed multiplier and active-play gains must keep it hopeful rather than hopeless; the bot checks that a mortal can reach Foundation before age 120 with reasonable play.
