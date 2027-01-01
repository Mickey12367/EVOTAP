extends SceneTree
var m
var prefix


func _initialize():
	run.call_deferred()


func shot(k, frames = 8):
	for i in frames:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/rc502/" + prefix + k + ".png")


func run():
	DirAccess.make_dir_recursive_absolute("res://build/rc502")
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
			var u = m.ui
			var g = m.game
			var s = g.state
			s.volume = 0
			s.en = en
			s.quality = 2
			s.tutorial = true
			s.pets = [0, 1, 2, 3, 4, 8, 14, 16]
			s.slots = 2
			s.level = 100
			s.levels = [25, 0, 0, 2, 9]
			s.cycles["0"] = 1
			s.energy = 5
			g.Evo.normalize(s)
			g.pets.refresh()
			u.build()
			m.stage_demo(2)
			g.earn(g.N.new(302))
			u.open(3, 0)
			await shot("progress")
			g.earn(g.N.new(441))
			await shot("ready")
			u.open(0)
			await shot("shop")
			g.money = g.N.new(9.234567e15)
			u.buy_mode(-1)
			await shot("max")
			u.open(8, 1)
			await shot("profile")
			u.open(6)
			await shot("map")
			u.open(19)
			await shot("energy")
			u.Energy.explain(u, u.shop_body, "luck")
			await shot("luck", 3)
			u.popup.get_node("Explanation").queue_free()
			await process_frame
			u.shop_body.get_parent().scroll_vertical = 3000
			await shot("bottom", 3)
			u.open(1, 2)
			await shot("eggs")
			u.open(1, 0)
			await shot("empty")
			u.select_pet(16)
			await shot("phil")
			await shot("angle", 36)
			s.cycles["0"] = 5
			g.Evo.normalize(s)
			m.stage_demo(15)
			u.open(20)
			await shot("confirm")
			u.confirm_birth("0:5")
			m.cinematic.complete()
			await shot("reward")
			m.cinematic.finish()
			u.Energy.preview(u, 1)
			m.ui.confirm_birth("0:0")
			m.cinematic.complete()
			await shot("first", 3)
			m.cinematic.finish()
			print(prefix, " PASS")
	quit()
