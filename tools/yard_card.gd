extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(842, 386)
	var city = load("res://scripts/town.gd").new()
	city.rich = false
	root.add_child(city)
	city.set_quality(2)
	for j in 3:
		await process_frame
	city.cam.size = 12.8
	city.cam.position = Vector3(0, 1.81, -7.41) + city.cam.basis.z * 30
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://assets/yard.png")
	quit()
