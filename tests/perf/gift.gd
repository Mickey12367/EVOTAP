extends SceneTree


func _initialize():
	var g = load("res://scripts/game.gd").new(true, true)
	g.state.stage = 5
	g.state.levels = [39, 23, 13, 0, 15]
	g.state.active = [0]
	var costs = []
	for run in 8:
		var begin = Time.get_ticks_usec()
		for i in 2000:
			g.state.gift = -1
			g.gift()
		if run:
			costs.append((Time.get_ticks_usec() - begin) / 2000.)
	costs.sort()
	print("GIFT ", costs, " median ", costs[3])
	quit()
