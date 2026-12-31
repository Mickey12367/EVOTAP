extends SceneTree
var m


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(430, 820)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var s = m.game.state
	m.ui.shown_level = 100
	s.level = 100
	s.quality = 2
	s.scale3d = 90
	m.set_team([0, 2, 4, 8, 7])
	for stage in range(1, 16):
		if stage >= 4:
			s.businesses = {"coffee": 10 if stage < 12 else 25}
			s.last_site = "coffee"
		if stage == 15:
			s.businesses.corporation = 25
			s.last_site = "corporation"
		m.stage_demo(stage)
		var street = m.world.street
		for k in [0, 450, 900]:
			s.playtime = k
			street.elapsed = 10.4 if k == 900 else 7.7
			s.fest = 0 if k == 450 else -1
			s.fest_left = 38
			for j in 5:
				await RenderingServer.frame_post_draw
			assert(absf(street.night - (.0 if k == 0 else .5 if k == 450 else 1.)) < .1)
			assert(street.used <= street.walkers.instance_count)
			root.get_texture().get_image().save_jpg("res://build/v421-%d-%d.jpg" % [stage, k], .93)
		for t in range(0, 320):
			street.traffic(m.world, .1 * t)
			if t % 160 == 100:
				var stop = street.cars[0].position.x
				street.traffic(m.world, t * .1 + 5.)
				assert(is_equal_approx(stop, street.cars[0].position.x) and street.phase == 0)
		if stage >= 4:
			street.crowd(m.world, 12.)
			assert(street.visited)
		print(
			"STAGE ",
			stage,
			" calls ",
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		)
	print("PASS 15 city stages, traffic signal, visitors, dawn and night")
	quit()
