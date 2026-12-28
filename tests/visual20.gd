extends SceneTree
var m


func _initialize():
	run.call_deferred()


func snap(name):
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	assert(
		(
			root.get_texture().get_image().save_jpg(
				"res://build/v0.2.0/shots/" + name + ".jpg", .96
			)
			== OK
		)
	)
	print("SHOT ", name)


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	seed(20)
	root.size = Vector2i(390, 844)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.game.state.quality = 2
	m.set_team(range(5))
	for i in range(1, 16):
		m.stage_demo(i)
		assert(m.game.state.stage == m.world.stage)
		await snap("stage%02d" % i)
	if "--quick" in OS.get_cmdline_user_args():
		quit()
		return
	m.stage_demo(7)
	m.game.total = m.game.N.new(1100000)
	m.game.state.show_fps = true
	for en in [false, true]:
		m.game.state.en = en
		m.ui.build()
		for size in [
			Vector2i(360, 800), Vector2i(390, 844), Vector2i(430, 932), Vector2i(1920, 1080)
		]:
			root.size = size
			for page in [2, 3, 6, 12, 13]:
				m.ui.open(page)
				await snap(("en" if en else "ru") + str(size.x) + "_" + str(page))
	quit()
