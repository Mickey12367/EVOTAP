extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var suite = m.suite
	var demo = m.game
	m.ui.open(12)
	await shot("demo")
	m.ui.open(12, 3)
	await shot("tool")
	suite.begin(m, false, 3)
	while suite.running:
		await process_frame
	assert(m.game == demo and m.game.demo and not m.game.state.taps)
	var r = suite.reports[0]
	print(suite.summary())
	assert(r.sent == 300 and r.credited == 300)
	assert(r.rows[8].light < .1 and r.rows[27].light > .9 and r.rows[-1].light < .1)
	assert(r.rows[-1].activePets == 5 and r.rows[-1].activeViews == 1)
	await shot("report")
	var out = FileAccess.open("res://build/I421.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(r))
	out.close()
	print("PASS I-City and demo restoration")
	quit()


func shot(label):
	for j in 10:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://build/v421-" + label + ".jpg", .94)
