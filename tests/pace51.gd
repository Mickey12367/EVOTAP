extends SceneTree
const G = preload("res://scripts/game.gd")
const M = G.Mine


func trial(hz, strategy, energy, cycle):
	var g = G.new(true, true)
	var s = g.state
	s.cycles["0"] = cycle
	G.Evo.normalize(s)
	s.energy = 5
	assert(g.transition(1))
	if energy:
		for i in ["tap", "rate"]:
			assert(G.Evo.buy(g, i, 0, "1:0"))
	var rng = RandomNumberGenerator.new()
	rng.seed = 451
	var order = {"hand": [0, 2, 5, 3, 4], "drill": [1], "mix": [0, 1, 2, 5, 3, 4]}[strategy]
	var events = []
	var pause = 0
	var max_pause = 0
	var no_offer = 0
	var max_wait = 0
	var start = 0
	for sec in range(1, 180001):
		for j in hz:
			g.hit(rng.randf())
		g.tick(1.)
		var bought = false
		var free = false
		for i in 6:
			if M.quote(g, i, 1).ok:
				free = true
				break
		for i in order:
			if M.quote(g, i, 1).ok:
				if sec % 5 == 0:
					assert(M.buy(g, i, 1, s.mine.tools[i]))
					bought = true
		no_offer = 0 if free else no_offer + 1
		max_wait = maxi(max_wait, no_offer)
		pause = 0 if bought else pause + 1
		max_pause = maxi(max_pause, pause)
		if M.ready(g):
			events.append([sec, sec - start, max_wait, max_pause])
			start = sec
			max_wait = 0
			max_pause = 0
			if s.stage == 15:
				break
			assert(M.advance(g, s.stage))
	assert(g.final_stage())
	print(
		JSON.stringify([hz, strategy, energy, G.Evo.multiplier(cycle), start, events, s.mine.tools])
	)


func _initialize():
	trial(5, "mix", false, 1)
	if "--all" in OS.get_cmdline_user_args():
		for hz in [3, 5, 8]:
			for strat in ["mix", "hand", "drill"]:
				for powered in [false, true]:
					if hz != 5 or strat != "mix" or powered:
						trial(hz, strat, powered, 1)
		for n in [2, 5]:
			trial(5, "mix", false, n)
	quit()
