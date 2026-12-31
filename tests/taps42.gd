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
	var s = m.game.state
	s.fx = true
	var start = s.taps
	for rate in [5, 10, 15]:
		var gap = 1e5
		for i in 180:
			if i % (30 / rate) == 0:
				m.strike(.16 if i % 4 == 0 else -.16)
			m._process(1. / 30.)
			for item in m.effects:
				if item.l.visible:
					gap = minf(gap, item.l.position.y - ui.combo.get_rect().end.y)
			if i == 121:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_jpg("res://build/combo%d.jpg" % rate, .96)
		print(rate, " taps/s gap ", gap / ui.pixel_scale)
		assert(gap > 0 and gap < 1e5)
	for i in 820:
		m.strike(.05)
	assert(s.taps - start == 1000)
	for lang in [false, true]:
		s.en = lang
		for row in m.Game.C.BUSINESS:
			for n in [0, 1, 9, 10, 24, 25]:
				if n == 0:
					s.businesses.erase(row[0])
				else:
					s.businesses[row[0]] = n
				ui.empire.show(m.Game.C.BUSINESS.find(row))
				await process_frame
	print("PASS taps and 120 detail panels")
	quit()
