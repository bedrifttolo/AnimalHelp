extends RefCounted
# How each garment is painted on the coat: main colour, second colour, pattern (0 plain, 1 stripes, 2 checks, 3 dots, 4 knit, 5 belt, 6 seams).
const Kit = preload("res://views/village_kit.gd")
const ALL = {
	"knitgreen": ["4f9a5a", "fbeed2", 4],
	"rainyellow": ["ffcf2e", "f5a623", 0],
	"puffer": ["3f7fd0", "6fa5ea", 6],
	"hoodie": ["8f9aa8", "e8606a", 0],
	"denim": ["4a6f9c", "e0b04a", 6],
	"tartan": ["c0303f", "24505f", 2],
	"leafcape": ["d8742c", "f2b13a", 2],
	"bee": ["ffc72e", "2d2a33", 1],
	"fisher": ["f3ead2", "c9b48a", 4],
	"lifevest": ["ff7a2e", "fff3dd", 5],
	"bunad": ["24405f", "d8303c", 5],
	"tux": ["2a2a33", "fdfbf6", 5],
	"santasuit": ["d8303c", "fdfbf6", 5],
	"elfvest": ["2f8a4a", "e8303c", 5],
	"eggvest": ["b9a0e8", "ffe07a", 3],
	"pumpkinsuit": ["f5862c", "c9601c", 1],
	"starcape": ["2f3f8f", "ffe07a", 3],
	"aviator": ["8a5230", "f3e2c4", 5],
	"yulesweater": ["d8303c", "fbf6ea", 4],
	"glittervest": ["5a6fe0", "ffe07a", 3],
	"lovesweater": ["f7a8bc", "e8405a", 3],
	"silkjacket": ["d8302c", "ffcf3f", 5],
	"summershirt": ["fff3dd", "6fae4a", 2],
	"herocape": ["3d8c93", "ffd84a", 5],
	"ghostsuit": ["fafaff", "c9cbe0", 0],
	"harvestknit": ["c8742c", "f7e3b0", 4]
}
