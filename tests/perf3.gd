extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(270, 480)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	for mode in 2:
		var suite = m.suite
		suite.begin(m, mode == 0, mode)
		while suite.running:
			await process_frame
		print(suite.summary())
		var r = suite.reports[0]
		assert(r.sent == r.credited and r.sent == [340, 160][mode])
		var out = FileAccess.open("res://build/%s.json" % ["D", "E"][mode], FileAccess.WRITE)
		out.store_string(JSON.stringify(r))
		out.close()
	quit()
