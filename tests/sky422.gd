extends SceneTree
var m
var count = 0
var least = 2.
var gap = INF
const SIZES = [
	Vector2i(375, 667),
	Vector2i(390, 844),
	Vector2i(430, 727),
	Vector2i(430, 932),
	Vector2i(1920, 1080)
]


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.set_process(false)
	var s = m.game.state
	for r in m.Game.C.BUSINESS:
		s.businesses[r[0]] = 25
	s.last_site = "corporation"
	s.quality = 2
	s.level = 100
	s.fest = 1
	s.fest_left = 58
	m.game.streak = 223
	m.game.money = m.Game.N.new(999.99, 12)
	for size in SIZES:
		root.size = size
		await process_frame
		for stage in range(1, 16):
			m.stage_demo(stage)
			var w = m.world
			w.set_process(false)
			var a = w.street
			var ui = m.ui
			await process_frame
			var area = Rect2(Vector2.ZERO, root.get_visible_rect().size)
			var avoid = [
				ui.balance,
				ui.portal.get_parent(),
				ui.reward_dot.get_parent(),
				ui.settings_button,
				ui.ring.get_parent(),
				ui.tap.get_parent(),
				ui.rate.get_parent(),
				ui.festival.get_parent(),
				ui.combo
			]
			var blocked = [Rect2(ui.position + Vector2(235, 0), Vector2(602, 121))]
			for ctrl in avoid:
				blocked.append(ctrl.get_global_rect().grow(4.))
			var bounds = AABB()
			for part in a.balloon.get_children():
				bounds = bounds.merge(part.transform * part.mesh.get_aabb())
				assert(not part.material_override.no_depth_test)
			var hi = Vector2(INF, INF)
			var lo = -hi
			var first
			for light in [0., 900.]:
				a.illuminate(w, light)
				for k in range(361):
					a.fly(a.FLIGHT_PERIOD * k / 360., s.fest, 1.)
					assert(a.balloon.visible)
					var box = a.balloon.global_transform * bounds
					# Front of nearest background building is behind the entire basket.
					assert(box.position.z > (-12. if w.rich else -10.) and box.position.y > 4.5)
					var p = w.cam.unproject_position(box.position + Vector3.UP * box.size.y)
					var q = w.cam.unproject_position(box.end - Vector3.UP * box.size.y)
					var rect = Rect2(p, q - p)
					hi = hi.min(p)
					lo = lo.max(q)
					assert(area.encloses(rect) and a.flight_rect.grow(.5).encloses(rect))
					assert(q.y < a.sky_bottom)
					for other in blocked:
						assert(not rect.intersects(other))
					gap = minf(gap, a.sky_bottom - q.y)
					count += 1
					if k == 0:
						first = box
					if k == 360:
						assert(first.position.is_equal_approx(box.position))
					if k == 90 and size.x == 430 and size.y == 727:
						w.coin.position = Vector3(0, w.center_y + 1.329, 0)
						w.coin.rotation = Vector3(-.294, .047 if stage >= 9 else .42, .025)
						w.coin.scale = Vector3.ONE * (.8 if stage >= 9 else 1.)
						await RenderingServer.frame_post_draw
						root.get_texture().get_image().save_jpg(
							"res://build/sky422/%02d-%d.jpg" % [stage, light], .92
						)
			least = minf(least, a.flight_scale)
			print(
				size,
				" stage ",
				stage,
				" scale ",
				snappedf(a.flight_scale, .01),
				" flight ",
				hi,
				" ",
				lo,
				" roof ",
				a.sky_bottom
			)
			a.fly(0., -1, .12)
			assert(a.balloon.visible and a.balloon.scale.x < a.flight_scale)
			a.fly(.8, -1, .7)
			assert(not a.balloon.visible)
	print(
		"PASS 15 stages x 5 viewports x day and night, ",
		count,
		" positions, min scale ",
		least,
		" min roof gap ",
		gap
	)
	quit()
