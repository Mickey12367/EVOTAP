extends SceneTree
var m
var path = "res://build/post512/"


func _initialize():
	run.call_deferred()


func shot(key, n = 5):
	for i in n:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(path + key + ".jpg", .96)


func run():
	if "--before" in OS.get_cmdline_user_args():
		path = "res://build/pre512/"
	DirAccess.make_dir_recursive_absolute(path)
	root.size = Vector2i(430, 727)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var g = m.game
	assert(g.demo)
	g.state.quality = 2
	g.state.volume = 0
	m.mine_demo()
	var u = m.ui
	u.skip_flight()
	await shot("init", 10)
	for id in [1, 2, 4, 10, 15]:
		for t in [1, 2, 3]:
			u.demo_ore(id)
			g.state.mine.dusk = t
			g.state.mine.time = 3.0
			await shot("ore%d-%d" % [id, t], 8)
	u.demo_ore(1)
	seed(512)
	for i in 48:
		m.dig(Vector2(.32, .08))
		if i < 47:
			for j in 3:
				await process_frame
	u.refresh()
	await shot("combo", 1)
	g.state.show_fps = true
	u.diagnostics.visible = true
	await shot("fps", 4)
	g.state.level = 100
	g.state.xp = 0
	g.money = g.N.new(436.11)
	g.total = g.N.new(1360.)
	g.state.mine.tools = [9, 0, 8, 0, 0, 1]
	for i in [0, 1, 3, 6, 8, 9]:
		u.open(i)
		await shot("ui%d" % i)
	u.open(0)
	u.choose_qty(10)
	await shot("x10")
	u.choose_qty(-1)
	await shot("max")
	u.demo_ore(2)
	u.open(3)
	await shot("target")
	print("PASS compare ", path)
	quit()
