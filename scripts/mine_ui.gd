extends "res://scripts/ui.gd"
const M = preload("res://scripts/mining.gd")
const Atlas51 = preload("res://scripts/atlas.gd")
const GOLD = "ffce64"
const LIGHT = "b8e4ed"
var ore_label
var status_label
var split_label
var flash_time = 0.
var split_time = 0.
var ticker = 0.
var tools = []
var mass_header
var detail_rows = []
var growth_label
var growth_button
var showcase
var quick
var ready_stage
var intro_skip
var units
var tool_qty = 1
var share
var cap_label
var impact_sum = 0.
var group_left = 0.
var impact_count = 0
var critical_count = 0
var split_sum = 0.
var split_count = 0
var split_left = 0.
var armed_role = []
var displayed_role = []
var stock_caption
var goal_status
var demo_check = {}

var intro_shown = false


func txt(p, x, y, w, h, sz, s, col = INK):
	return text_at(p, x, y, w, h, sz, s, col)


func ore_name(id = state.stage):
	return M.ORES[id - 1][int(state.en)]


func mass(v):
	return M.mass(v, state.en)


func number(v):
	return game.N.decimal(v, 2, state.en)


func stock():
	return mass(M.scalar(game.money))


func emblem(p, i, x, y, w):
	if i > 1:
		icon(p, i, x, y, w)
		return
	var tex = TextureRect.new()
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.texture = (
		preload("res://assets/quarry/pick.svg")
		if i == 0
		else preload("res://assets/quarry/ore.svg")
	)
	place(p, tex, x, y, w, w)


func title(i):
	var titles = tr2(
		[
			"Инструменты",
			"Добыча",
			"Главная",
			"Рост",
			"Меню",
			"",
			"Карта миров",
			"Настройки",
			"Профиль",
			"Демо · Карьер"
		],
		[
			"Tools",
			"Mining",
			"Home",
			"Growth",
			"Menu",
			"",
			"World map",
			"Settings",
			"Profile",
			"Demo · Quarry"
		]
	)
	if i < titles.size():
		return titles[i]
	return tr2("Перерождение", "Rebirth") if i == 20 or i == 21 else tr2("Энергия", "Energy")


func build():
	theme = skin
	mouse_filter = MOUSE_FILTER_IGNORE
	var head = box(self, 19, 21, 1042, 353, "172b45f5", 57, 0, 9)
	var av = button(head, 25, 26, 164, 164, "f8b840", open.bind(8), 82)
	face(av, 8, 8, 148)
	ring = preload("res://scripts/ring.gd").new()
	av.add_child(ring)
	ring.position = Vector2(82, 82)
	badge_level = label(box(av, 35, 131, 94, 49, "203753", 23, 3), "", 0, 0, 94, 49, 35)
	label(head, "EVO", 293, 2, 188, 85, 72, WHITE, 15)
	label(head, "TAP", 459, 2, 187, 85, 72, "ffda14", 15)
	portal = button(head, 861, 26, 153, 153, "493778", open.bind(6), 76)
	icon(portal, 6, 15, 15, 123)
	balance = label(head, "", 187, 83, 670, 102, 80, GOLD)
	stock_caption = txt(head, 307, 180, 426, 52, 40, tr2("Запас", "Stock"), LIGHT)
	var strip = box(head, 23, 244, 996, 89, "263f5a", 35)
	emblem(strip, 0, 14, 9, 71)
	tap = label(strip, "", 82, 0, 412, 89, 44)
	box(strip, 496, 14, 3, 61, "536c83", 1)
	emblem(strip, 1, 516, 8, 72)
	rate = label(strip, "", 582, 0, 412, 89, 44, LIGHT)
	status_label = label(self, "", 85, 420, 910, 82, 52, WHITE, 14)
	split_label = label(self, "", 60, 511, 960, 87, 56, "ffdb75", 16)
	combo = label(self, "", 70, 615, 940, 70, 43, "fff9d9", 11)
	for receipt in [combo, status_label, split_label]:
		receipt.add_theme_stylebox_override("normal", style("14243ddd", 32))
	footer = place(self, Control.new(), 0, 0, 1080, 524)
	var base = button(footer, 34, 8, 1012, 135, "172b45f5", open.bind(3), 42)
	ore_label = label(base, "", 15, 3, 698, 85, 51, WHITE)
	ore_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	ore_label.position.x = 42
	meter = label(base, "", 727, 3, 254, 85, 48, GOLD)
	box(base, 42, 90, 928, 23, "455b74", 12)
	bar = clipped_fill(base, 42, 90, 928, 23, "41eab6")
	quick = button(footer, 36, 164, 1008, 138, MINT, quick_release, 36)
	quick.gui_input.connect(
		func(event):
			if (
				(event is InputEventMouseButton and event.button_index == 1 and event.pressed)
				or (event is InputEventKey and event.is_action_pressed("ui_accept"))
			):
				armed_role = displayed_role if quick.get_meta("available", true) else []
	)
	upgrade = label(quick, "", 0, 0, 1008, 138, 52)
	var nav = box(footer, 12, 329, 1056, 172, MobileStyle.PAPER, 44, 0, 10)
	for i in 5:
		var btn = button(
			nav, 12 + 207 * i, 12, 203, 148, BLUE if i == 2 else MobileStyle.PAPER, open.bind(i), 35
		)
		emblem(btn, i, 57, 1, 89)
		label(btn, title(i), 0, 93, 203, 49, 31 if i == 0 else 36, WHITE if i == 2 else INK)
	diagnostics = label(head, "", 101, 193, 840, 47, 32, LIGHT)
	diagnostics.visible = state.show_fps
	intro_skip = (
		action(self, 660, 402, 377, 115, tr2("Пропустить", "Skip"), skip_flight, "344567")
		. get_parent()
	)
	intro_shown = world.intro > 0
	intro_skip.visible = intro_shown
	reset_hits()
	layout()
	refresh()


func skip_flight():
	world.intro = 0.
	intro_skip.hide()


func layout_mine():
	footer.position.y = size.y - 520
	# Reserve a fixed lane. Include outline, shadow and a full CSS gap.
	var gap = ceilf(8 * pixel_scale) + combo.get_theme_constant("outline_size") + 4
	var edge = footer.position.y + ore_label.get_parent().position.y
	var bottom = edge - gap - combo.size.y
	var compact = bottom < size.y * .724
	combo.position.y = 394 if compact else bottom
	status_label.position.y = 494 if compact else clampf(size.y * .286, 404., size.y * .395 - 193)
	split_label.position.y = status_label.position.y + 110
	if is_instance_valid(backdrop):
		backdrop.position = -position
		backdrop.size = get_viewport_rect().size
	if is_instance_valid(popup):
		popup.position.y = (size.y - popup.size.y) * .5


func counted(n, ru, en):
	var form = 2
	if n % 100 not in [11, 12, 13, 14]:
		if n % 10 == 1:
			form = 0
		elif n % 10 in [2, 3, 4]:
			form = 1
	return str(n) + " " + tr2(ru[form], en)


func receipt_fit(node, content, pt):
	if content == node.text:
		return
	node.size.x = 980
	fit(node, content, pt)
	var width = (
		node
		. get_theme_font("font")
		. get_string_size(content, 0, -1, node.get_theme_font_size("font_size"))
		. x
	)
	node.size.x = minf(980, ceilf(width) + 68)
	node.position.x = floorf((1080 - node.size.x) * .5)


func reset_hits():
	group_left = 0.
	split_left = 0.
	flash_time = 0.
	split_time = 0.
	status_label.modulate.a = 0
	split_label.modulate.a = 0
	status_label.text = ""
	split_label.text = ""


func hit(value):
	if not state.fx:
		return
	# Windows start at the first event and never extend on later taps.
	if group_left <= 0.:
		group_left = .32
		impact_count = 0
		critical_count = 0
		impact_sum = 0.
	impact_count += 1
	critical_count += int(game.crit)
	impact_sum += value[0]
	flash_time = .48
	var prefix = (
		counted(impact_count, ["удар", "удара", "ударов"], "hits") + "  ·  "
		if impact_count > 1
		else ""
	)
	var suffix = (
		tr2("  ·  крит", "  ·  crit") + (" ×" + str(critical_count) if impact_count > 1 else "")
		if critical_count
		else ""
	)
	receipt_fit(status_label, prefix + "+" + mass(impact_sum) + suffix, 52)
	status_label.add_theme_color_override("font_color", Color(GOLD if critical_count else WHITE))
	if value[2]:
		if split_left <= 0.:
			split_left = .38
			split_count = 0
			split_sum = 0.
		split_count += value[2]
		split_sum += value[1]
		var desc = (
			tr2("Раскол", "Split")
			if split_count == 1
			else counted(split_count, ["раскол", "раскола", "расколов"], "splits")
		)
		receipt_fit(split_label, desc + "  ·  +" + mass(split_sum), 50)
		split_time = .44


func animate(dt):
	if intro_shown and world.intro <= 0:
		intro_shown = false
		intro_skip.hide()
	if notice_time > 0:
		notice_time -= dt
		if notice_time <= 0:
			clear_feedback()
	group_left -= dt
	split_left -= dt
	flash_time -= dt
	split_time -= dt
	status_label.modulate.a = clampf(flash_time * 7, 0., 1.)
	stock_caption.visible = not state.show_fps
	split_label.modulate.a = clampf(split_time * 5., 0., 1.)
	ticker += dt
	if ticker >= .09:
		ticker = 0.
		refresh()


func refresh():
	fit(balance, stock(), 80)
	fit(tap, mass(M.stat(game, 0)) + tr2(" / удар", " / hit"), 44)
	fit(rate, mass(M.stat(game, 1)) + tr2("/с", "/s"), 44)
	fit(ore_label, "%02d / 15   ·   " % state.stage + ore_name(), 51)
	var p = M.progress(game)
	bar.size.x = 928 * p
	bar.visible = p > 0
	meter.text = stage_percent(p)
	badge_level.text = str(state.level)
	ring.update(.09, 1. if state.level >= 100 else state.xp / float(P.need(state.level)))
	receipt_fit(
		combo,
		(
			tr2("Серия  ", "Streak  ") + str(game.streak) + "    ×" + number(M.combo(game))
			if game.streak >= 10
			else ""
		),
		43
	)
	combo.visible = game.streak >= 10
	var ready = M.ready(game)
	if game.final_stage():
		state.quarry_done = true
	var q = M.quote(game, 0, 1)
	if ready:
		fit(
			upgrade,
			(
				tr2("Перерождение", "Rebirth")
				if state.stage == 15
				else tr2("Дальше · ", "Next · ") + ore_name(state.stage + 1)
			),
			52
		)
	elif not q.amount:
		fit(upgrade, title(0), 52)
	else:
		fit(
			upgrade,
			(
				(
					tr2("Усилить кирку  ·  ", "Upgrade pick  ·  ")
					if q.ok
					else tr2("Нужно для кирки  ·  ", "Pick requires  ·  ")
				)
				+ mass(q.cost)
			),
			50
		)
	displayed_role = role()
	availability(quick, ready or q.ok or not q.amount, 36)
	if page == 0:
		refresh_tools()
	if page == 1:
		refresh_stats()
	if page == 3:
		refresh_growth_mine()
	if page == 6:
		Atlas51.refresh(self)


func role():
	return [state.stage, M.ready(game), state.mine.tools[0]]


func quick_release():
	var pressed = armed_role
	armed_role = []
	if pressed == displayed_role and pressed == role():
		primary()


func primary():
	if M.ready(game):
		if state.stage == 15:
			open(20)
		else:
			advance_ore(state.stage)
	elif state.mine.tools[0] >= M.TOOLS[0][4]:
		open(0)
	else:
		order_tool(0, 1)


func open(i, requested_tab = -1):
	if transaction:
		return
	skip_flight()
	clear_feedback()
	hide_panel()
	page = -1 if i == 2 else i
	if page < 0:
		return
	backdrop = place(self, ColorRect.new(), 0, 0, 1080, 1920)
	backdrop.color = Color("08182aaa")
	backdrop.mouse_filter = MOUSE_FILTER_STOP
	popup = box(self, 65, 0, 950, 1560, MobileStyle.PAPER, 54, 3, 12)
	popup.mouse_filter = MOUSE_FILTER_STOP
	layout()
	popup_title = txt(popup, 90, 27, 684, 119, 57, title(i))
	txt(
		button(popup, 785, 28, 133, 126, "e6edf7", open.bind(6 if i == 19 else 2), 59),
		0,
		0,
		133,
		126,
		60,
		"×"
	)
	box(popup, 52, 159, 846, 3, "d9e3eb", 1)
	row_y = 197
	match i:
		0:
			tools_panel()
		1:
			statistics()
		3:
			deposit()
		4:
			row(title(8), open.bind(8))
			row(title(7), open.bind(7))
			row(title(6), open.bind(6))
			row(title(19), open.bind(19), "7353b5")
			if game.demo:
				row(tr2("Выбор породы · демо", "Choose deposit · demo"), open.bind(9), "7353b5")
				row(tr2("Выйти из демо", "Exit demo"), controller.switch_mode)
			else:
				row(tr2("Деморежим", "Demo"), controller.switch_mode)
			row(tr2("Вернуться в город", "Return to town"), Atlas51.travel.bind(self, 0), MINT)
			txt(
				popup,
				40,
				1308,
				870,
				63,
				38,
				tr2("Рублёвые награды ждут в городе", "Claim rouble rewards in town")
			)
			txt(popup, 40, 1396, 870, 66, 42, "EVOTAP  0.5.1 RC2", "657894")
		6:
			Atlas51.build(self)
		7:
			for item in [
				["en", "English", "Русский"],
				["fx", "Эффекты", "Effects"],
				["few", "Меньше движения", "Reduced motion"],
				["vibrate", "Вибрация", "Vibration"],
				["show_fps", "Показывать FPS", "Show FPS"],
				["volume", "Звук", "Audio"]
			]:
				var k = item[0]
				row(
					(
						item[1 + int(state.en)]
						+ ("" if k == "en" else ("  ·  ON" if state[k] else "  ·  OFF"))
					),
					mine_setting.bind(k)
				)
			row(
				tr2("В город · все настройки", "All settings in town"), Atlas51.travel.bind(self, 0)
			)
		8:
			face(popup, 355, 212, 240)
			txt(popup, 55, 470, 840, 94, 60, state.nickname)
			txt(
				popup,
				55,
				573,
				840,
				75,
				48,
				(
					tr2("Уровень ", "Level ")
					+ str(state.level)
					+ "   ·   "
					+ (
						tr2("Максимальный уровень", "Max level")
						if state.level >= 100
						else str(int(state.xp)) + " / " + str(P.need(state.level)) + " XP"
					)
				)
			)
			txt(
				popup,
				55,
				710,
				840,
				75,
				46,
				(
					tr2("Перерождения  ", "Rebirths  ")
					+ str(state.rebirths)
					+ "    "
					+ combo_number(game.Evo.multiplier(state.rebirths))
				)
			)
			txt(popup, 55, 794, 840, 75, 46, tr2("Кристаллы  ", "Crystals  ") + str(state.energy))
			txt(
				popup,
				55,
				923,
				840,
				75,
				41,
				tr2("Рублёвые награды доступны в городе", "Collect rouble rewards in town")
			)
			action(popup, 55, 1060, 840, 133, title(19), open.bind(19))
			action(
				popup,
				55,
				1237,
				840,
				133,
				tr2("В город", "Return to town"),
				Atlas51.travel.bind(self, 0),
				MINT
			)
		9:
			demo_pit()
		19:
			Energy.shop(self)
		20:
			confirm_quarry()
		21:
			txt(popup, 48, 405, 854, 91, 62, tr2("Новый забег", "New run"))
			txt(
				popup,
				48,
				569,
				854,
				91,
				58,
				(
					tr2("Общий бонус  ", "Shared bonus  ")
					+ combo_number(game.Evo.multiplier(state.rebirths))
				)
			)
			txt(
				popup,
				48,
				696,
				854,
				91,
				51,
				tr2("Кристаллы  +", "Crystals  +") + str(game.Evo.grant(state.rebirths)),
				"6742b6"
			)
			action(
				popup,
				55,
				1055,
				840,
				136,
				tr2("Продолжить · Камень", "Continue · Stone"),
				open.bind(2),
				MINT
			)
			if game.demo and demo_check:
				action(popup, 55, 1234, 840, 136, tr2("Проверить город", "Check town"), verify_town)
			else:
				action(popup, 55, 1234, 840, 136, title(6), open.bind(6))


func mine_setting(k):
	if k == "volume":
		if state.volume:
			state.previous_volume = state.volume
			state.volume = 0
		else:
			state.volume = state.get("previous_volume", 60)
	else:
		state[k] = not state[k]
	if k == "en":
		hide_panel()
		for c in get_children():
			remove_child(c)
			c.queue_free()
		build()
	world.reduced = state.few or not state.fx
	diagnostics.visible = state.show_fps
	game.save()
	open(7)


func tools_panel():
	tools.clear()
	mass_header = txt(popup, 55, 179, 840, 85, 50, "", "1c5472")
	for i in 3:
		var qty = [1, 10, -1][i]
		action(
			popup,
			55 + 286 * i,
			277,
			264,
			109,
			["×1", "×10", "MAX"][i],
			choose_qty.bind(qty),
			BLUE if qty == tool_qty else "60718b"
		)
	for i in 6:
		var line = box(popup, 43, 415 + i * 181, 865, 164, "edf3f7" if i % 2 == 0 else "f4eee6", 27)
		var name_label = label(line, "", 5, 0, 537, 82, 46, INK)
		var pair = values_line(line, 33, 79, 475, 65, 41, "186183", true)
		var buy = button(line, 536, 14, 311, 135, MINT, order_tool.bind(i, tool_qty), 29)
		tools.append(
			[
				name_label,
				pair,
				buy,
				label(buy, "", 0, 5, 311, 59, 38),
				label(buy, "", 0, 61, 311, 67, 43),
				label(line, "", 6, 110, 521, 51, 34, "a13832")
			]
		)
	refresh_tools()


func choose_qty(q):
	tool_qty = q
	open(0)


func effect(i, n):
	var v = M.stat(game, i, n)
	match i:
		0, 5:
			return mass(v)
		1:
			return mass(v) + tr2("/с", "/s")
		3:
			return number(100 * v) + "%"
		4:
			return "×" + number(v)
		_:
			return number(v) + tr2(" урона", " dmg")


func refresh_tools():
	fit(mass_header, tr2("Запас  ", "Stock  ") + stock(), 50)
	for i in 6:
		var n = state.mine.tools[i]
		var q = M.quote(game, i, tool_qty)
		var row = tools[i]
		fit(row[0], M.TOOLS[i][int(state.en)] + "  ·  %d/%d" % [n, M.TOOLS[i][4]], 46)
		row[1].display(effect(i, n), effect(i, n + q.amount) if q.amount else "")
		availability(row[2], q.ok)
		var missing = q.cost - M.scalar(game.money)
		var shortfall = q.amount and not q.ok
		row[0].position.y = -8 if shortfall else 0
		row[1].position.y = 50 if shortfall else 79
		fit(
			row[5],
			tr2("Не хватает ", "Short by ") + mass(maxf(1e-10, missing)) if shortfall else "",
			35
		)
		fit(
			row[3],
			(
				(tr2("Купить ×", "Buy ×") if q.ok else tr2("Цена ×", "Cost ×")) + str(q.amount)
				if q.amount
				else ""
			),
			37
		)
		fit(row[4], mass(q.cost) if q.amount else tr2("Макс.", "Max"), 43)


func order_tool(i, qty):
	var expected = state.mine.tools[i]
	if not M.quote(game, i, qty).ok:
		return
	purchase_commit(
		func():
			if M.buy(game, i, qty, expected):
				audio.play(2, state)
				refresh()
			else:
				save_warning()
	)


func purchase_commit(cb):
	if page < 0:
		cb.call()
	else:
		transact(cb)


func statistics():
	detail_rows.clear()
	var names = tr2(
		[
			"Порода",
			"Прочность",
			"За раскол",
			"За удар",
			"Бур в секунду",
			"Урон",
			"Шанс крита",
			"Сила крита",
			"Серия",
			"Общий бонус"
		],
		[
			"Deposit",
			"Strength",
			"Split bonus",
			"Per hit",
			"Drill per sec",
			"Damage",
			"Crit chance",
			"Critical hit",
			"Streak",
			"Shared bonus"
		]
	)
	for i in names.size():
		var tile = box(popup, 47, 190 + 88 * i, 856, 82, "eaf0f6" if i % 2 == 0 else "f6f0e9", 23)
		txt(tile, 6, 0, 441, 82, 42, names[i])
		detail_rows.append(label(tile, "", 443, 0, 406, 82, 43, "206176"))
	txt(
		popup,
		52,
		1091,
		846,
		70,
		39,
		tr2("Серия и крит усиливают удар и урон.", "Streak and crit boost yield and damage.")
	)
	txt(
		popup,
		52,
		1161,
		846,
		70,
		39,
		tr2("Бур добывает руду без расколов.", "Drilling yields ore without breaking rocks.")
	)
	txt(
		popup,
		52,
		1231,
		846,
		70,
		39,
		(
			tr2("Вне карьера · 25% от бура до ", "Away · 25% of drill yield for up to ")
			+ number(game.offline_limit() / 3600.)
			+ tr2(" ч", " h")
		)
	)
	action(popup, 55, 1351, 840, 133, title(0), open.bind(0))
	refresh_stats()


func refresh_stats():
	var hp = M.cap(state.stage)
	var vals = [
		ore_name(),
		number(hp - state.mine.damage) + " / " + number(hp),
		mass(M.stat(game, 5)),
		mass(M.stat(game, 0)),
		mass(M.stat(game, 1)),
		number(M.stat(game, 2)),
		number(M.stat(game, 3) * 100) + "%",
		combo_number(M.stat(game, 4)),
		combo_number(M.combo(game)),
		combo_number(game.Evo.multiplier(state.rebirths))
	]
	for i in vals.size():
		fit(detail_rows[i], vals[i], 43)


func deposit():
	txt(popup, 38, 235, 874, 78, 51, tr2("Этап ", "Stage ") + str(state.stage) + " / 15", "52718b")
	txt(popup, 48, 327, 854, 113, 80, ore_name())
	goal_status = txt(popup, 47, 511, 856, 82, 50, "", "087855")
	growth_label = label(popup, "", 40, 612, 870, 95, 52, "246282")
	box(popup, 91, 732, 768, 38, "d4dfe8", 19)
	share = clipped_fill(popup, 91, 732, 768, 38, MINT)
	txt(
		popup,
		26,
		863,
		898,
		89,
		53,
		(
			(tr2("Далее · ", "Next · ") + ore_name(state.stage + 1))
			if state.stage < 15
			else tr2("Финал · Осмий", "Final · Osmium")
		)
	)
	growth_button = action(popup, 55, 1050, 840, 143, "", go_next.bind(state.stage), MINT)
	action(popup, 55, 1240, 840, 133, tr2("Остаться", "Stay here"), open.bind(2), "576c82")
	refresh_growth_mine()


func refresh_growth_mine():
	var ready = M.ready(game)
	var total = M.scalar(game.total)
	var goal = M.GOALS[state.stage - 1]
	var unit = 1000. if goal >= 1000 else 1.
	var suffix = tr2(" т", " t") if unit > 1 else tr2(" кг", " kg")
	fit(
		goal_status,
		(
			tr2("Цель достигнута", "Goal reached")
			if ready
			else tr2("Цель  ", "Goal  ") + number(goal / unit) + suffix
		),
		50
	)
	fit(
		growth_label,
		(
			tr2("Добыто  ", "Mined  ")
			+ (
				mass(total)
				if ready
				else game.N.decimal(total / unit, 5 if unit > 1 else 2, state.en) + suffix
			)
		),
		49
	)
	share.size.x = 768 * M.progress(game)
	availability(growth_button.get_parent(), ready)
	fit(
		growth_button,
		(
			(
				tr2(
					(
						"Перейти к "
						+ [
							"углю",
							"олову",
							"меди",
							"железу",
							"алюминию",
							"никелю",
							"цинку",
							"серебру",
							"золоту",
							"титану",
							"платине",
							"вольфраму",
							"иридию",
							"осмию"
						][state.stage - 1]
					),
					"Advance to " + ore_name(state.stage + 1)
				)
				if state.stage < 15
				else title(20)
			)
			if ready
			else (
				tr2("Осталось  ", "Left  ")
				+ (
					game.N.decimal((goal - total) / unit, 5 if unit > 1 else 2, state.en) + suffix
					if goal - total >= .005
					else mass(maxf(1e-10, goal - total))
				)
			)
		),
		48
	)


func go_next(id):
	if id != state.stage or not M.ready(game):
		return
	primary()


func advance_ore(id):
	if M.advance(game, id):
		reset_hits()
		world.set_stage(state.stage)
		audio.play(4, state)
		open(2)
		refresh()
	else:
		save_warning()


func confirm_quarry():
	var n = state.rebirths
	txt(popup, 42, 262, 866, 82, 51, tr2("Сбросить только карьер?", "Reset the quarry only?"))
	values_line(popup, 45, 401, 860, 90, 66, "553ba4", true).display(
		combo_number(game.Evo.multiplier(n)), combo_number(game.Evo.multiplier(n + 1))
	)
	txt(
		popup, 45, 510, 860, 78, 48, tr2("Кристаллы  +", "Crystals  +") + str(game.Evo.grant(n + 1))
	)
	txt(
		popup,
		44,
		705,
		862,
		64,
		40,
		tr2("Руда и инструменты сбросятся.", "Ore and tools return to zero.")
	)
	txt(
		popup,
		44,
		785,
		862,
		64,
		40,
		tr2("Город и коллекция сохранятся.", "Town and collection are kept.")
	)
	action(
		popup,
		55,
		1041,
		840,
		139,
		tr2("Переродить карьер", "Rebirth quarry"),
		rebirth_pit.bind(game.Evo.run_id(state)),
		MINT
	)
	action(popup, 55, 1221, 840, 139, tr2("Остаться", "Stay here"), open.bind(2), "61738a")


func rebirth_pit(token):
	if page != 20 or transaction:
		return
	transact(
		func():
			if game.rebirth(token):
				reset_hits()
				world.set_stage(1)
				open(21)
				audio.play(4, state)
				refresh()
			else:
				save_warning()
	)


func demo_pit():
	if not game.demo:
		return
	for i in 15:
		action(
			popup,
			43 + 292 * (i % 3),
			203 + 149 * (i / 3),
			276,
			121,
			ore_name(i + 1),
			demo_ore.bind(i + 1),
			MINT if state.stage == i + 1 else BLUE
		)
	action(
		popup,
		49,
		965,
		411,
		123,
		tr2("До раскола · 1", "One hit left"),
		demo_ore.bind(state.stage, 1)
	)
	action(popup, 483, 965, 415, 123, tr2("Ночной комплекс", "Night shift"), demo_ore.bind(15, 3))
	action(popup, 49, 1115, 411, 123, tr2("Закат", "Sunset"), demo_ore.bind(state.stage, 2))
	action(popup, 483, 1115, 415, 123, tr2("Финиш", "Finish"), demo_ore.bind(15, 4))
	action(
		popup,
		49,
		1401,
		850,
		119,
		tr2("Вернуться в город", "Return to town"),
		Atlas51.travel.bind(self, 0)
	)

	action(
		popup,
		49,
		1260,
		850,
		121,
		tr2("Финиш и проверка города", "Finish and verify town"),
		demo_finish,
		MINT
	)


func demo_finish():
	if not game.demo:
		return
	demo_ore(15, 4)
	demo_check = {
		"town": state.worlds["0"].duplicate(true),
		"pets": state.pets.duplicate(),
		"n": state.rebirths,
		"energy": state.energy
	}
	open(20)


func verify_town():
	if not game.demo or not demo_check:
		return
	var ok = (
		demo_check.town == state.worlds["0"]
		and state.pets == demo_check.pets
		and state.rebirths == demo_check.n + 1
		and state.energy == demo_check.energy + game.Evo.grant(state.rebirths)
	)
	controller.portal_to(0)
	if state.world != 0:
		return
	var city = controller.ui
	city.open(6)
	city.flash(
		tr2("Город сохранён", "Town intact") if ok else tr2("Проверьте данные", "Check data"),
		not ok
	)


func demo_ore(id, scenario = 0):
	if not game.demo:
		return
	demo_check = {}
	state.stage = id
	state.mine = M.fresh()
	state.mine.dusk = scenario if scenario in [2, 3] else 1
	if scenario == 1:
		state.mine.damage = M.cap(id) - 1.
	game.total = game.N.new(M.GOALS[id - 1] if scenario == 4 else M.GOALS[id - 2] if id > 1 else 0.)
	game.money = game.total
	game.streak = 0
	reset_hits()
	world.set_stage(id)
	open(2)
	refresh()
