extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	seed(3030)
	root.size = Vector2i(270, 480)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.set_team([0, 1, 2, 3, 4])
	m.game.state.quality = 2
	m.apply_settings()
	root.scaling_3d_scale = 1.
	await create_timer(5).timeout
	var prev = Time.get_ticks_usec()
	for part in 45:
		var frames = []
		var start = prev
		var sent = 0
		while prev - start < 20000000:
			await process_frame
			var now = Time.get_ticks_usec()
			frames.append((now - prev) * .001)
			prev = now
			while sent < mini(100, int((prev - start) / 200000)):
				m.strike(0)
				sent += 1
		frames.sort()
		print(
			"SOAK ",
			part,
			" ",
			frames.size() * 1e6 / (prev - start),
			" ",
			frames[ceili(.95 * frames.size()) - 1],
			" ",
			m.game.state.taps,
			" ",
			get_node_count(),
			" ",
			OS.get_static_memory_usage(),
			" ",
			root.find_children("*", "Camera3D", true, false).size(),
			" ",
			root.find_children("*", "SubViewport", true, false).size()
		)
	quit()
