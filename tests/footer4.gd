extends SceneTree


func _initialize():
	assert("--demo" in OS.get_cmdline_user_args())
	run.call_deferred()


func run():
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.simulate()
	m.set_process(false)
	var u = m.ui
	var g = m.game
	g.money = g.N.new(10)
	assert(u.upgrade.get_parent().get_child_count() == 1)
	for en in [false, true]:
		g.state.en = en
		g.state.stage = 1
		for v in [0., .0004, .005, .01, .5, .99, 1.]:
			g.total = g.N.new(g.C.DENOMINATIONS[1][4] * v)
			u.refresh()
			assert(abs(u.bar.size.x - 810 * v) < .01)
			assert(
				(
					not "<" in u.meter.text
					and not ">" in u.meter.text
					and not u.meter.get_node_or_null("EvolutionArrow")
				)
			)
			print(u.meter.text)
			if v == .005:
				assert(u.meter.text.ends_with("0.5%" if en else "0,5%"))
			if v in [.005, 1.]:
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_jpg(
					"res://build/footer%d-%d.jpg" % [int(en), int(v)], .98
				)
		for stage in range(1, 15):
			g.state.stage = stage
			g.total = g.N.new(g.C.DENOMINATIONS[stage][4])
			u.refresh()
			assert(u.meter.text.ends_with(g.face(stage + 1)))
			u.open(3)
			assert(not u.popup.find_child("EvolutionArrow", true, false))
			u.hide_panel()
	print("FOOTER PASS")
	m.queue_free()
	await process_frame
	await process_frame
	quit()
