extends SceneTree
const G = preload("res://scripts/game.gd")
const N = G.N
const M = G.Mine


func _initialize():
	var g = G.new()
	g.PATH = "user://mine51"
	var s = g.state
	g.rewards.ensure()
	assert(not g.transition(1) and not s.worlds and not g.transition(2))
	s.stage = 15
	assert(g.rebirth("0:0"))
	s.stage = 9
	s.levels[1] = 10
	s.pets = [0, 3]
	s.pinned = [0]
	s.active = [0]
	s.level = 50
	s.businesses = {"coffee": 7}
	s.directors = {"coffee": 1}
	s.fest = 1
	g.money = N.new(231)
	g.total = N.new(491)
	g.pets.refresh()
	g.life.refresh(s)
	var rate = g.passive()
	g.tick(.31)
	var carry = M.scalar(g.live_passive()) * .31
	var t = Time.get_unix_time_from_system()
	g.PATH = "user://missing-dir/mine"
	assert(not g.transition(1) and not s.world and not s.worlds)
	g.PATH = "user://mine51"
	assert(g.transition(1, t))
	assert(s.stage == 1 and not g.money.m and s.fest == -1 and g.tap().m == 2 and not g.gift())
	for j in 11:
		g.hit(1.)
	assert(not s.mine.breaks)
	var gain = g.hit(1.)
	assert(s.mine.breaks == 1 and M.scalar(gain) > 8)
	for j in 988:
		g.hit(1.)
	assert(s.mine.hits == 1000 and not s.taps and not g.rebirth("1:0"))
	assert(M.buy(g, 1, 1, 0))
	s.mine.damage = 11.
	var count = s.mine.breaks
	g.save()
	var copy = G.new()
	copy.PATH = g.PATH
	copy.restore()
	assert(copy.state.world == 1 and copy.state.mine.damage == 11.)
	copy.hit(1.)
	copy.save()
	var b = G.new()
	b.PATH = g.PATH
	b.restore()
	assert(b.state.mine.breaks == count + 1)
	var ore = b.money
	var drill = b.passive()
	assert(b.transition(0, t + 100))
	assert(
		(
			b.state.stage == 9
			and b.state.directors.coffee == 1
			and b.state.businesses.coffee == 7
			and b.state.pinned == [0]
			and b.state.active == [0]
		)
	)
	print("city ", b.money.pack(), " rate ", rate.pack())
	assert(absf(M.scalar(b.money) - 231. - carry - 25 * M.scalar(rate)) < .001)
	assert(b.transition(1, t + 300))
	assert(absf(M.scalar(b.money) - M.scalar(ore) - 50 * M.scalar(drill)) < .01)
	for i in 50:
		assert(b.transition(0, t + 300) and b.transition(1, t + 300))
	assert(b.state.mine.breaks == count + 1 and not b.state.fest >= 0)
	assert(M.damage(b, 12000000) == 1000000)
	for n in range(1, 15):
		b.earn(N.new(M.GOALS[n - 1]).sub(b.total))
		assert(M.advance(b, n))
	assert(not b.rebirth("1:0"))
	b.earn(N.new(M.GOALS[14]))
	var city = b.Store.pack(b.state.worlds["0"])
	assert(
		(
			b.rebirth("1:0")
			and not b.rebirth("1:0")
			and b.state.global[0] == 3.5
			and b.state.energy == 11
		)
	)
	assert(city == b.Store.pack(b.state.worlds["0"]) and not b.money.m)
	assert(b.transition(0))
	var mine = b.Store.pack(b.state.worlds["1"])
	b.state.stage = 15
	assert(b.rebirth("0:1") and mine == b.Store.pack(b.state.worlds["1"]))
	print(
		"PASS 100 switches, 1000 hits, last hit reload, inactive income, failed save, 14 deposits, two-way reset"
	)
	quit()
