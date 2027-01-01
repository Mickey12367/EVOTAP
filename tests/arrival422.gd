extends SceneTree


func _initialize():
	run.call_deferred()


func check(w):
	var pet = w.pets[0]
	assert(pet.state == pet.ARRIVE and pet.id == 0)
	assert(pet.position.x + pet.radius < -w.cam.size * .5)
	assert(is_equal_approx(pet.scale.x, 1.24))
	var n = 0
	while pet.state == pet.ARRIVE:
		var at = pet.position
		var heading = pet.rotation.y
		var phase = pet.step_phase
		pet.advance(1. / 60, w.pets, 2)
		assert(pet.position.x >= at.x - .0001 and pet.position.z >= at.z - .0001)
		assert(pet.position.y == at.y and pet.position.z >= 1.37)
		assert(pet.shadow.position.is_equal_approx(pet.position + Vector3.UP * .01))
		assert(is_equal_approx(pet.shadow.rotation.y, pet.rotation.y))
		assert(absf(pet.rotation.y - heading) < .02)
		var step = (pet.step_phase - phase) * pet.scale.x * pet.cycle_distance()
		assert(absf(step - pet.position.distance_to(at)) < .0001)
		n += 1
		assert(n < 1500)
	assert(pet.state == pet.LOOK_AROUND and pet.allowed(pet.point()))
	print(root.size, " stage ", w.stage, " arrival ", n / 60., " s -> ", pet.position)


func run():
	root.size = Vector2i(430, 727)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.set_process(false)
	var g = m.game
	assert(not g.demo and g.state.active.is_empty())
	g.state.volume = 0
	g.state.stage = 3
	g.money = g.N.new(5)
	m.rebuild()
	m.world.set_process(false)
	m.ui.open(1, 0)
	await process_frame
	await process_frame
	var clicked = false
	for l in m.ui.popup.find_children("*", "Label", true, false):
		if l.text.ends_with(" 5 ₽") and l.get_parent() is Button:
			for down in [true, false]:
				var e = InputEventMouseButton.new()
				e.position = l.get_global_transform_with_canvas() * (l.size * .5)
				e.button_index = 1
				e.pressed = down
				root.push_input(e, true)
			clicked = true
			break
	await process_frame
	assert(clicked and m.ui.page == -1)
	assert(g.money.m == 0 and g.state.pets == [0] and g.state.active == [0])
	m.ui.open(1, 0)
	m.ui.open(2)
	check(m.world)
	m.start(false)
	assert(m.game.state.active == [0] and m.world.pets[0].state != m.world.pets[0].ARRIVE)
	assert(not m.game.adopt() and m.game.money.m == 0)
	for size in [
		Vector2i(375, 667),
		Vector2i(390, 844),
		Vector2i(430, 727),
		Vector2i(430, 932),
		Vector2i(1920, 1080)
	]:
		root.size = size
		await process_frame
		for i in [1, 5, 6, 7, 15]:
			m.game.state.stage = i
			m.rebuild()
			m.world.set_process(false)
			m.world.set_pets([0], true)
			check(m.world)
			await process_frame
	print("PASS adoption, close, reload, 25 routes")
	quit()
