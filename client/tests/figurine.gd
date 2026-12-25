extends SceneTree
# Bakes a few of the animals, sitting still, for the small figures that belong to things on the island: statues, a music
# box, a winners' stand. Writes .local/figurines.json: points, triangles and which colour each point has.
# tools/blender/decor.py sets them into the models. bash tools/figurines.sh
const DOGS = ["cavalier", "golden", "beagle", "collie", "westie"]
const CATS = ["housecat", "persian", "tuxedo", "siamese", "orange"]


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	var breeds := preload("res://domain/breeds.gd")
	var out := {}
	for kind: String in DOGS + CATS:
		var cat := kind in CATS
		var of: Dictionary = (breeds.CATS if cat else breeds.DOGS).filter(func(b): return b.id == kind)[0]
		var pet: Node3D = preload("res://views/animal.gd").new()
		root.add_child(pet)
		pet.setup(of, cat) if pet.has_method("setup") else pet.apply(of, cat)
		pet.pose = "sit"
		pet.reduced = false
		pet.position = Vector3(0, 0, 0)
		for i in 90:
			await process_frame
		var fur: ShaderMaterial = pet.fur
		var paint: Image = fur.get_shader_parameter("coat").get_image()
		if paint.is_compressed():
			paint.decompress()
		var tones: Array = ["base", "mark", "pale"].map(func(k):
			var c: Variant = fur.get_shader_parameter(k)
			return Color(c.x, c.y, c.z) if c is Vector3 else c)
		var points: Array = []
		var tri: Array = []
		var colours: Array = []
		var parts: Array = []
		for part in ["body", "eyes", "nose"]:
			var m: MeshInstance3D = pet.bones.find_child(part, true, false)
			var a: Array = m.mesh.surface_get_arrays(0)
			var first := points.size()
			var rest: Array = []
			for b in m.skin.get_bind_count():
				var bone: int = m.skin.get_bind_bone(b)
				if bone < 0:
					bone = pet.bones.find_bone(m.skin.get_bind_name(b))
				rest.append(pet.bones.get_bone_global_pose(bone) * m.skin.get_bind_pose(b))
			var each: int = a[Mesh.ARRAY_WEIGHTS].size() / a[Mesh.ARRAY_VERTEX].size()
			for i in a[Mesh.ARRAY_VERTEX].size():
				var p := Vector3.ZERO
				for j in each:
					var w: float = a[Mesh.ARRAY_WEIGHTS][i * each + j]
					if w > 0:
						p += rest[a[Mesh.ARRAY_BONES][i * each + j]] * a[Mesh.ARRAY_VERTEX][i] * w
				p = pet.bones.global_transform * p
				points.append([snappedf(p.x, .0001), snappedf(-p.z, .0001), snappedf(p.y, .0001)])
				if part == "body":
					var uv: Vector2 = a[Mesh.ARRAY_TEX_UV][i]
					var k := paint.get_pixel(clampi(int(uv.x * paint.get_width()), 0, paint.get_width() - 1), clampi(int(uv.y * paint.get_height()), 0, paint.get_height() - 1))
					var c: Color = tones[1] if k.r > .4 and k.r > k.g else tones[2] if k.g > .4 else tones[0]
					colours.append(c.to_html(false))
				else:
					colours.append("2a2226" if part == "nose" else "1d1a1f")
			parts.append(tri.size())
			var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			for i in range(0, ix.size(), 3):
				tri.append([first + ix[i], first + ix[i + 2], first + ix[i + 1]])
		out[kind] = {"points": points, "tri": tri, "colours": colours, "parts": parts}
		print(kind, " ", points.size(), " points")
		pet.queue_free()
		await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../.local/"))
	var f := FileAccess.open(ProjectSettings.globalize_path("res://../.local/figurines.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(out))
	f.close()
	print("PASS figurines")
	quit()
