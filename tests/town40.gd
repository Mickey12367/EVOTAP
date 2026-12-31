extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(390, 844)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var s = m.game.state
	m.set_team([25, 26, 27, 28, 29])
	for stage in range(1, 16):
		m.stage_demo(stage)
		m.ui.hide_panel()
		for n in [0, 1, 10, 25]:
			s.businesses = {"coffee": n} if n else {}
			s.last_site = "coffee" if n else ""
			m.world.property_site(s)
			assert(m.world.decor.visible == (n == 0))
			await RenderingServer.frame_post_draw
			if stage in [1, 6, 7, 15]:
				root.get_texture().get_image().save_jpg(
					"res://build/plot%d-%d.jpg" % [stage, n], .95
				)
		s.last_site = "corporation"
		s.businesses = {"corporation": 25}
		m.world.property_site(s)
		await RenderingServer.frame_post_draw
		assert(m.world.site and m.world.pets.size() == 5)
	print("TOWN PASS")
	quit()
