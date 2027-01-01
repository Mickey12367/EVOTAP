extends SceneTree
var m


func _initialize():
	run.call_deferred()


func shot(key):
	for j in 10:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://build/" + key + ".jpg", .95)


func run():
	root.size = Vector2i(390, 844)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.business_demo(0)
	m.ui.open(3, 0)
	await shot("goal")
	m.ui.hide_panel()
	m.strike(0)
	await shot("notice40")
	assert(m.game.state.level == 5 and not m.game.state.coffee_seen)
	m.ui.empire.show(0)
	await shot("first")
	m.ui.empire.purchase(0, 0)
	await shot("after")
	assert(m.game.state.businesses.coffee == 1)
	m.business_demo(2)
	await shot("upgrade40")
	m.ui.empire.purchase(0, 9)
	await shot("after10")
	m.business_demo(3)
	await shot("district")
	m.business_demo(4)
	await shot("max40")
	for d in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(430, 727), Vector2i(1920, 1080)]:
		root.size = d
		await process_frame
		for english in [false, true]:
			m.game.state.en = english
			m.business_demo(1)
			m.game.money = m.Game.N.new(2999.99)
			m.ui.empire.show()
			await shot("list%d-%d" % [d.x, int(english)])
			m.ui.empire.show(0)
			await shot("detail%d-%d" % [d.x, int(english)])
			m.ui.open(8, 0)
			await shot("profile%d-%d" % [d.x, int(english)])
	m.business_demo(4)
	root.size = Vector2i(390, 844)
	for j in 100:
		m.ui.empire.show()
		await process_frame
		m.ui.hide_panel()
		await process_frame
	assert(root.find_children("*", "Camera3D", true, false).size() == 1)
	print("UI40 PASS")
	quit()
