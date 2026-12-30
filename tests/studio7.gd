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
		for j in 64 if film else 4:
			a.clock = .3 + j / 24.
			a.stride = 1 if film or j > 0 else 0
			a.step_phase = j / 21. if film else .24
			a.rotation.y = PI * .5 * smoothstep(18, 44, j) if film else [.6, 0., PI * .5, -.87][j]
			a.position += a.basis.z / 21. * [.82, .645, .325, .78, 1.16][a.rig_id]
			a.pose()
			cam.position = a.position + Vector3(0, setup[1], 0) + cam.basis.z * 6
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg(
				"res://build/%s%02d-%02d.jpg" % ["film" if film else "pet", id, j], .95
			)
		a.free()
	quit()
