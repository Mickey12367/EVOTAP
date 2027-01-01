extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var g = m.game
	assert(not g.demo)
	g.state.volume = 0
	g.earn(g.N.new(5))
	assert(g.adopt())
	g.state.pinned = [0]
	g.save()
	m.ui.open(1, 2)
	assert(not has_f(m.ui))
	m.switch_mode()
	m.business_demo(1)
	var u = m.ui
	u.empire.purchase(0, 0)
	assert(m.game.state.businesses.coffee == 1)
	u.empire.toggle()
	u.empire.select_person(0, 0)
	assert(m.game.state.directors.coffee == 0)
	u.open(2)
	for j in 10:
		await process_frame
	m.strike(0)
	assert(u.state.taps == 1)
	var s = u.state
	s.pets = range(31)
	s.slots = 2
	m.game.pets.refresh()
	u.open(1, 2)
	assert(not has_f(u))
	u.open(1, 0)
	assert(not s.active)
	u.panel.select_member()
	u.panel.inspect(16)
	assert(u.page == 11 and not s.active)
	var y = u.preview.rotation.y
	var e = InputEventScreenTouch.new()
	e.index = 0
	e.pressed = true
	u.turn_pet(e)
	var drag = InputEventScreenDrag.new()
	drag.relative = Vector2(120, 0)
	u.turn_pet(drag)
	e.pressed = false
	u.turn_pet(e)
	assert(absf(y - u.preview.rotation.y) > .8)
	u.equip(16)
	assert(s.active == [16])
	for i in 31:
		u.select_pet(i)
		for j in 3:
			await RenderingServer.frame_post_draw
		assert(u.preview and u.focus_id == i)
		assert(root.find_children("*", "SubViewport", true, false).size() == 1)
	u.open(13)
	assert(has_f(u))
	await process_frame
	m.switch_mode()
	await process_frame
	assert(m.game == g and g.state.active == [0] and g.state.pinned == [0] and g.state.energy == 0)
	assert(root.find_children("*", "SubViewport", true, false).is_empty())
	print("PASS business manager + manual tap, hidden F, team, 31 previews, drag, demo return")
	quit()


func has_f(u):
	for label in u.popup.find_children("*", "Label", true, false):
		if label.text == "F" or label.text.begins_with("F ·"):
			return true
	return false
