extends RefCounted
# Tapered, curved strokes in local bone space. A paw is one draw, as is a pair of whisker pads.
static var paw: ArrayMesh
static var whiskers: ArrayMesh


static func stroke(surface: SurfaceTool, start: Vector3, along: Vector3, bend: Vector3, radius: float) -> void:
	var axis := along.normalized()
	var right := axis.cross(Vector3.UP).normalized()
	var up := right.cross(axis)
	var rings := []
	for i in 6:
		var t := i / 5.0
		var centre := start + along * t + bend * t * t
		var ring := []
		for j in 8:
			var a := j * TAU / 8.0
			var normal := cos(a) * right + sin(a) * up
			ring.append([centre + normal * radius * (1 - t * t * .96), normal])
		rings.append(ring)
		if i == 0:
			continue
		for j in 8:
			var k := (j + 1) % 8
			for v: Array in [rings[i-1][j], ring[j], ring[k], rings[i-1][j], ring[k], rings[i-1][k]]:
				surface.set_normal(v[1])
				surface.add_vertex(v[0])


static func finish(surface: SurfaceTool, tone: Color) -> ArrayMesh:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tone
	mat.roughness = .53
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	surface.set_material(mat)
	surface.index()
	return surface.commit()


static func tips() -> ArrayMesh:
	if paw == null:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in [-1, 0, 1]:
			stroke(surface, Vector3(i * .53, 0, 0), Vector3(i * .08, .015, 1), Vector3(0, -.22, 0), .145)
		paw = finish(surface, Color("95746a"))
	return paw


static func feelers() -> ArrayMesh:
	if whiskers == null:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for side in [-1, 1]:
			for i in [-1, 0, 1]:
				stroke(surface, Vector3(side * .21, i * .044, 0), Vector3(side * 1.06, .14 + i * .12, .20), Vector3(0, -.19, -.33), .007)
		whiskers = finish(surface, Color("dfd5c3"))
	return whiskers


# A cloth wound four times round the lower part of a leg, from LOW to HIGH between ankle and knee. It is measured on the leg
# itself and moves with the same joints as the skin under it.
const LOW := .02
const HIGH := .62


static func cloth(arrays: Array, foot: Vector3, knee: Vector3, coat: float, thick: float, leg: Array) -> ArrayMesh:
	const SPANS := 9
	const RINGS := SPANS * 3 + 1
	const ROUND := 20
	const TURNS := 4.0
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var joints: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var pull: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var hair: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] else PackedColorArray()
	var order: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] else PackedInt32Array(range(points.size()))
	var per := joints.size() / points.size()
	var axis := (knee - foot).normalized()
	var long := foot.distance_to(knee)
	# A dachshund has next to no lower leg. There the cloth goes round the middle of the paw instead.
	var short := smoothstep(1.30, 1.08, long / thick)
	axis = axis.lerp(Vector3(0, .50, -.86), short).normalized()
	foot += Vector3(0, -.32, .52) * thick * short
	var low := lerpf(long * LOW, -thick * .50, short)
	var high := lerpf(maxf(long * HIGH, low + thick * .9), thick * .62, short)
	var right := axis.cross(Vector3.BACK).normalized()
	var ahead := right.cross(axis)
	# Only the triangles of this leg, near the place where the cloth goes.
	var near: Array[int] = []
	for i in range(0, order.size(), 3):
		if points[order[i]].distance_squared_to(foot) > thick * thick * 12 + high * high:
			continue
		var mid := (points[order[i]] + points[order[i + 1]] + points[order[i + 2]]) / 3.0 - foot
		var up := mid.dot(axis)
		if up < low - thick or up > high + thick or (mid - axis * up).length() > thick * 2.2:
			continue
		var own := 0.0
		for k in per:
			if joints[order[i] * per + k] in leg:
				own += pull[order[i] * per + k]
		if own > .5:
			near.append(i)
	var parts := []
	parts.resize(Mesh.ARRAY_MAX)
	var out := PackedVector3Array()
	var ways := PackedVector3Array()
	var along := PackedVector2Array()
	var bone := PackedInt32Array()
	var weight := PackedFloat32Array()
	var reach: Array[PackedFloat32Array] = []
	var grip: Array = []
	# Every third ring is measured. The ones between follow from them.
	for i in SPANS + 1:
		var centre := foot + axis * lerpf(low, high, i / float(SPANS))
		var ring := PackedFloat32Array()
		var held := []
		for j in ROUND:
			var shared: Dictionary = {}
			var a := j * TAU / ROUND
			var way := right * cos(a) + ahead * sin(a)
			var far := INF
			var rough := 0.0
			for t in near:
				var hit: Variant = Geometry3D.ray_intersects_triangle(centre, way, points[order[t]], points[order[t + 1]], points[order[t + 2]])
				if hit == null or centre.distance_to(hit) > far:
					continue
				shared.clear()
				var v := order[t]
				for k in [1, 2]:
					if points[order[t + k]].distance_squared_to(hit) < points[v].distance_squared_to(hit):
						v = order[t + k]
				far = centre.distance_to(hit)
				rough = (hair[v].a if hair.size() else 1.0) * coat
				for k in per:
					if pull[v * per + k] > 0 and joints[v * per + k] in leg:
						shared[joints[v * per + k]] = pull[v * per + k]
			# Where the leg has no skin of its own, as up against the chest, the cloth goes on as it was.
			if shared.is_empty():
				far = ring[-1] if j > 0 else reach[-1][0] if i > 0 else thick
				rough = 0.0
				shared = held[-1] if j > 0 else grip[-1][0] if i > 0 else {leg[0]: 1.0}
			ring.append(minf(far, thick * 1.5) + rough)
			held.append(shared)
		reach.append(ring)
		grip.append(held)
	for i in RINGS:
		var u := i / float(RINGS - 1)
		var centre := foot + axis * lerpf(low, high, u)
		for j in ROUND + 1:
			var a := j * TAU / ROUND
			# Even with its neighbours, so toes and tufts do not show through and the cloth bends softly.
			var far := 0.0
			var shared: Dictionary = {}
			for di in [-1, 0, 1]:
				for dj in [-1, 0, 1]:
					var spot := clampf(i / 3.0 + di * .5, 0, SPANS)
					var under := mini(int(spot), SPANS - 1)
					var side := posmod(j + dj, ROUND)
					far += lerpf(reach[under][side], reach[under + 1][side], spot - under) / 9.0
					for q in 2:
						var share := spot - under if q == 1 else 1.0 - spot + under
						for n: int in grip[under + q][side]:
							shared[n] = float(shared.get(n, 0.0)) + grip[under + q][side][n] * share
			var names := shared.keys()
			names.sort_custom(func(x, y): return shared[x] > shared[y])
			names.resize(mini(names.size(), 4))
			var total := 0.0
			for n: int in names:
				total += shared[n]
			var turn := fposmod(u * TURNS + a / TAU, 1.0)
			var way := right * cos(a) + ahead * sin(a)
			out.append(centre + way * (far + thick * (.075 + .05 * short + .055 * turn) * (1.0 - .75 * pow(absf(u * 2 - 1), 8))))
			ways.append((way + axis * (.5 - turn) * .9).normalized())
			along.append(Vector2(u * TURNS, a / TAU))
			for k in 4:
				bone.append(names[k] if k < names.size() else 0)
				weight.append(shared[names[k]] / total if k < names.size() else 0.0)
	var index := PackedInt32Array()
	for i in RINGS - 1:
		for j in ROUND:
			var q := i * (ROUND + 1) + j
			index.append_array([q, q + ROUND + 2, q + ROUND + 1, q, q + 1, q + ROUND + 2])
	parts[Mesh.ARRAY_VERTEX] = out
	parts[Mesh.ARRAY_NORMAL] = ways
	parts[Mesh.ARRAY_TEX_UV] = along
	parts[Mesh.ARRAY_BONES] = bone
	parts[Mesh.ARRAY_WEIGHTS] = weight
	parts[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, parts)
	return mesh
