extends SceneTree
var main
var out = "res://screenshots/v0.1.1/"


func _initialize():
	run.call_deferred()


func capture(key, frames = 4):
	for i in frames:
		await process_frame
	await RenderingServer.frame_post_draw
	var shot = root.get_texture().get_image()
	assert(shot.get_size() == root.size)
	assert(shot.save_png(out + key + ".png") == OK)
	print("CAPTURE ", key, " ", root.size)


func run():
	var args = OS.get_cmdline_user_args()
	main = load("res://Main.tscn").instantiate()
	root.add_child(main)
	root.size = Vector2i(430, 932)
	if "comparison" in args:
		root.size = Vector2i(390, 844)
		await capture("after", 6)
		main.ui.open(0)
		await capture("after_shop")
		main.ui.open(2)
		for j in 4:
			await process_frame
		var touch = InputEventScreenTouch.new()
		touch.pressed = true
		touch.position = main.world.cam.unproject_position(main.world.coin.position)
		main._unhandled_input(touch)
		await capture("tap", 1)
		quit()
		return
	if "panels" in args:
		await capture("team", 6)
		var event = InputEventScreenTouch.new()
		event.pressed = true
		event.position = main.world.cam.unproject_position(main.world.coin.position)
		main._unhandled_input(event)
		await process_frame
		for i in 7:
			await process_frame
		for page in [0, 1, 6, 7, 3, 4, 5, 8, 9, 10]:
			main.ui.open(page)
			await capture(
				[
					"shop",
					"pets",
					"",
					"growth",
					"menu",
					"gift",
					"map",
					"settings",
					"profile",
					"reset",
					"confirm"
				][page]
			)
		quit()
		return
	for q in [0, 1, 2]:
		main.game.state.quality = q
		main.apply_settings()
		main.world.time = 1.5
		await capture(["low", "medium", "high"][q], 4)
	main.game.state.quality = 1
	main.apply_settings()
	for sz in [
		Vector2i(360, 800),
		Vector2i(375, 812),
		Vector2i(390, 844),
		Vector2i(393, 852),
		Vector2i(430, 932),
		Vector2i(768, 1024),
		Vector2i(1366, 768),
		Vector2i(1920, 1080),
		Vector2i(430, 722)
	]:
		root.size = sz
		await capture("%dx%d" % [sz.x, sz.y], 3)
		var center = main.world.cam.unproject_position(main.world.coin.position)
		assert(center.y > 590 and center.y + 255 < main.ui.footer.position.y)
		for pet in main.world.pets:
			assert(
				main.world.cam.unproject_position(pet.position).y + 100 < main.ui.footer.position.y
			)
	quit()
