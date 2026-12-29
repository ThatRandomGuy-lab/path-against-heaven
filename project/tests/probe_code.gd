extends SceneTree
## Loads every script, shader and scene once. tools/run_tests.sh fails when Godot reports an error here, so a broken file
## that no suite opens is still found. Shaders are parsed only when a material uses them.
func _initialize() -> void:
	var seen := {"gd": 0, "gdshader": 0, "tscn": 0}
	var bad := 0
	var dirs := ["res://"]
	while not dirs.is_empty():
		var d: String = dirs.pop_back()
		for x in DirAccess.get_directories_at(d):
			if not x.begins_with(".") and x != "addons":
				dirs.append(d.path_join(x))
		for f in DirAccess.get_files_at(d):
			var kind := f.get_extension()
			if not seen.has(kind):
				continue
			seen[kind] += 1
			var r: Resource = load(d.path_join(f))
			if r == null or (r is GDScript and not r.can_instantiate()) or (r is PackedScene and not r.can_instantiate()):
				bad += 1
				print("FAIL ", d.path_join(f))
			elif r is Shader:
				var c := ColorRect.new()
				c.material = ShaderMaterial.new()
				c.material.shader = r
				root.add_child(c)
	await process_frame
	print("%s %d scripts, %d shaders and %d scenes load" % ["PASS" if bad == 0 else "FAIL", seen.gd, seen.gdshader, seen.tscn])
	quit(1 if bad > 0 else 0)
