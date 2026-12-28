extends SceneTree


# Artificial clock jumps exercise the state machine, never used for reported FPS.
func _initialize():
	run.call_deferred()


func run():
	assert("--demo" in OS.get_cmdline_user_args())
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var p = m.perf
	m.ui.open(13)
	var s = m.game.state
	var previous = [s.stage, s.quality, s.active.duplicate(), s.pets.duplicate(), s.slots]
	for mode in [0, 1, 2]:
		p.begin(m, mode)
		var n = [2, 1, 24][mode]
		for j in n:
			p.warm = 0
			await process_frame
			await process_frame
			assert(p.start)
			p.start -= 20000000
			await process_frame
			await process_frame
			assert(p.results.size() == j + 1)
			if p.results[j].tps == 15:
				assert(p.results[j].hits == 300)
		assert(not p.running and m.ui.page == 13)
		assert(previous == [s.stage, s.quality, s.active, s.pets, s.slots])
		assert(p.report().strip_edges().split("\n").size() == n)
		print("PROBE MODE ", mode, " PASS")
	p.begin(m, 2)
	p.finish(m)
	assert(not p.running)
	await create_timer(.5).timeout
	quit()
