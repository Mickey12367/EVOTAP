extends "res://tests/perf/matrix.gd"


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(270, 480)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	for k in ["control", "empty", "shadows", "animals", "fx", "hud", "control2"]:
		var test = load("res://scripts/session_check.gd").new()
		test.prepare(m, "A")
		await process_frame
		match k:
			"empty":
				m.world.hide()
			"shadows":
				m.world.sun.shadow_enabled = false
			"animals":
				m.world.set_pets([])
			"fx":
				m.game.state.fx = false
			"hud":
				m.ui.hide()
		await record(m.world.pets.size(), 5, k)
		test.cleanup()
	quit()
