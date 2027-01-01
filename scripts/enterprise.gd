extends RefCounted
const C = preload("res://scripts/catalog.gd")
const N = preload("res://scripts/big.gd")
const P = preload("res://scripts/progression.gd")
const MAX_LEVEL = 25
const GROWTH = 1.09


static func tier(n):
	return 2 if n >= MAX_LEVEL else 1 if n >= 10 else 0


static func cost(row, n):
	return N.new(roundf(row[4] * pow(GROWTH, n)))


static func income(row, n):
	return N.new(roundf(row[5] * n * [1., 1.4, 2.][tier(n)] * 100.) / 100.)


static func managed(s, row, n):
	var evo = preload("res://scripts/evolution.gd")
	return (
		income(row, n)
		. mul(N.unpack(s.global))
		. mul(N.new(evo.factor(s, "site") * evo.factor(s, "rate")))
		. mul(N.new(preload("res://scripts/city_life.gd").site(s, row, n)))
	)


static func total(s):
	var sum = N.new()
	if s.businesses:
		for row in C.BUSINESS:
			if s.businesses.has(row[0]):
				sum = sum.add(managed(s, row, s.businesses[row[0]]))
	return sum


static func normalize(s):
	var clean = {}
	for row in C.BUSINESS:
		var n = s.businesses.get(row[0]) if s.businesses is Dictionary else null
		if (n is float or n is int) and n >= 1 and n <= MAX_LEVEL and floorf(n) == n:
			clean[row[0]] = int(n)
	s.businesses = clean
	if not clean.has(s.last_site):
		s.last_site = clean.keys().back() if clean else ""


static func xp_to(level, target):
	var xp = 0
	for i in range(level, target):
		xp += P.need(i)
	return xp


static func bonus(row, n):
	var i = C.BUSINESS.find(row)
	if i >= C.BUSINESS.size() - 1 or n not in [10, MAX_LEVEL]:
		return 0
	var gap = xp_to(row[1], C.BUSINESS[i + 1][1])
	return roundi(gap * .7) if n == 10 else gap - roundi(gap * .7)


static func buy(g, id, expected):
	var s = g.state
	if g.read_only or s.businesses.get(id, 0) != expected or expected >= MAX_LEVEL:
		return false
	for row in C.BUSINESS:
		if row[0] != id:
			continue
		var price = cost(row, expected)
		if s.level < row[1] or g.money.cmp(price) < 0:
			return false
		g.rewards.ensure()
		var old = s.duplicate(true)
		var cash = g.money
		g.money = N.new() if cash.cmp(price) == 0 else cash.sub(price)
		if not s.businesses:
			P.event(s, "first_business")
		var before = g.passive()
		s.businesses[id] = expected + 1
		if s.waiting.has(id):
			g.life.refresh(s)
		s.last_site = id
		P.gain(s, bonus(row, expected + 1))
		g.rewards.paid("build", 1)
		if g.Store.save(g):
			var added = g.passive().sub(before)
			g.partial_site = g.partial_site.add(added.mul(N.new(g.fraction)))
			return true
		g.money = cash
		s.clear()
		s.merge(old)
		g.life.refresh(s)
		return false
	return false
