extends SceneTree
var m
var prefix = ""


func _initialize():
	run.call_deferred()


func shot(k, frames = 8):
	for i in frames:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/view50/" + prefix + k + ".png")


func run():
	DirAccess.make_dir_recursive_absolute("res://build/view50")
	root.size = Vector2i(430, 727)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var args = OS.get_cmdline_user_args()
	assert(m.game.demo)
	var screen = [root.size]
	if "--all" in args:
		screen += [Vector2i(375, 667), Vector2i(390, 844), Vector2i(430, 932), Vector2i(1920, 1080)]
	for size in screen:
		root.size = size
		await process_frame
		for en in [false, true] if "--all" in args else [false]:
			prefix = "%d-%s-" % [size.x + size.y, "EN" if en else "RU"]
			m.start(true, false, true)
			if en:
				m.ui.change("en")
			m.game.state.quality = 2
			m.game.state.tutorial = true
			m.game.state.volume = 0
			m.ui.open(6)
			await shot("map")
			m.ui.open(21)
			await shot("demo")
			m.ui.Energy.preview(m.ui, 1)
			await shot("confirm")
			m.ui.open(2)
			await shot("ready")
			m.ui.open_progress()
			await process_frame
			m.ui.confirm_birth("0:0")
			assert(m.game.state.energy == 5)
			var movie = m.cinematic
			movie.set_process(false)
			for k in [12, 35, 59, 76, 100]:
				movie.render(k * .01)
				await shot("portal%d" % k, 2)
			movie.finish()
			await shot("after")
			m.ui.open(6)
			await shot("unlocked")
			m.ui.open(19)
			await shot("shop")
			m.ui.shop_body.get_parent().scroll_vertical = 3000
			await shot("bottom", 3)
			print(prefix, " PASS")
	quit()
