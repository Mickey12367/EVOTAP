extends SceneTree
const G = preload("res://scripts/game.gd")


func _initialize():
	for i in 14:
		var g = G.new()
		g.PATH = "user://old-%d" % i
		g.state.stage = i + 1
		g.state.version = 8
		g.state.taps = 52
		g.state.levels[0] = 23
		g.earn(G.N.new((G.LEGACY_GOALS[i] + G.LEGACY_GOALS[i + 1]) * .5))
		assert(g.gift())
		g.total = G.N.new((G.LEGACY_GOALS[i] + G.LEGACY_GOALS[i + 1]) * .5)
		g.state.history = [[1, true, 2]]
		g.state.book.taken["tap.0"] = [[0, 0], 50, 0, 0]
		g.state.erase("evolution_credit")
		assert(G.Store.save(g))
		for j in 2:
			var h = G.new()
			h.PATH = g.PATH
			h.restore()
			assert(h.state.history.size() == 1 and h.state.book.taken.has("tap.0") and not h.gift())
			assert(
				h.total.cmp(g.total) == 0 and h.money.cmp(g.money) == 0 and h.state.levels[0] == 23
			)
			assert(h.state.stage == i + 1 and is_equal_approx(h.progress(), .5))
			h.save()
	var a = G.new()
	a.earn(G.N.new(G.LEGACY_GOALS[12]))
	a.migrate_bar()
	assert(a.evolve(1, true) and a.state.stage == 13 and not a.eligible())
	print("PASS 14 fractional v8 imports twice, wallet + total + claims + history, pending batch")
	quit()
