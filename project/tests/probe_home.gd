extends SceneTree
## Asked by tools/run_tests.sh before any suite: does user:// lie in the throwaway folder? Opens no save.
const Safe := preload("res://tests/safe_saves.gd")

func _initialize() -> void:
	print("SAVES ARE SAFE: " if Safe.isolated() else "NOT ISOLATED: ", ProjectSettings.globalize_path("user://"))
	quit(0 if Safe.isolated() else 2)
