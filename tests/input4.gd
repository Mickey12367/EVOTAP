extends SceneTree
# GUI events are dispatched via the root, never by calling hatch() in the test.
var m
var film
var frame = 0


func _initialize():
	assert("--demo" in OS.get_cmdline_user_args())
	run.call_deferred()


func mouse(pt, kind):
	var ev = InputEventMouseMotion.new() if kind == 2 else InputEventMouseButton.new()
	if kind == 2:
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT
	else:
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = kind == 1
	ev.position = m.ui.popup.global_position + pt
	ev.global_position = ev.position
	root.push_input(ev, true)


func click(x, y):
	mouse(Vector2(x, y), 1)
	mouse(Vector2(x, y), 0)


func step():
	await process_frame
	if film:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://build/rc4/swipe%03d.jpg" % frame, .93)
		frame += 1


func run():
	film = "--film" in OS.get_cmdline_user_args()
	root.size = Vector2i(390, 844)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.simulate(true)
	m.ui.adopt()
	m.game.money = m.Game.N.new(1e14)
	m.stage_demo(13)
	var u = m.ui
	u.open(1, 2)
	await create_timer(.4).timeout
	var rail = u.panel.rail
	var view = u.panel.viewport
	for j in 10:
		var dir = 1 if j < 5 else -1
		var y = [400, 480, 682, 537, 580][j % 5]
		mouse(Vector2(475 + 152 * dir, y), 1)
		for n in range(1, 11):
			mouse(Vector2(475 + (152 - 30.4 * n) * dir, y), 2)
			await step()
		mouse(Vector2(475 - 152 * dir, y), 0)
		for n in 9:
			await step()
		print(j, " index ", u.pc.egg, " offset ", rail.offset)
		assert(u.pc.egg == 5 - abs(4 - j) and u.panel.rail == rail and u.panel.viewport == view)
	assert(not m.game.state.opened)
	print("Mouse rail PASS ", frame)
	if film:
		quit()
		return
	for j in 100:
		var v = m.game.state.revision
		mouse(Vector2(421, 1420), 1)
		mouse(Vector2(302, 925), 2)
		mouse(Vector2(302, 925), 0)
		assert(m.game.state.revision == v)
		var live = u.panel.viewport
		click(418, 1414)
		assert(u.panel.viewport == live and live.is_inside_tree())
		click(418, 1414)
		assert(u.page == 15 and m.game.state.revision == v + 1 and not u.panel.opened)
		if j % 2:
			click(850, 85)
			u.open(1)
			assert(u.page == 15 and u.panel.opened)
		else:
			click(475, 843)
			assert(u.panel.opened)
		click(475, 1237)
		assert(u.page == 1 and not m.game.state.receipt)
		await process_frame
		await process_frame
		assert(root.find_children("*", "SubViewport", true, false).size() == 1)
	# --fixed-fps can run faster than the audio thread's wall clock.
	var deadline = Time.get_ticks_msec() + 1500
	while (
		Time.get_ticks_msec() < deadline
		and m.audio.players.any(func(player): return player.playing)
	):
		OS.delay_msec(12)
		await process_frame
	assert(not m.audio.players.any(func(player): return player.playing))
	print("100 UI cycles PASS ", m.game.state.opened, " · audio idle")
	m.queue_free()
	await process_frame
	await process_frame
	quit()
