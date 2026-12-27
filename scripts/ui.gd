extends Control
const F = preload("res://assets/Nunito.ttf")
const INK = "10244e"
const WHITE = "ffffff"
const BLUE = "198cff"
var game
var state
var audio
var world
var balance
var tap
var rate
var meter
var bar
var upgrade
var combo
var popup
var page = -1
var footer
var fog = []
var tween


func tr2(ru, en):
	return en if state.en else ru


func title(i):
	return tr2(
		[
			"Магазин",
			"Питомцы",
			"Главная",
			"Рост",
			"Меню",
			"Подарок",
			"Карта миров",
			"Настройки",
			"Профиль",
			"Сброс",
			"Удалить всё?"
		],
		[
			"Shop",
			"Pets",
			"Home",
			"Growth",
			"Menu",
			"Gift",
			"World map",
			"Settings",
			"Profile",
			"Reset",
			"Delete all?"
		]
	)[i]


func place(parent, o, x, y, w, h):
	parent.add_child(o)
	o.position = Vector2(x, y)
	o.size = Vector2(w, h)
	o.mouse_filter = MOUSE_FILTER_IGNORE
	return o


func style(c, r, b = 0, shadow = 0):
	var s = StyleBoxFlat.new()
	s.bg_color = Color(c)
	s.set_corner_radius_all(r)
	s.set_border_width_all(b)
	s.border_color = Color.WHITE
	s.shadow_color = Color(c).darkened(.39)
	s.shadow_size = 4 if shadow else 0
	s.shadow_offset = Vector2(0, shadow)
	return s


func box(p, x, y, w, h, c, r, b = 0, d = 0):
	var o = place(p, Panel.new(), x, y, w, h)
	o.add_theme_stylebox_override("panel", style(c, r, b, d))
	return o


func label(p, s, x, y, w, h, sz, c = WHITE, stroke = 0):
	var l = place(p, Label.new(), x, y, w, h)
	l.text = s
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", F)
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", Color(c))
	l.add_theme_color_override("font_outline_color", Color(INK))
	l.add_theme_constant_override("outline_size", stroke)
	if stroke:
		l.add_theme_color_override("font_shadow_color", Color(INK))
		l.add_theme_constant_override("shadow_offset_y", int(stroke * .45))
		l.add_theme_constant_override("shadow_outline_size", stroke)
	l.clip_text = true
	return l


func button(p, x, y, w, h, c, cb, r = 48, b = 0, d = 9):
	var o = box(p, x, y, w, h, c, r, b, d)
	o.pivot_offset = o.size * .5
	o.mouse_filter = MOUSE_FILTER_STOP
	o.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	o.gui_input.connect(
		func(ev):
			if ev is InputEventMouseButton and ev.button_index == 1 and ev.pressed:
				var t = o.create_tween()
				o.scale = Vector2.ONE * .92
				t.tween_property(o, "scale", Vector2.ONE, .14).set_trans(Tween.TRANS_BACK)
				audio.play(1, state)
				cb.call()
	)
	return o


func icon(p, i, x, y, w):
	var tex = TextureRect.new()
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.texture = load("res://assets/icon%d.svg" % i)
	place(p, tex, x, y, w, w)


func build():
	for n in get_children():
		remove_child(n)
		n.queue_free()
	mouse_filter = MOUSE_FILTER_IGNORE
	var avatar = button(self, 22, 22, 171, 171, "ffd529", open.bind(8), 90, 10)
	icon(avatar, 8, 12, 10, 147)
	label(avatar, "1", 50, 130, 70, 53, 43, WHITE, 14)
	icon(button(self, 926, 21, 128, 128, INK, open.bind(7), 65, 8), 7, 22, 22, 84)
	label(self, "EVO", 294, 0, 259, 120, 105, WHITE, 23)
	label(self, "TAP", 527, 0, 253, 120, 105, "ffda14", 23)
	balance = label(self, "", 85, 101, 910, 184, 158, WHITE, 24)
	tap = label(box(self, 204, 302, 360, 73, INK, 42), "", 0, 0, 360, 73, 42)
	rate = label(box(self, 584, 302, 298, 73, INK, 42), "", 0, 0, 298, 73, 42)
	for i in 2:
		icon(
			button(
				self, 21 + 884 * i, 331, 155, 155, ["ffd324", "944dff"][i], open.bind(5 + i), 45, 10
			),
			5 + i,
			15,
			14,
			125
		)
	combo = label(self, "", 250, 0, 580, 80, 54, "ffed39", 15)
	footer = place(self, Control.new(), 0, 0, 1080, 505)
	var track = box(footer, 119, 5, 842, 101, INK, 51, 5)
	box(track, 16, 15, 810, 71, "253f78", 37)
	bar = box(track, 16, 15, 1, 71, "35fba7", 37)
	meter = label(track, "", 0, 0, 842, 101, 55, WHITE, 14)
	var buy = button(footer, 102, 136, 876, 136, "9af41c", purchase.bind(0), 64, 4, 19)
	upgrade = label(buy, "", 0, 0, 876, 136, 65, WHITE, 17)
	box(footer, 9, 319, 1062, 170, "fffaf4", 58, 5, 10)
	for i in 5:
		var home = i == 2
		var btn = button(
			footer,
			15 + i * 211,
			292 if home else 329,
			206,
			191 if home else 144,
			BLUE if home else "fffaf4",
			open.bind(i),
			95 if home else 46,
			5 if home else 0,
			7 if home else 0
		)
		icon(btn, i, 46 if home else 52, 8 if home else 0, 117 if home else 101)
		label(
			btn,
			title(i),
			0,
			116 if home else 93,
			206,
			50,
			37,
			WHITE if home else INK,
			9 if home else 0
		)
	layout()
	refresh()


func layout():
	var v = get_viewport_rect().size
	var inset = Vector2.ZERO
	if OS.has_feature("mobile") and not OS.has_feature("web"):
		var safe = DisplayServer.get_display_safe_area()
		var window = DisplayServer.window_get_size()
		if safe.size.y > 0:
			inset = Vector2(safe.position.y, maxi(0, window.y - safe.end.y)) * v.y / window.y
	position.y = inset.x
	v.y -= inset.x + inset.y
	position.x = (v.x - 1080) / 2
	size = Vector2(1080, v.y)
	footer.position.y = v.y - 505
	combo.position.y = v.y * .5 - 485
	if popup:
		popup.position.y = (v.y - popup.size.y) * .5


func fit(l, s, sz):
	l.text = s
	l.add_theme_font_size_override(
		"font_size",
		mini(sz, int((l.size.x - 36) * sz / maxf(1, F.get_string_size(s, 0, -1, sz).x)))
	)


func refresh():
	fit(balance, game.money.fmt(), 158)
	fit(tap, "+" + game.tap().fmt() + tr2(" за тап", " / tap"), 43)
	fit(rate, "+" + game.passive().fmt() + tr2("/с", "/s"), 43)
	var cost = game.price(0)
	fit(upgrade, tr2("Улучшить тап   ", "Upgrade tap   ") + cost.fmt(), 66)
	upgrade.get_parent().modulate = (
		Color.WHITE if game.money.cmp(cost) >= 0 else Color(.77, .85, .85)
	)
	meter.text = tr2("Эволюция ", "Evolution ") + str(floori(game.progress() * 100)) + "%"
	combo.text = (
		("×" + str(game.combo()) + "   •   " + str(game.streak)) if game.streak >= 10 else ""
	)


func animate(dt):
	bar.size.x = lerpf(bar.size.x, 810 * game.progress(), minf(1, dt * 9))
	bar.visible = bar.size.x > 1
	for n in fog:
		n.position.x += dt * 28 * sin(Time.get_ticks_msec() * .002 + n.position.y)


func purchase(i):
	if game.buy(i):
		audio.play(2, state)
		world.react()
		refresh()
		if page == 0:
			open(0)
		else:
			flash(tr2("Тап улучшен!", "Tap upgraded!"))
	else:
		flash(tr2("Недостаточно средств", "Need more coins"))


var notice


func flash(s):
	if is_instance_valid(notice):
		notice.queue_free()
	notice = label(self, s, 40, size.y * .5, 1000, 90, 54, "ffef49", 13)
	var t = notice.create_tween()
	t.tween_property(notice, "position:y", notice.position.y - 130, .7)
	t.tween_callback(notice.queue_free)


var row_y


func row(s, cb = Callable(), c = BLUE):
	var item
	if cb.is_valid():
		item = button(popup, 55, row_y, 790, 106, c, cb, 41, 0, 6)
	else:
		item = box(popup, 55, row_y, 790, 106, "e1f4ff", 40)
	fit(label(item, "", 0, 0, 790, 106, 47, WHITE if cb.is_valid() else INK), s, 47)
	row_y += 128
	return item


func open(i):
	fog.clear()
	if popup:
		popup.queue_free()
		popup = null
	page = i
	if i == 2:
		page = -1
		world.react()
		return
	audio.play(5, state)
	popup = box(
		self,
		90,
		0,
		900,
		[1010, 260 + 256 * state.active.size(), 0, 880, 1020, 760, 930, 1250, 1020, 435, 435][i],
		"fffafa",
		68,
		10,
		14
	)
	layout()
	popup.mouse_filter = MOUSE_FILTER_STOP
	label(popup, title(i), 40, 24, 710, 112, 74, INK)
	label(button(popup, 756, 34, 101, 94, "ff5061", open.bind(2)), "×", 0, -3, 101, 94, 71)
	row_y = 172
	match i:
		0:
			var names = tr2(
				["Сила нажатия", "Автокликер", "Копилка", "Критический удар", "Усилитель дохода"],
				["Tap power", "Auto tap", "Piggy bank", "Critical hit", "Income boost"]
			)
			for j in 5:
				row(
					names[j] + "  ·  " + str(int(state.levels[j])) + "     " + game.price(j).fmt(),
					purchase.bind(j)
				)
			row(tr2("Баланс  ", "Balance  ") + game.money.fmt())
		1:
			for j in state.active:
				row(
					(
						tr2(["Рыжик", "Плюша", "Чип"], ["Ginger", "Fluffy", "Chip"])[int(j)]
						+ tr2("  ·  Ур. 1  ·  Обычный", "  ·  Lv. 1  ·  Common")
					)
				)
				row("+" + game.N.new(game.R.PET[int(j)]).fmt() + tr2("/с", "/s"))
		3:
			row(tr2("Империя денег  ·  Этап 1", "Money Empire  ·  Stage 1"))
			row(meter.text)
			row(tr2("Всего  ", "Total  ") + game.total.fmt())
			row(tr2("Далее  ·  5 копеек в обновлении", "Next  ·  5 kopecks in a future update"))
			row(title(0), open.bind(0))
		4, 8:
			row("EVOTAP   v0.1.0")
			row(tr2("Каждый клик меняет мир.", "Every tap changes the world."))
			row(tr2("Нажатия  ", "Taps  ") + str(int(state.taps)))
			row(tr2("Заработано  ", "Earned  ") + game.total.fmt())
			row(title(7), open.bind(7))
			row(
				tr2(
					"Обычная игра" if game.demo else "Деморежим",
					"Normal game" if game.demo else "Demo"
				),
				get_parent().get_parent().switch_mode
			)
		5:
			icon(popup, 5, 305, 157, 290)
			row_y = 455
			row(tr2("Ежедневный подарок", "Daily reward"))
			row("+" + game.N.new(game.R.DAILY).fmt(), claim, "20bf75")
		6:
			row(
				(
					tr2("Империя денег", "Money Empire")
					+ "  ·  "
					+ str(game.R.world_percent(state.stage, game.progress()))
					+ "%"
				),
				open.bind(2)
			)
			var panel = box(popup, 55, row_y, 790, 520, "594595", 60)
			for j in 14:
				fog.append(
					box(panel, 70 + (j * 131) % 435, 10 + (j * 61) % 290, 224, 210, "e9deff44", 110)
				)
			label(panel, "?", 80, 0, 630, 400, 270, WHITE, 32)
			label(panel, tr2("Неизвестный мир", "Unknown world"), 0, 387, 790, 100, 55, WHITE, 12)
			box(panel, 494, 223, 86, 98, "ffffff00", 42, 12)
			box(panel, 479, 268, 116, 88, "ffc63a", 20, 5, 7)
			box(panel, 529, 286, 17, 45, INK, 9)
		7:
			var keys = ["volume", "fx", "vibrate", "quality", "fps", "en", "few"]
			var names = tr2(
				["Громкость", "Эффекты", "Вибрация", "Графика", "FPS", "Язык", "Меньше частиц"],
				["Volume", "Effects", "Vibration", "Quality", "FPS", "Language", "Fewer particles"]
			)
			var on = tr2(["Нет", "Да"], ["Off", "On"])
			var values = [
				str(int(state.volume)) + "%",
				on[int(state.fx)],
				on[int(state.vibrate)],
				tr2(["Низкая", "Средняя", "Высокая"], ["Low", "Medium", "High"])[int(
					state.quality
				)],
				str(int(state.fps)),
				tr2("Русский", "English"),
				on[int(state.few)]
			]
			for j in keys.size():
				row(names[j] + "   ·   " + values[j], change.bind(keys[j]))
			row(title(9), open.bind(9), "f34e56")
		9:
			row(tr2("Сбросить прогресс?", "Reset progress?"), open.bind(10), "f34e56")
		10:
			row(tr2("Да, удалить", "Yes, delete"), get_parent().get_parent().reset, "f34e56")


func claim():
	if game.gift():
		open(2)
		audio.play(4, state)
		flash("+" + game.N.new(game.R.DAILY).fmt())
	else:
		flash(tr2("Уже получено", "Already claimed"))


func change(k):
	match k:
		"volume":
			state.volume = (int(state.volume) + 20) % 120
		"quality":
			state.quality = (int(state.quality) + 1) % 3
		"fps":
			state.fps = 90 - int(state.fps)
		_:
			state[k] = !state[k]
	game.save()
	get_parent().get_parent().apply_settings()
	if k == "en":
		popup = null
		build()
	open(7)
