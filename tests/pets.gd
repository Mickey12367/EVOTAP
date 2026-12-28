extends SceneTree


# Deterministic simulated time with the same skeletons, steering and collision checks.
func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	seed(23456)
	var main = load("res://Main.tscn").instantiate()
	root.add_child(main)
	for rich in [true, false]:
		main.city(rich)
		main.set_team(range(5))
		var team = main.world.pets
		var seen = {}
		var travel = [0., 0., 0., 0., 0.]
		var minimum = 10.
		var income = main.game.passive().fmt()
		for frame in 7200:
			for p in team:
				var start = p.point()
				var phase = p.step_phase
				p.advance(1. / 24, team, 1)
				var distance = p.point().distance_to(start)
				travel[p.id] += distance
				assert(p.allowed(p.point()))
				assert((distance > 0) == (phase != p.step_phase))
				for other in team:
					if other == p:
						continue
					var clearance = p.point().distance_to(other.point()) - p.radius - other.radius
					assert(clearance >= -.00001)
					minimum = minf(minimum, clearance)
				seen[p.state] = true
			if frame % 12 == 0:
				var before = team.map(
					func(p): return [p.state, p.position, p.step_phase, p.rng.state]
				)
				main.strike(.04)
				assert(
					(
						before
						== team.map(
							func(p): return [p.state, p.position, p.step_phase, p.rng.state]
						)
					)
				)
				assert(income == main.game.passive().fmt())
		for i in travel:
			assert(i > 1.)
		print(
			"PETS PASS rich=",
			rich,
			" distance=",
			travel,
			" minimum clearance=",
			minimum,
			" states=",
			seen.keys()
		)
	main.queue_free()
	await process_frame
	await process_frame
	quit()
