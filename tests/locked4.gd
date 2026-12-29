extends SceneTree
var ui


func _initialize():
	assert("--demo" in OS.get_cmdline_user_args())
	run.call_deferred()


func touch(id, pos, phase):
	var ev = InputEventScreenDrag.new() if phase == 2 else InputEventScreenTouch.new()
	ev.position = ui.popup.global_position + pos
	ev.index = id
	if phase != 2:
		ev.pressed = phase == 1
		ev.canceled = phase < 0
	root.push_input(ev, true)


func run():
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.simulate()
	m.game.money = m.Game.N.new(1e14)
	ui = m.ui
	ui.open(1, 2)
	await create_timer(.4).timeout
	var rail = ui.panel.rail
	for i in 10:
		var dir = 1 if i < 5 else -1
		var origin = Vector2(374, [358, 492, 685, 529, 362][i % 5])
		touch(3, origin, 1)
		touch(4, Vector2(585, 1420), 1)
		touch(4, Vector2(585, 1420), 0)
		touch(3, origin - Vector2(dir * 284, 0), 2)
		touch(3, origin - Vector2(dir * 284, 0), 0)
		await create_timer(.35).timeout
		assert(ui.pc.egg == 5 - abs(4 - i) and ui.panel.rail == rail)
		assert(ui.panel.buy_button.disabled and not m.game.state.opened)
	touch(2, Vector2(630, 385), 1)
	touch(2, Vector2(610, 720), 2)
	touch(2, Vector2(610, 720), 0)
	await create_timer(.35).timeout
	assert(not ui.pc.egg)
	touch(1, Vector2(776, 466), 1)
	touch(1, Vector2(776, 466), -1)
	await create_timer(.35).timeout
	assert(not ui.pc.egg)
	touch(1, Vector2(776, 466), 1)
	touch(1, Vector2(776, 466), 0)
	await create_timer(.35).timeout
	assert(ui.pc.egg == 1 and not m.game.state.opened)
	touch(1, Vector2(475, 645), 1)
	touch(1, Vector2(-450, 645), 2)
	touch(1, Vector2(-450, 645), 0)
	await create_timer(.35).timeout
	assert(ui.pc.egg > 1 and not rail.busy() and not m.game.state.opened)
	print("PASS six locked eggs, secondary touch, tap, vertical, cancelled and off-panel drag")
	quit()
