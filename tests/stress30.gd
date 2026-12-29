extends SceneTree


func _initialize():
	run.call_deferred()


func inventory():
	return [
		get_node_count(),
		root.find_children("*", "Camera3D", true, false).size(),
		root.find_children("*", "SubViewport", true, false).size(),
		root.find_children("*", "Skeleton3D", true, false).size(),
		OS.get_static_memory_usage(),
		root.find_children("*", "AudioStreamPlayer", true, false).size()
	]


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var u = m.ui
	var s = m.game.state
	s.pets = range(30)
	m.set_team(range(5))
	await create_timer(.5).timeout
	print("start ", inventory())
	for i in 100:
		u.open(1)
		u.set_tab(1)
		await process_frame
		u.select_pet(i % 30)
		assert(is_instance_valid(u.preview))
		await process_frame
		u.open(2)
		assert(u.preview == null)
		m.set_team(range(5).map(func(j): return (j + i) % 30))
		await process_frame
		if i % 10 == 9:
			await create_timer(.33).timeout
			var inv = inventory()
			print("cycle ", i + 1, " ", inv)
			assert(inv[1] == 1 and inv[2] == 0 and inv[3] == 5)
	var original = m.Game.new()
	m.normal_game = original
	for j in 10:
		m.switch_mode()
		await process_frame
		assert(m.game == original and not m.game.state.pets)
		m.switch_mode()
		await process_frame
	assert(m.game.demo)
	m.game.state.stage = 15
	m.game.money = m.Game.N.new(1e14)
	m.ui.open(1)
	m.ui.set_tab(2)
	m.ui.panel.buy(5, 10, 0)
	assert(m.ui.page == 15)
	var total = m.game.money
	m.ui.panel.results(m.game.state.receipt[0][0])
	m.ui.panel.done()
	assert(m.game.money.cmp(total) == 0 and m.game.state.opened == 10)
	m.ui.open(2)
	await create_timer(.4).timeout
	for i in 1000:
		m.strike(0)
	assert(m.game.state.taps == 1000 and not original.state.taps)
	print("STRESS PASS ", inventory())
	await create_timer(1.).timeout
	print("POST quiet ", m.audio.players.filter(func(p): return p.playing).size(), " ", inventory())
	assert(m.world.cam.current)
	m.queue_free()
	await process_frame
	await process_frame
	quit()
