extends SceneTree


func _initialize():
	run.call_deferred()


func shoot(name):
	await create_timer(.48).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://build/" + name + ".jpg", .96)


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(390, 844)
	seed(121)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.set_process(false)
	var s = m.game.state
	s.pet_levels[2] = 4
	s.copies[2] = 2
	var u = m.ui
	u.open(1)
	u.panel.choose(2)
	await shoot("chip")
	u.open(14)
	await shoot("suite")
	m.stage_demo(13)
	m.set_team([4, 25, 27, 28, 29])
	await shoot("group")
	s.pets = range(30)
	var ids = [10] if "--old" in OS.get_cmdline_user_args() else range(30)
	for id in ids:
		s.receipt = [[id, true, 0]]
		u.open(15)
		var shell = u.panel.egg_model
		var vp = u.panel.viewport
		shell.elapsed = 1.8
		shell.set_process(false)
		shell._process(0.)
		u.panel.results(id)
		if id == 10:
			await shoot("mouse")
		for angle in [0., PI / 2., PI * 1.5]:
			shell.elapsed = 1.8 + angle / 3.
			shell._process(0.)
			await process_frame
			await RenderingServer.frame_post_draw
			await process_frame
			await RenderingServer.frame_post_draw
			var rect = vp.get_texture().get_image().get_used_rect()
			print(
				"FIT ",
				id,
				" ",
				maxf(float(rect.size.x) / vp.size.x, float(rect.size.y) / vp.size.y),
				" ",
				rect
			)
		u.open(2)
		assert(vp.render_target_update_mode == SubViewport.UPDATE_DISABLED)
		await process_frame
	quit()
