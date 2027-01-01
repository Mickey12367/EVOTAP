extends SceneTree
var m


func _initialize():
	run.call_deferred()


func sample(label):
	for k in 12:
		await RenderingServer.frame_post_draw
	var last = Time.get_ticks_usec()
	var samples = []
	var sum = 0.
	for k in 60:
		await RenderingServer.frame_post_draw
		var t = Time.get_ticks_usec()
		var dt = (t - last) / 1000.
		last = t
		samples.append(dt)
		sum += dt
	samples.sort()
	print(
		label,
		" ",
		JSON.stringify(
			[
				60000. / sum,
				samples[56],
				get_node_count(),
				Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)
			]
		)
	)


func run():
	root.size = Vector2i(430, 727)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	assert(m.game.demo)
	var s = m.game.state
	s.quality = 2
	s.auto_quality = false
	s.scale3d = 90
	s.active = [0, 1, 2]
	s.pets = [0, 1, 2]
	s.slots = 3
	m.game.pets.refresh()
	m.stage_demo(7)
	m.ui.open(2)
	print("TEAM ", s.active, " ", s.scale3d)
	await sample("home")
	m.ui.open(6)
	await sample("map")
	m.ui.open(2)
	await sample("closed")
	var last
	for j in 100:
		m.ui.open(6)
		await RenderingServer.frame_post_draw
		last = weakref(m.ui.popup)
		m.ui.open(2)
		await RenderingServer.frame_post_draw
	await sample("cycled")
	assert(not last.get_ref())
	quit()
