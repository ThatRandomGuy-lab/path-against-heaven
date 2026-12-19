# Phase 7: Events (✅ approved 2026-12-19)

Answers to Phase 7, Q1–Q12 (2026-12-19). This doc builds on `05-plot.md` (story beats) and `06-systems.md` (time, NPC simulation, market).

---

## 1. Event architecture

- **Format (Q4):** illustrated prose with choices.
  - Novel-like text over a scene illustration, with 2–4 choices.
  - Choices can be gated by realm, art, stat, path, item or companion. Gated choices show greyed-out with a hint.
  - An outcome can chain into a battle, a craft, dialogue, a market or another event.
- **Authoring (Q9): Ink scripts.**
  - Every event, chain and scene is written in Inkle **Ink** (`.ink` files compiled to JSON).
  - Ink tags carry the metadata the game reads: `# id`, `# region`, `# weight`, `# cond: realm>=FE && karma<-20`, `# once_per_world`, `# cooldown: 3y`, `# cg: <id>`, `# adult`, `# dark`.
  - Ink variables are bound to game state (realm, karma, Dao heart, fortune, age, flags). **External functions** let Ink query and change the simulation (`npc_pick(role)`, `give(item)`, `battle(enemy)`, `affinity(npc, +n)`, `market_shift(...)`).
  - **Templates:** Ink knots take parameters (`{npc}`, `{region}`, `{sect}`), so about 30% of events reuse text with simulated NPCs and places.
  - **Tooling:**
    - inklecate compiles all scripts.
    - A **linter** checks that tags are valid, conditions parse, and every adult-tagged knot calls the age and consent guard.
    - A **coverage bot** plays random paths and reports events that never fire, plus dead ends.
  - **Engine risk:** the GDScript Ink runtime (inkgd) is less mature on Godot 4 than the C# GodotInk. This must be validated in the combat or tech prototype. The fallback is a Godot .NET build with GodotInk.

## 2. Triggering (Q1): weighted pools plus conditions

- **Pools:** each of the 12 regions has its own pool, alongside these shared pools:
  - global
  - faction
  - fortune
  - destiny
  - companion
  - world-event
- **Trigger points:**
  - travel (each leg)
  - entering a location
  - the monthly world tick
  - seclusion (an interruption roll)
  - rest
  - authored story clock beats
- **Selection:** filter by conditions, multiply by weight, apply director modifiers, then pick one.
- **The storyteller director** tracks recent tension and how interesting recent events were:
  - **Drought fix (Q12):** after N quiet months it raises the weight of interesting events.
  - It suppresses repeats of the same event type.
  - It respects the **event-density setting** (Q12): Calm ×0.6, Normal ×1, Eventful ×1.5.
- **Cooldowns and once-only (Q12):** every event has a cooldown. Rare and great events are `once_per_world`. *A fortune cap per realm was not chosen; `once_per_world` plus the fortune-stat balance is what guards against the v3 luck exploit, and the bot will check it.*

## 3. Fortune (Q2): hidden luck plus seed

- **Hidden Fortune stat:**
  - **Origin base:** mortal is low, but the seed compensates; genius is high; demonic is middling.
  - **Modifiers:**
    - karma
    - seed growth
    - certain treasures and arts
    - recent misfortune ("the heavens balance")
- **Fortune tiers:**

  | Tier | Examples |
  |---|---|
  | Minor | herbs, stones |
  | Major | an art or a treasure |
  | Great | a dying master's legacy, a hidden cave residence, a heaven-grade herb |

  Every **Great** fortune is once per world.
- **Misfortune hook:** every Great fortune spawns a hunter, a jealous rival or a debt of karma, which becomes a destiny thread.

## 4. Destiny threads (Q3)

- **What they are:** karmic links between the player and an NPC, item or place. A thread is created by:
  - notable deeds: saving, sparing, killing, robbing, betraying, teaching
  - past-life ties (Jiuchong)
  - the seed
- **What they carry:**
  - type (debt, grudge, gratitude, love, legacy)
  - strength
  - age
  - the template of the event that follows
- **How they pay off:** years later, a thread fires a follow-up. Examples:
  - a saved child returns as an expert
  - a spared enemy takes revenge with a sect behind them
  - a robbed merchant's clan puts a bounty on you
- **Simulation link:** threads are stored on T1 and T2 NPCs. Promotion keeps the thread.
- **Scale:** about 30 destiny templates, combined with simulated NPCs, cover hundreds of unique outcomes. This is the core of "every action has a consequence".

## 5. World events (Q6), simulated across regions

| Type | Examples | Player options |
|---|---|---|
| **Wars and sect conflicts** | Tiexue clan war, Xuesha (血煞宗) invasion of Qingxu (清虚宗), Haisha (海鲨盟) raids, the Yinshou (隐手) purge | join any side, profit through the market, protect people, loot |
| **Treasure and ruin openings** | secret realms open for X days, Jiuchong (九重) fragments, auction rumours | race, fight, ally, ambush |
| **Beast tides and disasters** | Baishou (百兽林) beast tide, Xuezhao (血沼) plague, Haigu (骸骨漠) sandstorms, qi droughts | defend, flee, sell pills, hunt cores |
| **Heaven's omens and culls** | Envoy sightings, tribulation storms, heavenly punishment | hide your attention, witness, interfere (very dangerous) |

World events change region stances, market prices and NPC survival. They are announced through rumours, then they happen, then their aftermath persists.

## 6. Quests (Q7)

- **Faction mission boards:** procedural missions for contribution points.
  - Mission types: hunt, gather, escort, assassinate, investigate, guard.
  - Each has a deadline in game time.
- **NPC personal quests:** generated from simulated needs (an NPC needs a pill, revenge, a cure or a lost disciple), and can grow into destiny threads.
- **Authored chains:** story acts, the origin arcs, the 8 companion pools, the 5 rival duels and the sect founding.
- **Journal:** active and failed quests, deadlines, and the **Chronicle** (§7).

## 7. Consequence feedback (Q11): subtle, plus a chronicle

- **During play:** no karma or affinity pop-ups during choices.
- **Afterwards:** consequences surface later, in the world.
- **The Chronicle (life record)** lists your deeds in novel prose ("In the 3rd year of Foundation, you spared Lu Feng of the Lei Clan…").
- **Rumours:** taverns and NPC barks show how the world sees you, with your reputation per region.
- **Optional "Dao Insight" setting:** faint hints about likely outcomes on choices. It is off by default.

## 8. Adult (18+) scene events (Q8)

**Hard rules for all scenes:**

- Every participant is **18+**. Code checks the age before an adult knot runs; Ink calls `adult_ok(participants)`.
- Every participant **consents**, except on the dark path.
- The **18+ toggle** must be ON. Otherwise the scene is skipped with neutral text.
- No minors in any way.
- No incest or bestiality.
- **The style is sensual and fades at the peak** until you switch to explicit (backlog).

| Category | Conditions |
|---|---|
| **Companion bond scenes** | bonded romance: first night, dual cultivation, route milestones (part of each companion pool) |
| **Harem and group scenes** | every companion involved has accepted sharing (consent-based harem); consent is checked per participant |
| **Random encounter scenes** | adult NPCs only (the generated age is checked to be 18+); Wanbao (万宝城) pleasure houses, demonic seducers or seductresses, travelling cultivators; the player can always decline |
| **Dark-path scenes** | low karma, a ruthless Dao heart, and the **dark toggle** (off by default): corruption and harvesting; karma and NPC consequences are simulated |

---

## 9. Volume (Q5): Large, 800+ events

| Pool | Count |
|---|---|
| Regional (12 × ~45) | ~540 |
| Fortune (minor, major, great) | ~60 |
| World events and faction | ~50 |
| Destiny templates | ~40 |
| Companion pools (8 × ~15) | ~120 |
| Story beats (prologues, 4 acts × 3 origins, rival duels) | ~60 |
| Adult scenes (within the above plus random encounters) | ~40 |
| **Total** | **~870** |

## 10. Writing order (Q10): vertical slice first

| Batch | Content | Events |
|---|---|---|
| **1. Vertical slice** | Prologues for all 3 origins, Act 1 for all 3 origins, Qinghe (清河国) and Yunmu (云幕山) regional pools, minor fortunes, 4 destiny templates, 2 companions (Bai Ruxue and Tuoba Lie, a ♀ and a ♂), rival Duel 1 | ~150 |
| 2. Frontier | Wanbao, Tiexue, Piaodao and Baishou pools, Act 2, 2 more companions, first world events | ~200 |
| 3. Fallen Sect | Xuezhao, Haigu and Xuanfeng pools, Act 3 origin branches, sect events, 2 companions | ~220 |
| 4. Tianhen | Ruins, Tianhen and Gate pools, Act 4, the last 2 companions, finale variants | ~200 |
| 5. Fill | destiny, great fortunes, extra random events, polish | ~100 |

## Risks and impact

- **800+ events is the single largest piece of work.** At about 40–80 events per working session, it is roughly 15–20 writing sessions. Template knots and destiny templates are the multiplier.
- **Ink in GDScript:** the runtime maturity risk is described in §1. Decide in the tech prototype.
- **Without a fortune cap**, luck balance depends on `once_per_world` and weights, so the balance bot needs a dedicated fortune-exploit test.
- **Every regional event wants an illustration.** The plan is shared scene backgrounds per region and location type, with unique CGs only for great and adult events (to be sized in Phase 8).
