extends RefCounted
# What the animals do with the things on the island: into the pool, up on the trampoline, through the tunnel, and to bed in
# the kennel with their nose out. Before this they only stood beside things. residents.gd walks them to the side a thing is
# used from, begin() takes over, and move() lets go again when they are back on the ground.
#
# Every plan: who, the side they come from ("any", "front", "left", "right", "on" for things they walk over), what they do,
# how they get out again, and "far" when they come out on another side than they went in.
# Points are x and z on the thing itself, front is +z, the same way round as in tools/blender (where front is -y).
const Kit = preload("res://views/village_kit.gd")
const Ground = preload("res://domain/ground.gd")
const Leap = preload("res://views/leap.gd")
const FLOOR := .035
# Where the camera of the island stands, as a turn.
const VIEW := .55
const WET := [["home"], ["be", "shake", 1.2, "drip"]]
const DEN := {"who": "dog", "side": "front", "do": [["den", 0, .60], ["rest", "den"]]}
const POOL := [["splash"], ["face"], ["be", "dig", 1.6, "wet"], ["be", "bow", .7, "wet"], ["be", "dig", 1.3, "wet"]]
const THINGS := {
	# Dogs at home.
	"doghouse": [DEN], "doghouse2": [DEN], "doghouse3": [DEN], "doghouse4": [DEN], "doghouse5": [DEN], "xmaskennel": [DEN], "spookhouse": [DEN],
	"petkennel": [{"who": "any", "side": "front", "do": [["den", 0, .60], ["rest", "den"]]}],
	"bunnyhouse": [{"who": "any", "side": "front", "do": [["den", 0, .60], ["rest", "den"]]}],
	"cloverden": [{"who": "dog", "side": "front", "do": [["den", -.38, .58], ["rest", "den"]]}],
	"rampkennel": [{"who": "dog", "side": "front", "do": [["den", -.28, .74], ["rest", "den"]]}],
	"logden": [{"who": "dog", "side": "front", "do": [["den", 0, .86], ["rest", "den"]]}],
	"igloo": [{"who": "dog", "side": "front", "do": [["den", 0, 1.0], ["rest", "den"]]}],
	"hillden": [{"who": "dog", "side": "front", "do": [["den", 0, 1.22], ["rest", "den"]]}],
	"dogcastle": [{"who": "dog", "side": "front", "do": [["den", 0, .62], ["rest", "den"]]}],
	"teapothouse": [{"who": "cat", "side": "front", "do": [["den", 0, .84], ["rest", "den"]]}],
	"kennels": [
		{"who": "dog", "side": "front", "do": [["go", -1.9, 1.75], ["den", -1.9, -.36], ["rest", "den"]], "out": [["go", -1.9, 1.3], ["home"]]},
		{"who": "dog", "side": "front", "do": [["go", 0, 1.75], ["den", 0, -.36], ["rest", "den"]], "out": [["go", 0, 1.3], ["home"]]},
		{"who": "dog", "side": "front", "do": [["go", 1.9, 1.75], ["den", 1.9, -.36], ["rest", "den"]], "out": [["go", 1.9, 1.3], ["home"]]}
	],
	"puppypen": [
		{"who": "dog", "side": "front", "do": [["go", .4, 1.85], ["leap", .45, .55, .62], ["be", "bow", .7, ""], ["be", "roll", 1.8, ""], ["be", "dig", 1.4, ""]], "out": [["leap", .4, 1.85, .62], ["home"]]},
		{"who": "dog", "side": "front", "do": [["go", -.4, 1.85], ["leap", -.45, .55, .62], ["climb", -.36, -.32], ["rest", "bed"]], "out": [["go", -.45, .5], ["leap", -.4, 1.85, .62], ["home"]]}
	],
	"dogvilla": [
		{"who": "dog", "side": "front", "do": [["go", 0, 1.75], ["climb", 0, 1.08], ["climb", 1.1, 1.02], ["rest", "bed"]], "out": [["climb", 0, 1.08], ["climb", 0, 1.75], ["home"]]},
		{"who": "dog", "side": "front", "do": [["go", 0, 1.75], ["climb", 0, 1.08], ["climb", -1.1, 1.02], ["rest", "bed"]], "out": [["climb", 0, 1.08], ["climb", 0, 1.75], ["home"]]}
	],
	"dogsofa": [{"who": "dog", "side": "any", "do": [["hop", 0, .05], ["rest", "long"]]}],
	"bonebed": [{"who": "dog", "side": "any", "do": [["hop", 0, .02], ["rest", "long"]]}],
	"dogbed": [{"who": "dog", "side": "on", "do": [["climb", 0, 0], ["rest", "bed"]]}],
	"hammock": [{"who": "dog", "side": "front", "do": [["hop", .12, 0], ["rest", "long"]]}],
	"dogbunk": [{"who": "dog", "side": "right", "do": [["climb", 1.35, 0], ["climb", .05, 0], ["rest", "long"]], "out": [["climb", 1.35, 0], ["home"]]}],
	"cloudbed": [{"who": "any", "side": "front", "do": [["hop", 0, .12, .9], ["rest", "bed"]]}],
	"dogspa": [{"who": "dog", "side": "front", "do": [["sink", 0, .05, .20], ["splash"], ["face"], ["be", "sit", 3.5, "wet"], ["be", "dig", 1.2, "wet"], ["be", "sit", 3.0, "wet"]], "out": WET}],
	"hotspring": [
		{"who": "any", "side": "front", "do": [["sink", -.42, .05, -.22], ["splash"], ["face"], ["be", "sit", 9.0, "wet"]], "out": WET},
		{"who": "any", "side": "front", "do": [["sink", .42, .30, -.22], ["splash"], ["face"], ["be", "sit", 9.0, "wet"]], "out": WET}
	],
	# Cats up high.
	"cushion": [{"who": "cat", "side": "on", "do": [["climb", 0, 0], ["rest", "bed"]]}],
	"laundrynest": [{"who": "cat", "side": "any", "do": [["hop", 0, 0], ["rest", "bed"]]}],
	"cattree": [{"who": "cat", "side": "any", "do": [["hop", .24, 0, .9], ["hop", -.14, -.19, 1.5], ["hop", -.07, .20], ["rest", "bed"]], "out": [["hop", -.14, -.19, 1.5], ["hop", .24, 0, .9], ["home"]]}],
	"cattree2": [{"who": "cat", "side": "any", "do": [["hop", .66, .06, .9], ["hop", .45, 0, 1.7], ["be", "groom", 1.6, ""], ["hop", -.45, 0], ["rest", "bed"]], "out": [["hop", .45, 0, 1.7], ["hop", .66, .06, .9], ["home"]]}],
	"cattower": [{"who": "cat", "side": "front", "do": [["hop", 0, .10, .9], ["hop", -.52, .18, 1.7], ["rest", "bed"]], "out": [["hop", 0, .10, .9], ["home"]]}, {"who": "cat", "side": "right", "do": [["hop", .30, .55, .8], ["hop", .55, .10, 2.3], ["rest", "bed"]], "out": [["home"]]}],
	"mushtree": [{"who": "cat", "side": "any", "do": [["hop", .30, .02, 1.05], ["hop", -.02, 0], ["rest", "bed"]], "out": [["hop", .30, .02, 1.05], ["home"]]}],
	"cathammock": [{"who": "cat", "side": "any", "do": [["hop", 0, 0], ["rest", "bed"]]}],
	"perch": [{"who": "cat", "side": "front", "do": [["hop", -.3, .10, .9], ["turn", .4], ["be", "look", 2.0, ""], ["rest", "bed"]]}],
	"cathouse": [{"who": "cat", "side": "any", "do": [["hop", .5, 0, 1.2], ["rest", "bed"]]}],
	"catbridge": [{"who": "cat", "side": "right", "do": [["hop", 1.2, 0], ["climb", -1.2, 0], ["rest", "bed"]], "out": [["climb", 1.2, 0], ["home"]]}],
	"catgarden": [
		{"who": "cat", "side": "front", "do": [["hop", .6, .22, .7], ["rest", "bed"]]},
		{"who": "cat", "side": "left", "do": [["hop", -1.05, .30, .7], ["hop", -.8, -.18, 1.6], ["be", "look", 1.6, ""], ["rest", "bed"]], "out": [["hop", -1.05, .30, .7], ["home"]]}
	],
	"catcastle": [{"who": "cat", "side": "front", "do": [["hop", .5, .52, .6], ["rest", "bed"]]}],
	"catpagoda": [{"who": "cat", "side": "front", "do": [["hop", -.62, 1.02, .8], ["rest", "bed"]]}, {"who": "cat", "side": "front", "do": [["hop", .62, 1.02, .8], ["rest", "bed"]]}],
	"moonbed": [{"who": "cat", "side": "any", "do": [["hop", 0, .02, .6], ["rest", "bed"]]}],
	"moonswing": [{"who": "cat", "side": "front", "do": [["hop", 0, .0, 1.0], ["rest", "bed"]]}],
	"haystack": [{"who": "cat", "side": "right", "do": [["hop", .62, .1], ["hop", -.25, -.1], ["rest", "bed"]], "out": [["hop", .62, .1], ["home"]]}],
	"cattunnel": [{"who": "cat", "side": "front", "far": [1.0, 1.0], "do": [["go", -1.02, .95], ["duck", .60], ["go", -1.02, .20], ["go", -.60, -.10], ["go", 0, -.24], ["go", .60, -.10], ["go", 1.02, .20], ["go", 1.02, .60], ["duck", 1.0]]}],
	# Play.
	"trampoline": [{"who": "any", "side": "any", "do": [["hop", 0, 0], ["bounce", 6]], "out": [["home"], ["be", "bow", .7, "glad"]]}],
	"ballpit": [{"who": "any", "side": "any", "do": [["sink", -.36, -.10, .10], ["face"], ["be", "dig", 1.4, ""], ["be", "roll", 1.8, ""], ["be", "bow", .6, ""], ["be", "box", 1.2, ""]], "out": [["home"], ["be", "shake", 1.0, "glad"]]}, {"who": "any", "side": "any", "do": [["sink", .36, .14, .10], ["face"], ["be", "dig", 1.4, ""], ["be", "roll", 1.8, ""], ["be", "bow", .6, ""], ["be", "box", 1.2, ""]], "out": [["home"], ["be", "shake", 1.0, "glad"]]}],
	"dogpool": [{"who": "dog", "side": "any", "do": [["sink", -.34, .05, .16], ["bathe"]], "out": WET}, {"who": "dog", "side": "any", "do": [["sink", .34, .05, .16], ["bathe"]], "out": WET}],
	"digbox": [{"who": "dog", "side": "on", "do": [["climb", .15, .15], ["face"], ["be", "dig", 2.4, ""], ["be", "sniff", 1.0, ""], ["be", "dig", 1.8, "glad"]]}],
	"hurdle": [{"who": "dog", "side": "front", "far": [.5, -1.0], "do": [["go", .32, 1.1], ["leap", .32, -1.0, .80], ["be", "bow", .6, "glad"]]}],
	"ringjump": [{"who": "dog", "side": "front", "far": [.5, -1.0], "do": [["go", 0, 1.1], ["leap", 0, -1.0, .72], ["be", "bow", .6, "glad"]]}],
	"weave": [{"who": "dog", "side": "right", "far": [-2.0, 0.0], "do": [["run", 1.75, .05], ["run", 1.32, .36], ["run", .44, -.36], ["run", -.44, .36], ["run", -1.32, -.36], ["go", -1.9, 0], ["be", "bow", .6, "glad"]]}],
	"tires": [{"who": "dog", "side": "left", "far": [2.0, 0.0], "do": [["leap", -1.15, .10, .26], ["leap", -.57, -.15, .24], ["leap", 0, .10, .24], ["leap", .57, -.15, .24], ["leap", 1.15, .10, .24], ["leap", 1.95, 0, .26], ["be", "bow", .6, "glad"]]}],
	"beam": [{"who": "dog", "side": "right", "far": [-2.0, 0.0], "do": [["hop", 1.15, 0], ["climb", -1.15, 0], ["leap", -1.95, 0, .22], ["be", "sit", .8, "glad"]]}],
	"seesaw": [{"who": "dog", "side": "right", "do": [["climb", 1.2, 0], ["climb", -1.05, 0], ["be", "look", 1.4, "glad"]], "out": [["climb", 1.3, 0], ["home"]]}],
	"aframe": [{"who": "dog", "side": "right", "far": [-2.0, 0.0], "do": [["climb", 1.3, 0], ["climb", 0, 0], ["be", "look", .9, ""], ["climb", -1.35, 0], ["go", -1.95, 0], ["be", "bow", .6, "glad"]]}],
	"logbridge": [{"who": "dog", "side": "right", "far": [-2.0, 0.0], "do": [["climb", 1.3, 0, .8], ["climb", 0, 0, .8], ["be", "look", 1.2, ""], ["climb", -1.3, 0, .8], ["go", -1.95, 0]]}],
	"slide": [{"who": "dog", "side": "right", "do": [["climb", 1.25, 0, 1.3], ["climb", .35, 0, 1.3], ["be", "look", .8, ""], ["slip", 1.32, 0, 1.3]], "out": [["home"], ["be", "bow", .6, "glad"]]}],
	"dogjetty": [{"who": "dog", "side": "left", "far": [1.0, 1.5], "do": [["hop", -1.2, 0], ["run", .1, 0, 1], ["sink", .72, 0, -.10], ["bathe"], ["leap", .95, 1.5, .4], ["be", "shake", 1.2, "drip"]]}],
	"dogshower": [{"who": "dog", "side": "front", "do": [["climb", 0, .42], ["face"], ["be", "shake", .9, "drip"], ["be", "sit", 1.8, "wet"], ["be", "shake", .9, "drip"], ["be", "sit", 1.4, "wet"]], "out": WET}],
	"sprinkler": [{"who": "dog", "side": "front", "do": [["go", 0, .62], ["face"], ["be", "bow", .7, "wet"], ["be", "dig", 1.2, "wet"], ["be", "shake", .9, "drip"], ["be", "roll", 1.6, "wet"]], "out": WET}],
	"tube": [{"who": "any", "side": "left", "far": [2.0, 0.0], "do": [["duck", .64], ["go", 1.75, 0], ["duck", 1.0], ["be", "bow", .6, "glad"]]}],
	"bouncycastle": [{"who": "any", "side": "front", "do": [["go", -.45, 1.75], ["hop", -.45, 1.32, .7], ["hop", -.45, .15, .9], ["bounce", 7]], "out": [["hop", -.45, 1.32, .7], ["home"], ["be", "bow", .6, "glad"]]}, {"who": "any", "side": "front", "do": [["go", .45, 1.75], ["hop", .45, 1.32, .7], ["hop", .45, .15, .9], ["bounce", 7]], "out": [["hop", .45, 1.32, .7], ["home"], ["be", "bow", .6, "glad"]]}],
	"hopscotch": [{"who": "any", "side": "on", "do": [["go", -1.2, 0], ["leap", -.62, 0, .24], ["leap", 0, 0, .24], ["leap", .62, 0, .24], ["leap", 1.2, 0, .24], ["be", "bow", .6, "glad"]]}],
	"podium": [
		{"who": "any", "side": "front", "do": [["hop", 0, 0], ["turn", 0], ["be", "sit", 1.0, ""], ["be", "paw", 1.8, "glad"], ["be", "sit", 3.0, ""]]},
		{"who": "any", "side": "front", "do": [["hop", -.72, 0], ["turn", .1], ["be", "sit", 2.0, ""], ["be", "paw", 1.6, "glad"], ["be", "sit", 3.0, ""]]},
		{"who": "any", "side": "front", "do": [["hop", .72, 0], ["turn", -.1], ["be", "sit", 3.0, ""], ["be", "paw", 1.6, "glad"], ["be", "sit", 2.0, ""]]}
	],
	# A seat with a view.
	"bench": [{"who": "any", "side": "front", "do": [["hop", .28, .02, .8], ["turn", 0], ["be", "sit", 6.0, ""]]}],
	"lovebench": [{"who": "any", "side": "front", "do": [["hop", .28, .05, .8], ["turn", 0], ["be", "sit", 6.0, ""]]}, {"who": "any", "side": "front", "do": [["hop", -.32, .05, .8], ["turn", 0], ["rest", "bed"]]}],
	"swing": [{"who": "any", "side": "front", "do": [["hop", 0, .05, .75], ["turn", 0], ["be", "sit", 7.0, ""]]}],
}
# The buildings with a yard. The gate is in the front, and only one goes through it at a time.
const YARDS := {
	"18": [
		{"who": "any", "side": "front", "do": [["go", 0, 1.45], ["go", -1.1, 1.30], ["leap", -1.1, 0, .60], ["leap", -1.1, -1.25, .60], ["be", "bow", .7, "glad"], ["go", -.55, -1.0], ["be", "sniff", 1.6, ""]], "out": [["go", 0, .1], ["go", 0, 1.45], ["home"]]},
		{"who": "dog", "side": "front", "do": [["go", 0, 1.45], ["go", .15, 1.0], ["sink", 1.08, .92, .06], ["bathe"]], "out": [["leap", .1, .75, .34], ["be", "shake", 1.2, "drip"], ["go", 0, 1.45], ["home"]]},
		{"who": "any", "side": "front", "do": [["go", 0, 1.45], ["go", .25, .10], ["den", 1.12, -.50], ["rest", "den"]], "out": [["go", .25, .15], ["go", 0, 1.45], ["home"]]}
	],
	"20": [
		{"who": "any", "side": "front", "do": [["go", 0, 1.45], ["go", -.7, .45], ["den", -1.95, -.32], ["rest", "den"]], "out": [["go", -.7, .45], ["go", 0, 1.45], ["home"]]},
		{"who": "any", "side": "front", "do": [["go", 0, 1.45], ["den", 0, -.32], ["rest", "den"]], "out": [["go", 0, 1.45], ["home"]]},
		{"who": "any", "side": "front", "do": [["go", 0, 1.45], ["go", .7, .40], ["den", 1.95, -.32], ["rest", "den"]], "out": [["go", .7, .40], ["go", 0, 1.45], ["home"]]},
		{"who": "any", "side": "front", "do": [["go", 0, 1.45], ["go", -.9, 1.0], ["climb", -1.95, 1.0], ["rest", "bed"]], "out": [["go", -.9, 1.0], ["go", 0, 1.45], ["home"]]},
		{"who": "dog", "side": "front", "do": [["go", 0, 1.45], ["go", .8, 1.05], ["sink", 1.9, .98, .06], ["bathe"]], "out": [["leap", .75, 1.0, .34], ["be", "shake", 1.2, "drip"], ["go", 0, 1.45], ["home"]]}
	],
	"30": [
		{"who": "any", "side": "front", "do": [["go", .35, 1.45], ["go", .10, .55], ["den", -.30, -.46], ["rest", "den"]], "out": [["go", .35, 1.45], ["home"]]},
		{"who": "any", "side": "front", "do": [["go", .35, 1.45], ["go", .65, .50], ["den", .98, -.46], ["rest", "den"]], "out": [["go", .35, 1.45], ["home"]]},
		{"who": "any", "side": "front", "do": [["go", .35, 1.45], ["go", 1.35, .30], ["den", 2.24, -.46], ["rest", "den"]], "out": [["go", 1.35, .30], ["go", .35, 1.45], ["home"]]},
		{"who": "any", "side": "front", "do": [["go", .35, 1.45], ["go", 1.15, 1.05], ["climb", 2.05, .98], ["rest", "bed"]], "out": [["go", 1.15, 1.05], ["go", .35, 1.45], ["home"]]},
		{"who": "dog", "side": "front", "do": [["go", .35, 1.45], ["go", -.35, .65], ["sink", -1.85, .05, -.06], ["bathe"]], "out": [["leap", -.40, .65, .40], ["be", "shake", 1.2, "drip"], ["go", .35, 1.45], ["home"]]}
	],
	"39": [
		{"who": "any", "side": "front", "do": [["go", .9, 2.25], ["go", .9, 1.15], ["den", 1.12, -.34], ["rest", "den"]], "out": [["go", .9, 1.15], ["go", .9, 2.25], ["home"]]},
		{"who": "any", "side": "front", "do": [["go", .9, 2.25], ["go", .9, 1.15], ["go", 1.45, .65], ["climb", 2.2, .85], ["rest", "bed"]], "out": [["go", 1.45, .65], ["go", .9, 1.15], ["go", .9, 2.25], ["home"]]}
	],
	"42": [
		{"who": "any", "side": "front", "do": [["go", .28, 1.55], ["go", .1, .5], ["go", -.9, .22], ["go", -1.72, -.28], ["climb", 0, -.30], ["be", "look", 1.0, "glad"], ["climb", 1.45, -.30], ["go", 1.72, .10], ["go", .3, .35]], "out": [["go", .28, 1.55], ["home"]]},
		{"who": "any", "side": "front", "do": [["go", .28, 1.55], ["go", .0, 1.15], ["hop", -.62, 1.42], ["hop", -1.12, 1.12], ["hop", -1.32, .62], ["turn", .3], ["be", "sit", 1.6, "glad"]], "out": [["leap", -.55, .50, .25], ["go", .1, .8], ["go", .28, 1.55], ["home"]]},
		{"who": "any", "side": "front", "do": [["go", .28, 1.55], ["hop", 1.05, 1.0], ["bounce", 5]], "out": [["leap", .15, .9, .34], ["go", .28, 1.55], ["home"]]}
	],
	"48": [
		{"who": "any", "side": "front", "do": [["go", 0, 1.45], ["go", -1.0, 1.32], ["climb", -1.25, .95, 1.2], ["climb", -1.68, .15, 1.2], ["rest", "bed"]], "out": [["climb", -1.25, .95, 1.2], ["climb", -1.0, 1.32, 1.2], ["go", 0, 1.45], ["home"]]},
		{"who": "any", "side": "front", "do": [["go", 0, 1.45], ["go", -1.0, 1.32], ["climb", -1.0, .55, 1.2], ["climb", -.84, -.36, 1.2], ["rest", "bed"]], "out": [["climb", -1.0, .55, 1.2], ["climb", -1.0, 1.32, 1.2], ["go", 0, 1.45], ["home"]]},
		{"who": "any", "side": "front", "do": [["go", 0, 1.45], ["go", .45, .55], ["den", .85, -.44], ["rest", "den"]], "out": [["go", .45, .55], ["go", 0, 1.45], ["home"]]},
		{"who": "any", "side": "front", "do": [["go", 0, 1.45], ["go", 1.1, .45], ["den", 2.2, -.44], ["rest", "den"]], "out": [["go", 1.1, .45], ["go", 0, 1.45], ["home"]]},
		{"who": "any", "side": "front", "do": [["go", 0, 1.45], ["go", 1.05, .75], ["climb", 2.15, 1.0], ["rest", "bed"]], "out": [["go", 1.05, .75], ["go", 0, 1.45], ["home"]]}
	],
	"8": [{"who": "any", "side": "front", "do": [["go", 0, 1.0], ["go", 0, .25], ["be", "sniff", 2.2, ""], ["go", 0, -.75], ["be", "sniff", 2.0, "glad"]], "out": [["go", 0, 1.0], ["home"]]}],
	"12": [{"who": "any", "side": "front", "do": [["go", -.35, 1.9], ["hop", -.1, .1, .8], ["turn", 0], ["be", "sit", 1.6, ""], ["be", "paw", 1.8, "glad"], ["be", "sit", 2.4, ""]]}],
	"22": [{"who": "cat", "side": "front", "do": [["go", .5, 1.85], ["go", 1.95, 1.45], ["go", 1.98, .72], ["duck", .62], ["go", 1.72, .33], ["go", 1.1, .29], ["go", .5, .03], ["go", 0, -.21], ["go", -.5, -.34], ["go", -1.1, -.27], ["go", -1.7, .0], ["go", -2.05, .12], ["duck", 1.0], ["go", -2.02, .8], ["go", -1.7, 1.75]]}],
	"28": [{"who": "any", "side": "front", "do": [["go", 0, 1.3], ["go", .3, .5], ["be", "sniff", 2.0, ""], ["go", .5, -.5], ["be", "sniff", 2.0, ""], ["be", "dig", 1.4, "glad"]], "out": [["go", .3, .5], ["go", 0, 1.3], ["home"]]}],
	"44": [{"who": "any", "side": "front", "do": [["go", 0, 1.3], ["go", .3, .5], ["be", "sniff", 2.0, ""], ["go", .5, -.5], ["be", "sniff", 2.4, ""]], "out": [["go", .3, .5], ["go", 0, 1.3], ["home"]]}],
	"45": [{"who": "any", "side": "front", "do": [["hop", -.8, .9], ["turn", 0], ["be", "sit", 1.0, ""], ["be", "beg", 1.6, ""], ["be", "roll", 1.8, ""], ["be", "bow", .7, "glad"]]}, {"who": "any", "side": "front", "do": [["hop", .8, .9], ["turn", 0], ["be", "bow", .8, ""], ["be", "paw", 1.8, "glad"], ["be", "sit", 1.4, ""]]}],
}
var home: Node3D
var solids := {}
# In the snow nobody goes swimming, except where the water is warm.
var frost := false
var drops: Array[CPUParticles3D] = []
var next_drops := 0


func _init(residents: Node3D) -> void:
	home = residents


# The plans for one thing, each with the cells they start from. at: the middle and turn of the thing.
func plans(key: String, kind: String, it: Dictionary, doors: Array[Vector2i]) -> Array:
	var found: Array = []
	var list: Array = YARDS.get(key, []) if kind == "" else THINGS.get(kind, [])
	var at := Transform3D(Basis(Vector3.UP, int(it.r) * PI / 2), Ground.middle(it))
	var half := Vector2(it.w, it.d) / 2
	for i in list.size():
		var p: Dictionary = list[i]
		var cells: Array[Vector2i] = []
		for c in doors:
			var l: Vector3 = at.affine_inverse() * home.world(c)
			var fits: bool = {
				"any": true, "on": true, "front": l.z > half.y and absf(l.x) < half.x, "left": l.x < -half.x and absf(l.z) < half.y, "right": l.x > half.x and absf(l.z) < half.y
			}[p.side]
			if fits:
				cells.append(c)
		if !cells.is_empty():
			found.append({"plan": p, "slot": i, "cells": cells, "at": at})
	return found


# Free just now, and something for this animal. While it is sleepy only a bed will do.
func open(pet: Dictionary, spot: Dictionary, there := false) -> Array:
	var list: Array = spot.get("plans", [])
	if list.is_empty() or home.reduced:
		return []
	var taken: Array = home.pets.filter(func(p): return !p.visit.is_empty() and p.visit.spot.at == spot.at).map(func(p): return p.visit.slot)
	var free := list.filter(func(q):
		var p: Dictionary = q.plan
		var bed: bool = p.do.any(func(s): return s[0] == "rest")
		if p.who != "any" and p.who != ("cat" if pet.cat else "dog") or q.slot in taken:
			return false
		if frost and p.do.any(func(s): return s[0] == "bathe" or s[0] == "be" and s[3] == "drip"):
			return false
		if !bed and (home.asleep(pet) or home.trust(pet) < 60 or pet.node.elder > .6):
			return false
		# Whoever is still careful stays low: no climbing and no jumping yet.
		if home.trust(pet) < 60 and p.do.any(func(s): return s[0] in ["hop", "leap", "slip"]):
			return false
		if p.has("far"):
			var c := cell_at(q.at, p.far)
			if !home.grid.is_in_boundsv(c) or home.grid.is_point_solid(c) or home.held.has(c) and home.held[c] != pet.node:
				return false
		return true)
	# Those already on their way here come first.
	if !there and !free.is_empty() and home.pets.filter(func(p): return p != pet and p.goal.get("at", Vector3.INF) == spot.at).size() >= free.size():
		return []
	return free


# Where to stand to use it. Empty when nothing is free.
func cells(pet: Dictionary, spot: Dictionary) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for q: Dictionary in open(pet, spot):
		for c: Vector2i in q.cells:
			if !c in found and (!home.held.has(c) or home.held[c] == pet.node):
				found.append(c)
	return found


func cell_at(at: Transform3D, p: Array) -> Vector2i:
	var w := at * Vector3(p[0], 0, p[1])
	return Vector2i(floori(w.x), floori(w.z))


func begin(pet: Dictionary, spot: Dictionary) -> bool:
	var list := open(pet, spot, true).filter(func(q): return pet.cell in q.cells)
	if list.is_empty():
		return false
	# One at a time through a gate.
	for other in home.pets:
		if other != pet and !other.visit.is_empty() and other.visit.spot.at == spot.at and (other.visit.leaving or other.visit.i < 2) and spot.kind == "house":
			return false
	var q: Dictionary = list[home.rng.randi_range(0, list.size() - 1)]
	var p: Dictionary = q.plan
	var steps: Array = []
	for step: Array in p.do:
		if step[0] == "bathe":
			steps.append_array(POOL)
		else:
			steps.append(step)
	var out: Array = [["far"]] if p.has("far") else p.get("out", [["home"]])
	pet.visit = {
		"spot": spot, "slot": q.slot, "at": q.at, "steps": steps + out, "exit": steps.size(), "i": 0, "t": 0.0, "from": pet.node.position, "door": home.world(pet.cell),
		"far": home.world(cell_at(q.at, p.far)) if p.has("far") else Vector3.INF, "leaving": false, "hurry": false, "then": "", "duck": 1.0, "beat": 0, "ahead": Vector3.INF, "wait": 0.0
	}
	pet.goal = {}
	pet.path = PackedVector2Array()
	pet.node.speed = 0.0
	return true


# Called away: finishes the step it is on and comes out. then: "home", "course" or "toy" (visit.dest says where it lies).
func leave(pet: Dictionary, then := "") -> void:
	pet.visit.then = then
	pet.visit.hurry = true


# The thing is gone or moved. Straight down on the ground again.
func drop(pet: Dictionary) -> void:
	var v: Dictionary = pet.visit
	pet.visit = {}
	pet.node.position = v.door
	pet.node.rotation.x = 0
	pet.node.scale = Vector3.ONE * pet.node.size * home.BIG
	pet.node.speed = 0.0


# How high the thing is at a point, measured on the model itself. cap: look no higher than this, for beds under a roof.
func top(v: Dictionary, x: float, z: float, cap := 9.0) -> float:
	var model: String = v.spot.get("model", "")
	if model == "":
		return FLOOR
	if !solids.has(model):
		solids[model] = Kit.mesh(model).generate_triangle_mesh()
	var hit: Dictionary = solids[model].intersect_ray(Vector3(x, minf(cap, 6.0), z), Vector3.DOWN)
	return maxf(FLOOR, hit.position.y + .01) if !hit.is_empty() else FLOOR


func point(v: Dictionary, x: float, z: float, y := FLOOR) -> Vector3:
	return v.at * Vector3(x, y, z)


func swing(node: Node3D, yaw: float, dt: float, quick := 9.0) -> float:
	var off := angle_difference(node.rotation.y, yaw)
	node.rotation.y += clampf(off * (1 - exp(-dt * quick)), -7 * dt, 7 * dt)
	return absf(off)


# One stretch on foot. through: another stretch follows, so no braking.
func walk(node: Node3D, to: Vector3, pace: float, dt: float, through: bool) -> bool:
	var way := Vector2(to.x - node.position.x, to.z - node.position.z)
	var left := way.length()
	if left < (.16 if through else .05):
		return true
	var off := swing(node, atan2(way.x, way.y), dt, 9)
	node.pose = "stand"
	var goal := (pace if through else minf(pace, left * 4 + .22)) * (1 - smoothstep(.5, 1.6, off))
	node.speed = move_toward(node.speed, goal, dt * 7)
	var go := way / left * minf(left, node.speed * dt)
	node.position += Vector3(go.x, 0, go.y)
	return false


func next(pet: Dictionary) -> void:
	var v: Dictionary = pet.visit
	v.i += 1
	v.t = 0.0
	v.beat = 0
	v.from = pet.node.position
	if v.hurry and v.i < v.exit and !v.far.is_finite():
		v.i = v.exit
	if v.i >= v.exit:
		v.leaving = true
	if v.i >= v.steps.size():
		finish(pet)


func finish(pet: Dictionary) -> void:
	var v: Dictionary = pet.visit
	pet.visit = {}
	pet.node.position.y = FLOOR
	pet.node.rotation.x = 0
	pet.node.speed = 0.0
	pet.node.scale = Vector3.ONE * pet.node.size * home.BIG
	pet.abed = false
	if v.far.is_finite():
		home.reserve(pet, Vector2i(floori(v.far.x), floori(v.far.z)))
	home.settle(pet)
	# Once more! The young ones nearly always.
	if v.then == "" and pet.get("pal", {}).is_empty() and !v.hurry and !v.far.is_finite() and v.steps.any(func(s): return s[0] in ["bounce", "leap", "sink"] or s[0] == "be" and s[1] == "dig") and home.rng.randf() < .62 - .5 * pet.node.elder and begin(pet, v.spot):
		return
	if v.then == "home":
		home.go_home(pet)
	elif v.then == "pal" and !pet.pal.is_empty():
		home.pals.walk(pet, v.dest, true)
	elif v.then == "course" and !home.course.is_empty():
		home.to_course(pet)
	elif v.then == "toy" and !pet.toy.is_empty():
		home.travel(pet, v.dest)
		pet.rush = true
		if pet.path.is_empty():
			pet.toy.left = 5.0


# Somebody else from the same yard right in front: wait a moment.
func crowded(pet: Dictionary, to: Vector3) -> bool:
	var node: Node3D = pet.node
	var ahead := node.position.move_toward(to, .5)
	for other in home.pets:
		if other != pet and other.node.position.distance_squared_to(ahead) < .42 and other.node.position.distance_squared_to(node.position) > other.node.position.distance_squared_to(ahead):
			return true
	return false


func move(pet: Dictionary, dt: float) -> void:
	dt = minf(dt, .05)
	var v: Dictionary = pet.visit
	var node: Node3D = pet.node
	var s: Array = v.steps[v.i]
	v.t += dt
	var tilt := 0.0
	var big: Vector3 = Vector3.ONE * node.size * home.BIG
	node.scale = node.scale.lerp(big * float(v.duck), 1 - exp(-dt * 9))
	var legs: float = 1.0 - .38 * node.elder
	match s[0]:
		"go", "run", "climb", "slip", "home", "far":
			var last: bool = s[0] in ["home", "far"]
			var to: Vector3 = v.door if s[0] == "home" else v.far if s[0] == "far" else point(v, s[1], s[2])
			if last and node.position.y > .13:
				# Down from something: a jump, not a slide through the air.
				leap(pet, to, .22, dt)
				return
			if v.wait < 2.5 and s[0] in ["go", "home", "far"] and crowded(pet, to):
				v.wait += dt
				node.speed = 0.0
				return
			var follow: Array = v.steps[v.i + 1] if v.i + 1 < v.steps.size() else ["be"]
			var through: bool = follow[0] in ["go", "run", "home", "far"] and s[0] in ["go", "run", "slip"]
			var pace: float = {"go": 1.05, "run": 2.2, "climb": .95, "slip": 2.6, "home": 1.1, "far": 1.1}[s[0]]
			if walk(node, to, pace * legs, dt, through):
				next(pet)
			if s[0] == "slip":
				node.pose = "lie"
			var on: bool = s[0] in ["climb", "slip"] or s[0] == "run" and s.size() > 3
			var here: Vector3 = v.at.affine_inverse() * node.position
			var cap: float = s[3] if s.size() > 3 and s[0] != "run" else 9.0
			var y := top(v, here.x, here.z, cap) if on else FLOOR
			node.position.y = lerpf(node.position.y, y, 1 - exp(-dt * 14))
			if on:
				# The body follows the slope.
				var nose: Vector3 = v.at.basis.inverse() * Vector3(sin(node.rotation.y), 0, cos(node.rotation.y)) * .30
				tilt = -atan2(top(v, here.x + nose.x, here.z + nose.z, cap) - top(v, here.x - nose.x, here.z - nose.z, cap), .60)
				if absf(tilt) > .75:
					tilt = 0.0
		"turn":
			node.pose = "stand"
			node.speed = 0.0
			if swing(node, v.at.basis.get_euler().y + float(s[1]), dt, 10) < .06 or v.t > 1.2:
				next(pet)
		"face":
			# Towards whoever is watching: the camera always looks the same way.
			node.pose = "stand"
			node.speed = 0.0
			if swing(node, VIEW + .25 * sin(pet.id * 2.4), dt, 8) < .06 or v.t > 1.0:
				next(pet)
		"duck":
			v.duck = float(s[1])
			next(pet)
		"hop":
			leap(pet, point(v, s[1], s[2], top(v, s[1], s[2], s[3] if s.size() > 3 else 9.0)), .26, dt)
			return
		"sink":
			leap(pet, point(v, s[1], s[2], s[3]), .42, dt)
			return
		"leap":
			leap(pet, point(v, s[1], s[2]), s[3], dt)
			return
		"splash":
			spray(node.position + Vector3(0, .25, 0), 26)
			next(pet)
		"bounce":
			# Higher and higher, and a whole turn on the last ones.
			var no: int = v.beat
			var high := .30 + .09 * no
			var said := Leap.bounce(node, v.from.y, high, v.t)
			if no >= int(s[1]) - 2 and v.t > Leap.PRESS:
				node.rotation.y += TAU / (Leap.length(high) - Leap.PRESS) * dt
			if said == Leap.DONE:
				node.position.y = v.from.y
				v.t = 0.0
				v.beat += 1
				node.joy = maxf(node.joy, .8)
				if v.beat >= int(s[1]) or v.hurry:
					node.rotation.y = wrapf(node.rotation.y, -PI, PI)
					next(pet)
		"den":
			# Up to the door, round to face the yard, and backwards in.
			var out: Vector3 = point(v, s[1], float(s[2]) + .58)
			if v.beat == 0:
				if walk(node, out, 1.0 * legs, dt, false) or v.t > 9:
					v.beat = 1
					v.t = 0.0
			elif v.beat == 1:
				node.pose = "stand"
				node.speed = .25
				if swing(node, v.at.basis.get_euler().y, dt, 6) < .05 or v.t > 2.0:
					v.beat = 2
			else:
				var goal := point(v, s[1], s[2], .06)
				node.speed = .35
				node.position = node.position.move_toward(goal, dt * .42)
				if node.position.distance_to(goal) < .01:
					node.speed = 0.0
					v.ahead = out
					next(pet)
		"rest":
			node.speed = 0.0
			if s[1] != "den" and v.beat == 0 and v.t < 1.1:
				# Finds its place first: lengthwise on a long bed, else with the face to the yard.
				var yaw: float = VIEW + .5 * sin(pet.id * 2.4)
				if s[1] == "long":
					var along: float = v.at.basis.get_euler().y + PI / 2
					yaw = along if absf(angle_difference(along, VIEW)) < PI / 2 else along + PI
				node.pose = "stand"
				if swing(node, yaw, dt, 8) > .08:
					return
			if home.asleep(pet):
				if v.beat != 1:
					v.beat = 1
					pet.abed = true
					node.pose = "sleep" if s[1] == "den" or pet.id % 2 == 0 else "curl"
			elif v.beat != 2:
				v.beat = 2
				pet.abed = false
				v.t = home.rng.randf_range(-22, -8)
				# Trust shows: only those who feel at home stretch right out.
				node.pose = ["lie", "curl"][home.rng.randi_range(0, 1)] if home.trust(pet) < 60 else ["lie", "lie", "sleep"][home.rng.randi_range(0, 2)] if s[1] == "den" else (["loaf", "curl", "lie", "groom"] if pet.cat else ["lie", "curl", "sploot", "lie"])[home.rng.randi_range(0, 3)]
			elif v.t > 0 or v.hurry:
				if v.ahead.is_finite():
					# Out through the door the way it lies.
					v.steps.insert(v.i + 1, ["ahead"])
					v.exit = v.i + 1
				next(pet)
		"ahead":
			if walk(node, v.ahead, .8 * legs, dt, true):
				next(pet)
			node.position.y = lerpf(node.position.y, FLOOR, 1 - exp(-dt * 10))
		"be":
			node.speed = 0.0
			node.pose = s[1]
			var mood: String = s[3]
			if mood == "glad" and v.beat == 0:
				v.beat = 1
				node.joy = 1.4
			elif mood in ["wet", "drip"]:
				if mood == "wet" and node.state.wet < .55:
					node.state.wet = .6
					node.paint()
				if int(v.t * 3) != int((v.t - dt) * 3) and s[1] != "sit":
					spray(node.position + Vector3(0, .30, 0), 12)
			if v.t > float(s[2]) or v.hurry and v.t > .4:
				if mood == "drip":
					node.state.wet = 0.0
					node.paint()
				next(pet)
	node.rotation.x = lerpf(node.rotation.x, tilt, 1 - exp(-dt * 9))


# Looks where to go, crouches, and up and over. views/leap.gd does the flying.
func leap(pet: Dictionary, to: Vector3, high: float, dt: float) -> void:
	var v: Dictionary = pet.visit
	var node: Node3D = pet.node
	if v.beat == 0:
		v.beat = 1
		v.t = 0.0
		v.from = node.position
		v.jump = {}
	var way := Vector2(to.x - v.from.x, to.z - v.from.z)
	node.rotation.x = lerpf(node.rotation.x, 0, 1 - exp(-dt * 9))
	if way.length() > .1 and (v.jump.is_empty() or v.jump.t < v.jump.ready):
		if swing(node, atan2(way.x, way.y), dt, 12) > .30 and v.jump.is_empty() and v.t < 1.0:
			node.speed = 0.0
			node.pose = "stand"
			return
	if v.jump.is_empty():
		v.jump = Leap.plan(node, to, high, .30 if pet.cat and to.y > v.from.y + .1 else 0.0)
	if Leap.go(node, v.jump, dt) == Leap.DONE:
		node.position = to
		next(pet)


# Water that flies.
func spray(at: Vector3, much: int) -> void:
	if home.reduced or home.wide > 24:
		return
	if drops.is_empty():
		for i in 3:
			var p := CPUParticles3D.new()
			home.add_child(p)
			var ball := SphereMesh.new()
			ball.radius = .028
			ball.height = .056
			ball.radial_segments = 6
			ball.rings = 3
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color("d8f4fa")
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			ball.material = mat
			p.mesh = ball
			p.emitting = false
			p.one_shot = true
			p.explosiveness = .92
			p.lifetime = .62
			p.direction = Vector3.UP
			p.spread = 62
			p.initial_velocity_min = 1.0
			p.initial_velocity_max = 2.3
			p.gravity = Vector3(0, -7.5, 0)
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
			p.emission_sphere_radius = .22
			p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			drops.append(p)
	var p := drops[next_drops % drops.size()]
	next_drops += 1
	p.amount = much
	p.position = at
	p.restart()
