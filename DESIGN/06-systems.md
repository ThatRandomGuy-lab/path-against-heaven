# Phase 6: Systems (✅ approved 2026-12-19)

> **Superseded in part by `06b-combat-v2.md` (approved 2026-12-19):** §5: the basic attack is now element × form (Martial Art or Spell), arts roll random affixes, and a loadout is Basic + Ultimate + Movement + 4 slots + flying swords. §6 Combat is replaced entirely. §10: the phone performance budget no longer applies (PC target).

These are the decisions from Phase 6 questions Q1–Q16, answered on 2026-12-19. All numbers are first-pass targets; the balance bot tunes them in Phase 9.

---

## 1. Time (Q11): action-based, with skips

- Time never passes in real time. Each action costs calendar time:

| Action | Typical cost |
|---|---|
| Talk, shop, small event | 0 – a few hours |
| Battle | hours |
| Travel inside a region | days |
| Travel between regions | weeks to months (flying treasures shorten it) |
| Rest or recover from injury | days to months |
| Seclusion | you choose: from 7 days to 100 years |

- **The world ticks on these costs.** The NPC sim (§10) and the market (§9) run on daily and monthly ticks. Story beats run on the world clock (Phase 5).
- **The HUD calendar** shows the date (a "Liufang year" era count), your age and your remaining lifespan.

## 2. Cultivation (Q1): seclusion plus active play

- **Cultivation base (修为)** fills each layer. It comes from two sources.
  - **Seclusion:** choose a duration and a place. Gain per day is:
    `art rate × root purity × qi density(location) × (1 + cave/array bonus) × Dao-heart stability`
    - Qi density comes from the place: barren Liufang wilds ≈ 0.5, sect caves ≈ 1–2, spirit veins and Jiuchong sites up to 5.
    - Seclusion can be interrupted: invasions, companion events, or the Envoy's omens.
  - **Active play:** you also gain base from battles, insights (Dao comprehension events), pills, burning spirit stones, treasures and dual cultivation (§8).
- **The core tension:** seclusion is efficient but spends lifespan. The active path is slower per year but brings loot, relationships and story.

## 3. Spiritual roots (Q4): shaped by origin

- **Five elements:** Metal, Wood, Water, Fire, Earth. Each root has a **purity grade**: Trash → Low → Mid → High → Heaven. Rare variant roots exist: Lightning, Ice, Wind, and Blood (demonic).
- **Each origin starts with a different root:**
  - **Mortal:** a trash root of 4–5 mixed elements. The seed compensates with a growing multiplier.
  - **Genius:** a Heaven-grade single element.
  - **Demonic:** a corrupted Blood root. It is strong at harvest arts and draws Heaven's attention faster.
- **Effects:**
  - Roots set the speed of seclusion.
  - Arts that match your element get a bonus; mismatched arts take a penalty.
  - Roots can be rebuilt through rare treasures, events and Jiuchong legacies.

## 4. Breakthroughs and tribulations (Q2)

- **Minor layers** (QC 1–15 and the E/M/L/Peak stages): a success chance.
  - Base chance, plus bonuses from pills, location, Dao-heart stability and seed growth.
  - A failure causes injury and lost base, with a short cooldown.
- **Major realms:**
  - QC→FE, FE→CF and CF→NS each need preparation items (Foundation Pill, Core-forming materials, Nascent Soul tempering).
  - Each is a **playable tribulation in the battle arena**: waves of heavenly lightning plus a **heart-demon duel**. The heart demon is built from your karma, your regrets, and NPCs you wronged or lost.
- **Failing a major tribulation:**
  - On Mortal or Cultivator: severe injury, years lost, possibly a realm drop.
  - On Heaven-Defier: death is possible.
- Every tribulation you survive **raises Heaven's attention**.

## 5. Arts (Q3, Q5): free collection with quick-swap loadouts

- **There is no limit on how many arts you learn.** Art types:
  - **Cultivation art:** exactly one is active. It sets the seclusion rate, element and path flavour. Switching costs months and a little base.
  - **Combat techniques:** 6 battle buttons per loadout.
  - **Movement art:** dash, flight style.
  - **Passive arts:** at most 3 active, limited by divine sense from FE.
- **Mastery:** each art has 5 mastery levels (Novice → Perfected), raised by use and by insight events.
- **Loadouts:** save 3; swap mid-fight with a 3-second cooldown.
- **Balance levers** (there is no slot scarcity, so these do the work):
  - qi cost;
  - mastery;
  - element affinity;
  - **art conflicts:** demonic and righteous arts loaded together destabilise the Dao heart;
  - **Jiuchong arts raise attention.**

## 6. Combat (resources: Q6; auto-battle: Q16)

- **Arena and controls:** side-view arena with real-time action. Cut-out rig art; the combat prototype risk still stands.
- **Resources:**

| Resource | Unlock | Use |
|---|---|---|
| **HP** | always | Pills heal it; injuries lower max HP until healed. |
| **Qi** | always | Spent by techniques; slow regeneration; pills restore it. |
| **Stamina** | always | 2–3 dash or dodge charges with fast regeneration; i-frames on dodge. |
| **Divine sense** | FE | Controls flying swords and bonded treasures, reveals hidden foes, powers soul attacks. It is also the passive and bonding cap. |
| **Seed power** | after Act 1's awakening | A meter that builds from kills and damage taken. It powers seed abilities with an attention cost and a corruption tick. |

- **Auto-battle:**
  - toggle it mid-fight;
  - **behaviour presets:** Aggressive / Balanced / Defensive / Conserve Qi;
  - **gambit rules editor** (e.g. "if HP < 30% → healing pill", "open with art X");
  - **art priority ranking**;
  - **auto-resolve** fights at least one major realm below you, or 8+ QC layers below (instant result, small loot).
- **Bosses:** auto-battle is allowed on bosses (from Phase 1).

## 7. Treasures and crafts (Q7, Q8)

- **Treasure grades:** Mortal → Spirit → Earth → Heaven → Jiuchong (relic).
- **Equipment slots:** weapon, robe, 2 accessories, flying treasure.
- **Refining:** upgrade a treasure with materials (+1 to +9). Success chance; failure can damage the treasure.
- **Bonding:** a bonded treasure grows with your realm and gains abilities. How many you can bond is capped by divine sense: 1 in QC, up to about 4 by NS.

| Craft | Loop | Notes |
|---|---|---|
| **Alchemy** | gather herbs → furnace minigame (heat timing) → pills of grade and quality | Pills cover healing, qi, breakthrough aids, lifespan, poisons, and dark-path pills. |
| **Artifact refining** | ores and beast cores → forge → treasures and refining upgrades | Element matters. |
| **Formations** | flags and stones → place arrays | Cave and sect defence, qi-gathering arrays (boost seclusion), battle traps, and the story-critical Jiuchong formation. |
| **Talismans** | paper and ink → quick craft | Cheap one-shot spells, escape talismans, sound transmission. |

- **Craft skill:** each craft has its own skill from 1 to 9 (grandmaster). Crafting also brings faction reputation and trade income.

## 8. Dual cultivation (Q13): a bond-scaled boost plus scenes

- **Who can take part:**
  - only a companion in a **bonded romance**;
  - **both participants 18+**: an age check in code, the hard lock from Phase 4;
  - both consent;
  - **18+ content toggle ON.** With the toggle off, dual cultivation shows as a non-sexual joint meditation with the same mechanics.
- **Effect:** joint seclusion gives both partners bonus base. The bonus is

  `boost = base × affinity factor × element harmony (yin–yang/complementary elements) × realm-gap factor`

  - A large realm gap benefits the weaker partner more.
  - Each partner has a monthly diminishing return, so it cannot be exploited.
- **Unlocks:** combined techniques per companion; a shared Dao insight at high bond.
- **Scenes:** each companion has authored scene events, sensual with a fade at the peak for now. The explicit switch is in the backlog.
- **Dark path:** demonic "harvesting" arts exist only on a low-karma, ruthless path with the **dark-content toggle** (off by default). They follow the same 18+ rules, and their NPC and karma consequences are simulated.

## 9. Economy (Q9: options 1 and 3 combined)

- **Currencies:**
  - **Spirit stones** in four grades: Low, Mid (= 100 Low), High (= 100 Mid), Top (= 100 High). They can be burned for cultivation base.
  - **Contribution points** per faction, spent at sect stores and treasure pavilions.
  - **Barter** with merchants.
- **A full dynamic market:**
  - Every item has a base value. Each of the 12 regions has its own **supply and demand** that the world sim moves. Examples:
    - the Tiexue war raises healing-pill prices on the Tiexue Plains;
    - the Haisha League's blockades cut Piaodao trade;
    - a culled alchemist sect drops pill supply.
  - Price gaps between regions make **trading a real playstyle**: caravans, smuggling, and stakes in Wanbao Pavilion branches.
  - Merchant NPCs have stock, wealth and opinion of you, so haggling reacts to your reputation and your realm.
- **Auctions** in Wanbao City (万宝城): rival bidders are simulated NPCs, rare lots are announced in advance, and Yinshou may rob winners.
- **Performance budget:** about 150 item categories priced per region on monthly ticks. Individual item values derive from their category.

## 10. NPC simulation (Q10): tiered LOD

| Tier | Count | Simulation |
|---|---|---|
| **T1, named** | about 300 | Full: goals, schedule, relations graph, cultivation, memories (the 4 memory types from Phase 4), agency events. Ticks daily while near the player, otherwise weekly. |
| **T2, procedural** | up to about 3,000 | Coarse: realm, age, faction, wealth, a couple of relations, simple goals. Monthly tick. |
| **T3, background** | abstract | Per-region population, mortality, cultivator density, faction strength numbers. |

- **Promotion:** a T3 or T2 NPC is promoted when the player interacts with them (a generated name, portrait and age by realm). Demotion happens when they are forgotten.
- **Heaven's attention** (Phase 5) is computed for T1 and T2 NPCs, so culls happen in the sim.
- **Story armour:** authored NPCs are protected until their scripted beat.
- **Performance target:** a monthly tick under 50 ms on a mid-range phone, measured in Phase 9.

## 11. Own sect (Q12): medium depth

- **Founding:** possible from Core Formation. You need a site, a set of spirit stones and a formation.
- **About 10 buildings:**
  - Main Hall
  - Cave Residences
  - Alchemy Hall
  - Refinery
  - Scripture Library (teach your arts)
  - Formation Platform
  - Spirit Field (herbs)
  - Beast Garden
  - Treasury
  - Training Grounds
- **People:**
  - **Disciples** are recruited T2 NPCs who are promoted when notable.
  - **Elders:** companions or recruited T1 NPCs.
- **Activities:**
  - Missions: gather, escort, hunt, spy.
  - Income: contribution points and spirit stones.
  - Defence: when attacked, you get an auto-resolved battle or one you play yourself.
- **Your sect is a faction in the sim.** Other factions form opinions of it, and it can be culled by Heaven's attention when it rises too high.
- **Out of scope:** territory wars and diplomacy screens. These are in the backlog as "Deep" management.

## 12. Difficulty (Q14)

| Mode | Lifespan | Death | Other |
|---|---|---|---|
| **Mortal** | soft: old age weakens you; more lifespan pills | recoverable | gentler tribulations |
| **Cultivator** (main) | **hard** | as chosen at game start (legacy continuation, restart, or choose at death) | baseline |
| **Heaven-Defier** | hard | permanent (choose at death between legacy and clean restart) | ironman single save, +50% Heaven's attention, harsher tribulations |

## 13. Saves (Q15)

- **Slots and autosave:**
  - Multiple save slots.
  - **Autosave** on travel, rest, seclusion and before tribulations.
  - Heaven-Defier has **one save, written on every autosave**.
- **Format:** versioned JSON in `user://`, with migration functions per version.
- **Save structure:**
  - **world state:** calendar, factions, market, NPC tiers, flags;
  - **character list:** current plus past legacy characters.
- **Carry-over export:** the release ending exports flags for future releases.
- **Out of scope:** cloud sync.

---

## Risks and impact

- **Combining the full market with a 3,000-NPC sim on phones is the biggest performance risk.** It needs a headless benchmark early in production.
- **Free collection of arts** makes balance rely on qi cost, mastery and conflicts. The bot must test loadout exploits.
- **Tribulations and heart demons** require the combat prototype. Phase 2b becomes more important.
- **Four crafts** each need a UI and a minigame. Phase 9 may stage alchemy and talismans first, then refining and formations.
