extends SceneTree


# Regression of every condition which previously created the top clickable tip.
func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.set_process(false)
	var g = m.game
	var u = m.ui
	var s = g.state
	assert(not g.demo and not s.tips)
	s.tutorial = true
	s.volume = 0
	s.taps = 60
	s.levels[1] = 2
	s.stage = 3
	s.level = 15
	g.money = g.N.new(500)
	g.save()
	var stamp = s.last
	for pass_id in 2:
		if pass_id == 1:
			s.pets = [0]
			s.copies[0] = 2
			s.tips = ["quests", "veteran"]
		for i in 12:
			u.checked_at = -1
			u.refresh()
			u.animate(.1)
		assert(s.last == stamp and not s.coffee_seen and not s.book.hint and not s.cat_notice)
		assert(s.tips == ([] if not pass_id else ["quests", "veteran"]))
		for x in [220, 475, 703, 834, 895]:
			for down in [true, false]:
				var e = InputEventMouseButton.new()
				e.position = u.get_global_transform_with_canvas() * Vector2(x, 62)
				e.button_index = 1
				e.pressed = down
				root.push_input(e, true)
				var touch = InputEventScreenTouch.new()
				touch.position = e.position
				touch.pressed = down
				root.push_input(touch, true)
			assert(u.page == -1 and s.taps == 60)
	g.save()
	var old = m.Game.new()
	old.restore()
	assert(old.state.tips == s.tips and not old.state.coffee_seen)
	u.open(3, 0)
	assert(u.popup.has_node("CoffeeDot") and not s.coffee_seen)
	u.open(3, 1)
	u.open(2)
	u.animate(.1)
	assert(not s.coffee_seen)
	u.empire.show()
	await process_frame
	await process_frame
	u.animate(.1)
	assert(s.coffee_seen)
	var copy = m.Game.new()
	copy.restore()
	assert(copy.state.coffee_seen and copy.state.tips == s.tips)
	u.open(3, 0)
	assert(not u.popup.has_node("CoffeeDot"))
	u.open(2)
	for i in 5:
		s.fest = i
		s.fest_left = 58
		s.level += 1
		g.money = g.N.new(99999)
		u.purchase(0)
		g.tick(1.)
		u.refresh()
		u.animate(.1)
		var bar = u.festival.get_parent()
		assert(bar.visible and bar.get_rect() == Rect2(199, 383, 682, 64))
		assert(s.fest_left == 57 and u.festival.text == g.life.caption(s))
		assert(not u.notice and bar.get_rect().end.y < u.combo.position.y)
	u.open(5, 2)
	var received = g.rewards.calendar()
	u.reward_view.commit([received])
	assert(u.notice.get_parent() == u.popup_title.get_parent() and not u.popup_title.visible)
	var amount = g.money.pack()
	u.reward_view.commit([received])
	assert(g.money.pack() == amount and u.notice.text.contains("сохранение"))
	u.open(2)
	u.animate(.3)
	assert(not u.notice and u.festival.get_parent().visible)
	u.reward_tab(0, 1)
	assert(u.reward_view.timer.text.contains("пн"))
	print(
		"PASS no tip controls, tap and mouse, preserved seen flags, coffee view and reload, 5 events, claim and stale error, Monday UTC"
	)
	m.queue_free()
	await process_frame
	await process_frame
	quit()
