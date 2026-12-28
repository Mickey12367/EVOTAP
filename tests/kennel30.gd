extends SceneTree
const G = preload("res://scripts/game.gd")
const N = G.N


func _initialize():
	var g = G.new()
	g.PATH = "user://world30-" + str(Time.get_ticks_usec())
	var p = g.pets
	var s = g.state
	assert(not p.hatch(0, 1, 0) and not g.adopt())
	g.earn(N.new(5))
	assert(g.adopt() and not g.adopt() and not p.hatch(0, 1, 0))
	assert(p.base(0) == .05 and g.passive().cmp(N.new(.052)) == 0)
	g.earn(N.new(1e16))
	s.level = 40
	s.stage = 15
	for i in range(1, 5):
		assert(p.slot(i) and not p.slot(i))
	for k in 6:
		for count in [1, 3, 10]:
			var rev = s.revision
			var money = g.money
			assert(p.hatch(k, count, rev) and s.receipt.size() == count)
			assert(not p.hatch(k, count, rev))
			var restored = G.new()
			restored.PATH = g.PATH
			restored.restore()
			assert(
				(
					restored.state.opened == s.opened
					and restored.money.cmp(money.sub(N.new(count * p.E.COST[k]))) == 0
				)
			)
			assert(restored.state.receipt.size() == count)
			s.receipt.clear()
			assert(not p.hatch(k, count, rev))
	s.copies[0] = 62
	for j in 5:
		assert(p.star(0))
	assert(s.copies[0] == 0 and not p.star(0) and p.base(0) == .5)
	s.tokens = 4
	for n in [1, 5, 10, -1]:
		assert(p.level_up(0, n))
	assert(s.tokens == 0 and s.pet_levels[0] == 50 and not p.level_up(0, 1))
	s.pets = range(30)
	s.pinned = [0]
	for goal in 5:
		var ids = p.best(goal)
		assert(ids.size() == 5 and 0 in ids and p.apply(ids))
		var rate = g.passive()
		assert(p.apply(ids) and g.passive().cmp(rate) == 0)
	assert(not p.apply([0, 0]))
	for n in p.MILE:
		assert(p.reward(n) and not p.reward(n))
		s.receipt.clear()
	g.save()
	var now = s.last
	p.away(now - 1000)
	assert(not p.collect())
	p.away(now + 20000)
	assert(s.away_secs == 14400 and p.collect() and not p.collect())
	var r = G.new()
	r.PATH = g.PATH
	r.restore()
	assert(not r.pets.collect() and r.state.badges.size() == 6 and r.state.active.size() == 5)
	var demo = G.new(true)
	demo.state.stage = 15
	demo.earn(N.new(1e16))
	for i in 100:
		demo.pets.force = i % 6
		assert(demo.pets.hatch(i % 6, 10, i))
		for hit in demo.state.receipt:
			assert(G.C.RARITY[hit[0]] == i % 6)
		demo.state.receipt.clear()
	assert(demo.state.opened == 1000)
	print("KENNEL PASS")
	quit()
