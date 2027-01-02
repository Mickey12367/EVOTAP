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
	root.size = Vector2i(430, 727)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var s = m.game.state
	assert(m.game.demo)
	s.volume = 0
	s.quality = 2
	s.auto_quality = false
	m.mine_demo()
	m.ui.skip_flight()
	folder = "res://build/hits512"
	DirAccess.make_dir_recursive_absolute(folder)
	seed(512)
	for id in [1, 2, 4, 10, 15]:
		m.ui.demo_ore(id)
		s.mine.dusk = 3 if id in [2, 15] else 2 if id == 4 else 1
		s.mine.tools[3] = 16
		s.mine.time = 13.0
		await record(13)
		var count = 16 if id == 1 else 34
		for i in count:
			swing(Vector2(.55 * cos(i * .19), .43 * sin(i * .27)))
			await record(6 if id == 1 else 2 + i % 2)
		assert(s.mine.hits == count and s.mine.breaks > 0)
		await record(15)
	print("PASS fast film ", frame)
	quit()
