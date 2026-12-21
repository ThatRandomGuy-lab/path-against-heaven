extends SceneTree
## TEMP PROBE (delete after tuning): tier + start stats using tests/balance_bot.gd.
const Bot = preload("res://tests/balance_bot.gd")

func _initialize() -> void:
	var t0 := Time.get_ticks_msec()
	var rounds := int(OS.get_environment("ROUNDS")) if OS.get_environment("ROUNDS") != "" else 5
	var plain := OS.get_environment("PLAIN") != ""
	var vmed := {}
	for tkey in Bot.TIERS:
		var mins := []
		var ages := []
		var yrs := []
		for si in Bot.STARTS.size():
			for q in rounds:
				var r := Bot.live(Bot.STARTS[si], 7000 + si * 100 + q * 17, Bot.TIER_ROOTS[tkey], plain)
				mins.append(r.minutes)
				ages.append(r.age)
				yrs.append(r.qc_years)
		vmed[tkey] = Bot.median(mins)
		print("%-19s med %.1f mean %.1f age %.1f yrs %.1f" % [tkey, vmed[tkey], _mean(mins), Bot.median(ages), Bot.median(yrs)])
	print("RATIO %.2f | k %s chunk %s skipfar %s rest %s plain %s | %d ms" % [
		float(vmed["Pseudo five"]) / float(vmed["Heavenly single"]), str(Cultivation.REALM_GAIN), str(Bot.CHUNK_YEARS), str(Bot.SKIP_FAR_HUNTS), str(Bot.REST_WHEN_INJURED), str(plain), Time.get_ticks_msec() - t0])
	if OS.get_environment("STARTS") != "":
		for st in Bot.STARTS:
			var mins := []
			var ages := []
			var yrs := []
			var fe := 0
			for k in 20:
				var r := Bot.live(st, 1000 + k * 37)
				if r.fe:
					fe += 1
					mins.append(r.minutes)
					ages.append(r.age)
					yrs.append(r.qc_years)
			print("START %-8s fe %d/20 med %.1f mean %.1f age %.1f yrs %.1f" % [st, fe, Bot.median(mins), _mean(mins), Bot.median(ages), Bot.median(yrs)])
	quit(0)

func _mean(a: Array) -> float:
	var t := 0.0
	for x in a:
		t += float(x)
	return t / maxf(1.0, float(a.size()))
