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
	for en in [false, true]:
		m.game.state.en = en
		m.game.streak = 0
		for i in range(1, 201):
			m.game.hit(1.)
			if i not in [9, 10, 25, 50, 100, 200]:
				continue
			var value = m.game.combo()
			m.ui.refresh()
			var expected = {
				9: "", 10: "1.5" if en else "1,5", 25: "2", 50: "3", 100: "5", 200: "10"
			}[i]
			var text = m.ui.combo.text
			print("EN " if en else "RU ", i, " ", text if text else "hidden")
			assert(text == ("×" + expected + "   •   " + str(i) if i >= 10 else ""))
			assert(m.game.combo() == value)
			if not en and i >= 10 and "--shots" in OS.get_cmdline_user_args():
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_jpg("res://build/combo%d.jpg" % i, .96)
	m.queue_free()
	await process_frame
	await process_frame
	print("COMBO PASS")
	quit()
