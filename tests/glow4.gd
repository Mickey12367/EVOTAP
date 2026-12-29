extends SceneTree


func _initialize():
	assert("--demo" in OS.get_cmdline_user_args())
	run.call_deferred()


func shot(label):
	await create_timer(.32).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://build/glow-%s.jpg" % label, .97)


func run():
	var theme5 = preload("res://scripts/mobile_theme.gd").new()
	for tint in [theme5.GREEN, theme5.BLUE]:
		for enabled in [true, false]:
			for r in [30, 36, 64]:
				var skin = theme5.action_surface(tint, r, enabled)
				assert(skin.shadow_size == 0 and skin.border_width_top == 0)
				assert(skin.bg_color == Color(tint if enabled else "617287"))
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.simulate()
	m.set_process(false)
	var u = m.ui
	var g = m.game
	var quick = u.upgrade.get_parent()
	var price = g.price(0)
	g.money = g.N.new(0)
	u.refresh()
	assert(not quick.get_meta("available"))
	await shot("0")
	g.money = price
	u.refresh()
	assert(quick.get_meta("available"))
	await shot("1")
	u.open(0)
	u.refresh()
	assert(
		u.shop_lines[0][2].get_meta("available") and not u.shop_lines[1][2].get_meta("available")
	)
	await shot("2")
	u.open(1, 0)
	for amount in [4.99, 5]:
		g.money = g.N.new(amount)
		u.refresh()
		assert(u.offers[0][0].disabled == (amount < 5))
	u.adopt()
	u.open(1, 2)
	var buy = u.panel.buy_button
	for i in [0, 1, 2]:
		u.panel.batch(i)
		g.money = g.N.new(0)
		u.refresh()
		assert(buy.disabled)
		if i == 0:
			await shot("3")
		g.money = u.panel.due
		u.refresh()
		assert(not buy.disabled)
		if i == 0:
			await shot("4")
	u.open(1, 3)
	g.money = g.N.new(0)
	u.refresh()
	assert(u.panel.training_button.disabled)
	g.money = g.N.new(1e8)
	u.refresh()
	assert(not u.panel.training_button.disabled)
	await shot("5")
	u.open(8, 2)
	await shot("6")
	print("NO HALO PASS")
	m.queue_free()
	await process_frame
	await process_frame
	quit()
