extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.business_demo(4)
	m.stage_demo(15)
	m.set_team([25, 26, 27, 28, 29])
	m.ui.hide_panel()
	var s = m.game.state
	s.quality = 2
	s.auto_quality = false
	s.scale3d = 90
	m.apply_settings()
	await create_timer(5).timeout
	var last = Time.get_ticks_usec()
	var begin = last
	var frames = []
	var taps = 0
	var memory = OS.get_static_memory_usage()
	var peak = memory
	var cameras = 0
	var phase = -1
	var old = s.taps
	while last - begin < 60000000:
		var sec = (last - begin) * .000001
		var cycle = int(sec / 10)
		var is_open = fmod(sec, 10.) >= 8.
		if phase != cycle * 2 + int(is_open):
			phase = cycle * 2 + int(is_open)
			if is_open:
				m.ui.empire.overview()
			else:
				m.ui.hide_panel()
			cameras = maxi(cameras, root.find_children("*", "Camera3D", true, false).size())
		var target = cycle * 120 + mini(120, int(fmod(sec, 10.) * 15.) + 1)
		while taps < target:
			m.strike(0)
			taps += 1
		await RenderingServer.frame_post_draw
		var now = Time.get_ticks_usec()
		frames.append((now - last) * .001)
		peak = maxi(peak, OS.get_static_memory_usage())
		last = now
	frames.sort()
	print(
		JSON.stringify(
			{
				"seconds": (last - begin) * .000001,
				"frames": frames.size(),
				"p95": frames[ceili(.95 * frames.size()) - 1],
				"max": frames.back(),
				"taps": taps,
				"credited": s.taps - old,
				"memory_start": memory,
				"peak": peak,
				"end": OS.get_static_memory_usage(),
				"cameras": cameras,
				"pets": m.world.pets.size(),
				"scale": root.scaling_3d_scale
			}
		)
	)
	assert(taps == s.taps - old and cameras == 1)
	quit()
