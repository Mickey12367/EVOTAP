extends SceneTree


func _initialize():
	run.call_deferred()


func report(label, values):
	values.sort()
	print(
		label, " us median/p95/max ", values[values.size() / 2], " ", values[94], " ", values.back()
	)


func run():
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.set_process(false)
	m.game.PATH = "user://cycles"
	m.game.state.tutorial = true
	var build = []
	var draw = []
	var saves = []
	for j in range(-5, 100):
		var start = Time.get_ticks_usec()
		m.ui.open(5, 0)
		var ready = Time.get_ticks_usec()
		await RenderingServer.frame_post_draw
		var end = Time.get_ticks_usec()
		m.ui.hide_panel()
		await process_frame
		await process_frame
		var stamp = Time.get_ticks_usec()
		m.game.save()
		if j >= 0:
			saves.append(Time.get_ticks_usec() - stamp)
			build.append(ready - start)
			draw.append(end - start)
		if j in [-1, 24, 49, 74, 99]:
			print(
				j,
				" nodes, memory, VP, camera ",
				[
					get_node_count(),
					OS.get_static_memory_usage(),
					root.find_children("*", "SubViewport", true, false).size() + 1,
					root.find_children("*", "Camera3D", true, false).size()
				]
			)
	report("open", build)
	report("frame_post_draw", draw)
	report("save", saves)
	quit()
