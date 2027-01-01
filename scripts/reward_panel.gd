extends Control
const LABEL = {
	"tap": ["Нажмите на деньги", "Tap the currency", 2],
	"combo": ["Соберите серию", "Build a combo", 17],
	"crit": ["Критические удары", "Critical hits", 18],
	"stage": ["Этап эволюции", "Evolution stage", 3],
	"level": ["Уровень игрока", "Player level", 8],
	"pets": ["Соберите питомцев", "Collect pets", 1],
	"egg": ["Откройте яйца", "Hatch eggs", 1],
	"train": ["Улучшите питомца", "Train a pet", 1],
	"sites": ["Откройте предприятия", "Own businesses", 3],
	"build": ["Покупки в районе", "Business purchases", 3],
	"earn": ["Заработайте рубли", "Earn rubles", 2],
	"shop": ["Купите улучшения", "Buy upgrades", 0],
	"evolve": ["Смените номинал", "Evolve currency", 3],
	"spend": ["Сделайте покупку", "Make a purchase", 0],
	"minutes": ["Минуты в игре", "Active minutes", 20],
	"time": ["Время в игре", "Play time", 20]
}
const NAME = {
	"tap": ["Ловкие пальцы", "Quick fingers"],
	"combo": ["В ритме", "In rhythm"],
	"crit": ["Точно в цель", "Bullseye"],
	"stage": ["Путь монеты", "Money trail"],
	"level": ["На высоте", "Rising star"],
	"pets": ["Дружная стая", "Best friends"],
	"egg": ["Инкубатор", "Hatchery"],
	"train": ["Наставник", "Mentor"],
	"sites": ["Предприниматель", "Entrepreneur"],
	"build": ["Архитектор", "Architect"]
}
var u
var q
var b
var sc
var body
var y = 0
var timer
var offer_label
var last = -1
var lock_callback
var busy = false
var rows = []
var known = []
var active_label
var target = 0
var inbox
var anchors = {}
var closest = 0
var fraction = -1.
var shortcut
var footer
var arrow
var gesture = false
var initial = true


func mark(control, n):
	if not n:
		return
	var circle = u.box(control.get_parent(), control.size.x - 57, -8, 59, 59, "bc1c38", 30)
	u.label(circle, str(n), 0, 0, 59, 59, 33 if n < 100 else 26, "ffffff")
	control.position.y += 21
	control.size.y -= 21


func highlight(panel):
	var bg = u.style("d8f6e5", 26)
	bg.set_border_width_all(4)
	bg.border_color = Color("50b792")
	panel.add_theme_stylebox_override("panel", bg)


func locate():
	if not is_instance_valid(sc) or not is_inside_tree():
		return
	initial = false
	if u.reward_offset >= 0:
		sc.scroll_vertical = u.reward_offset
	elif known.is_empty() and closest > 0:
		sc.scroll_vertical = maxi(0, closest - 16)
	elif anchors and anchors.values()[0].y > sc.size.y:
		sc.scroll_vertical = maxi(0, anchors.values()[0].x - 16)
	update_shortcut()


func hidden_target():
	var below = -1
	var above = -1
	for pos in anchors.values():
		if pos.x < sc.scroll_vertical:
			above = pos.x
		elif pos.y > sc.scroll_vertical + sc.size.y and below < 0:
			below = pos.x
	return below if below >= 0 else above


func seek():
	var dest = hidden_target()
	if dest >= 0:
		sc.scroll_vertical = maxi(0, dest - 16)


func update_shortcut(_value = 0):
	if initial or not is_instance_valid(shortcut):
		return
	var dest = hidden_target()
	shortcut.visible = dest >= 0
	arrow.rotation = PI if dest < sc.scroll_vertical else 0.
	if footer:
		footer.visible = not shortcut.visible or known.size() > 1
		footer.position.x = 421 if shortcut.visible else 49
		footer.size.x = 480 if shortcut.visible else 852
		var l = footer.get_child(0)
		l.size.x = footer.size.x
		if known.size() > 1:
			l.text = ""
			u.fit(l, t("Забрать всё", "Claim all") + "  ·  " + str(known.size()), 41)


func footer_setup(p):
	var items = inbox.ids.values()
	if items.size() > 1:
		footer = (
			btn(
				p,
				49,
				1536,
				852,
				153,
				t("Забрать всё", "Claim all") + "  ·  " + str(items.size()),
				collect.bind(items),
				true
			)
			. get_parent()
		)
	elif items.size() == 1 and not anchors:
		var dest = q.address(items[0])
		var caption = t(
			["Сегодня", "Неделя", "Достижения", "Календарь"],
			["Today", "Week", "Achievements", "Calendar"]
		)[dest]
		footer = (
			btn(
				p,
				49,
				1536,
				852,
				153,
				t("К награде · ", "Claim in ") + caption,
				u.reward_tab.bind(maxi(0, dest - 1), int(dest == 1))
			)
			. get_parent()
		)
	elif q.clock >= 0 and u.game.demo:
		footer = (
			btn(p, 49, 1536, 852, 153, t("Награды · тест", "Rewards test"), u.open.bind(12, 2))
			. get_parent()
		)
	else:
		footer = u.box(p, 49, 1536, 852, 153, "00000000", 0)
		tx(
			footer,
			0,
			0,
			852,
			153,
			t("Награды не обязательны для эволюции", "Rewards are optional for evolution"),
			39,
			"546482"
		)
	shortcut = u.button(p, 49, 1536, 355 if known.size() > 1 else 852, 153, u.BLUE, seek, 32)
	shortcut.visible = false
	tx(shortcut, 0, 0, shortcut.size.x - 50, 153, t("К награде", "To reward"), 42, "ffffff")
	arrow = u.place(shortcut, Control.new(), shortcut.size.x - 65, 50, 48, 53)
	arrow.pivot_offset = Vector2(24, 26)
	arrow.draw.connect(draw_arrow)
	sc.get_v_scroll_bar().value_changed.connect(update_shortcut)
	sc.scroll_started.connect(func(): gesture = true)
	sc.scroll_ended.connect(func(): gesture = false)
	locate.call_deferred()


func draw_arrow():
	arrow.draw_line(Vector2(24, 4), Vector2(24, 45), Color.WHITE, 6, true)
	arrow.draw_polyline(
		PackedVector2Array([Vector2(6, 29), Vector2(24, 47), Vector2(42, 29)]), Color.WHITE, 6, true
	)


func t(ru, en):
	return u.tr2(ru, en)


func tx(parent, x, top, w, h, text, sz = 39, ink = "192e50"):
	return u.text_at(parent, x, top, w, h, sz, text, ink)


func btn(p, x, top, w, h, text, cb, green = false):
	var l = u.action(p, x, top, w, h, text, cb, u.MINT if green else u.BLUE)
	l.get_parent().mouse_filter = MOUSE_FILTER_PASS
	return l


func timestr(n):
	n = maxi(0, n)
	return "%02d:%02d:%02d" % [int(n / 3600), int(n / 60) % 60, n % 60]


func prize(tk):
	return summary(q.prize(tk))


func summary(p):
	var parts = []
	if p[0].m:
		parts.append(p[0].fmt())
	if p[1]:
		parts.append("%d XP" % p[1])
	if p[2]:
		parts.append(str(int(p[2])) + t(" жет.", " tokens" if p[2] != 1 else " token"))
	if p[3]:
		parts.append(t("Рамка ", "Frame ") + q.TITLES[int(p[3])][int(u.state.en)])
	return "  ·  ".join(parts)


func collect(items):
	if u.page != 5 or not is_inside_tree() or not get_parent().visible:
		return
	if busy:
		return
	if OS.has_feature("web") and not u.game.demo and JavaScriptBridge.eval("!!navigator.locks"):
		busy = true
		lock_callback = JavaScriptBridge.create_callback(
			func(_args):
				if is_inside_tree() and get_parent().visible and u.page == 5:
					commit(items)
				busy = false
		)
		JavaScriptBridge.get_interface("navigator").locks.request(
			"preview50rc1.reward", lock_callback
		)
	else:
		commit(items)


func commit(items):
	var received = q.take(items)
	if received.is_empty():
		reload()
		u.flash(
			t("Проверьте сохранение и обновите страницу", "Check save and reload the page"), true
		)
		return
	u.audio.play(4, u.state)
	var msg = summary(
		[
			received.cash,
			received.xp,
			received.tokens,
			received.frames.front() if received.frames else 0
		]
	)
	u.checked_at = -1
	reload()
	u.flash(
		msg if received.n == 1 else t("Получено наград · ", "Rewards claimed · ") + str(received.n)
	)
	u.refresh()


func reload():
	u.reward_offset = sc.scroll_vertical if is_instance_valid(sc) else 0
	u.open(5, u.tab)


func jump(key):
	match key:
		"egg":
			u.open(1, 2)
		"train", "pets":
			if key == "train" and u.state.pets.size():
				for id in u.state.pets:
					if u.state.pet_levels[id] < 50:
						u.select_pet(id)
						return
			u.open(1, 0)
		"build", "sites":
			u.empire.show()
		"shop", "spend":
			u.open(0)
		"stage", "evolve":
			u.open(3, 0)
		_:
			u.open(2)


func start(ui):
	u = ui
	q = u.game.rewards
	q.ensure()
	b = q.b
	inbox = q.pending()
	known = inbox.ids.keys()
	var lanes = inbox.lanes
	var totals = [lanes[0].size() + lanes[1].size(), lanes[2].size(), lanes[3].size()]
	if u.tab == 1 and u.reward_offset < 0 and lanes[2]:
		u.expanded = lanes[2][0].get_slice(".", 0)
	mouse_filter = MOUSE_FILTER_IGNORE
	var p = u.popup
	var names = t(["Задания", "Достижения", "Календарь"], ["Tasks", "Achievements", "Calendar"])
	for i in 3:
		var l = btn(p, 37 + i * 295, 180, 285, 150, names[i], u.reward_tab.bind(i))
		mark(l, totals[i])
		if u.tab != i:
			l.get_parent().add_theme_stylebox_override("panel", u.style("e2ecfa", 32))
			l.add_theme_color_override("font_color", Color(u.BLUE))
		else:
			u.box(p, 101 + i * 295, 310, 157, 8, "ffce56", 4)
	var top = 340
	if u.tab == 0:
		for i in 2:
			var label = btn(
				p,
				40 + i * 439,
				top,
				430,
				150,
				t(["Сегодня", "Неделя"], ["Today", "Week"])[i],
				u.reward_tab.bind(0, i)
			)
			mark(label, lanes[i].size())
			if i != u.week:
				label.get_parent().add_theme_stylebox_override("panel", u.style("e2ecfa", 32))
				label.add_theme_color_override("font_color", Color(u.BLUE))
		top += 154
	if u.tab == 1:
		tx(
			p,
			40,
			top,
			870,
			83,
			(
				t("Достигнуто  ", "Unlocked  ")
				+ "%d / 60   ·   " % q.count()
				+ t("Получено ", "Claimed ")
				+ str(b.taken.size())
			),
			43
		)
	else:
		timer = tx(p, 37, top, 875, 80, "", 40, u.BLUE)
	top += 86
	sc = u.place(p, ScrollContainer.new(), 38, top, 878, 1510 - top)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.mouse_filter = MOUSE_FILTER_STOP
	sc.scroll_deadzone = 16
	body = Control.new()
	body.mouse_filter = MOUSE_FILTER_PASS
	sc.add_child(body)
	if u.tab == 0:
		if not u.week:
			activity()
		for task in b.weekly if u.week else b.daily:
			card(task)
		var archived = b.past.values().filter(func(v): return q.address(v) == u.week)
		if archived:
			tx(body, 0, y, 850, 82, t("Ожидают получения", "Saved rewards"), 46)
			y += 85
			for tk in archived:
				card(tk)
	elif u.tab == 1:
		var values = q.stats()
		for key in q.CHAINS:
			var index = 0
			while index < 5 and b.taken.has(key + "." + str(index)):
				index += 1
			if u.expanded == key:
				for j in 6:
					card(q.badge(key, j, values), j)
			else:
				for j in range(index, 6):
					var item = q.badge(key, j, values)
					if j == index or item.id in inbox.ids:
						card(item, j)
	else:
		calendar_view()
	body.custom_minimum_size = Vector2(853, y)
	footer_setup(p)
	tick()


func expand(key):
	u.expanded = "" if u.expanded == key else key
	reload()


func line(parent, x, top, w, h):
	var rail = u.box(parent, x, top, w, h, "d9e3eb", h / 2)
	return u.clipped_fill(rail, 0, 0, w, h, "11a775")


func activity():
	var strip = u.box(body, 0, y, 852, 262, "edf2fc", 27)
	active_label = tx(strip, 0, 0, 850, 72, "", 37)
	var fill = line(strip, 28, 69, 795, 12)
	for j in 4:
		var item = q.timers()[j]
		var x = 13 + j * 208
		var ok = item.id in inbox.ids
		if not item.done:
			fraction = maxf(fraction, float(item.value) / item.goal)
		if ok:
			anchors[item.id] = Vector2i(y, y + 262)
			var key = btn(strip, x, 94, 202, 152, t("Забрать", "Claim"), collect.bind([item]), true)
			key.position.y = 62
			key.size.y = 84
			tx(
				key.get_parent(),
				0,
				0,
				202,
				70,
				str(q.TIME[j] / 60) + t(" мин", " min"),
				36,
				"ffffff"
			)
		else:
			var c = u.box(strip, x, 94, 202, 152, "d7eae3" if item.done else "dfe5ec", 27)
			tx(c, 0, 6, 202, 66, str(q.TIME[j] / 60) + t(" мин", " min"), 36)
			tx(
				c,
				0,
				74,
				202,
				66,
				t("Взято", "Done") if item.done else prize(item),
				34,
				u.MINT if item.done else u.INK
			)
	rows.append([null, fill, 795, null])
	y += 280


func card(tk, j = -1):
	var key = tk.key
	var ach = j >= 0
	if not tk.done and not ach and float(tk.value) / tk.goal > fraction:
		closest = y
		fraction = float(tk.value) / tk.goal
	var h = 170 if tk.done else 290 if ach else 242
	var box = u.box(body, 0, y, 852, h, "edf5ed" if tk.done else "eff4fa" if ach else "fff1d9", 28)
	var title = LABEL[key][int(u.state.en)]
	if key == "time":
		title = str(int(tk.goal / 60)) + t(" мин · игра", " min played")
	if ach:
		var head = u.button(box, 0, 0, 575, 156, "ffffff00", expand.bind(key), 24)
		head.mouse_filter = MOUSE_FILTER_PASS
		tx(head, 119, 3, 452, 69, NAME[key][int(u.state.en)] + " " + str(j + 1), 42)
		tx(
			head,
			112,
			72,
			468,
			68,
			(
				t("Уровень питомца", "Highest pet level")
				if key == "train"
				else t("Уровни зданий", "Business levels") if key == "build" else title
			),
			35
		)
		tx(
			head,
			6,
			97,
			125,
			52,
			t("Скрыть", "Less") if u.expanded == key else t("Все 6", "All 6"),
			29,
			u.BLUE
		)
	else:
		tx(box, 110, 4, 474, 80, title, 44)
	u.icon(box, LABEL[key][2], 19, 9, 92)
	var ok = tk.id in inbox.ids
	if tk.done:
		tx(box, 573, 0, 276, 115 if ach else h, t("Получено", "Claimed"), 40, u.MINT)
		if not ach:
			tx(box, 112, 80, 463, 67, prize(tk), 36)
		else:
			tx(box, 565, 108, 278, 54, prize(tk), 29)
	else:
		var label = tx(box, 65, 136 if ach else 83, 484, 54, "", 36)
		var fill = line(box, 38, 195 if ach else 143, 510, 18)
		rows.append([tk, fill, 510, label])
		tx(box, 12, 214 if ach else 168, 832 if ach else 548, 70, prize(tk), 40, u.MINT)
		if ok:
			anchors[tk.id] = Vector2i(y, y + h)
			highlight(box)
			tx(box, 582, 0, 252, 54, t("Готово", "Ready"), 35, "146241")
			btn(box, 582, 54, 252, 151, t("Забрать", "Claim"), collect.bind([tk]), true)
		else:
			btn(box, 582, 34, 252, 151, t("Перейти", "Go"), jump.bind(key))
	y += h + 18


func calendar_view():
	var item = q.calendar()
	var day = int(b.visits) % 30 + 1
	if item.done:
		day = posmod(int(b.visits) - 1, 30) + 1
	var next = 30
	for n in [7, 14, 21, 30]:
		if n >= day + int(item.done):
			next = n
			break
	if day == 30 and item.done:
		next = 7
	var cap = u.box(body, 0, 0, 852, 322, "fff0d6", 36)
	u.icon(cap, 5, 20, 45, 144)
	tx(
		cap,
		148,
		10,
		682,
		72,
		t("День ", "Day ") + str(day) + t("   ·   Рубеж ", "   ·   Milestone ") + str(next),
		46
	)
	if item.done:
		tx(cap, 155, 95, 680, 165, t("Сегодня получено", "Claimed today"), 51, u.MINT)
	else:
		anchors[item.id] = Vector2i(0, 322)
		highlight(cap)
		offer_label = tx(cap, 148, 86, 680, 67, prize(item), 41)
		btn(cap, 179, 161, 630, 150, t("Забрать", "Claim"), collect.bind([item]), true)
	y = 346
	for j in 30:
		var major = j + 1 in [7, 14, 21, 30]
		var taken = j + 1 < day or j + 1 == day and item.done
		var c = u.box(
			body,
			(j % 5) * 171,
			y + int(j / 5) * 141,
			160,
			130,
			"cdeede" if taken else "ffda84" if major else "dfeafd" if j + 1 == day else "eef2f6",
			22
		)
		if j + 1 == day and not item.done:
			highlight(c)
		tx(c, 0, 2, 160, 59, str(j + 1), 41)
		var extra = q.DAYS[j]
		tx(
			c,
			0,
			60,
			160,
			60,
			(
				t("Готово", "Ready")
				if j + 1 == day and not item.done
				else (
					t("Взято", "Done")
					if taken
					else (
						t("Рамка", "Frame")
						if j == 29 and not 44 in b.frames
						else "+%d" % extra if extra else t("Дар", "Gift")
					)
				)
			),
			34
		)
	y += 846
	tx(
		body,
		0,
		y,
		850,
		71,
		t("Каждый день подарок. +N — жетоны", "Daily gift. +N means tokens"),
		38
	)
	tx(
		body,
		0,
		y + 72,
		850,
		71,
		t("День 30 · рамка, затем по 10 жетонов", "Day 30 · frame, then 10 tokens per cycle"),
		37
	)
	y += 150
	tx(body, 0, y, 850, 66, t("Берём наибольшую сумму", "We use the highest amount"), 42, u.BLUE)
	tx(
		body,
		0,
		y + 66,
		850,
		60,
		t("60 с дохода · 25 тапов · 0,1% прогресса", "60s income · 25 taps · 0.1% progress"),
		38
	)
	tx(
		body,
		0,
		y + 126,
		850,
		64,
		t("Минимум 2 ₽. Покупки не снижают прогресс", "Minimum 2 ₽. Spending keeps progress"),
		36
	)
	y += 198


func tick():
	if not is_inside_tree() or not get_parent().visible:
		return
	var n = q.now()
	if busy or last == n:
		return
	var week = u.tab == 0 and u.week == 1
	if is_instance_valid(offer_label) and target == b.day:
		u.fit(offer_label, prize(q.calendar()), 41)
	if is_instance_valid(timer):
		var ends = (int(b.week) + 7 if week else int(b.day) + 1) * 86400
		var prefix = (
			t("Обновление в пн · ", "Monday reset · ")
			if week
			else t("До обновления  ", "Resets in  ")
		)
		u.fit(timer, prefix + timestr(ends - n) + "  UTC", 39)
	if is_instance_valid(active_label):
		u.fit(active_label, t("В игре сегодня  ", "Played today  ") + timestr(int(b.active)), 38)
	for row in rows:
		var item = row[0]
		if item == null:
			row[1].size.x = roundf(row[2] * b.active / 900.)
			continue
		var ratio = minf(1, item.value / float(item.goal))
		row[1].size.x = roundf(row[2] * ratio)
		u.fit(row[3], "%d / %d" % [mini(item.value, item.goal), item.goal], 36)
	if (
		last != -1
		and not gesture
		and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		and (target != b.day or q.ready().map(func(v): return v.id) != known)
	):
		reload()
		return
	target = b.day if last == -1 else target
	last = n
