extends RefCounted
# A young animal is not a small grown one. Legs, back and snout are short, the head is big, the belly round and the
# tail stubby. The same sculpted body is reshaped here together with its joints, so it walks, sits and wears clothes by
# the same rules as every other breed. Four shapes on the way to grown; the size changes a little every day.
const SHAPES := [[.58, 1.0], [.70, .74], [.84, .46], [1.0, .2]]
static var made: Dictionary = {}


# How much of a little one there is left in the shape, 0 when grown.
static func youth(grown: float) -> float:
	for s: Array in SHAPES:
		if grown < s[0]:
			return s[1]
	return 0.0


# Reshapes this animal and answers its new measures, in the same form as a breed.
static func reshape(of: Dictionary, bones: Skeleton3D, parts: Array, k: float, cat: bool) -> Dictionary:
	var key := "%s@%d" % [of.id, roundi(k * 100)]
	if !made.has(key):
		made[key] = make(of, bones, parts, k, cat)
	var it: Dictionary = made[key]
	for i in bones.get_bone_count():
		bones.set_bone_rest(i, Transform3D(Basis.IDENTITY, it.rest[i]))
	bones.reset_bone_poses()
	for p: MeshInstance3D in parts:
		p.mesh = it.mesh[String(p.name)]
		p.skin = it.skin[String(p.name)]
	return it.of


static func make(of: Dictionary, bones: Skeleton3D, parts: Array, k: float, cat: bool) -> Dictionary:
	var f: Array = of.fit
	var under := float(of.belly)
	var at := {}
	for i in bones.get_bone_count():
		at[bones.get_bone_name(i)] = bones.get_bone_global_rest(i).origin
	# Short-legged breeds have little to shorten.
	var short := 1.0 - k * (.30 if cat else lerpf(.12, .42, smoothstep(.12, .32, float(of.leg))))
	var form := Vector3(1 + .15 * k, short, 1 - .17 * k)
	var big := 1.0 + (.42 if cat else .46) * k
	var snout := 1.0 - (.12 if cat else .36) * k
	var stub := 1.0 - .36 * k
	var r := float(f[5])
	var middle := Vector3(0, f[4], f[3])
	var tall: bool = (at.earL as Vector3).y > middle.y + r * .5
	var ear := big * (1.0 - (.26 if tall else .14) * k)
	var body := func(p: Vector3) -> Vector3:
		return Vector3(p.x * form.x, p.y * short if p.y < under else p.y - under * (1 - short), p.z * form.z)
	var root: Vector3 = at.head
	var head: Vector3 = body.call(at.neck) + (root - at.neck) * Vector3(1, 1 - .30 * k, 1 - .15 * k)
	var skull := func(p: Vector3) -> Vector3:
		var d := p - middle
		if d.z > r * .5:
			d.z = r * .5 + (d.z - r * .5) * snout
		if d.y > 0:
			d.y *= 1 + .05 * k
		return head + (middle - root + d) * big
	var stem: Vector3 = at.tail1
	var tail: Vector3 = body.call(stem)
	# Where every joint goes, and which part of the body each joint moves.
	var moved := {}
	var group := {}
	for n: String in at:
		if n in ["head", "jaw", "lips"]:
			group[n] = 1
			moved[n] = skull.call(at[n])
		elif n.begins_with("ear"):
			group[n] = 2 if n == "earL" else 3
			moved[n] = skull.call(at[n])
		elif n.begins_with("tail"):
			group[n] = 4
			moved[n] = tail + (at[n] - stem) * stub
		else:
			group[n] = 0
			moved[n] = body.call(at[n])
	moved.head = head
	var out := {"rest": [], "mesh": {}, "skin": {}}
	# The collar stays around the same hairs as on a grown one, wherever they have moved.
	var ring := Vector3(0, f[1], f[0])
	var lean := (middle - ring).normalized()
	var around: Array = [Vector3.ZERO, Vector3.ZERO, 0]
	var hairs: Array = []
	for i in bones.get_bone_count():
		var up := bones.get_bone_parent(i)
		out.rest.append(moved[bones.get_bone_name(i)] - (moved[bones.get_bone_name(up)] if up >= 0 else Vector3.ZERO))
	for p: MeshInstance3D in parts:
		var eyes := String(p.name).to_lower().begins_with("eye")
		var skin := Skin.new()
		var groups := PackedInt32Array()
		for i in p.skin.get_bind_count():
			var n := String(p.skin.get_bind_name(i))
			if n == "":
				n = bones.get_bone_name(p.skin.get_bind_bone(i))
			skin.add_named_bind(n, Transform3D(Basis.IDENTITY, -moved[n]))
			groups.append(group[n])
		var from: Array = p.mesh.surface_get_arrays(0)
		var points: PackedVector3Array = from[Mesh.ARRAY_VERTEX]
		var ways: PackedVector3Array = from[Mesh.ARRAY_NORMAL]
		var joints: PackedInt32Array = from[Mesh.ARRAY_BONES]
		var pull: PackedFloat32Array = from[Mesh.ARRAY_WEIGHTS]
		var per := joints.size() / points.size()
		var ears := [Vector3.ZERO, Vector3.ZERO, at.earL, at.earR]
		var ears_to := [Vector3.ZERO, Vector3.ZERO, moved.earL, moved.earR]
		# The belly hangs a little rounder between the legs.
		var hind := float(at.pelvis.z)
		var fore := float(at.chest.z)
		# Big eyes: each of them a little wider and higher where it sits.
		var pupil := Vector3.ZERO
		if eyes:
			for q in points:
				pupil += Vector3(absf(q.x), q.y, 0) / points.size()
		for v in points.size():
			var share := [0.0, 0.0, 0.0, 0.0, 0.0]
			for j in per:
				var w := pull[v * per + j]
				if w > 0:
					share[groups[joints[v * per + j]]] += w
			var was := points[v]
			if eyes:
				var mine := Vector3(pupil.x * signf(was.x), pupil.y, was.z)
				was = mine + (was - mine) * (1 + .17 * k)
			var to := Vector3.ZERO
			if share[0] > 0:
				var q: Vector3 = body.call(was)
				var mid := smoothstep(hind - .05, hind + .12, was.z) * (1 - smoothstep(fore - .1, fore + .08, was.z))
				if was.y > under * .8 and mid > 0:
					var low := 1 - smoothstep(under, float(at.spine.y) + .05, was.y)
					q.y -= .035 * k * mid * low
					q.x *= 1 + .10 * k * mid
				to += q * share[0]
				ways[v] = (ways[v] / Vector3(form.x, short if was.y < under else 1.0, form.z)).normalized()
			if share[1] > 0:
				to += skull.call(was) * share[1]
			for e in [2, 3]:
				if share[e] > 0:
					to += (ears_to[e] + (was - ears[e]) * ear) * share[e]
			if share[4] > 0:
				to += (tail + (was - stem) * stub) * share[4]
			points[v] = to
			if absf((was - ring).dot(lean)) < .03 and was.distance_to(ring) < float(f[2]) * 1.3 and String(p.name) == "body":
				around[0] += was
				around[1] += to
				around[2] += 1
				hairs.append([was, to])
		from[Mesh.ARRAY_VERTEX] = points
		from[Mesh.ARRAY_NORMAL] = ways
		var mesh := ArrayMesh.new()
		var flags := Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if per == 8 else 0
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, from, [], {}, flags)
		out.mesh[String(p.name)] = mesh
		out.skin[String(p.name)] = skin
	var collar: Vector3 = body.call(ring)
	var wide := form.x
	if around[2]:
		var old: Vector3 = around[0] / around[2]
		collar = around[1] / around[2] + (ring - old)
		var more := 0.0
		for h: Array in hairs:
			more += absf(h[1].x) / maxf(.02, absf(h[0].x)) / around[2]
		wide = more
	collar.x = 0
	var face: Vector3 = skull.call(middle)
	out.of = of.duplicate()
	out.of.merge({
		"leg": body.call(Vector3(0, of.leg, 0)).y, "belly": under * short, "fluff": minf(1.0, float(of.fluff) + .22 * k),
		"fit": [collar.z, collar.y, float(f[2]) * wide * (1 + .05 * k), face.z, face.y, r * big], "shape": "%s@%d" % [of.id, roundi(k * 100)],
		"tall": tall, "paw_form": form
	}, true)
	return out
