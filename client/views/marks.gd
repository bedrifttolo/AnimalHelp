extends Control
# Bubbles over whatever is ready or wanted. They keep the same size at every zoom and can be tapped.
const Lang = preload("res://domain/lang.gd")
const Look = preload("res://views/theme.gd")
const Farm = preload("res://domain/farm.gd")
const Ground = preload("res://domain/ground.gd")
const Goods = preload("res://domain/goods.gd")
const Life = preload("res://domain/life.gd")
const MOST = 10
const TOOL = {"cuddle": "u_heart", "play": "u_play"}
var game: Node
var list: Array = []
var clock := 0.0
var arrow := Vector3.INF
var arrow_time := 0.0
var bubble := Look.Sheet.new().add(Color(.1, .06, .02, .25), 20, Vector4(0, 3, 0, 0)).add(Look.RIM, 20).add(Color("fffaf0"), 18, Vector4(2, 2, 2, 2))
var ready_ := Look.Sheet.new().add(Color(.1, .06, .02, .25), 20, Vector4(0, 3, 0, 0)).add(Look.RIM, 20).add(Color("ffdc6b"), 18, Vector4(2, 2, 2, 2))
var strip := Look.plate(Color("fff4d8"), 10, 4, 0)


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)


# at: world position or an animal's number. picture, tap key, number, gold when something can be collected.
func note(at: Variant, picture: String, key: String, n := 0, gold := false, text := "") -> void:
	list.append({"at": at, "picture": picture, "key": key, "n": n, "gold": gold, "text": text})


# A golden arrow that shows the way for a few seconds.
func point(at: Vector3) -> void:
	arrow = at
	arrow_time = 7.0


func gather() -> void:
	list.clear()
	var s: Dictionary = game.s
	if s.is_empty() or !s.has("farm"):
		return
	var now: int = game.api.now()
	var f: Dictionary = s.farm
	var plan: Dictionary = game.ground_of(s)
	if game.picking_den >= 0:
		var c: Dictionary = game.resident(game.picking_den)
		if c.has("den"):
			note(Vector3(c.den[1], 2.9, c.den[2]), "u_cross", "release", 0, true, Lang.say("Frigi", "Release"))
		for i: int in game.available_homes(game.picking_den):
			var key := "d%d" % i
			note(Ground.middle(Ground.info(plan, key)) + Vector3.UP * 1.5, "u_paw", key, 0, true)
		return
	for k: String in f.posts:
		var post: Dictionary = f.posts[k]
		var at := Ground.middle(Ground.info(plan, "w_" + k)) + Vector3(0, 2.3, 0)
		if int(post.get("open", 0)) > now:
			note(at, "u_build", "w_" + k, 0, false, Look.clock(int(post.open) - now, game.en))
		elif post.has("next"):
			if int(post.next) <= now:
				note(at, "g_" + Goods.POSTS[k].gives, "w_" + k, Farm.gives(k, post), true)
		else:
			var done := Farm.finished(post, now)
			if !done.is_empty():
				note(at, "g_" + done[0].g, "w_" + k, done.size(), true)
		if post.has("up") and (list.is_empty() or list[-1].get("key", "") != "w_" + k):
			note(at, "u_star", "w_" + k, 0, false, Look.clock(int(post.up) - now, game.en))
	var sendable: int = f.tickets.filter(func(t): return t.has("want") and Farm.enough(s, t.want)).size()
	if sendable:
		note(Ground.middle(Ground.info(plan, "w_orders")) + Vector3(0, 2.4, 0), "u_check", "w_orders", sendable, true)
	if Farm.room_left(s) < 3:
		note(Ground.middle(Ground.info(plan, "w_barn")) + Vector3(0, 3.1, 0), "u_basket", "w_barn", 0, false, "!")
	for g: Dictionary in f.guests:
		note("guest:%d" % int(g.no), "g_" + g.want[0], "guest:%d" % int(g.no), int(g.want[1]), Farm.enough(s, [g.want]))
	if f.has("ferry") and int(f.ferry.leave) > now:
		var open: Array = f.ferry.crates.filter(func(c): return !c.done)
		var some: int = open.filter(func(c): return Farm.have(s, c.g) >= int(c.n)).size()
		note(Vector3(4.6, 1.9, 11.4), "u_check" if open.is_empty() else "u_ferry", "ferry", some, some > 0 or open.is_empty())
	if s.get("places", {}).get("open", false) and int(s.get("pier", {}).get("n", 1)):
		note(Vector3(-.1, 1.7, 11.75), "u_paw", "pier", int(s.get("pier", {}).get("n", 1)) if int(s.get("pier", {}).get("n", 1)) > 1 else 0, true)
	for job: Dictionary in s.get("jobs", []):
		if int(job.start) <= now:
			note(game.village.slot(int(job.id)) + Vector3(0, 2.7, 0), "u_build", str(int(job.id)) if int(job.id) else "h0", 0, false, Look.clock(int(job.end) - now, game.en))
	for j: Dictionary in s.get("sites", []):
		if int(j.end) > now:
			var free: bool = int(j.free) == 1 or game.free_rush()
			var size: Vector2i = Ground.size_of(j.k) if Ground.Data.CATALOG.has(j.k) else Vector2i.ONE
			note(Vector3(float(j.x) + size.x / 2.0, 1.9, float(j.z) + size.y / 2.0), "u_bolt" if free else "u_build", "site:%d:%d" % [int(j.x), int(j.z)], 0, free, Lang.say("GRATIS", "FREE") if free else Look.clock(int(j.end) - now, game.en))
	for k: String in s.get("bowls", {}):
		if plan.spots.has(k) and int(s.bowls[k].n) <= 0:
			note(Ground.middle(Ground.info(plan, k)) + Vector3(0, .7, 0), "u_hungry" if s.bowls[k].k == "food" else "u_thirst", k, 0, false, "!")
	if s.has("family"):
		note(game.work.BENCH[0] + Vector3(-.4, 2.0, 0), "u_family", "family", s.family.picks.size(), true)
	if s.has("event"):
		var e: Dictionary = Life.event(s.event.id)
		for i in game.work.sights.size():
			if e.how.begins_with("tap"):
				note(game.work.sights[i].at + Vector3(0, 1.15, 0), "u_paw" if e.id == "escape" else "u_event", "catch:%d" % i, 0, true)
			else:
				note(game.work.sights[i].at + Vector3(0, 1.2, 0), "u_event", "event", 0, true)
	var ill := int(s.get("clinic", {}).get("hurt", {}).get("who", -1))
	# Somebody who is hurt shows that, and not what it has dug up.
	if s.has("find") and int(s.find.who) != ill:
		note(int(s.find.who), "u_gift", "dig", 0, true)
	for x: Dictionary in s.get("nests", []):
		if x.has("pups") and (!x.get("seen", false) or int(x.out) <= now):
			note("nest:%d" % int(x.no), "u_heart", "nest", x.pups.size(), true)
	for offer: Dictionary in s.get("offers", []):
		var at: Vector3 = game.village.slot(int(offer.id)) + Vector3(0, 3.0, 0)
		if !list.any(func(m): return m.key == "task:%d" % int(offer.id)):
			note(at, "u_play", "task:%d" % int(offer.id), 0, true)
	# The ones that matter most. A full yard would otherwise be nothing but bubbles; the list of animals has them all.
	var pets: Array = []
	for c: Dictionary in s.get("residents", []):
		if c.get("partner", false):
			continue
		var id := int(c.caseNo)
		if s.has("find") and int(s.find.who) == id and id != ill:
			continue
		var asks: Array = c.get("asks", [])
		if game.waiting(c) and int(c.step) != 10 and id != ill:
			pets.append([2, [id, "u_book", "pet:%d" % id, 0, true, "!"]])
		elif !asks.is_empty() and asks[0] not in ["zoom", "extra"]:
			var urgent: bool = asks[0] in ["thirsty", "hungry", "hurt"]
			pets.append([-1 if asks[0] == "hurt" else 0 if urgent else 3, [id, Life.ASKS[asks[0]][0], "pet:%d" % id, 0, false, "!" if urgent else ""]])
		elif c.has("wish") and int(c.wish.at) <= now:
			var w: Dictionary = c.wish
			var ok: bool = w.g == "" or Farm.have(s, w.g) > 0
			pets.append([1 if ok else 4, [id, "g_" + w.g if w.g != "" else TOOL[w.k], "pet:%d" % id, 0, ok]])
		elif !asks.is_empty():
			pets.append([5, [id, Life.ASKS[asks[0]][0], "pet:%d" % id]])
	pets.sort_custom(func(a, b): return a[0] < b[0] if a[0] != b[0] else a[1][0] < b[1][0])
	for p: Array in pets.slice(0, MOST):
		callv("note", p[1])


func where(m: Dictionary) -> Vector2:
	var at := Vector3.INF
	if m.at is int:
		at = game.residents.find(m.at)
		at = at + Vector3(0, 1.2, 0) if at != Vector3.INF else at
	elif m.at is String and m.at.begins_with("nest:"):
		at = game.residents.nest_at(int(m.at.get_slice(":", 1)))
		at = at + Vector3(0, .8, 0) if at != Vector3.INF else at
	elif m.at is String:
		at = game.work.guest_head(int(m.at.get_slice(":", 1)))
	else:
		at = m.at
	return Vector2.INF if at == Vector3.INF else game.camera.unproject_position(at)


func pick(at: Vector2) -> String:
	for i in range(list.size() - 1, -1, -1):
		if game.zoom > 30 and !list[i].gold:
			continue
		var spot := where(list[i])
		if spot != Vector2.INF and (spot - Vector2(0, 26)).distance_squared_to(at) < 784:
			return list[i].key
	return ""


func _process(dt: float) -> void:
	if visible and is_visible_in_tree():
		clock += dt
		arrow_time = maxf(0, arrow_time - dt)
		queue_redraw()


# Small letters that rise from whoever is asleep.
func dreams() -> void:
	for pet: Dictionary in game.residents.pets:
		if !game.residents.asleep(pet) or !pet.path.is_empty():
			continue
		var p: Vector2 = game.camera.unproject_position(pet.node.position + Vector3(0, .75, 0))
		for i in 3:
			var u := (i + .5) / 3.0 if game.reduced else fposmod(clock * .32 + i / 3.0 + pet.id * .13, 1.0)
			var at := p + Vector2(24 + sin(u * 5) * 5, -u * 34)
			var big := int(12 + u * 9)
			var a := minf(1, minf(u * 5, (1 - u) * 3))
			draw_string_outline(Look.TITLE, at, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, big, 5, Color(.27, .33, .5, a * .8))
			draw_string(Look.TITLE, at, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, big, Color(1, 1, 1, a))


func _draw() -> void:
	# Far out only what can be collected is shown, so the island stays readable.
	var far: bool = game.zoom > 30
	if !far:
		dreams()
	var small := clampf(1.18 - game.zoom * .012, .62, 1.0)
	for i in list.size():
		var m: Dictionary = list[i]
		if far and !m.gold:
			continue
		var p := where(m)
		if p == Vector2.INF or !Rect2(-40, -10, size.x + 80, size.y + 60).has_point(p):
			continue
		var up := 0.0 if game.reduced else absf(sin(clock * 2.6 + i * .7)) * (7.0 if m.gold else 2.5)
		var r := 21.0 * small
		var c := p - Vector2(0, r + 9 + up)
		var skin: StyleBox = ready_ if m.gold else bubble
		draw_colored_polygon(PackedVector2Array([c + Vector2(-8, r - 5), c + Vector2(8, r - 5), c + Vector2(0, r + 9)]), Look.RIM)
		draw_style_box(skin, Rect2(c - Vector2(r, r), Vector2(r, r) * 2))
		draw_colored_polygon(
			PackedVector2Array([c + Vector2(-5, r - 4), c + Vector2(5, r - 4), c + Vector2(0, r + 5)]),
			Color("ffdc6b") if m.gold else Color("fffaf0")
		)
		var k := r * .84
		draw_texture_rect(Look.icon(m.picture), Rect2(c - Vector2(k, k), Vector2(k, k) * 2), false)
		var t: String = m.text if m.text != "" else str(m.n) if m.n > 1 else ""
		if t == "!":
			draw_circle(c + Vector2(r - 3, -r + 4), 9, Look.RIM)
			draw_circle(c + Vector2(r - 3, -r + 4), 7.5, Look.RED)
			draw_string(Look.TITLE, c + Vector2(r - 6, -r + 9), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
		elif t != "":
			var font := get_theme_default_font()
			var wide := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 12
			var tag := Rect2(c.x - wide / 2 + (0.0 if m.text != "" else r - 4), c.y + r - 14, wide, 18)
			draw_style_box(strip, tag)
			draw_string(font, tag.position + Vector2(6, 14), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Look.INK)
	if arrow_time > 0:
		var p: Vector2 = game.camera.unproject_position(arrow) - Vector2(0, 20 if game.reduced else 20 + absf(sin(clock * 5)) * 16)
		for shape: Array in [[1.22, Look.RIM], [1.0, Look.GOLD]]:
			var k: float = shape[0]
			var points := PackedVector2Array()
			for v: Vector2 in [Vector2(-9, -44), Vector2(9, -44), Vector2(9, -20), Vector2(24, -20), Vector2(0, 6), Vector2(-24, -20), Vector2(-9, -20)]:
				points.append(p + Vector2(0, -20) + (v + Vector2(0, 20)) * k)
			draw_colored_polygon(points, shape[1])
