extends RefCounted
# What each upgrade brings into the rooms. A building that grows on the island grows inside too: one new thing per stage,
# always along the walls, so the floor stays free for paws. building, stage, model, place, turn, size.
const ALL = {
	"play": [
		# There from the first day: a splash pool, a pit of balls, a tunnel and a trampoline. The animals use everything here (gym.gd).
		[2, 0, "p_pool", Vector3(7.15, 0, -1.7), 0.0, .88],
		[23, 0, "p_pit", Vector3(.65, 0, -1.7), 0.0, .85],
		[2, 0, "p_tunnel", Vector3(3.85, 0, -1.55), 0.0, .9],
		[23, 0, "p_tramp", Vector3(-1.25, 0, -1.8), 0.0, .82],
		# The cat shelf fills the right side.
		[2, 1, "p_post", Vector3(7.75, 0, .45), .3, .85],
		[2, 2, "p_burrow", Vector3(9.55, 0, 1.12), 0.0, 1.0],
		[2, 3, "p_tree", Vector3(9.3, 0, -2.05), 0.0, .95],
		[2, 4, "p_hammock", Vector3(11.15, 0, .1), -.25, 1.08],
		[2, 5, "p_stand", Vector3(11.0, 0, -1.9), 0.0, 1.0],
		[2, 6, "d_goldcat", Vector3(5.5, 0, -2.42), 0.0, .55],
		# The training hall fills the running lane on the left.
		[23, 1, "p_hurdle", Vector3(-1.95, 0, .5), PI / 2, .9],
		[23, 2, "p_weave", Vector3(-3.05, 0, 1.6), 0.0, 1.0],
		[23, 3, "p_snack", Vector3(-4.65, 0, -2.3), .25, .95],
		[23, 4, "p_hoop", Vector3(-3.75, 0, .5), PI / 2, .9],
		[23, 5, "p_podium", Vector3(-3.05, 0, -2.2), 0.0, .9],
		[23, 6, "d_golddog", Vector3(1.95, 0, -2.42), 0.0, .55]
	],
	"clinic": [
		[7, 1, "d_topiarydog", Vector3(5.72, 0, -1.75), -.4, .72],
		[7, 2, "d_dogbed", Vector3(5.75, 0, -.55), -.5, .8],
		[7, 3, "d_aquarium", Vector3(7.45, 0, -1.55), -.6, .62],
		[7, 4, "d_starlamp", Vector3(3.45, 0, -1.95), .2, .95],
		[7, 5, "d_whiteroses", Vector3(-4.1, 0, -1.4), .9, .6],
		[7, 6, "d_petstatue", Vector3(5.72, 0, -1.75), -.3, .72]
	],
	"salon": [
		[6, 1, "d_topiarycat", Vector3(-1.2, 0, -1.72), .2, .72],
		[6, 2, "d_cushion", Vector3(-1.15, 0, -.95), .3, .62],
		[6, 3, "d_starlamp", Vector3(-4.35, 0, -1.0), .5, .95],
		[6, 4, "d_dogshower", Vector3(-.95, 0, -1.55), .3, .6],
		[6, 5, "d_whiteroses", Vector3(-3.9, 0, -1.7), 0.0, .5],
		[6, 6, "d_goldroses", Vector3(-1.75, 0, 1.15), 0.0, .42],
		[26, 1, "d_treatbar", Vector3(1.35, 0, -1.65), -.2, .72],
		[26, 2, "d_scratcher", Vector3(-1.05, 0, -1.0), .3, .6],
		[26, 3, "d_photowall", Vector3(1.6, 0, -1.95), 0.0, .6],
		[26, 4, "d_dogsofa", Vector3(4.6, 0, -.2), -.7, .7],
		[26, 6, "d_goldcat", Vector3(1.4, 0, -1.4), -.3, .5]
	]
}

# What the player has bought for Daria stands on a rolling stand by the table, for everybody to see.
const STAND = Vector3(1.86, 0, -.95)
const GEAR = {"microscope": ["t_microscope", .62], "healinglamp": ["t_healinglamp", 1.72], "xray": ["t_xray", 1.18]}


# The things that stand in a room now. A finer thing in the same place takes over from the plainer one.
static func of(room: String, built: Dictionary, gear := {}) -> Array:
	var out := []
	for f: Array in ALL.get(room, []):
		if int(built.get(str(f[0]), 0)) < f[1]:
			continue
		out = out.filter(func(o): return Vector2(o[3].x - f[3].x, o[3].z - f[3].z).length() > .35)
		out.append(f)
	if room == "clinic":
		var mine := GEAR.keys().filter(func(k): return gear.has(k))
		if !mine.is_empty():
			out.append([7, 0, "t_stand", STAND, -.25, 1.0])
		for k: String in mine:
			out.append([7, 0, GEAR[k][0], STAND + Vector3(0, GEAR[k][1] - .02, .02), -.25, .9])
	return out


# How fine floor and walls are: the best stage among the buildings the room belongs to.
static func stage(room: String, built: Dictionary, corner := "") -> int:
	var from: Array = {"play": ["2", "23"], "clinic": ["7"], "salon": ["6"] if corner == "tub" else ["26"]}.get(room, [])
	var best := 0
	for k: String in from:
		best = maxi(best, int(built.get(k, 0)))
	return best
