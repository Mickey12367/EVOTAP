extends "res://tests/perf/matrix.gd"


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	root.size = Vector2i(270, 480)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var slot = int(OS.get_cmdline_user_args()[-1])
	var tests = [
		["control", "scale85", "scale70", "msaa"],
		["control", "sun", "shadow", "light"],
		["control", "water", "bowl", "spray"],
		["control", "plants", "distant", "contacts"]
	][slot]
	for tag in tests:
		m.city(true)
		m.set_team([])
		m.game.state.quality = 2
		m.apply_settings()
		var w = m.world
		root.scaling_3d_scale = 1.
		match tag:
			"msaa":
				root.msaa_3d = 0
			"scale85":
				root.scaling_3d_scale = .85
			"scale70":
				root.scaling_3d_scale = .7
			"shadow":
				w.sun.shadow_enabled = false
			"light":
				w.sun.light_energy = .01
			"sun":
				w.sun.hide()
			"water":
				for k in ["Water", "Jet", "Ripple"]:
					w.bowl.get_node(k).hide()
			"bowl":
				w.bowl.hide()
			"spray":
				for n in w.spray:
					n.hide()
			"plants", "distant", "contacts":
				for n in w.get_children():
					if tag == "contacts" and n is MeshInstance3D and n.mesh is PlaneMesh:
						n.hide()
					if n is MultiMeshInstance3D:
						var p = n.multimesh.get_instance_transform(0).origin
						if (
							tag == "plants"
							and (n.multimesh.mesh == w.spheres or n.multimesh.mesh is ArrayMesh)
						):
							n.hide()
						if tag == "distant" and p.z < -11.8:
							n.hide()
		await record(0, 0, tag)
	quit()
