extends SceneTree
const G = preload("res://scripts/game.gd")


func _initialize():
	var g = G.new(true, true)
	var q = g.rewards
	var s = g.state
	q.rng.seed = 1234
	q.clock = Time.get_unix_time_from_datetime_string("2023-12-31T23:59:59")
	s.book = {}
	q.ensure()
	for j in 1000:
		if j % 3 == 0:
			s.level = 100
			s.stage = 15
			s.pets = range(31)
			s.pet_levels.fill(50)
			for r in G.C.BUSINESS:
				s.businesses[r[0]] = 25
		elif j % 3 == 1:
			s.level = 1
			s.stage = 1
			s.pets = []
			s.businesses = {}
			s.pet_levels.fill(1)
		else:
			s.level = 10
			s.stage = 4
			s.pets = [0]
			s.businesses = {"coffee": 24}
		s.book = {}
		q.ensure()
		for group in [s.book.daily, s.book.weekly]:
			var keys = []
			assert(group.size() == (3 if group == s.book.daily else 5))
			for t in group:
				assert(t.goal > 0 and t.goal <= q.capacity(t.key) and not t.key in keys)
				keys.append(t.key)
	g = G.new(true, true)
	q = g.rewards
	s = g.state
	q.clock = Time.get_unix_time_from_datetime_string("2023-12-31T23:59:59")
	s.book = {}
	q.ensure()
	var initial = s.book.daily.duplicate(true)
	s.en = true
	assert(not q.ensure() and s.book.daily == initial)
	assert(not g.buy(0))
	for j in 1000:
		g.hit(.9)
	assert(s.taps == 1000 and s.book.daily[0].value == 50 and s.book.daily[2].value == 10)
	s.book.active = 900
	var missed = q.ready().filter(func(t): return t.key != "gift")
	var oldweek = s.book.week
	q.clock += 1
	assert(q.ensure() and s.book.week != oldweek and s.book.active == 0 and s.book.past.size() >= 6)
	var taken = q.take(missed)
	assert(taken.n == missed.size() and q.take(missed).is_empty())
	q.clock -= 10
	assert(not q.ensure() and s.book.week != oldweek)
	q.clock += 100
	for j in 61:
		var tokens = s.tokens
		assert(g.gift() and not g.gift())
		if j == 29:
			assert(44 in s.book.frames and s.tokens == tokens)
		if j == 59:
			assert(s.tokens == tokens + 10)
		q.clock += 86400 * (4 if j == 9 else 1)
	assert(s.book.visits == 61)
	s.level = 100
	s.stage = 15
	s.pets = range(31)
	s.opened = 300
	s.pet_levels.fill(50)
	s.taps = 50000
	s.crits = 5000
	for row in G.C.BUSINESS:
		s.businesses[row[0]] = 25
	assert(q.count() == 60)
	var all = q.ready()
	assert(q.take(all + all).n == all.size())
	assert(s.book.taken.size() == 60 and s.book.frames.size() == 4 and q.take(all).is_empty())
	g = G.new(true, true)
	q = g.rewards
	s = g.state
	g.money = G.N.new(1e8)
	g.adopt()
	s.book.daily = [
		q.entry("d0", "egg", 50, 0), q.entry("d1", "shop", 500, 0), q.entry("d2", "earn", 100, 0)
	]
	assert(g.pets.hatch(0, 10, 0) and not g.pets.hatch(0, 10, 0))
	assert(s.book.daily[0].value == 10 and g.buy(0, -1) and s.book.daily[1].value == s.levels[0])
	g.gift()
	assert(s.book.daily[2].value == 0)
	s.book.weekly = [q.entry("w0", "build", 4, 2)]
	q.repair()
	assert(
		(
			s.book.weekly[0].key != "build"
			and s.book.weekly[0].value == floori(s.book.weekly[0].goal * .5)
		)
	)
	g = G.new()
	g.PATH = "user://missing-dir/broken"
	assert(not g.gift() and g.money.m == 0 and g.state.gift < 0)
	g.PATH = "user://migration41"
	g.state.version = 7
	g.state.taps = 100
	g.state.level = 5
	g.state.gift = g.rewards.b.day
	g.state.pets = [0, 1]
	g.state.frame = 25
	g.state.badges = [25]
	g.state.businesses = {"coffee": 9}
	g.money = G.N.new(812)
	g.save()
	var h = G.new()
	h.PATH = g.PATH
	h.restore()
	assert(FileAccess.file_exists(h.PATH + ".pre-v10") and h.state.book.visits == 1 and not h.gift())
	assert(
		(
			h.state.frame == 25
			and h.state.pets == [0, 1]
			and h.money.cmp(g.money) == 0
			and h.state.businesses.coffee == 9
		)
	)
	h.rewards.inactive = 0
	for j in 180:
		h.rewards.activity(1)
	assert(h.state.book.active == 90)
	var ready = h.rewards.ready()
	assert(h.rewards.take(ready).n > 0)
	h.save()
	var k = G.new()
	k.PATH = h.PATH
	k.restore()
	assert(k.rewards.take(ready).is_empty() and k.state.book.active == 90)
	print(
		"PASS 1000 sets, 60 badges, 61 visits, 4 timers, UTC Monday and year, rollback, migration, idle, 1000 taps, MAX, x10"
	)
	quit()
