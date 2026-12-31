extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.ui.test_rewards(0)
	var s = m.game.state
	s.taps = 25
	s.peak = 10
	for task in [s.book.daily[0], s.book.daily[1], s.book.weekly[0]]:
		task.value = task.goal
	assert(m.game.rewards.ready().size() == 6)
	for i in 3:
		m.ui.reward_tab(i, 0)
		for j in 12:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://build/compare412-%d.jpg" % i, .95)
	print("PASS three views of six pending rewards")
	quit()
