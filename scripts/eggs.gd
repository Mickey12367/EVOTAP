extends RefCounted
const C = preload("res://scripts/catalog.gd")
const NAMES = [
	["Обычное", "Plain"],
	["Лесное", "Forest"],
	["Золотое", "Gold"],
	["Кристальное", "Crystal"],
	["Королевское", "Royal"],
	["Императорское", "Imperial"]
]
const COST = [30, 500, 10000, 750000, 150000000, 5000000000]
const STAGE = [1, 4, 6, 8, 11, 13]
const WEIGHTS = [
	[7500, 2000, 450, 50, 0, 0],
	[5000, 3500, 1300, 190, 10, 0],
	[3000, 4000, 2400, 500, 99, 1],
	[1500, 3500, 3500, 1200, 290, 10],
	[500, 2000, 4000, 2700, 750, 50],
	[0, 1000, 3500, 3500, 1800, 200]
]
const TIERS = [0, 1, 2, 3, 4, 5]


static func unlocked(s, k):
	return s.stage >= STAGE[k] and (k != 0 or s.pets.has(0))


static func table(k, luck, ginger):
	var pools = [[], [], [], [], [], []]
	for i in C.NAMES.size():
		if i == C.BAO and k != 5:
			continue
		if i or ginger:
			pools[C.RARITY[i]].append(i)
	var weights = []
	var total = 0
	var bp = clampi(roundi(luck * 100), 0, 10000)
	for r in TIERS:
		var w = WEIGHTS[k][r] * (10000 + (bp if r >= 2 else 0))
		assert(w == 0 or not pools[r].is_empty())
		weights.append(w)
		total += w
	return {"total": total, "weights": weights, "pools": pools}


static func draw(t, rng, forced = -1):
	var roll = rng.randi_range(1, t.total)
	for r in TIERS:
		roll -= t.weights[r]
		if (forced < 0 and roll <= 0) or r == forced:
			var pool = t.pools[r]
			return pool[rng.randi_range(0, pool.size() - 1)]
	return -1
