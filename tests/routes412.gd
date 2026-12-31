extends SceneTree
var m
var frame = 0
var video = false


func _initialize():
	run.call_deferred()


func shot(key = "", n = 10):
	for j in n:
		await RenderingServer.frame_post_draw
		if video:
			root.get_texture().get_image().save_jpg("res://build/flow412/%04d.jpg" % frame, .93)
			frame += 1
	if key:
		root.get_texture().get_image().save_jpg("res://build/%s.jpg" % key, .94)


func verify(counts):
	var q = m.game.rewards
	var x = q.pending()
	var v = m.ui.reward_view
	var c = x.lanes.map(func(ids): return ids.size())
	print("lanes ", c, " sc ", v.sc.scroll_vertical, " anchors ", v.anchors)
	assert(c == counts and x.ids.keys() == v.known and x.ids.size() == q.ready().size())
	assert(v.anchors.keys().size() == counts[m.ui.last_lane])
	assert(m.ui.reward_dot.visible == (x.ids.size() > 0))
	for id in x.lanes[m.ui.last_lane]:
		assert(v.anchors.has(id))


func click(control, point):
	for pressed in [true, false]:
		var ev = InputEventMouseButton.new()
		ev.position = control.get_global_transform_with_canvas() * point
		ev.pressed = pressed
		ev.button_index = 1
		root.push_input(ev, true)
		await shot("", 4)


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(390, 844)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.ui.test_rewards(8)
	await shot("one412")
	verify([0, 0, 1, 0])
	var v = m.ui.reward_view
	assert(
		(
			m.game.rewards.count() == 6
			and m.game.state.book.taken.size() == 5
			and v.sc.scroll_vertical > 0
			and not v.shortcut.visible
		)
	)
	v.sc.scroll_vertical = 0
	await shot("seek412", 3)
	assert(v.shortcut.visible)
	v.seek()
	assert(not v.shortcut.visible)
	m.ui.reward_tab(0)
	await shot("other412", 4)
	verify([0, 0, 1, 0])
	m.ui.test_rewards(10)
	await shot("tiers412")
	verify([0, 0, 4, 0])
	m.ui.test_rewards(11)
	await shot("empty412")
	verify([0, 0, 0, 0])
	m.ui.test_rewards(9)
	await shot("mixed412")
	verify([2, 1, 2, 1])
	m.ui.hide_panel()
	await shot("", 6)
	video = true
	await shot("home412", 22)
	await click(m.ui.reward_dot.get_parent(), Vector2(70, 70))
	await shot("", 32)
	assert(m.ui.page == 5 and m.ui.tab == 1)
	await click(m.ui.popup, Vector2(135, 242))
	await shot("daily412", 36)
	assert(m.ui.tab == 0)
	v = m.ui.reward_view
	await click(v.body, Vector2(676, 392))
	await shot("claim412", 38)
	video = false
	verify([1, 1, 2, 1])
	m.ui.reward_tab(0, 1)
	await shot("week412")
	verify([1, 1, 2, 1])
	m.ui.reward_view.collect(m.game.rewards.ready())
	await shot("all412", 5)
	verify([0, 0, 0, 0])
	m.game.state.book.active = 120
	m.game.rewards.clock += 1
	await shot("timer412", 12)
	verify([1, 0, 0, 0])
	m.ui.reward_tab(0, 0)
	await shot("time412")
	verify([1, 0, 0, 0])
	m.game.rewards.clock += 86400
	await shot("past412", 16)
	verify([1, 0, 0, 1])
	for dims in [Vector2i(320, 568), Vector2i(430, 727), Vector2i(1920, 1080)]:
		root.size = dims
		for en in [false, true]:
			m.game.state.en = en
			m.ui.test_rewards(9)
			for i in [1, 0, 2]:
				m.ui.reward_tab(i)
				await shot("r%d-%d-%d" % [dims.x, int(en), i], 5)
	print("PASS RC2 lanes, focus, 6/60, individual, all, timer and carryover")
	quit()
