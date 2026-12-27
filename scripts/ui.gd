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
var portal
var backdrop
var shop_lines = []
var shop_balance
var rarity_badges = []
var volume
var effects_layer
var close_animation
var selected = []
var map_title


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
	return place(p, tex, x, y, w, w)


func build():
	selected.clear()
	for n in get_children():
		if n == effects_layer:
			continue
		remove_child(n)
		n.queue_free()
	mouse_filter = MOUSE_FILTER_IGNORE
	var avatar = button(self, 22, 22, 171, 171, "ffd529", open.bind(8), 90, 10)
	icon(avatar, 8, 12, 10, 147)
	label(box(avatar, 52, 134, 67, 48, INK, 23, 4), str(int(state.stage)), 0, -1, 67, 48, 34)
	icon(button(self, 926, 21, 128, 128, INK, open.bind(7), 65, 8), 7, 22, 22, 84)
	label(self, "EVO", 294, 0, 259, 120, 105, WHITE, 23)
	for side in [-1, 1]:
		for j in 2:
			var ray = box(self, 519 + side * (265 - j * 8), 67 - 29 * j, 39, 13, "ffda16", 7, 1, 3)
			ray.pivot_offset = ray.size * .5
			ray.rotation = -side * (.04 + j * .58)
	label(self, "TAP", 527, 0, 253, 120, 105, "ffda14", 23)
	balance = label(self, "", 85, 101, 910, 184, 158, WHITE, 24)
	tap = label(box(self, 204, 302, 360, 73, INK, 42), "", 0, 0, 360, 73, 42)
	rate = label(box(self, 584, 302, 298, 73, INK, 42), "", 0, 0, 298, 73, 42)
	for i in 2:
		var pict = icon(
			button(
				self, 21 + 884 * i, 331, 155, 155, ["ffd324", "944dff"][i], open.bind(5 + i), 45, 10
			),
			5 + i,
			15,
			14,
			125
		)
		if i == 1:
			portal = pict
			portal.pivot_offset = portal.size * .5
	combo = label(self, "", 250, 0, 580, 80, 54, "ffed39", 15)
	footer = place(self, Control.new(), 0, 0, 1080, 505)
	var track = box(footer, 119, 5, 842, 101, INK, 51, 5)
	box(track, 16, 15, 810, 71, "253f78", 37)
	bar = box(track, 16, 15, 1, 71, "35fba7", 37)
	meter = label(track, "", 0, 0, 842, 101, 55, WHITE, 14)
	var buy = button(footer, 102, 136, 876, 136, "9af41c", purchase.bind(0), 64, 4, 19)
	box(buy, 52, 8, 772, 7, "e3ff7e", 4)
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
		selected.append(btn)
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
	effects_layer = (
		place(self, Control.new(), 0, 0, 1080, 1920) if not effects_layer else effects_layer
	)
	move_child(effects_layer, -1)
	layout()
	refresh()


func layout():
	var v = get_viewport_rect().size
	var inset = Vector2.ZERO
	if OS.has_feature("web"):
		# Safari normally excludes the notch. Fullscreen/PWA additionally exposes safe-area insets.
		var css = (
			JavaScriptBridge
			. eval(
				"""(function(){
			const el=document.createElement('div');
			el.style.cssText='padding-top:env(safe-area-inset-top);padding-bottom:env(safe-area-inset-bottom)';
			document.body.appendChild(el);
			const style=getComputedStyle(el);
			const result=[parseFloat(style.paddingTop)||0,parseFloat(style.paddingBottom)||0,window.innerHeight];
			el.remove();return JSON.stringify(result);
		})()"""
			)
		)
		if css:
			var bounds = JSON.parse_string(css)
			inset = Vector2(bounds[0], bounds[1]) * v.y / maxf(1, bounds[2])
	elif OS.has_feature("mobile"):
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
	if is_instance_valid(backdrop):
		backdrop.position = -position
		backdrop.size = get_viewport_rect().size
	if is_instance_valid(popup):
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

	if page == 0:
		refresh_shop()
	if page == 6 and is_instance_valid(map_title):
		map_title.text = world_percent()


func animate(dt):
	var t = Time.get_ticks_msec() * .002
	portal.scale = Vector2.ONE * (1. + .037 * sin(t * 1.6))
	portal.rotation = .046 * sin(t)
	for badge in rarity_badges:
		badge.modulate = Color.from_hsv(fmod(t * .14, 1.), .78, 1.)
	bar.size.x = lerpf(bar.size.x, 810 * game.progress(), minf(1, dt * 9))
	bar.visible = bar.size.x > 1


func purchase(i):
	if game.buy(i):
		audio.play(2, state)
		world.react(0., true)
		refresh()
		if page == 0:
			flash(tr2("Куплено!", "Purchased!"))
		else:
			flash(tr2("Тап улучшен!", "Tap upgraded!"))
	else:
		flash(tr2("Недостаточно средств", "Need more coins"))


var notice


func flash(s):
	if is_instance_valid(notice):
		notice.queue_free()
	var y = popup.position.y - 99 if page >= 0 else size.y * .5
	notice = label(self, s, 40, y, 1000, 90, 54, "ffef49", 13)
	var t = notice.create_tween()
	t.tween_property(
		notice, "position:y", maxf(0, notice.position.y - (50 if page >= 0 else 130)), .7
	)
	t.tween_callback(notice.queue_free)


var row_y
var modal_height
const MINT = "19c78c"


func row(s, cb = Callable(), c = BLUE):
	var item = (
		button(popup, 55, row_y, 840, 112, c, cb, 42, 0, 8)
		if cb.is_valid()
		else box(popup, 55, row_y, 840, 112, "ffffff", 37, 0, 5)
	)
	fit(label(item, "", 0, 0, 840, 112, 48, WHITE if cb.is_valid() else INK), s, 48)
	row_y += 136
	return item


func picture(parent, path, x, y, w, h):
	var tex = TextureRect.new()
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.texture = load("res://assets/" + path + ".png")
	return place(parent, tex, x, y, w, h)


func hide_panel():
	var prev = popup
	var veil = backdrop
	popup = null
	backdrop = null
	if not is_instance_valid(prev):
		return
	prev.mouse_filter = MOUSE_FILTER_IGNORE
	prev.hide()
	prev.queue_free()
	veil.queue_free()


func open(i):
	rarity_badges.clear()
	shop_lines.clear()
	if is_instance_valid(notice):
		notice.queue_free()
	var prev_page = page
	if close_animation and close_animation.is_running():
		close_animation.kill()
	for j in selected.size():
		selected[j].modulate = Color.WHITE if i == 2 or i == j else Color(.82, .87, 1)
	if i == 2:
		if is_instance_valid(popup):
			close_animation = create_tween()
			close_animation.set_parallel()
			close_animation.tween_property(popup, "scale", Vector2.ONE * .91, .114)
			close_animation.tween_property(popup, "modulate:a", 0., .114)
			close_animation.tween_property(backdrop, "modulate:a", 0., .114)
			close_animation.chain().tween_callback(hide_panel)
		page = -1
		world.react()
		return
	hide_panel()
	page = i
	if prev_page != i:
		audio.play(5, state)
	backdrop = place(self, ColorRect.new(), 0, 0, 1080, 1920)
	backdrop.color = Color("071939a8")
	backdrop.mouse_filter = MOUSE_FILTER_STOP
	modal_height = [
		1435, 606 + 246 * state.pets.size(), 0, 1164, 1184, 850, 1224, 1473, 1184, 659, 659
	][i]
	popup = box(self, 65, 0, 950, modal_height, "e8f5ff", 68, 13, 16)
	popup.pivot_offset = popup.size * .5
	layout()
	popup.mouse_filter = MOUSE_FILTER_STOP
	var header = box(popup, 22, 22, 906, 134, "228bfa", 49, 0, 6)
	icon(header, [0, 1, 2, 3, 4, 5, 6, 7, 8, 14, 14][i], 22, 11, 113)
	fit(label(header, "", 136, 0, 627, 128, 70, WHITE, 11), title(i), 70)
	label(
		button(header, 777, 14, 108, 98, "ff4757", open.bind(2), 43, 5, 6),
		"×",
		0,
		-6,
		108,
		98,
		76,
		WHITE,
		6
	)
	if prev_page != page:
		popup.scale = Vector2.ONE * .89
		(
			popup
			. create_tween()
			. tween_property(popup, "scale", Vector2.ONE, .212)
			. set_ease(Tween.EASE_OUT)
			. set_trans(Tween.TRANS_BACK)
		)
		backdrop.modulate.a = .43
		backdrop.create_tween().tween_property(backdrop, "modulate:a", 1., .139)
	row_y = 196
	match i:
		0:
			shop()
		1:
			collection()
		3:
			var city = box(popup, 55, 198, 840, 341, "84dcff", 42)
			city.clip_children = CLIP_CHILDREN_ONLY
			picture(city, "square", 0, -24, 840, 384)
			label(city, tr2("Империя денег", "Money Empire"), 0, 196, 840, 90, 59, WHITE, 14)
			row_y = 566
			row(tr2("Этап ", "Stage ") + str(int(state.stage)) + "  ·  " + meter.text)
			row(tr2("Всего  ", "Total  ") + game.total.fmt())
			row(tr2("Далее  ·  5 копеек в обновлении", "Next  ·  5 kopecks in a future update"))
			row(title(0), open.bind(0), MINT)
		4, 8:
			icon(popup, 8, 387, 181, 176)
			label(popup, "EVOTAP  v0.1.1", 55, 350, 840, 85, 56, INK)
			label(
				popup,
				tr2("Каждый клик меняет мир.", "Every tap changes the world."),
				55,
				431,
				840,
				69,
				41,
				"4c70a5"
			)
			row_y = 540
			row(tr2("Нажатия  ", "Taps  ") + str(int(state.taps)))
			row(tr2("Заработано  ", "Earned  ") + game.total.fmt())
			row(title(7), open.bind(7))
			row(
				tr2(
					"Обычная игра" if game.demo else "Деморежим",
					"Normal game" if game.demo else "Demo"
				),
				get_parent().get_parent().switch_mode,
				"9551ec"
			)
		5:
			box(popup, 305, 195, 340, 340, "ffdc47", 170, 10, 7)
			icon(popup, 5, 337, 228, 276)
			label(popup, tr2("Ежедневный подарок", "Daily reward"), 55, 568, 840, 80, 54, INK)
			row_y = 674
			if state.gift >= floori(Time.get_unix_time_from_system() / 86400):
				row(tr2("Получено • до завтра!", "Claimed • see you tomorrow!"))
			else:
				row(tr2("Забрать  +", "Claim  +") + game.N.new(game.R.DAILY).fmt(), claim, MINT)
		6:
			world_map()
		7:
			settings()
		9, 10:
			icon(popup, 14, 397, 205, 156)
			label(
				popup, tr2("Действие необратимо", "This cannot be undone"), 0, 367, 950, 80, 47, INK
			)
			row_y = 472
			if i == 9:
				row(tr2("Сбросить прогресс?", "Reset progress?"), open.bind(10), "ed4a59")
			else:
				row(tr2("Да, удалить", "Yes, delete"), get_parent().get_parent().reset, "ed4a59")


func shop():
	var wallet = box(popup, 50, 189, 850, 96, INK, 42)
	icon(wallet, 16, 22, 7, 84)
	shop_balance = label(wallet, "", 108, 0, 699, 94, 52)
	var names = tr2(
		["Сила нажатия", "Автокликер", "Копилка", "Критический удар", "Усилитель дохода"],
		["Tap power", "Auto tap", "Piggy bank", "Critical hit", "Income boost"]
	)
	for j in 5:
		var card = box(popup, 43, 311 + j * 217, 864, 198, WHITE, 42, 0, 6)
		box(card, 19, 25, 142, 142, ["fff3cd", "dcf4ff", "ffe1ec", "ffe7c0", "f0e2ff"][j], 46)
		icon(card, j + 9, 28, 34, 124)
		var name_label = label(card, names[j], 173, 11, 414, 64, 43, INK)
		fit(name_label, names[j], 43)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var lvl = label(card, "", 174, 72, 413, 49, 34, "6380ab")
		lvl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var stats = label(card, "", 174, 119, 425, 66, 34, "194581")
		stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var buy = button(card, 596, 29, 245, 129, MINT, purchase.bind(j), 36, 0, 8)
		label(buy, tr2("Купить", "Buy"), 0, 5, 245, 54, 36, WHITE, 5)
		var price = label(buy, "", 0, 53, 245, 70, 40, WHITE, 6)
		shop_lines.append([lvl, stats, buy, price, null])
	refresh_shop()


func refresh_shop():
	fit(shop_balance, tr2("Баланс    ", "Balance    ") + game.money.fmt(), 52)
	for i in shop_lines.size():
		var line = shop_lines[i]
		var cost = game.price(i)
		var rich = game.money.cmp(cost) >= 0
		if line[4] == [state.levels, rich]:
			continue
		line[4] = [state.levels.duplicate(), rich]
		line[0].text = tr2("Уровень ", "Level ") + str(int(state.levels[i]))
		var unit = [tr2(" за тап", " /tap"), tr2("/с", "/s"), "", "", ""][i]
		fit(line[1], game.benefit(i) + " » " + game.benefit(i, 1) + unit, 35)
		line[2].add_theme_stylebox_override(
			"panel", style("65d334" if rich else "91a6be", 36, 0, 7)
		)
		fit(line[3], cost.fmt(), 43)


func collection():
	label(popup, tr2("Активная команда", "Active team"), 42, 173, 866, 71, 49, INK)
	for j in game.R.SLOTS:
		var filled = j < state.active.size()
		var slot = box(popup, 70 + j * 165, 263, 145, 145, "fff9e4" if filled else "ccdeef", 48, 6)
		if filled:
			picture(slot, "pet%d" % int(state.active[j]), 3, 0, 139, 139)
		else:
			label(slot, "+", 0, -3, 145, 145, 74, "96b2d0")
	var team = box(popup, 48, 437, 854, 96, INK, 42)
	fit(
		label(team, "", 0, 0, 854, 96, 44),
		tr2("Бонус команды  +", "Team bonus  +") + game.team_bonus().fmt() + tr2("/с", "/s"),
		45
	)
	var slot_index = 0
	for id in state.pets:
		var j = int(id)
		var rarity = game.R.PET_RARITY[j]
		var badge = game.R.RARITY[rarity]
		var card = box(popup, 45, 559 + slot_index * 246, 860, 224, WHITE, 40, 0, 6)
		picture(card, "pet%d" % j, 12, 4, 213, 213)
		label(card, game.R.PET_NAMES[j][int(state.en)], 214, 12, 343, 75, 54, INK)
		var chip = box(card, 244, 91, 278, 55, badge[2], 28)
		if rarity == 6:
			rarity_badges.append(chip)
		label(chip, badge[int(state.en)], 0, 0, 278, 55, 34)
		label(card, tr2("Уровень 1", "Level 1"), 233, 155, 300, 52, 36, "6581a6")
		var equipped = state.active.has(id)
		label(
			card,
			tr2("В команде", "Equipped") if equipped else tr2("В запасе", "Reserve"),
			539,
			41,
			306,
			65,
			41,
			"149575" if equipped else "7287a4"
		)
		label(
			card,
			"+" + game.N.new(game.R.PET[j]).fmt() + tr2("/с", "/s"),
			530,
			111,
			316,
			72,
			42,
			INK
		)
		slot_index += 1


func world_percent():
	return (
		tr2("Этап ", "Stage ")
		+ str(int(state.stage))
		+ "    •    "
		+ str(game.R.world_percent(state.stage, game.progress()))
		+ tr2("% мира", "% of world")
	)


func world_map():
	var city = button(popup, 54, 197, 842, 437, "213c70", open.bind(2), 43, 0, 10)
	city.clip_children = CLIP_CHILDREN_ONLY
	picture(city, "square", 0, -39, 842, 386)
	box(city, 0, 309, 842, 143, "153160", 30)
	label(city, tr2("Империя денег", "Money Empire"), 0, 216, 842, 92, 62, WHITE, 14)
	map_title = label(city, world_percent(), 0, 326, 842, 94, 44)
	var hidden = box(popup, 54, 696, 842, 462, "54467f", 43, 0, 11)
	hidden.clip_children = CLIP_CHILDREN_ONLY
	var mist = place(hidden, ColorRect.new(), 0, 0, 842, 462)
	mist.material = ShaderMaterial.new()
	mist.material.shader = preload("res://assets/shaders/fog.gdshader")
	label(hidden, "?", 0, 2, 842, 329, 264, WHITE, 33)
	icon(hidden, 14, 464, 187, 154)
	label(hidden, tr2("Неизвестный мир", "Unknown world"), 0, 335, 842, 94, 58, WHITE, 14)
	for j in 3:
		box(popup, 466, 644 + j * 17, 18, 12, "6aa5d2", 6)


func settings():
	var keys = ["volume", "fx", "vibrate", "quality", "fps", "en", "few"]
	var names = tr2(
		["Громкость", "Эффекты", "Вибрация", "Графика", "Лимит FPS", "Язык", "Меньше частиц"],
		["Volume", "Effects", "Vibration", "Quality", "FPS cap", "Language", "Fewer particles"]
	)
	for j in keys.size():
		var key = keys[j]
		var item = box(popup, 51, row_y, 848, 221 if j == 3 else 122, WHITE, 34, 0, 5)
		var left = label(item, names[j], 31, 21, 431, 77, 43, INK)
		left.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		if j == 0:
			volume = label(item, str(int(state.volume)) + "%", 647, 20, 176, 77, 42, INK)
			var slider = place(item, HSlider.new(), 329, 17, 332, 87)
			slider.mouse_filter = MOUSE_FILTER_STOP
			slider.value = state.volume
			slider.add_theme_stylebox_override("slider", style("c9dded", 13))
			slider.get_theme_stylebox("slider").content_margin_top = 12
			slider.get_theme_stylebox("slider").content_margin_bottom = 12
			slider.add_theme_stylebox_override("grabber_area", style(BLUE, 13))
			slider.add_theme_stylebox_override("grabber_area_highlight", style(BLUE, 13))
			var knob = box(slider, 0, 16, 53, 53, BLUE, 27, 6, 4)
			knob.position.x = 279. * state.volume / 100.
			slider.value_changed.connect(
				func(value):
					state.volume = int(value)
					knob.position.x = 279. * value / 100.
					volume.text = str(int(value)) + "%"
			)
			slider.drag_ended.connect(
				func(_changed):
					game.save()
					audio.play(1, state)
			)
		elif j == 3:
			var options = tr2(["Низкая", "Средняя", "Высокая"], ["Low", "Medium", "High"])
			for i in 3:
				var active = i == state.quality
				var choice = button(
					item,
					22 + 272 * i,
					104,
					258,
					89,
					BLUE if active else "dfedff",
					set_quality.bind(i),
					31,
					0,
					5
				)
				label(choice, options[i], 0, 0, 258, 89, 38, WHITE if active else INK)
		elif j == 4 or j == 5:
			var choice = button(item, 506, 17, 313, 83, BLUE, change.bind(key), 32, 0, 5)
			label(
				choice,
				str(int(state.fps)) if j == 4 else tr2("Русский", "English"),
				0,
				0,
				313,
				83,
				41
			)
		else:
			var switch = button(
				item, 656, 19, 155, 80, MINT if state[key] else "acbfd9", change.bind(key), 42, 0, 4
			)
			box(switch, 83 if state[key] else 8, 8, 64, 64, WHITE, 32, 0, 3)
		row_y += 242 if j == 3 else 144
	row_y = 1308
	row(title(9), open.bind(9), "f75465")
	label(popup, "EVOTAP  0.1.1", 55, 1423, 840, 45, 28, "6182a4")


func set_quality(q):
	state.quality = q
	apply_changes()


func claim():
	if game.gift():
		open(2)
		audio.play(4, state)
		flash("+" + game.N.new(game.R.DAILY).fmt())
	else:
		flash(tr2("Уже получено", "Already claimed"))


func apply_changes():
	game.save()
	get_parent().get_parent().apply_settings()
	open(7)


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
	if k == "en":
		hide_panel()
		build()
	apply_changes()
