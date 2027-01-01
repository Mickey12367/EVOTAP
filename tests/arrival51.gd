extends SceneTree

var m


func _initialize():
	run.call_deferred()


func wait_frames(n = 3):
	for i in n:
		await RenderingServer.frame_post_draw


func run():
	root.size = Vector2i(375, 667)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var g = m.game
	var s = g.state
	assert(g.demo)
	m.stage_demo(15)
	m.ui.open(20)
	await wait_frames()
	m.ui.confirm_birth("0:0")
	await wait_frames()
	assert(m.cinematic and s.energy == 5)
	m.cinematic.complete()
	await wait_frames()
	root.get_texture().get_image().save_png("res://build/after_rebirth.png")
	m.cinematic.enter()
	await wait_frames()
	assert(s.world == 1 and m.world.intro > 0. and not m.cinematic)
	m.ui.skip_flight()
	assert(not m.world.intro)
	for i in range(1, 16):
		assert(s.stage == i and m.world.stage == i)
		var hp = g.Mine.cap(i)
		s.mine.damage = hp - 1
		m.dig(Vector2.ZERO)
		await wait_frames(2)
		assert(m.world.shards.visible)
		var n = s.mine.hits
		m.dig(Vector2(.08, .15))
		assert(s.mine.hits == n + 1)
		await wait_frames(19)
		assert(not m.world.shards.visible)
		g.earn(g.N.new(g.Mine.GOALS[i - 1]).sub(g.total))
		m.ui.primary()
		await wait_frames()
	assert(m.ui.page == 20 and s.quarry_done)
	m.ui.rebirth_pit("1:0")
	await wait_frames()
	assert(s.stage == 1 and s.energy == 11 and s.global[0] == 3.5)
	m.portal_to(0)
	await wait_frames(18)
	m.portal_to(1)
	await wait_frames()
	assert(not m.world.intro and not m.cinematic and s.energy == 11)
	print(
		"PASS first cinematic skip and entry, 15 fracture meshes under load, immediate hit, 14 HUD transitions, rebirth and no repeat intro"
	)
	quit()
