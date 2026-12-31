extends SceneTree
var m


func _initialize():
	run.call_deferred()


func snap(name):
	for j in 10:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://build/egg412-" + name + ".jpg", .94)


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(390, 844)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var g = m.game
	var u = m.ui
	g.money = g.N.new(1e14)
	u.pc.egg = 5
	u.open(1, 2)
	await snap("locked")
	u.panel.rail.snap(2)
	await snap("open")
	u.panel.go(6)
	await snap("chances")
	u.panel.go(2)
	assert(u.pc.egg == 2)
	if "old" in OS.get_cmdline_user_args():
		u.reward_tab(1)
		await snap("badges")
		quit()
		return
	for j in [0, 2]:
		var n = 1 if j == 0 else 10
		var before = g.state.opened
		u.panel.batch(j)
		var r = g.state.revision
		u.panel.buy(2, n, r)
		assert(u.page == 15 and g.state.receipt.size() == n and not g.pets.hatch(2, n, r))
		for step in 65:
			await process_frame
		await snap(str(n))
		assert(g.state.opened == before + n and u.panel.opened)
		u.panel.done()
		assert(u.tab == 2 and u.pc.egg == 2 and g.state.receipt.is_empty())
	u.open(1, 10)
	assert(u.tab == 2)
	g.state.en = true
	u.open(1, 2)
	await snap("en")
	print("PASS eggs 1,10, stale request, receipt, chances, return, legacy link")
	quit()
