extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.interface_demo()
	m.set_process(false)
	var ui = m.ui
	var l = ui.balance
	var count = 0
	for d in [
		Vector2i(430, 727),
		Vector2i(430, 932),
		Vector2i(430, 727),
		Vector2i(390, 844),
		Vector2i(375, 667),
		Vector2i(360, 640),
		Vector2i(320, 568),
		Vector2i(1920, 1080)
	]:
		root.size = d
		await process_frame
		await process_frame
		var worst = Vector2(1e5, 1e5)
		for en in [false, true]:
			m.game.state.en = en
			for level in [1, 10, 100]:
				m.game.state.level = level
				ui.refresh()
				ui.ring.pulse = .5
				ui.ring.update(0, .9)
				for e in range(1, 39):
					for amount in [99.99, 100, 100.01, 111.11, 888.88, 962.98, 999.99, 999.999]:
						var value = m.Game.N.new(amount, e).fmt()
						if amount == 999.999:
							assert(value == m.Game.N.new(1, e + 1).fmt())
						ui.display_amount(value)
						var px = l.get_theme_font_size("font_size")
						var half = (
							l.get_theme_font("font").get_string_size(value, 0, -1, px).x * .5
							+ maxi(
								l.get_theme_constant("outline_size"),
								l.get_theme_constant("shadow_outline_size")
							)
							+ 1
						)
						var center = l.position.x + l.size.x * .5
						var gaps = (
							Vector2(
								center - half - ui.avatar_edge, ui.settings_edge - center - half
							)
							/ ui.pixel_scale
						)
						worst = worst.min(gaps)
						assert(
							(
								gaps.x >= 8
								and gaps.y >= 8
								and center == 540
								and value.ends_with(" ₽")
								and l.text == value
							)
						)
						count += 1
		print(d, "  CSS ", worst)
	print("BOUNDS PASS ", count)
	quit()
