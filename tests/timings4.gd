extends SceneTree
# Cold/repeated CPU samples on a disposable Godot slot. No browser timing inferred.
const Game = preload("res://scripts/game.gd")
const Pet = preload("res://scripts/animal.gd")


func _initialize():
	assert(OS.get_environment("XDG_DATA_HOME").contains("evotap-qa"))
	var g = Game.new()
	g.PATH = "user://transaction-rc4"
	g.earn(Game.N.new(1e14))
	assert(g.adopt())
	g.state.stage = 13
	var probe = preload("res://scripts/gesture_check.gd").new()
	for j in 100:
		var count = [1, 3, 10][j % 3]
		var before = g.state.revision
		assert(g.pets.hatch(j % 6, count, before))
		assert(not g.pets.hatch(j % 6, count, before))
		probe.record("roll", g.pets.roll_us * .001)
		probe.record("write", g.pets.commit_us * .001)
		if not j:
			print("first roll/write us ", g.pets.roll_us, " ", g.pets.commit_us)
		var check = Game.new()
		check.PATH = g.PATH
		check.restore()
		if not j:
			print(
				"saved vs original ",
				JSON.stringify(check.state.receipt),
				" ",
				JSON.stringify(g.state.receipt)
			)
		assert(check.state.receipt == JSON.parse_string(JSON.stringify(g.state.receipt)))
		assert(check.state.opened == g.state.opened and check.state.revision == before + 1)
		g.state.receipt.clear()
		g.save()
	print("Hatches + restores ", g.state.opened)
	var cache
	for i in 30:
		cache = null
		for j in 2:
			var key = "cold" if not j else "cached"
			var t = Time.get_ticks_usec()
			var resource = load("res://assets/" + Pet.C.MESH[i] + "_detail.glb")
			cache = resource
			assert(cache)
			probe.record(key + " load", (Time.get_ticks_usec() - t) * .001)
			t = Time.get_ticks_usec()
			var mat = Pet.material()
			probe.record(key + " material", (Time.get_ticks_usec() - t) * .001)
			t = Time.get_ticks_usec()
			var pet = Pet.new()
			pet.setup(i, mat, 0, true)
			assert(pet.sk)
			probe.record(key + " instance", (Time.get_ticks_usec() - t) * .001)
			pet.free()
	for name in probe.samples:
		var a = probe.samples[name]
		a.sort()
		print(
			name,
			(
				" ms p50/95/max %.3f %.3f %.3f"
				% [a[ceili(.5 * a.size()) - 1], a[ceili(.95 * a.size()) - 1], a.back()]
			)
		)
	probe.free()
	quit()
