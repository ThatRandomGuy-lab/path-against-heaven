extends RefCounted
## Keeps the tests away from the player's lives. Preload it: const Safe := preload("res://tests/safe_saves.gd").
## tools/run_tests.sh puts user:// into a throwaway folder and names that folder in PAH_TEST_HOME.

static func isolated() -> bool:
	var home := OS.get_environment("PAH_TEST_HOME").replace("\\", "/").trim_suffix("/")
	return home != "" and ProjectSettings.globalize_path("user://").replace("\\", "/").to_lower().begins_with(home.to_lower() + "/")

## For suites that use the player's own slots (life1 to life3): call it first, and stop when it says no.
static func refuse(suite: String) -> bool:
	if isolated():
		return false
	print("FAIL %s uses the slots life1 to life3 and would destroy real saves. Run it with: bash tools/run_tests.sh %s" % [suite, suite])
	print("RESULT: NOT RUN")
	return true
