extends SceneTree
var m
var prefix = ""


func _initialize():
	run.call_deferred()


func shot(key, n = 5):
	for i in n:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/gallery51/" + prefix + key + ".png")


func run():
	DirAccess.make_dir_recursive_absolute("res://build/gallery51")
	root.size = Vector2i(430, 932)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	assert(m.game.demo)
	m.game.state.quality = 2
	m.game.state.volume = 0
	m.ui.open(6)
	await shot("locked", 10)
	m.mine_demo()
	var u = m.ui
	await shot("entry", 12)
	u.skip_flight()
	await shot("start")
	for j in 12:
		m.dig(Vector2(.4, .1))
		await shot("chip%d" % (j + 1), 4)
	u.open(0)
	await shot("tools")
	u.order_tool(0, 1)
	await shot("bought")
	for i in [1, 3, 6, 9, 19, 4]:
		u.open(i)
		await shot("panel%d" % i)
	for i in 15:
		u.demo_ore(i + 1)
		await shot("ore%02d" % (i + 1), 14)
	for j in [2, 3, 4]:
		u.demo_ore(15, j)
		await shot("phase%d" % j)
	u.open(6)
	await shot("future")
	u.open(20)
	await shot("confirm")
	u.rebirth_pit("1:0")
	await shot("new")
	if "--all" in OS.get_cmdline_user_args():
		for size in [
			Vector2i(375, 667),
			Vector2i(390, 844),
			Vector2i(430, 727),
			Vector2i(430, 932),
			Vector2i(1920, 1080)
		]:
			root.size = size
			await process_frame
			for en in [false, true]:
				prefix = str(size.x + size.y) + ("EN" if en else "RU")
				if u.state.en != en:
					u.mine_setting("en")
				u.demo_ore(10)
				for i in [2, 0, 1, 3, 6, 9, 19, 4]:
					u.open(i)
					await shot("page%d" % i, 3)
				print("PASS views ", prefix)
	m.portal_to(0)
	m.ui.open(6)
	await shot("town", 12)
	print("PASS gallery")
	quit()
