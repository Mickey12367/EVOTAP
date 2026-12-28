extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(360, 800)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.set_process(false)
	m.game.state.pets = range(30)
	for i in 30:
		m.ui.select_pet(i)
		var pet = m.ui.preview
		var view = pet.get_viewport()
		await create_timer(.4).timeout
		var margin = 999
		for j in 12:
			pet.rotation.y = j * TAU / 12
			pet.clock = j * .38
			pet.pose()
			await process_frame
			await RenderingServer.frame_post_draw
			if j == 1:
				root.get_texture().get_image().save_jpg(
					"res://screenshots/v0.3.0/previews/%02d.jpg" % i, .91
				)
			var rect = view.get_texture().get_image().get_used_rect()
			assert(rect.has_area())
			margin = mini(
				margin,
				(
					[
						rect.position.x,
						rect.position.y,
						view.size.x - rect.end.x,
						view.size.y - rect.end.y
					]
					. min()
				)
			)
		print(i, " margin ", margin)
		if margin <= 0:
			push_error(str(i))
		m.ui.open(2)
		assert(view.render_target_update_mode == SubViewport.UPDATE_DISABLED)
		await create_timer(.3).timeout
		assert(not is_instance_valid(view))
	quit()
