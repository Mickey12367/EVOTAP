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
	var number = String.num(v, 2).trim_suffix(".0").replace(".", u.tr2(",", "."))
	match id:
		"start":
			return u.game.N.new(E.BASE * v).fmt()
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


static func shop(u, offset = 0):
	var s = u.state
	var header = u.box(u.popup, 54, 190, 842, 134, "eee8ff", 34)
	Atlas.gem(u, header, 26, 13, 108)
	u.text_at(header, 140, 14, 340, 56, 39, u.tr2("Энергия эволюции", "Evolution energy"), PURPLE)
	u.text_at(header, 144, 65, 338, 59, 48, str(int(s.energy)), INK)
	u.text_at(
		header, 493, 23, 321, 89, 51, u.tr2("Доход ", "Income ") + amount(u, s.rebirths), PURPLE
	)
	var body = Atlas.scroll(u, 341, 1160)
	body.get_parent().vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	u.shop_body = body
	body.custom_minimum_size = Vector2(894, 10 * 230 + 10)
	var i = 0
	for id in E.ITEMS:
		var r = E.ITEMS[id]
		var row = u.box(body, 25, 8 + 230 * i, 844, 215, "eff3fa" if i % 2 == 0 else "f5f0e9", 30)
		var n = E.level(s, id)
		var full = n >= r[2]
		u.text_at(row, 23, 14, 557, 62, 47, r[int(s.en)], INK).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var info = u.tr2("Ур. ", "Lv. ") + "%d/%d" % [n, r[2]]
		info += (
			"  ·  "
			+ (
				u
				. tr2(
					[
						"за тап",
						"пассивно",
						"шанс крита",
						"вес редких",
						"лимит офлайн",
						"доход бизнеса",
						"при сбросе",
						"опыт",
						"цены магазина",
						"в серии"
					],
					[
						"per tap",
						"passive",
						"crit chance",
						"rare weight",
						"offline cap",
						"business",
						"on reset",
						"XP",
						"shop cost",
						"in streak"
					]
				)[i]
			)
		)
		u.text_at(row, 23, 77, 550, 56, 38, info, SOFT).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var desc = value(u, id, n)
		if not full:
			desc += "   ›   " + value(u, id, n + 1)
		u.text_at(row, 23, 140, 555, 66, 43, desc, PURPLE).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var price = E.price(id, n)
		var ok = not full and price <= s.energy
		var b = u.button(
			row,
			601,
			40,
			220,
			136,
			u.MINT if ok else "62748d",
			purchase.bind(u, body, id, n, E.run_id(s)),
			31
		)
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.set_meta("available", ok)
		if full:
			u.text_at(b, 5, 0, 210, 136, 42, u.tr2("Макс.", "Max"), u.WHITE)
		else:
			Atlas.gem(u, b, 22, 29, 78)
			u.text_at(b, 100, 0, 96, 136, 49, str(price), u.WHITE)
		i += 1
	body.get_parent().set_deferred("scroll_vertical", offset)


static func purchase(u, body, id, n, token):
	if u.page != 19 or not body.is_visible_in_tree() or u.transaction:
		return
	u.transact(
		func():
			if E.buy(u.game, id, n, token):
				var offset = body.get_parent().scroll_vertical
				u.open(19)
				u.shop_body.get_parent().set_deferred("scroll_vertical", offset)
				u.refresh()
				u.audio.play(2, u.state)
			else:
				u.save_warning()
	)


static func confirm(u):
	var s = u.state
	var n = s.rebirths
	var hero = u.box(u.popup, 52, 198, 846, 266, "292350", 41)
	u.text_at(hero, 18, 14, 810, 58, 39, u.tr2("Общий доход", "Global income"), "dcd6ff")
	u.text_at(hero, 46, 68, 754, 107, 86, amount(u, n) + "    ›    " + amount(u, n + 1), "ffdf87")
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
			+ u.game.N.new(E.BASE * E.value(s, "start")).fmt()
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
		u.tr2("Путешествие во второй мир с v0.5.1", "Travel to the second world in v0.5.1"),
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
