extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.set_process(false)
	var demo = m.game
	var original = m.Game.new()
	m.normal_game = original
	var s = m.suite
	m.ui.open(14)
	s.begin(m)
	var g = m.game
	assert(g.daily_reward().detailed() == "7 188,48 ₽")
	var prior = g.money
	assert(g.gift() and not g.gift())
	var h = m.Game.new()
	h.PATH = g.PATH
	h.restore()
	assert(not h.gift() and h.money.cmp(prior.add(g.daily_reward())) == 0)
	for i in range(1, 16):
		g.state.stage = i
		assert(g.daily_reward().cmp(g.passive().mul(m.Game.N.new(60)))>=0 or g.daily_reward().detailed()==g.passive().mul(m.Game.N.new(60)).detailed())
		print("gift ", i, " ", g.daily_reward().detailed())
	assert(original.daily_reward().detailed() == "2 ₽")
	s.restart = true
	s.tick(m)
	for k in ["base", "A", "B", "C-close", "C-claim", "D", "E"]:
		assert(s.trial.scenario == k)
		var duration = s.trial.length_s()
		for sec in range(1, duration + 1):
			s.trial.started = Time.get_ticks_usec() - sec * 1000000
			s.trial.prev = Time.get_ticks_usec() - 16667
			s.tick(m)
			if sec == 50 and k == "B":
				assert(is_instance_valid(m.ui.preview))
			if sec == 53 and k == "B":
				assert(not is_instance_valid(m.ui.preview))
			await process_frame
		var r = s.reports.back()
		assert(r.sent == r.credited and r.sent == (100 if k == "base" else 340))
		assert(r.rows.back().stage == (6 if k == "D" else 5))
	assert(not s.running and m.game == demo and m.normal_game == original)
	assert(s.summary().contains("340/340"))
	s.begin(m, true)
	s.trial.started = Time.get_ticks_usec() - 25000000
	s.trial.prev = Time.get_ticks_usec() - 16667
	s.tick(m)
	assert(m.game.demo)
	s.stop.pressed.emit()
	await create_timer(.6).timeout
	assert(not s.running and m.game == demo and m.normal_game == original)
	assert(original.state.taps == 0 and original.state.gift < 1)
	m.queue_free()
	await process_frame
	await process_frame
	print("SUITE CONTROL, RESTORE AND DAILY PASS")
	quit()
