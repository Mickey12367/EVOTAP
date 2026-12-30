extends RefCounted
const R = preload("res://scripts/rules.gd")
const N = preload("res://scripts/big.gd")
const MODES = [1, 10, 100, -1]


static func power(base, n):
	var result = N.new(1)
	while n > 0:
		if n % 2:
			result = result.mul(base)
		n >>= 1
		base = base.mul(base)
	return result


static func price(id, level):
	var value = N.new(R.COST[id]).mul(power(N.new(R.RATE[id]), level))
	if value.e < 2:
		return N.new(roundf(value.m * pow(1000, value.e) * 100) / 100)
	return value


static func total(id, level, n):
	var cost = N.new()
	# Early prices round individually to kopecks, exactly as in the single-purchase shop.
	while n > 0:
		var unit = price(id, level)
		if unit.e >= 2 and n > 1:
			var series = power(N.new(R.RATE[id]), n).sub(N.new(1)).div(N.new(R.RATE[id] - 1.))
			return cost.add(unit.mul(series))
		cost = cost.add(unit)
		level += 1
		n -= 1
	return cost


const BASE_LIMIT = 14400
const INTERVAL = 100
const BASE = [0, 1, 3, 4]
const EXTRA = {
	"reserve":
	{
		"at": 3,
		"cap": 10,
		"step": .15,
		"cost": 15.,
		"rate": 2.1,
		"icon": 17,
		"title": ["Запас комбо", "Combo reserve"]
	},
	"impact":
	{
		"at": 6,
		"cap": 15,
		"step": .1,
		"cost": 350.,
		"rate": 2.2,
		"icon": 18,
		"title": ["Мощный крит", "Critical power"]
	},
	"jubilee":
	{
		"at": 10,
		"cap": 10,
		"first": 5,
		"step": 1,
		"cost": 5000.,
		"rate": 2.5,
		"icon": 19,
		"title": ["Юбилейный тап", "100th tap"]
	},
	"shift":
	{
		"at": 15,
		"cap": 8,
		"step": 1800,
		"cost": 50000.,
		"rate": 2.6,
		"icon": 20,
		"title": ["Долгая смена", "Long shift"]
	}
}


static func valid(id):
	return id in BASE or (id is String and EXTRA.has(id))


static func extra_cost(g, id, n):
	var config = EXTRA[id]
	var amount = N.new()
	for j in n:
		amount = amount.add(N.new(round(config.cost * pow(config.rate, g.extra(id) + j))))
	return amount.mul(g.discount())


static func quote(g, id, mode):
	if not valid(id) or not mode in MODES:
		return {"ok": false, "n": 0, "level": 0, "cost": N.new()}
	if id is String:
		var lv = g.extra(id)
		var config = EXTRA[id]
		var left = config.cap - lv if g.state.level >= config.at else 0
		var count = mini(mode, left)
		if mode == -1:
			count = 0
			while count < left and extra_cost(g, id, count + 1).cmp(g.money) <= 0:
				count += 1
		var due = extra_cost(g, id, count)
		return {
			"n": count, "level": lv + count, "cost": due, "ok": count > 0 and due.cmp(g.money) <= 0
		}

	var start = int(g.state.levels[id])
	var n = mode
	if mode == -1:
		var lo = 0
		var hi = 1
		while total(id, start, hi).mul(g.discount()).cmp(g.money) <= 0:
			lo = hi
			hi *= 2
		while hi - lo > 1:
			var mid = (hi + lo) >> 1
			if total(id, start, mid).mul(g.discount()).cmp(g.money) <= 0:
				lo = mid
			else:
				hi = mid
		n = lo
	var cost = total(id, start, n).mul(g.discount())
	return {"n": n, "level": start + n, "cost": cost, "ok": n > 0 and cost.cmp(g.money) <= 0}
