extends Node
const C = preload("res://scripts/catalog.gd")
const E = preload("res://scripts/eggs.gd")
const N = preload("res://scripts/big.gd")
const NAVY = "10244e"
const MINT = preload("res://scripts/mobile_theme.gd").GREEN
const VIOLET = "7752c9"
const BLUE = preload("res://scripts/mobile_theme.gd").BLUE
const WHITE = "ffffff"
const LABELS = {
	"passive": ["Пассивный доход", "Passive income"],
	"auto": ["Автокликер", "Auto clicker"],
	"discount": ["Скидка", "Upgrade discount"],
	"team": ["Доход команды", "Team income"],
	"tap": ["Доход за тап", "Tap income"],
	"bank": ["Пассивный доход", "Passive income"],
	"grace": ["Длительность комбо", "Combo time"],
	"offline": ["Офлайн", "Offline rate"],
	"journey": ["Доход за отсутствие", "Offline earnings"],
	"xp": ["Опыт", "Player XP"],
	"crit": ["Крит. шанс", "Critical chance"],
	"combo": ["Комбо от 200", "Combo from 200"],
	"luck": ["Удача", "Luck"],
	"series": ["Серия от 50", "Streak from 50"],
	"all": ["Общий доход", "All income"],
	"daily": ["Подарок", "Daily gift"],
	"double": ["Двойной тап", "Double tap"],
	"power": ["Крит. урон", "Critical damage"],
	"peers": ["Бонус союзников", "Other pets"]
}
var u
var g
var s
var p
var root
var body
var sc
var y = 0
var lang
var cfg
var viewport
var opened = false
var cards = []
var egg_model
var prior = 0
var goals


func t(a, b):
	return b if lang else a


func txt(node, x, top, w, h, label, sz = 39, col = NAVY):
	return u.text_at(node, x, top, w, h, sz, str(label), col)


func btn(node, x, top, w, h, label, cb, col = BLUE, sz = 37):
	var b = u.place(node, Button.new(), x, top, w, h)
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_stylebox_override("focus", u.skin.keyboard_ring(30))
	b.add_theme_stylebox_override("normal", u.style(col, 30))
	b.add_theme_stylebox_override("hover", u.style(col, 30))
	if col in [BLUE, MINT]:
		for state_name in ["hover", "normal"]:
			b.add_theme_stylebox_override(state_name, u.skin.action_surface(col, 30))
	b.add_theme_stylebox_override("pressed", u.style(Color(col).darkened(.13), 30))
	b.pressed.connect(
		func():
			if is_inside_tree() and root == u.popup:
				u.audio.play(1, s)
				cb.call()
	)
	if label != "":
		txt(b, 9, 0, w - 18, h, label, sz, WHITE)
	return b


func line(label, col = NAVY, sz = 39):
	var l = txt(body, 8, y, 826, 72, label, sz, col)
	y += 75
	return l


func wide(label, cb, col = BLUE):
	var b = btn(body, 8, y, 826, 106, label, cb, col, 41)
	y += 128
	return b


func scroll(top, h):
	sc = u.place(root, ScrollContainer.new(), 45, top, 865, h)
	sc.mouse_filter = Control.MOUSE_FILTER_STOP
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.scroll_deadzone = 12
	body = Control.new()
	sc.add_child(body)
	body.mouse_filter = Control.MOUSE_FILTER_PASS
	y = 5


func build(ui):
	u = ui
	g = u.game
	s = u.state
	p = g.pets
	lang = int(s.en)
	cfg = u.pc
	root = u.popup
	goals = t(
		["Пассивно", "За тап", "Удача", "Опыт", "Баланс"],
		["Passive", "Per tap", "Luck", "XP", "Balanced"]
	)
	if u.page == 15:
		reveal()
		return
	if u.page == 16:
		u.row(
			(
				t("Время вне игры  ", "Time away  ")
				+ "%02d:%02d:%02d" % [s.away_secs / 3600, s.away_secs / 60 % 60, s.away_secs % 60]
			)
		)
		u.row(t("Эффективность  ", "Efficiency  ") + pct(s.away_rate))
		u.row("+" + N.unpack(s.pending_pay).detailed())
		u.row(
			t("Забрать", "Collect"),
			func():
				if p.collect():
					u.open(2),
			MINT
		)
		return
	if u.page == 17:
		if u.tab == 3:
			btn(root, 55, 184, 840, 116, t("К профилю", "Back"), u.open.bind(8, 0))
			scroll(326, 1138)
			profile()
		else:
			editor()
	elif u.page == 18:
		scroll(184, 1280)
		demo()
	else:
		for j in 2:
			btn(
				root,
				44 + 436 * j,
				181,
				424,
				119,
				t(["Мои питомцы", "Яйца"], ["My pets", "Eggs"])[j],
				go.bind(j * 2),
				BLUE if int(u.tab in [2, 6]) == j else "426ea9",
				44
			)
		match u.tab:
			0, 1:
				team()
			2:
				eggs()
			3:
				upgrade()
			4, 5, 6, 7, 8, 9:
				btn(root, 52, 325, 830, 110, t("Назад", "Back"), go.bind(2 if u.tab == 6 else 0))
				scroll(455, 1030)
				match u.tab:
					4:
						rewards()
					5:
						recommend()
					6:
						odds()
					7:
						replace_team()
					8:
						options()
					9:
						slots()
	if body:
		body.custom_minimum_size = Vector2(847, y + 36)


func go(tab):
	u.tab = tab
	u.open(1)


func short_percent(v):
	if v > 0 and v < .01:
		return pct(v)
	return (
		("≈" if absf(v - snappedf(v, .01)) > .0000001 else "")
		+ String.num(v, 2).replace(".", t(",", "."))
		+ "%"
	)


func pct(v):
	return String.num(v, 7).replace(".", t(",", ".")) + "%"


func nm(i):
	return C.NAMES[i][lang]


func rank_name(j):
	return g.R.RARITY[j][lang]


func color(i):
	return g.R.RARITY[C.RARITY[i]][2]


func effective(i, lv = -1, star = -1):
	var base = p.power(i, lv, star)
	return p.g.rabbit_percent(base) if C.SKILL[i] == "bank" else base


func ability(i, lv = -1, star = -1):
	return LABELS[C.SKILL[i]][lang] + " +" + pct(effective(i, lv, star))


func rate(i, lv = -1, star = -1):
	return String.num(p.base(i, lv, star), 6).replace(".", t(",", ".")) + t(" ₽/с", " ₽/s")


func stats(i):
	return (
		t("Ур. ", "Lv. ")
		+ str(s.pet_levels[i])
		+ "  ·  "
		+ t("Звёзды ", "Stars ")
		+ str(s.stars[i])
	)


func set_team(ids):
	if p.apply(ids):
		u.world.set_pets(s.active)
		go(0)


func slot_buy(n):
	if p.slot(n):
		go(0)
	else:
		u.flash(t("Проверьте уровень и баланс", "Check level and balance"), true)


func pin(i):
	if i in s.pinned:
		s.pinned.erase(i)
	elif i in s.active:
		s.pinned.append(i)
	g.save()
	go(0)


var grid_y = 0


func inspect(id):
	cfg.return_tab = 1 if u.tab == 1 else 0
	if is_instance_valid(sc):
		cfg.offset = sc.scroll_vertical
	u.select_pet(id)


func slots():
	for j in range(s.slots, 5):
		line(
			(
				t("Место ", "Slot ")
				+ str(j + 1)
				+ t("   ·   Уровень ", "   ·   Level ")
				+ str(p.SLOTS[j][0])
			)
		)
		var cost = N.new(p.SLOTS[j][1])
		var buy = wide(t("Купить за ", "Buy for ") + cost.fmt(), slot_buy.bind(j), MINT)
		if j == s.slots and s.level >= p.SLOTS[j][0]:
			u.offer(buy, cost)
		else:
			u.availability(buy, false)


func options():
	wide(t("Поиск и фильтры", "Search and filters"), go.bind(1))
	wide(t("Снять всех", "Clear team"), set_team.bind([]))
	wide(t("Стратегия · ", "Strategy · ") + goals[p.selected_goal], go.bind(5))
	if s.slots < 5:
		wide(t("Купить место", "Buy slot"), go.bind(9))
	for id in s.active:
		wide(
			(
				nm(id)
				+ (
					"   ·   " + t("Открепить", "Unpin")
					if id in s.pinned
					else "   ·   " + t("Закрепить", "Pin")
				)
			),
			pin.bind(id)
		)
	line(t("Итоговые бонусы", "Effective bonuses"), BLUE)
	if s.legacy_bank > 0:
		line(t("Прежний вклад  +", "Legacy income  +") + pct(s.legacy_bank * 100))
		if p.mods.has("bank"):
			line(t("Пушок · учтён больший бонус", "Snowball · higher bonus applies"))
	for key in p.mods:
		if key in LABELS and p.mods[key] > 0:
			line(
				(
					LABELS[key][lang]
					+ "   +"
					+ pct(g.rabbit_percent(p.mods[key]) if key == "bank" else p.mods[key])
				)
			)
	if g.team_scale(p.mods.raw) < 1.:
		line(
			(
				t("Вклад команды на старте · ", "Early team yield · ")
				+ String.num(g.team_scale(p.mods.raw) * 100, 2)
				+ "%"
			)
		)
	line(
		(
			t("База команды  ", "Team base  ")
			+ g.team_base().fmt()
			+ "  × "
			+ g.team_factor().fmt().trim_suffix(" ₽")
		)
	)


func quick_best():
	set_team(p.best(p.selected_goal))


func replace_team():
	line(t("Кого заменить?  Изменение дохода /с", "Replace whom?  Income change /s"))
	for j in s.active.size():
		var old = s.active[j]
		if old in s.pinned:
			wide(nm(old) + t(" · Открепить", " · Unpin"), pin.bind(old), "647994")
			continue
		var ids = s.active.duplicate()
		ids[j] = u.focus_id
		var diff = p.scores(ids)[0] - p.scores(s.active)[0]
		wide(
			(
				nm(old)
				+ "   "
				+ ("+" if diff >= 0 else "−")
				+ g.boost().mul(N.new(absf(diff))).detailed()
			),
			set_team.bind(ids)
		)


func select_member():
	cfg.offset = 0
	cfg.filter = 0
	cfg.query = ""
	go(1)


func team():
	# A higher-tier egg can be opened before adopting Ginger.
	if s.pets.is_empty():
		var cat = btn(root, 48, 342, 854, 270, "", inspect.bind(0), "e4eff7")
		u.picture(cat, "portrait0", 14, 6, 248, 248)
		txt(cat, 270, 24, 555, 105, nm(0), 61)
		txt(cat, 270, 130, 555, 89, "+" + rate(0), 49)
		u.pet_cost = txt(root, 45, 635, 860, 87, "", 43)
		u.update_cost()
		u.offer(
			btn(root, 54, 739, 840, 135, t("Купить за 5 ₽", "Buy for 5 ₽"), u.adopt, MINT, 49),
			N.new(C.COST)
		)
		grid_y = 930
	else:
		txt(
			root,
			45,
			312,
			856,
			76,
			(
				t("Команда ", "Team ")
				+ "%d/%d  ·  +" % [s.active.size(), s.slots]
				+ g.team_bonus().fmt(s.en)
				+ t("/с", "/s")
			),
			46
		)
		if s.active.is_empty() and s.pets:
			var note = u.box(root, 222, 401, 675, 152, "e9effb", 29)
			txt(
				note, 5, 11, 665, 60, t("Выбери питомца или нажми", "Choose a pet or tap"), 42, NAVY
			)
			txt(note, 5, 76, 665, 60, t("«Лучшая команда»", "“Best team”"), 43, BLUE)
		for j in mini(5, s.active.size() + 1):
			var x = 50 + j * 171
			if j < s.active.size():
				var id = s.active[j]
				var cell = btn(root, x, 401, 152, 152, "", inspect.bind(id), color(id))
				u.box(cell, 5, 5, 142, 142, "c8deed", 28)
				u.picture(cell, "portrait%d" % id, 5, 4, 142, 142)
			elif j < s.slots:
				btn(root, x, 401, 152, 152, "+", select_member, BLUE, 68)
			else:
				lock(btn(root, x, 401, 152, 152, "", go.bind(9), "617891"), 50, 42)
		btn(root, 47, 575, 696, 120, t("Лучшая команда", "Best team"), quick_best, BLUE, 42)
		btn(root, 758, 575, 140, 120, "•••", go.bind(8), "58708d", 49)
		grid_y = 725
	collection()


func lock(node, x, top):
	u.box(node, x + 7, top + 3, 35, 41, "516c98", 17, 6)
	u.box(node, x, top + 23, 50, 37, "ffc957", 9)
	u.box(node, x + 21, top + 32, 8, 18, NAVY, 4)


func collection():
	txt(root, 43, grid_y, 420, 72, t("Собрано ", "Collected ") + "%d / 31" % s.pets.size(), 44)
	u.box(root, 65, grid_y + 81, 378, 16, "cedde6", 8)
	u.clipped_fill(root, 65, grid_y + 81, 378, 16, MINT).size.x = (
		378 * s.pets.size() / float(C.NAMES.size())
	)
	var prize = btn(root, 487, grid_y, 408, 116, "", go.bind(4), "eae4fa")
	u.icon(prize, 5, 22, 12, 89)
	txt(prize, 108, 0, 292, 116, t("Награды", "Rewards"), 42)
	scroll(grid_y + 136, 1355 - grid_y)
	if s.pets and u.tab == 1:
		var field = u.place(body, LineEdit.new(), 7, 6, 323, 110)
		field.add_theme_font_override("font", u.F)
		field.add_theme_font_size_override("font_size", 40)
		field.add_theme_color_override("font_placeholder_color", Color("536884"))
		field.placeholder_text = t("Поиск", "Search")
		field.mouse_filter = Control.MOUSE_FILTER_STOP
		field.text = cfg.query
		field.text_changed.connect(filter_name)
		btn(
			body,
			343,
			6,
			240,
			110,
			t(["Обычно", "Уровень", "Доход"], ["Default", "Level", "Income"])[cfg.sorting],
			cycle.bind("sorting", 3),
			"536d89"
		)
		btn(
			body,
			595,
			6,
			240,
			110,
			t("Все", "All") if not cfg.filter else rank_name(cfg.filter - 1),
			cycle.bind("filter", 7),
			"536d89"
		)
	var started = Time.get_ticks_usec()
	var ids = C.visible(s.pets)
	if not s.pets:
		ids = ids.duplicate()
		ids.erase(0)
		cfg.query = ""
		cfg.filter = 0
		cfg.offset = 0
	if s.active.is_empty() and not cfg.sorting and s.pets:
		# Keep the adoption offer, then surface available portraits above locked cards.
		var ready = ids.filter(func(id): return id == 0 or id in s.pets)
		ids = ready + ids.filter(func(id): return id != 0 and not id in s.pets)
	if cfg.sorting:
		ids.sort_custom(
			func(a, b):
				if not a in s.pets:
					return false
				if not b in s.pets:
					return true
				return (
					s.pet_levels[a] > s.pet_levels[b] if cfg.sorting == 1 else p.base(a) > p.base(b)
				)
		)
	grid_times = [Time.get_ticks_usec() - started, 0, 0, 0]
	source_ids = ids
	filter_name(cfg.query)
	sc.get_v_scroll_bar().value_changed.connect(scroll_grid)
	sc.set_deferred("scroll_vertical", cfg.offset)


var grid_times = []
var source_ids = []
var matches = []
var first_row = -1
var header = 8
static var thumbs = {}


func filter_name(q):
	var stamp = Time.get_ticks_usec()
	if q != cfg.query:
		cfg.offset = 0
		sc.scroll_vertical = 0
	cfg.query = q
	header = 136 if s.pets and u.tab == 1 else 8
	matches.clear()
	for i in source_ids:
		if q != "" and (not i in s.pets or not q.to_lower() in nm(i).to_lower()):
			continue
		if cfg.filter and ((i != 0 and not i in s.pets) or C.RARITY[i] != cfg.filter - 1):
			continue
		matches.append(i)
	y = ceili(matches.size() / 3.) * 341 + 136
	body.custom_minimum_size = Vector2(847, y + 36)
	cfg.offset = clampi(cfg.offset, 0, maxi(0, y + 36 - int(sc.size.y)))
	first_row = -1
	grid_times[3] += Time.get_ticks_usec() - stamp
	scroll_grid(cfg.offset)


func scroll_grid(offset):
	if root != u.popup:
		return
	var start = maxi(0, floori((offset - header) / 341.))
	if start == first_row:
		return
	first_row = start
	var stamp = Time.get_ticks_usec()
	var prev = grid_times[2]
	var count = mini(matches.size() - start * 3, 9 if u.get_meta("probe", "") == "first" else 12)
	for slot in maxi(count, cards.size()):
		if slot >= cards.size():
			var button = btn(body, 0, 0, 267, 322, "", activate_cell.bind(slot), "e8f0f7")
			button.draw.connect(draw_cell.bind(slot))
			button.button_down.connect(arm_cell.bind(slot))
			cards.append({"b": button, "id": -1, "armed": -1, "tex": null})
		var cell = cards[slot]
		var b = cell.b
		cell.armed = -1
		cell.tex = null
		cell.id = -1
		b.disabled = true
		b.visible = slot < count
		if not b.visible:
			continue
		var idx = start * 3 + slot
		b.position = Vector2(6 + 280 * (idx % 3), header + 341 * (idx / 3))
		var i = matches[idx]
		if i == 0 or i in s.pets:
			cell.id = i
			b.disabled = false
			if u.get_meta("probe", "") != "blank":
				var t0 = Time.get_ticks_usec()
				if not thumbs.has(i):
					thumbs[i] = load("res://assets/thumbs/%d.png" % i)
				cell.tex = thumbs[i]
				grid_times[2] += Time.get_ticks_usec() - t0
		b.queue_redraw()
	grid_times[1] += Time.get_ticks_usec() - stamp - (grid_times[2] - prev)


func arm_cell(slot):
	cards[slot].armed = cards[slot].id


func activate_cell(slot):
	var cell = cards[slot]
	if cell.id >= 0 and cell.armed == cell.id:
		inspect(cell.id)


func caption(b, rect, text, sz, col):
	b.draw_string(
		u.F,
		rect.position + Vector2(0, rect.size.y * .5 + sz * .34),
		text,
		HORIZONTAL_ALIGNMENT_CENTER,
		rect.size.x,
		sz,
		Color(col)
	)


func draw_cell(slot):
	var c = cards[slot]
	var b = c.b
	var i = c.id
	if i < 0:
		b.draw_style_box(u.style("243961", 32), Rect2(0, 0, 267, 322))
		caption(b, Rect2(0, 7, 267, 164), "?", 132, "99b5dc")
		b.draw_arc(Vector2(133, 181), 15, PI, TAU, 16, Color("9fb9dc"), 6, true)
		b.draw_style_box(u.style("ffc957", 9), Rect2(109, 181, 48, 35))
		caption(b, Rect2(0, 220, 267, 81), t("Закрыто", "Hidden"), 38, WHITE)
		return
	b.draw_style_box(u.style("94b9d1", 24), Rect2(7, 7, 253, 182))
	if c.tex:
		b.draw_texture_rect(c.tex, Rect2(43, 4, 179, 179), false)
	b.draw_style_box(u.style(color(i), 5), Rect2(11, 179, 245, 10))
	caption(b, Rect2(5, 188, 257, 55), nm(i), 40, NAVY)
	if i == 0 and not s.pets.has(i):
		caption(b, Rect2(3, 245, 261, 68), u.status(i), 35, BLUE)
		return
	caption(b, Rect2(3, 245, 159, 68), t("Ур. ", "Lv. ") + str(s.pet_levels[i]), 36, NAVY)
	b.draw_texture_rect(preload("res://assets/petstar.svg"), Rect2(165, 258, 41, 41), false)
	caption(b, Rect2(209, 245, 42, 68), str(s.stars[i]), 37, NAVY)
	if i in s.active:
		var r = Rect2(34, 132, 199, 50)
		b.draw_style_box(u.style(MINT, 17), r)
		caption(b, r, t("В команде", "Active"), 32, WHITE)
	if i in s.new_pets:
		var r = Rect2(4, 0, 149, 51)
		b.draw_style_box(u.style(MINT, 19), r)
		caption(b, r, t("Новый!", "New!"), 32, WHITE)


func cycle(key, count):
	cfg.offset = 0
	cfg[key] = (cfg[key] + 1) % count
	go(u.tab)


func rewards():
	wide(t("К коллекции", "Collection"), go.bind(1))
	var rows = t(
		[
			"+5% к доходу питомцев",
			"Лесное яйцо",
			"+5% удачи",
			"Кристальное яйцо",
			"Рамка и +10% питомцам",
			"Повелитель питомцев · рамка · +10%"
		],
		[
			"+5% pet income",
			"Forest egg",
			"+5% luck",
			"Crystal egg",
			"Frame and +10% pets",
			"Pet Master · frame · +10%"
		]
	)
	for j in 6:
		var n = p.MILE[j]
		line("%d   ·   " % n + rows[j], NAVY, 37)
		if p.available(n):
			wide(t("Забрать", "Claim"), claim.bind(n), MINT)
		else:
			line(
				t("Получено", "Claimed") if n in s.badges else "%d / %d" % [s.pets.size(), n],
				"627da4"
			)


func claim(n):
	if p.reward(n):
		if s.receipt:
			u.open(15)
		else:
			go(4)


func recommend():
	line(t("Цель команды", "Team goal"))
	for j in 5:
		wide(goals[j], target.bind(j), MINT if j == p.selected_goal else BLUE)
	var ids = p.best(p.selected_goal)
	for i in ids:
		line(nm(i) + "  ·  " + ability(i), color(i), 35)
	var index = p.selected_goal
	var nums = []
	for team_ids in [s.active, ids]:
		var val = p.scores(team_ids)[index]
		nums.append(
			(
				g.boost().mul(N.new(val)).fmt()
				if index < 2
				else pct(val) if index < 4 else String.num(val, 3)
			)
		)
	line(t("Сейчас  ", "Now  ") + nums[0] + t("    Затем  ", "    Next  ") + nums[1])
	wide(t("Применить", "Apply"), set_team.bind(ids), MINT)


func target(j):
	p.selected_goal = j
	go(5)


func upgrade():
	if s.pets.is_empty():
		u.pet_card(0)
		return
	var id = u.focus_id if u.focus_id in s.pets else s.pets[0]
	btn(root, 48, 320, 273, 110, t("Назад", "Back"), u.select_pet.bind(id))
	txt(root, 333, 319, 553, 110, nm(id) + "  ·  " + stats(id), 43)
	scroll(462, 1038)
	var card = u.box(body, 7, y, 830, 248, WHITE, 38)
	u.picture(card, "portrait%d" % id, 8, 7, 230, 230)
	var star = s.stars[id]
	txt(
		card,
		245,
		12,
		562,
		78,
		(
			t("Жетоны ", "Tokens ")
			+ str(s.tokens)
			+ "   ·   "
			+ t("Копии ", "Copies ")
			+ str(s.copies[id])
		)
	)
	for j in 5:
		var star_img = TextureRect.new()
		star_img.texture = preload("res://assets/petstar.svg")
		(
			u.place(card, 265 + j * 102, 111, 89, 89, 89)
			if false
			else u.place(card, star_img, 265 + j * 102, 111, 89, 89)
		)
		if j >= star:
			star_img.modulate = Color(.47, .59, .78, .36)
		elif cfg.pulse and j == star - 1:
			star_img.pivot_offset = Vector2(44, 44)
			star_img.scale = Vector2.ONE * .1
			(
				star_img
				. create_tween()
				. tween_property(star_img, "scale", Vector2.ONE, .52)
				. set_trans(Tween.TRANS_BACK)
				. set_ease(Tween.EASE_OUT)
			)
	cfg.pulse = false
	y += 274
	for j in 4:
		btn(
			body,
			9 + j * 209,
			y,
			196,
			92,
			["×1", "×5", "×10", "MAX"][j],
			amount.bind(j),
			MINT if j == cfg.mode else BLUE
		)
	y += 110
	if s.pet_levels[id] == 50:
		line("MAX")
	else:
		training_id = id
		training_labels = [line("", BLUE, 38), line("", NAVY, 36), line("", VIOLET, 36)]
		training_button = wide(" ", train.bind(id), MINT)
		refresh_training()
	if star < 5:
		line(t("Звезда  ", "Star  ") + str(star) + "  >  " + str(star + 1), VIOLET, 38)
		line(rate(id) + "   >   " + rate(id, -1, star + 1))
		line(ability(id) + "  >  " + pct(effective(id, -1, star + 1)), VIOLET, 36)
		var star_button = wide(
			(
				t("Повысить звезду · копии", "Star up · copies")
				+ "   %d / %d" % [s.copies[id], 2 << star]
			),
			promote.bind(id),
			MINT
		)
		u.availability(star_button, p.ready_star(id))
	else:
		line(t("5 звёзд · новые копии дают жетоны", "5 stars · copies become tokens"))
	line(
		t(
			"Жетон автоматически оплачивает 25% уровня",
			"One token automatically pays 25% per level"
		),
		NAVY,
		31
	)


var training_button
var training_id
var training_labels
var last_count = -1
var next_quote


func refresh_training():
	if not is_instance_valid(training_button):
		return
	var id = training_id
	if not next_quote or cfg.mode == 3:
		next_quote = p.quote(id, [1, 5, 10, -1][cfg.mode])
	var q = next_quote
	u.availability(training_button, q.count > 0 and g.money.cmp(q.cost) >= 0)
	if q.count == last_count:
		return
	last_count = q.count
	u.fit(
		training_labels[0],
		t("Уровень  ", "Level  ") + str(s.pet_levels[id]) + "  >  " + str(q.level),
		38
	)
	u.fit(training_labels[1], rate(id) + "   >   " + rate(id, q.level), 36)
	u.fit(training_labels[2], ability(id) + "   >   " + pct(effective(id, q.level)), 36)
	var caption = (
		t("Уровень ", "Level ")
		+ str(q.level)
		+ "  ·  "
		+ q.cost.fmt()
		+ ("  (-%d)" % q.tokens if q.tokens else "")
	)
	if q.count == 0:
		caption = t("Нужно ", "Need ") + p.quote(id, 1).cost.fmt()
	u.fit(training_button.get_child(0), caption, 41)


func amount(j):
	cfg.mode = j
	go(3)


func choose(id):
	u.focus_id = id
	go(3)


func train(id):
	if p.level_up(id, [1, 5, 10, -1][cfg.mode]):
		go(3)
	else:
		u.flash(t("Недостаточно средств", "Not enough funds"), true)


func promote(id):
	if p.star(id):
		cfg.pulse = true
		u.audio.play(4, s)
		go(3)
	else:
		u.flash(t("Нужны дубликаты", "More copies needed"), true)


func model(k, top, h):
	var holder = u.box(root, 56, top, 838, h, "dcecf2", 42)

	viewport = SubViewport.new()
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.size = Vector2i(619, 401)
	holder.add_child(viewport)
	var cam = Camera3D.new()
	viewport.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 3.24
	cam.position = Vector3(0, .71, 6.)
	cam.rotation.x = -.1
	var light = DirectionalLight3D.new()
	viewport.add_child(light)
	light.rotation = Vector3(-.58, -.54, 0)
	light.light_energy = 1.5
	var fill = DirectionalLight3D.new()
	viewport.add_child(fill)
	fill.rotation = Vector3(.2, .8, 0)
	fill.light_energy = .61
	egg_model = preload("res://scripts/shell.gd").new()
	viewport.add_child(egg_model)
	egg_model.setup(k)
	var w = roundi(h * 619. / 401.)
	var image = u.place(holder, TextureRect.new(), (838 - w) * .5, 0, w, h)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.texture = viewport.get_texture()
	return holder


func chance(table, j):
	if g.demo and p.force in range(6):
		return 100. if p.force == j else 0.
	return table.weights[j] * 100. / table.total


var rail
var tray
var quantities = []
var action_label
var subtitle
var title
var wallet
var deficit
var due
var buy_button
var affordable = null
var stage_art


func decorate(holder, k):
	stage_art = u.place(
		holder, preload("res://scripts/dais.gd").new(), 0, 0, holder.size.x, holder.size.y
	)
	holder.move_child(stage_art, 0)
	tint(holder, k)


func tint(holder, k):
	stage_art.theme_id = k
	stage_art.queue_redraw()
	holder.add_theme_stylebox_override(
		"panel", u.style(Color(stage_art.TONES[k]).lightened(.76), 42)
	)


func eggs():
	var k = cfg.egg
	tray = model(k, 540, 352)
	decorate(tray, k)
	rail = u.place(root, preload("res://scripts/egg_rail.gd").new(), 42, 313, 866, 580)
	rail.clip_contents = true
	rail.strip = u.place(rail, Control.new(), 0, 0, 1830, 216)
	for j in 6:
		var available = E.unlocked(s, j)
		if available and not j in s.egg_seen:
			s.egg_seen.append(j)
		var b = u.box(
			rail.strip, j * 304, 3, 292, 207, Color(stage_art.TONES[j]).lightened(.79), 33, 0, 5
		)
		b.pivot_offset = b.size * .5
		u.picture(b, "shell%d" % j, 73, 0, 145, 145)
		txt(b, 3, 136, 286, 68, E.NAMES[j][lang], 39)
		if not available:
			lock(b, 16, 19)
	rail.offset = k * 304
	rail.settled.connect(select_egg)
	if u.trace:
		rail.gesture.connect(
			func():
				u.trace.gestures += 1
				u.trace.mark("drag")
		)
		rail.settled.connect(func(_i): u.trace.publish())
	wallet = txt(root, 590, 549, 293, 76, "", 42)
	if p.mods.luck > 0:
		txt(root, 60, 549, 264, 76, "✦ +" + pct(p.mods.luck), 38, MINT)
	title = txt(root, 42, 894, 866, 69, "", 49)
	subtitle = txt(root, 42, 962, 866, 62, "", 37, "49637e")
	for j in 3:
		quantities.append(
			btn(root, 48 + 287 * j, 1033, 274, 108, ["×1", "×3", "×10"][j], batch.bind(j), BLUE, 45)
		)
	btn(root, 48, 1159, 852, 119, t("Шансы выпадения", "Drop chances"), go.bind(6), BLUE, 41)
	deficit = txt(root, 46, 1278, 858, 60, "", 38)
	buy_button = btn(root, 49, 1342, 852, 135, "", confirm, MINT)
	buy_button.button_down.connect(func(): blocked_press = rail.busy())
	action_label = txt(buy_button, 12, 0, 828, 135, "", 47, WHITE)
	batch(cfg.batch)


var blocked_press = false


func confirm():
	if not rail.busy() and due and affordable and not blocked_press:
		buy(cfg.egg, [1, 3, 10][cfg.batch], s.revision)


func refresh_wallet():
	if not is_instance_valid(wallet):
		return
	u.fit(wallet, g.money.fmt(), 43)
	if due:
		var enough = g.money.cmp(due) >= 0
		u.fit(
			deficit, "" if enough else t("Не хватает ", "Need ") + due.sub(g.money).detailed(), 39
		)
		if affordable != enough:
			affordable = enough
			u.availability(buy_button, enough)


func select_egg(j):
	if j == cfg.egg:
		return
	cfg.egg = j
	cfg.pool = -1
	egg_model.free()
	egg_model = preload("res://scripts/shell.gd").new()
	viewport.add_child(egg_model)
	egg_model.setup(j)
	tint(tray, j)
	batch(cfg.batch)


func batch(j):
	cfg.batch = j
	if u.trace:
		u.trace.publish()
	for i in 3:
		var b = quantities[i]
		for mode in ["normal", "hover"]:
			b.add_theme_stylebox_override(
				mode, u.skin.action_surface(BLUE, 30) if j == i else u.style("e5ebf2", 30)
			)
		b.get_child(0).add_theme_color_override("font_color", Color(WHITE if j == i else NAVY))
	var k = cfg.egg
	var n = [1, 3, 10][j]
	var cost = N.new(E.COST[k] * n)
	var available = E.unlocked(s, k)
	due = cost if available else null
	affordable = null
	u.fit(
		title,
		(
			E.NAMES[k][lang]
			+ "  ·  "
			+ t(
				["Керамика", "Поляна", "Чеканка", "Грани льда", "Бархат", "Эмаль"],
				["Porcelain", "Meadow", "Minted", "Ice facets", "Velvet", "Enamel"]
			)[k]
		),
		48
	)
	var table = p.table(k)
	var best = 5
	while best > 0 and not chance(table, best):
		best -= 1
	u.fit(subtitle, rank_name(best) + "  ·  " + short_percent(chance(table, best)), 38)
	if available:
		u.fit(action_label, t("Открыть %d за ", "Open %d for ") % n + cost.detailed(), 47)
	else:
		u.availability(buy_button, false)
		u.fit(
			action_label,
			(
				t("Купите Рыжика", "Buy Ginger")
				if not k
				else t("Достигните этапа ", "Reach ") + g.face(E.STAGE[k])
			),
			43
		)
		u.fit(deficit, "", 38)
	refresh_wallet()


func expand_group(j):
	cfg.pool = -1 if cfg.pool == j else j
	go(6)


func odds():
	var k = cfg.egg
	var table = p.table(k)
	line(
		(
			E.NAMES[k][lang]
			+ ("   ·   " + t("Удача +", "Luck +") + pct(p.mods.luck) if p.mods.luck > 0 else "")
		),
		BLUE,
		45
	)
	line(t("Базовый шанс   /   С учётом удачи", "Base chance   /   With luck"))
	for j in 6:
		var pool = table.pools[j]
		var value = chance(table, j)
		var label = rank_name(j) + "   " + pct(E.WEIGHTS[k][j] * .01) + " / " + pct(value)
		if not value or not pool:
			line(label, "768592")
			continue
		wide(label, expand_group.bind(j), "456387")
		var count = 0
		for id in pool:
			if not id in s.pets:
				count += 1
		var each = pct(value / pool.size())
		if count:
			line(t("Неизвестных %d · по ", "Unknown %d · each ") % count + each)
		if cfg.pool == j:
			for id in pool:
				if id in s.pets:
					line(nm(id) + "   " + each)


func buy(k, n, rev):
	var now = Time.get_ticks_usec()
	if p.hatch(k, n, rev):
		if u.trace:
			u.trace.mark("purchase")
			u.trace.begin = now
			u.trace.attempts += 1
			if rail and rail.busy():
				u.trace.mistakes += 1
			u.trace.record("roll", p.roll_us * .001)
			u.trace.after_draw("opening", now)
		var start = Time.get_ticks_usec()
		if is_instance_valid(tray) and k == egg_model.k:
			# Keep the existing render target attached and sized throughout. A new
			# Viewport texture or GL framebuffer here stalls the purchase frame.
			for child in root.get_children():
				if child is Control and child.get_index() > get_index() and child != tray:
					child.hide()
			u.page = 15
			u.tab = 0
			u.fit(u.popup_title, u.title(15), 60)
			reveal()
		else:
			u.open(15)
		if is_instance_valid(u.trace):
			u.trace.record("view", (Time.get_ticks_usec() - start) * .001)
			u.trace.publish()
	else:
		u.flash(t("Проверьте баланс и хранилище", "Check balance and storage"), true)


func reveal():
	if not s.receipt:
		u.open(1)
		return
	var top = s.receipt[0]
	for hit in s.receipt:
		if C.RARITY[int(hit[0])] > C.RARITY[int(top[0])]:
			top = hit
	var id = int(top[0])
	var k = int(top[2])
	cfg.egg = k
	if not is_instance_valid(tray):
		txt(root, 48, 1318, 852, 100, t("Награда уже получена", "Already collected"), 39, MINT)
		results(id)
		return
	tray.position.y = 192
	tray.size.y = 542
	stage_art.size.y = 542
	stage_art.queue_redraw()
	var pic = tray.get_child(-1)
	pic.position.x = 0
	pic.size = Vector2(838, 542)
	skip = btn(root, 221, 780, 510, 135, t("Пропустить", "Skip"), results.bind(id), "506889", 46)
	# Fallback for a failed model import. Ordinary completion comes from the shell.
	var guard = Timer.new()
	guard.one_shot = true
	root.add_child(guard)
	guard.start(6.)
	guard.timeout.connect(results.bind(id))
	egg_model.cracked.connect(
		func():
			u.audio.play(14, s)
			if s.vibrate and OS.has_feature("mobile") and not s.few:
				Input.vibrate_handheld(18)
	)
	egg_model.revealed.connect(results.bind(id))
	egg_model.hatch(id, u.trace)
	u.audio.play(8 + k, s)
	if s.few:
		egg_model.elapsed = 1.45
		egg_model.has_cracked = true


var skip


func results(id):
	if opened or not is_instance_valid(u) or root != u.popup or u.page != 15:
		return
	opened = true
	if u.trace:
		u.trace.mark("results")
		if u.trace.begin:
			u.trace.record("until result", (Time.get_ticks_usec() - u.trace.begin) * .001)
			u.trace.begin = 0
		u.trace.publish()
	if skip:
		skip.hide()
	if not egg_model or not egg_model.pet or not is_instance_valid(egg_model.pet.sk):
		if viewport:
			viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
			viewport.process_mode = Node.PROCESS_MODE_DISABLED
			viewport.get_parent().hide()
		u.picture(root, "portrait%d" % id, 245, 222, 462, 462)
	elif egg_model.elapsed < 1.6:
		egg_model.elapsed = 1.65
		egg_model._process(0.)
	u.audio.play(4 if C.RARITY[id] >= 4 else 6, s)
	if s.receipt.size() > 1:
		scroll(758, 398)
		for j in s.receipt.size():
			var hit = s.receipt[j]
			var i = int(hit[0])
			var col = j % 3
			var x = 12 + col * 277 + (277 if j == 9 else 0)
			var cell = btn(
				body,
				x,
				12 + 390 * (j / 3),
				264,
				367,
				"",
				u.select_pet.bind(i),
				Color(color(i)).lightened(.66)
			)
			u.picture(cell, "portrait%d" % i, 21, 4, 222, 222)
			txt(cell, 1, 227, 262, 62, nm(i), 43)
			txt(
				cell,
				1,
				290,
				262,
				62,
				(
					t("Новый", "New")
					if hit[1]
					else ("%d/%d" % [s.copies[i], 2 << s.stars[i]] if s.stars[i] < 5 else "MAX")
				),
				39
			)
		body.custom_minimum_size = Vector2(847, ceilf(s.receipt.size() / 3.) * 390 + 16)
	else:
		txt(root, 24, 735, 902, 79, nm(id) + "  ·  " + rank_name(C.RARITY[id]), 53)
		txt(root, 22, 815, 904, 73, C.BREEDS[id][lang] + "   ·   " + rate(id), 43)
		txt(root, 26, 887, 898, 74, ability(id), 43, BLUE)
		var status = (
			t("Новый!", "New!")
			if s.receipt[0][1]
			else (
				t("Копия", "Copy")
				+ "  ·  "
				+ ("%d / %d" % [s.copies[id], 2 << s.stars[id]] if s.stars[id] < 5 else "MAX")
			)
		)
		txt(root, 40, 964, 870, 79, status, 48, MINT)
		if s.receipt[0][1]:
			btn(root, 64, 1047, 822, 110, t("В команду", "Equip"), result_equip.bind(id), MINT, 48)
	btn(root, 65, 1173, 820, 121, t("Готово", "Done"), done, BLUE, 45)


func result_equip(id):
	s.receipt.clear()
	g.save()
	u.focus_id = id
	if s.active.size() < s.slots:
		u.equip(id)
	else:
		u.open(1, 7)


func done():
	s.receipt.clear()
	g.save()
	u.open(1, 2)
	if u.trace:
		u.trace.publish()


func profile():
	for n in p.MILE:
		if not n in s.badges:
			line(t("До награды · ", "Reward · ") + "%d / %d" % [mini(s.pets.size(), n), n], MINT)
			break
	var rows = t(
		[
			"Уникальные",
			"Открыто яиц",
			"Дубликаты",
			"Легендарные",
			"Мифические",
			"Макс. уровень",
			"Пять звёзд",
			"Доход команды",
			"Удача",
			"Минут в игре"
		],
		[
			"Unique pets",
			"Eggs",
			"Copies",
			"Legendary",
			"Mythic",
			"Highest level",
			"Five stars",
			"Team income",
			"Luck",
			"Minutes played"
		]
	)
	var values = [
		s.pets.size(),
		s.opened,
		s.duplicates,
		s.pets.filter(func(id): return C.RARITY[id] == 4).size(),
		s.pets.filter(func(id): return C.RARITY[id] == 5).size(),
		s.pet_levels.max() if s.pets else 0,
		s.stars.count(5),
		g.team_bonus().fmt(s.en) + t("/с", "/s"),
		pct(p.mods.luck),
		int(s.playtime / 60)
	]
	if 30 in s.badges:
		line(t("Повелитель питомцев", "Pet Master"), VIOLET, 51)
	for i in rows.size():
		line(rows[i] + "    ·    " + str(values[i]))


func choose_face(j):
	if u.frame_mode:
		u.draft_frame = j
	else:
		u.draft_id = j
	u.open(17, 0)


func editor_tab(frames):
	u.frame_mode = frames
	u.open(17, 0)


func editor():
	u.face(root, 282, 196, 386, u.draft_id, u.draft_frame)
	for i in 2:
		btn(
			root,
			47 + i * 434,
			614,
			421,
			120,
			t(["Аватары", "Рамки"], ["Avatars", "Frames"])[i],
			editor_tab.bind(i == 1),
			BLUE if int(u.frame_mode) == i else "657991",
			46
		)
	scroll(769, 546)
	var ids = (
		[-1] + s.pets
		if not u.frame_mode
		else [0] + [25, 30].filter(func(j): return j in s.badges) + s.book.frames
	)
	for j in ids.size():
		var id = ids[j]
		var selected = (u.draft_frame if u.frame_mode else u.draft_id) == id
		var cell = btn(
			body,
			6 + 210 * (j % 4),
			9 + 212 * (j / 4),
			194,
			194,
			"",
			choose_face.bind(id),
			BLUE if selected else "deebf2"
		)
		u.face(cell, 10, 10, 174, u.draft_id if u.frame_mode else id, id if u.frame_mode else 0)
	y = ceili(ids.size() / 4.) * 212
	btn(root, 54, 1344, 309, 127, t("Отмена", "Cancel"), u.open.bind(8, 0), "617591", 42)
	btn(root, 384, 1344, 510, 127, t("Сохранить", "Save"), u.commit_face, MINT, 46)


func demo():
	if not g.demo:
		return
	wide(t("Открыть 31 питомца и 6 яиц", "All 31 pets and six eggs"), unlock, MINT)
	wide(t("Выбрать питомцев", "Select pets"), u.open.bind(1))
	wide(
		t("G · Тест коллекции", "G · Collection test"),
		func(): preload("res://scripts/grid_probe.gd").new().start(u)
	)
	wide(t("5 крупных", "Five large pets"), set_team.bind([4, 25, 27, 28, 29]))
	wide(t("5 мелких", "Five small pets"), set_team.bind([2, 6, 8, 9, 10]))
	wide(t("Тест FPS", "FPS test"), u.open.bind(13))
	wide(t("Офлайн · 4 часа", "Offline · 4 hours"), simulate)
	line(t("Редкость · только демо", "Rarity override · demo only"))
	for i in range(-1, 6):
		wide(
			t("Случайно", "Random") if i < 0 else rank_name(i),
			force.bind(i),
			MINT if p.force == i else VIOLET
		)
	var id = u.focus_id
	if id in s.pets:
		line(nm(id) + "  ·  " + stats(id))
		for lv in [1, 25, 50]:
			wide(t("Уровень ", "Level ") + str(lv), edit.bind(id, lv, -1))
		for star in 6:
			wide(t("Звёзды ", "Stars ") + str(star), edit.bind(id, -1, star))


func edit(i, lv, star):
	if not g.demo:
		return
	if lv > 0:
		s.pet_levels[i] = lv
	else:
		s.stars[i] = star
	s.copies[i] = 62
	p.refresh()
	u.open(1)
	u.set_tab(3)


func simulate():
	if not g.demo:
		return
	s.away_secs = 14400
	s.away_rate = p.offline_rate()
	s.pending_pay = g.passive().mul(N.new(144 * s.away_rate)).pack()
	u.open(16)


func force(j):
	if not g.demo:
		return
	p.force = j
	u.open(1, 2)


func unlock():
	if not g.demo:
		return
	s.pets = range(C.NAMES.size())
	s.tutorial = true
	s.cat_notice = true
	s.slots = 5
	s.level = maxi(s.level, 35)
	g.money = N.new(1e14)
	u.controller.stage_demo(13)
	u.open(1, 1)
