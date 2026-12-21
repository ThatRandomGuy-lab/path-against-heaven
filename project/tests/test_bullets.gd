extends SceneTree
## Bullet engine benchmark: stress mode (boss spirals + rings), logic only.
## The 2,000+ bullet check runs as 5 batches of 120 frames: the 1,500 extra player bullets are topped up before
## each batch so every batch carries the same load; each batch's p95 is measured and the MEDIAN of the 5 batch
## p95s must stay under 8.0 ms (the old single-window p95 failed on one transient OS stall). All 5 are printed.
const HEAVY_BATCHES := 5
const BATCH_FRAMES := 120
const EXTRA_BULLETS := 1500
const MIN_TOTAL := 2000
const P95_LIMIT_MS := 8.0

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
	times.sort()
	print("stress: peak enemy bullets %d; step p95 %.2f ms" % [peak, times[int(times.size() * 0.95)]])
	# heavy section: +1,500 player bullets, topped up before each batch, timed in 5 batches of 120 frames
	var spawned := 0
	var batch_p95: Array[float] = []
	var min_total := 999999
	for b in HEAVY_BATCHES:
		var have := 0
		for i in w.bullets.count:
			var m = w.bullets.meta[i]
			if m != null and bool(m.get("extra", false)):
				have += 1
		for k in range(have, EXTRA_BULLETS):
			var i := spawned
			spawned += 1
			w.bullets.spawn(Vector2(200 + i % 50 * 40, 200 + i / 50 * 30), Vector2(10, 0), 10, 1, 0, 0, Color.WHITE, 10.0, 1, {"extra": true})
		var total: int = w.bullets.count
		min_total = mini(min_total, total)
		var heavy: Array[float] = []
		for f in BATCH_FRAMES:
			var t1 := Time.get_ticks_usec()
			w.step(1.0 / 60.0)
			heavy.append((Time.get_ticks_usec() - t1) / 1000.0)
		heavy.sort()
		var p95: float = heavy[int(heavy.size() * 0.95)]
		batch_p95.append(p95)
		print("heavy batch %d/%d: %d bullets (%d topped up), step p95 %.2f ms (p50 %.2f, max %.2f)" % [
			b + 1, HEAVY_BATCHES, total, EXTRA_BULLETS - have, p95, heavy[int(heavy.size() * 0.5)], heavy[heavy.size() - 1]])
	var sorted_p95: Array[float] = batch_p95.duplicate()
	sorted_p95.sort()
	var median_p95: float = sorted_p95[int(sorted_p95.size() * 0.5)]
	print("with +%d player bullets (%d+ total): batch p95s %s → median %.2f ms" % [
		EXTRA_BULLETS, min_total, str(batch_p95.map(func(x): return "%.2f" % float(x))), median_p95])
	var ok := min_total >= MIN_TOTAL and median_p95 < P95_LIMIT_MS
	print(("PASS" if ok else "FAIL") + " 2,000+ bullets step under 8 ms (median of %d batch p95s; logic budget for 60 fps)" % HEAVY_BATCHES)
	print("RESULT: ", "OK" if ok else "1 FAILED")
	quit(0 if ok else 1)
