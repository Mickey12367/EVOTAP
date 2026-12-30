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
	var s = m.game.state
	for lang in 2:
		s.en = bool(lang)
		s.level = 2
		u.shown_level = 2
		u.open(0)
		var original = u.store_scroll
		for k in m.game.U.EXTRA:
			var at = m.game.U.EXTRA[k].at
			s.level = at - 1
			s.xp = u.P.need(s.level) - 1
			u.refresh()
			assert(u.next_xp.text.contains("1 XP"))
			await process_frame
			var before = original.scroll_vertical
			s.level = at
			s.xp = 0
			u.refresh()
			assert(k in u.sku and u.store_scroll == original and original.scroll_vertical == before)
			assert(u.next_row.visible == (at < 15))
			u.jump_extra(k)
			await create_timer(.42).timeout
			u.check_stock_views()
			assert(k in s.seen_extras)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("res://build/goal%d-%d.jpg" % [lang, at], .92)
		u.buy_mode(-1)
		assert(u.pending_views.is_empty())
	s.level = 1
	u.shown_level = 1
	u.open(0)
	s.level = 15
	u.refresh()
	assert(u.sku.size() == 8 and not u.next_row.visible)
	print("EXTRA THRESHOLDS + MULTI + MAX PASS")
	quit()
