extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(270, 480)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)

	for job in ["H0", "L0", "H+", "L+", "Hx", "Lx", "Lx", "Hx", "L+", "H+", "L0", "H0"]:
		seed(43)
		m.start(true)
		var s = m.game.state
		s.quality = 2 if job[0] == "H" else 0
		s.show_fps = true
		m.apply_settings()
		assert(m.world.cam.current)
		await create_timer(3).timeout
		var prev = Time.get_ticks_usec()
		var start = prev
		var ms = []
		var sent = 0
		var events = [[2, "high"], [3, "close"], [5, "gift"], [6, "reward"]]
		var durations = []
		for second in 12:
			while prev - start < (second + 1) * 1000000:
				await process_frame
				var now = Time.get_ticks_usec()
				var t = (now - start) * .000001
				ms.append((now - prev) * .001)
				prev = now
				while sent < floori(5 * (minf(t, 2.) + clampf(t - 3, 0, 2) + clampf(t - 6, 0, 6))):
					m.strike(0)
					sent += 1
				while events and events[0][0] <= t:
					var op = events.pop_front()[1]
					var a = Time.get_ticks_usec()
					if op == "high":
						m.ui.open(7)
						if job[0] == "L":
							m.ui.set_quality(2)
					if op == "close":
						m.ui.open(2)
					if op == "gift" and job[1] != "0":
						m.ui.open(5)
					if op == "reward":
						if job[1] == "+":
							m.ui.claim()
						elif job[1] == "x":
							m.ui.open(2)
					durations.append(Time.get_ticks_usec() - a)
			ms.sort()
			print(
				"PAIR ",
				job,
				" ",
				second + 1,
				" ",
				ms.size() * 1000. / ms.reduce(func(a, b): return a + b, 0.),
				" ",
				ms[ceili(.95 * ms.size()) - 1],
				" ",
				ms.max(),
				" ",
				Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				" ",
				s.taps
			)
			ms = []
		assert(s.taps == 50 and s.quality == 2 and m.world.pets.size() == 3)
		print("EVENT ", job, " ", durations)
	quit()
