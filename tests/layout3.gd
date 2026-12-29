extends SceneTree
var ui


func _initialize():
	run.call_deferred()


func snap(name):
	await create_timer(.32).timeout
	await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	image.save_jpg("res://build/rc3/" + name + ".jpg", .92)
	print(name)


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var s = m.game.state
	ui = m.ui
	s.badges = [25, 30]
	s.pets = range(30)
	s.nickname = "Александра-Ирина"
	s.slots = 5
	m.set_team([4, 25, 27, 28, 29])
	root.size = Vector2i(390, 844)
	ui.open(8)
	ui.edit_face()
	ui.panel.choose_face(6)
	await snap("editor")
	ui.panel.editor_tab(true)
	ui.panel.choose_face(30)
	await snap("frames")
	assert(s.frame != 30)
	ui.commit_face()
	assert(s.frame == 30 and s.avatar == 6)
	await snap("portrait")
	ui.set_tab(1)
	await snap("stats")
	ui.set_tab(2)
	await snap("track")
	for lang in 2:
		s.en = lang == 1
		ui.hide_panel()
		ui.build()
		for dim in [
			Vector2i(360, 800),
			Vector2i(390, 844),
			Vector2i(430, 727),
			Vector2i(430, 932),
			Vector2i(1920, 1080)
		]:
			root.size = dim
			await process_frame
			ui.layout()
			var key = "%d-%d" % [lang, dim.y]
			for i in [2, 1, 7, 8]:
				ui.open(i)
				await snap(key + "-%d" % i)
				if i == 1:
					ui.pc.egg = 5
					ui.set_tab(2)
					await snap(key + "-egg")
	print("PASS")
	quit()
