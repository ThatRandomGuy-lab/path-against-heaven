# M1a Cultivation Life Loop — Report (2026-12-20)

**Status: complete. Awaiting your playtest.**

## Builds (PC)

| Build | File |
|---|---|
| Windows | `builds/path-against-heaven-m1a-windows.zip` |
| Linux | `builds/path-against-heaven-m1a-linux.tar.gz` |

**To play:**
- **Main menu → New life** to create a cultivator.
- **Continue** loads your living cultivator.
- The old single battles are still there as the **combat sandbox**.

## What you can do now

1. **Create a cultivator:**
   - name, gender, a save slot (3 lives), and one of the 3 origins;
   - a **spiritual root**, by **Fate** (rolled within your origin, 3 rerolls, +1 hidden fortune) or **Choice** (pick within the origin's limits, no bonus);
   - difficulty (Mortal / Cultivator / Heaven-Defier), plus a death mode on Cultivator.
2. **Cave residence (greybox hub):**
   - **left:** your stats: realm, cultivation bar, age and years left, root, seclusion speed, the black seed (mortal), injuries, spirit stones;
   - **centre:** the calendar and your life log;
   - **right:** your actions.
3. **Seclude** (7 days to 100 years) as a time-lapse:
   - the date, age and cultivation tick by (4–16 s, Skip available);
   - it pauses when a breakthrough is ready;
   - **interruptions:** insight (+base; the mortal's seed grows), qi deviation (injury), a beast at the cave (fight it), a sect messenger.
4. **Train** in the existing fights, now played at your own realm and power:

   | Fight | Notes |
   |---|---|
   | Wolf hunt | scaled to you, no Wolf King |
   | Rival spar | |
   | Wolf King hunt | very hard |
   | Rogue elder duel | deadly |

   - **Rewards:** battle insight (base), spirit stones, loot and manuals.
   - **Fatigue:** fighting again within a month gives less insight.
   - **Risk:** losing injures you.
5. **Breakthrough:**
   - **15 Qi Condensation layers:** a chance roll (75% − 3% per layer, plus pills, fortune and Dao heart). Failure costs base and injures you.
   - **At QC 15:** buy a **Foundation Pill** (300 stones) and face the **Heavenly Tribulation**:
     1. three waves of lightning, each with a telegraphed bolt aimed at you plus scattered strikes;
     2. your **heart demon**, a dark shadow of yourself with your own arts.
   - **Success:** Foundation Establishment, lifespan 250, and Heaven notices you.
   - **Failure, by difficulty:**

     | Difficulty | What a failure costs |
     |---|---|
     | Mortal | injury, 1–3 years lost |
     | Cultivator | 3–10 years lost; your cultivation may crack back to QC 12 |
     | Heaven-Defier | death |
6. **Store and pills:**

   | Pill | Effect |
   |---|---|
   | Qi Gathering | + base |
   | Layer-Crossing | +15% to the next breakthrough |
   | Meridian Healing | cures an injury |
   | Foundation | needed for the tribulation |

   Battle quick items (Vitality Pill, Qi Pill, talismans) are carried into fights.
7. **Old age and death:**
   - **Lifespans (classic):** QC 120, FE 250, CF 500, NS 1000.
   - **Decline:** the last 10% of your lifespan slows you down.
   - **Cultivator and Heaven-Defier:** death comes at your lifespan's end.
   - **Mortal difficulty is soft:** you live on weakened, up to 125% of your lifespan.
   - **Death screen:** a life summary, then Begin a new life. Legacy continuation is stubbed until its system arrives.
8. **Saves:** autosave on every action; saves are now version 3, and older saves migrate.

## Animation polish (your four clunky spots + the floating lines)

| Spot | What changed |
|---|---|
| Painted ↔ rig switch | 0.1 s cross-dissolve; the hidden rig always matches the painted pose |
| Turning / start-stop | Quick flip-turn instead of an instant mirror; lean-in when a run starts; a skid with dust when it stops; the leg cycle follows your actual speed |
| Moving while attacking | The rig's legs keep running under attacks and casts. Painted sword strikes plant the feet for a moment (movement slowed during the strike frames) instead of gliding |
| Hit reactions | Heavy hits (≥15% HP) play a bigger stagger and recover pose; invulnerability flicker is calmer |
| The 3 floating lines | Your flying swords are now **small painted swords in your element**, with a faint trail |

## Balance bot (20 lives per origin, a typical player)

| Origin | Target Foundation age | Result | Lives reaching Foundation | Play time per QC life |
|---|---|---|---|---|
| Genius | ~24–28 | **25.8** | 20/20 | ~55 min |
| Demonic | ~30–40 | **28.9** (a touch fast) | 20/20 | ~68 min |
| Mortal | ~60–90 | **59.2** | 20/20 | ~68 min |

- **How the bot plays:** it fights after every few months of seclusion; trash roots seal for about 1.5 years between fights.
- **Your playtest will tune this.** Real play time depends heavily on how often you fight.
- **Two balance changes made:**
  - fight insight cut (wolf hunt ≈ 10% of a layer, rival spar ≈ 14%);
  - demonic harvest cut from +100% to +40%.

## Fixes found by the new tests
- **Peak layer:** a breakthrough at the QC 15 peak was not refused; it is now.
- **Tribulation injury:** a failed tribulation's injury healed during the lost years; it now lingers after them.
- **Full-bar seclusion:** a seclusion with an already-full bar re-stopped every month; it now stops only when the bar first fills.
- **Tribulation balance:** the first version killed you within 11 s (bolts too dense and strong). Retuned to "tough but fair".

## Canon edit
- Yan Shiqing's age is now ~480 (classic lifespans). Updated in `DESIGN/04-characters.md`.

## Tests
- **8 suites pass**, including the new `test_life.gd` (30 checks) and `test_life_balance.gd`.

  | Area | Checks |
  |---|---|
  | Creation | origins, roots, Fate fortune |
  | Seclusion and breakthroughs | progress, stops, peak limit |
  | Fights and items | fatigue, injuries, store, pills |
  | Tribulation | all outcomes; the arena plays waves → heart demon → result |
  | Hub fights | scale to your realm |
  | Death and saves | old age, soft lifespan, save/load, calendar, scenes load |

- Combat determinism still holds.

## Known limits (greybox)
- **Placeholders:** the hub, store and creation are plain panels. The ink-and-parchment theme comes with M2.
- **Interruption events:** four placeholder events for now. Real Ink events and the director come in M1b.
- **Tribulation:** M1a has only the shadow self. Karma-built heart demons need later systems.
- **Painted frames:** still only for the sword form. Other forms use the rig, with the dissolve.

## Buzz
- **No Buzz this block.** Project total: 1,111 of the 20,000 budget.

## Next
1. **Your playtest of M1a.** Try a mortal life and a genius life, and tell me where pacing or feel is off.
2. **M1b question round:** world map and travel, locations with qi density (sect caves, spirit veins), and the Ink event player with the director.
