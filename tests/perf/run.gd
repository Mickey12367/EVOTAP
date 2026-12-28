extends SceneTree
var m
var event = InputEventScreenTouch.new()
var ver


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	ver = ProjectSettings.get_setting("application/config/version")
	root.size = Vector2i(270, 480)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	event.pressed = true
	seed(1212)
	if ver != "0.1.1":
		m.set_team([0, 1, 2])
	if "--repeat" in OS.get_cmdline_user_args():
		for speed in [10, 15, 20]:
			await sample(["repeat%d" % speed, 10, speed, 2])
		if ver != "0.1.1":
			m.simulate()
			await sample(["yard", 12, 20, 2])
		quit()
		return
	for spec in [
		["idle", 300, 0, 2],
		["regular", 300, 3, 2],
		["10/s", 18, 10, 2],
		["15/s", 18, 15, 2],
		["20/s", 18, 20, 2],
		["burst", 10, 0, 2],
		["low", 18, 20, 0],
		["medium", 18, 20, 1],
		["shop", 15, 0, 2]
	]:
		await sample(spec)
	if ver != "0.1.1":
		m.set_team([0, 1, 2, 3, 4])
		await sample(["five", 30, 20, 2])
	quit()


func sample(spec):
	m.game.state.quality = spec[3]
	m.apply_settings()
	if spec[0] == "shop":
		m.game.money = m.game.N.new(1, 30)
		m.ui.open(0)
	for j in 6:
		await process_frame
	var n = get_node_count()
	var start_taps = m.game.state.taps
	var start = Time.get_ticks_usec()
	var last = start
	var times = []
	var sent = 0
	var input_us = 0
	var peak = 0
	var buys = 0
	var objects = 0
	var calls = 0.
	var tris = 0.
	var mem_start = OS.get_static_memory_usage()
	var end = spec[1] * 1000000
	while last - start < end:
		var target = floori((last - start) * spec[2] / 1000000.)
		if spec[0] == "burst":
			target = 1000
		if spec[0] == "shop":
			while buys < floori((last - start) * 10 / 1000000.):
				m.ui.purchase(buys % 5)
				buys += 1
		if target > sent:
			event.position = m.world.cam.unproject_position(m.world.coin.position)
			var before = Time.get_ticks_usec()
			while sent < target:
				m._unhandled_input(event)
				sent += 1
			input_us += Time.get_ticks_usec() - before
		await process_frame
		var now = Time.get_ticks_usec()
		times.append((now - last) * .001)
		last = now
		peak = max(peak, OS.get_static_memory_usage())
		objects = max(objects, Performance.get_monitor(Performance.OBJECT_COUNT))
		calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		tris += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	var elapsed = (last - start) * .000001
	times.sort()
	var count = times.size()
	var worst = times.slice(-ceili(count * .01))
	var slow = worst.reduce(func(a, b): return a + b, 0.) / worst.size()
	var delta = m.game.state.taps - start_taps
	if spec[0] == "shop":
		m.ui.open(2)
	await create_timer(1.6).timeout
	var report = {
		"version": ver,
		"case": spec[0],
		"s": elapsed,
		"frames": count,
		"avg": count / elapsed,
		"min": 1000 / times[-1],
		"low1": 1000 / slow,
		"avg_ms": elapsed * 1000 / count,
		"max_ms": times[-1],
		"peak_MB": peak / 1048576.,
		"objects": objects,
		"sent": sent,
		"lost": sent - delta,
		"us_tap": float(input_us) / maxi(1, sent),
		"calls": calls / count,
		"primitives": tris / count,
		"nodes_before": n,
		"nodes_after": get_node_count(),
		"memory_delta": OS.get_static_memory_usage() - mem_start,
		"purchases": buys
	}
	print("BENCH ", JSON.stringify(report))
	assert(delta == sent)
