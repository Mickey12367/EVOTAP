extends SceneTree


func _initialize():
	run.call_deferred()


func shoot(name):
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://build/%s.jpg" % name, .95)


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.set_process(false)
	var u = m.ui
	var g = m.game
	var s = g.state
	var args = OS.get_cmdline_user_args()
	var trial = args[-1]
	if trial in ["rubik", "manrope"]:
		var f = FontFile.new()
		assert(f.load_dynamic_font("/tmp/" + trial + ".ttf") == OK)
		var v = FontVariation.new()
		v.base_font = f
		v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 500}
		u.F = v
	for size in [Vector2i(360, 800), Vector2i(430, 727)]:
		root.size = size
		u.open(0)
		await create_timer(.32).timeout
		await shoot(trial + str(size.x))
	if trial in ["rubik", "manrope"]:
		quit()
		return
	root.size = Vector2i(390, 844)
	for j in [8, 7, 1, 2]:
		u.open(j)
		await create_timer(.34).timeout
		await shoot("page%d" % j)
	m.stage_demo(1)
	var values = [0., .005, .01, .02, .03, .05, .1, .5, .99, 1., 0.]
	for j in values.size():
		if j == 10:
			m.advance(1,true)
		g.total = g.N.new(
			g.C.DENOMINATIONS[1][4] * values[j] if j != 10 else g.C.DENOMINATIONS[1][4]
		)
		u.refresh()
		for k in 12:
			u.animate(.033)
			if "--record" in args and j >= 8:
				await shoot("meter%02d" % [(j - 8) * 12 + k])
		await shoot("step%d" % j)
	quit()
