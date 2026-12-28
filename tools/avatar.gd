extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(362, 362)
	root.transparent_bg = true
	root.msaa_3d = Viewport.MSAA_4X
	var cam = Camera3D.new()
	root.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.environment = Environment.new()
	cam.environment.background_mode = Environment.BG_COLOR
	cam.environment.background_color = Color.TRANSPARENT
	for i in 5:
		var pet = load("res://scripts/animal.gd").new()
		pet.setup(i, pet.material(), 0, true)
		root.add_child(pet)
		pet.rotation.y = -.31 if i % 2 else .29
		pet.clock = .25
		pet.pose()
		cam.rotation.x = -.19
		cam.size = [1.16, 1.28, .936, 1.22, 1.48][i]
		cam.position = Vector3(0, [.90, .85, .448, .85, 1.205][i], .44) + cam.basis.z * 6.
		for j in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://assets/portrait%d.png" % i)
		pet.queue_free()
	quit()
