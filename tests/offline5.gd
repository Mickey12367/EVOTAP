extends SceneTree
const G = preload("res://scripts/game.gd")


func _initialize():
	var g = G.new()
	g.PATH = "user://offline5"
	var s = g.state
	s.level = 15
	s.levels[1] = 20
	g.money = G.N.new(1e12)
	g.save()
	var t = s.last
	g.pets.away(t - 10000)
	assert(s.away_secs == 0)
	g.pets.away(t + 15 * 3600)
	assert(s.away_secs == 14400)
	var locked = s.pending_pay.duplicate()
	assert(g.buy("shift", -1))
	assert(s.pending_pay == locked and s.last_limit == 28800 and s.away_secs == 14400)
	g.restore()
	print(locked, " => ", s.pending_pay)
	assert(G.N.unpack(s.pending_pay).cmp(G.N.unpack(locked)) == 0)
	var cash = g.money
	assert(g.pets.collect() and not g.pets.collect())
	assert(g.money.cmp(cash.add(G.N.new(3600))) == 0)
	g.restore()
	assert(not g.pets.collect())
	g.pets.away(s.away_until + 20 * 3600)
	assert(s.away_secs == 28800 and G.N.unpack(s.pending_pay).cmp(G.N.new(7200)) == 0)
	print("4h → 8h, pending kept, clock rollback and repeat collection PASS")
	quit()
