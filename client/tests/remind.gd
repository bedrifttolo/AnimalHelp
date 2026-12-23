extends SceneTree
# Reminders: opt-in rules checked over a whole month, hour by hour, in several time zones.
const R = preload("res://domain/reminders.gd")
const NAMES := ["Tilly", "Basil", "Pip"]


func _initialize() -> void:
	var name := func(i: int) -> String: return NAMES[i % 3]
	var t0 := 1766000000
	var seen := {}
	for zone in [0, 3600, 7200, -28800, 20700]:
		var sent := 0
		var days := {}
		var planned := 0
		for hour in 24 * 30:
			var now: int = t0 + hour * 3600
			# What was planned has gone off by now. The player only looks in now and then.
			if planned and planned <= now:
				ok(!days.has(R.day(planned, zone)), "two in one day")
				days[R.day(planned, zone)] = true
				sent = planned
				planned = 0
			if hour % 4 == 1:
				continue
			var s := {
				"jobs": [{"id": 5, "end": now + 5400}] if hour % 5 == 0 else [],
				"residents": [{"step": 9, "until": now + 7000, "caseNo": 4}, {"step": 10, "caseNo": 5}] if hour % 3 == 0 else [],
				"album": [{"read": false, "send": now + 9000, "index": 1, "kind": "memory"}, {"read": false, "send": now - 5, "index": 2}],
				"farm": {"beds": [0, {"g": "oats", "end": now + 2400}], "posts": {"pot": {"q": [{"g": "mash", "end": now + 3000}]}, "net": {"next": 1}}, "ferry": {"leave": 0, "at": now + 4000}} if hour % 7 else {}
			}
			R.Lang.use(["en", "nb", "pl"][hour % 3])
			var p: Dictionary = R.plan(s, now, zone, sent, name)
			if p.is_empty():
				continue
			var local := posmod(int(p.at) + zone, 86400) / 3600
			ok(local >= 9 and local <= 20, "quiet hours %d" % local)
			ok(p.at >= now + 1800, "too soon")
			ok(p.text != "" and !("%" in p.text), "words")
			seen[p.text] = true
			planned = p.at
		ok(days.size() > 20, "%d days" % days.size())
	ok(R.plan({}, t0, 0, 0, name).is_empty(), "nothing to say")
	ok(R.plan({"farm": {"beds": [{"end": t0 + 60}]}}, t0, 0, 0, name).is_empty(), "never for the next minutes")
	print("PASS reminders • one a day, 9 to 20, ", seen.size(), " texts: ", ", ".join(seen.keys().slice(0, 4)))
	quit()


func ok(yes: bool, what: String) -> void:
	if !yes:
		printerr("ERROR: reminders ", what)
		quit(1)
