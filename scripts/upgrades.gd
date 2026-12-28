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


static func price(id, level, showcase):
	var value = N.new(650 if showcase and id == 0 else R.COST[id]).mul(
		power(N.new(R.RATE[id]), level)
	)
	if value.e < 2:
		return N.new(roundf(value.m * pow(1000, value.e) * 100) / 100)
	return value


static func total(id, level, n, showcase):
	var cost = N.new()
	# Early prices round individually to kopecks, exactly as in the single-purchase shop.
	while n > 0:
		var unit = price(id, level, showcase)
		if unit.e >= 2 and n > 1:
			var series = power(N.new(R.RATE[id]), n).sub(N.new(1)).div(N.new(R.RATE[id] - 1.))
			return cost.add(unit.mul(series))
		cost = cost.add(unit)
		level += 1
		n -= 1
	return cost


static func quote(g, id, mode):
	var start = int(g.state.levels[id])
	var n = mode
	if mode == -1:
		var lo = 0
		var hi = 1
		while total(id, start, hi, g.showcase).cmp(g.money) <= 0:
			lo = hi
			hi *= 2
		while hi - lo > 1:
			var mid = (hi + lo) >> 1
			if total(id, start, mid, g.showcase).cmp(g.money) <= 0:
				lo = mid
			else:
				hi = mid
		n = lo
	var cost = total(id, start, n, g.showcase)
	return {"n": n, "level": start + n, "cost": cost, "ok": n > 0 and cost.cmp(g.money) <= 0}
