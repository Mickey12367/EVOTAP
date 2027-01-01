extends SceneTree
const G = preload("res://scripts/game.gd")
const N = G.N
const M = G.Mine


func _initialize():
	var g = G.new()
	g.PATH = "user://offline51"
	var s = g.state
	s.cycles["0"] = 1
	G.Evo.normalize(s)
	g.rewards.ensure()
	var now = Time.get_unix_time_from_system()
	assert(g.transition(1, now + 300))
	assert(g.money.m == 0. and g.total.m == 0.)
	for j in 9:
		g.hit(1.)
	assert(is_equal_approx(M.scalar(g.money), 18.))
	assert(M.quote(g, 0, -1).amount == 1)
	assert(M.buy(g, 0, 1, 0) and not M.buy(g, 0, 1, 0) and g.money.m == 0.)
	assert(not M.buy(g, 1, 1, 0))
	g.earn(N.new(300000000))
	for i in 6:
		var n = s.mine.tools[i]
		var q = M.quote(g, i, 10)
		var before = M.scalar(g.money)
		assert(q.ok and M.buy(g, i, 10, n))
		assert(absf(before - q.cost - M.scalar(g.money)) < .001 and s.mine.tools[i] == n + 10)
	assert(M.buy(g, 3, -1, 10) and not M.quote(g, 3, -1).amount)
	var cap = g.offline_limit()
	var rate = M.stat(g, 1)
	var ore = M.scalar(g.money)
	var log = s.mine.duplicate(true)
	s.away_until = now
	assert(g.save())
	var base = s.last
	g.mine_away(base - 600.)
	assert(M.scalar(g.money) == ore)
	g.mine_away(base + cap * 3)
	var after = M.scalar(g.money)
	assert(absf(after - ore - rate * cap * .25) < .0001)
	g.mine_away(base + cap * 3)
	assert(M.scalar(g.money) == after and s.mine == log)
	var c = G.new()
	c.PATH = g.PATH
	c.restore()
	assert(is_equal_approx(M.scalar(c.money), after) and c.state.mine.damage == s.mine.damage)
	assert(c.transition(0, base + cap * 3))
	assert(c.transition(1, base + cap * 8))
	assert(absf(M.scalar(c.money) - after - rate * cap * .25) < .0001)
	assert(c.state.mine.breaks == s.mine.breaks and c.state.mine.damage == s.mine.damage)
	print(
		"PASS 6 quotes x10, MAX, stale button, no ore before visit, active and inactive offline cap, rollback, reload, no extra damage"
	)
	quit()
