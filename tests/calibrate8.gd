extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(619, 401)
	root.transparent_bg = true
	var cam = Camera3D.new()
	root.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.rotation.x = -.1
	seed(414)
	var failures = []
	for id in 31:
		cam.size = 3.24
		cam.position = Vector3(0, .71, 6.)
		var shell = preload("res://scripts/shell.gd").new()
		root.add_child(shell)
		shell.set_process(false)
		shell.setup(0)
		shell._process(PI * 20.5 / .49)
		shell.hatch(id)
		shell.framing = Vector2(3.7,0)
		for angle in [PI * 2., PI * 2.5, PI * 3.5, PI * 4.5, PI * 5.5, PI * 6.5, PI * 7.5]:
			shell.elapsed = angle / 3.
			shell._process(0.)
			await process_frame
			await RenderingServer.frame_post_draw
			var img = root.get_texture().get_image()
			var rect = img.get_used_rect()
			print("RECT ",JSON.stringify([id,rect.position.x,rect.position.y,rect.end.x,rect.end.y]))
			if id == 30:
				img.save_png("res://build/arrival6.png")
			if (
				rect.size.x == 0
				or rect.position.x < 2
				or rect.position.y < 2
				or rect.end.x >= 617
				or rect.end.y >= 399
			):
				failures.append([id, rect])
		shell.free()
	print("31 pets × 7 samples, edge hits ", failures)
	quit(0 if failures.is_empty() else 1)
