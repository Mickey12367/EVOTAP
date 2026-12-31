extends Control
# Button in the demo sandbox. No game state, wallet or inventory writes.
var result = ""
var ui
var runs = []


func start(u):
	if not u.game.demo:
		return
	ui = u
	u.add_child(self)
	size = u.size
	mouse_filter = MOUSE_FILTER_STOP
	z_index = 90
	var banner = u.box(self, 70, 21, 940, 116, u.INK, 30)
	var status = u.text_at(banner, 8, 2, 924, 110, 41, "", u.WHITE)
	var saved = u.pc.duplicate(true)
	u.pc.offset = 0
	u.pc.sorting = 0
	u.pc.query = ""
	u.pc.filter = 0
	for j in 6:
		status.text = "G · %d / 6" % [j + 1]
		u.hide_panel()
		await get_tree().process_frame
		var t = Time.get_ticks_usec()
		u.open(1, 1)
		u.move_child(self, -1)
		var ready = Time.get_ticks_usec()
		await RenderingServer.frame_post_draw
		runs.append([(ready - t) * .001, (Time.get_ticks_usec() - t) * .001])
		await get_tree().process_frame
	u.pc = saved
	u.open(18)
	u.move_child(self, -1)
	var previous = runs.pop_front()
	var warm = runs.map(func(v): return v[1])
	warm.sort()
	result = (
		"EVOTAP 0.4.1 RC1 · G · %d/31\n%s · %.0f%%\nfirst UI %.1f ms\nfirst draw %.1f ms\nnext 5 p50 %.1f ms\np95/max %.1f ms\nGodot – frame_post_draw"
		% [
			u.state.pets.size(),
			str(get_viewport().size),
			get_viewport().scaling_3d_scale * 100,
			previous[0],
			previous[1],
			warm[2],
			warm[4]
		]
	)
	banner.hide()
	var sheet = u.box(self, 75, 400, 930, 968, "f7faff", 38, 2, 10)
	var field = u.place(sheet, TextEdit.new(), 33, 42, 864, 673)
	field.mouse_filter = MOUSE_FILTER_STOP
	field.editable = false
	field.add_theme_font_size_override("font_size", 39)
	field.text = result
	u.action(
		sheet,
		34,
		760,
		546,
		134,
		u.tr2("Копировать", "Copy"),
		func(): DisplayServer.clipboard_set(result)
	)
	u.action(sheet, 600, 760, 290, 134, u.tr2("Готово", "Done"), queue_free)
