extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	seed(23456)
	var main = load("res://Main.tscn").instantiate()
	root.add_child(main)
	main.set_team([0])
	var p = main.world.pets[0]
	var errors = []
	for i in 7200:
		p.advance(1. / 24, [p], 1)
		for foot in p.planted:
			var location = p.transform * p.sk.get_bone_global_pose(foot).origin
			errors.append(location.distance_to(p.planted[foot]))
	errors.sort()
	print(
		"PLANTED ",
		errors.size(),
		" p95 ",
		errors[floori(.95 * errors.size())],
		" max ",
		errors.back()
	)
	quit()
