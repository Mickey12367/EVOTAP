extends SceneTree
const G = preload("res://scripts/game.gd")
const N = G.N


func _initialize():
	var g = G.new()
	g.PATH = "user://unit12"
	g.tick(300)
	assert(g.state.pets.is_empty() and g.state.active.is_empty() and g.state.slots == 1)
	assert(g.passive().m == 0 and g.money.m == 0 and g.state.xp == 0)
	assert(g.hit(0).fmt() == "0,01 ₽" and g.state.xp == 1)
	g.hit(0)
	assert(g.state.xp == 4 and g.state.crits == 1)
	assert(not g.adopt() and not g.avatar(0) and not g.equip(3))
	g.money = N.new(5)
	assert(g.adopt() and not g.adopt() and g.money.m == 0 and g.state.xp == 54)
	g.tick(30)
	assert(g.money.fmt() == "1,56 ₽" and g.state.xp == 54 and g.avatar(0))
	assert(g.equip(0) and g.passive().m == 0 and g.equip(0))
	g.P.gain(g.state, 3500)
	assert(g.state.level > 3 and g.state.xp > 0)
	var xp = g.state.xp
	assert(g.claim(2) and not g.claim(2) and g.claim() and not g.claim() and g.state.xp == xp)
	var copy = G.new()
	copy.PATH = g.PATH
	copy.restore()
	assert(not copy.claim() and copy.state.avatar == 0 and copy.state.xp == xp and not copy.adopt())
	g.P.gain(g.state, 1000000000)
	assert(g.state.level == 100 and g.state.xp == 0)
	g.state.stage = 15
	assert(g.rebirth("0:0"))
	assert(g.state.level == 100 and g.state.pets == [0])
	print("START, PET, XP, REWARDS PASS")
	for ver in ["010", "011"]:
		var p = "user://legacy" + ver + str(Time.get_ticks_usec())
		var old = FileAccess.get_file_as_string("res://tests/v" + ver + ".save")
		var f = FileAccess.open(p, FileAccess.WRITE)
		f.store_string(old)
		f.close()
		var m = G.new()
		m.PATH = p
		m.restore()
		assert(FileAccess.get_file_as_string(p + ".pre-v11") == old)
		assert(
			m.state.version == 11 and m.state.slots == 5 and m.state.pets == [0] and not m.adopt()
		)
		assert(m.money.fmt() == ("11,75 ₽" if ver == "010" else "525,32K ₽"))
		var prev = [m.state.level, m.state.xp, m.state.taps, m.state.levels.duplicate()]
		m.restore()
		assert(prev == [m.state.level, m.state.xp, m.state.taps, m.state.levels])
		print("v", ver, " migration ", prev)
	for id in G.U.BASE:
		for count in [1, 10, 100, 1000]:
			var a = G.new(true, true)
			var expected = N.new()
			for j in count:
				expected = expected.add(a.price(id))
				a.state.levels[id] += 1
			a.state.levels[id] = 0
			a.money = expected
			var q = a.quote(id, -1)
			assert(q.n == count and q.cost.cmp(expected) == 0)
			assert(a.buy(id, -1) and a.money.m == 0 and not a.buy(id, -1))
			assert(a.state.levels[id] == count)
	print("MAX, MIGRATION PASS")
	for strategy in [0, 1]:
		var sim = G.new(true, true)
		seed(112)
		var marks = {}
		for i in range(1, 3001):
			sim.hit()
			sim.tick(1. / 3.)
			if sim.money.cmp(sim.price(0)) >= 0 and not marks.has("upgrade"):
				marks.upgrade = i
				if strategy:
					sim.buy(0)
			if sim.money.cmp(N.new(5)) >= 0 and not marks.has("cat"):
				marks.cat = i
				sim.adopt()
			if sim.state.level >= 2 and not marks.has("level2"):
				marks.level2 = i
			if i in [100, 300, 1000, 3000]:
				marks[i] = [sim.state.level, sim.state.xp, sim.money.fmt()]
		print("SIM ", strategy, " ", marks)
	quit()
