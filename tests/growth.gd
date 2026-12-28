extends SceneTree
const G = preload("res://scripts/game.gd")
const N = G.N


func _initialize():
	var g = G.new()
	g.PATH = "user://legacy3_" + str(Time.get_ticks_usec())
	g.earn(N.new(6000))
	g.adopt()
	g.buy(4)
	g.state.xp = 71
	g.state.version = 3
	g.state.denomination = 0
	g.save()
	var original = FileAccess.get_file_as_string(g.PATH)
	var loaded = G.new()
	loaded.PATH = g.PATH
	loaded.restore()
	assert(FileAccess.get_file_as_string(g.PATH + ".pre-v5") == original)
	assert(loaded.state.version == 5 and loaded.state.xp == 71 and loaded.state.active == [0])
	assert(loaded.state.stage == 1 and loaded.eligible() and loaded.money.cmp(g.money) == 0)
	var cash = loaded.money
	assert(loaded.evolve(1) and not loaded.evolve(1))
	loaded.restore()
	assert(loaded.state.stage == 2 and loaded.money.cmp(cash) == 0)
	assert(loaded.evolve(2, true) and loaded.state.stage == 4 and not loaded.eligible())
	loaded.restore()
	assert(loaded.team_bonus().cmp(N.new(.05 * 1.04 * 1.2 * 6)) == 0)
	assert(loaded.hit(1).cmp(N.new(.01 * 1.2 * 6)) == 0)
	assert(loaded.hit(0).cmp(N.new(.01 * 1.2 * 6 * 5)) == 0)
	print("V3 BACKUP RELOAD DOUBLE-TAP MULTIPLIERS PASS")
	for style in 3:
		simulate(style)
	run.call_deferred()


func simulate(style):
	seed(811)
	var g = G.new(true, true)
	var marks = [0]
	var order = [[0, 4, 3, 1, 2], [4, 0, 1, 3, 2], [1, 2, 4]][style]
	var second = 0
	while not g.final_stage() and second < 864000:
		var rate = 4 if style == 0 or second < 90 else 1 if style == 1 else 0
		for i in rate:
			g.hit()
		g.tick(1)
		second += 1
		if second % 10 == 0:
			g.claim()
			if g.state.pets.is_empty():
				g.adopt()
			for id in order:
				if id == 3 and g.crit_chance(g.state.levels) >= .8:
					continue
				if g.price(id).cmp(g.money) <= 0:
					g.buy(id)
		if g.eligible():
			assert(g.evolve(g.state.stage))
			marks.append(second)
	print("SIM20 ", style, " ", marks)
	assert(g.final_stage())


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	assert(m.game.state.stage == 7 and m.game.face(8) == "10 ₽")
	m.simulate()
	for i in range(1, 15):
		var g = m.game
		g.earn(g.remaining())
		var cash = g.money
		m.ui.open(3)
		m.advance(i, false)
		m.advance(i, false)
		assert(g.money.cmp(cash) == 0 and g.state.stage == i + 1 and m.world.stage == i + 1)
		await process_frame
	assert(m.game.final_stage() and m.game.progress() == 1 and not m.game.evolve(15))
	await create_timer(.85).timeout
	var touch = InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = m.world.cam.unproject_position(m.world.coin.position)
	var mouse = InputEventMouseButton.new()
	mouse.device = -1
	mouse.button_index = 1
	mouse.pressed = true
	mouse.position = touch.position
	for i in 1000:
		m._unhandled_input(touch)
		m._unhandled_input(mouse)
	assert(m.game.state.taps == 1000 and m.game.streak == 1000)
	print("ALL 14 TRANSITIONS, END GAME, 1000 TOUCH + MOUSE PASS")
	await create_timer(.41).timeout
	quit()
