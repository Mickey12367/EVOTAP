extends SceneTree
var m


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(390, 844)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.set_process(false)
	var u = m.ui
	var g = m.game
	var s = g.state
	assert(not g.demo and not s.tips)
	g.earn(g.N.new(100))
	assert(g.buy(0))
	for key in ["quests", "coffee", "egg", "star", "offline", "calendar", "weekly"]:
		if key == "coffee":
			s.level = 5
		if key == "egg":
			assert(g.adopt())
		if key == "star":
			s.copies[0] = 2
		if key == "offline":
			s.taps = 11
			assert(g.buy(1))
		if key == "calendar":
			s.taps = 60
		if key == "weekly":
			s.stage = 2
		u.next_tip = 0
		u.suggest()
		assert(u.unlock_note.get_child(0).get_meta("tip") == key)
		if key == "coffee":
			for i in 12:
				await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("res://build/coffee412.jpg", .94)
		for pressed in [true, false]:
			var ev = InputEventMouseButton.new()
			ev.button_index = 1
			ev.position = u.unlock_note.get_global_transform_with_canvas() * Vector2(292, 60)
			ev.pressed = pressed
			root.push_input(ev, true)
		assert(
			(
				u.page
				== {
					"quests": 5,
					"coffee": 3,
					"egg": 1,
					"star": 1,
					"offline": 0,
					"calendar": 5,
					"weekly": 5
				}[key]
			)
		)
		if key == "coffee":
			assert(u.empire.focus == 0)
		if key == "star":
			assert(u.tab == 3)
		if key == "weekly":
			assert(u.week == 1)
		u.open(2)
		for i in 8:
			await process_frame
	assert(s.tips.size() == 7)
	var copy = m.Game.new()
	copy.restore()
	assert(copy.state.tips == s.tips)
	print("PASS 7 contextual hints, links, persisted flags")
	m.queue_free()
	await process_frame
	await process_frame
	quit()
