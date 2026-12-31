extends SceneTree
const G = preload("res://scripts/game.gd")
const N = G.N
const B = G.B


func _initialize():
	for row in G.C.BUSINESS:
		var g = G.new(true, true)
		var id = row[0]
		g.money = B.cost(row, 0)
		g.state.level = row[1] - 1
		assert(not B.buy(g, id, 0))
		g.state.level += 1
		for n in 25:
			g.money = B.cost(row, n).sub(N.new(.01))
			assert(not B.buy(g, id, n))
			g.money = B.cost(row, n)
			assert(B.buy(g, id, n) and not g.money.m and not g.total.m)
			assert(g.passive().cmp(B.income(row, n + 1)) == 0)
			g.money = N.new(1e14)
			assert(not B.buy(g, id, n))
			if not n and row[1] < 100:
				assert(g.state.xp == 100)
		assert(not B.buy(g, id, 25))
	var a = G.new()
	a.PATH = "user://copy40"
	a.state.version = 6
	a.state.level = 5
	a.state.extras = {"shift": 8}
	a.state.levels = [11, 2, 82, 2, 3]
	a.state.legacy_bank = 8.2
	a.money = N.new(3100)
	a.save()
	a.state.businesses = {"bad": 3, "shop": -4, "coffee": "1", "bank": 2.5}
	assert(G.Store.write(a.PATH, G.Store.pack(a.state)))
	var g = G.new()
	g.PATH = a.PATH
	g.restore()
	assert(FileAccess.file_exists(g.PATH + ".pre-v10") and not g.state.businesses)
	assert(g.extra("shift") == 8 and g.state.legacy_bank == 8.2)
	assert(not B.buy(g, "bad", 0))
	var base = g.passive()
	assert(B.buy(g, "coffee", 0))
	var expected = base.add(B.income(G.C.BUSINESS[0], 1))
	assert(g.passive().cmp(expected) == 0)
	assert(g.daily_reward().cmp(expected.mul(N.new(60))) == 0)
	g.restore()
	assert(g.state.xp == 100 and g.money.cmp(N.new(100)) == 0)
	g.pets.away(g.state.last + 50000)
	assert(g.state.away_secs == 28800)
	assert(g.pets.collect() and not g.pets.collect())
	g.restore()
	assert(not g.pets.collect())
	g.total = N.new(1e13)
	for i in range(1, 15):
		assert(g.evolve(i) and g.state.businesses.coffee == 1)
	print(
		"PASS 250 purchases, exact price, short by .01, stale, caps, XP, v6 copy, offline, daily and 14 stages"
	)
	quit()
