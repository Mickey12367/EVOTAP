extends SceneTree
const G = preload("res://scripts/game.gd")
const E = preload("res://scripts/eggs.gd")


func _initialize():
	var rng = RandomNumberGenerator.new()
	rng.seed = 606
	for k in 6:
		var t = E.table(k, 0, true)
		var count = [0, 0, 0]
		assert(t.pools[5] == ([28, 29, 30] if k == 5 else [28, 29]))
		for j in 1000000:
			var id = E.draw(t, rng)
			if id >= 28:
				count[id - 28] += 1
		print("1M egg ", k + 1, " mythics ", count)
		assert(count[2] == 0 if k != 5 else count.all(func(x): return abs(x - 6666.67) < 500))
	var g = G.new()
	g.PATH = "user://bao6test"
	var old = {
		"version": 6,
		"level": 10,
		"money": [5, 0],
		"total": [865, 0],
		"levels": [4, 1, 2, 3, 4],
		"pets": range(30),
		"active": [0, 1, 2, 3, 4],
		"slots": 5,
		"stage": 13,
		"pet_levels": range(1, 31),
		"badges": [25],
		"stars": [],
		"copies": []
	}
	assert(G.Store.write(g.PATH, G.Store.pack(old)))
	g.restore()
	var s = g.state
	var p = g.pets
	assert(
		(
			s.pets.size() == 30
			and s.active == old.active
			and s.pet_levels[29] == 30
			and s.pet_levels[30] == 1
			and s.seen_extras.size() == 3
		)
	)
	assert(p.reward(30) and not p.reward(30))
	g.money = g.N.new(1e14)
	g.demo = true
	p.force = 5
	p.rng.seed = 52
	for n in [1, 3, 10, 10]:
		var rev = s.revision
		assert(p.hatch(5, n, rev) and s.receipt.size() == n and not p.hatch(5, n, rev))
		s.receipt.clear()
	assert(s.pets.size() == 31 and p.star(30) and not p.reward(30))
	assert(p.apply([30, 0, 3, 4, 7]))
	s.pinned = [30]
	for i in 5:
		assert(p.best(i).size() == 5 and 30 in p.best(i))
	assert(is_equal_approx(p.offline_rate(), 27.5))
	g.demo = false
	g.save()
	var h = G.new()
	h.PATH = g.PATH
	h.restore()
	assert(h.state.active == s.active and h.state.stars[30] == 1 and h.state.pets.size() == 31)
	var now = h.state.last + 100
	h.pets.away(now)
	assert(h.state.away_secs == 100 and is_equal_approx(h.state.away_rate, 27.5))
	assert(h.pets.collect() and not h.pets.collect())
	h.restore()
	h.pets.away(now)
	assert(not h.pets.collect() and h.pets.apply([0]) and h.pets.offline_rate() == 25.)
	print("BAO PASS")
	quit()
