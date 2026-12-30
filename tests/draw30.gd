extends SceneTree
const E = preload("res://scripts/eggs.gd")


func _initialize():
	var rng = RandomNumberGenerator.new()
	rng.seed = 30107
	var seen = {}
	for k in 6:
		var t = E.table(k, 0, true)
		var high = E.table(k, 1000, false)
		assert(t.total == 100000000 and not high.pools[0].has(0))
		var bins = [0, 0, 0, 0, 0, 0]
		for i in 1000000:
			var id = E.draw(t, rng)
			seen[id] = true
			bins[E.C.RARITY[id]] += 1
		print(k + 1, " | ", bins)
		for j in 6:
			var p = E.WEIGHTS[k][j] * .0001
			assert(abs(bins[j] - p * 1e6) <= 5 * sqrt(1e6 * p * (1 - p)))
			if p == 0:
				assert(high.weights[j] == 0)
	assert(seen.size() == E.C.NAMES.size())
	print("DRAW PASS")
	quit()
