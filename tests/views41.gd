extends SceneTree
var m
var video = false
var frame = 0


func _initialize():
	run.call_deferred()


func shot(label, n = 9):
	for i in n:
		await RenderingServer.frame_post_draw
		if video:
			root.get_texture().get_image().save_jpg("res://build/film41/%04d.jpg" % frame, .93)
			frame += 1
	if not label.is_empty():
		root.get_texture().get_image().save_jpg("res://build/%s.jpg" % label, .94)


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(390, 844)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.ui.test_rewards(0)
	video = true
	await shot("today", 35)
	m.ui.reward_tab(2)
	await shot("calendar", 40)
	m.ui.reward_view.collect([m.game.rewards.calendar()])
	await shot("collected", 42)
	m.ui.test_rewards(3)
	await shot("badges", 38)
	m.ui.reward_view.collect(m.game.rewards.ready())
	await shot("earned", 45)
	m.ui.edit_face()
	m.ui.frame_mode = true
	m.ui.draft_frame = 42
	m.ui.open(17)
	await shot("frames", 35)
	m.ui.commit_face()
	await shot("profile41", 35)
	video = false
	m.ui.reward_tab(0, 1)
	await shot("week")
	m.ui.test_rewards(6)
	await shot("day30")
	m.ui.test_rewards(4)
	await shot("timers")
	m.countdown_utc = 0.1
	await shot("crossed", 42)
	assert(m.game.state.book.past.size() >= 6)
	for i in [1, 2, 5, 7]:
		m.ui.test_rewards(i)
		await shot("case%d" % i)
	m.ui.open(12, 2)
	await shot("demo41")
	for size in [Vector2i(320, 568), Vector2i(430, 727), Vector2i(1920, 1080)]:
		root.size = size
		for en in [false, true]:
			m.game.state.en = en
			for tab in 3:
				m.ui.reward_tab(tab)
				await shot("ui%d-%d-%d" % [size.x, int(en), tab])
	print("VIEWS PASS")
	quit()
