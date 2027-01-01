extends SceneTree
const G = preload("res://scripts/game.gd")
const N = G.N


func _initialize():
	for pair in [
		[999.99, "999,99"],
		[1000, "1K"],
		[1000000, "1M"],
		[1000000000, "1B"],
		[1234567890, "1,23B"],
		[999999.999, "1M"]
	]:
		var val = N.new(pair[0])
		assert(val.fmt() == pair[1] + " ₽" and val.fmt(true) == pair[1].replace(",", ".") + " ₽")
	for en in [false, true]:
		var g = G.new(true, true)
		var s = g.state
		s.en = en
		s.level = 100
		s.stage = 2
		s.cycles["0"] = 2
		G.Evo.normalize(s)
		assert(g.benefit(4) == ("×1.8" if en else "×1,8"))
		var base = g.tap()
		g.earn(N.new(600.))
		assert(g.evolve(2) and g.tap().cmp(base.mul(N.new(3. / 1.8))) == 0)
		s.perks.cost = 10
		assert(g.price(0).cmp(N.new(.225)) == 0)
		g.money = N.new(.224999)
		assert(not g.buy(0))
		for id in G.U.BASE:
			for sum in [1000, 1e6, 1e9, 1e15, 1e32]:
				g.money = N.new(sum)
				var q = g.quote(id, -1)
				assert(q.ok and g.buy(id, -1) and not g.buy(id) and g.money.m >= 0)
	print("PASS RU/EN, ratio, discounts, exact MAX, suffixes up to 1e32")
	quit()
