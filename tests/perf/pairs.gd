extends "res://tests/perf/matrix.gd"


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	var rich = OS.get_cmdline_user_args()[-1] == "city"
	root.size = Vector2i(270, 480)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.city(rich)
	m.game.state.quality = 0
	m.apply_settings()
	for n in [0, 5]:
		seed(113)
		m.set_team(range(n))
		await record(n, 15 if n else 0, "pair")
	quit()
