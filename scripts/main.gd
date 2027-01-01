extends Node
const Game = preload("res://scripts/game.gd")
var world
var game
var ui
var audio
var autosave = 0.
var effects = []
var elapsed = 0.
var impact
var normal_game
var leave
var journal_time = 0
var journal_taps = -1


func _ready():
	audio = preload("res://scripts/audio.gd").new()
	add_child(audio)
	start("--demo" in OS.get_cmdline_user_args())
	if OS.has_feature("web"):
		leave = JavaScriptBridge.create_callback(
			func(_args):
				if suite.running:
					suite.restart = true
				var was_hidden = perf.hidden
				perf.hidden = JavaScriptBridge.eval("document.hidden", true)
				if was_hidden and perf.hidden:
					return
				if perf.hidden or is_instance_valid(cinematic) or not focused:
					game.rewards.inactive = 90.
				perf.reset()
				if not perf.hidden and was_hidden:
					resume_income()
				game.save()
		)
		var browser = JavaScriptBridge.get_interface("window")
		browser.addEventListener("pagehide", leave)
		browser.addEventListener("blur", leave)
		browser.document.addEventListener("visibilitychange", leave)


var suite = preload("res://scripts/session_suite.gd").new()
var perf = preload("res://scripts/performance.gd").new()
var pending
var batch_count = 0
var celebration = false
var critical = false
var timer = 0.
var lane = 0
var noise = 0.
var test_hits = 0
var countdown = 0.


func start(demo, clear = false, fresh = false):
	countdown_utc = 0.
	preload("res://scripts/animal.gd").compare_rc4 = false
	batch_count = 0
	test_hits = 0
	pending = null
	timer = 0.
	celebration = false
	critical = false

	if demo and game and not game.demo:
		normal_game = game
	game = Game.new(demo, fresh)
	if normal_game and not demo and not clear:
		game = normal_game
		normal_game = null
	elif clear:
		if OS.has_feature("web"):
			game.stamp = str(Game.Store.web(Game.Store.KEY)).left(64)
		game.save()
	else:
		game.restore()
	game.pets.refresh()
	mount()


func mount(first = false, scene = null):
	if world:
		world.process_mode = Node.PROCESS_MODE_DISABLED
		world.hide()
		world.cam.clear_current(false)
		world.queue_free()
		ui.stop_preview()
		ui.get_parent().process_mode = Node.PROCESS_MODE_DISABLED
		ui.get_parent().hide()
		ui.get_parent().queue_free()
	effects.clear()
	journal_taps = game.state.mine.hits if game.state.world == 1 else game.state.taps
	applied_tier = -1
	batch_count = 0
	pending = null
	test_hits = 0
	noise = 0
	autosave = 0
	if game.state.world == 1:
		world = scene if scene else load(Game.Evo.SCENES["1"]).instantiate()
		add_child(world)
		world.setup(game.state, first)
		var canvas = CanvasLayer.new()
		add_child(canvas)
		ui = preload("res://scripts/mine_ui.gd").new()
		canvas.add_child(ui)
		ui.game = game
		ui.controller = self
		ui.world = world
		ui.audio = audio
		ui.state = game.state
		ui.build()
		get_viewport().size_changed.connect(ui.layout)
		apply_settings()
		return
	world = preload("res://scripts/actors.gd").new()
	world.stage = game.state.stage
	world.rich = world.stage >= 7
	add_child(world)
	world.cam.make_current()
	world.setup(game.state.active)
	world.property_site(game.state)
	var layer = CanvasLayer.new()
	add_child(layer)
	ui = preload("res://scripts/ui.gd").new()
	layer.add_child(ui)
	ui.world = world
	ui.game = game
	ui.audio = audio
	ui.state = game.state
	ui.build()
	impact = preload("res://scripts/impact.gd").new()
	ui.effects_layer.add_child(impact)
	get_viewport().size_changed.connect(ui.layout)
	apply_settings()
	for i in 3:
		var l = ui.label(ui.effects_layer, "", 0, 0, 346, 68, 51, "ffffff", 11)
		l.pivot_offset = l.size * .5
		l.hide()
		effects.append({"l": l, "life": 0.})

	if not suite.running:
		if game.state.receipt:
			ui.open(15)
		elif game.state.away_secs:
			ui.open(16)


func set_team(ids):
	if not game.demo:
		return
	for i in ids:
		if not i in game.state.pets:
			game.state.pets.append(i)
	game.state.slots = 5
	game.pets.apply(ids)
	world.set_pets(ids)


func city(rich):
	stage_demo(7 if rich else 1)


func stage_demo(stage):
	if not game.demo:
		return
	game.state.stage = stage
	rebuild()


func rebuild():
	world.process_mode = Node.PROCESS_MODE_DISABLED
	world.hide()
	world.cam.clear_current(false)
	world.queue_free()
	applied_tier = -1
	world = preload("res://scripts/actors.gd").new()
	world.stage = game.state.stage
	world.rich = world.stage >= 7
	add_child(world)
	world.cam.make_current()
	world.setup(game.state.active)
	world.property_site(game.state)
	ui.world = world
	world.street.layout_flight(world, ui)
	apply_settings()
	ui.open(2)
	ui.refresh()


func advance(expected, skip):
	if not game.evolve(expected, skip):
		return
	rebuild()
	audio.play(4, game.state)
	if not skip:
		var transition = ui.box(ui, 0, 0, 1080, ui.size.y, "214376", 0)
		transition.mouse_filter = Control.MOUSE_FILTER_STOP
		ui.label(
			transition,
			game.face() + "  ·  " + game.current()[6 + int(game.state.en)],
			0,
			ui.size.y * .42,
			1080,
			150,
			51
		)
		(
			transition
			. create_tween()
			. tween_property(transition, "modulate:a", 0., .61)
			. finished
			. connect(transition.queue_free)
		)
		transition.gui_input.connect(
			func(ev):
				if ev is InputEventMouseButton and ev.pressed:
					transition.queue_free()
		)


func simulate(funded = false):
	if not game.demo:
		return
	var lang = game.state.en
	start(true, false, true)
	game.state.en = lang
	if lang:
		ui.build()
	if funded:
		game.earn(Game.N.new(5))
		ui.open(1)


func stress():
	if game.demo:
		ui.open(2)
		test_hits = 200
		countdown = -.25
		game.state.show_fps = true


func switch_mode():
	game.save()
	var language = game.state.en
	start(!game.demo)
	if game.demo and language:
		game.state.en = language
		ui.build()


func reset():
	start(game.demo, true)


func apply_settings():
	Engine.max_fps = int(game.state.fps)
	perf.reset()
	render_quality(game.state.quality)


var applied_tier = -1


func render_quality(tier):
	if applied_tier != tier:
		applied_tier = tier
		world.set_quality(tier)
		if game.state.world == 0:
			world.coat.set_shader_parameter("detail", .5 * tier)
			for mat in world.metals:
				mat.set_shader_parameter("detail", .5 * tier)
	get_viewport().msaa_3d = 0
	get_viewport().scaling_3d_scale = (
		game.state.scale3d * .01 if game.state.scale3d else [.65, .8, .90][tier]
	)


var countdown_utc = 0.
var focused = true


func _input(event):
	if (
		game
		and (
			event is InputEventMouseButton
			or event is InputEventScreenTouch
			or event is InputEventScreenDrag
			or event is InputEventKey
		)
	):
		game.rewards.inactive = 0.


func _notification(what):
	if (
		game
		and (
			what
			in [
				NOTIFICATION_APPLICATION_PAUSED,
				NOTIFICATION_APPLICATION_FOCUS_OUT,
				NOTIFICATION_WM_CLOSE_REQUEST
			]
		)
	):
		if focused and not perf.hidden:
			game.save()
		focused = false
	if what in [NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED]:
		if not focused and not perf.hidden:
			resume_income()
		focused = true
		perf.reset()


func resume_income():
	if not game:
		return
	if game.state.world == 1:
		game.mine_away(Time.get_unix_time_from_system())
		return
	if (
		not suite.running
		and not game.demo
		and game.state.has("last")
		and Time.get_unix_time_from_system() - game.state.last >= 30
	):
		game.pets.away(Time.get_unix_time_from_system())
		if game.state.away_secs and ui.page != 15:
			ui.open(16)


func _process(dt):
	if perf.hidden or is_instance_valid(cinematic) or not focused:
		return
	if suite.running:
		suite.tick(self)
	if countdown_utc > 0 and game.demo:
		countdown_utc = maxf(0, countdown_utc - dt)
		game.rewards.clock = (
			Time.get_unix_time_from_datetime_string("2030-01-07T00:00:00") - ceili(countdown_utc)
		)
	if game.state.world == 1:
		game.tick(dt)
		world.update(dt)
		perf.sample(self)
		noise -= dt
		autosave += dt
		if autosave >= 15:
			game.save()
			autosave = 0.
		ui.animate(dt)
		if (
			OS.has_feature("web")
			and game.state.mine.hits != journal_taps
			and Time.get_ticks_msec() >= journal_time
		):
			Game.Store.journal(game)
			journal_taps = game.state.mine.hits
			journal_time = Time.get_ticks_msec() + 330
		return
	if focused:
		game.rewards.ensure()
		game.rewards.activity(dt)
	game.tick(dt)
	if (
		OS.has_feature("web")
		and not game.demo
		and game.state.taps != journal_taps
		and Time.get_ticks_msec() >= journal_time
	):
		Game.Store.journal(game)
		journal_taps = game.state.taps
		journal_time = Time.get_ticks_msec() + 330
	autosave += dt
	if autosave >= 15:
		game.save()
		autosave = 0
	perf.sample(self)
	noise -= dt
	elapsed += dt
	if elapsed > .098:
		elapsed = 0.
		ui.refresh()
	ui.animate(dt)
	if test_hits > 0 and game.demo and ui.page < 0:
		countdown += dt
		while countdown >= .05 and test_hits > 0:
			countdown -= .05
			test_hits -= 1
			strike(0.)
	timer -= dt
	if batch_count > 0 and timer <= 0:
		show_sum()
	for a in effects:
		if a.life <= 0:
			continue
		a.life -= dt
		a.l.visible = a.life > 0
		a.l.modulate.a = clampf(a.life * 9, 0, 1)
		a.l.position.y -= dt * 28


func show_sum():
	var item = effects[lane]
	var amount = (
		("100! +" if celebration else "+")
		+ pending.fmt()
		+ (" ×%d" % batch_count if batch_count > 1 else "")
	)
	item.l.position = Vector2([9, 725, 367][lane], size_y(lane))
	item.l.add_theme_color_override("font_color", Color.GOLD if critical else Color.WHITE)
	ui.fit(item.l, amount, 54)
	item.l.show()
	item.life = .42
	item.l.modulate.a = 1.
	lane = (lane + 1) % 3
	pending = null
	batch_count = 0
	celebration = false
	critical = false


func size_y(i):
	var y = world.cam.unproject_position(world.coin.position).y - ui.position.y
	return maxf(ui.combo.get_rect().end.y + 30, y - 325) if i == 2 else maxf(546, y - 208)


func _unhandled_input(ev):
	if (
		is_instance_valid(cinematic)
		or suite.running
		or not ui
		or ui.page >= 0
		or is_instance_valid(ui.backdrop)
	):
		return
	if ev is InputEventMouseButton:
		if ev.device == -1 or ev.button_index != 1:
			return
	elif not ev is InputEventScreenTouch:
		return
	if not ev.pressed:
		return
	var pos = ev.position
	if game.state.world == 1:
		var point = world.contact(pos)
		if absf(point.x) < 3.15 and absf(point.y) < 2.66:
			dig(point)
		return
	var center = world.cam.unproject_position(world.coin.position)
	var d = (pos - center) / 1080.
	if (absf(d.x) > .37 or absf(d.y) > .20) if world.stage >= 9 else d.length() > .23:
		for p in world.pets:
			if pos.distance_to(world.cam.unproject_position(p.position)) < 116:
				audio.play(6, game.state)
				ui.select_pet(p.id)
				return
		return
	strike(d.x)


func strike(x):
	var v = game.hit()
	world.react(x * (1.55 if game.crit else 1.), game.crit)
	if noise <= 0:
		noise = .047
		audio.play(7 if world.stage >= 9 else 3 if game.crit else 0, game.state)
		if game.state.vibrate and OS.has_feature("mobile"):
			Input.vibrate_handheld(12)
	if not game.state.fx:
		return
	if batch_count == 0:
		timer = .14
	batch_count += 1
	pending = pending.add(v) if pending else v
	celebration = celebration or game.milestone
	critical = critical or game.crit
	var center = world.cam.unproject_position(world.coin.position)
	impact.premium = world.rich
	impact.burst(
		center - ui.position,
		game.crit,
		world.quality,
		game.state.few or batch_count > 2 or not world.rich
	)


func business_demo(i):
	if not game.demo or i < 0 or i > 4:
		return
	simulate()
	var s = game.state
	s.level = [4, 5, 5, 100, 100][i]
	s.xp = Game.P.need(4) - 1 if i == 0 else 0
	s.coffee_seen = i != 0
	s.cat_notice = true
	s.tutorial = true
	game.money = Game.N.new([3000, 3000, 10000, 1e11, 1e12][i])
	if i >= 2:
		for j in 1 if i == 2 else 10:
			s.last_site = Game.C.BUSINESS[j][0]
			s.businesses[s.last_site] = [0, 0, 9, 1, 25][i]
	s.stage = 7 if i >= 3 else 1
	ui.shown_level = s.level
	rebuild()
	if i in [1, 2]:
		ui.empire.show(0)
	elif i >= 3:
		ui.empire.overview()


func interface_demo():
	if not game.demo:
		return
	business_demo(4)
	ui.hide_panel()
	set_team([0, 3, 4, 1, 30])
	ui.balance.mouse_filter = Control.MOUSE_FILTER_STOP
	ui.balance.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ui.balance.gui_input.connect(
		func(event):
			if (
				event is InputEventMouseButton
				and event.button_index == MOUSE_BUTTON_LEFT
				and not event.pressed
				and ui.page < 0
			):
				interface_step((game.state.stage - 8) % 7)
	)
	interface_step(3)


func interface_step(i):
	if not game.demo:
		return
	game.money = Game.N.new(
		[99.99, 100.01, 888.88, 962.98, 18.46, 111.11, 999.99][i], [1, 2, 4, 3, 3, 5, 11][i]
	)
	game.state.last_site = Game.C.BUSINESS[i][0]
	stage_demo(9 + i)


var cinematic


func celebrate_birth():
	ui.hide_panel()
	ui.page = -1
	ui.hide()
	test_hits = 0
	batch_count = 0
	timer = 0.
	pending = null
	critical = false
	celebration = false
	for a in effects:
		a.life = 0
		a.l.hide()
	cinematic = preload("res://scripts/portal_film.gd").new()
	ui.get_parent().add_child(cinematic)
	cinematic.begin(self)


func dig(point):
	if game.read_only:
		ui.save_warning()
		return
	var result = Game.Mine.hit(game, randf())
	world.strike(point, result[2] > 0)
	ui.hit(result)
	if result[2] and OS.has_feature("web") and not game.demo:
		# Commit the split and its bonus together, even inside a burst.
		Game.Store.journal(game)
		journal_taps = game.state.mine.hits
		journal_time = Time.get_ticks_msec() + 330
	if noise <= 0. or result[2] > 0:
		noise = .061
		audio.play(16 if result[2] else 17 if game.state.stage >= 3 else 15, game.state)
		if game.state.vibrate and OS.has_feature("mobile"):
			Input.vibrate_handheld(22 if result[2] else 8)


func portal_to(index):
	if game.state.world == index or not Game.Evo.can_visit(game.state, index):
		return
	if game.state.away_secs:
		ui.open(16)
		return
	if game.state.receipt:
		ui.open(15)
		return
	var path = Game.Evo.SCENES[str(index)]
	var packed = load(path)
	if not packed:
		ui.save_warning()
		return
	var first = index == 1 and not game.state.worlds.has("1")
	var instance = packed.instantiate() if index == 1 else null
	if index == 1 and (not instance or not instance.has_method("setup")):
		if instance:
			instance.free()
		ui.save_warning()
		return
	if not game.transition(index):
		if instance:
			instance.free()
		ui.save_warning()
		return
	mount(first, instance)
	if not first and not game.state.few:
		var cover = ui.place(
			ui,
			ColorRect.new(),
			-ui.position.x,
			-ui.position.y,
			get_viewport().get_visible_rect().size.x,
			get_viewport().get_visible_rect().size.y
		)
		cover.color = Color("202945")
		cover.create_tween().tween_property(cover, "modulate:a", 0., .39).finished.connect(
			cover.queue_free
		)


func mine_demo():
	if not game.demo:
		return
	var s = game.state
	if s.world == 1:
		ui.open(9)
		return
	if not Game.Evo.unlocked(s, 1):
		s.cycles["0"] = 1
		Game.Evo.normalize(s)
		s.energy = 5
	s.tutorial = true
	s.worlds.erase("1")
	portal_to(1)
