extends SceneTree
# Drive the viewport's GUI hit testing with logical coordinates in an isolated profile.
var main


func _initialize():
	assert("--demo" in OS.get_cmdline_user_args())
	assert(OS.get_environment("XDG_DATA_HOME").contains("evotap-qa"))
	run.call_deferred()


func click(pt):
	for pressed in [true, false]:
		var ev = InputEventMouseButton.new()
		ev.button_index = 1
		ev.pressed = pressed
		ev.position = pt
		ev.global_position = pt
		root.push_input(ev, true)
	await create_timer(.27).timeout


func modal(x, y):
	await click(main.ui.popup.global_position + Vector2(x, y))


func close():
	await modal(855, 84)
	assert(main.ui.page == -1 and not is_instance_valid(main.ui.backdrop))


func run():
	main = load("res://Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var ui = main.ui
	var g = main.game
	var old = main.Game.new()
	old.PATH = "user://copy-v010"
	var fixture = FileAccess.open(old.PATH, FileAccess.WRITE)
	fixture.store_string(FileAccess.get_file_as_string("res://tests/v010.save"))
	fixture.close()
	old.restore()
	assert(old.money.fmt() == "11,75 ₽" and old.total.fmt() == "12 ₽")
	assert(
		(
			old.tap().fmt() == "0,02 ₽"
			and not old.state.fx
			and old.state.active.size() == 1
			and int(old.state.active[0]) == 0
		)
	)
	print("v0.1.0 SAVE PASS")
	for i in [3, 0, 1, 2, 4]:
		await click(ui.selected[i].global_position + Vector2(94, 71))
		assert(ui.page == (-1 if i == 2 else i))
		if i == 2:
			continue
		if i == 3:
			await modal(450, 1298)
			assert(ui.page == 0)
		if i == 0:
			await click(main.world.cam.unproject_position(main.world.coin.position))
			assert(g.state.taps == 0)
			await click(ui.selected[3].global_position + Vector2(94, 71))
			assert(ui.page == 0)
			for j in 5:
				var prior = g.state.levels[j]
				var btn = ui.shop_lines[j][2]
				await click(btn.global_position + btn.size / 2)
				assert(
					(
						g.state.levels[j] == prior + 1
						and ui.shop_balance.text.ends_with(ui.balance.text)
					)
				)
		await close()
	await click(ui.upgrade.global_position + Vector2(395, 60))
	assert(g.state.levels[0] == 2)
	await click(main.world.cam.unproject_position(main.world.pets[0].position))
	assert(ui.page == 11)
	await close()
	for pair in [[100, 98, 8], [980, 396, 6], [100, 405, 5], [994, 72, 7]]:
		await click(ui.position + Vector2(pair[0], pair[1]))
		assert(ui.page == pair[2])
		if ui.page == 5:
			await modal(400, 721)
			assert(g.state.gift > 0 and not g.gift())
		elif ui.page != 7:
			await close()
	await modal(476, 250)
	assert(g.state.volume != 60)
	for k in [
		["fx", 401],
		["vibrate", 545],
		["few", 1174],
		["fps", 903],
		["en", 1038],
		["auto_quality", 1309],
		["show_fps", 1447]
	]:
		var prev = g.state[k[0]]
		await modal(766, k[1])
		assert(g.state[k[0]] != prev)
	for q in [2, 0, 1]:
		await modal(212 + q * 272, 746)
		assert(main.world.quality == q)
	await modal(721, 1582)
	assert(ui.page == 9)
	await modal(429, 523)
	assert(ui.page == 10 and g.state.levels[0] == 2)
	await modal(429, 523)
	assert(main.game.state.levels[0] == 0 and main.game.demo)
	for demo in [false, true]:
		await click(main.ui.selected[4].global_position + Vector2(94, 71))
		await modal(460, 1001)
		assert(main.game.demo == demo)
		assert(main.world.pets.size() == (3 if demo else 0))
	await click(main.world.cam.unproject_position(main.world.coin.position))
	assert(main.game.state.taps == 1)
	await click(main.ui.selected[4].global_position + Vector2(94, 71))
	await modal(404, 1137)
	assert(main.ui.page == 12)
	await modal(459, 393)
	assert(main.ui.page == 1 and main.game.demo and main.game.money.fmt() == "5 ₽")
	await modal(220, 1372)
	assert(main.ui.page == 11 and main.ui.preview != null)
	await modal(672, 1192)
	assert(main.ui.page == -1 and main.game.state.active == [0])
	assert(not main.game.adopt() and main.game.money.m == 0)
	await click(main.ui.position + Vector2(100, 98))
	await modal(500, 1270)
	assert(main.ui.page == 17)
	main.ui.panel.sc.scroll_vertical = 180
	await process_frame
	await process_frame
	var avatar = main.ui.panel.body.get_children().back()
	await click(avatar.global_position + avatar.size * .5)
	assert(main.game.state.avatar == 0)
	await modal(760, 236)
	assert(main.ui.tab == 2)
	await close()
	await click(main.ui.selected[1].global_position + Vector2(94, 71))
	await modal(108, 501)
	await modal(610, 1192)
	assert(main.game.state.active.is_empty())
	await modal(610, 1192)
	await modal(220, 1192)
	assert(main.game.state.active == [0])
	await modal(355, 232)
	assert(main.ui.tab == 1)
	await modal(183, 703)
	assert(main.ui.page == 11)
	await close()
	main.switch_mode()
	await process_frame
	assert(not main.game.demo and main.game.state.taps == 0 and main.game.state.pets.is_empty())
	print("PROFILE, ADOPTION, EQUIP, DEMO ISOLATION PASS")
	await create_timer(.62).timeout
	main.queue_free()
	await process_frame
	await process_frame
	print("BUTTONS PASS")
	quit()
