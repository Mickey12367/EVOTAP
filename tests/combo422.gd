extends SceneTree
const G = preload("res://scripts/game.gd")


func _initialize():
	run.call_deferred()


func run():
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.set_process(false)
	var cases = 0
	for demo in [false, true]:
		for team in [[], [17], [15], [15, 17, 25]]:
			var g = G.new(demo, true)
			g.PATH = "user://combo-check"
			g.state.active = team
			g.state.volume = 0
			g.state.pets = team
			g.state.slots = 5
			g.pets.refresh()
			g.state.levels[3] = 3
			g.state.taps = 5
			var ui = m.ui
			ui.state = g.state
			ui.game = g
			for stage in [3, 6, 7]:
				g.state.stage = stage
				for count in [49, 50, 199, 200, 201, 217, 223]:
					var expected = (
						2. if count == 49 else 3. if count == 50 else 5. if count == 199 else 10.
					)
					if count >= 50 and 17 in team:
						expected *= 1 + G.C.POWER[17] * .01
					if count >= 200:
						expected *= 1.65 if stage >= 7 else 1.
						expected *= (
							1.
							+ (
								(
									(G.C.POWER[15] if 15 in team else 0)
									+ (G.C.POWER[25] if 25 in team else 0)
								)
								* .01
							)
						)
					for critical in [true, false]:
						g.streak = count - 1
						var amount = g.live_tap().mul(G.N.new(expected * (5. if critical else 1.)))
						var before = g.money
						var gain = g.hit(0. if critical else 1.)
						assert(g.crit == critical and is_equal_approx(g.combo(), expected))
						assert(gain.cmp(amount) == 0 and g.money.cmp(before.add(amount)) == 0)
						for en in [false, true]:
							g.state.en = en
							ui.refresh()
							assert(
								ui.combo.text == ui.combo_number(expected) + "   •   " + str(count)
							)
						cases += 1
				if stage == 6:
					g.total = G.N.new(G.C.DENOMINATIONS[6][4])
					var base = g.combo()
					assert(g.evolve(6) and is_equal_approx(g.combo(), base * 1.65))
			g.tick(g.grace() + 12.)
			assert(g.streak == 0 and g.combo() == 1.)
	print(
		"PASS ",
		cases,
		" combo cases, paid amounts, crit separate, 6-7, expiry, EN/RU, demo and normal"
	)
	quit()
