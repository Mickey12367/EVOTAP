extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	DirAccess.make_dir_recursive_absolute("res://build/birth50")
	root.size = Vector2i(430, 727)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var u = m.ui
	assert(m.game.demo)
	u.state.quality = 2
	u.state.fx = true
	u.state.few = false
	u.state.volume = 0
	u.Energy.preview(u, 1)
	u = m.ui
	var movie
	for i in 318:
		if i == 28:
			u.confirm_birth("0:0")
			u.confirm_birth("0:0")
			assert(m.game.state.energy == 5)
			movie = weakref(m.cinematic)
		if i == 269:
			assert(m.cinematic.progress == 1. and m.cinematic.length_sec == 7.)
			m.cinematic.finish()
		await RenderingServer.frame_post_draw
		var img = root.get_texture().get_image()
		img.save_jpg("res://build/birth50/%04d.jpg" % i, .96)
	assert(not movie.get_ref() and m.world.visible and m.game.state.stage == 1)
	print("PASS first rebirth, duplicate confirm, film complete, nodes released")
	quit()
