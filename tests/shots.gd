extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	var main = load("res://Main.tscn").instantiate()
	root.add_child(main)
	for s in [
		Vector2i(360, 800),
		Vector2i(375, 812),
		Vector2i(390, 844),
		Vector2i(393, 852),
		Vector2i(430, 932),
		Vector2i(1080, 1920),
		Vector2i(1080, 2400)
	]:
		root.size = s
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/shot%d-%d.png" % [s.x, s.y])
	quit()
