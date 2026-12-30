extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	root.size = Vector2i(462, 405)
	var cam=Camera3D.new()
	root.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.environment=Environment.new()
	cam.environment.background_mode=Environment.BG_COLOR
	cam.environment.background_color=Color("acc8dc")
	cam.rotation.x=-.14
	for id in [0,3,4]:
		for old in [true,false]:
			var script=load("res://scripts/animal.gd")
			script.compare_rc7=old
			var a=script.new()
			root.add_child(a)
			a.setup(id,a.material(),0,true)
			a.rotation.y=.27
			a.clock=.3
			a.pose()
			cam.size=1.48 if id==4 else 1.16
			cam.position=Vector3(0,1.33 if id==4 else 1.,.92 if id==4 else .61)+cam.basis.z*6
			for i in 3:
				await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("res://build/close%d-%d.jpg"%[id,7 if old else 8],.96)
			a.free()
	quit()
