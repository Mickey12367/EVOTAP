extends SceneTree

func _initialize():
	assert("--demo" in OS.get_cmdline_user_args())
	run.call_deferred()

func photo(name):
	for k in 8:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://build/"+name+".jpg",.94)

func run():
	root.size=Vector2i(390,844)
	var m=load("res://Main.tscn").instantiate()
	root.add_child(m)
	var u=m.ui
	m.stage_demo(7)
	var s=m.game.state
	s.pets=[]
	m.set_team([])
	u.open(1,1)
	await photo("unknown8")
	for c in u.panel.cards:
		assert(c.id<0 and c.tex==null)
	s.pets=range(31)
	m.set_team([0,3,4,1,2])
	u.open(1,1)
	await photo("known8")
	for i in [0,3,4]:
		u.select_pet(i)
		await photo("new%d"%i)
	u.open(4)
	await photo("menu8")
	u.open(19)
	await photo("authors8")
	u.hide_panel()
	await photo("team8")
	m.set_team([25,26,27,28,29])
	await photo("wild8")
	print("INSPECT PASS")
	quit()
