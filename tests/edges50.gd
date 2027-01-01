extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(430, 727)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	assert(m.game.demo)
	m.start(true, false, true)
	var u = m.ui
	u.state.quality = 2
	u.state.tutorial = true
	u.state.volume = 0
	for i in 12:
		await RenderingServer.frame_post_draw
	u.open(6)
	var card = u.popup.find_children("Panorama", "ColorRect", true, false)[1]
	var weak = weakref(card.material)
	for i in 9:
		await RenderingServer.frame_post_draw
		var img = root.get_texture().get_image()
		var tx = root.get_final_transform() * card.get_global_transform_with_canvas()
		var tl = tx * Vector2(26, 32)
		var br = tx * Vector2(868, 494)
		img.get_region(Rect2i(tl - Vector2(10, 10), br - tl + Vector2(20, 20))).save_png(
			"res://build/edges%d.png" % i
		)
	u.open(2)
	for i in 12:
		await RenderingServer.frame_post_draw
	assert(not weak.get_ref())
	print("PASS first frames and shader release")
	quit()
