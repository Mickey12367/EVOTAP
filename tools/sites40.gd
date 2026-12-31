extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(512, 512)
	root.transparent_bg = true
	var cam = Camera3D.new()
	root.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.rotation = Vector3(-.32, .42, 0)
	var light = DirectionalLight3D.new()
	root.add_child(light)
	light.rotation = Vector3(-.68, .22, 0)
	light.light_energy = 1.07
	cam.environment = Environment.new()
	cam.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color = Color("eef4ff")
	cam.environment.ambient_light_energy = .55
	for i in 10:
		for t in 3:
			var m = load("res://scripts/storefront.gd").new().make(i, t)
			root.add_child(m)
			var h = m.mesh.get_aabb().size.y
			cam.size = maxf([4.1, 4.85, 5.55][t], h + 1.3)
			cam.position = Vector3(0, h * .5, 0) + cam.basis.z * 20.
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var img = root.get_texture().get_image()
			img.resize(320, 320, Image.INTERPOLATE_LANCZOS)
			img.save_png("res://assets/sites/%d-%d.png" % [i, t])
			m.free()
	quit()
