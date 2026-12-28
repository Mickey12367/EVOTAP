extends SceneTree


# Fixed-step screen recording. Run under a graphical display, never --headless.
func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args() and Engine.max_fps >= 0)
	seed(694)
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.simulate()
	m.game.state.tutorial = true
	m.game.state.cat_notice = true
	m.set_team(range(5))
	m.game.state.quality = 1
	m.apply_settings()
	for i in 6:
		await process_frame
	var touch = InputEventScreenTouch.new()
	touch.pressed = true
	for frame in 660:
		if frame >= 465:
			touch.position = (
				m.world.cam.unproject_position(m.world.coin.position) + Vector2(53 * sin(frame), 0)
			)
			m._unhandled_input(touch)
		await process_frame
		await RenderingServer.frame_post_draw
		var img = root.get_texture().get_image()
		assert(img.save_jpg("res://build/frames/%04d.jpg" % frame, .96) == OK)
		if frame % 75 == 0:
			print("frame ", frame, " taps ", m.game.state.taps)
	assert(m.game.state.taps == 195)
	print("CAPTURE PASS")
	quit()
