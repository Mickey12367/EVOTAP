extends SceneTree


func _initialize():
	run.call_deferred()


func audit(pet):
	var m = pet.find_children("*", "MeshInstance3D", true, false)[0]
	for s in m.mesh.get_surface_count():
		var a = m.mesh.surface_get_arrays(s)
		var count = a[0].size()
		var n = int(a[Mesh.ARRAY_BONES].size() / count)
		for v in count:
			var total = 0.
			var side = ""
			for j in n:
				var k = v * n + j
				var w = a[Mesh.ARRAY_WEIGHTS][k]
				if w <= 0:
					continue
				total += w
				var name = str(m.skin.get_bind_name(a[Mesh.ARRAY_BONES][k]))
				assert(name != "" and pet.sk.find_bone(name) >= 0)
				if "Fore" in name or "Hind" in name:
					assert(side == "" or side == name.right(1))
					side = name.right(1)
			assert(abs(total - 1.) < .002)
	print("skin ", pet.id, " ", m.skin.get_bind_count())


func run():
	root.size = Vector2i(320, 320)
	root.msaa_3d = Viewport.MSAA_2X
	var cam = Camera3D.new()
	root.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.rotation.x = -.14
	RenderingServer.set_default_clear_color(Color("aac1cd"))
	var film = "--film" in OS.get_cmdline_user_args()
	var frame = 0
	for i in [0, 3, 18] if film else range(30):
		for detail in [false, true]:
			if film and detail:
				continue
			var p = load("res://scripts/animal.gd").new()
			p.setup(i, p.material(), 0, detail)
			root.add_child(p)
			audit(p)
			var box = p.find_children("*", "MeshInstance3D", true, false)[0].get_aabb()
			cam.position = Vector3(0, box.end.y * .5, 0) + cam.basis.z * 6.
			for j in 108 if film else 5:
				var angle = (
					[.09, .0, 1.57, .79, .38][j % 5] if not film else [.0, 1.57, .79][int(j / 36)]
				)
				p.rotation.y = angle
				p.clock = .24 + j * .05
				p.stride = 1. if film or j in [1, 2, 3] else 0.
				p.rest = 1. if j == 4 and not film else 0.
				p.step_phase = j / 36. if film else .24
				p.planted.clear()
				p.pose()
				cam.size = maxf(
					box.end.y * 1.25,
					2.1 * maxf(absf(box.position.z), absf(box.end.z)) * sin(angle) + .28
				)
				if j == 4 and not film:
					cam.size *= 1.54
				await process_frame
				await RenderingServer.frame_post_draw
				var path = "movie%04d" % frame if film else "%d-%d-%02d" % [int(detail), j, i]
				root.get_texture().get_image().save_jpg("res://build/legs/" + path + ".jpg", .94)
				frame += 1
			p.free()
	quit()
