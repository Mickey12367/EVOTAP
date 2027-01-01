extends RefCounted
const E = preload("res://scripts/evolution.gd")
const Atlas = preload("res://scripts/atlas.gd")
const INK = "192e50"
const PURPLE = "593fac"
const SOFT = "576880"


static func amount(u, n):
	return u.combo_number(E.multiplier(n))


static func value(u, id, n):
	var v = E.ITEMS[id][3] * n
	var number = u.game.N.decimal(v, 2, u.state.en)
	match id:
		"start":
			return u.game.N.new(E.BASE * v).fmt(u.state.en)
		"time":
			return (
				(
					String
					. num((u.game.offline_limit() - E.value(u.state, "time") + v) / 3600., 1)
					. trim_suffix(".0")
					. replace(".", u.tr2(",", "."))
				)
				+ u.tr2(" ч", " h")
			)
		"crit":
			return "+" + number + u.tr2(" п.п.", " pp")
		"cost":
			return "0%" if n == 0 else "−" + number + "%"
	return "+" + number + "%"


const HELP = {
	"tap":
	[
		"Доход за тап",
		"Per tap",
		"Увеличивает доход каждого ручного нажатия.",
		"Increases the income from each manual tap."
	],
	"rate":
	[
		"Пассивный доход",
		"Passive income",
		"Усиливает доход питомцев, автокликера, предприятий и бура.",
		"Boosts pets, auto tap, businesses and drill."
	],
	"crit":
	[
		"Шанс крита · проц. пункты",
		"Crit chance · points",
		"Каждый уровень добавляет 0,5 процентного пункта. Например, шанс 2% станет 2,5%. В городе предел — 99%.",
		"Adds 0.5 percentage points per level. A 2% chance becomes 2.5%. Town cap is 99%."
	],
	"luck":
	[
		"Вес редких исходов",
		"Rare outcome weight",
		"Повышает вес редких и более ценных исходов. Сумма шансов остаётся 100%. Нулевые шансы не меняются.",
		"Increases the relative weight of rare and higher tiers. The total stays at 100%. Zero chances stay zero."
	],
	"time":
	[
		"Лимит офлайна",
		"Offline limit",
		"Добавляет 30 минут за уровень. Здесь указан общий лимит с учётом «Долгой смены».",
		"Adds 30 minutes per level. The total shown includes Long shift."
	],
	"site":
	[
		"Доход предприятий",
		"Business income",
		"Повышает доход открытых предприятий во всех следующих забегах и в текущем.",
		"Increases the income of operating businesses in this run and future runs."
	],
	"start":
	[
		"При следующем перерождении",
		"At the next rebirth",
		"Каждый уровень добавляет 0,50 ₽ к стартовому балансу при следующем и каждом дальнейшем перерождении. Текущий баланс не изменится.",
		"Adds ₽0.50 per level to the starting wallet at your next and all later rebirths. Your current wallet stays unchanged."
	],
	"xp":
	[
		"Опыт игрока",
		"Player XP",
		"Повышает получаемый опыт. Дробные части опыта накапливаются.",
		"Boosts player XP. Fractional points carry over."
	],
	"cost":
	[
		"Цены магазина",
		"Shop prices",
		"Снижает стоимость обычных улучшений в магазине. Минимальная цена — 1 копейка.",
		"Reduces regular shop prices. The minimum price is 1 kopek."
	],
	"chain":
	[
		"Активная серия",
		"Active streak",
		"Усиливает множитель активной серии. Без серии множитель остаётся ×1.",
		"Boosts the active streak multiplier. Without a streak it stays at ×1."
	]
}


static func shop(u, offset = 0):
	var s = u.state
	var header = u.box(u.popup, 54, 190, 842, 134, "eee8ff", 34)
	Atlas.gem(u, header, 25, 16, 102)
	u.text_at(header, 128, 10, 241, 53, 38, u.tr2("Кристаллы", "Crystals"), PURPLE)
	var balance = u.label(header, "", 128, 60, 241, 62, 47, INK)
	u.box(header, 386, 21, 3, 92, "cfc6f2", 1)
	u.text_at(header, 393, 9, 443, 55, 38, u.tr2("Бонус перерождений", "Rebirth bonus"), PURPLE)
	u.text_at(header, 393, 61, 443, 63, 48, amount(u, s.rebirths), INK)
	var body = Atlas.scroll(u, 341, 1160)
	body.get_parent().vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	u.shop_body = body
	body.set_meta("balance", balance)
	body.custom_minimum_size = Vector2(894, E.ITEMS.size() * 230 + 10)
	var rows = {}
	var i = 0
	for id in E.ITEMS:
		var r = E.ITEMS[id]
		var row = u.box(body, 25, 8 + 230 * i, 844, 215, "eff3fa" if i % 2 == 0 else "f5f0e9", 30)
		var title = u.button(row, 5, 2, 583, 136, "00000000", explain.bind(u, body, id), 24)
		title.mouse_filter = Control.MOUSE_FILTER_PASS
		u.text_at(title, 18, 8, 481, 61, 45, r[int(s.en)], INK).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var mark = u.box(title, 504, 13, 48, 48, "dcd6f7", 24)
		u.label(mark, "i", 0, 0, 48, 48, 36, PURPLE)
		u.text_at(title, 18, 74, 567, 53, 36, HELP[id][int(s.en)], SOFT).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var pair = u.values_line(row, 23, 136, 380, 62, 40, PURPLE)
		var lv = u.label(row, "", 402, 136, 173, 62, 34, SOFT)
		var buy = u.button(row, 601, 40, 220, 136, u.MINT, order.bind(u, body, id), 31)
		buy.mouse_filter = Control.MOUSE_FILTER_PASS
		var gem = Atlas.gem(u, buy, 22, 29, 78)
		var price = u.label(buy, "", 100, 0, 96, 136, 49, u.WHITE)
		rows[id] = {"level": lv, "pair": pair, "buy": buy, "price": price, "gem": gem}
		i += 1
	body.set_meta("rows", rows)
	refresh(u, body)
	body.get_parent().set_deferred("scroll_vertical", offset)


static func refresh(u, body):
	var s = u.state
	u.fit(body.get_meta("balance"), str(int(s.energy)), 47)
	var rows = body.get_meta("rows")
	for id in E.ITEMS:
		var cell = rows[id]
		var n = E.level(s, id)
		var cap = E.ITEMS[id][2]
		var full = n >= cap
		cell.level.text = u.tr2("Ур. ", "Lv. ") + "%d/%d" % [n, cap]
		cell.pair.display(value(u, id, n), "" if full else value(u, id, n + 1))
		cell.gem.visible = not full
		cell.price.position.x = 0 if full else 100
		cell.price.size.x = 220 if full else 96
		var price = E.price(id, n)
		u.fit(cell.price, u.tr2("Макс.", "Max") if full else str(price), 42 if full else 49)
		u.availability(cell.buy, not full and price <= s.energy, 31)


static func explain(u, body, id):
	if u.page != 19 or u.shop_body != body or u.transaction or u.popup.has_node("Explanation"):
		return
	var shade = u.box(u.popup, 0, 0, 950, 1560, "101e42a8", 56)
	shade.name = "Explanation"
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	var panel = u.box(shade, 56, 364, 838, 826, "fffbf3", 45, 2, 15)
	u.text_at(panel, 23, 40, 792, 85, 56, E.ITEMS[id][int(u.state.en)], INK)
	var n = E.level(u.state, id)
	var pair = u.values_line(panel, 30, 133, 778, 83, 56, PURPLE, true)
	pair.display(value(u, id, n), value(u, id, n + 1) if n < E.ITEMS[id][2] else "")
	var scope = (
		u.tr2("Оба мира", "Both worlds")
		if id in ["tap", "rate", "time", "crit", "chain", "xp"]
		else u.tr2("Только город", "Town only")
	)
	u.text_at(panel, 22, 223, 794, 56, 41, scope, PURPLE)
	var text = u.label(panel, HELP[id][2 + int(u.state.en)], 44, 282, 750, 320, 39, INK)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var ok = u.action(panel, 54, 642, 730, 139, u.tr2("Понятно", "Got it"), shade.queue_free)
	ok.get_parent().grab_focus()


static func order(u, body, id):
	purchase(u, body, id, E.level(u.state, id), E.run_id(u.state))


static func purchase(u, body, id, n, token):
	if (
		u.page != 19
		or body != u.shop_body
		or not body.is_visible_in_tree()
		or u.transaction
		or u.popup.has_node("Explanation")
	):
		return
	if E.level(u.state, id) != n or n >= E.ITEMS[id][2] or u.state.energy < E.price(id, n):
		return
	u.transact(
		func():
			if E.buy(u.game, id, n, token):
				refresh(u, body)
				u.refresh()
				u.audio.play(2, u.state)
			else:
				u.save_warning()
	)


static func confirm(u):
	var s = u.state
	var n = s.rebirths
	var hero = u.box(u.popup, 52, 198, 846, 266, "292350", 41)
	u.text_at(hero, 18, 14, 810, 58, 39, u.tr2("Бонус перерождений", "Rebirth bonus"), "dcd6ff")
	u.values_line(hero, 46, 68, 754, 107, 86, "ffdf87", true).display(
		amount(u, n), amount(u, n + 1)
	)
	Atlas.gem(u, hero, 201, 178, 78)
	u.text_at(
		hero,
		283,
		178,
		403,
		74,
		45,
		"+%d " % E.grant(n + 1) + u.tr2("к энергии", "energy"),
		"efe5ff"
	)
	var details = [
		[u.tr2("Сохранятся", "Kept"), "06775c"],
		[u.tr2("Уровень, опыт, питомцы и команда", "Level, XP, pets and team"), INK],
		[u.tr2("Управляющие, награды и коллекция", "Managers, rewards and collection"), INK],
		[u.tr2("Энергия и постоянные улучшения", "Energy and permanent upgrades"), INK],
		[u.tr2("Начнутся заново", "Reset"), "a83b45"],
		[u.tr2("Двор, деньги, магазин и бизнес", "Yard, money, shop and businesses"), INK],
		[u.tr2("Серия и временные бонусы", "Streak and temporary bonuses"), INK]
	]
	for i in details.size():
		var a = details[i]
		var top = 484 + i * 71 + (24 if i >= 4 else 0)
		u.text_at(u.popup, 55, top, 840, 68, 49 if i in [0, 4] else 41, a[0], a[1])
	var note = u.box(u.popup, 50, 1025, 850, 147, "eee8ff", 32)
	u.text_at(
		note,
		10,
		5,
		830,
		66,
		41,
		(
			u.tr2("Старт с 1 копейки · баланс ", "Start at 1 kopek · wallet ")
			+ u.game.N.new(E.BASE * E.value(s, "start")).fmt(s.en)
		),
		PURPLE
	)
	u.text_at(
		note,
		10,
		71,
		830,
		60,
		37,
		(
			u.tr2("Откроется вход в карьер", "Unlocks the quarry")
			if not E.unlocked(s, 1)
			else u.tr2("Открытые миры сохранятся", "Unlocked worlds are kept")
		),
		PURPLE
	)
	var token = E.run_id(s)
	u.action(
		u.popup,
		54,
		1202,
		842,
		142,
		u.tr2("Подтвердить перерождение", "Confirm rebirth"),
		u.confirm_birth.bind(token),
		u.MINT
	)
	var stay = u.button(u.popup, 54, 1363, 842, 135, "eaf0f9", u.open.bind(2), 30)
	u.text_at(stay, 10, 0, 822, 135, 46, u.tr2("Остаться", "Stay here"), INK)


static func demo(u):
	if not u.game.demo:
		return
	var labels = u.tr2(
		[
			"До первого · 1 эволюция",
			"Открыть портал",
			"Второй забег",
			"5 перерождений",
			"10 перерождений",
			"100 перерождений",
			"Магазин · 100 кристаллов"
		],
		[
			"One evolution left",
			"Open the portal",
			"Second run",
			"5 rebirths",
			"10 rebirths",
			"100 rebirths",
			"Shop · 100 crystals"
		]
	)
	for i in labels.size():
		u.action(
			u.popup,
			54,
			210 + 163 * i,
			842,
			135,
			labels[i],
			preview.bind(u, i),
			u.MINT if i == 1 else u.BLUE
		)
	u.action(u.popup, 54, 1373, 842, 134, u.tr2("Назад", "Back"), u.open.bind(12, 0), "62748d")


static func preview(u, i):
	if not u.game.demo:
		return
	var m = u.controller
	var en = u.state.en
	var settings = {}
	for key in [
		"quality", "auto_quality", "scale3d", "few", "fx", "fps", "volume", "vibrate", "show_fps"
	]:
		settings[key] = u.state[key]
	m.start(true, false, true)
	var g = m.game
	var s = g.state
	s.merge(settings, true)
	s.en = en
	s.tutorial = true
	s.level = 100
	s.claimed = range(2, 101)
	s.pets = [0]
	s.active = [0]
	s.cycles["0"] = [0, 0, 1, 5, 10, 100, 1][i]
	E.normalize(s)
	s.energy = 100 if i == 6 else 5 if i >= 2 else 0
	if i < 2:
		g.earn(g.N.new(g.C.DENOMINATIONS.back()[4]))
		s.businesses = {"bank": 25}
		s.last_site = "bank"
	elif i > 2:
		s.archive = g.N.new(g.C.DENOMINATIONS.back()[4] * s.rebirths).pack()
	g.pets.refresh()
	m.ui.build()
	m.stage_demo([14, 15, 1, 15, 15, 15, 1][i])
	if i == 1:
		m.ui.open(20)
	if i == 6:
		m.ui.open(19)
