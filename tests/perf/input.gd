extends SceneTree


# Headless CPU attribution without a frame boundary in the timed loop.
func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var ev = InputEventScreenTouch.new()
	ev.pressed = true
	await process_frame
	ev.position = m.world.cam.unproject_position(m.world.coin.position)
	var results = {}
	for scenario in ["hit", "hud", "fx_off", "fx_on"]:
		var data = []
		m.game.state.volume = 0
		m.game.state.fx = scenario == "fx_on"
		for j in 6:
			var before = Time.get_ticks_usec()
			for i in 1000:
				match scenario:
					"hit":
						m.game.hit()
					"hud":
						m.ui.refresh()
					_:
						m._unhandled_input(ev)
			if j > 0:
				data.append((Time.get_ticks_usec() - before) / 1000.)
		data.sort()
		results[scenario] = data[2]
	results["version"] = ProjectSettings.get_setting("application/config/version")
	print("INPUT_US ", JSON.stringify(results))
	quit()
