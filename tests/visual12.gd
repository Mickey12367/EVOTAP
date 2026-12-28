extends SceneTree
var m
var dst = "res://screenshots/v0.1.2/"


func _initialize():
	run.call_deferred()


func wait_for(n):
	for i in n:
		await process_frame
	await RenderingServer.frame_post_draw


func shot(key, n = 6):
	await wait_for(n)
	var image = root.get_texture().get_image()
	assert(image.save_png(dst + key + ".png") == OK)
	print("SHOT ", key)


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	seed(1212)
	root.size = Vector2i(430, 932)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.simulate()
	await shot("start", 9)
	m.game.state.tutorial = true
	m.game.state.quality = 2
	m.apply_settings()
	await shot("high")
	m.set_team(range(5))
	await shot("team")
	m.city(true)
	await shot("square")
	if "--quick" in OS.get_cmdline_user_args():
		quit()
		return
	m.simulate()
	var ui = m.ui
	ui.open(1)
	await shot("adopt")
	ui.set_tab(1)
	await shot("collection")
	ui.set_tab(2)
	await shot("eggs")
	ui.select_pet(0)
	await shot("preview")
	ui.open(2)
	await wait_for(6)
	for i in 99:
		m.game.hit(1)
	m.game.state.cat_notice = true
	ui.refresh()
	await shot("xp")
	m.game.hit(1)
	ui.refresh()
	await shot("level")
	await wait_for(46)
	m.game.earn(m.game.N.new(5))
	ui.open(1)
	await shot("purchase")
	ui.adopt()
	await shot("arrival", 21)
	await shot("ginger", 76)
	ui.open(8)
	await shot("profile")
	ui.set_tab(1)
	await shot("stats")
	ui.set_tab(2)
	await shot("rewards")
	for j in [0, 3, 4, 5, 6, 7, 9, 10, 12]:
		ui.open(j)
		await shot(
			[
				"shop",
				"",
				"",
				"growth",
				"menu",
				"gift",
				"map",
				"settings",
				"",
				"reset",
				"confirm",
				"",
				"demo"
			][j]
		)
	ui.buy_mode(10)
	await shot("bulk")
	ui.open(2)
	await wait_for(6)
	for i in [3, 4, 2, 1]:
		m.set_team([i])
		await shot(m.game.C.MESH[i])
	for n in [2, 3, 4]:
		m.set_team(range(n))
		await shot("team%d" % n)
	m.simulate()
	m.game.state.tutorial = true
	m.game.state.quality = 0
	m.apply_settings()
	await shot("low")
	m.game.state.quality = 2
	m.apply_settings()
	m.ui.hide()
	m.world.coin.hide()
	m.world.coin_shadow.hide()
	await shot("yard")
	for j in 2:
		if j == 1:
			m.city(true)
			m.world.coin.hide()
			m.world.coin_shadow.hide()
		var cam = m.world.cam
		cam.size = 19
		cam.rotation.x = -1.24
		cam.position = Vector3(0, 0, -4) + cam.basis.z * 30
		root.size = Vector2i(900, 900)
		await wait_for(2)
		cam.size = 19
		cam.position = Vector3(0, 0, -4) + cam.basis.z * 30
		await shot("plan%d" % j)
	m.simulate()
	m.game.state.tutorial = true
	m.set_team(range(5))
	for dim in [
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
		root.size = dim
		await shot("screen%d" % dim.x + ("short" if dim.y == 722 else ""), 4)
	m.game.state.show_fps = true
	for frame in 36:
		m.strike(.06)
		await process_frame
	await shot("taps", 1)
	m.ui.change("en")
	await shot("en-settings")
	for j in [0, 1, 8, 12]:
		m.ui.open(j)
		await shot("en%d" % j)
	quit()
