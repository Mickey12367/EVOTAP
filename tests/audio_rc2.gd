extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	var a = preload("res://scripts/audio.gd").new()
	root.add_child(a)
	for i in 100:
		a.play(4, {"volume": 60})
		await process_frame
	if "--drain" in OS.get_cmdline_user_args():
		await create_timer(1.).timeout
	print("PLAYING ", a.players.filter(func(p): return p.playing).size(), " of ", a.players.size())
	a.queue_free()
	await process_frame
	await process_frame
	quit()
