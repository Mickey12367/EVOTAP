extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var original = m.Game.new()
	m.normal_game = original
	var demo = m.game
	var suite = m.suite
	m.set_process(false)
	for mode in [1, 2]:
		suite.begin(m, false, mode)
		while suite.running:
			var trial = suite.trial
			for i in trial.length_s():
				trial.started = Time.get_ticks_usec() - (i + 1) * 1000000 - 1
				trial.prev = Time.get_ticks_usec() - 16667
				suite.tick(m)
				if mode == 1:
					if i == 28:
						assert(m.game.state.opened == 11 and m.game.state.pet_levels[2] == 2)
					if i == 35:
						assert(m.game.state.stage == 13 and m.world.pets.size() == 5)
					if i == 45:
						assert(not m.game.demo and m.game.state.pets.is_empty())
				await process_frame
			assert(suite.reports.back().credited == (160 if mode == 1 else 75))
		assert(
			(
				m.normal_game == original
				and m.game == demo
				and original.state.taps == 0
				and original.state.gift < 0
			)
		)
		print("PASS ", mode, " ", suite.reports.size())
	suite.begin(m, false, 1)
	suite.stop.pressed.emit()
	assert(not suite.running and m.game == demo and m.normal_game == original)
	print("STOP PASS")
	# The accelerated scenario can finish before the real audio clock.
	var deadline = Time.get_ticks_msec() + 1500
	while Time.get_ticks_msec() < deadline and m.audio.players.any(func(p): return p.playing):
		await process_frame
	assert(not m.audio.players.any(func(p): return p.playing))
	m.queue_free()
	await process_frame
	await process_frame
	quit()
