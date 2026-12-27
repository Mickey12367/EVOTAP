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
var leave


func _ready():
	audio = preload("res://scripts/audio.gd").new()
	add_child(audio)
	start("--demo" in OS.get_cmdline_user_args())
	if OS.has_feature("web"):
		leave = JavaScriptBridge.create_callback(func(_args): game.save())
		JavaScriptBridge.get_interface("window").addEventListener("pagehide", leave)


func start(demo, clear = false):
	if world:
		world.queue_free()
		ui.get_parent().queue_free()
	effects.clear()
	game = Game.new(demo)
	if clear:
		game.save()
	else:
		game.restore()
	world = preload("res://scripts/actors.gd").new()
	add_child(world)
	world.setup(demo, game.state.active)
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
	for i in 10:
		var l = ui.label(ui.effects_layer, "", 0, 0, 540, 119, 78, "ffffff", 17)
		l.pivot_offset = l.size * .5
		l.hide()
		var bits = []
		for j in 4:
			bits.append(ui.icon(l, 16, 0, 0, 45))
		effects.append({"l": l, "bits": bits, "life": 0., "v": null})


func switch_mode():
	game.save()
	start(!game.demo)


func reset():
	start(game.demo, true)


func apply_settings():
	Engine.max_fps = int(game.state.fps)
	world.set_quality(game.state.quality)
	for mat in world.metals:
		mat.set_shader_parameter("detail", .5 * game.state.quality)
	get_viewport().msaa_3d = [0, 1, 2][int(game.state.quality)]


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
		game.save()


func _process(dt):
	game.tick(dt)
	autosave += dt
	if autosave >= 15:
		game.save()
		autosave = 0
	elapsed += dt
	if elapsed > .12:
		elapsed = 0
		ui.refresh()
	ui.animate(dt)
	for a in effects:
		if a.life <= 0:
			continue
		a.life -= dt
		var t = 1 - a.life / .72
		a.l.visible = t < 1
		a.l.modulate.a = minf(1, 3 - 3 * t)
		a.l.position += Vector2(a.dx, -288) * dt
		a.l.scale = Vector2.ONE * minf(1, .54 + t * 5)
		for j in 4:
			a.bits[j].position = Vector2(
				260 + (j - 1.5) * 173 * t, 202 + 520 * t * t - (230 + j * 41) * t
			)


func _unhandled_input(ev):
	if not ui or ui.page >= 0 or is_instance_valid(ui.backdrop):
		return
	if ev is InputEventMouseButton:
		if ev.device == -1 or ev.button_index != 1:
			return
	elif not ev is InputEventScreenTouch:
		return
	if not ev.pressed:
		return
	var pos = ev.position
	var center = world.cam.unproject_position(world.coin.position)
	var d = (pos - center) / 1080.
	if d.length() > .23:
		for p in world.pets:
			if pos.distance_to(world.cam.unproject_position(p.position)) < 116:
				audio.play(6, game.state)
				world.react()
				ui.open(1)
				return
		return
	var v = game.hit()
	world.react(d.x * (1.55 if game.crit else 1.), game.crit)
	ui.refresh()
	audio.play(3 if game.crit else 0, game.state)
	if game.state.vibrate and OS.has_feature("mobile"):
		Input.vibrate_handheld(12)
	if not game.state.fx:
		return
	impact.burst(center - ui.position, game.crit, game.state.quality, game.state.few)
	var a = effects[0]
	for item in effects:
		if item.life <= 0:
			a = item
			break
		if item.life < a.life:
			a = item
	a.v = v if a.life <= 0 else a.v.add(v)
	a.l.position = Vector2(
		clampf(pos.x - ui.position.x - 270, 0, 540), center.y - ui.position.y - 292
	)
	a.l.show()
	a.l.add_theme_color_override("font_color", Color.GOLD if game.crit else Color.WHITE)
	ui.fit(a.l, "+" + a.v.fmt(), 101 if game.crit else 78)
	a.life = .72
	a.dx = randf_range(-63, 63)
	for j in 4:
		a.bits[j].visible = (
			j
			< (
				1
				if game.state.few or game.state.quality == 0
				else 4 if game.crit or game.state.quality == 2 else 3
			)
		)
