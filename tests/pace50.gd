extends "res://tests/pace421.gd"


func _initialize():
	B = G.B
	for row in B.C.BUSINESS:
		gates.append(row[1])
	for plan in OS.get_cmdline_user_args()[0].split(","):
		for k in SEEDS.slice(0, int(OS.get_cmdline_user_args()[1])):
			sequence(plan, k)
	quit()


func sequence(plan, k):
	seed(k)
	var g = G.new(true, true)
	g.rewards = Clock.new(g)
	g.rewards.clock = 1900022400
	g.rewards.rng.seed = k
	g.state.book = {}
	g.rewards.ensure()
	g.pets.rng.seed = k
	g.life.rng.seed = k + 1000
	var time = 0
	for i in 3:
		if i:
			var token = g.Evo.run_id(g.state)
			assert(g.rebirth(token))
			var options = {
				"power": [["tap", "tap"], ["tap", "chain"]],
				"idle": [["rate", "site"], ["rate", "rate", "site"]],
				"saving": [["start", "tap"], ["cost", "rate"]]
			}
			if plan in options:
				for id in options[plan][i - 1]:
					assert(g.Evo.buy(g, id, g.Evo.level(g.state, id), g.Evo.run_id(g.state)))
		if plan == "strong" and i == 1:
			var s = g.state
			s.pets = range(31)
			s.active = [15, 17, 25, 28, 29]
			s.slots = 5
			for pet in s.active:
				s.pet_levels[pet] = 50
				s.stars[pet] = 5
			g.pets.refresh()
		var method = plan if plan in ["none", "eight"] else "all"
		if i and plan in ["power", "idle", "saving"]:
			method = "repeat"
		var before = g.state.active.duplicate()
		var r = run(3, method, k, g, time)
		time += r.elapsed
		assert(g.final_stage() and r.stages.size() == 15)
		for key in ["trace", "gates", "owned", "share", "final_share"]:
			r.erase(key)
		r.plan = plan
		r.run = i + 1
		r.perks = g.state.perks.duplicate()
		r.energy = g.state.energy
		r.team = before
		print(JSON.stringify(r))
