extends Node
const C = preload("res://scripts/catalog.gd")
const E = preload("res://scripts/eggs.gd")
const N = preload("res://scripts/big.gd")
const NAVY = "10244e"
const MINT = "0bad83"
const VIOLET = "7752c9"
const BLUE = "207deb"
const WHITE = "ffffff"
const LABELS = {
	"passive": ["Пассивный доход", "Passive income"],
	"auto": ["Автокликер", "Auto clicker"],
	"discount": ["Скидка", "Upgrade discount"],
	"team": ["Доход команды", "Team income"],
	"tap": ["Доход за тап", "Tap income"],
	"bank": ["Копилка", "Piggy bank"],
	"grace": ["Длительность комбо", "Combo time"],
	"offline": ["Офлайн", "Offline rate"],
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
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", u.style(col, 30, 0, 5))
	b.add_theme_stylebox_override("hover", u.style(Color(col).lightened(.055), 30, 0, 5))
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
	txt(body, 8, y, 826, 72, label, sz, col)
	y += 75


func wide(label, cb, col = BLUE):
	btn(body, 8, y, 826, 106, label, cb, col, 41)
	y += 128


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
		scroll(184, 1280)
		profile()
	elif u.page == 18:
		scroll(184, 1280)
		demo()
	else:
		var names = t(
			["Команда", "Коллекция", "Яйца", "Развитие"], ["Team", "Collection", "Eggs", "Training"]
		)
		for j in 4:
			btn(
				root,
				40 + 219 * j,
				181,
				210,
				103,
				names[j],
				go.bind(j),
				BLUE if u.tab == j else "748caf"
			)
		match u.tab:
			0:
				team()
			1:
				collection()
			2:
				eggs()
			3:
				upgrade()
			4:
				scroll(318, 1164)
				rewards()
			5:
				scroll(318, 1164)
				recommend()
	if body:
		body.custom_minimum_size = Vector2(847, y + 36)


func go(tab):
	u.tab = tab
	u.open(1)


func pct(v):
	return String.num(v, 7).replace(".", t(",", ".")) + "%"


func nm(i):
	return C.NAMES[i][lang]


func rank_name(j):
	return g.R.RARITY[j][lang]


func color(i):
	return g.R.RARITY[C.RARITY[i]][2]


func ability(i, lv = -1, star = -1):
	return LABELS[C.SKILL[i]][lang] + " +" + pct(p.power(i, lv, star))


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
		u.flash(t("Проверьте уровень и баланс", "Check level and balance"))


func pin(i):
	if i in s.pinned:
		s.pinned.erase(i)
	elif i in s.active:
		s.pinned.append(i)
	g.save()
	go(0)


func team():
	txt(
		root,
		40,
		303,
		870,
		83,
		t("Доход команды   ", "Team income   ") + g.team_bonus().fmt() + t("/с", "/s"),
		49
	)
	for j in 5:
		var x = 47 + 172 * j
		if j < s.active.size():
			var id = s.active[j]
			var cell = btn(root, x, 406, 158, 196, "", u.select_pet.bind(id), color(id))
			u.picture(cell, "portrait%d" % id, 9, 2, 140, 140)
			txt(cell, 6, 137, 146, 53, "%d  ·  %d/5" % [s.pet_levels[id], s.stars[id]], 32, WHITE)
		elif j < s.slots:
			btn(root, x, 406, 158, 196, "+", go.bind(1), "8cb5d7", 80)
		else:
			var cell = btn(root, x, 406, 158, 196, "", slot_buy.bind(j), "516c98")
			lock(cell, 54, 10)
			txt(cell, 5, 75, 148, 48, t("Ур. ", "Lv. ") + str(p.SLOTS[j][0]), 35, WHITE)
			txt(cell, 6, 126, 146, 55, N.new(p.SLOTS[j][1]).fmt(), 33, WHITE)
	btn(root, 46, 632, 505, 103, t("Экипировать лучших", "Equip best"), go.bind(5), MINT)
	btn(root, 569, 632, 335, 103, t("Снять всех", "Clear team"), set_team.bind([]), VIOLET)
	if not 0 in s.pets:
		u.pet_card(0)
		return
	scroll(764, 728)
	if s.active.is_empty():
		wide(t("Выбрать питомцев", "Choose pets"), go.bind(1))
	for id in s.active:
		var b = u.box(body, 7, y, 831, 150, WHITE, 36, 0, 4)
		txt(b, 12, 4, 498, 65, nm(id) + "  ·  " + rate(id), 39, color(id))
		txt(b, 12, 71, 498, 65, ability(id), 32)
		btn(
			b,
			528,
			23,
			282,
			99,
			t("Открепить", "Unpin") if id in s.pinned else t("Закрепить", "Pin"),
			pin.bind(id),
			VIOLET
		)
		y += 172
	line(t("Итоговые бонусы", "Effective bonuses"), BLUE)
	for key in p.mods:
		if key in LABELS and p.mods[key] > 0:
			line(LABELS[key][lang] + "   +" + pct(p.mods[key]))
	line(
		(
			t("База команды  ", "Team base  ")
			+ g.team_base().fmt()
			+ "  × "
			+ g.team_factor().fmt().trim_suffix(" ₽")
		)
	)


func lock(node, x, top):
	u.box(node, x + 7, top + 3, 35, 41, "516c98", 17, 6)
	u.box(node, x, top + 23, 50, 37, "ffc957", 9)
	u.box(node, x + 21, top + 32, 8, 18, NAVY, 4)


func collection():
	txt(root, 39, 300, 436, 86, t("Собрано  ", "Collected  ") + "%d / 30" % s.pets.size(), 44)
	u.box(root, 65, 384, 394, 19, "abcae5", 8)
	if s.pets:
		u.box(root, 65, 384, 394 * s.pets.size() / 30., 19, MINT, 8)
	btn(root, 491, 311, 407, 93, t("Награды", "Rewards"), go.bind(4), VIOLET)
	var field = u.place(root, LineEdit.new(), 48, 438, 335, 93)
	field.add_theme_font_override("font", u.F)
	field.add_theme_font_size_override("font_size", 36)
	field.placeholder_text = t("Поиск", "Search")
	field.mouse_filter = Control.MOUSE_FILTER_STOP
	field.text = cfg.query
	field.text_changed.connect(filter_name)
	btn(
		root,
		396,
		438,
		248,
		93,
		t(["По ID", "По уровню", "По доходу"], ["By ID", "By level", "By income"])[cfg.sorting],
		cycle.bind("sorting", 3)
	)
	btn(
		root,
		658,
		438,
		241,
		93,
		t("Все", "All") if cfg.filter == 0 else rank_name(cfg.filter - 1),
		cycle.bind("filter", 7)
	)
	scroll(557, 938)
	var ids = C.visible(s.pets)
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
	for i in ids:
		var known = i == 0 or i in s.pets
		var b
		if known:
			b = btn(body, 0, 0, 267, 322, "", u.select_pet.bind(i), color(i))
			u.box(b, 7, 7, 253, 238, "edf7ff", 24)
			u.picture(b, "portrait%d" % i, 33, 6, 201, 201)
			txt(b, 5, 188, 257, 55, nm(i), 40)
			txt(b, 6, 247, 255, 68, rank_name(C.RARITY[i]), 33, WHITE)
			if i in s.new_pets:
				txt(
					u.box(b, 4, 0, 149, 51, MINT, 19), 0, 0, 149, 51, t("Новый!", "New!"), 32, WHITE
				)
		else:
			b = u.box(body, 0, 0, 267, 322, "243961", 32, 5)
			txt(b, 0, 7, 267, 164, "?", 132, "99b5dc")
			lock(b, 108, 159)
			txt(b, 9, 218, 249, 92, t("Неизвестный\nпитомец", "Unknown\npet"), 33, WHITE)
		cards.append([b, i, known])
	filter_name(cfg.query)


func filter_name(q):
	cfg.query = q
	var n = 0
	for c in cards:
		var i = c[1]
		c[0].visible = (
			(q == "" or (i in s.pets and q.to_lower() in nm(i).to_lower()))
			and (cfg.filter == 0 or (c[2] and C.RARITY[i] == cfg.filter - 1))
		)
		if c[0].visible:
			c[0].position = Vector2(6 + 280 * (n % 3), 8 + 341 * (n / 3))
			n += 1
	y = ceilf(n / 3.) * 341
	body.custom_minimum_size = Vector2(847, y + 36)
	sc.scroll_vertical = 0


func cycle(key, count):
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
	var idx = s.pets.find(id)
	btn(root, 46, 323, 132, 107, "<", choose.bind(s.pets[posmod(idx - 1, s.pets.size())]))
	btn(root, 773, 323, 132, 107, ">", choose.bind(s.pets[(idx + 1) % s.pets.size()]))
	txt(root, 196, 314, 552, 74, nm(id), 51, color(id))
	txt(root, 191, 388, 560, 52, stats(id), 34)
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
	var q = p.quote(id, [1, 5, 10, -1][cfg.mode])
	line(t("Уровень  ", "Level  ") + str(s.pet_levels[id]) + "  >  " + str(q.level), BLUE, 38)
	line(rate(id) + "   >   " + rate(id, q.level), NAVY, 36)
	line(ability(id) + "   >   " + pct(p.power(id, q.level)), VIOLET, 36)
	if s.pet_levels[id] == 50:
		line("MAX")
	else:
		wide(
			(
				t("Уровень ", "Level ")
				+ str(q.level)
				+ "  ·  "
				+ q.cost.fmt()
				+ ("  (-%d)" % q.tokens if q.tokens else "")
			),
			train.bind(id),
			MINT if q.count and g.money.cmp(q.cost) >= 0 else "8494ac"
		)
	if star < 5:
		line(t("Звезда  ", "Star  ") + str(star) + "  >  " + str(star + 1), VIOLET, 38)
		line(rate(id) + "   >   " + rate(id, -1, star + 1))
		line(ability(id) + "  >  " + pct(p.power(id, -1, star + 1)), VIOLET, 36)
		wide(
			(
				t("Повысить звезду · копии", "Star up · copies")
				+ "   %d / %d" % [s.copies[id], 2 << star]
			),
			promote.bind(id),
			VIOLET if p.ready_star(id) else "8494ac"
		)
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
	if g.demo:
		wide(t("Демо · уровень / звёзды", "Demo · level / stars"), u.open.bind(18))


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
		u.flash(t("Недостаточно средств", "Not enough funds"))


func promote(id):
	if p.star(id):
		cfg.pulse = true
		u.audio.play(4, s)
		go(3)
	else:
		u.flash(t("Нужны дубликаты", "More copies needed"))


func model(k, top, h):
	var holder = u.box(root, 56, top, 838, h, "163467", 42)
	viewport = SubViewport.new()
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.size = Vector2i(619, int(h * .74))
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
	var image = u.place(holder, TextureRect.new(), 0, 0, 838, h)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.texture = viewport.get_texture()
	return holder


func eggs():
	var k = cfg.egg
	var t1 = p.table(k)
	for j in 6:
		if E.unlocked(s, j) and not j in s.egg_seen:
			s.egg_seen.append(j)
		btn(
			root,
			46 + j * 145,
			314,
			130,
			86,
			str(j + 1),
			select_egg.bind(j),
			VIOLET if j == k else BLUE if E.unlocked(s, j) else "73849c"
		)
	var b = model(k, 428, 316)
	txt(b, 12, 25, 275, 68, E.NAMES[k][lang], 38, WHITE)
	txt(b, 8, 114, 283, 66, N.new(E.COST[k]).fmt(), 41, "ffdd6e")
	txt(b, 566, 63, 254, 64, t("Удача", "Luck"), 36, WHITE)
	txt(b, 566, 135, 254, 68, "+" + pct(p.mods.luck), 44, "58ffd5")
	for j in 3:
		btn(
			root,
			48 + j * 144,
			767,
			132,
			98,
			"×" + str([1, 3, 10][j]),
			batch.bind(j),
			MINT if cfg.batch == j else BLUE
		)
	var count = [1, 3, 10][cfg.batch]
	if s.receipt:
		btn(root, 482, 767, 418, 98, t("Результат", "Results"), u.open.bind(15), MINT)
	elif E.unlocked(s, k):
		var cost = N.new(E.COST[k] * count)
		btn(
			root,
			482,
			767,
			418,
			98,
			t("Открыть ", "Open ") + cost.fmt(),
			buy.bind(k, count, s.revision),
			MINT if cost.cmp(g.money) <= 0 else "788ba5"
		)
	else:
		lock(root, 495, 784)
		txt(
			root,
			553,
			767,
			355,
			98,
			(
				t("Купите Рыжика", "Buy Ginger")
				if k == 0
				else t("Этап ", "Stage ") + g.face(E.STAGE[k])
			),
			34
		)
	scroll(892, 596)
	line(
		t("Редкость   ·   Пул   ·   База   ·   Итог", "Tier   ·   Pool   ·   Base   ·   Actual"),
		NAVY,
		35
	)
	for j in 6:
		var odds = t1.weights[j] * 100. / t1.total
		if g.demo and p.force in range(6):
			odds = 100.0 if p.force == j else 0.0
		var pool = t1.pools[j]
		var label = (
			rank_name(j)
			+ "   ·   %d   ·   " % pool.size()
			+ pct(E.WEIGHTS[k][j] * .01)
			+ "   ·   "
			+ pct(odds)
		)
		btn(body, 8, y, 822, 93, label, expand_pool.bind(j), g.R.RARITY[j][2], 36)
		y += 106
		if cfg.pool == j:
			for id in pool:
				var known = id in s.pets
				var cell = u.box(body, 9, y, 819, 104, WHITE if known else NAVY, 27)
				if known:
					u.picture(cell, "portrait%d" % id, 10, 3, 96, 96)
				txt(
					cell,
					103,
					0,
					697,
					104,
					(nm(id) if known else "?") + "    ·    %.7f%%" % (odds / pool.size()),
					38,
					NAVY if known else WHITE
				)
				y += 116
	line(
		t("Нажмите на редкость для шансов каждого питомца", "Tap a tier for individual odds"),
		NAVY,
		31
	)
	if g.demo:
		wide(t("Тест редкости", "Test rarity"), u.open.bind(18))
	line(t("Последние открытия", "Recent hatches"))
	for hit in s.history:
		line(E.NAMES[int(hit[2])][lang] + "   ·   " + nm(int(hit[0])), color(int(hit[0])))


func expand_pool(j):
	cfg.pool = -1 if cfg.pool == j else j
	var old = sc.scroll_vertical
	go(2)
	if u.panel.sc:
		u.panel.sc.set_deferred("scroll_vertical", old)


func select_egg(j):
	cfg.egg = j
	cfg.pool = -1
	go(2)


func batch(j):
	cfg.batch = j
	go(2)


func buy(k, n, rev):
	if p.hatch(k, n, rev):
		u.open(15)
	else:
		u.flash(t("Проверьте баланс и хранилище", "Check balance and storage"))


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
	var b = model(k, 190, 542)
	b.add_theme_stylebox_override("panel", u.style(Color(color(id)).darkened(.39), 42, 5))
	egg_model.hatch(id)
	u.audio.play(8 + k, s)
	btn(root, 221, 1040, 510, 118, t("Пропустить", "Skip"), results.bind(id), VIOLET)
	var tw = root.create_tween()
	tw.tween_interval(1.62)
	tw.tween_callback(results.bind(id))


func results(id):
	if opened or root != u.popup:
		return
	opened = true
	root.get_child(root.get_child_count() - 1).hide()
	u.audio.play(4 if C.RARITY[id] >= 4 else 6, s)
	if s.receipt.size() > 1:
		for j in s.receipt.size():
			var hit = s.receipt[j]
			var i = int(hit[0])
			var cell = u.box(root, 49 + 172 * (j % 5), 765 + 236 * (j / 5), 157, 219, color(i), 28)
			u.picture(cell, "portrait%d" % i, 6, 0, 145, 145)
			txt(cell, 2, 138, 153, 43, nm(i), 31, WHITE)
			txt(
				cell,
				2,
				179,
				153,
				39,
				t("Новый!", "New!") if hit[1] else t("Копия", "Copy"),
				27,
				WHITE
			)
	else:
		var b = u.box(root, 54, 765, 841, 471, WHITE, 38)
		txt(b, 8, 12, 825, 84, nm(id) + "  ·  " + rank_name(C.RARITY[id]), 53, color(id))
		txt(b, 12, 103, 817, 76, C.BREEDS[id][lang])
		txt(b, 12, 188, 817, 66, t("База  ", "Base  ") + N.new(C.BASE[id]).fmt() + t("/с", "/s"))
		txt(b, 12, 262, 817, 78, ability(id), 43, VIOLET)
		txt(
			b,
			12,
			351,
			817,
			85,
			(
				(t("Новый!", "New!") if s.receipt[0][1] else t("Дубликат", "Duplicate"))
				+ t("  ·  Копии ", "  ·  Copies ")
				+ str(s.copies[id])
			),
			44,
			MINT
		)
	btn(root, 69, 1301, 810, 117, t("Продолжить", "Continue"), done, MINT)


func done():
	s.receipt.clear()
	g.save()
	u.open(1)
	u.set_tab(2)


func profile():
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
		g.team_bonus().fmt() + t("/с", "/s"),
		pct(p.mods.luck),
		int(s.playtime / 60)
	]
	if 30 in s.badges:
		line(t("Повелитель питомцев", "Pet Master"), VIOLET, 51)
	for i in rows.size():
		line(rows[i] + "    ·    " + str(values[i]))
	line(t("Рамки", "Frames"), BLUE)
	for j in [0, 25, 30]:
		if j == 0 or j in s.badges:
			wide(
				t("Стандарт", "Classic") if not j else t("Коллекция ", "Collection ") + str(j),
				frame.bind(j),
				MINT if j == s.frame else VIOLET
			)
	line(t("Аватар", "Avatar"))
	var ids = [-1] + s.pets
	for j in ids.size():
		var id = ids[j]
		var b = btn(
			body,
			6 + 167 * (j % 5),
			y + 168 * (j / 5),
			157,
			152,
			"",
			u.set_face.bind(id),
			BLUE if s.avatar == id else WHITE
		)
		if id < 0:
			u.icon(b, 8, 7, 5, 138)
		else:
			u.picture(b, "portrait%d" % id, 8, 5, 139, 139)
	y += ceilf(ids.size() / 5.) * 168


func frame(j):
	if j == 0 or j in s.badges:
		s.frame = j
		g.save()
		u.open(17)


func demo():
	if not g.demo:
		return
	wide(t("Открыть 30 питомцев и 6 яиц", "All 30 pets and six eggs"), unlock, MINT)
	wide(t("Выбрать питомцев", "Select pets"), u.open.bind(1))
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
	s.away_rate = 25 + p.mods.get("offline", 0)
	s.pending_pay = g.passive().mul(N.new(144 * s.away_rate)).pack()
	u.open(16)


func force(j):
	if not g.demo:
		return
	p.force = j
	u.open(1)
	u.set_tab(2)


func unlock():
	if not g.demo:
		return
	s.pets = range(30)
	s.tutorial = true
	s.cat_notice = true
	s.slots = 5
	s.level = maxi(s.level, 35)
	g.money = N.new(1e14)
	u.controller.stage_demo(13)
	u.open(1)
	u.set_tab(1)
