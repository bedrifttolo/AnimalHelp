extends RefCounted
# Where the picture of each piece lies. The pictures share sheets, one slot after the other, so that a page of the
# dressing room only loads what it shows. tests/robe.gd draws them, tools/robe-icons.sh runs it.
const Robe = preload("res://domain/robe_data.gd")
const ORDER = ["hair", "dye", "beard", "paint", "face", "drop", "hat", "top", "over", "low", "shoe", "sock", "neck", "wrist", "extra", "back"]
const CELL = 160
const WIDE = 8
const LOOK = Vector2i(160, 224) # a whole outfit is taller than it is wide
const MENU = ["m_figure", "m_woman", "m_man", "m_skin", "m_shape", "m_eye", "m_brow", "m_nose", "m_mouth", "m_ear", "m_makeup", "m_detail", "m_height", "m_age"]
static var order: Array = []
static var index: Dictionary = {}


static func fill() -> void:
	if !index.is_empty():
		return
	for slot: String in ORDER:
		for k: String in Robe.ALL:
			if Robe.ALL[k].slot == slot:
				index[k] = order.size()
				order.append(k)


static func sheets() -> int:
	fill()
	return ceili(order.size() / 64.0)


static func picture(name: String) -> AtlasTexture:
	fill()
	var t := AtlasTexture.new()
	var n := 0
	var cell := Vector2i(CELL, CELL)
	var file := "menu"
	if name.begins_with("o_"):
		n = Robe.OUTFITS.keys().find(name.substr(2))
		file = "looks_%d" % (n / 32)
		n %= 32
		cell = LOOK
	elif name.begins_with("m_"):
		n = MENU.find(name)
	else:
		n = index[name]
		file = "robe_%02d" % (n / 64)
		n %= 64
	t.atlas = load("res://art/robe/%s.webp" % file)
	t.region = Rect2(n % WIDE * cell.x, n / WIDE * cell.y, cell.x, cell.y)
	return t
