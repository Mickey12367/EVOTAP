extends SceneTree


func _initialize():
	assert("--demo" in OS.get_cmdline_user_args())
	run.call_deferred()


func run():
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var suite = m.suite
	suite.begin(m, false, 1)
	while suite.running:
		await process_frame
	print(suite.summary())
	var r = suite.reports[0]
	assert(r.sent == 160 and r.credited == 160)
	var out = FileAccess.open("res://build/E5.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(r))
	out.close()
	await create_timer(1.).timeout
	quit()
