extends SceneTree
const G = preload("res://scripts/game.gd")
const N = G.N


func _initialize():
	for n in [0, 1, 82, 100000]:
		var g = G.new()
		g.PATH = "user://trial" + str(n)
		var old = {
			"version": 5,
			"money": [20, 0],
			"total": [456, 0],
			"levels": [0, 3, n, 5, 4],
			"pets": [6],
			"active": [6],
			"stage": 1
		}
		var data = G.Store.pack(old)
		assert(G.Store.write(g.PATH, data))
		for j in 2:
			g.restore()
			assert(FileAccess.get_file_as_string(g.PATH + ".pre-v10").strip_edges() == data)
			assert(
				(
					g.state.levels == old.levels
					and g.state.version == 10
					and is_equal_approx(g.state.legacy_bank, .1 * n)
				)
			)
			var expected = maxf(1 + .1 * n * 1.2, (1 + .1 * n) * 1.1)
			assert(is_equal_approx(g.bank_factor(), expected))
			assert(g.team_bonus().cmp(N.new(g.pets.income * 1.8 * expected)) == 0)
			var before = g.passive()
			assert(before.cmp(N.new((g.pets.income + .15) * 1.8 * expected)) == 0)
			var daily = g.daily_reward()
			assert(not g.buy(2) and not g.buy(2, -1))
			assert(g.pets.apply([]) and is_equal_approx(g.bank_factor(), 1 + .1 * n))
			assert(
				(
					g.pets.apply([6])
					and g.passive().cmp(before) == 0
					and daily.cmp(g.daily_reward()) == 0
				)
			)
			assert(N.unpack(g.state.last_income).cmp(before) == 0)
		assert(g.gift() and not g.gift())
		g.restore()
		assert(not g.gift())
		print(n, " legacy OK ", g.passive().fmt())
	var g = G.new()
	g.PATH = "user://purchases"
	g.money = N.new(1e14)
	var s = g.state
	s.pets = [7, 23]
	s.slots = 2
	assert(g.pets.apply([7, 23]))
	for id in G.U.EXTRA:
		var cfg = G.U.EXTRA[id]
		s.level = cfg.at - 1
		assert(not g.buy(id, -1))
		s.level = cfg.at
		var cost = g.quote(id, 1).cost
		var cash = g.money
		g.money = cost
		assert(g.quote(id, -1).n == 1 and g.buy(id, -1) and not g.buy(id))
		g.money = cash
		assert(g.buy(id, 10))
		if g.extra(id) < cfg.cap:
			assert(g.buy(id, 100))
		assert(g.extra(id) == cfg.cap and not g.buy(id))
		print(id, " cap ", cfg.cap, " ", g.benefit(id))
	assert(is_equal_approx(g.grace(), 3 * g.pets.factor("grace")))
	assert(is_equal_approx(g.critical_power(), 6.5 * g.pets.factor("power")))
	for j in 99:
		g.hit(1)
	g.tick(300)
	g.save()
	g.restore()
	assert(s.hundred_count == 99)
	var xp = s.xp
	g.pets.mods.double = 100
	var v = g.hit(0.)
	assert(v.cmp(g.tap().mul(N.new(g.combo() * g.critical_power() * 2 + 14))) == 0)
	assert(s.taps == 100 and s.xp == xp + 3 and s.hundred_count == 0)
	s.levels[1] = 1
	g.save()
	var t = s.last
	g.pets.away(t + 86400)
	assert(s.away_secs == 28800 and g.pets.collect() and not g.pets.collect())
	print("CAPS MAX BONUS OFFLINE PASS")
	quit()
