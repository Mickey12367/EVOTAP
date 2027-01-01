extends RefCounted
const N = preload("res://scripts/big.gd")
const ORES = [
	["Камень", "Stone"],
	["Уголь", "Coal"],
	["Олово", "Tin"],
	["Медь", "Copper"],
	["Железо", "Iron"],
	["Алюминий", "Aluminium"],
	["Никель", "Nickel"],
	["Цинк", "Zinc"],
	["Серебро", "Silver"],
	["Золото", "Gold"],
	["Титан", "Titanium"],
	["Платина", "Platinum"],
	["Вольфрам", "Tungsten"],
	["Иридий", "Iridium"],
	["Осмий", "Osmium"]
]
# Cumulative kilograms at the end of each deposit.
const GOALS = [
	650.,
	7000.,
	44000.,
	180000.,
	550000.,
	1400000.,
	3200000.,
	6800000.,
	13500000.,
	26000000.,
	49000000.,
	90000000.,
	160000000.,
	280000000.,
	480000000.
]
# RU, EN, initial price, growth, max
const TOOLS = [
	["Кирка", "Pickaxe", 18., 1.21, 100],
	["Бур", "Drill", 70., 1.205, 100],
	["Клин", "Wedge", 170., 1.32, 50],
	["Точность", "Precision", 380., 1.38, 35],
	["Боёк", "Striker", 650., 1.31, 50],
	["Сепаратор", "Separator", 290., 1.31, 55]
]


static func fresh():
	return {
		"tools": [0, 0, 0, 0, 0, 0],
		"damage": 0.,
		"breaks": 0,
		"hits": 0,
		"time": 0.,
		"dusk": 0,
		"finished": false
	}


static func mass(kg, en):
	var unit = 0
	while kg >= 999.995 and unit < 6:
		kg /= 1000.
		unit += 1
	var suffix = (
		[" kg", " t", "K t", "M t", "B t", "T t", "Qa t"]
		if en
		else [" кг", " т", "K т", "M т", "B т", "T т", "Qa т"]
	)[unit]
	return (
		("<0.01" if en else "<0,01") + suffix
		if kg > 0 and kg < .005
		else N.decimal(kg, 2, en) + suffix
	)


static func scalar(b):
	return b.m * pow(1000, b.e)


static func stat(g, i, n = -1):
	var s = g.state
	if n < 0:
		n = s.mine.tools[i]
	var unit = scalar(N.unpack(s.global)) * pow(1.48, s.stage - 1)
	match i:
		0:
			return unit * (1. + .13 * n) * g.Evo.factor(s, "tap")
		1:
			return unit * .48 * n * g.Evo.factor(s, "rate")
		2:
			return 1. + .08 * n
		3:
			return .008 * n + .01 * g.Evo.value(s, "crit")
		4:
			return 2. + .08 * n
		_:
			return stat(g, 0) * (4. + .32 * n)


static func cap(stage):
	return 12. + (stage - 1) * 2.


static func combo(g):
	return 1. + minf(.75, floorf(g.streak / 10.) * .15) * g.Evo.factor(g.state, "chain")


static func damage(g, amount):
	var s = g.state
	var rock = s.mine
	var full = cap(s.stage)
	var raw = rock.damage + amount
	var count = floori(raw / full)
	rock.damage = fmod(raw, full)
	rock.breaks += count
	return count


static func hit(g, r):
	var s = g.state
	g.idle = 0.
	g.streak += 1
	s.mine.hits += 1
	g.crit = r < stat(g, 3)
	var scale = combo(g) * (stat(g, 4) if g.crit else 1.)
	var base = stat(g, 0) * scale
	var breaks = damage(g, stat(g, 2) * scale)
	var bonus = breaks * stat(g, 5)
	g.earn(N.new(base + bonus))
	g.P.event(s, "crit" if g.crit else "tap")
	return [base, bonus, breaks]


static func tick(g, dt):
	g.idle += dt
	if g.idle > 2.:
		g.streak = 0
	g.state.mine.time += dt
	var drill = stat(g, 1)
	if drill > 0:
		g.earn(N.new(dt * drill))


static func quote(g, i, mode):
	var row = TOOLS[i]
	var n = g.state.mine.tools[i]
	var qty = 0
	var sum = 0.
	var max_buy = mini(row[4] - n, mode if mode > 0 else row[4])
	for j in max_buy:
		var next = sum + ceilf(row[2] * pow(row[3], n + j))
		if mode == -1 and g.money.cmp(N.new(next)) < 0 and j > 0:
			break
		sum = next
		qty += 1
	return {"amount": qty, "cost": sum, "ok": qty > 0 and g.money.cmp(N.new(sum)) >= 0}


static func buy(g, i, mode, expected):
	if g.read_only or g.state.world != 1 or g.state.mine.tools[i] != expected:
		return false
	var q = quote(g, i, mode)
	if not q.ok:
		return false
	var s = g.state.duplicate(true)
	s.mine.tools[i] += q.amount
	return g.Evo.publish(g, s, g.money.sub(N.new(q.cost)), g.total, false)


static func ready(g):
	return g.total.cmp(N.new(GOALS[g.state.stage - 1])) >= 0


static func progress(g):
	var n = g.state.stage
	var prev = 0. if n == 1 else GOALS[n - 2]
	return clampf((scalar(g.total) - prev) / (GOALS[n - 1] - prev), 0., 1.)


static func advance(g, expected):
	if (
		g.state.world != 1
		or g.read_only
		or expected != g.state.stage
		or expected >= 15
		or not ready(g)
	):
		return false
	var s = g.state.duplicate(true)
	s.stage += 1
	s.mine.damage = 0.
	s.mine.erase("origin")
	s.mine.erase("dent")
	return g.Evo.publish(g, s, g.money, g.total, true)
