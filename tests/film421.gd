extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(430, 820)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var s = m.game.state
	m.ui.shown_level = 100
	s.level = 100
	s.quality = 2
	s.scale3d = 90
	m.set_team([0, 2, 4, 8, 7])
	s.businesses = {"coffee": 10}
	s.last_site = "coffee"
	s.fest = 4
	s.fest_left = 40
	m.stage_demo(7)
	for i in 384:
		s.playtime = 1800. * i / 384.
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://build/film421/%04d.jpg" % i, .96)
	print("PASS 384 frames")
	quit()
