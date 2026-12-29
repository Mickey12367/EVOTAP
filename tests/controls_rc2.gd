extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(270, 480)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var suite = m.suite
	suite.begin(m, false, 2)
	while suite.running:
		await process_frame
	var f = FileAccess.open("res://build/controls.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(suite.reports))
	f.close()
	print(suite.summary())
	for r in suite.reports:
		assert(r.sent == 75 and r.credited == 75)
		assert(r.rows.back().stage == 7)
	print("CONTROLS PASS")
	quit()
