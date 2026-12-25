extends RefCounted
# Notes from the phone while the player is away. Only when the player has asked for them, two a day at most and hours
# apart, never at night and never about an animal in trouble. The phone keeps the plan itself: no server is involved.
const Lang = preload("res://domain/lang.gd")
const Farm = preload("res://domain/farm.gd")
const Goods = preload("res://domain/goods.gd")
const Levels = preload("res://domain/levels.gd")
const Ground = preload("res://domain/ground_data.gd")
const Life = preload("res://domain/life_data.gd")
const FROM = 9
const TO = 20
const MOST = 2
const GAP = 5 * 3600
# Time to put the phone down first.
const SOON = 1800
# Days away before a quiet hello. After the last one the phone stays silent until the player comes back.
const HELLO = [1, 3, 7, 14]


# What to say and when: [{at, title, text}], earliest first. zone: seconds east of UTC. past: when earlier notes went off.
static func plan(s: Dictionary, now: int, zone: int, past: Array, names: Callable) -> Array:
	if s.is_empty():
		return []
	# Only what is still ahead. The nicest first, then the soonest.
	var ahead := news(s, names).filter(func(n): return n[0] >= now + SOON and n[0] < now + HELLO[-1] * 86400)
	ahead.sort_custom(func(a, b): return a[1] > b[1] if a[1] != b[1] else a[0] < b[0])
	var out: Array = []
	var taken := past.duplicate()
	var told := {}
	for n: Array in ahead:
		var at := calm(n[0], zone)
		if told.has(n[2]) or !room(at, zone, taken):
			continue
		told[n[2]] = true
		taken.append(at)
		out.append({"at": at, "title": Lang.at(n[3]), "text": Lang.at(n[4]) % n[5]})
	# On days without news: a hello at the hour the player was here last, further and further apart.
	var home: Array = s.get("residents", []).filter(func(c): return int(c.step) >= 9 and !c.get("partner", false))
	var hello := [
		[["Nye oppgaver", "New tasks"], ["Dagens oppgaver ligger klare på øya.%s", "Today’s tasks are ready on the island.%s"], ""],
		[["Alt står bra til", "All is well"], ["Daria har sett til alle dyrene. Stikk innom når du vil.%s", "Daria has looked after all the animals. Drop by whenever you like.%s"], ""],
		[["Hilsen fra øya", "Hello from the island"], ["%s og de andre har det fint på øya.", "%s and the others are doing well on the island."], names.call(int(home[0].caseNo)) if home.size() > 1 else ""],
		[["Alltid velkommen", "Always welcome"], ["Øya er her når du har lyst på en tur.%s", "The island is here whenever you feel like a visit.%s"], ""]
	]
	var hour := clampi(posmod(now + zone, 86400), (FROM + 1) * 3600, (TO - 1) * 3600)
	for i in HELLO.size():
		var at: int = (day(now, zone) + HELLO[i]) * 86400 + hour - zone
		var h: Array = hello[i]
		if i == 0:
			# New tasks come at midnight UTC, which is in the evening some places.
			at = calm(maxi(at, day(now, 0) * 86400 + 86400), zone)
			if !s.has("today"):
				continue
		elif i == 2 and h[2] == "":
			h = hello[1]
		if out.any(func(n): return day(n.at, zone) == day(at, zone)) or !room(at, zone, taken):
			continue
		taken.append(at)
		out.append({"at": at, "title": Lang.at(h[0]), "text": Lang.at(h[1]) % h[2]})
	out.sort_custom(func(a, b): return a.at < b.at)
	return out


# Everything the shelter knows will happen: when, how nice it is to hear, what it is about (told once), title, text and
# the name in the text.
static func news(s: Dictionary, names: Callable) -> Array:
	var all: Array = []
	for j: Dictionary in s.get("jobs", []):
		all.append([int(j.end), 5, "build", ["Klart til innflytting", "Ready to move in"], ["Bygget «%s» er ferdig!", "“%s” is finished!"], Lang.of(Levels.ALL[int(j.id) - 1])])
	for j: Dictionary in s.get("sites", []):
		all.append([int(j.end), 2, "build", ["Ferdig bygget", "All built"], ["Bygget «%s» er ferdig!", "“%s” is finished!"], Lang.of(Ground.CATALOG[j.k])])
	for c: Dictionary in s.get("residents", []):
		if int(c.step) == 9:
			all.append([int(c.until), 4, "settled", ["Klar for lek", "Ready to play"], ["%s har funnet seg til rette og er klar for lek.", "%s has settled in and is ready to play."], names.call(int(c.caseNo))])
	for r: Dictionary in s.get("album", []):
		if !r.get("read", false) and r.get("kind", "") != "memory":
			all.append([int(r.send), 3, "post", ["Post til deg", "You have mail"], ["Et postkort fra %s er kommet.", "A postcard from %s has arrived."], names.call(int(r.index))])
	for x: Dictionary in s.get("nests", []):
		if x.has("pups"):
			all.append([int(x.out), 4, "small", ["Store nok nå", "Big enough now"], ["De små hos %s er store nok til å flytte inn.", "The little ones with %s are big enough to move in."], x.mom.name if x.mom.name != "" else Lang.at(["mor", "their mother"])])
		else:
			all.append([int(x.due), 5, "small", ["Små poter", "Tiny paws"], ["Små poter er kommet hos %s!", "Tiny paws have arrived with %s!"], x.mom.name if x.mom.name != "" else Lang.at(["den nye moren", "the new mother"])])
	if s.has("trip"):
		all.append([int(s.trip.end), 5, "friend", ["En ny venn", "A new friend"], ["Redningsbilen er tilbake med en ny venn.%s", "The rescue van is back with a new friend.%s"], ""])
	elif s.get("places", {}).get("open", false) and int(s.get("pier", {}).get("n", 1)) < 1:
		all.append([int(s.pier.at), 4, "friend", ["En ny venn", "A new friend"], ["Det sitter noen på brygga og venter på deg.%s", "Someone is sitting on the pier, waiting for you.%s"], ""])
	var fest: Dictionary = s.get("fest", {})
	if Life.FEASTS.has(fest.get("next", "")):
		all.append([int(fest.at), 5, "feast", ["Fest på øya", "The island is celebrating"], ["På øya nå: %s. Det ligger en gave til deg.", "On the island now: %s. There is a gift for you."], Lang.of(Life.FEASTS[fest.next])])
	var f: Dictionary = s.get("farm", {})
	if f.has("ferry") and int(f.ferry.leave) == 0:
		all.append([int(f.ferry.at), 2, "ferry", ["Ferja er her", "The ferry is here"], ["Fjordferja er tilbake ved kaia.%s", "The fjord ferry is back at the quay.%s"], ""])
	for k: String in f.get("posts", {}):
		var q: Array = f.posts[k].get("q", [])
		if !q.is_empty():
			all.append([int(q[-1].end), 1, "work", ["Alt er ferdig", "All done"], ["%s er ferdig med alt i køen.", "%s: everything in line is finished."], Farm.title(k)])
		if f.posts[k].has("up"):
			all.append([int(f.posts[k].up), 3, "star", ["En ny stjerne", "A new star"], ["%s har fått en ny stjerne!", "%s has earned a new star!"], Farm.title(k)])
	var ripe := 0
	for b in f.get("beds", []):
		if b is Dictionary:
			ripe = maxi(ripe, int(b.end))
	if ripe:
		all.append([ripe, 1, "garden", ["Tid for å høste", "Time to harvest"], ["Alt i hagen er klart til høsting.%s", "Everything in the garden is ready to pick.%s"], ""])
	return all


static func room(at: int, zone: int, taken: Array) -> bool:
	return taken.filter(func(t): return day(t, zone) == day(at, zone)).size() < MOST and !taken.any(func(t): return absi(t - at) < GAP)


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


# The player said yes here, but the phone itself says no.
static func blocked() -> bool:
	if OS.get_name() == "Android":
		var java: Variant = native()
		return java and !java.allowed(Engine.get_singleton("AndroidRuntime").getApplicationContext())
	return OS.get_name() == "iOS" and FileAccess.file_exists("user://reminder.ok") and FileAccess.get_file_as_string("user://reminder.ok") == "no"


# Hands the plan to the phone. It takes the place of the old one, and notes already on the screen are cleared away.
# ahead: how many seconds the phone's own clock is before the server's.
static func send(notes: Array, on: bool, ahead := 0) -> void:
	var list := notes.map(func(n): return {"at": int(n.at) + ahead, "title": n.title, "text": n.text}) if on else []
	if OS.get_name() == "Android":
		var java: Variant = native()
		if java:
			java.plan(Engine.get_singleton("AndroidRuntime").getApplicationContext(), JSON.stringify(list), Lang.at(["Påminnelser", "Reminders"]))
	elif OS.get_name() == "iOS":
		# The native side watches this folder. The file is written beside it and moved in, so it is never read half done.
		var file := FileAccess.open("user://reminder.new", FileAccess.WRITE)
		if file:
			file.store_string(JSON.stringify({"on": on, "notes": list, "made": Time.get_unix_time_from_system()}))
			file.close()
			DirAccess.rename_absolute("user://reminder.new", "user://reminder.json")
