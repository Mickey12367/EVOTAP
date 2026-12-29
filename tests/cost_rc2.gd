extends SceneTree


func _initialize():
	run.call_deferred()


func bench(key, cb, n = 100):
	var samples = []
	for i in n:
		var t = Time.get_ticks_usec()
		cb.call(i)
		samples.append(Time.get_ticks_usec() - t)
	var first = samples[0]
	samples.sort()
	print(
		"COST ",
		key,
		" first/p50/p95 us ",
		first,
		" ",
		samples[n / 2],
		" ",
		samples[ceili(.95 * n) - 1]
	)


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var g = m.game
	var temp = m.Game.new()
	temp.PATH = "user://rc2-cost"
	bench("quality", func(i): m.render_quality(2 if i % 2 == 0 else 0))
	bench("material", func(i): m.world.Animal.material())
	bench(
		"shader_new",
		func(i):
			var sh = Shader.new()
			sh.code = "shader_type spatial; void fragment(){ ALBEDO=vec3(0.5); }"
	)
	bench(
		"bonus",
		func(i):
			m.ui.flash("+343,20 ₽")
			m.ui.animate(.01)
			m.ui.notice_time = 0.
			m.ui.notice.text = ""
	)
	bench("audio", func(i): m.audio.play(4, g.state))
	bench("save", func(i): temp.save(), 30)
	bench("income", func(i): g.daily_reward(), 500)
	bench("ui", func(i): m.ui.refresh())
	bench(
		"gift_open",
		func(i):
			m.ui.open(5)
			m.ui.hide_panel(),
		20
	)
	await create_timer(1.).timeout
	print("AUDIO quiet ", m.audio.players.filter(func(p): return p.playing).size())
	quit()
