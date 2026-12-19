extends SceneTree
## M0.8: monthly world tick benchmark (target < 50 ms on a mid-range phone).

func _initialize() -> void:
	var sim := WorldSim.new()
	var t0 := Time.get_ticks_usec()
	sim.setup(300, 3000)
	var setup_ms := (Time.get_ticks_usec() - t0) / 1000.0
	var times: Array[float] = []
	for m in 120:  # 10 years
		var s := Time.get_ticks_usec()
		sim.tick_month()
		times.append((Time.get_ticks_usec() - s) / 1000.0)
	times.sort()
	var avg := 0.0
	for t in times: avg += t
	avg /= times.size()
	print("setup ms: %.1f" % setup_ms)
	print("tick ms avg %.2f  p95 %.2f  max %.2f" % [avg, times[int(times.size() * 0.95)], times[-1]])
	print("after 10y: deaths %d, culls %d" % [sim.deaths, sim.culls])
	var ok := times[int(times.size() * 0.95)] < 50.0
	print(("PASS" if ok else "FAIL") + " desktop p95 tick < 50 ms")
	print("RESULT: ", "OK" if ok else "1 FAILED")
	quit(0 if ok else 1)
