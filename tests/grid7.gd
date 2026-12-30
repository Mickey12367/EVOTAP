extends SceneTree


func _initialize():
	assert("--demo" in OS.get_cmdline_user_args())
	run.call_deferred()


func run():
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var u = m.ui
	m.set_process(false)
	var s = m.game.state
	s.scale3d = 90
	m.apply_settings()
	await process_frame
	for n in [0, 1, 15, 31]:
		var arg = OS.get_cmdline_user_args()[-1]
		if arg.is_valid_int() and int(arg) != n:
			continue
		s.pets = range(n)
		m.set_team([])
		for variant in ["full", "blank", "first"]:
			for j in 6:
				u.hide_panel()
				await process_frame
				var begin = Time.get_ticks_usec()
				u.set_meta("probe", variant)
				u.open(1, 1)
				var ready = Time.get_ticks_usec()
				var data = u.panel.grid_times
				await RenderingServer.frame_post_draw
				var finish = Time.get_ticks_usec()
				print(
					"GRID ",
					JSON.stringify(
						[
							n,
							variant,
							j,
							data,
							ready - begin,
							finish - ready,
							finish - begin,
							u.panel.cards.size(),
							get_node_count(),
							OS.get_static_memory_usage()
						]
					)
				)
	quit()
