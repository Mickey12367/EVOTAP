extends SceneTree


func _initialize():
	assert("--demo" in OS.get_cmdline_user_args())
	run.call_deferred()


func shot(path):
	await create_timer(.38).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://build/" + path + ".jpg", .94)


func run():
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.simulate()
	m.set_process(false)
	var u = m.ui
	var s = m.game.state
	s.pets = range(31)
	m.game.money = m.Game.N.new(99930)
	for lang in 2:
		s.en = bool(lang)
		for dim in [
			Vector2i(360, 800), Vector2i(390, 844), Vector2i(430, 727), Vector2i(1920, 1080)
		]:
			root.size = dim
			u.hide_panel()
			u.build()
			var key = "store%d-%d" % [lang, dim.y]
			s.level = 1
			u.open(0)
			assert(u.sku.size() == 4)
			s.level = 15
			u.refresh()
			assert(u.sku.size() == 8)
			await shot(key)
			u.store_scroll.scroll_vertical = 9999
			await shot(key + "-bottom")
			u.buy_mode(-1)
			await shot(key + "-max")
	root.size = Vector2i(390, 844)
	s.en = false
	u.hide_panel()
	u.build()
	var latency = []
	for j in 100:
		var id = (j + 21) % 31
		u.select_pet(id)
		assert(
			(
				u.preview.id == id
				and u.popup.find_children("*", "SubViewport", true, false).size() == 1
			)
		)
		await process_frame
		if j == 0:
			await shot("bambi")
		else:
			await RenderingServer.frame_post_draw
		await process_frame
		latency.append(u.preview_ms)
		if j == 0:
			print("first preview ms ", u.preview_ms)
	u.hide_panel()
	await process_frame
	await process_frame
	assert(root.find_children("*", "SubViewport", true, false).is_empty())
	latency.sort()
	print("preview p50 p95 max ", latency[49], " ", latency[94], " ", latency[99])
	print("SHOP LAYOUT AND 100 PREVIEWS PASS")
	quit()
