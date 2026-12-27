extends SceneTree


# Bake inventory thumbnails from the same GLBs and shaders used in the scene.
func _initialize():
	run.call_deferred()


func run():
	var world = load("res://scripts/actors.gd").new()
	root.add_child(world)
	world.set_process(false)
	world.set_quality(1)
	root.msaa_3d = Viewport.MSAA_4X
	root.size = Vector2i(832, 380)
	world.cam.size = 10.4
	world.cam.position = Vector3(0, 2.04, -6.8) + world.cam.basis.z * 30
	world.cam.keep_aspect = Camera3D.KEEP_WIDTH
	await process_frame
	world.cam.size = 10.4
	world.cam.position = Vector3(0, 2.07, -6.8) + world.cam.basis.z * 30
	for j in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://assets/square.png")
	root.size = Vector2i(300, 300)
	world.hide()
	world.cam.environment.background_color = Color(0, 0, 0, 0)
	root.transparent_bg = true
	await process_frame
	world.cam.size = 2.86
	world.cam.position = Vector3(0, .1, 0) + world.cam.basis.z * 30
	for i in 3:
		var pet = world.make_pet(i)
		root.add_child(pet)
		pet.rotation = Vector3(-.25, .25 if i == 0 else -.22, -.11 if i == 0 else .08)
		for j in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://assets/pet%d.png" % i)
		pet.queue_free()
	quit()
