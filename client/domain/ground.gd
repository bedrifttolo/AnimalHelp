extends RefCounted
# The same rules as server/ground.ts, so a plan shows right away if it will be accepted.
# Keys: "h0".."h3" are the first houses, "2".."50" the level buildings, "d7" the eighth item,
# "f0".. the garden beds and "w_pot".. the workshops.
const Data = preload("res://domain/ground_data.gd")
const Goods = preload("res://domain/goods.gd")


static func tile(cell: Vector2i) -> String:
	var row := cell.y - int(Data.ORIGIN[1])
	var col := cell.x - int(Data.ORIGIN[0])
	if row < 0 or row >= Data.MAP.size() or col < 0 or col >= Data.MAP[row].length():
		return " "
	return Data.MAP[row][col]


static func areas(level: int) -> int:
	var open := 0
	for area: Array in Data.ZONES:
		if level >= int(area[0]):
			open += 1
	return open


static func start(level: int) -> Dictionary:
	var spots := {}
	for i in Data.HOMES.size():
		spots["h%d" % i] = Data.HOMES[i].duplicate()
	for id: String in Data.PLOTS:
		if int(id) not in Data.DOCKS and level >= zone_level(int(id)):
			spots[id] = Data.PLOTS[id].duplicate()
	for i in Data.BEDS.size():
		spots["f%d" % i] = [int(Data.BEDS[i][0]), int(Data.BEDS[i][1]), 0]
	for k: String in ["orders", "barn", "pot"]:
		spots["w_" + k] = [int(Data.STAND[k][0]), int(Data.STAND[k][1]), 0]
	var decor: Array = []
	for i in areas(level):
		decor.append_array(Data.SETS[i].duplicate(true))
	return {"spots": spots, "decor": decor}


static func zone_level(id: int) -> int:
	return int(Data.ZONES[int(Data.AREAOF[str(id)])][0])


# Garden beds and workshops have no door that must be kept clear.
static func own(key: String) -> bool:
	return key.begins_with("f") or key.begins_with("w_")


# "oven2" is a second oven and looks like the first.
static func base(k: String) -> String:
	return Goods.POSTS[k].get("of", k) if Goods.POSTS.has(k) else k


static func size_of(key: String) -> Vector2i:
	if key.begins_with("f"):
		return Vector2i(2, 2)
	if key.begins_with("w_"):
		var k := key.substr(2)
		if k.begins_with("dish") or k.begins_with("tank"):
			return Vector2i.ONE
		if Goods.FIXED.has(k):
			return Vector2i(int(Goods.FIXED[k][3]), int(Goods.FIXED[k][4]))
		return Vector2i(int(Goods.POSTS[k].w), int(Goods.POSTS[k].d))
	return Vector2i(6 if key.is_valid_int() and int(key) in Data.WIDE else 4, 4)


static func info(ground: Dictionary, key: String) -> Dictionary:
	if key.begins_with("d"):
		var thing: Array = ground.decor[int(key.substr(1))]
		var kind: Dictionary = Data.CATALOG[thing[0]]
		return {
			"x": int(thing[1]), "z": int(thing[2]), "r": int(thing[3]), "w": int(kind.w), "d": int(kind.d),
			"layer": int(kind.layer), "walk": int(kind.walk) == 1, "kind": thing[0]
		}
	var p: Array = ground.spots[key]
	var size := size_of(key)
	return {
		"x": int(p[0]), "z": int(p[1]), "r": int(p[2]), "w": size.x, "d": size.y, "layer": 1,
		"walk": key.begins_with("f"), "kind": ""
	}


static func box(it: Dictionary) -> Rect2i:
	var a: int = it.d if it.r % 2 else it.w
	var b: int = it.w if it.r % 2 else it.d
	return Rect2i(it.x - int(a / 2.0), it.z - int(b / 2.0), a, b)


static func middle(it: Dictionary) -> Vector3:
	var b := box(it)
	return Vector3(b.position.x + b.size.x / 2.0, 0, b.position.y + b.size.y / 2.0)


static func door(it: Dictionary) -> Vector2i:
	var b := box(it)
	return [
		Vector2i(it.x, b.end.y), Vector2i(b.end.x, it.z), Vector2i(it.x, b.position.y - 1), Vector2i(b.position.x - 1, it.z)
	][it.r]


static func keys(ground: Dictionary) -> Array:
	var list: Array = ground.spots.keys()
	for i in ground.decor.size():
		list.append("d%d" % i)
	return list


# Stumps and rocks nobody has cleared yet, in the areas that are open: number, cell, kind.
static func wild(cleared: Dictionary, level: int) -> Array:
	var open := areas(level)
	var list: Array = []
	for i in Data.WILD.size():
		var w: Array = Data.WILD[i]
		if int(w[3]) < open and !cleared.has(str(i)):
			list.append({"i": i, "cell": Vector2i(int(w[1]), int(w[2])), "kind": int(w[0]), "zone": int(w[3])})
	return list


# {"code": "" or a reason, "bad": keys to mark, "solid": cells nobody can walk through}
static func survey(ground: Dictionary, level: int, doors := true, cleared: Variant = null) -> Dictionary:
	var open := areas(level)
	var used := {}
	var solid := {}
	var bad := {}
	var code := ""
	if cleared is Dictionary:
		for w: Dictionary in wild(cleared, level):
			for layer in 2:
				used[Vector3i(w.cell.x, w.cell.y, layer)] = "wild"
			solid[w.cell] = true
	for key: String in keys(ground):
		var it := info(ground, key)
		var b := box(it)
		for x in range(b.position.x, b.end.x):
			for z in range(b.position.y, b.end.y):
				var cell := Vector2i(x, z)
				var area := "abcdefghij".find(tile(cell))
				if area < 0 or area >= open:
					bad[key] = true
					code = "LAND" if code == "" else code
				var slot := Vector3i(x, z, it.layer)
				if used.has(slot):
					bad[key] = true
					bad[used[slot]] = true
					code = "OVERLAP" if code == "" else code
				used[slot] = key
				if it.layer == 1 and !it.walk:
					solid[cell] = true
	if code == "" and doors:
		var seen := reach(solid)
		for key: String in ground.spots:
			if !own(key) and !seen.has(door(info(ground, key))):
				bad[key] = true
				code = "DOOR"
	return {"code": code, "bad": bad, "solid": solid}


# Every cell that can be walked to from the pier.
static func reach(solid: Dictionary) -> Dictionary:
	var seen := {}
	var queue: Array[Vector2i] = [Vector2i(0, 7)]
	while !queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		if seen.has(cell) or solid.has(cell) or tile(cell) in " #":
			continue
		seen[cell] = true
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			queue.append(cell + step)
	return seen


static func placed(ground: Dictionary, kind: String) -> int:
	var n := 0
	for thing: Array in ground.decor:
		n += int(thing[0] == kind)
	return n


# Closest free place to a cell, for new items.
static func nearest(ground: Dictionary, level: int, kind: String, around: Vector2i, cleared: Variant = null) -> Array:
	var used := {}
	if cleared is Dictionary:
		for w: Dictionary in wild(cleared, level):
			used[w.cell] = true
	for key: String in keys(ground):
		var it := info(ground, key)
		if it.layer != int(Data.CATALOG[kind].layer):
			continue
		var b := box(it)
		for x in range(b.position.x, b.end.x):
			for z in range(b.position.y, b.end.y):
				used[Vector2i(x, z)] = true
	var open := areas(level)
	var size := Vector2i(int(Data.CATALOG[kind].w), int(Data.CATALOG[kind].d))
	var tries := 0
	for ring in range(0, 40):
		for dx in range(-ring, ring + 1):
			for dz in range(-ring, ring + 1):
				if maxi(absi(dx), absi(dz)) != ring:
					continue
				var at := around + Vector2i(dx, dz)
				var from := at - Vector2i(int(size.x / 2.0), int(size.y / 2.0))
				var fits := true
				for x in size.x:
					for z in size.y:
						var cell := from + Vector2i(x, z)
						var area := "abcdefghij".find(tile(cell))
						if area < 0 or area >= open or used.has(cell):
							fits = false
				if !fits:
					continue
				# The first free places next to a house may close its door. Look a little further then.
				if tries < 24 and int(Data.CATALOG[kind].layer) == 1:
					tries += 1
					var test: Dictionary = {"spots": ground.spots, "decor": ground.decor + [[kind, at.x, at.y, 0]]}
					if survey(test, level, true, cleared).code == "DOOR":
						continue
				return [kind, at.x, at.y, 0]
	return [kind, around.x, around.y, 0]
