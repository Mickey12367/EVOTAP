extends SceneTree
const G = preload("res://scripts/game.gd")


func _initialize():
	for i in 6:
		simulate(i)
	quit()


func simulate(i):
	seed(3000 + i)
	var g = G.new(true, true)
	var p = g.pets
	var s = g.state
	p.rng.seed = 1234
	var play = [900, 600, 900, 900, 900, 900][i]
	var period = [28800, 43200, 86400, 28800, 28800, 28800][i]
	var marks = [0]
	var first = [-1, -1, -1]
	var elapsed = 0
	var sessions = 0
	var next_egg = 0
	while not g.final_stage() and elapsed < 86400 * 40:
		if sessions:
			g.earn(g.passive().mul(G.N.new(14400 * (.25 + p.mods.get("offline", 0) * .01))))
			g.streak = 0
		sessions += 1
		for j in range(0, play, 10):
			var now = elapsed + j + 10
			if now <= 400 and now % 30 == 0:
				g.streak = 0
			var taps = 1 if now <= 400 else [4, 2, 0, 4, 4, 4][i]
			for count in taps * 10:
				g.hit()
			g.tick(1.0 if taps else 10.)
			if taps:
				g.earn(g.passive().mul(G.N.new(9)))
			g.claim()
			if s.pets.is_empty() and g.adopt():
				first[1] = now
			if i != 3 and s.pets and now >= next_egg:
				var egg = 0
				if first[2] > 0:
					for e in 6:
						if s.stage >= p.E.STAGE[e] and g.money.cmp(G.N.new(p.E.COST[e] * 5)) >= 0:
							egg = e
				if i == 4 and first[2] < 0:
					p.force = 2
				if p.hatch(egg, 1, s.revision):
					s.receipt.clear()
					next_egg = now + 120
					p.force = -1
					if first[2] < 0:
						first[2] = now
						if i == 5:
							s.slots = 5
							s.pets = range(30)
							s.stars.fill(5)
							s.pet_levels.fill(50)
							s.badges = p.MILE.duplicate()
					p.apply(p.best(0 if i == 2 else 1))
			if s.slots < 5 and p.slot(s.slots):
				p.apply(p.best(0 if i == 2 else 1))
			for id in s.active:
				if p.ready_star(id):
					p.star(id)
				if (
					j % 60 == 0
					and s.opened
					and p.quote(id, 1).cost.mul(G.N.new(8)).cmp(g.money) < 0
				):
					p.level_up(id, 1)
			for key in [0, 1, 2, 4, 3]:
				if key == 3 and s.levels[3] >= 78:
					continue
				if (
					g.price(key).cmp(g.money) <= 0
					and (first[1] != -1 or s.levels[0] < 2)
					and (first[2] != -1 or i == 3 or s.levels[0] < 4)
				):
					if g.buy(key) and first[0] < 0:
						first[0] = now
			while g.eligible():
				g.evolve(s.stage)
				marks.append(now)
			if g.final_stage():
				break
		elapsed += period
	print(
		"STYLE ",
		i,
		" first ",
		first,
		" eggs ",
		s.opened,
		" stages ",
		marks,
		" earned ",
		g.total.fmt()
	)
