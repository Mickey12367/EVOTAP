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
	seed(72)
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
	var bao = m.world.pets[4]
	m.set_process(false)
	m.world.set_process(false)
	u.set_process(false)
	bao.rotation.y = .34
	bao.clock = .25
	bao.pose()
	await shot("plaza7")
	u.open(1,1)
	await shot("grid7")
	u.select_pet(30)
	var cam = u.preview.get_viewport().get_camera_3d()
	cam.position = Vector3(0, .66, 0) + cam.basis.z * 6
	cam.size = 2.
	u.preview.rotation.y = .34
	u.preview.clock = .25
	u.preview.pose()
	await shot("inspect7")
	u.hide_panel()
	m.set_team([25, 26, 27, 28, 29])
	m.world.set_process(true)
	for i in 120:
		await process_frame
	assert(m.world.pets.size() == 5)
	await shot("large7")
	print("Compare PASS")
	quit()
