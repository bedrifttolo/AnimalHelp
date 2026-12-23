extends RefCounted
# How each island looks. The ground, the paths and every rule stay the same; only nature changes.
# leaf: two foliage colours. high: 1 = only crowns of trees change. grass: three ground colours. trees: what grows wild instead.
const PLAIN = {
	"leaf": ["5f9440", "5f9440"], "strength": 0.0, "high": 0.0, "snow": 0.0, "night": 0.0,
	"grass": ["83ad42", "a9c653", "bccd62"], "wood": "61884c", "soil": ["b17f53", "cc9d6b"], "sand": "e4cda2",
	"deep": "35869a", "shallow": "65c0c4", "shine": "000000",
	"sun": "ffeccb", "power": 1.14, "sky": "d2e1ee", "fill": .66, "trees": {}, "bloom": "", "extra": "", "wild": 1.0
}
const ALL = {
	"fjord": {},
	# The four seasons of the home island follow the calendar.
	"spring": {
		"leaf": ["8ccb58", "f7b6cd"], "strength": .8, "high": .5, "grass": ["8cc653", "aeda66", "c8e67e"], "wood": "8fb35f",
		"deep": "3f91b4", "shallow": "7fcfdc", "sun": "fff0dc", "sky": "dfe2f0"
	},
	"cherry": {
		"leaf": ["f4a3c0", "fbc9d9"], "strength": .95, "high": 1.0, "grass": ["8fc25a", "b4d873", "cfe58e"], "wood": "a9b873",
		"deep": "4a93b8", "shallow": "8ccfe0", "sun": "fff0e2", "sky": "ecdcea"
	},
	"autumn": {
		"leaf": ["d8602c", "e9ab35"], "strength": .95, "high": .45, "grass": ["a8a044", "c9b352", "dcc169"], "wood": "9c7a3c",
		"soil": ["9c6a45", "bd8a5c"], "deep": "3d6f86", "shallow": "7fb0b0", "sun": "ffdcae", "sky": "dcd8e2"
	},
	"winter": {
		"leaf": ["5f9a80", "7fb09a"], "strength": .8, "high": 0.0, "snow": .9, "grass": ["dfe9f1", "eef4f8", "f7fafc"], "wood": "c4d6e0",
		"soil": ["b9b2ad", "d3ccc6"], "sand": "eef0ee", "deep": "3b6f92", "shallow": "a6d3e2", "sun": "fff3e4", "power": 1.0, "sky": "cfe0f4", "fill": .62,
		"trees": {"pine1": "x_snowpine", "pine2": "x_snowpine"}, "bloom": "none", "extra": "x_snowman"
	},
	"palm": {
		"leaf": ["5fae4a", "8ccb52"], "strength": .7, "high": 0.0, "grass": ["9cc34e", "bcd662", "dbd98a"], "wood": "7cab54",
		"soil": ["d9b27c", "ecd0a0"], "sand": "f7e6bd", "deep": "1f9ab4", "shallow": "7fe3d8", "sun": "fff2cf", "power": 1.2,
		"trees": {"pine1": "x_palm", "pine2": "x_palm", "birch": "x_palm"}
	},
	"lavender": {
		"leaf": ["8fae78", "a9b98a"], "strength": .7, "high": 0.0, "grass": ["9fae62", "b9a4e0", "a07ed2"], "wood": "8c86ac",
		"soil": ["c9a27c", "e0c29c"], "deep": "4a74b0", "shallow": "8fb4e0", "sun": "ffe9d2", "sky": "dcd6f0", "bloom": "lupin"
	},
	"canyon": {
		"leaf": ["8a9e58", "a8ad62"], "strength": .85, "high": 0.0, "grass": ["d9a566", "e6b97c", "efcb93"], "wood": "b9844f",
		"soil": ["b5673e", "cf8455"], "sand": "f2d3a0", "deep": "1f7f96", "shallow": "6fd0c8", "sun": "ffe3b8", "power": 1.18, "sky": "e6d8d4",
		"trees": {"pine1": "x_saguaro", "pine2": "x_mesa", "birch": "x_saguaro"}, "bloom": "none", "wild": .55
	},
	"aurora": {
		"leaf": ["4f9a8a", "6fb0a4"], "strength": .75, "high": 0.0, "night": 1.0, "grass": ["6f9f7c", "86b48c", "9cc49c"], "wood": "4f7a6c",
		"deep": "24487a", "shallow": "4f8fb4", "shine": "4fe6a4", "sun": "b4c2ff", "power": .62, "sky": "7f8fd8", "fill": .72
	},
	"crystal": {
		"leaf": ["6fc7c0", "b79af0"], "strength": .9, "high": .2, "night": .35, "grass": ["7fc4b4", "9bd6c8", "c4b4ec"], "wood": "7f9ac4",
		"soil": ["a893c4", "c7b6dc"], "sand": "eadff2", "deep": "4f5fc0", "shallow": "9fc4f4", "shine": "c08af0", "sun": "fbe6ff", "power": 1.02, "sky": "cdc9f4", "fill": .72,
		"trees": {"pine1": "x_crystal", "birch": "x_crystal"}
	}
}


# Spring, summer, autumn or winter at home. The other islands keep their own nature all year.
static func now(id: String, season: String) -> String:
	return id if id != "fjord" else {"w": "winter", "s": "spring", "a": "autumn"}.get(season, "fjord")


static func of(id: String) -> Dictionary:
	var out := PLAIN.duplicate()
	out.merge(ALL.get(id, {}), true)
	return out
