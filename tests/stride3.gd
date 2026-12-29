extends SceneTree


# Diagnostic camera, live field mesh, fixed 1/30 s steps for half-speed playback.
func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(528, 392)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.set_process(false)
	m.world.set_process(false)
	m.ui.hide()
	m.world.coin.hide()
	var cam = m.world.cam
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 3.65
	var frame = 0
	for id in [0, 3, 18]:
		m.set_team([id])
		var p = m.world.pets[0]
		p.position = Vector3(0, p.ground_y, .65)
		p.rotation.y = 0
		p.clock = .25
		p.state = p.WALK
		p.remain = 15.
		p.aim = Vector2(0, 3.1)
		for j in 145:
			if j == 96:
				p.aim = Vector2(0, .63)
			p.advance(1. / 30, [p], 2)
			var yaw = [0., -PI / 2, -PI / 4, -PI / 4][mini(3, int(j / 32))]
			cam.rotation = Vector3(-.2, yaw, 0)
			cam.size = p.scale.x * (2.32 if j < 32 else 2.84)
			cam.position = p.position + Vector3.UP * .54 * p.scale.x + cam.basis.z * 6.
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("res://build/stride/%04d.jpg" % frame, .93)
			frame += 1
	print(frame)
	quit()
