extends "res://tests/pace421.gd"

const SLOT = "user://two-runs"
const E = G.Evo
const N = G.N


func checkpoint(g, kind, elapsed):
	var s = g.state
	var data = {
		"at": kind,
		"seconds": elapsed,
		"stage": s.stage,
		"level": s.level,
		"xp": s.xp,
		"taps": s.taps,
		"money": g.money.pack(),
		"total": g.total.pack(),
		"lifetime": g.lifetime().pack(),
		"factor": s.global,
		"energy": s.energy,
		"perks": s.perks,
		"pets": s.pets,
		"active": s.active,
		"pinned": s.pinned,
		"petLevels": s.pets.map(func(i): return s.pet_levels[i]),
		"stars": s.stars,
		"sites": s.businesses,
		"directors": s.directors,
		"waiting": s.waiting,
		"bizRate": B.total(s).pack(),
		"passive": g.passive().pack(),
		"levelRewards": s.claimed.size(),
		"visits": s.book.visits,
		"badges": s.book.taken.size(),
		"unlocked": E.unlocked(s, 1)
	}
	print(JSON.stringify(data))


func restart(g):
	var copy = G.new()
	copy.PATH = SLOT
	copy.rewards = Clock.new(copy)
	copy.rewards.clock = g.rewards.clock
	copy.restore()
	assert(copy.state.stage == g.state.stage and copy.money.cmp(g.money) == 0)
	assert(copy.state.perks == g.state.perks and copy.state.energy == g.state.energy)
	assert(copy.state.global == g.state.global and copy.state.cycles == g.state.cycles)
	assert(
		(
			copy.state.pets == g.state.pets
			and copy.state.active == g.state.active
			and copy.state.pinned == g.state.pinned
		)
	)
	assert(copy.state.waiting == g.state.waiting and copy.state.directors == g.state.directors)
	assert(
		(
			copy.state.book.taken
			== JSON.parse_string(JSON.stringify(g.state.book.taken, "", true, true))
		)
	)
	return copy


func _initialize():
	B = G.B
	for row in B.C.BUSINESS:
		gates.append(row[1])
	var k = 12
	seed(k)
	var g = G.new()
	g.PATH = SLOT
	g.rewards = Clock.new(g)
	g.rewards.clock = 1900022400
	g.rewards.rng.seed = k
	g.state.book = {}
	g.rewards.ensure()
	g.pets.rng.seed = k
	g.life.rng.seed = k + 1000
	g.save()
	var time = 0
	for i in 2:
		var result = run(3, "all" if not i else "repeat", k, g, time)
		time += result.elapsed
		assert(g.final_stage() and result.stages.size() == 15)
		var s = g.state
		assert(s.active.has(0) and s.pets.size() >= 2 and s.directors.size() == 10)
		if i == 0:
			assert(result.elapsed >= 4500 and result.elapsed <= 6000)
			s.pinned.append(0)
			g.save()
		checkpoint(g, "finish%d" % (i + 1), result.elapsed)
		var previous = s.duplicate(true)
		var old = g.lifetime()
		var token = E.run_id(s)
		assert(E.unlocked(s, 1) == bool(i))
		assert(g.rebirth(token) and not g.rebirth(token))
		assert(g.lifetime().cmp(old) == 0 and not g.total.m and not B.total(s).m)
		assert(s.waiting == previous.directors and not s.directors and not s.businesses)
		assert(g.passive().cmp(g.team_bonus()) == 0)
		for key in [
			"level",
			"xp",
			"pets",
			"pet_levels",
			"pinned",
			"active",
			"claimed",
			"stars",
			"slots",
			"tokens",
			"gift",
			"history",
			"taps",
			"copies"
		]:
			assert(s[key] == previous[key], key)
		assert(s.book.taken == previous.book.taken and s.book.visits == previous.book.visits)
		assert(E.unlocked(s, 1) and s.energy == previous.energy + E.grant(i + 1))
		assert(N.unpack(s.global).cmp(N.new([2., 3.5][i])) == 0)
		assert(g.money.cmp(N.new([0., .5][i])) == 0)
		g = restart(g)
		assert(not g.rebirth(token) and not g.gift() and not g.claim(2))
		checkpoint(g, "restart%d" % (i + 1), 0)
		if i == 0:
			assert(E.buy(g, "start", 0, "0:1"))
			assert(not g.money.m and g.state.energy == 3 and not E.buy(g, "crit", 0, "0:1"))
			g = restart(g)
			checkpoint(g, "quick-start", 0)
			g.rewards.rng.seed = k + 1
			g.pets.rng.seed = k + 1
			g.life.rng.seed = k + 1001
	print("PASS two real runs and three reloads")
	quit()
