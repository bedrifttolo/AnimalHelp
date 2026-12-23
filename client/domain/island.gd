extends RefCounted
# Shape of the island for drawing. All tables come from tools/ground.py.
const Data = preload("res://domain/ground_data.gd")
const ZONES = Data.ZONES
const ROADS = Data.ROADS
# Rock face between the quiet woods and the beach: model, x, z, degrees, size
const CLIFFS = [
	["cliff", 15.4, -38.0, 0, .9], ["cliff", 19.4, -38.2, 0, 1.0], ["cliff", 23.6, -38.0, 0, .9], ["cliff", 27.8, -38.2, 0, .95]
]
# Small islets and boats out in the fjord: model, x, z, degrees, size
const FJORD = [
	["rock2", 44, -12, 0, 1.6], ["pine2", 44.2, -12.6, 0, .8], ["rock1", 45.7, -10.8, 0, 1.4], ["rock2", -62, -28, 0, 2.0],
	["pine1", -62.4, -28.8, 0, .8], ["rock1", -60.4, -26.6, 0, 1.5], ["rock2", 25, 19, 0, 1.4], ["rock1", 26.5, 20, 0, 1.3],
	["rock2", -22, 18.5, 0, 1.5], ["pine2", -22.2, 18, 0, .7], ["rock1", 41.5, -49, 0, 1.8], ["rock2", -38, -62, 0, 1.7],
	["sailboat", 14, 17.5, 60, 1.3], ["sailboat", 47, -34, -30, 1.4], ["sailboat", -61.5, -11, 15, 1.4], ["boat", -14, 14.5, 70, 1.0]
]
static var _coast := PackedVector2Array()


static func coast() -> PackedVector2Array:
	if _coast.is_empty():
		var count: int = Data.COAST.size()
		for i in count:
			var p: Array = []
			for k in [-1, 0, 1, 2]:
				var c: Array = Data.COAST[posmod(i + k, count)]
				p.append(Vector2(c[0], c[1]))
			# The first two spans are the straight quay by the pier.
			for j in 5:
				var u := j / 5.0
				_coast.append(
					p[1].lerp(p[2], u) if i < 2 else p[1].cubic_interpolate(p[2], p[0], p[3], u)
				)
	return _coast


static func inside(x: float, z: float) -> bool:
	return Geometry2D.is_point_in_polygon(Vector2(x, z), coast())


static func garden() -> Rect2:
	return Rect2(Data.GARDEN[0], Data.GARDEN[1], Data.GARDEN[2], Data.GARDEN[3])


static func zone(x: float, z: float) -> Array:
	# The garden lies in front of the south meadow and is open from the first day.
	if garden().has_point(Vector2(x, z)):
		return ZONES[0]
	for area: Array in ZONES:
		var b: Array = area[6]
		if Rect2(b[0], b[1], b[2], b[3]).has_point(Vector2(x, z)):
			return area
	return ZONES[4]
