# Phase 4: Characters (✅ approved 2026-12-19)

> **Note (2026-12-21, `DESIGN/15`):** the 3 origin casts now belong to the matching **starts**: the Qingxu servant gets the mortal cast, the Xuanji disciple the genius cast, and the Xuesha disciple the demonic cast. A **Wanderer** has no cast until they pass a sect's entrance trial; after that, they take that sect's cast (*proposed*). Talents no longer depend on the start. The protagonist still starts at 15–16 in every start.

## Design principles
1. **A living world.** Every action and event has consequences. **Everyone is simulated:** named and procedurally generated cultivators alike have goals, personalities, realms, lifespans, relationships and daily actions. They cultivate, travel, fight, ally, marry, betray, age and die, even off-screen. (System design and phone performance budget: Phase 6.)
2. **NPC memory:** personal opinion of you per NPC (respect, fear, affection, hatred); reputation that spreads region by region over time; grudges and vendettas (masters, clans and lovers come for you, sometimes years later); mortals and weak cultivators age and die during your seclusions.
3. **Ages follow realms.** Every character's age is generated from their realm and cultivation history (plus talent and luck), within the lifespan limits set in Phase 6. A Foundation Establishment genius can be in their twenties; Nascent Soul cultivators are usually centuries old.
4. **Enemies are authored and emergent:** each origin has authored local villains, and the simulation creates more from your actions.

## Age and content locks (hard rules)
- The protagonist starts at **15–16**, in early Qi Condensation. An optional short childhood prologue is available where an origin needs it.
- **No romance, flirting, sexual content or dual cultivation of any kind until the protagonist is 18.** Before 18, companions and the rival can only be met as friends, allies, mentors or enemies. No adult NPC treats the protagonist romantically or sexually before 18. Corruption and seduction arcs and dark-path content are locked as well.
- Romance and sexual content require **both** participants to be 18 or older. Generated NPCs in any romantic or sexual event must be 18+ (enforced in code by an age check, not just writing).
- Romance is heterosexual only (male player with female companions; female player with male companions), and always optional.
- The rival Jin Tianyu/Tianyao is the protagonist's age; a romance route with them can open only after both are 18.

## Origins: secrets, rivals, villains, mentors
> **2026-12-23:** the black seed and the Heaven-Envoy are replaced by the Heaven-Mending Gem and the man in the grey robe (`DESIGN/32`).

Every origin carries **the black seed** (found differently in each) **plus its own secret**.

**The black seed:** it devours qi, grows a hidden pocket world inside its host where time flows differently, and wants to **grow into a world**. To do that it needs a host who defies Heaven. Its will is hungry, not human, but aligned with you, and eventually it devours karma and Heaven itself.

| Origin | Start | Secret | Origin rival | Local villain | Mentor |
|---|---|---|---|---|---|
| Talentless mortal | Qingxu Sect servant, 15–16, early QC | **A reincarnation** of someone important from the Jiuchong era; memories surface each realm | **Zhou Hao** (22, QC 9): elder's nephew, petty bully, later a dangerous grudge-holder | **Elder Fang Ji** (~190, Core Formation Early): Law Hall elder who sells "useless" servants to the Xuesha Sect as pill material | **Old Liu**: drunk mortal gatekeeper, once a Jiuchong servant boy 3,000 years ago (how is he alive?); recognises who you were |
| Sect genius | Xuanji Sect golden disciple, 15–16, early QC | **A vessel:** Patriarch Qin Wuya means to take your body at Nascent Soul | **Xiao Chengfeng** (29, FE Middle): the golden disciple you replaced; jealous, brilliant, may become an ally | **Patriarch Qin Wuya** (~1,100, Nascent Soul Late, dying): grandfatherly in public | **Elder Shen Lan** (60, Core Formation Early): your master; suspects the plan, secretly prepares your escape |
| Demonic cultivator | Xuesha Sect inner disciple, 15–16, early QC | **A puppet core:** you died years ago; Sect Master Ku Rong revived you with a counterfeit soul | **Xue Lang** (27, FE Early): vicious, suspects you're "not quite alive", wants your core | **Sect Master Ku Rong** (~900, Nascent Soul Middle): the blood-puppeteer who made you; coming to collect | **Granny Mei** (~400, Core Formation Late, crippled): built your core, and secretly gave it something real |

## The shared cast
- **The Heaven-Chosen rival: Jin Tianyu (male) / Jin Tianyao (female).** Rolled at random each playthrough; only one exists per world. The same age as the protagonist; a prodigy favoured by Heaven, everything you defy. Met across every origin and region. If opposite gender to the player, a romance (or tragic) route can open after 18.
- **The main antagonist: the Heaven-Envoy.** A faceless figure of gold light that appears at tribulations and culls those who rise too high on Liufang. Nearly unbeatable until Peak Nascent Soul, at the Tianhen (the first release's climax).

## Companions (8; romance optional; full agency)
Ages and realms follow the age-by-realm rule. **Full agency:** neglected companions move on, can marry others, can die in world events or to enemies, and can be won over by rivals.

| Companion | Age | Realm (at first meeting) | Home | Concept | Route theme |
|---|---|---|---|---|---|
| **Bai Ruxue** ♀ | 28 | FE Late | Xuanji Sect, Yunmu | Ice-sword senior sister; cold, proud perfectionist; knows about the vessel plan | Duty vs love |
| **Hua Yeying** ♀ | 31 | FE Peak (hides Core Formation) | Wanbao City | Wanbao Pavilion appraiser and information broker with Yinshou ties; teasing, transactional | Trust |
| **Chi Yao** ♀ | 140 (looks ~28) | Core Formation Middle | Xuesha Sect, Xuezhao | Blood-puppet mistress; seductive, dangerous, playful | Corruption / seduction; dark-path option |
| **Lan Qiao** ♀ | 26 | FE Early | Haisha League, Piaodao | Pirate captain; wild, loud, loyal to her crew, hates sects | Freedom |
| **Mo Chen** ♂ | 30 | Core Formation Early (suppressed) | Liufang Gate | Exiled swordsman from a greater world; quiet, haunted | Mystery / redemption |
| **Tuoba Lie** ♂ | 33 | FE Late | Tuoba clan, Tiexue | Clan war-heir; brash, honourable, warm | Loyalty / sacrifice |
| **Yan Shiqing** ♂ | ~480 (looks ~30) | Core Formation Peak, lifespan nearly over (classic lifespans, M1a) | Xuanfeng Peaks | Hermit alchemist; gentle, wry | Time / mortality |
| **Ye Wuhen** ♂ | 35 | FE Peak | Yinshou, Wanbao | Assassin sent to kill you who doesn't; morally grey, possessive | Corruption / seduction |

Origin flavours their first meeting (e.g. Bai Ruxue is your senior sister as the sect genius; she's a stranger or an enemy for the demonic cultivator).

## Portraits
- **Unique AI portraits** for companions, rivals, villains, mentors and other named story NPCs.
- **Generated NPCs:** portraits assembled from a modular part pool (the same system as the player's appearance), tinted by faction.

## Open items (later phases)
- Who the talentless mortal was in the Jiuchong era; what Old Liu is; the Heaven-Envoy's true nature (Phase 5).
- Each companion's full route beats and endings (Phases 5 and 7).
- More named NPCs per region and faction (sect elders, clan heads, merchants): generated by the simulation, with a hand-written core of about 30–40 (Phase 7).
