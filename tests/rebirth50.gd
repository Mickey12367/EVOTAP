extends SceneTree
const G = preload("res://scripts/game.gd")
const N = G.N
const E = G.Evo
const Ledger = preload("res://scripts/world_ledger.gd")


func _initialize():
	for pair in [
		[0, 1],
		[1, 2],
		[2, 3.5],
		[3, 5],
		[4, 7.5],
		[5, 10],
		[6, 12],
		[10, 20],
		[25, 50],
		[50, 100],
		[100, 200],
		[101, 202]
	]:
		assert(E.multiplier(pair[0]) == pair[1])
	var g = G.new()
	var path = "user://legacy50"
	var old = FileAccess.get_file_as_string("res://tests/legacy50.save")
	assert(g.Store.write(path, old.strip_edges()))
	g.PATH = path
	g.restore()
	var s = g.state
	assert(FileAccess.get_file_as_string(path + ".pre-v11") == old)
	assert(
		(
			s.stage == 15
			and s.version == 11
			and N.unpack(s.evolution_credit).cmp(N.new(12)) == 0
			and s.level == 91
		)
	)
	assert(
		s.pets.size() == 31 and s.directors.coffee == 2 and s.stars[2] == 4 and s.book.visits == 12
	)
	# The archived UTC day may be in the past. Exercise repeat protection today.
	s.gift = s.book.day
	var total = g.total.pack()
	var snap = g.Store.pack(s)
	g.PATH = "user://missing-dir/blocked"
	assert(not g.rebirth("0:0") and g.Store.pack(s) == snap)
	g.PATH = path
	s.away_secs = 45
	assert(not g.rebirth("0:0"))
	s.away_secs = 0
	assert(not g.rebirth("1:0") and g.rebirth("0:0") and not g.rebirth("0:0"))
	assert(
		(
			s.energy == 5
			and s.rebirths == 1
			and s.stage == 1
			and g.lifetime().pack() == total
			and not g.total.m
			and not g.money.m
		)
	)
	assert(
		(
			N.unpack(s.global).m == 2
			and s.legacy_bank == 0
			and s.levels == [0, 0, 0, 0, 0]
			and s.last_site == ""
			and s.fest == -1
		)
	)
	assert(
		(
			s.peak == 0
			and s.level == 91
			and s.xp == 442
			and s.tokens == 42
			and s.pets.size() == 31
			and s.active == [0, 1, 2, 3, 4]
		)
	)
	assert(
		(
			s.pinned == [1, 3]
			and s.avatar == 3
			and s.pet_levels[2] == 38
			and s.stars[2] == 4
			and s.frame == 25
		)
	)
	assert(
		(
			s.book.visits == 12
			and not g.gift()
			and not g.claim(2)
			and s.waiting.coffee == 2
			and not s.directors
		)
	)
	assert(g.daily_reward().cmp(N.new(100)) < 0)
	assert(E.unlocked(s, 1) and E.can_visit(s, 1))
	assert(E.can_visit(s, 1, {"1": "res://Main.tscn"}))
	var h = G.new()
	h.PATH = path
	h.restore()
	assert(
		(
			h.state.energy == 5
			and h.state.rebirths == 1
			and h.state.waiting.coffee == 2
			and not h.rebirth("0:0")
		)
	)
	h.money = N.new(1e8)
	for i in 10:
		assert(h.B.buy(h, "coffee", i))
	assert(h.state.directors.coffee == 2 and not h.state.waiting)
	assert(E.buy(h, "start", 0, "0:1") and h.money.m > 0)
	assert(not E.buy(h, "start", 0, "0:1") and not E.buy(h, "chain", 0, "0:1"))
	h.state.stage = 15
	assert(
		(
			h.rebirth("0:1")
			and h.money.cmp(N.new(.5)) == 0
			and N.unpack(h.state.global).m == 3.5
			and h.state.energy == 9
		)
	)
	var t = G.new()
	t.PATH = path
	t.restore()
	assert(t.state.perks.start == 1 and t.state.rebirths == 2 and t.money.cmp(N.new(.5)) == 0)
	t.state.stage = 14
	t.total = N.new(G.C.DENOMINATIONS[14][4] - 100)
	assert(not t.rebirth("0:2"))
	t.earn(N.new(100))
	assert(t.eligible() and not t.rebirth("0:2") and t.evolve(14))
	assert(t.spend(t.money) and t.rebirth("0:2"))
	print(
		"PASS v10 migration and backup, write failure, receipts, pending offline, archives, manager, milestones and restart"
	)
	effects()
	worlds()
	quit()


func effects():
	var g = G.new()
	g.PATH = "user://perks"
	var s = g.state
	s.energy = 10000
	s.businesses = {"coffee": 1}
	s.pets = [0]
	s.active = [0]
	g.pets.refresh()
	var base = g.tap()
	var passive = g.passive()
	var team = g.team_bonus()
	var rate = g.B.total(s)
	var chance = g.crit_chance(s.levels)
	var cost = g.price(0)
	var table = g.pets.table(0)
	for id in E.ITEMS:
		assert(E.buy(g, id, 0, "0:0"))
		assert(not E.buy(g, id, 0, "0:0"))
	assert(g.tap().cmp(base.mul(N.new(1.05))) == 0)
	assert(g.team_bonus().cmp(team.mul(N.new(1.05))) == 0)
	assert(g.B.total(s).cmp(rate.mul(N.new(1.05 * 1.05))) == 0)
	assert(g.passive().cmp(g.team_bonus().add(g.B.total(s))) == 0)
	assert(g.offline_limit() == 16200 and g.price(0).cmp(cost.mul(N.new(.99))) == 0)
	assert(is_equal_approx(g.crit_chance(s.levels), chance + .005))
	var new = g.pets.table(0)
	assert(new.total > table.total and new.weights[4] == 0 and new.weights[5] == 0)
	assert(g.combo(1) == 1 and is_equal_approx(g.combo(200), 10.3))
	for i in 20:
		g.hit(1.)
	assert(s.xp == 21)
	for id in E.ITEMS:
		for i in range(1, E.ITEMS[id][2]):
			assert(E.buy(g, id, i, "0:0"))
		assert(not E.buy(g, id, E.ITEMS[id][2], "0:0"))
	s.extras.shift = 8
	assert(g.offline_limit() == 43200 and g.price(0).cmp(N.new(.01)) >= 0)
	var h = G.new()
	h.PATH = g.PATH
	h.restore()
	assert(h.state.perks == s.perks and h.state.energy == s.energy)
	var g2 = G.new(true, true)
	var v = g2.state
	v.businesses = {"coffee": 1}
	v.pets = [0]
	v.active = [0]
	g2.pets.refresh()
	assert(g2.passive().cmp(passive) == 0)
	v.levels[1] = 1
	var before = g2.passive()
	v.cycles = {"0": 1, "1": 1}
	E.normalize(v)
	assert(
		g2.passive().cmp(before.mul(N.new(3.5))) == 0 and g2.tap().cmp(base.mul(N.new(3.5))) == 0
	)
	v.fest = 1
	assert(g2.live_passive().cmp(before.mul(N.new(3.5 * 1.35))) == 0)
	g2.streak = 199
	v.taps = 5
	assert(g2.hit(0).cmp(base.mul(N.new(3.5 * 10 * 5))) == 0)
	print(
		"PASS 10 paths to max, storage, XP fractions, caps, cash, combo, crit, event and global sum"
	)


func worlds():
	var g = G.new(true, true)
	var s = g.state
	g.money = N.new(10)
	s.levels[1] = 1
	Ledger.pause_world(g, 100, "money")
	s.world = 1
	g.money = N.new(7)
	s.levels[1] = 0
	Ledger.pause_world(g, 110, "metal")
	assert(not Ledger.resume_world(g, 0, 99999, "metal"))
	assert(Ledger.resume_world(g, 0, 99999, "money"))
	assert(
		(
			g.money.cmp(N.new(10 + .05 * 14400 * .25)) == 0
			and s.levels[1] == 1
			and not Ledger.resume_world(g, 0, 99999, "money")
		)
	)
	Ledger.pause_world(g, 99999, "money")
	assert(Ledger.resume_world(g, 1, 80, "metal") and g.money.cmp(N.new(7)) == 0)
	assert(N.unpack(s.global).m == 1 and not s.rebirths)
	print("PASS independent balances, clock rollback, elapsed cap and single credit")
