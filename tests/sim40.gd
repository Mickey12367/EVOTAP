extends SceneTree
const G = preload("res://scripts/game.gd")
var B
var gates = []


func _initialize():
	if "rc8" in OS.get_cmdline_user_args():
		gates = [5, 10, 15, 20, 30, 40, 50, 65, 80, 100]
	else:
		B = load("res://scripts/enterprise.gd")
		for row in B.C.BUSINESS:
			gates.append(row[1])
	for mode in 3:
		for strategy in (
			["none", "priority", "balanced", "no_xp"]
			if "rc8" not in OS.get_cmdline_user_args()
			else ["none"]
		):
			for k in [12, 74, 111]:
				run(mode, strategy, k)
	quit()


func run(mode, strategy, k):
	seed(k)
	var g = G.new(true, true)
	var s = g.state
	g.pets.rng.seed = k
	var time = 0
	var share = G.N.new()
	var result = {
		"mode": mode, "strategy": strategy, "seed": k, "gates": {}, "bought": {}, "stages": [0]
	}
	var period = [28800, 43200, 86400][mode]
	while time < 220 * 86400:
		var age = time % period
		if age >= [900, 600, 900][mode]:
			var credit = g.offline_limit() * g.pets.offline_rate() * .01
			g.earn(g.passive().mul(G.N.new(credit)))
			if B:
				share = share.add(B.total(s).mul(G.N.new(credit)))
			time += period - age
			g.streak = 0
		var hz = 1 if time < 400 else [4, 2, 0][mode]
		if time < 400 and time % 30 == 0:
			g.streak = 0
		for i in hz * 10:
			g.hit()
		g.tick(1. if hz else 10.)
		if hz:
			g.earn(g.passive().mul(G.N.new(9)))
		time += 10
		if B:
			share = share.add(B.total(s).mul(G.N.new(10)))
		g.claim()
		if not s.pets and g.adopt():
			result.cat = time
		if s.pets and not s.opened and g.pets.hatch(0, 1, s.revision):
			result.egg = time
			s.receipt.clear()
		if strategy != "none":
			for row in B.C.BUSINESS:
				var id = row[0]
				if s.level < row[1]:
					continue
				var n = s.businesses.get(id, 0)
				if (
					n == 25
					or (
						g.money.cmp(
							B.cost(row, n).mul(
								G.N.new(1 if strategy == "priority" or n == 0 else 2)
							)
						)
						< 0
					)
				):
					continue
				var xp = s.xp
				var level = s.level
				if B.buy(g, id, n):
					if not n:
						result.bought[id] = time
					if strategy == "no_xp" and n:
						s.xp = xp
						s.level = level
					break
		for i in [0, 1, 4, 3]:
			if i == 3 and s.levels[3] >= 78:
				continue
			if g.money.cmp(g.price(i)) >= 0 and g.buy(i):
				if not result.has("upgrade"):
					result.upgrade = time
		if (
			s.opened
			and time % 60 == 0
			and g.pets.quote(0, 1).cost.mul(G.N.new(10)).cmp(g.money) < 0
		):
			g.pets.level_up(0, 1)
		while g.eligible():
			g.evolve(s.stage)
			result.stages.append(time)
		for gate in gates:
			if s.level >= gate and not result.gates.has(str(gate)):
				result.gates[str(gate)] = time
		if g.final_stage() and not result.has("final_share"):
			result.final_share = share.div(g.total).pack()
		if g.final_stage() and (strategy in ["none", "no_xp"] or s.businesses.has("corporation")):
			break
	result.level = s.level
	result.share = share.div(g.total).pack()
	result.owned = s.businesses
	print(JSON.stringify(result))
