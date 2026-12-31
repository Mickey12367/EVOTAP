extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.simulate()
	m.set_process(false)
	await process_frame
	var g = m.game
	var b = m.Game.new(true, true)
	for model in [g, b]:
		model.state.extras.jubilee = 2
		model.state.fx = false
		model.state.vibrate = false
		model.state.levels[3] = 16
		model.rewards.clock = 1900022400
		model.rewards.rng.seed = 1234
		model.life.rng.seed = 132
		model.state.book = {}
		model.rewards.ensure()
	var pos = m.world.cam.unproject_position(m.world.coin.position)
	var event = InputEventScreenTouch.new()
	event.position = pos
	var synthetic = InputEventMouseButton.new()
	synthetic.button_index = 1
	synthetic.device = -1
	synthetic.pressed = true
	synthetic.position = pos
	var bonuses = 0
	var input_bonuses = 0
	for i in 1000:
		seed(97631 + i)
		b.hit()
		bonuses += int(b.milestone)
		seed(97631 + i)
		event.pressed = true
		root.push_input(event, true)
		event.pressed = false
		root.push_input(event, true)
		root.push_input(synthetic, true)
		input_bonuses += int(g.milestone)
		g.tick(.25)
		if i % 4 == 3:
			b.tick(1)
	assert(g.state.taps == 1000 and g.streak == b.streak and g.state.crits == b.state.crits)
	assert(
		(
			g.total.cmp(b.total) == 0
			and g.state.xp == b.state.xp
			and bonuses == 10
			and input_bonuses == 10
		)
	)
	assert(
		g.rewards.ready().map(func(v): return v.id) == b.rewards.ready().map(func(v): return v.id)
	)
	print(
		"PASS 1000 viewport touches + emulated mouse, 4 Hz, combo ",
		g.streak,
		" crit ",
		g.state.crits,
		" jubilee ",
		bonuses,
		" XP and rewards match"
	)
	quit()
