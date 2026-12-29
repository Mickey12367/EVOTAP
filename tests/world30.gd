extends SceneTree
var m
var u
var g
var s
var seq = 0
var dest = "res://screenshots/v0.3.0/"


func _initialize():
	run.call_deferred()


func shot(key):
	await create_timer(.32).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(dest + key + ".jpg", .94)
	print(key)


func frames(n):
	for i in n:
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://build/film30/%04d.jpg" % seq, .94)
		seq += 1


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	seed(303)
	root.size = Vector2i(390, 844)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.simulate()
	u = m.ui
	g = m.game
	s = g.state
	u.open(1)
	await shot("start")
	u.set_tab(1)
	await shot("hidden")
	u.open(18)
	u.panel.unlock()
	await shot("collection")
	u.set_tab(4)
	await shot("rewards")
	u.set_tab(5)
	await shot("best")
	m.set_team([0, 2, 9, 22, 29])
	u.set_tab(0)
	await shot("team")
	u.open(2)
	await shot("city")
	for ids in [[4, 25, 27, 28, 29], [2, 6, 8, 9, 10]]:
		m.set_team(ids)
		await shot("sizes" + str(ids[0]))
	u.open(17)
	await shot("profile")
	u.open(18)
	u.panel.simulate()
	await shot("away")
	u.panel.p.collect()
	u.open(1)
	s.copies[0] = 62
	u.set_tab(3)
	await shot("train")
	u.panel.promote(0)
	await shot("star")
	for k in 6:
		u.pc.egg = k
		u.pc.batch = 2 if k == 3 else 0
		g.pets.force = k
		u.set_tab(2)
		await shot("egg%d" % k)
		var n = 10 if k == 3 else 1
		u.panel.buy(k, n, s.revision)
		assert(u.page == 15)
		await create_timer(1.84).timeout
		await shot("result%d" % k)
		assert(u.panel.opened)
		u.panel.done()
	u.open(7)
	await shot("scale")
	for res in [
		Vector2i(360, 800),
		Vector2i(375, 812),
		Vector2i(390, 844),
		Vector2i(393, 852),
		Vector2i(430, 932),
		Vector2i(768, 1024),
		Vector2i(1366, 768),
		Vector2i(1920, 1080)
	]:
		root.size = res
		s.en = not s.en
		u.build()
		u.open(1)
		u.set_tab(2)
		await shot("layout%d" % res.x)
		assert(u.popup.position.y >= -1)
	print("WORLD PASS")
	quit()
