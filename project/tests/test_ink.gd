extends SceneTree
# M0.3: headless inkgd runtime test. Run: godot --headless -s res://tests/test_ink.gd

var given := []
var fails := 0

func give(item): given.append(item); return true
func npc_pick(role): return "Liu"
func adult_ok(a, b): return int(a) >= 18 and int(b) >= 18

func check(cond: bool, msg: String) -> void:
	if cond: print("PASS ", msg)
	else: fails += 1; print("FAIL ", msg)

func run_story(toggle: bool, age_b: int) -> String:
	var json := FileAccess.get_file_as_string("res://ink/m0_test.ink.json")
	var story = InkStory.new(json)
	story.bind_external_function("give", self, "give")
	story.bind_external_function("npc_pick", self, "npc_pick")
	story.bind_external_function("adult_ok", self, "adult_ok")
	story.variables_state.set_variable("toggle18", toggle)
	story.choose_path_string("start")
	var out := story.continue_story_maximally()
	check(story.current_choices.size() == 2, "realm gate hides 'Leap down' (choices=%d)" % story.current_choices.size())
	story.choose_choice_index(0)
	out += story.continue_story_maximally()
	return out

func _initialize() -> void:
	var rt = load("res://addons/inkgd/runtime.gd") if ResourceLoader.exists("res://addons/inkgd/runtime.gd") else null
	var rtnode = load("res://addons/inkgd/ink_runtime.gd").new()
	root.add_child(rtnode)
	await process_frame
	var t0 := Time.get_ticks_msec()
	var out := run_story(true, 26)
	print(out)
	check(out.contains("Old Liu watches"), "external npc_pick + string interpolation")
	check(given.has("black_stone"), "external give() called")
	check(out.contains("[adult branch reached]"), "adult branch with toggle on and adults")
	var out2 := run_story(false, 26)
	check(out2.contains("[adult branch blocked]"), "adult branch blocked with toggle off")
	print("time ms: ", Time.get_ticks_msec() - t0)
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
