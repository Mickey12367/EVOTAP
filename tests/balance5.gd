extends SceneTree
const G = preload("res://scripts/game.gd")


func _initialize():
	for active in [true, false]:
		for plus in [false, true]:
			seed(415)
			var g = G.new(true, true)
			var times = {}
			var elapsed = 0
			while not g.final_stage() and elapsed < 1209600:
				var dt = 1 if active or elapsed < 180 else 30
				if dt == 1:
					for tap in 4:
						g.hit()
				g.tick(dt)
				elapsed += dt
				if elapsed % 30 == 0:
					g.claim()
					if g.state.pets.is_empty():
						g.adopt()
					for i in [0, 4, 3, 1] if active else [1, 4]:
						if i == 3 and g.crit_chance(g.state.levels) >= .8:
							continue
						if g.money.cmp(g.price(i)) >= 0:
							g.buy(i)
					if plus:
						for key in G.U.EXTRA:
							if (
								g.extra(key) < G.U.EXTRA[key].cap
								and g.state.level >= G.U.EXTRA[key].at
								and g.price(key).mul(G.N.new(4)).cmp(g.money) <= 0
							):
								g.buy(key)
								if not times.has(key):
									times[key] = elapsed
				if g.eligible():
					g.evolve(g.state.stage)
			print(
				"active=",
				active,
				" extras=",
				plus,
				" seconds=",
				elapsed,
				" stage=",
				g.state.stage,
				" level=",
				g.state.level,
				" first=",
				times,
				" upgrades=",
				g.state.extras
			)
			assert(g.final_stage())
	quit()
