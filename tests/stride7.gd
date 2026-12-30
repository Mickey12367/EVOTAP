extends SceneTree
# Diagnostic, no inventory. The target is a bone pivot, not the deformed foot pad.


func _initialize():
	run.call_deferred()


func run():
	var actor = load("res://scripts/animal.gd")
	seed(72)
	print("id,lod,phase,frames,planted_samples,peak_error,peak_y")
	for id in 31:
		for detail in [false, true]:
			var a = actor.new()
			root.add_child(a)
			a.setup(id, a.material(), 0, detail)
			a.state = a.ARRIVE
			a.remain = 50.
			a.aim = Vector2(0, 60)
			for phase in ["walk", "turn", "rest"]:
				if phase == "turn":
					a.aim = a.point() - Vector2(.01, 12)
				if phase == "rest":
					a.state = a.REST
				var samples = 0
				var error = 0.
				var rise = 0.
				var count = 60 if phase != "walk" else 140
				for f in count:
					a.advance(1. / 30., [a], 2)
					for key in a.bone:
						var x = a.sk.get_bone_global_pose(a.bone[key])
						assert(x.is_finite())
					for foot in a.planted:
						var delta = a.transform * a.sk.get_bone_global_pose(foot).origin - a.planted[foot]
						error = maxf(error, delta.length())
						rise = maxf(rise, abs(delta.y))
						samples += 1
				print("%d,%d,%s,%d,%d,%.6f,%.6f" % [id, int(detail), phase, count, samples, error, rise])
			a.free()
	quit()
