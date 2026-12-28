extends SceneTree


# Controlled routes with the same gait solver and ground as the game.
func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	seed(20)
	root.size = Vector2i(640, 360)
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.city(false)
	m.ui.get_parent().hide()
	m.set_process(false)
	var w = m.world
	w.coin.hide()
	w.coin_shadow.hide()
	w.set_process(false)
	w.set_quality(1)
	w.cam.rotation.x = -.14
	var index = 0
	for i in [0, 3, 1, 4, 2]:
		w.set_pets([i])
		var pet = w.pets[0]
		pet.rotation.y = PI / 2
		pet.position.x = -1.52
		pet.state = pet.WALK
		pet.remain = 15.
		pet.aim = Vector2(2.4, 1.64)
		for frame in 100:
			if frame == 36:
				pet.aim = Vector2(-2.61, 1.64)
			pet.advance(.05, w.pets, 2)
			w.cam.size = [4.24, 4.2, 4.36, 5.08, 1.98][i]
			w.cam.position = (
				pet.position + Vector3(0, [.816, .768, .364, .783, .965][i], 0) + w.cam.basis.z * 9.
			)
			await process_frame
			await RenderingServer.frame_post_draw
			assert(
				(
					root.get_texture().get_image().save_jpg(
						"res://build/v0.2.0/walk/%04d.jpg" % index, .96
					)
					== OK
				)
			)
			index += 1
	quit()
