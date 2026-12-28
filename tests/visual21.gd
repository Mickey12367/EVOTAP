extends SceneTree


func _initialize():
	run.call_deferred()


func shot(k):
	for j in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	var result = root.get_texture().get_image().save_jpg(
		"res://build/v0.2.1/captures/" + k + ".jpg", .96
	)
	assert(result == OK)


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	var err = DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://build/v0.2.1/captures")
	)
	assert(err == OK)
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var trial = load("res://scripts/session_check.gd").new()
	trial.prepare(m, "A")
	m.game.total = m.Game.N.new(60000)
	m.game.state.pets = range(5)
	await shot("stage5")
	m.ui.open(5)
	await shot("gift")
	for i in 5:
		m.ui.select_pet(i)
		m.ui.preview.rotation.y = 1.35
		await shot("pet" + str(i))
	m.ui.open(2)
	m.advance(5, true)
	await shot("stage6")
	if OS.get_cmdline_user_args()[-1] == "postpics":
		for lang in ["ru", "en"]:
			m.game.state.en = lang == "en"
			for stage in range(1, 15):
				m.game.state.stage = stage
				m.game.total = m.Game.N.new(2e10)
				m.rebuild()
				await shot(lang + str(stage))
				m.ui.open(3)
				await shot(lang + "g" + str(stage))
	trial.cleanup()
	quit()
