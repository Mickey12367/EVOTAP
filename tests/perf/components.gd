extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	seed(20)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.set_team(range(5))
	await process_frame
	var g = m.Game.new()
	g.PATH = "user://profile_components"
	var p = m.world.pets[0]
	var timings = {}
	for label in ["pose", "route", "hud", "hit", "strike", "save"]:
		var data = []
		for j in 6:
			var n = 60 if label == "save" else 600
			var t = Time.get_ticks_usec()
			for i in n:
				match label:
					"hit":
						m.game.hit()
					"strike":
						m.strike(0)
					"hud":
						m.ui.refresh()
					"pose":
						p.pose()
					"route":
						p.route(m.world.pets)
					"save":
						g.save()
			if j > 0:
				data.append((Time.get_ticks_usec() - t) / float(n))
		data.sort()
		timings[label] = data[2]
	print("CPU ", JSON.stringify(timings))
	await create_timer(.4).timeout
	quit()
