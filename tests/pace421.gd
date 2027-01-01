extends SceneTree
const G = preload("res://scripts/game.gd")
var B
var gates = []


class Clock:
	extends "res://scripts/rewards.gd"

	func now():
		return clock if clock >= 0 else 1900022400


const SEEDS = [12, 74, 111, 8, 157, 24, 325, 9, 47, 83]
var arg


func _initialize():
	arg = OS.get_cmdline_user_args()
	B = G.B
	for row in B.C.BUSINESS:
		gates.append(row[1])
	for scenario in arg[0].split(","):
		for k in SEEDS.slice(0, int(arg[1])):
			run({"active": 0, "mixed": 1, "passive": 2}.get(scenario, 3), scenario, k)
	quit()


func val(n):
	return n.m * pow(1000, n.e)


func snapshot(g, t):
	var s = g.state
	return [
		s.stage,
		t,
		val(g.money),
		s.level,
		s.xp,
		s.levels.duplicate(),
		val(g.tap()),
		val(g.team_bonus()),
		val(B.total(s)),
		val(g.passive()),
		s.taps,
		s.crits,
		s.peak
	]


func run(mode, strategy, k, previous = null, offset = 0):
	if not previous:
		seed(k)
	var g = previous if previous else G.new(false, true)
	if not previous:
		g.PATH = "user://pace"
		g.rewards = Clock.new(g)
	var taps = 0.
	var levels = 0.
	var rebuild_xp = 0
	var trace = [snapshot(g, 0)]
	var mass = strategy in ["burst", "max", "rush", "repeat"]
	var fast = strategy in ["burst", "rush", "repeat"]
	var speed = {"repeat": 5, "two": 2, "six": 6, "eight": 8, "burst": 8, "rush": 12}.get(
		strategy, 4
	)
	var max_jump = 0
	var max_claim = 0.
	var s = g.state
	if not previous:
		g.pets.rng.seed = k
		g.life.rng.seed = k + 1000
	if strategy == "lucky":
		var e = preload("res://scripts/eggs.gd")
		var table = e.table(0, 0, true)
		var trial = k * 10000
		while true:
			g.pets.rng.seed = trial
			if G.C.RARITY[e.draw(table, g.pets.rng)] >= 2:
				break
			trial += 1
		g.pets.rng.seed = trial
	var time = 0
	var share = G.N.new()
	var result = {
		"mode": mode, "strategy": strategy, "seed": k, "gates": {}, "bought": {}, "stages": [0]
	}
	var period = [28800, 43200, 86400, 99999999, 3600][mode]
	var active = 0
	var tasks = strategy != "skip"
	var calendar = tasks
	var day = -1
	var q = g.get("rewards")
	if q and not previous:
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
			q.clock = 1900022400 + offset + time
			q.ensure()
			if calendar and floori(q.clock / 86400.) != day:
				day = floori(q.clock / 86400.)
				var old = g.total
				g.gift()
				gifts = gifts.add(g.total.sub(old))
		active += 10
		var hz = 1 if not fast and time < 400 else [4, 2, 0, speed, 4][mode]
		if not fast and time < 400 and time % 30 == 0:
			g.streak = 0
		for second in 10:
			for i in hz:
				taps += val(g.hit())
			g.tick(1.)
			if hz:
				g.idle = 0
			if s.fest >= 0:
				result["event_sec"] = result.get("event_sec", 0) + 1
		time += 10
		if B:
			share = share.add(B.total(s).mul(G.N.new(10)))
		if tasks:
			s.book.active += 10
			if active % 30 == 0:
				var prior = g.total
				q.take(q.ready().filter(func(t): return t.key != "gift"))
				extra = extra.add(g.total.sub(prior))
		var before = g.total
		if tasks:
			g.claim()
		var cash = val(g.total.sub(before))
		levels += cash
		if cash > 0:
			max_claim = maxf(max_claim, cash)
			var n = 0
			for r in G.C.DENOMINATIONS:
				if val(before) < r[4] and val(g.total) >= r[4]:
					n += 1
			max_jump = maxi(n, max_jump)
		if not s.pets and g.adopt():
			result.cat = time
		if s.pets and not s.opened and g.pets.hatch(0, 1, s.revision):
			result.egg = time
			s.receipt.clear()
			result.first = s.pets.back()
			if strategy == "lucky":
				g.pets.apply([s.pets.back()])
		if strategy == "team" and s.opened:
			if s.slots < 5 and val(g.money) > g.pets.SLOTS[s.slots][1] * 3:
				g.pets.slot(s.slots)
			if time % 180 == 0 and s.opened < 151:
				var tier = 0
				for z in 6:
					if g.pets.E.unlocked(s, z) and val(g.money) > g.pets.E.COST[z] * 40:
						tier = z
				if g.pets.hatch(tier, 10, s.revision):
					s.receipt.clear()
					if not result.has("batch"):
						result.batch = time
					if s.duplicates and not result.has("duplicate"):
						result.duplicate = time
					if not result.has("tier" + str(tier)):
						result["tier" + str(tier)] = time
			for i in s.pets:
				if s.active.size() < s.slots and not i in s.active:
					g.equip(i)
					if not result.has("paired"):
						result.paired = time
				if g.pets.ready_star(i) and g.pets.star(i) and not result.has("star"):
					result.star = time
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
								G.N.new(
									(
										1
										if (
											strategy in ["priority", "rebuild", "burst", "rush"]
											or n == 0
										)
										else 2
									)
								)
							)
						)
						< 0
					)
				):
					continue
				var xp = s.xp
				var level = s.level
				if B.buy(g, id, n):
					rebuild_xp += B.bonus(row, n + 1)
					if n == 9 and not result.has("first10"):
						result.first10 = time
					if strategy in ["rebuild", "burst", "rush"]:
						while B.buy(g, id, s.businesses[id]):
							rebuild_xp += B.bonus(row, s.businesses[id])
							if s.businesses[id] == 10 and not result.has("first10"):
								result.first10 = time
					if not n:
						result.bought[id] = time
					if strategy == "no_xp" and n:
						s.xp = xp
						s.level = level
					break
		if strategy != "solo":
			for i in B.C.BUSINESS.size():
				var id = B.C.BUSINESS[i][0]
				var n = s.businesses.get(id, 0)
				if not n:
					continue
				var choice = 0
				for j in 3:
					var pick = g.life.STAFF[i][j][2]
					if n >= g.life.AT[j] and (pick == 1 or (strategy == "team" and pick == 2)):
						choice = j
				if s.directors.get(id, -1) != choice:
					g.life.appoint(g, i, choice)
		for i in [0, 1, 4, 3]:
			if i == 3 and s.levels[3] >= 78:
				continue
			if g.money.cmp(g.price(i)) >= 0 and g.buy(i, -1 if mass else 1):
				if i == 1 and not result.has("auto"):
					result.auto = time
				if not result.has("upgrade"):
					result.upgrade = time
		if (
			s.opened
			and time % 60 == 0
			and g.pets.quote(0, 1).cost.mul(G.N.new(10)).cmp(g.money) < 0
		):
			if g.pets.level_up(0, 1) and not result.has("training"):
				result.training = time
		if mass:
			for id in ["impact", "jubilee"]:
				if s.level >= G.U.EXTRA[id].at and s.extras.get(id, 0) < G.U.EXTRA[id].cap:
					g.buy(id, -1)
		while g.eligible():
			g.evolve(s.stage)
			result.stages.append(time)
			trace.append(snapshot(g, time) + [taps, levels, val(gifts), val(extra), rebuild_xp])
		if active == 1800:
			result.half = [time, s.stage, s.level, g.total.pack()]
		for gate in gates:
			if s.level >= gate and not result.gates.has(str(gate)):
				result.gates[str(gate)] = time
		if g.final_stage() and not result.has("final_share"):
			result.finish = [time, active, s.level]
			result.final_share = share.div(g.total).pack()
		if g.final_stage():
			break
	result.trace = trace
	result.jump = max_jump
	result.claim = max_claim
	result.elapsed = time
	result.active = active
	result.sessions = 1 + int((time - 1) / period)
	result.off = off.pack()
	result.gifts = gifts.pack()
	result.rewards = extra.pack()
	result.total = g.total.pack()
	result.level = s.level
	result.share = share.div(g.total).pack()
	result.directors = s.directors
	result.owned = s.businesses
	if not previous:
		print(JSON.stringify(result))
	return result
