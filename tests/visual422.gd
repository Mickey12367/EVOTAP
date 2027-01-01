extends SceneTree


func _initialize():
	run.call_deferred()


func snap(label):
	for i in 6:
		await RenderingServer.frame_post_draw
	assert(
		(
			root.get_texture().get_image().save_jpg("res://build/review422/" + label + ".jpg", .94)
			== OK
		)
	)


func run():
	DirAccess.make_dir_recursive_absolute("res://build/review422")
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	assert(m.game.demo)
	m.set_process(false)
	for size in [
		Vector2i(375, 667),
		Vector2i(390, 844),
		Vector2i(430, 727),
		Vector2i(430, 932),
		Vector2i(1920, 1080)
	]:
		root.size = size
		await process_frame
		for en in [false, true]:
			m.start(true)
			var g = m.game
			var s = g.state
			if s.en != en:
				m.ui.change("en")
			s.volume = 0
			s.level = 10
			s.tutorial = true
			s.coffee_seen = false
			s.businesses = {}
			s.fest = 1
			s.fest_left = 55
			g.streak = 217
			m.set_team([15, 17, 25])
			m.stage_demo(7)
			var u = m.ui
			u.refresh()
			u.animate(.03)
			var prefix = "%d-%s-" % [size.x + size.y, "EN" if en else "RU"]
			await snap(prefix + "home")
			u.open(3, 0)
			await snap(prefix + "growth")
			u.open(5, 0)
			u.flash(u.tr2("Получено наград · 7", "Rewards claimed · 7"))
			await snap(prefix + "rewards")
			u.open(8, 1)
			await snap(prefix + "stats")
			print(prefix, g.combo(200))
	print("PASS 40 frames")
	quit()
