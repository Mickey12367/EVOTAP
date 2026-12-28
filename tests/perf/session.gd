extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	seed(21)
	root.size = Vector2i(270, 480)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var test = load("res://scripts/session_check.gd").new()
	test.prepare(m, OS.get_cmdline_user_args()[-1])
	print(m.game.tap().fmt(), " / ", m.game.passive().fmt())
	while test.active:
		await process_frame
		test.sample(m)
	print("RESULT ", JSON.stringify(test.result()))
	quit()
