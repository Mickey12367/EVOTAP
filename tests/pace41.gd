extends SceneTree
const G = preload("res://scripts/game.gd")
var B
var gates = []

var variant


func _initialize():
	variant = OS.get_cmdline_user_args()[0]
	B = load("res://scripts/enterprise.gd")
	for row in B.C.BUSINESS:
		gates.append(row[1])
	for mode in 5:
		var options = ["balanced", "priority", "none", "no_xp"]
		if variant != "base":
			options.append_array(["quests", "calendar", "all", "no_offline", "rotate"])
			if variant == "seeded":
				options = ["quests", "calendar", "all", "rotate"]
		if mode >= 3:
			options = ["balanced"] if variant == "base" else ["balanced", "all"]
		if variant == "seeded" and mode >= 3:
			options = ["all"]
		if variant == "hour":
			if mode != 4:
				continue
			options = ["balanced"]
		if variant == "control":
			options = ["quests", "calendar", "all", "rotate"] if mode < 3 else ["all", "balanced"]
		if variant == "trial":
			options = ["all", "balanced", "none"]
		for strategy in options:
			for k in [12, 74, 111, 8, 157, 24, 325, 9, 47, 83].slice(
				0, 1 if variant == "trial" else 10
			):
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
	var period = [28800, 43200, 86400, 99999999, 3600][mode]
	var active = 0
	var tasks = variant != "base" and strategy in ["all", "quests", "no_offline", "rotate"]
	var calendar = variant != "base" and strategy in ["all", "calendar", "no_offline", "rotate"]
	var day = -1
	var q = g.get("rewards")
	if q:
		q.clock = 1900022400
		q.rng.seed = k
		s.book = {}
		q.ensure()
	var off = G.N.new()
	var gifts = G.N.new()
	var extra = G.N.new()
	var duration = [900, 600, 900, 99999999, 300][mode]
	while time < 220 * 86400:
		var age = time % period
		if age >= duration:
			var credit = mini(period - age, g.offline_limit()) * g.pets.offline_rate() * .01
			if strategy == "no_offline":
				credit = 0
			off = off.add(g.passive().mul(G.N.new(credit)))
			g.earn(g.passive().mul(G.N.new(credit)))
			if B:
				share = share.add(B.total(s).mul(G.N.new(credit)))
			time += period - age
			g.streak = 0
		if q:
			q.clock = 1900022400 + time
			q.ensure()
			if calendar and floori(q.clock / 86400.) != day:
				day = floori(q.clock / 86400.)
				var old = g.total
				g.gift()
				gifts = gifts.add(g.total.sub(old))
		active += 10
		var hz = 1 if time < 400 else [4, 2, 0, 4, 4][mode]
		if time < 400 and time % 30 == 0:
			g.streak = 0
		for i in hz * 10:
			g.hit()
		g.tick(1. if hz else 10.)
		if hz:
			var rest = g.passive().mul(G.N.new(9))
			g.earn(rest)
			if q:
				q.event("earn", rest)
		time += 10
		if B:
			share = share.add(B.total(s).mul(G.N.new(10)))
		if tasks:
			s.book.active += 10
			if active % 30 == 0:
				var prior = g.total
				q.take(q.ready().filter(func(t): return t.key != "gift"))
				extra = extra.add(g.total.sub(prior))
		g.claim()
		if not s.pets and g.adopt():
			result.cat = time
		if s.pets and not s.opened and g.pets.hatch(0, 1, s.revision):
			result.egg = time
			s.receipt.clear()
			if strategy == "rotate":
				g.pets.apply([s.pets.back()])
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
				if i == 1 and not result.has("auto"):
					result.auto = time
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
		if active == 1800:
			result.half = [time, s.stage, s.level, g.total.pack()]
		for gate in gates:
			if s.level >= gate and not result.gates.has(str(gate)):
				result.gates[str(gate)] = time
		if g.final_stage() and not result.has("final_share"):
			result.finish = [time, active, s.level]
			result.final_share = share.div(g.total).pack()
		if g.final_stage() and (mode != 3 or active >= 1800):
			break
	result.elapsed = time
	result.active = active
	result.sessions = 1 + int((time - 1) / period)
	result.off = off.pack()
	result.gifts = gifts.pack()
	result.rewards = extra.pack()
	result.total = g.total.pack()
	result.level = s.level
	result.share = share.div(g.total).pack()
	result.owned = s.businesses
	print(JSON.stringify(result))
