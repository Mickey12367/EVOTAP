extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.business_demo(1)
	m.ui.hide_panel()
	for j in 290:
		match j:
			23:
				m.ui.empire.show(0)
			55:
				m.ui.empire.purchase(0, 0)
			99:
				m.business_demo(2)
			125:
				m.ui.empire.purchase(0, 9)
			164:
				m.game.state.businesses.coffee = 24
				m.game.money = m.Game.N.new(1e6)
				m.ui.empire.show(0)
			191:
				m.ui.empire.purchase(0, 24)
			232:
				m.business_demo(4)
		if j > 244:
			m.ui.empire.scroll.scroll_vertical = (j - 244) * 25
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://build/movie40/%03d.jpg" % j, .95)
	print("FILM PASS")
	quit()
