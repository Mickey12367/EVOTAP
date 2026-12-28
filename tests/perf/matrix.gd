extends SceneTree
var m


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	var args = OS.get_cmdline_user_args()
	var slot = int(args[-1])
	root.size = Vector2i(270, 480)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var square = slot >= 2
	m.city(square)
	await create_timer(.5).timeout
	m.game.state.quality = 2 * (slot % 2)
	m.apply_settings()
	for count in [0, 1, 5]:
		for speed in [0, 15]:
			seed(113)
			m.set_team(range(count))
			await record(count, speed, "base")
	if slot == 3:
		m.set_team([])
		await record(0, 0, "before")
		for cycle in 2:
			for i in 20:
				m.ui.open(1)
				m.ui.set_tab(1)
				m.ui.select_pet(i % 5)
				m.set_team(range(i % 6))
				await process_frame
				m.ui.open(2)
				await create_timer(.21).timeout
			m.switch_mode()
			await process_frame
			m.switch_mode()
			m.set_team([])
			m.game.state.quality = 2
			m.apply_settings()
			await record(0, 0, "after" if cycle == 0 else "repeat")
	quit()


func inventory():
	var materials = {}
	for n in root.find_children("*", "GeometryInstance3D", true, false):
		if n.material_override:
			materials[n.material_override] = true
	return [
		get_node_count(),
		root.find_children("*", "Camera3D", true, false).size(),
		root.find_children("*", "SubViewport", true, false).size(),
		materials.size(),
		OS.get_static_memory_usage()
	]


func record(count, speed, tag):
	var begin = Time.get_ticks_usec()
	while Time.get_ticks_usec() - begin < 5000000:
		await process_frame
	var before = inventory()
	var prev = m.game.state.taps
	var calls = 0.
	var prim = 0.
	var sent = 0
	var times = []
	var event = InputEventScreenTouch.new()
	event.pressed = true
	begin = Time.get_ticks_usec()
	var last = begin
	while last - begin < 20000000:
		event.position = m.world.cam.unproject_position(m.world.coin.position)
		while sent < ceili((last - begin) * speed / 1e6):
			m._unhandled_input(event)
			sent += 1
		await process_frame
		var now = Time.get_ticks_usec()
		times.append((now - last) / 1000.)
		last = now
		calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		prim += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	var n = times.size()
	var raw = times.duplicate()
	times.sort()
	print(
		"RESULT ",
		JSON.stringify(
			{
				"scene": "city" if m.world.rich else "yard",
				"tag": tag,
				"q": m.world.quality,
				"pets": count,
				"tps": speed,
				"fps": n * 1e6 / (last - begin),
				"p95": times[ceili(.95 * n) - 1],
				"sent": sent,
				"lost": sent - m.game.state.taps + prev,
				"calls": calls / n,
				"primitives": prim / n,
				"before": before,
				"after": inventory(),
				"intervals": raw
			}
		)
	)
