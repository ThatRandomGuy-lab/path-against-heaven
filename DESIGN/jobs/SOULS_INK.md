# Job: write project/ink/events/souls.ink (L4c)
Repo /home/user/games/path-against-heaven. Read first: DESIGN/30-xianxia-writing-guide.md Part 0 completely (it is the law); DESIGN/36-events-from-lives.md completely (the 22 events, the functions you may use); DESIGN/35 §1 to §3; as models of sound and of Ink form: project/ink/events/story.ink (first six scenes) and two scenes of project/ink/events/people_qingxu.ink; the header of project/ink/events/main.ink (all functions and variables that exist); project/scripts/core/mood.gd (names of the moods).

Write all 22 events as knots with exactly these ids. Each begins with
```
=== soul_warning ===
# id: soul_warning
# title: A Letter without a Name
# trigger: soul
# cg: room_night
# kind: people
```
`# cg:` is the place, one of the names in "places" of project/data/places.json (rooms, gate, road, market, tavern, forest, frost_ground, roof_night, waterfall, marsh_bridge … choose what fits; the scene happens where the player is, so prefer neutral places: room_day, room_night, ev_road_cultivator, ev_tavern_gossip, ev_city_market, ev_river_road, gate_night, frost_ground, ev_hermit_chess).

Rules of the craft here:
- The person is generated: name, gender, nature, sect and realm come from the functions. NEVER write a fixed name, gender or sect. Use {soul("name")}, {soul("he")}, {soul("He")}, {soul("his")} and so on. Test every sentence with both genders and with "Wandering cultivator" as title.
- Use the nature: at least two places in every event where the text differs, for example `{soul_is("proud"): … |{soul_is("humble"): … | … }}`. A proud person asks differently from a humble one. Always give a neutral version for all others.
- Length: 150 to 300 words before the choices, in 3 to 5 paragraphs; 3 or 4 choices; each result 40 to 110 words with its effects. Say who this is, how strong, what is at stake, what they feel, why it happens ({soul("why")} where there is a grudge).
- Every choice has consequences: `~ soul_do("…")`, `~ trait("honest", 4)`, `~ dao(0.02)`, `~ insight(0.05)`, `~ injure(20)`, `~ log("…")`. Money only through soul_do("pay") and soul_do("get") with {soul("n")} in the text. Choices that need something: `{soul_can("pay")} [Lend {soul("n")} spirit stones]` and beside it the locked twin `{not soul_can("pay")} [§lock:{soul("n")} spirit stones§Lend the money]`. Stat gates as in the other files (attr, talent) are welcome in a few places.
- Fights: `Text line. # fight: soul_duel` and then `{won: … - else: … }`. Look at how story.ink and wanbao_road.ink do it. In soul_ambush, soul_avenger, soul_rival_day fights are possible; in soul_mercy the fight is already over.
- Mood tags on every paragraph: `# mood: 0=angry, you=resolve` (0 = this person; in soul_quarrel 1 = the other one).
- Serious, warm, dramatic. Violence without gore. Killing only where the table says so. No romance and no flirting at all: the hero may be fifteen, and these are not romance scenes.
- 22 events, none like another in shape: a letter, a bet before a crowd, a door that must be guarded, a grave.

Afterwards run: `mkdir -p /tmp/inkout_s && INK_OUT=/tmp/inkout_s node tools/inkc/ink_build.js` until it compiles. (I am adding the new EXTERNAL functions and the trigger "soul" to main.ink and ink_build.js at the same time; if they are not there yet, wait a minute and try again. Do not edit those files.)
Then check with a small Node script (inkjs is in tools or node_modules, see ink_build.js) that every choice of every event can be played with random answers of the functions, both genders, without errors or stray symbols.
Own words only. Edit only souls.ink. No git changes, no Godot, no web, no spending. Save after every few events.
Report short: events, words, checks, and anything you need from the functions that is missing.
