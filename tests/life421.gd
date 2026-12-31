extends SceneTree
const G = preload("res://scripts/game.gd")


func _initialize():
	var g = G.new()
	g.PATH = "user://staff-test"
	var s = g.state
	s.levels[1] = 5
	var names = []
	assert(not g.life.appoint(g, 0, 0))
	s.active = [0]
	s.pets = [0]
	g.pets.refresh()
	for i in 10:
		var id = g.C.BUSINESS[i][0]
		s.businesses[id] = 1
		assert(not g.life.appoint(g, i, 1))
		s.businesses[id] = 10
		for j in 3:
			var name = g.life.STAFF[i][j][0]
			assert(name not in names)
			names.append(name)
			var before = g.passive().add(g.tap())
			assert(g.life.appoint(g, i, j))
			assert(g.passive().add(g.tap()).cmp(before) > 0)
			assert(not g.life.appoint(g, i, j))
			assert(g.life.appoint(g, i, -1))
			assert(g.passive().add(g.tap()).cmp(before) == 0)
		assert(g.life.appoint(g, i, 0))
	var gift = g.daily_reward()
	var base = g.passive()
	for i in 5:
		s.fest = i
		s.fest_left = 1
		var pay = g.live_passive()
		assert(pay.add(g.live_tap()).cmp(base.add(g.tap())) > 0 and g.daily_reward().cmp(gift) == 0)
		var prior = g.money
		g.tick(1)
		assert(g.money.cmp(prior.add(pay)) == 0 and s.fest == -1)
	s.fest = 1
	s.fest_left = 31
	assert(g.Store.save(g))
	var h = G.new()
	h.PATH = g.PATH
	h.restore()
	assert(
		h.state.directors == s.directors and h.state.fest_left == 31 and h.passive().cmp(base) == 0
	)
	assert(G.N.unpack(h.state.last_income).cmp(base) == 0)
	for i in 14:
		var a = G.new()
		a.PATH = "user://rc412-%d" % i
		a.state.version = 9
		a.state.stage = i + 1
		var old = (G.RC412_GOALS[i] + G.RC412_GOALS[i + 1]) * .5
		a.total = G.N.new(old * .75)
		a.state.evolution_credit = G.N.new(old * .25).pack()
		assert(G.Store.save(a))
		for j in 2:
			h = G.new()
			h.PATH = a.PATH
			h.restore()
			assert(h.total.cmp(a.total) == 0 and is_equal_approx(h.progress(), .5))
	print(
		"PASS 30 distinct managers, remove, stale, save, 5 events, offline and daily, v9 stage + credit"
	)
	quit()
