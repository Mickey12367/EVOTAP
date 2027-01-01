extends SceneTree
var m


func _initialize():
	run.call_deferred()


func shot(key, frames = 9):
	for j in frames:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://build/compare422/" + key + ".jpg", .96)


func run():
	root.size = Vector2i(430, 727)
	seed(452)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var g = m.game
	var u = m.ui
	var s = g.state
	s.tutorial = true
	s.quality = 2
	s.level = 5
	s.stage = 3
	s.levels[0] = 10
	g.earn(g.N.new(427.41))
	s.fest = 1
	s.fest_left = 58
	g.streak = 145
	m.rebuild()
	m.world.street.elapsed = TAU / .22 - .3
	u.checked_at = -1
	u.refresh()
	await shot("coffee")
	u.open(3, 0)
	await shot("growth")
	u.open(2)
	m.world.street.elapsed = PI / .22 - .33
	await shot("balloon")
	u.open(5, 1)
	u.reward_view.commit(g.rewards.ready())
	await shot("reward")
	u.open(1, 0)
	await shot("buy")
	u.adopt()
	await shot("arrive", 26)
	await shot("walk", 19)
	await shot("walk2", 27)
	await shot("end", 65)
	u.open(8, 1)
	await shot("stats")
	print("PASS comparison")
	quit()
