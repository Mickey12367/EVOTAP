extends SceneTree
var m


func _initialize():
	run.call_deferred()


func step(n):
	for i in n:
		await RenderingServer.frame_post_draw


func cameras():
	var cameras = root.find_children("*", "Camera3D", true, false)
	assert(
		cameras.size() == 1 and cameras[0] == m.world.cam and root.get_camera_3d() == m.world.cam
	)
	assert(root.find_children("*", "SubViewport", true, false).size() == 0)


func census(label):
	await step(20)
	cameras()
	var start = Time.get_ticks_usec()
	var prev = start
	var frames = []
	for j in 60:
		await RenderingServer.frame_post_draw
		var now = Time.get_ticks_usec()
		frames.append((now - prev) * .001)
		prev = now
	frames.sort()
	print(
		label,
		" ",
		JSON.stringify(
			{
				"nodes": get_node_count(),
				"vp": 1,
				"cam": 1,
				"static": Performance.get_monitor(Performance.MEMORY_STATIC),
				"objects": Performance.get_monitor(Performance.OBJECT_COUNT),
				"mean": (prev - start) / 60000.,
				"p95": frames[56],
				"worst": frames[-1]
			}
		)
	)


func run():
	root.size = Vector2i(390, 844)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var s = m.game.state
	assert(m.game.demo)
	s.volume = 0
	s.quality = 2
	m.portal_to(1)
	assert(s.world == 0)
	m.mine_demo()
	m.ui.skip_flight()
	await step(4)
	var ev = InputEventScreenTouch.new()
	ev.position = m.world.cam.unproject_position(Vector3(0, 2.32, 0))
	var fake = InputEventMouseButton.new()
	fake.device = -1
	fake.button_index = 1
	fake.position = ev.position
	for i in 1000:
		for down in [true, false]:
			ev.pressed = down
			fake.pressed = down
			root.push_input(ev, true)
			root.push_input(fake, true)
		if i % 20 == 0:
			await process_frame
	print("HITS ", s.mine.hits, " SPLITS ", s.mine.breaks)
	assert(s.mine.hits == 1000 and s.mine.breaks > 0)
	fake.device = 0
	fake.pressed = true
	root.push_input(fake, true)
	assert(s.mine.hits == 1001)
	var switches = []
	await census("before")
	var count = 300 if "--long" in OS.get_cmdline_user_args() else 100
	for i in count:
		var start = Time.get_ticks_usec()
		m.portal_to(i % 2)
		await step(2)
		switches.append((Time.get_ticks_usec() - start) * .001)
		cameras()
		assert(s.world == i % 2)
		if i % 20 == 19:
			print(
				"round ",
				i + 1,
				" nodes ",
				get_node_count(),
				" bytes ",
				Performance.get_monitor(Performance.MEMORY_STATIC)
			)
		if (i + 1) % 100 == 0 and i + 1 < count:
			await census("checkpoint " + str(i + 1))
	assert(s.mine.hits == 1001)
	switches.sort()
	print(
		"Switch ms (two frames) median/p95/max ",
		[switches[count / 2 - 1], switches[int(count * .95) - 1], switches.back()]
	)
	await census("after")
	print("PASS input and ", count, " mounts")
	quit()
