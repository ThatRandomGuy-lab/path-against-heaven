extends SceneTree
## M1b.2c 2.10a: Qi Condensation lives with the stage 2 content (DESIGN/15 §11). The balance bot
## (tests/balance_bot.gd) lives 20 lives per start three times on the same seeds: plain (hunt, seclude, shop),
## typical (each optional activity half the time) and full (always). It prints the medians and flags the
## extremes of §11 2.10b as INFO (they are for the lead and the user to judge, not failures). Minutes are judged
## on typical; stones left and source share on typical and full.
## Faster in parts (every life has its own seed, so the result is the same): run once per home with PART=<home> and
## PARTS=<folder>, at the same time, then once with PARTS=<folder> alone: it reads the parts and prints the report.
const Bot = preload("res://tests/balance_bot.gd")
const PROFILES := ["plain", "typical", "full"]
## Content every full run should reach. Not listed: the Blood Altar (Foundation only) and raid missions (dark path).
const CONTENT := ["mission_herbs", "mission_water", "mission_sutra", "mission_flag", "mission_letter", "allowance",
	"mission_hunt", "mission_gather", "mission_escort", "exchange",
	"promotion_exam", "entrance_exam", "joined_a_sect", "realm_ancient_shrine", "realm_fallen_abode",
	"bounty_red_silk", "bounty_hu", "tavern", "event_travel", "event_enter", "event_rest", "event_seclusion", "event_tavern"]
var fails := 0

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func _initialize() -> void:
	var rt = load("res://addons/inkgd/ink_runtime.gd").new()
	root.add_child(rt)
	await process_frame
	var panel := EventPanel.new()
	panel.auto = true
	root.add_child(panel)
	await process_frame
	var t0 := Time.get_ticks_msec()
	var res := {}
	var stalls := []
	var same := true
	var part := OS.get_environment("PART")
	var parts := OS.get_environment("PARTS")
	if parts != "" and part == "":
		for start in Bot.STARTS:
			var f := FileAccess.open(parts.path_join(start + ".var"), FileAccess.READ)
			if f == null:
				check(false, "the part of %s is missing" % start)
				quit(1)
				return
			var d: Dictionary = f.get_var()
			res.merge(d.res)
			stalls.append_array(d.stalls)
			same = same and d.same
	for start in Bot.STARTS:
		if parts != "" and start != part:
			continue
		for profile in PROFILES:
			var rows := []
			for k in Bot.LIVES_PER_START:
				var seed_val := 1000 + k * 37
				var r := Bot.live(start, seed_val, {}, false, "" if profile == "plain" else profile, panel)
				if profile == "plain":
					if str(r) != str(Bot.live(start, seed_val)):
						same = false
					r["stalls"] = [] if r.fe or not r.alive else ["turn cap"]
				for st in r.stalls:
					stalls.append("%s %s %d: %s" % [start, profile, seed_val, st])
				rows.append(r)
				await process_frame   # frees the panel's old choice buttons
			res[start + " " + profile] = rows
	if part != "":
		var f := FileAccess.open(parts.path_join(part + ".var"), FileAccess.WRITE)
		f.store_var({"res": res, "stalls": stalls, "same": same})
		f.close()
		print("RESULT: OK (part %s, %.0f s)" % [part, (Time.get_ticks_msec() - t0) / 1000.0])
		quit()
		return
	_report(res)
	for st in stalls:
		print("INFO STALL ", st)
	check(same, "plain results are the same as live() without the profile")
	check(stalls.is_empty(), "no stalled lives (%d)" % stalls.size())
	var missing := CONTENT.filter(func(c): return not Bot.STARTS.any(func(s): return res[s + " full"].any(func(r): return r.played.has(c))))
	print("INFO content never played by the full profile: ", "none" if missing.is_empty() else ", ".join(missing))
	check(missing.is_empty(), "every content type is played at least once across the full lives")
	print("INFO run time %.0f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)

func _med(rows: Array, get_value: Callable) -> float:
	return Bot.median(rows.map(get_value))

func _line(label: String, res: Dictionary, profile: String, get_value: Callable, fmt := "%.0f") -> void:
	var cells := []
	for start in Bot.STARTS:
		cells.append("%10s" % (fmt % _med(res[start + " " + profile], get_value)))
	print("INFO   %-28s%s" % [label, "".join(cells)])

func _report(res: Dictionary) -> void:
	var head := "".join(Bot.STARTS.map(func(s): return "%10s" % s))
	for profile in PROFILES:
		var fe_rows := {}
		for start in Bot.STARTS:
			fe_rows[start + " " + profile] = res[start + " " + profile].filter(func(r): return r.fe)
		print("INFO == %s: medians over the lives that reached Foundation ==" % profile)
		print("INFO   %-28s%s" % ["", head])
		var reached := []
		var deaths := []
		for start in Bot.STARTS:
			reached.append("%10s" % ("%d/%d" % [fe_rows[start + " " + profile].size(), Bot.LIVES_PER_START]))
			deaths.append("%10d" % res[start + " " + profile].filter(func(r): return not r.alive).size())
		print("INFO   %-28s%s" % ["reached Foundation", "".join(reached)])
		print("INFO   %-28s%s" % ["deaths", "".join(deaths)])
		_line("play minutes", fe_rows, profile, func(r): return r.minutes, "%.1f")
		_line("Foundation age", fe_rows, profile, func(r): return r.age, "%.1f")
		_line("hunt fights (regular)", fe_rows, profile, func(r): return r.fights)
		if profile == "plain":
			_line("stones left", fe_rows, profile, func(r): return r.stones)
			continue
		_line("stones left", fe_rows, profile, func(r): return r.stones)
		_line("unsold materials (value)", fe_rows, profile, func(r): return r.unsold)
		for src in Bot.SOURCES:
			_line("earned: " + src, fe_rows, profile, func(r): return r.income[src])
		_line("stones spent on content", fe_rows, profile, func(r): return r.spent_content)
		_line("contribution earned", fe_rows, profile, func(r): return r.cp_earned)
		_line("contribution spent", fe_rows, profile, func(r): return r.cp_spent)
		for c in ["fight", "secl", "break", "trib", "misc", "content_roads", "content_hunts", "events", "event_fights", "dialogs"]:
			_line("minutes: " + c, fe_rows, profile, func(r): return r.cats[c], "%.1f")
		print("INFO   times played per life (mean over all 20 lives):")
		var kinds := {}
		for start in Bot.STARTS:
			for r in res[start + " " + profile]:
				for k in r.played:
					kinds[k] = true
		var names := kinds.keys()
		names.sort()
		for k in names:
			var cells := []
			for start in Bot.STARTS:
				var total := 0
				for r in res[start + " " + profile]:
					total += int(r.played.get(k, 0))
				cells.append("%10.2f" % (float(total) / Bot.LIVES_PER_START))
			print("INFO     %-26s%s" % [k, "".join(cells)])
	# ---- extremes (§11 2.10b)
	for start in Bot.STARTS:
		for profile in PROFILES:
			var rows: Array = res[start + " " + profile]
			var fe := rows.filter(func(r): return r.fe)
			var tag := "%s %s" % [start, profile]
			if fe.size() < 18:
				print("INFO EXTREME %s: only %d/20 lives reach Foundation" % [tag, fe.size()])
			var mins := _med(fe, func(r): return r.minutes)
			if profile != "full" and (mins < 20.0 or mins > 30.0):
				print("INFO EXTREME %s: median %.1f min is outside 20-30" % [tag, mins])
			var left := _med(fe, func(r): return r.stones)
			if left > 900.0:
				print("INFO EXTREME %s: median %.0f stones left at Foundation" % [tag, left])
			if profile == "plain":
				continue
			var sums := {}
			var total := 0.0
			for src in Bot.SOURCES:
				sums[src] = 0.0
				for r in fe:
					sums[src] += float(r.income[src])
				total += sums[src]
			var shares := []
			for src in Bot.SOURCES:
				var share: float = sums[src] / maxf(1.0, total)
				shares.append("%s %.0f%%" % [src, share * 100.0])
				if share > 0.6:
					print("INFO EXTREME %s: %s is %.0f%% of all stones" % [tag, src, share * 100.0])
			print("INFO share of all stones, %s: %s" % [tag, ", ".join(shares)])
