extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(430, 300)
	var cam = Camera3D.new()
	root.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.environment = Environment.new()
	cam.environment.background_mode = Environment.BG_COLOR
	cam.environment.background_color = Color("e1edf6")
	var tag = OS.get_cmdline_user_args()[0]
	var shadow = StandardMaterial3D.new()
	shadow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.albedo_color = Color("15243a")
	for i in 5:
		var pet = load("res://scripts/animal.gd").new()
		root.add_child(pet)
		pet.setup(i, pet.material(), 0, true)
		pet.clock = .25
		pet.pose()
		cam.rotation.x = -.11
		cam.size = [2.6, 2.4, 1.22, 2.44, 3.05][i]
		cam.position = Vector3(0, [.72, .63, .40, .65, .9][i], 0) + cam.basis.z * 6.
		for j in 3:
			pet.rotation.y = [.58, PI / 2, PI / 2][j]
			if j == 2:
				pet.find_children("*", "MeshInstance3D", true, false)[0].material_override = shadow
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("/tmp/pets20/%s%d%d.jpg" % [tag, i, j], .96)
		pet.queue_free()
	quit()
