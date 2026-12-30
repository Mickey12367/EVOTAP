extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	root.size = Vector2i(724, 724)
	root.transparent_bg = true
	root.msaa_3d = Viewport.MSAA_4X
	var cam = Camera3D.new()
	root.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.environment = Environment.new()
	cam.environment.background_mode = Environment.BG_COLOR
	cam.environment.background_color = Color.TRANSPARENT
	for i in [30] if "--bao" in OS.get_cmdline_user_args() else range(31):
		if (
			"--pilot" in OS.get_cmdline_user_args()
			and not i in preload("res://scripts/animal.gd").SCULPTS
		):
			continue
		var pet = load("res://scripts/animal.gd").new()
		pet.setup(i, pet.material(), 0, true)
		root.add_child(pet)
		pet.rotation.y = -.17 if i % 2 else .16
		pet.clock = .25
		pet.pose()
		if i in [0,12,18]:
			pet.bend("Tail0", -1.05)
		cam.rotation.x = -.19
		cam.size = [.89, 1.04, .816, 1.02, 1.21][pet.rig_id]
		if i == 6:
			cam.size = 1.64
		if i in [28, 18, 26]:
			cam.size *= 1.33
		cam.position = (
			pet.sk.global_transform * pet.sk.get_bone_global_pose(pet.bone.Head).origin
			+ Vector3(0, .064, 0)
			+ cam.basis.z * 6.
		)
		if i == 6:
			cam.position.y += .238
		if i == 9:
			cam.position = Vector3(0, .82, 0) + cam.basis.z * 6.
			cam.size = .64
		elif i == 19:
			cam.size = .76
		elif i == 21:
			cam.position.y += .12
			cam.size *= 1.24
		elif i in [4, 17, 20, 23, 25]:
			cam.size *= 1.14
			cam.position.y += .037
		var sizes = [.83,1.,.79,.93,1.08,.94,1.44,.72,.816,.64,.775,.79,.96,1.01,1.2,1.02,.77,1.11,1.05,1.,1.,.94,.92,1.05,.72,1.12,.91,.85,.98,.92]
		if i not in [1,2,8,9,13,14,15,30]:
			var eyes = (pet.sk.get_bone_global_pose(pet.bone.EyeL).origin + pet.sk.get_bone_global_pose(pet.bone.EyeR).origin)*.5
			cam.position = pet.sk.global_transform * eyes + cam.basis.z * 6.
			cam.position.y += .218 if i == 6 else .023
			cam.size = sizes[i]
		if i == 30:
			cam.position = Vector3(0, 1.04, .38) + cam.basis.z * 6.
			cam.size = 1.36
		for j in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var photo = root.get_texture().get_image()
		if i != 30:
			photo.resize(362,362,Image.INTERPOLATE_LANCZOS)
			photo.save_png("res://assets/portrait%d.png" % i)
			photo.resize(144,144,Image.INTERPOLATE_LANCZOS)
			photo.save_png("res://assets/thumbs/%d.png" % i)
		pet.queue_free()
	if (
		"--pets" in OS.get_cmdline_user_args()
		or "--bao" in OS.get_cmdline_user_args()
		or "--pilot" in OS.get_cmdline_user_args()
	):
		quit()
		return
	root.size = Vector2i(362,362)
	for k in 6:
		var egg = load("res://scripts/shell.gd").new()
		root.add_child(egg)
		egg.setup(k)
		var light = DirectionalLight3D.new()
		egg.add_child(light)
		light.rotation = Vector3(-.6, -.6, 0)
		light.light_energy = 1.6
		cam.position = cam.basis.z * 6.
		cam.size = 2.68
		egg.set_process(false)
		for j in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://assets/shell%d.png" % k)
		egg.free()
	quit()
