extends SceneTree
var m


func _initialize():
	run.call_deferred()


func shot(id):
	for i in 12:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://build/v421-" + id + ".jpg", .95)


func tap(point):
	for press in [true, false]:
		var ev = InputEventMouseButton.new()
		ev.button_index = 1
		ev.pressed = press
		ev.position = m.ui.popup.get_global_transform_with_canvas() * point
		root.push_input(ev, true)
		await process_frame
	for i in 9:
		await process_frame


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(390, 844)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var g = m.game
	var u = m.ui
	g.state.level = 28
	u.shown_level = 28
	g.state.businesses = {"coffee": 10, "bakery": 5, "carwash": 1}
	g.state.last_site = "coffee"
	g.state.fest = 1
	g.state.fest_left = 58
	g.state.quality = 2
	m.rebuild()
	await shot("street")
	u.empire.show()
	await shot("list")
	await tap(Vector2(148, 702))
	assert(u.empire.hiring and u.empire.focus == 0)
	await tap(Vector2(741, 818))
	assert(g.state.directors.coffee == 0)
	await shot("manager")
	g.state.en = true
	u.empire.staff_for(2)
	await shot("en")
	print("PASS staff UI")
	quit()
