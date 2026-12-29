extends SceneTree
var m
var u
var s
var seq = 0


func _initialize():
	run.call_deferred()


func shot(label):
	await create_timer(.34).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://build/rc3/" + label + ".jpg", .94)
	print(label)


func film(n):
	for j in n:
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://build/rc3/hatch%03d.jpg" % seq, .94)
		seq += 1


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(390, 844)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.simulate(true)
	u = m.ui
	s = m.game.state
	await shot("start")
	u.adopt()
	assert(s.active == [0])
	u.open(1)
	await shot("cat")
	u.select_pet(0)
	await shot("card")
	u.single_level(0, 1)
	assert(s.pet_levels[0] == 1)
	u.open(1, 2)
	await shot("poor")
	m.game.money = m.Game.N.new(1e14)
	m.stage_demo(13)
	for k in 6:
		u.pc.egg = k
		u.pc.batch = k % 3
		u.open(1, 2)
		await shot("egg%d" % k)
		if k == 1:
			u.set_tab(6)
			await shot("odds")
			u.set_tab(2)
		var prev = s.revision
		var amount = [1, 3, 10][k % 3]
		u.panel.buy(k, amount, prev)
		assert(s.revision == prev + 1 and s.receipt.size() == amount)
		assert(not m.game.pets.hatch(k, amount, prev))
		if k < 3:
			await film(45)
		else:
			u.panel.results(s.receipt[0][0])
		assert(u.panel.opened)
		await shot("result%d" % k)
		u.panel.done()
	u.open(18)
	u.panel.unlock()
	m.set_team([0, 2, 9, 22, 29])
	u.open(1)
	await shot("full")
	u.select_pet(6)
	await shot("rabbit")
	u.open(1, 7)
	await shot("swap")
	u.select_pet(2)
	u.single_level(2, s.pet_levels[2])
	s.copies[2] = 8
	u.upgrade_pet(2)
	await shot("more")
	u.panel.promote(2)
	await shot("star")
	u.open(1, 4)
	await shot("prize")
	print("PASS")
	quit()
