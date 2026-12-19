extends SceneTree
## Bullet engine benchmark: stress mode (boss spirals + rings), logic only.
func _initialize() -> void:
	var w := CombatWorld.new()
	root.add_child(w)
	w.setup("stress", {"headless": true, "seed": 3})
	var peak := 0
	var times: Array[float] = []
	for f in 900:   # 15 s at 60 fps
		var t0 := Time.get_ticks_usec()
		w.step(1.0 / 60.0)
		if f > 120:
			times.append((Time.get_ticks_usec() - t0) / 1000.0)
		peak = maxi(peak, w.bullets.count)
	# add extra player bullets to exceed 2,000
	for i in 1500:
		w.bullets.spawn(Vector2(200 + i % 50 * 40, 200 + i / 50 * 30), Vector2(10, 0), 10, 1, 0, 0, Color.WHITE, 10.0)
	var heavy: Array[float] = []
	for f in 120:
		var t1 := Time.get_ticks_usec()
		w.step(1.0 / 60.0)
		heavy.append((Time.get_ticks_usec() - t1) / 1000.0)
	times.sort(); heavy.sort()
	print("stress: peak enemy bullets %d; step p95 %.2f ms" % [peak, times[int(times.size() * 0.95)]])
	print("with +1500 player bullets (%d total): step p95 %.2f ms" % [w.bullets.count, heavy[int(heavy.size() * 0.95)]])
	var ok := w.bullets.count >= 2000 and heavy[int(heavy.size() * 0.95)] < 8.0
	print(("PASS" if ok else "FAIL") + " 2,000+ bullets step under 8 ms (logic budget for 60 fps)")
	print("RESULT: ", "OK" if ok else "1 FAILED")
	quit(0 if ok else 1)
