extends SceneTree


func _initialize():
	assert("--demo" in OS.get_cmdline_user_args())
	run.call_deferred()


func run():
	root.size = Vector2i(390, 844)
	seed(1234)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.stage_demo(7)
	m.set_process(false)
	m.world.set_process(false)
	m.ui.hide_panel()
	for ids in [[0, 3, 4], [0, 3, 4, 6, 25]]:
		m.set_team(ids)
		m.ui.refresh()
		for p in m.world.pets:
			p.rotation.y = .35
			p.clock = .8
			p.pose()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://build/team%d.jpg" % ids.size(), .97)
	quit()
