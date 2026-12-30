extends SceneTree


func _initialize():
	assert("--demo" in OS.get_cmdline_user_args())
	run.call_deferred()


func shot(name):
	for i in 6:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://build/" + name + ".jpg", .94)


func run():
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var u = m.ui
	var s = m.game.state
	s.quality = 2
	s.scale3d = 90
	s.auto_quality = false
	s.pets = range(31)
	m.stage_demo(7)
	m.set_team([0, 3, 4, 1, 30])
	u.hide_panel()
	await shot("plaza6")
	var bao = m.world.pets[4]
	var walked = false
	bao.enter(bao.WALK, m.world.pets)
	for j in 145:
		await RenderingServer.frame_post_draw
		if j % 2 == 0:
			root.get_texture().get_image().save_jpg("res://build/walk6/%03d.jpg" % j, .94)
		walked = walked or bao.stride > .1
	assert(walked and m.world.pets.size() == 5)
	u.open(1, 1)
	await shot("grid6")
	u.select_pet(30)
	await shot("inspect6")
	u.select_pet(0)
	await shot("ginger6")
	u.open(2)
	await create_timer(.4).timeout
	print("Team PASS")
	quit()
