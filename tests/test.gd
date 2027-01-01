extends SceneTree
const G = preload("res://scripts/game.gd")
const N = preload("res://scripts/big.gd")
const R = preload("res://scripts/rules.gd")


func _initialize():
	var g = G.new()
	g.PATH = "user://unit_test"
	assert(g.money.fmt() == "0 ₽")
	assert(not g.buy(0))
	assert(g.hit(1).fmt() == "0,01 ₽")
	assert(g.hit(0).fmt() == "0,05 ₽")
	g.tick(1)
	assert(g.money.fmt() == "0,06 ₽")
	for i in range(3, 201):
		g.hit(1)
		if i in R.COMBO:
			assert(g.combo() == R.COMBO[i])
	g.tick(12)
	assert(g.streak == 0)
	g.earn(N.new(50))
	var progress = g.progress()
	for j in [0, 1, 3, 4]:
		var cost = g.price(j)
		assert(g.buy(j))
		assert(g.price(j).cmp(cost) > 0)
	assert(g.progress() == progress)
	assert(g.tap().fmt() == "0,02 ₽")
	var old = g.money.fmt()
	var demo = G.new(true)
	demo.PATH = g.PATH
	demo.save()
	assert(demo.money.fmt() == "8,64K ₽" and demo.passive().fmt() == "5,72 ₽")
	var bad = FileAccess.open(g.PATH, FileAccess.WRITE)
	bad.store_line("bad")
	bad.close()
	g.money = N.new()
	g.restore()
	assert(g.money.fmt() == old)
	assert(N.new(999.999).fmt() == "1K ₽")
	assert(N.new(15780).fmt() == "15,78K ₽")
	assert(N.new(1, 12).fmt() == "1AA ₽")
	var huge = N.new(1, 500).mul(N.new(2)).div(N.new(4))
	assert(N.unpack(huge.pack()).fmt() == huge.fmt() and huge.e == 499)
	assert(R.chances("egg")[7] > .0000099 and R.chances("egg")[7] < .0000101)
	assert(R.roll("egg", 1, 1000).size() == 1000)
	assert(R.chances("egg", 2)[7] > R.chances("egg")[7])
	g.state.stage = 15
	assert(g.rebirth("0:0"))
	g.earn(N.new(17))
	assert(not g.transition(1) and not g.transition(0))
	assert(N.unpack(g.state.global).fmt() == "2 ₽" and g.money.fmt() == "17 ₽")
	print("ECONOMY PASS")
	run.call_deferred()


func run():
	var main = load("res://Main.tscn").instantiate()
	root.add_child(main)
	main.game.PATH = "user://ui_test"
	assert(main.world.pets.size() == 3)
	for i in range(11):
		main.ui.open(i)
		assert(main.ui.page == (-1 if i == 2 else i))
		await process_frame
	main.ui.open(2)
	for k in ["volume", "quality", "fps", "few", "vibrate", "fx", "en"]:
		main.ui.open(7)
		main.ui.change(k)
		await process_frame
	main.ui.open(2)
	await create_timer(.2).timeout
	main.game.state.fx = true
	var ev = InputEventScreenTouch.new()
	ev.pressed = true
	ev.position = main.world.cam.unproject_position(main.world.coin.position)
	for j in 500:
		main._unhandled_input(ev)
	assert(main.game.state.taps == 500)
	assert(main.effects.size() == 3 and main.batch_count == 500)
	var synthetic = InputEventMouseButton.new()
	synthetic.button_index = 1
	synthetic.pressed = true
	synthetic.position = ev.position
	synthetic.device = -1
	main._unhandled_input(synthetic)
	assert(main.game.state.taps == 500)
	print("500 TOUCH AND EMULATED MOUSE PASS")
	await create_timer(.82).timeout
	assert(main.effects.all(func(a): return a.life <= 0 and not a.l.visible))
	assert(main.world.coin.scale.is_equal_approx(Vector3.ONE * 1.006))
	# Let the audio mixer drain the burst before shutting down the test runner.
	await create_timer(.6).timeout
	main.queue_free()
	await process_frame
	await process_frame
	print("UI PASS")
	quit()
