extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(320, 568)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	m.set_process(false)
	var ui = m.ui
	var l = ui.balance
	var worst = 1e5
	var count = 0
	# All single and double suffixes plus rollover and very long examples.
	var suffixes = range(1, 689) + [18287, 18288, 99999, 1000000000]
	for e in suffixes:
		var px = 0
		for amount in [99.99, 100, 100.01, 111.11, 888.88, 962.98, 999.99, 999.999]:
			var value = m.Game.N.new(amount, e).fmt()
			ui.display_amount(value)
			if amount == 100:
				px = l.get_theme_font_size("font_size")
			if amount >= 100 and amount <= 999.99:
				assert(l.get_theme_font_size("font_size") == px)
			var width = (
				l
				. get_theme_font("font")
				. get_string_size(value, 0, -1, l.get_theme_font_size("font_size"))
				. x
			)
			var pad = (
				width * .5
				+ 1
				+ maxi(
					l.get_theme_constant("outline_size"),
					l.get_theme_constant("shadow_outline_size")
				)
			)
			var gap = (minf(540 - ui.avatar_edge, ui.settings_edge - 540) - pad) / ui.pixel_scale
			assert(gap >= 8)
			worst = minf(gap, worst)
			count += 1
	print("SUFFIX PASS ", count, " at 320 minimum ", worst)
	quit()
