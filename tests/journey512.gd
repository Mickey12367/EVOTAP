extends SceneTree
# Run only under an isolated XDG_DATA_HOME, without --demo.
const G = preload("res://scripts/game.gd")
const M = G.Mine
var m
var frame = 0


func _initialize():
	run.call_deferred()


func record(n):
	for i in n:
		await RenderingServer.frame_post_draw
		if "--film" in OS.get_cmdline_user_args():
			assert(
				(
					root.get_texture().get_image().save_jpg(
						"res://build/return512/%04d.jpg" % frame, .96
					)
					== OK
				)
			)
		frame += 1


func run():
	assert("--isolated" in OS.get_cmdline_user_args())
	DirAccess.make_dir_recursive_absolute("res://build/return512")
	root.size = Vector2i(430, 932)
	m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	var g = m.game
	var s = g.state
	assert(not g.demo and not s.taps and not s.worlds)
	s.stage = 15
	assert(g.rebirth("0:0"))
	s.stage = 7
	s.level = 100
	s.pets = range(31)
	s.active = [0, 1, 2, 3, 4]
	s.slots = 5
	s.pinned = [0]
	s.businesses = {"coffee": 7}
	s.directors = {"coffee": 1}
	s.levels[1] = 10
	s.quality = 2
	s.auto_quality = false
	s.volume = 0
	s.tutorial = true
	s.away_until = 0
	g.money = G.N.new(231)
	g.total = G.N.new(g.C.DENOMINATIONS[6][4])
	g.pets.refresh()
	g.life.refresh(s)
	assert(g.save())
	# No synthetic state edits beyond this point. Use explicit timestamps for ledger assertions.
	var t = floori(Time.get_unix_time_from_system()) - 300
	var city_rate = M.scalar(g.passive())
	var eff = g.pets.offline_rate()
	assert(g.transition(1, t))
	for i in 35:
		g.hit(1.)
	assert(M.buy(g, 1, 1, 0))
	g.hit(1.)
	var damage = s.mine.damage
	var stock = M.scalar(g.money)
	assert(damage > 0 and stock >= 0)
	var rate = M.stat(g, 1)
	assert(g.transition(0, t + 60))
	var city = M.scalar(g.money)
	assert(absf(city - 231. - 60 * eff * .01 * city_rate) < .00001)
	assert(g.buy(0) and s.levels[0] == 1)
	var paid = M.scalar(g.money)
	assert(g.transition(1, t + 210))
	var resumed = M.scalar(g.money)
	assert(s.mine.damage == damage and absf(resumed - stock - 150 * rate * .25) < .00001)
	print(
		"PASS t=",
		t,
		" town +60s ",
		city_rate,
		" x",
		eff,
		"% 231 -> ",
		city,
		" -> ",
		paid,
		" drill +150s ",
		stock,
		" + ",
		rate,
		" x25% -> ",
		resumed,
		" damage ",
		damage
	)
	var rng = RandomNumberGenerator.new()
	rng.seed = 451
	var elapsed = 0
	while not g.final_stage():
		for j in 5:
			g.hit(rng.randf())
		g.tick(1.)
		elapsed += 1
		assert(elapsed < 12000)
		if elapsed % 5 == 0:
			for id in [0, 1, 2, 5, 3, 4]:
				if M.quote(g, id, 1).ok:
					assert(M.buy(g, id, 1, s.mine.tools[id]))
		if M.ready(g) and s.stage < 15:
			assert(M.advance(g, s.stage))
			print("reached ", s.stage, " at ", elapsed, "s")
	assert(s.mine.hits == 36 + elapsed * 5)
	m.mount()
	var u = m.ui
	await record(36)
	u.primary()
	assert(u.page == 20)
	await record(42)
	u.open(2)
	assert(s.stage == 15 and s.energy == 5 and s.global[0] == 2)
	await record(20)
	u.primary()
	await record(45)
	var before = g.Store.pack(s.worlds["0"])
	var token = g.Evo.run_id(s)
	u.rebirth_pit(token)
	u.rebirth_pit(token)
	assert(u.page == 21 and not g.rebirth(token) and s.stage == 1 and not g.money.m)
	assert(s.energy == 11 and s.cycles == {"0": 1, "1": 1} and s.global[0] == 3.5)
	assert(before == g.Store.pack(s.worlds["0"]))
	await record(51)
	u.open(6)
	await record(42)
	m.portal_to(0)
	assert(
		(
			s.world == 0
			and s.stage == 7
			and s.businesses.coffee == 7
			and s.directors.coffee == 1
			and s.pets == range(31)
			and s.active == [0, 1, 2, 3, 4]
			and s.levels[0] == 1
			and s.pinned == [0]
		)
	)
	await record(64)
	var restart = G.new()
	restart.restore()
	assert(
		(
			restart.state.energy == 11
			and restart.state.worlds["1"].data.stage == 1
			and restart.state.pets.size() == 31
		)
	)
	print(
		"PASS single profile ",
		elapsed,
		"s ",
		frame,
		" frames, cancel, confirm, double press, x3.5, 11 crystals, restarted"
	)
	quit()
