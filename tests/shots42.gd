extends SceneTree
var m


func _initialize():
	run.call_deferred()


func shot(key, frames = 9):
	for j in frames:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://build/" + key + ".jpg", .96)


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(430, 727)
	seed(42)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.business_demo(4)
	m.ui.hide_panel()
	m.set_team([0, 3, 4, 1, 30])
	m.set_process(false)
	var s = m.game.state
	s.last_site = "coffee"
	m.game.money = m.Game.N.new(962.98, 3)
	for stage in range(8, 16):
		m.stage_demo(stage)
		m.world.set_process(false)
		m.world._process(.01)
		m.ui.refresh()
		await shot("paper%d" % stage, 3)
		if stage == 12:
			var base = m.world.coin.scale
			if ProjectSettings.get_setting("application/config/version").ends_with("rc1"):
				for k in [75, 80, 85]:
					m.world.coin.scale = base * k * .01
					await shot("scale%d" % k, 2)
				m.world.coin.scale = base
			m.ui.open(4)
			await shot("overlay")
			m.ui.hide_panel()
		if stage >= 9:
			m.world.coin.rotate_y(PI)
			await shot("back%d" % stage, 2)
	m.business_demo(3)
	m.set_team([0, 3, 4, 1, 30])
	m.ui.empire.show()
	m.ui.empire.scroll.set_deferred("scroll_vertical", 952)
	await shot("shops")
	m.business_demo(1)
	m.ui.empire.show()
	await shot("short")
	m.ui.empire.show(0)
	await shot("cafe")
	print("SHOTS PASS")
	quit()
