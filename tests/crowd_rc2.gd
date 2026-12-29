extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	seed(86)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.stage_demo(13)
	m.set_team([4, 25, 27, 28, 29])
	var team = m.world.pets
	var dist = [0., 0., 0., 0., 0.]
	var min_screen = INF
	var min_gap = INF
	var overlaps = 0
	var prior = m.game.passive()
	for n in 3600:
		for i in 5:
			var a = team[i]
			var old = a.point()
			a.advance(1. / 30, team, 2)
			dist[i] += old.distance_to(a.point())
			for j in i:
				var b = team[j]
				var delta = a.point() - b.point()
				min_gap = minf(min_gap, delta.length() - a.radius - b.radius)
				var screen = (delta * Vector2(.79, .301)).length() / (a.radius + b.radius)
				if screen < .49:
					overlaps += 1
				min_screen = minf(screen, min_screen)
	assert(prior.cmp(m.game.passive()) == 0)
	assert(m.game.pets.apply(m.game.state.active))
	assert(prior.cmp(m.game.passive()) == 0)
	assert(dist.min() > 0 and min_gap >= 0 and overlaps == 0)
	print(
		"TEAM ",
		m.game.state.active,
		" income ",
		prior.detailed(),
		" mods ",
		m.game.pets.mods,
		" travel ",
		dist,
		" min_gap ",
		min_gap,
		" min_screen ",
		min_screen,
		" overlaps ",
		overlaps
	)
	quit()
