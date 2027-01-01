extends SceneTree


func _initialize():
	run.call_deferred()


func record(folder, count, ui):
	DirAccess.make_dir_recursive_absolute("res://build/" + folder)
	for i in count:
		if folder == "ginger" and i == 16:
			ui.adopt()
		await RenderingServer.frame_post_draw
		var path = "res://build/%s/%04d.jpg" % [folder, i]
		assert(root.get_texture().get_image().save_jpg(path, .97) == OK)
	print("Recorded ", folder, " ", count)


func run():
	root.size = Vector2i(430, 727)
	seed(452)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var g = m.game
	var s = g.state
	s.tutorial = true
	s.quality = 2
	s.stage = 3
	s.level = 5
	s.fest = 1
	s.fest_left = 58
	s.volume = 0
	g.earn(g.N.new(427.41))
	m.rebuild()
	m.ui.open(1, 0)
	for i in 12:
		await process_frame
	await record("ginger", 168, m.ui)
	assert(s.active == [0])
	var street = m.world.street
	street.elapsed = 0.
	await record("flight", 288, m.ui)
	assert(absf(street.elapsed - street.FLIGHT_PERIOD) < .1)
	quit()
