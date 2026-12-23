extends RefCounted
# At most one friendly note a day, only when the player has asked for it, never at night and never about an animal in trouble.
const Lang = preload("res://domain/lang.gd")
const Farm = preload("res://domain/farm.gd")
const Goods = preload("res://domain/goods.gd")
const Levels = preload("res://domain/levels.gd")
const FROM = 9
const TO = 20
const TITLE = ["Paw Rescue", "Paw Rescue"]


# {at, text} or {}. zone: seconds east of UTC. sent: when the last planned note was due.
static func plan(s: Dictionary, now: int, zone: int, sent: int, names: Callable) -> Dictionary:
	var news: Array = []
	for j: Dictionary in s.get("jobs", []):
		news.append([int(j.end), 5, ["Bygget «%s» er ferdig!", "“%s” is finished!"], Lang.of(Levels.ALL[int(j.id) - 1])])
	for c: Dictionary in s.get("residents", []):
		if int(c.step) == 9:
			news.append([int(c.until), 4, ["%s har funnet seg til rette og er klar for lek.", "%s has settled in and is ready to play."], names.call(int(c.caseNo))])
	for r: Dictionary in s.get("album", []):
		if !r.get("read", false) and r.get("kind", "") != "memory":
			news.append([int(r.send), 3, ["Et postkort fra %s er kommet.", "A postcard from %s has arrived."], names.call(int(r.index))])
	for x: Dictionary in s.get("nests", []):
		if x.has("pups"):
			news.append([int(x.out), 4, ["De små hos %s er store nok til å flytte inn.", "The little ones with %s are big enough to move in."], x.mom.name if x.mom.name != "" else Lang.at(["mor", "their mother"])])
		else:
			news.append([int(x.due), 5, ["Små poter er på vei hos %s!", "Tiny paws have arrived with %s!"], x.mom.name if x.mom.name != "" else Lang.at(["den nye moren", "the new mother"])])
	if s.has("trip"):
		news.append([int(s.trip.end), 5, ["Redningsbilen er tilbake med en ny venn.%s", "The rescue van is back with a new friend.%s"], ""])
	elif s.get("places", {}).get("open", false) and int(s.get("pier", {}).get("n", 1)) < 1:
		news.append([int(s.pier.at), 4, ["Det sitter noen på brygga og venter på deg.%s", "Someone is sitting on the pier, waiting for you.%s"], ""])
	var f: Dictionary = s.get("farm", {})
	if f.has("ferry") and int(f.ferry.leave) == 0:
		news.append([int(f.ferry.at), 2, ["Fjordferja er tilbake ved kaia.%s", "The fjord ferry is back at the quay.%s"], ""])
	for k: String in f.get("posts", {}):
		var q: Array = f.posts[k].get("q", [])
		if !q.is_empty():
			news.append([int(q[-1].end), 1, ["%s er ferdig med alt i køen.", "%s: everything in line is finished."], Farm.title(k)])
		if f.posts[k].has("up"):
			news.append([int(f.posts[k].up), 3, ["%s har fått en ny stjerne!", "%s has earned a new star!"], Farm.title(k)])
	var ripe := 0
	for b in f.get("beds", []):
		if b is Dictionary:
			ripe = maxi(ripe, int(b.end))
	if ripe:
		news.append([ripe, 1, ["Alt i hagen er klart til høsting.%s", "Everything in the garden is ready to pick.%s"], ""])
	# Only things that are still ahead, with time to put the phone down first.
	news = news.filter(func(n): return n[0] >= now + 1800)
	if news.is_empty():
		return {}
	news.sort_custom(func(a, b): return a[1] > b[1] if a[1] != b[1] else a[0] < b[0])
	var at := calm(int(news[0][0]), zone)
	if sent and sent <= now and day(sent, zone) == day(at, zone):
		at = calm((day(at, zone) + 1) * 86400 - zone, zone)
	return {"at": at, "text": Lang.at(news[0][2]) % news[0][3], "title": Lang.at(TITLE)}


static func day(t: int, zone: int) -> int:
	return floori((t + zone) / 86400.0)


# Quiet hours: evenings and nights wait until the morning.
static func calm(t: int, zone: int) -> int:
	var hour := posmod(t + zone, 86400) / 3600.0
	if hour < FROM:
		return day(t, zone) * 86400 + FROM * 3600 - zone
	return t if hour < TO else (day(t, zone) + 1) * 86400 + FROM * 3600 - zone


static func native() -> Variant:
	if OS.get_name() == "Android":
		return JavaClassWrapper.wrap("no.potehavn.harbor.Reminders")
	return OS.get_name() == "iOS"


# Hands the plan to the phone. An empty plan removes what was there.
static func send(p: Dictionary, on: bool) -> void:
	if OS.get_name() == "Android":
		var java: Variant = native()
		if java:
			java.plan(Engine.get_singleton("AndroidRuntime").getApplicationContext(), p.get("title", ""), p.get("text", "") if on else "", str(p.get("at", 0)))
	elif OS.get_name() == "iOS":
		# The native side watches this folder. A new file is what wakes it.
		DirAccess.remove_absolute("user://reminder.json")
		var file := FileAccess.open("user://reminder.json", FileAccess.WRITE)
		if file:
			var out := p.duplicate()
			out.on = on
			out.at = int(p.get("at", 0))
			file.store_string(JSON.stringify(out))
