extends SceneTree


func _initialize():
	assert("--demo" in OS.get_cmdline_user_args())
	run.call_deferred()


func run():
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var u = m.ui
	var s = m.game.state
	s.pets = range(31)
	m.set_team([25, 26, 27, 28, 29])
	u.open(1, 1)
	await process_frame
	await process_frame
	var p = u.panel
	var count = get_node_count()
	var mem = OS.get_static_memory_usage()
	for j in 100:
		p.sc.scroll_vertical = 9999 if j % 2 == 0 else 0
		await process_frame
		assert(p.cards.size() == 12)
		for c in p.cards:
			assert(c.b.pressed.get_connections().size() == 1)
			if c.b.visible:
				assert(c.tex == p.thumbs[c.id])
			else:
				assert(c.id == -1 and c.tex == null)
		assert(get_node_count() == count)
	print("100 scrolls nodes ", count, " bytes ", mem, " -> ", OS.get_static_memory_usage())
	p.arm_cell(0)
	p.sc.scroll_vertical = 9999
	p.activate_cell(0)
	assert(u.page == 1)
	var id = p.cards[0].id
	p.cards[0].b.button_down.emit()
	p.cards[0].b.pressed.emit()
	assert(id > 0 and u.page == 11 and u.focus_id == id)
	u.open(1, 1)
	await process_frame
	await process_frame
	assert(u.panel.sc.scroll_vertical > 0)
	u.panel.filter_name("Бао" if not s.en else "Bao")
	assert(u.panel.matches == [30])
	u.panel.filter_name("")
	u.pc.filter = 6
	u.panel.filter_name("")
	assert(u.panel.matches == [28, 29, 30])
	u.pc.filter = 0
	u.pc.sorting = 1
	s.pet_levels[19] = 49
	u.open(1, 1)
	assert(u.panel.cards[0].id == 19)
	u.open(18)
	var probe = preload("res://scripts/grid_probe.gd").new()
	probe.start(u)
	for j in 45:
		await process_frame
	assert(probe.result != "" and s.pets.size() == 31 and u.pc.sorting == 1)
	print(probe.result)
	print("GRID PASS")
	quit()
