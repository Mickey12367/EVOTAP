extends SceneTree
# Export actual engine frames. Use --fixed-fps 30 and -- --demo.
var m
var frame = 0
var folder = ""


func _initialize():
	run.call_deferred()


func record(n):
	for i in n:
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_jpg(folder + "/%04d.jpg" % frame, .96) == OK)
		frame += 1


func swing(point):
	var p = m.world.cam.unproject_position(Vector3(0, 2.32, 0))
	var ev = InputEventScreenTouch.new()
	ev.position = p + point * root.get_visible_rect().size.y / m.world.cam.size
	for down in [true, false]:
		ev.pressed = down
		root.push_input(ev, true)


func run():
	root.size = Vector2i(430, 932)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var g = m.game
	var s = g.state
	assert(g.demo)
	s.quality = 2
	s.cycles["0"] = 1
	s.energy = 5
	g.Evo.normalize(s)
	m.apply_settings()
	m.ui.open(6)
	for i in 12:
		await process_frame
	folder = "res://build/entry51"
	DirAccess.make_dir_recursive_absolute(folder)
	await record(44)
	m.portal_to(1)
	await record(87)
	for i in 12:
		swing(Vector2(.45 * cos(i * 1.6), .42 * sin(i * 1.6)))
		await record(10 if i != 11 else 5)
	swing(Vector2(-.5, .4))
	assert(s.mine.hits == 13 and s.mine.breaks == 1)
	await record(36)
	m.ui.open(0)
	await record(30)
	m.ui.order_tool(0, 1)
	await record(37)
	m.ui.open(2)
	await record(21)
	for i in 9:
		swing(Vector2(.16, .33))
		await record(6)
	await record(26)
	print("ENTRY ", frame)
	folder = "res://build/shift51"
	DirAccess.make_dir_recursive_absolute(folder)
	frame = 0
	m.ui.demo_ore(15, 1)
	await record(31)
	swing(Vector2(.24, -.11))
	await record(49)
	for i in range(75):
		s.mine.dusk = 0
		s.mine.time = 600. * i / 74.
		await record(1)
	s.mine.dusk = 3
	for i in 26:
		swing(Vector2(sin(i) * .78, cos(i) * .61))
		await record(5)
	await record(36)
	print("SHIFT ", frame)
	quit()
