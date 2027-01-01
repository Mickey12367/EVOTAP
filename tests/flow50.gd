extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(375, 667)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var u = m.ui
	u.state.volume = 0
	assert(m.game.demo)
	u.Energy.preview(u, 0)
	u = m.ui
	assert(m.game.eligible() and not m.game.final_stage())
	m.advance(14, true)
	assert(m.game.final_stage())
	u.open_progress()
	u.open(2)
	for j in 9:
		await process_frame
	assert(not m.game.state.rebirths)
	u.open_progress()
	u.confirm_birth("0:0")
	m.cinematic.complete()
	m.cinematic.finish()
	await process_frame
	assert(m.game.state.energy == 5)
	u.open(19)
	await process_frame
	var body = u.shop_body
	u.Energy.purchase(u, body, "tap", 0, "0:1")
	assert(m.game.state.energy == 3)
	u.Energy.purchase(u, body, "tap", 0, "0:1")
	assert(m.game.state.energy == 3)
	for i in [2, 3, 4, 5, 6]:
		u.Energy.preview(u, i)
		u = m.ui
		await process_frame
		var s = m.game.state
		assert(s.rebirths == [0, 0, 1, 5, 10, 100, 1][i])
		if i in [3, 4, 5]:
			u.open_progress()
			u.confirm_birth(m.game.Evo.run_id(s))
			assert(m.cinematic.length_sec <= 2.)
			m.cinematic.complete()
			m.cinematic.finish()
			assert(s.stage == 1)
			await process_frame
	assert(m.game.state.energy == 100)
	var g = m.game
	var q = g.rewards
	q.clock = 1900022400
	q.ensure()
	assert(g.gift())
	g.state.stage = 15
	assert(g.rebirth(g.Evo.run_id(g.state)) and not g.gift())
	q.clock += 86400
	q.ensure()
	assert(g.gift() and not g.gift())
	u.state.quality = 0
	u.state.few = true
	u.Energy.preview(u, 1)
	u = m.ui
	u.open(6)
	var fog = u.popup.find_children("Panorama", "ColorRect", true, false)[1]
	assert(not fog.material.get_shader_parameter("moving"))
	u.open_progress()
	u.confirm_birth("0:0")
	var movie = m.cinematic
	assert(movie.reduced and movie.length_sec <= 2.)
	m.perf.hidden = true
	var paused = movie.timer
	for j in 3:
		await process_frame
	assert(movie.timer == paused)
	m.perf.hidden = false
	for j in 56:
		await process_frame
	assert(movie.progress == 1. and m.game.state.energy == 5)
	movie.finish()
	await process_frame
	assert(m.world.visible and m.game.state.rebirths == 1)
	print(
		"PASS demo presets, skip, stay, shop, day rollover, static fog, reduced effects, hidden tab"
	)
	quit()
