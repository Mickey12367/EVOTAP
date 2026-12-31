extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(430, 727)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.interface_demo()
	m.set_process(false)
	var ui = m.ui
	var g = m.game
	for i in 7:
		await process_frame
		var stage = g.state.stage
		var world = m.world
		world.set_process(false)
		var low = 100.
		var high = 0.
		for phase in [0., 1.57, 3.14, 4.71]:
			for tilt in [-.5735, 0., .5735]:
				world.time = phase
				world.tilt = tilt
				for kick in [0., .4, 1.]:
					world.kick = kick
					world._process(0.)
					var rect = Rect2(
						world.cam.unproject_position(world.coin.position), Vector2.ZERO
					)
					for x in [-3.2, 3.2]:
						for y in [-1.6, 1.6]:
							for bend in [-.31, .40]:
								rect = rect.expand(
									world.cam.unproject_position(
										world.coin.to_global(Vector3(x, y, bend))
									)
								)
					assert(
						(
							rect.position.y > ui.combo.get_rect().end.y
							and rect.end.y < ui.footer.position.y + 100
						)
					)
					if kick == 0:
						low = minf(low, rect.size.x * 100. / ui.get_viewport_rect().size.x)
						high = maxf(high, rect.size.x * 100. / ui.get_viewport_rect().size.x)
		print(stage, " projected width incl bend % ", low, " to ", high)
		for down in [true, false]:
			var e = InputEventMouseButton.new()
			e.position = ui.balance.get_global_rect().get_center()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = down
			root.push_input(e, true)
		await process_frame
		assert(
			(
				g.state.stage == 9 + (stage - 8) % 7
				and g.state.businesses.size() == 10
				and g.state.active.size() == 5
			)
		)
	print("PASS demo cycle")
	quit()
