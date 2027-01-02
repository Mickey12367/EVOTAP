extends SceneTree
var m
var min_gap = INF


func _initialize():
	run.call_deferred()


func rect(label):
	var t = label.get_global_transform_with_canvas()
	var ink = (
		label.get_theme_constant("outline_size")
		+ maxi(0, label.get_theme_constant("shadow_offset_y"))
	)
	return t * Rect2(Vector2.ZERO, label.size).grow(ink)


func run():
	var path = "res://build/edges512/"
	DirAccess.make_dir_recursive_absolute(path)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var g = m.game
	assert(g.demo)
	m.mine_demo()
	var u = m.ui
	u.skip_flight()
	var s = g.state
	var checks = 0
	for size in [
		Vector2i(375, 667),
		Vector2i(390, 844),
		Vector2i(430, 727),
		Vector2i(430, 932),
		Vector2i(1920, 1080)
	]:
		if "--short" in OS.get_cmdline_user_args():
			break
		root.size = size
		await process_frame
		for en in [false, true]:
			if s.en != en:
				u.mine_setting("en")
			u.demo_ore(15, 3)
			for fps in [false, true]:
				s.show_fps = fps
				m.perf.refresh = 0
				for count in [9, 10, 48, 50, 199, 200, 1000, 1234567890]:
					g.streak = count
					g.idle = 0
					u.hit([32000000., 80000000., 2])
					u.refresh()
					await RenderingServer.frame_post_draw
					assert(u.combo.text.is_empty() == (count < 10))
					var c = rect(u.combo)
					var gap = (rect(u.ore_label.get_parent()).position.y - c.end.y) / u.pixel_scale
					min_gap = minf(gap, min_gap)
					assert(gap >= 6 and u.combo.mouse_filter == Control.MOUSE_FILTER_IGNORE)
					for other in [
						u.status_label,
						u.split_label,
						u.quick,
						u.balance.get_parent(),
						u.diagnostics
					]:
						if c.intersects(rect(other)):
							print("OVERLAP ", c, other, rect(other))
						assert(not c.intersects(rect(other)))
					assert(not rect(u.status_label).intersects(rect(u.split_label)))
					assert(u.combo.get_visible_line_count() == 1 or count < 10)
					checks += 1
					if count == 200:
						root.get_texture().get_image().save_jpg(
							path + "%d-%d-%d-%d.jpg" % [size.x, size.y, int(en), int(fps)], .97
						)
	print("PASS rect ", checks, " min gap CSS ", min_gap)
	seed(512)
	var crit = 0
	var count = 0
	var splits = 0
	for stage in [1, 2, 4, 10, 15]:
		for hz in [5, 12]:
			u.demo_ore(stage)
			s.mine.tools = [5, 4, 8, 32, 8, 2]
			var ev = InputEventScreenTouch.new()
			ev.position = m.world.cam.unproject_position(Vector3(0, 2.32, 0))
			var start = g.Mine.scalar(g.money)
			var earned = 0.
			var groups = 0
			for i in 100:
				var previous = s.mine.breaks
				for down in [true, false]:
					ev.pressed = down
					root.push_input(ev, true)
				assert(s.mine.hits == i + 1)
				crit += int(g.crit)
				count += 1
				var bonus = g.Mine.stat(g, 5) * (s.mine.breaks - previous)
				earned += (
					g.Mine.stat(g, 0) * g.Mine.combo(g) * (g.Mine.stat(g, 4) if g.crit else 1.)
					+ bonus
				)
				assert(u.impact_count <= ceili(hz * .32))
				if u.impact_count == 1:
					groups += 1
				g.tick(1. / hz)
				m.world.update(1. / hz)
				u.animate(1. / hz)
			var net = g.Mine.scalar(g.money) - start - g.Mine.stat(g, 1) * 100. / hz
			assert(absf(net - earned) < .001 and groups > 23)
			splits += s.mine.breaks
			print(stage, " @", hz, " net ", net, " groups ", groups, " breaks ", s.mine.breaks)
	print("PASS inputs ", count, " ordinary ", count - crit, " critical ", crit, " splits ", splits)
	u.demo_ore(1)
	g.money = g.N.new(436.11)
	g.total = g.N.new(649.)
	u.open(0)
	assert(u.tools[4][5].text.replace(",", ".").contains("213.89"))
	u.open(2)
	u.refresh()
	await RenderingServer.frame_post_draw
	var mouse = InputEventMouseButton.new()
	mouse.button_index = 1
	mouse.position = u.quick.get_global_rect().get_center()
	mouse.pressed = true
	root.push_input(mouse, true)
	g.earn(g.N.new(2.))
	u.refresh()
	mouse.pressed = false
	root.push_input(mouse, true)
	assert(s.stage == 1 and s.mine.tools[0] == 0)
	mouse.pressed = true
	root.push_input(mouse, true)
	mouse.pressed = false
	root.push_input(mouse, true)
	assert(s.stage == 2)
	u.demo_finish()
	assert(u.page == 20)
	u.rebirth_pit(g.Evo.run_id(s))
	assert(u.page == 21)
	u.verify_town()
	assert(
		(
			s.world == 0
			and m.ui.page == 6
			and m.ui.notice.text == u.tr2("Город сохранён", "Town intact")
		)
	)
	print("PASS press guard, shortfall, demo finish and town")
	quit()
