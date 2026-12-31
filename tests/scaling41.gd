extends SceneTree
const G = preload("res://scripts/game.gd")


func _initialize():
	var g = G.new(true, true)
	var q = g.rewards
	q.clock = 1900022400
	g.earn(G.N.new(1e8))
	g.state.stage = 9
	q.ensure()
	assert(g.daily_reward().cmp(G.N.new(100000)) == 0)
	assert(g.spend(G.N.new(99999999)))
	q.clock += 86400
	q.ensure()
	assert(g.daily_reward().cmp(G.N.new(100000)) == 0)
	for t in q.b.daily:
		assert(G.N.unpack(t.cash).cmp(G.N.new(25000)) == 0)
	for t in q.b.weekly:
		assert(G.N.unpack(t.cash).cmp(G.N.new(100000)) == 0)
	print(
		"100M total / 1 ruble left: daily ",
		g.daily_reward().detailed(),
		", task ",
		G.N.unpack(q.b.daily[0].cash).detailed()
	)
	g.state.levels[0] = 2000
	assert(g.daily_reward().cmp(g.tap().mul(G.N.new(25))) == 0)
	g.state.levels[1] = 1000
	for i in range(1, 16):
		g.state.stage = i
		var old = g.passive().mul(G.N.new(60))
		assert(g.daily_reward().cmp(old) >= 0 or g.daily_reward().detailed() == old.detailed())
	g.state.pets = [19]
	assert(g.equip(19))
	print("Bandit: ", g.daily_reward().detailed())
	assert(g.daily_reward().cmp(g.passive().mul(G.N.new(60))) > 0)
	print("PASS gift floor, spending, tap, all stages, daily pet")
	quit()
