extends SceneTree


func _initialize():
	assert("--demo" in OS.get_cmdline_user_args())
	run.call_deferred()


func run():
	root.size = Vector2i(390, 844)
	seed(548)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.stage_demo(7)
	var s = m.game.state
	s.quality = 2
	s.fps = 60
	s.auto_quality = false
	s.scale3d = 90
	m.apply_settings()
	m.set_team([0, 3, 4, 1, 2])
	m.ui.hide_panel()
	await create_timer(5.).timeout
	var start = Time.get_ticks_usec()
	var last = start
	var frames = []
	var sent = 0
	while last - start < 20000000:
		await RenderingServer.frame_post_draw
		var now = Time.get_ticks_usec()
		frames.append((now - last) / 1000.)
		last = now
		while sent < mini(100, floori((last - start) * .000005)):
			m.strike(0)
			sent += 1
	frames.sort()
	print(
		"high ",
		root.size,
		" scale ",
		root.scaling_3d_scale,
		" taps ",
		s.taps,
		" pets ",
		m.world.pets.size(),
		" FPS ",
		1e6 * frames.size() / (last - start),
		" p95 ",
		frames[ceili(.95 * frames.size()) - 1],
		" max ",
		frames.back()
	)
	await create_timer(1.).timeout
	quit()
