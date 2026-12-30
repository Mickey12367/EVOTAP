extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(418, 316)
	var cam = Camera3D.new()
	root.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.environment = Environment.new()
	cam.environment.background_mode = Environment.BG_COLOR
	cam.environment.background_color = Color("dfedf4")
	cam.rotation.x = -.11
	var film = "film" in OS.get_cmdline_user_args()
	var baseline = "baseline" in OS.get_cmdline_user_args()
	load("res://scripts/animal.gd").compare_rc7 = baseline
	var pilot = "pilot" in OS.get_cmdline_user_args()
	for id in [0, 3, 4, 30] if film or pilot else range(31):
		var a = load("res://scripts/animal.gd").new()
		root.add_child(a)
		a.setup(id, a.material(), 0, false)
		var bounds = a.find_children("*", "MeshInstance3D", true, false)[0].mesh.get_aabb()
		var lens = "res://build/ref%d.txt" % id
		if not FileAccess.file_exists(lens):
			var file = FileAccess.open(lens, FileAccess.WRITE)
			file.store_string(
				JSON.stringify(
					[max(bounds.size.y * 1.38, bounds.size.z * .95), bounds.get_center().y]
				)
			)
			file.close()
		var setup = JSON.parse_string(FileAccess.get_file_as_string(lens))
		cam.size = setup[0]
		a.clock = .3
		if film:
			a.state = a.ARRIVE
			a.remain = 60.
			a.aim = Vector2(0, 30)
		for j in 120 if film else 4:
			if film:
				if j == 47:
					a.aim = a.point() + Vector2(30, 0)
				a.advance(1. / 30., [a], 2)
			else:
				a.clock = .3 + j / 24.
				a.stride = 1 if j > 0 else 0
				a.step_phase = .24
				a.planted.clear()
				a.rotation.y = [.6, 0., PI * .5, -.87][j]
				a.pose()
			cam.position = a.position + Vector3(0, setup[1], 0) + cam.basis.z * 6
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg(
				((("res://build/oldgait%02d-%03d.jpg" if baseline else "res://build/gait%02d-%03d.jpg") if film else "res://build/pet%02d-%02d.jpg") % [id, j]), .95
			)
		a.free()
	quit()
