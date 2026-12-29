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
				BLUE if int(u.tab in [2, 6]) == j else "607693",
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


var grid_y = 0


func inspect(id):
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
		wide(
			t("Купить за ", "Buy for ") + N.new(p.SLOTS[j][1]).fmt(),
			slot_buy.bind(j),
			MINT if j == s.slots and s.level >= p.SLOTS[j][0] else "63758a"
		)


func options():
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


func team():
	if not 0 in s.pets:
		var cat = btn(root, 48, 342, 854, 270, "", inspect.bind(0), "e4eff7")
		u.picture(cat, "portrait0", 14, 6, 248, 248)
		txt(cat, 270, 24, 555, 105, nm(0), 61)
		txt(cat, 270, 130, 555, 89, "+" + rate(0), 49)
		u.pet_cost = txt(root, 45, 635, 860, 87, "", 43)
		u.update_cost()
		btn(root, 54, 739, 840, 135, t("Купить за 5 ₽", "Buy for 5 ₽"), u.adopt, MINT, 49)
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
				+ g.team_bonus().fmt()
				+ t("/с", "/s")
			),
			46
		)
		for j in mini(5, s.active.size() + 1):
			var x = 50 + j * 171
			if j < s.active.size():
				var id = s.active[j]
				var cell = btn(root, x, 401, 152, 152, "", inspect.bind(id), color(id))
				u.box(cell, 5, 5, 142, 142, "c8deed", 28)
				u.picture(cell, "portrait%d" % id, 5, 4, 142, 142)
			elif j < s.slots:
				btn(root, x, 401, 152, 152, "+", go.bind(1), BLUE, 68)
			else:
				lock(btn(root, x, 401, 152, 152, "", go.bind(9), "617891"), 50, 42)
		btn(root, 47, 575, 421, 120, t("Лучшая команда", "Best team"), quick_best, BLUE, 42)
		btn(root, 481, 575, 265, 120, t("Стратегия", "Strategy"), go.bind(5), "58708d", 39)
		btn(root, 758, 575, 140, 120, "•••", go.bind(8), "58708d", 49)
		grid_y = 725
	collection()


func lock(node, x, top):
	u.box(node, x + 7, top + 3, 35, 41, "516c98", 17, 6)
	u.box(node, x, top + 23, 50, 37, "ffc957", 9)
	u.box(node, x + 21, top + 32, 8, 18, NAVY, 4)


func collection():
	txt(root, 43, grid_y, 420, 72, t("Собрано ", "Collected ") + "%d / 30" % s.pets.size(), 44)
	u.box(root, 65, grid_y + 81, 378, 16, "cedde6", 8)
	u.clipped_fill(root, 65, grid_y + 81, 378, 16, MINT).size.x = 378 * s.pets.size() / 30.
	var prize = btn(root, 487, grid_y, 408, 116, "", go.bind(4), "eae4fa")
	u.icon(prize, 5, 22, 12, 89)
	txt(prize, 108, 0, 292, 116, t("Награды", "Rewards"), 42)
	scroll(grid_y + 136, 1355 - grid_y)
	if s.pets:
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
			t(["По ID", "Уровень", "Доход"], ["By ID", "Level", "Income"])[cfg.sorting],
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
	var ids = C.visible(s.pets)
	if not s.pets:
		ids = ids.duplicate()
		ids.erase(0)
		cfg.query = ""
		cfg.filter = 0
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
			b = btn(body, 0, 0, 267, 322, "", inspect.bind(i), "e8f0f7")
			u.box(b, 7, 7, 253, 182, "94b9d1", 24)
			u.box(b, 11, 179, 245, 10, color(i), 5)
			u.picture(b, "portrait%d" % i, 43, 4, 179, 179)
			txt(b, 5, 188, 257, 55, nm(i), 40)
			txt(b, 6, 247, 255, 68, rank_name(C.RARITY[i]), 37, NAVY)
			if i in s.new_pets:
				txt(
					u.box(b, 4, 0, 149, 51, MINT, 19), 0, 0, 149, 51, t("Новый!", "New!"), 32, WHITE
				)
		else:
			b = u.box(body, 0, 0, 267, 322, "243961", 32, 5)
			txt(b, 0, 7, 267, 164, "?", 132, "99b5dc")
			lock(b, 108, 159)
			txt(b, 9, 218, 249, 92, t("Закрыто", "Hidden"), 38, WHITE)
		cards.append([b, i, known])
	filter_name(cfg.query)
	sc.set_deferred("scroll_vertical", cfg.offset)


func filter_name(q):
	if q != cfg.query:
		cfg.offset = 0
	cfg.query = q
	var n = 0
	for c in cards:
		var i = c[1]
		c[0].visible = (
			(q == "" or (i in s.pets and q.to_lower() in nm(i).to_lower()))
			and (cfg.filter == 0 or (c[2] and C.RARITY[i] == cfg.filter - 1))
		)
		if c[0].visible:
			c[0].position = Vector2(6 + 280 * (n % 3), (136 if s.pets else 8) + 341 * (n / 3))
			n += 1
	y = ceilf(n / 3.) * 341 + 136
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
	var holder = u.box(root, 56, top, 838, h, "dcecf2", 42)
	u.box(holder, 265, h * .802, 308, h * .114, "abc6db", 36)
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


func chance(table, j):
	if g.demo and p.force in range(6):
		return 100. if p.force == j else 0.
	return table.weights[j] * 100. / table.total


func eggs():
	var k = cfg.egg
	var table = p.table(k)
	var rail = u.place(root, ScrollContainer.new(), 42, 318, 866, 247)
	rail.mouse_filter = Control.MOUSE_FILTER_STOP
	rail.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rail.scroll_deadzone = 12
	var strip = Control.new()
	strip.custom_minimum_size = Vector2(1840, 225)
	rail.add_child(strip)
	for j in 6:
		var available = E.unlocked(s, j)
		if available and not j in s.egg_seen:
			s.egg_seen.append(j)
		var b = btn(
			strip, 6 + j * 306, 3, 294, 217, "", select_egg.bind(j), BLUE if j == k else "e5edf6"
		)
		u.picture(b, "shell%d" % j, 73, 3, 145, 145)
		txt(b, 0, 144, 294, 69, E.NAMES[j][lang], 39, WHITE if j == k else NAVY)
		if not available:
			lock(b, 16, 22)
	rail.set_deferred("scroll_horizontal", maxi(0, 306 * k - 280))
	var tray = model(k, 580, 314)
	txt(tray, 8, 27, 269, 90, E.NAMES[k][lang], 46)
	txt(tray, 8, 127, 269, 72, t("Удача", "Luck") + " +" + pct(p.mods.luck), 38)
	txt(tray, 562, 27, 270, 82, t("Баланс", "Balance"), 41)
	wallet = txt(tray, 552, 126, 287, 82, g.money.fmt(), 43)
	for j in 3:
		btn(
			root,
			48 + 287 * j,
			907,
			274,
			111,
			["×1", "×3", "×10"][j],
			batch.bind(j),
			BLUE if cfg.batch == j else "637891",
			46
		)
	btn(
		root,
		48,
		1036,
		855,
		111,
		t("Шансы выпадения и история", "Odds and history"),
		go.bind(6),
		"395679",
		44
	)
	var summary = []
	for j in 6:
		if chance(table, j) > 0:
			summary.append(
				rank_name(j) + " " + String.num(chance(table, j), 2).replace(".", t(",", ".")) + "%"
			)
	for row in 2:
		txt(
			root,
			28,
			1151 + row * 53,
			894,
			52,
			"  ·  ".join(summary.slice(row * 3, row * 3 + 3)),
			38
		)
	var n = [1, 3, 10][cfg.batch]
	var cost = N.new(E.COST[k] * n)
	if s.receipt:
		btn(root, 49, 1338, 852, 139, t("Результат", "Results"), u.open.bind(15), MINT)
	elif E.unlocked(s, k):
		var rich = g.money.cmp(cost) >= 0
		due = cost
		deficit = txt(root, 46, 1264, 858, 65, "", 40)
		buy_button = btn(
			root,
			49,
			1338,
			852,
			139,
			t("Открыть %d за ", "Open %d for ") % n + cost.detailed(),
			buy.bind(k, n, s.revision),
			MINT if rich else "657892",
			48
		)
	else:
		lock(root, 66, 1360)
		txt(
			root,
			132,
			1310,
			752,
			105,
			(
				t("Купите Рыжика", "Buy Ginger")
				if not k
				else t("Достигните этапа ", "Reach ") + g.face(E.STAGE[k])
			),
			44
		)
		txt(root, 58, 1415, 830, 76, cost.detailed(), 41)

	refresh_wallet()


var wallet
var deficit
var due
var buy_button
var affordable = null


func refresh_wallet():
	if not is_instance_valid(wallet):
		return
	u.fit(wallet, g.money.fmt(), 43)
	if due:
		var enough = g.money.cmp(due) >= 0
		u.fit(
			deficit, "" if enough else t("Не хватает ", "Need ") + due.sub(g.money).detailed(), 40
		)
		if affordable != enough:
			affordable = enough
			var col = MINT if enough else "657892"
			buy_button.add_theme_stylebox_override("normal", u.style(col, 30, 0, 5))
			buy_button.add_theme_stylebox_override("hover", u.style(col, 30, 0, 5))


func odds():
	var k = cfg.egg
	var table = p.table(k)
	line(E.NAMES[k][lang] + "   ·   " + t("Удача ", "Luck +") + pct(p.mods.luck), BLUE, 45)
	line(
		t("Редкость   ·   Число   ·   База   ·   Итог", "Tier   ·   Count   ·   Base   ·   Actual")
	)
	for j in 6:
		var pool = table.pools[j]
		line(
			(
				rank_name(j)
				+ "  ·  %d  ·  " % pool.size()
				+ pct(E.WEIGHTS[k][j] * .01)
				+ "  ·  "
				+ pct(chance(table, j))
			),
			NAVY,
			39
		)
		u.box(body, 14, y - 7, 805, 3, "d4dfe8", 1)
	for j in 6:
		var pool = table.pools[j]
		if not pool:
			continue
		line(rank_name(j), BLUE)
		for id in pool:
			line(
				(
					(nm(id) if id in s.pets else "?")
					+ "    ·    "
					+ pct(chance(table, j) / pool.size())
				)
			)
	line(t("Последние открытия", "Recent hatches"), BLUE)
	for hit in s.history:
		line(E.NAMES[int(hit[2])][lang] + "   ·   " + nm(int(hit[0])))
	if g.demo:
		wide(t("Тест редкости", "Test rarity"), u.open.bind(18))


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
	var b = model(k, 192, 542)
	b.add_theme_stylebox_override("panel", u.style(Color(color(id)).lightened(.67), 42))
	skip = btn(root, 221, 1275, 510, 135, t("Пропустить", "Skip"), results.bind(id), "506889", 46)
	# Fallback for a failed model import. Ordinary completion comes from the shell.
	var guard = Timer.new()
	guard.one_shot = true
	root.add_child(guard)
	guard.start(6.)
	guard.timeout.connect(results.bind(id))
	egg_model.cracked.connect(func(): u.audio.play(14, s))
	egg_model.revealed.connect(results.bind(id))
	egg_model.hatch(id)
	u.audio.play(8 + k, s)
	if s.few:
		egg_model.elapsed = 1.45
		egg_model.has_cracked = true


var skip


func results(id):
	if opened or not is_instance_valid(u) or root != u.popup or u.page != 15:
		return
	opened = true
	skip.hide()
	if not egg_model.pet or not is_instance_valid(egg_model.pet.sk):
		viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		viewport.get_parent().hide()
		u.picture(root, "portrait%d" % id, 245, 222, 462, 462)
	elif egg_model.elapsed < 1.6:
		egg_model.elapsed = 1.65
		egg_model._process(0.)
	u.audio.play(4 if C.RARITY[id] >= 4 else 6, s)
	if s.receipt.size() > 1:
		scroll(766, 514)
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
			txt(cell, 1, 290, 262, 62, t("Новый", "New") if hit[1] else t("Копия", "Copy"), 39)
		body.custom_minimum_size = Vector2(847, ceilf(s.receipt.size() / 3.) * 390 + 16)
	else:
		txt(root, 24, 753, 902, 91, nm(id) + "  ·  " + rank_name(C.RARITY[id]), 53)
		txt(root, 22, 848, 904, 78, C.BREEDS[id][lang] + "   ·   " + rate(id), 43)
		txt(root, 26, 929, 898, 82, ability(id), 43, BLUE)
		var status = (
			t("Новый!", "New!")
			if s.receipt[0][1]
			else (
				t("Копия", "Copy")
				+ "  ·  "
				+ ("%d / %d" % [s.copies[id], 2 << s.stars[id]] if s.stars[id] < 5 else "MAX")
			)
		)
		txt(root, 40, 1017, 870, 87, status, 48, MINT)
		if s.receipt[0][1]:
			btn(root, 64, 1124, 822, 131, t("В команду", "Equip"), result_equip.bind(id), MINT, 48)
	btn(root, 65, 1324, 820, 124, t("Готово", "Done"), done, BLUE, 45)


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
		[-1] + s.pets if not u.frame_mode else [0] + [25, 30].filter(func(j): return j in s.badges)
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
	u.open(1, 2)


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
	u.open(1, 1)
