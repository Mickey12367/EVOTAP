extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(430, 932)
	var g = preload("res://scripts/game.gd").new(true, true)
	var p = load("res://Quarry.tscn").instantiate()
	root.add_child(p)
	p.setup(g.state)
	p.set_quality(2)
	for i in [1, 2, 4, 8, 10, 15]:
		if i != 1:
			p.set_stage(i)
		for j in 3:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/pit%d.png" % i)
	quit()
