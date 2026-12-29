extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	m.set_process(false)
	m.world.set_process(false)
	for id in 30:
		m.set_team([id])
		var p = m.world.pets[0]
		p.position = Vector3(0, p.ground_y, 1.3)
		p.rotation.y = 0
		for dest in [Vector2(0, 2.1), Vector2(.6, 2.1), Vector2(-.6, 2.1)]:
			p.aim = dest
			p.state = p.WALK
			p.remain = 15.
			for j in 450:
				p.advance(1. / 30, [p], 2)
				assert(p.allowed(p.point()))
				assert(p.sk.get_bone_global_pose(p.bone.Head).is_finite())
				if p.state != p.WALK:
					break
			assert(p.point().distance_to(dest) < .05, str(id))
		p.enter(p.REST, [p])
		for j in 60:
			p.advance(1. / 30, [p], 2)
		assert(p.rest > .99 and p.stride < .01)
		print("PASS ", id)
		await process_frame
	quit()
