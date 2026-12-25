extends SceneTree
# A real yard with uncleared bushes, played again from many starting points. In the narrow places animals meet head on.
# Everybody must get somewhere: nobody may pace round a house for ever, stand inside one or be left behind when the
# whistle blows. Needs no server: meet.json is the state from tests/yard.gd.
const Residents = preload("res://views/residents.gd")
const Life = preload("res://domain/life.gd")
const YARDS = 60


func _initialize() -> void:
	start.call_deferred()


func start() -> void:
	var s: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/meet.json"))
	var around := {"toys": s.toys, "bowls": s.bowls, "built": s.built, "sites": s.sites, "now": 0}
	var walls := 0
	var longest := 0.0
	var pacing := 0
	var late := 0
	var sent := 0
	var lost := 0
	var slowest := 0.0
	for n in YARDS:
		var pack: Node3D = Residents.new()
		root.add_child(pack)
		var list: Array = s.residents.filter(func(c): return !c.get("partner", false)).duplicate(true)
		pack.sync(list, s.ground, Life.level_of(int(s.xp)), false, -1, s.cleared, around)
		pack.rng.seed = n
		# What bodies.gd fills in when the game runs: the animals, and the player, who starts out standing in a gap.
		var person := Node3D.new()
		pack.add_child(person)
		if n % 4:
			person.position = Vector3(.5, 0, 4.5)
		while person.position == Vector3.ZERO or pack.grid.is_point_solid(Vector2i(person.position.floor().x, person.position.floor().z)):
			person.position = Vector3(pack.rng.randi_range(-12, 8) + .5, 0, pack.rng.randi_range(1, 8) + .5)
		pack.blockers = pack.pets.map(func(p): return [p.node, .3, 1.0]) + [[person, .27, .7]]
		var going := {}
		var most := 0.0
		for tick in 8000:
			pack._process(.05)
			for pet: Dictionary in pack.pets:
				if pack.grid.is_point_solid(Vector2i(floori(pet.node.position.x), floori(pet.node.position.z))):
					walls += 1
				going[pet.id] = going.get(pet.id, 0.0) + .05 if !pet.path.is_empty() else 0.0
				most = maxf(most, going[pet.id])
		longest = maxf(longest, most)
		pacing += int(most > 120)
		pack.call_home()
		for tick in 1800:
			pack._process(.05)
			if pack.pets.all(func(p): return p.called == 0):
				break
		late += pack.pets.filter(func(p): return p.called > 0).size()
		# "Run course" on the card: whoever is sent goes over the bar, also when somebody is in the way.
		for pet: Dictionary in pack.pets.duplicate():
			if pack.asleep(pet) or pack.nursing(pet) or pet.twin:
				continue
			pack.run_course(pet.id)
			var top := 0.0
			var spent := 0.0
			while spent < 90 and top < .4:
				pack._process(.05)
				spent += .05
				top = maxf(top, pet.node.position.y)
			sent += 1
			slowest = maxf(slowest, spent if top > .4 else 0.0)
			if top < .4:
				lost += 1
				if lost < 12:
					print("yard %d, animal %d gave up at %s, course %s, path %d, attempts %d, person %s" % [n, pet.id, pet.node.position, pet.course, pet.path.size(), pet.attempts, person.position])
		pack.free()
	print("%d of %d yards with somebody pacing, longest walk %.0f s, %d inside a wall, %d not home after the whistle, %d of %d never ran the course, slowest %.0f s" % [pacing, YARDS, longest, walls, late, lost, sent, slowest])
	if walls or pacing or late or lost:
		printerr("ERROR: meet")
		quit(1)
		return
	print("PASS meet • %d yards, longest walk %.0f s" % [YARDS, longest])
	quit()
