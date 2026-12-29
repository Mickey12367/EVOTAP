extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(270, 480)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var suite = m.suite
	suite.begin(m, true)
	await create_timer(2.).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://build/yard-D.jpg")
	while suite.running:
		await process_frame
	print(suite.summary())
	var r = suite.reports[0]
	assert(r.credited == 340 and r.sent == 340)
	var out = FileAccess.open("res://build/D.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(r))
	out.close()
	m.stage_demo(5)
	m.set_team([0])
	m.game.state.quality = 2
	m.apply_settings()
	await create_timer(.8).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://build/yard-manual.jpg")
	quit()
