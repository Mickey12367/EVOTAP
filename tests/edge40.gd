extends SceneTree
const G = preload("res://scripts/game.gd")
const N = G.N
const B = G.B


func _initialize():
	# Buying at 750 ms must only credit the last quarter-second on tick.
	var g = G.new(true, true)
	g.state.level = 10
	g.money = N.new(13000)
	g.tick(.75)
	assert(B.buy(g, "bakery", 0))
	assert(g.state.businesses.size() == 1 and g.state.xp == 100)
	assert(B.buy(g, "coffee", 0) and g.state.xp == 100)
	g.tick(.25)
	assert(g.money.cmp(N.new(11.5)) == 0)
	g.tick(1)
	assert(g.money.cmp(N.new(57.5)) == 0)
	g.state.levels[4] = 45
	g.state.global = [10, 0]
	g.state.stage = 15
	assert(g.passive().cmp(N.new(46)) == 0)
	var invalid = G.new()
	invalid.state.level = 10
	invalid.PATH = "user://no-such-folder-40/slot"
	invalid.money = N.new(3000)
	assert(not B.buy(invalid, "coffee", 0))
	assert(not invalid.state.businesses and invalid.money.cmp(N.new(3000)) == 0 and not invalid.state.xp)
	print("PASS skip, partial tick, flat income under boosts, rollback")
	call_deferred("roundtrip")


func roundtrip():
	assert("--demo" not in OS.get_cmdline_user_args())
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var real = m.game
	real.PATH="user://edge40"
	real.money = N.new(4400)
	real.state.level = 5
	assert(B.buy(real, "coffee", 0))
	for j in 5:
		m.switch_mode()
		m.business_demo(j)
		assert(m.game.demo)
		m.switch_mode()
		assert(m.game == real and not m.game.demo)
		assert(real.state.businesses == {"coffee":1} and real.state.xp == 100)
		assert(real.money.cmp(N.new(1400)) == 0)
		await process_frame
	await create_timer(1.).timeout
	m.queue_free()
	await process_frame
	await process_frame
	print("PASS all demo scenarios restore the real slot")
	quit()
