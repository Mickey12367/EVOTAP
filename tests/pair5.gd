extends SceneTree
const A = preload("res://scripts/animal.gd")


func _initialize():
	assert("--demo" in OS.get_cmdline_user_args())
	run.call_deferred()


func run():
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.stage_demo(7)
	m.game.state.quality = 2
	m.game.state.fps = 60
	m.game.state.auto_quality = false
	m.apply_settings()
	root.scaling_3d_scale = .9
	for old in [true, false, false, true]:
		seed(544)
		m.ui.compare_models(old)
		assert(A.compare_rc4 == old)
		m.set_team([0, 3, 4, 1, 2])
		m.ui.hide_panel()
		await create_timer(2.).timeout
		var start = Time.get_ticks_usec()
		var last = start
		var frames = []
		while last - start < 10000000:
			await RenderingServer.frame_post_draw
			var now = Time.get_ticks_usec()
			frames.append((now - last) / 1000.)
			last = now
		frames.sort()
		print(
			"RC",
			4 if old else 5,
			" scale ",
			root.scaling_3d_scale,
			" FPS ",
			1e6 * frames.size() / (last - start),
			" p95 ",
			frames[ceili(.95 * frames.size()) - 1],
			" max ",
			frames.back()
		)
	m.switch_mode()
	assert(not A.compare_rc4)
	quit()
