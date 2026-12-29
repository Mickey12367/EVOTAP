extends "res://tests/world30.gd"


# Render real play in fixed 1/15 s steps, not a frame-rate benchmark.
func run():
	assert("--demo" in OS.get_cmdline_user_args())
	seed(303)
	root.size = Vector2i(390, 844)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.simulate()
	u = m.ui
	g = m.game
	s = g.state
	s.tutorial = true
	s.slots = 5
	g.money = g.N.new(1e14)
	g.adopt()
	g.pets.rng.seed = 1234
	m.stage_demo(13)
	u.open(1)
	for k in [0, 2, 4, 5]:
		u.pc.egg = k
		u.set_tab(2)
		await frames(14)
		g.pets.force = [1, 1, 3, 3, 4, 5][k]
		u.panel.buy(k, 1, s.revision)
		await frames(50)
		u.panel.done()
	u.focus_id = 0
	s.copies[0] = 6
	u.set_tab(3)
	await frames(18)
	u.panel.promote(0)
	await frames(23)
	u.panel.promote(0)
	await frames(24)
	u.open(2)
	m.set_team([0, 2, 9, 22, 29])
	for pet in m.world.pets:
		pet.remain = .3 + pet.id * .06
	await frames(165)
	for i in 90:
		m.strike(.04)
		await frames(1)
	print("FILM ", seq)
	quit()
