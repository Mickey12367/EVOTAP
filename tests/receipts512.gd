extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(430, 727)
	var main = load("res://Main.tscn").instantiate()
	root.add_child(main)
	var g = main.game
	assert(g.demo)
	main.mine_demo()
	var u = main.ui
	var s = g.state
	u.skip_flight()
	u.demo_ore(1)
	g.streak = 39
	for j in 6:
		main.dig(Vector2.ZERO)
	assert(u.status_label.text == "6 ударов  ·  +19,2 кг")
	assert(g.Mine.scalar(g.money) == 19.2 or absf(g.Mine.scalar(g.money) - 19.2) < 1e-8)
	u.animate(.33)
	main.dig(Vector2.ZERO)
	assert(u.status_label.text == "+3,2 кг")
	s.mine.tools[3] = 30
	u.animate(.4)
	u.hit(g.Mine.hit(g, .01))
	u.hit(g.Mine.hit(g, .92))
	assert(not g.crit and u.critical_count == 1 and u.status_label.text.ends_with("крит ×1"))
	u.demo_ore(1)
	s.mine.tools = [0, 0, 50, 35, 50, 0]
	g.streak = 90
	for j in 2:
		var result = g.Mine.hit(g, .01)
		main.world.strike(Vector2.ZERO, true)
		u.hit(result)
	assert(u.split_count == 8 and u.split_sum == 64 and u.impact_sum == 42)
	assert(u.split_label.text == "8 расколов  ·  +64 кг")
	assert(is_equal_approx(g.Mine.scalar(g.money), 106.))
	assert(main.world.mat.get_shader_parameter("level") == 0.)
	main.world.update(.02)
	assert(main.world.mat.get_shader_parameter("pulse") == 0.)
	u.demo_ore(1, 1)
	u.mine_setting("few")
	u.open(2)
	main.dig(Vector2.ZERO)
	assert(s.mine.breaks == 1 and not main.world.shards.visible)
	main.dig(Vector2.ZERO)
	assert(s.mine.hits == 2 and main.world.mat.get_shader_parameter("level") > 0)
	g.money = g.N.new(649.9999)
	u.open(0)
	assert(u.tools[4][5].text == "Не хватает <0,01 кг")
	s.mine.tools[4] = 50
	u.refresh()
	assert(u.tools[4][4].text == "Макс.")
	s.extras.shift = 7
	assert(g.offline_limit() == 14400)
	s.perks.time = 7
	u.open(1)
	assert(g.offline_limit() == 27000)
	var ledger = s.worlds["0"]
	var original = g.Store.pack(ledger)
	var a = u.Atlas51.progress_at(g, 0, ledger.at)
	var b = u.Atlas51.progress_at(g, 0, ledger.at + ledger.limit)
	assert(a[2].m > 0 and b[2].m == 0 and g.Store.pack(ledger) == original)
	print(
		"PASS 6 hits / 19.2, crit group, 8 splits / 64, fresh ore, reduced FX, tiny deficit, max, extended cap, read-only map"
	)
	quit()
