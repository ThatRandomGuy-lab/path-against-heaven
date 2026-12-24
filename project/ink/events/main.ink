// M1b events. Built by tools/inkc/ink_build.js into ink/events.ink.json + ink/events_index.json.
// Every event knot starts with tags: id (= knot name), title, trigger, region/location, weight, cond, once,
// cooldown (days), cg (illustration), kind, adult. Sub-knots are named <id>_<part>.
// Gated choice: "§lock:<why>§<label>" is shown greyed out with the reason.
// A line tagged `# fight: <encounter>` starts a real fight; afterwards `won` says how it went.
// M1b.2c: stat-gated options read attr("body") (current value, 25 = strong at birth) and talent("truth_eye").
//   {attr("body") >= 30: * [Force the door] | * [§lock:Body 30§Force the door]}
// Your look (DESIGN/25): ~ look_set("hair_colour", "ffffff") and {look("hair_colour") == "ffffff": ...}. Parts: hair, face,
//   beard, mark, jewel (ids) · hair_colour, eye_colour, cloth_colour (hex) · skin (0..1) · body sliders (-1..1).
//   look_set returns false when refused: unknown, unpainted, or a slider closed at your age.

EXTERNAL money(n)
EXTERNAL give(item, n)
EXTERNAL mat(name, n)
EXTERNAL insight(frac)
EXTERNAL injure(days)
EXTERNAL wait(days)
EXTERNAL setflag(name)
EXTERNAL flag(name)
EXTERNAL rumour(text)
EXTERNAL chance(p)
EXTERNAL log(text)
EXTERNAL goto(loc)
EXTERNAL gain_cave(loc, qi)
EXTERNAL dao(delta)
EXTERNAL spring_flow(days)
EXTERNAL defend_ferry()
EXTERNAL adult_ok(a, b)
EXTERNAL infamy(n)
EXTERNAL lose_talent()
EXTERNAL attr(name)
EXTERNAL talent(id)
EXTERNAL realm_stage(id)
EXTERNAL realm_first(id)
EXTERNAL realm_pass(id, n)
EXTERNAL realm_clear(id)
EXTERNAL manual(grade)
EXTERNAL promote()
EXTERNAL escort_result(won)
EXTERNAL bounty_result(won)
EXTERNAL raid_defend(won)
EXTERNAL raid_lead(won)
EXTERNAL buy_captive()
EXTERNAL hide_chance(tier)
EXTERNAL show_root(tier)
EXTERNAL hide_mutation()
EXTERNAL exam_silence()
EXTERNAL exam_result(score)
EXTERNAL recommend(loc)
EXTERNAL root_unveil(how)
EXTERNAL guest_join()
EXTERNAL task_done(grade)
EXTERNAL rank_up()
EXTERNAL late_enter()
EXTERNAL intimidate(kind)
EXTERNAL cp(n)
EXTERNAL captives()
EXTERNAL grudge(what)
EXTERNAL grudge_end(how)
EXTERNAL law(what)
EXTERNAL gate_end(how)
EXTERNAL job_done(id)
EXTERNAL wish(what)
EXTERNAL wish_end(how)
EXTERNAL give_captive()
EXTERNAL like(who, n)
EXTERNAL trait(name, n)
EXTERNAL persona(name)
EXTERNAL opinion(who)
EXTERNAL remember(who, text)
EXTERNAL look_set(part, value)
EXTERNAL look(part)
EXTERNAL night(what)
EXTERNAL story_end(how)
EXTERNAL soul(what)
EXTERNAL soul_is(what)
EXTERNAL foe(encounter)   // the realm of that fight's enemy: "the sixth layer of Qi Condensation"
EXTERNAL soul_can(what)
EXTERNAL soul_do(what)

VAR realm = 1
VAR layer = 1
VAR ladder = 1
VAR start = "qingxu"
VAR location = ""
VAR region = ""
VAR stones = 0
VAR age = 16
VAR injured = false
VAR tide = false
VAR toggle18 = false
VAR name = "Lin Mo"
VAR surname = "Lin"   // the family name; the given name when the player has no surname
VAR given = "Mo"
VAR male = true
VAR sect = ""
VAR rank = "none"
VAR won = false
VAR open_air = false
VAR spring = false
VAR raid = false
VAR dark = false
VAR xuesha = false
VAR root_tier = 1      // the true root: 1 single or mutated .. 5 elements
VAR mut = ""           // DESIGN/27: the mutation of your root: "", "fusion", "heaven" or "chaos"
VAR mut_name = ""      // "Lightning", "Space" ...
VAR seen_mut = ""      // the mutation the sect knows of ("" while it is hidden)
VAR veiled = false     // the sect has a wrong root on record
VAR shown = 1          // M1b.3: the root the sect believes you have
VAR hid = ""           // what show_root answered: "true", "hidden" or "caught"
VAR hp = 1.0           // health left after the last fight, 0..1
VAR twist = 1          // M1b.3 D: which version of a task's trip this is (1..3)
VAR veil = false       // you carry a Root-Veiling Talisman

-> END
