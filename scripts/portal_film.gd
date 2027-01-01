extends Control
const Atlas = preload("res://scripts/atlas.gd")
const E = preload("res://scripts/evolution.gd")
var m
var u
var timer = 0.
var brief = false
var reduced = false
var length_sec = 7.
var mat
var surface
var motes
var panel
var treasure
var next
var visit
var skip
var heading
var landscape
var card
var medal
var latch
var caption
var footer
var rebuilt = false
var first = true
var finished = false
var progress = 0.
var view_start = 10.


func begin(controller):
	m = controller
	u = m.ui
	var s = u.state
	first = s.rebirths == 1
	reduced = s.few or not s.fx
	brief = reduced or not first
	length_sec = 1.6 if brief else 7.
	mouse_filter = MOUSE_FILTER_STOP
	view_start = m.world.cam.size
	surface = u.place(self, ColorRect.new(), 0, 0, 1, 1)
	mat = ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/vortex.gdshader")
	surface.material = mat
	motes = u.place(self, Control.new(), 0, 0, 1080, 1920)
	motes.draw.connect(stars)
	panel = u.place(self, Control.new(), 0, 0, 1080, 1390)
	heading = u.text_at(
		panel,
		60,
		8,
		960,
		103,
		63,
		u.tr2("Открыт новый мир", "World unlocked") if first else u.tr2("Перерождение", "Rebirth"),
		"fff1c7"
	)
	card = u.place(panel, Control.new(), 119, 156, 842, 462)
	landscape = Atlas.art(u, card, 0, 0, first, false)
	if first:
		medal = u.box(card, 365, 76, 112, 112, "221851", 56, 3)
		latch = u.place(medal, Control.new(), 0, 0, 112, 112)
		latch.draw.connect(draw_lock)
		u.box(medal, 25, 48, 62, 47, "ffd254", 10)
		u.box(medal, 50, 59, 12, 22, "68346a", 6)
	caption = u.place(card, Control.new(), 0, 0, 842, 462)
	u.text_at(
		caption,
		18,
		311,
		806,
		78,
		56,
		(
			u.tr2("Эпоха металлов", "Age of Metals")
			if first
			else u.tr2("Империя денег", "Money Empire")
		),
		"fff5dc"
	)
	u.text_at(
		caption,
		18,
		388,
		806,
		52,
		39,
		(
			u.tr2("Карьер открыт для добычи", "Quarry ready for mining")
			if first
			else u.tr2("Забег №", "Run #") + str(int(s.rebirths) + 1)
		),
		"e8d7ff"
	)
	treasure = u.place(panel, Control.new(), 50, 662, 980, 388)
	u.text_at(treasure, 0, 0, 980, 75, 47, u.tr2("Бонус перерождений", "Rebirth bonus"), "d0c4ff")
	u.text_at(treasure, 0, 70, 980, 157, 127, u.combo_number(E.multiplier(s.rebirths)), "ffdf88")
	Atlas.gem(u, treasure, 169, 244, 125)
	u.text_at(
		treasure,
		308,
		242,
		543,
		118,
		54,
		"+%d " % E.grant(s.rebirths) + u.tr2("энергии", "energy"),
		"f4eaff"
	)
	if first:
		visit = (
			u
			. action(panel, 128, 1051, 824, 133, u.tr2("В карьер", "Enter quarry"), enter, u.MINT)
			. get_parent()
		)
		next = (
			u
			. action(
				panel,
				128,
				1200,
				824,
				123,
				u.tr2("Остаться в городе", "Stay in town"),
				finish,
				u.BLUE
			)
			. get_parent()
		)
	else:
		next = (
			u
			. action(
				panel,
				128,
				1122,
				824,
				152,
				u.tr2("Продолжить с 1 копейки", "Continue with 1 kopek"),
				finish,
				u.MINT
			)
			. get_parent()
		)
	footer = u.text_at(
		panel,
		95,
		1333,
		890,
		69,
		40,
		u.tr2("Империя денег · баланс ", "Money Empire · balance ") + u.game.money.fmt(s.en),
		"dcd6ff"
	)
	skip = (
		u.action(self, 0, 0, 337, 132, u.tr2("Пропустить", "Skip"), complete, "493679").get_parent()
	)
	resize()
	get_viewport().size_changed.connect(resize)
	render(0.)


func resize():
	size = get_viewport_rect().size
	surface.size = size
	mat.set_shader_parameter("viewport", size)
	motes.position = size * .5 - Vector2(540, 960)
	panel.position = Vector2((size.x - 1080) * .5, (size.y - 1390) * .5)
	skip.position = Vector2(panel.position.x + 710, u.position.y + 26)


func draw_lock():
	var t = smoothstep(.57, .646, progress)
	var center = Vector2(56 - 24 * t, 43 - 11 * t)
	latch.draw_arc(center, 20, PI, TAU, 24, Color("ffe7bb"), 9, true)
	for j in [-1, 1]:
		var at = center + Vector2(20 * j, 0)
		latch.draw_line(at, at + Vector2(0, 20 if j > 0 else 10), Color("ffe7bb"), 9, true)


func stars():
	if reduced:
		return
	var center = Vector2(540, 919)
	var a = smoothstep(.06, .32, progress)
	var b = smoothstep(.32, .54, progress)
	for i in 92 if u.state.quality > 0 else 40:
		var k = fmod(i * .618034, 1.)
		var h = fmod(i * .79133, 1.)
		var phase = k * TAU + progress * (4. + h * 2.)
		var dir = Vector2.from_angle(phase)
		var radius = lerpf(910. + h * 400., 347. + h * 82., a) + b * (400. + h * 580.)
		var at = center + dir * radius
		var tint = (
			Color("89eaff") if i % 3 == 0 else Color("fff3bc") if i % 4 == 0 else Color("e1bbff")
		)
		tint.a = a * (1. - b * .55)
		motes.draw_circle(at, 3. + h * 5., tint)
		var tip = at + dir.orthogonal() * (h * 35. + 2.) * (1. - b)
		motes.draw_line(at, tip, tint, 2. + 3. * h, true)


func _process(dt):
	if m.perf.hidden:
		return
	timer += dt
	render(minf(1., timer / length_sec))


func render(p):
	progress = p
	var zoom = smoothstep(.11, .54, p)
	var strength = smoothstep(.14, .36, p) * (1. - smoothstep(.43, .58, p))
	mat.set_shader_parameter("intensity", 0. if reduced else strength)
	mat.set_shader_parameter("time", timer)
	mat.set_shader_parameter("dark", smoothstep(0., .52, p))
	if not rebuilt and p >= .53:
		rebuilt = true
		m.rebuild()
		m.world.hide()
		m.world.set_process(false)
	elif not rebuilt and not reduced:
		m.world.cam.size = view_start * (1. - .41 * zoom)
		for material in m.world.metals:
			material.set_shader_parameter("ascend", smoothstep(0., .26, p))
	panel.modulate.a = smoothstep(.48, .62, p)
	card.position.y = 156 if reduced else lerpf(260., 156., smoothstep(.45, .7, p))
	heading.modulate.a = smoothstep(.62, .75, p)
	caption.modulate.a = smoothstep(.645, .74, p) if first else 1.
	footer.modulate.a = smoothstep(.87, .98, p)
	landscape.set_shader_parameter("reveal", smoothstep(.6, .81, p))
	if first:
		medal.modulate.a = 1. - smoothstep(.62, .69, p)
		latch.queue_redraw()
	treasure.modulate.a = smoothstep(.72, .88, p)
	next.visible = p >= 1.
	if first:
		visit.visible = next.visible
	skip.visible = p < 1.
	motes.queue_redraw()
	if p >= 1.:
		set_process(false)
		landscape.set_shader_parameter("moving", false)
		u.audio.play(4, u.state)


func complete():
	if is_processing():
		render(1.)


func finish():
	if finished or not rebuilt or progress < 1:
		return
	finished = true
	m.cinematic = null
	m.world.show()
	m.world.set_process(true)
	u.show()
	u.open(2)
	u.refresh()
	if m.game.state.away_secs > 0:
		u.open(16)
	queue_free()


func enter():
	if finished or progress < 1:
		return
	finish()
	m.portal_to(1)
