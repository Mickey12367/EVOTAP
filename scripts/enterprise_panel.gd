extends RefCounted
const C = preload("res://scripts/catalog.gd")
const B = preload("res://scripts/enterprise.gd")
var u
var s
var g
var full = false
var focus = -1
var district = false
var scroll
var offset = 0
var wallet
var gaps = []
var opened_level


func _init(ui):
	u = ui
	s = u.state
	g = u.game


func tr2(a, b):
	return b if s.en else a


func title(row):
	return row[2 + int(s.en)]


func goal():
	for r in C.BUSINESS:
		if s.level < r[1]:
			return (
				title(r)
				+ tr2(" · ур. ", " · Lv. ")
				+ str(r[1])
				+ "   ·   "
				+ str(B.xp_to(s.level, r[1]) - s.xp)
				+ " XP"
			)
	return tr2("Все предприятия доступны", "All sites available")


func show(i = -1):
	focus = i
	district = false
	u.open(3, 1)


func overview():
	district = true
	focus = -1
	u.open(3, 1)


func plan():
	full = not full
	offset = 0
	show()


func inspect(i):
	offset = scroll.scroll_vertical
	show(i)


func purchase(i, n):
	var row = C.BUSINESS[i]
	if u.page != 3 or u.tab != 1 or not B.buy(g, row[0], n):
		return
	if is_instance_valid(scroll):
		offset = scroll.scroll_vertical
	u.world.property_site(s, true)
	u.audio.play(4, s)
	u.refresh()
	if not n or n + 1 in [10, 25]:
		u.open(2)
		u.flash(
			(
				title(row)
				+ tr2(" · ур. ", " · Lv. ")
				+ str(n + 1)
				+ "   +"
				+ B.income(row, n + 1).sub(B.income(row, n)).fmt()
				+ tr2("/с", "/s")
			)
		)
	else:
		show(focus)


func refresh():
	if not is_instance_valid(wallet):
		return
	if s.level != opened_level:
		u.open(3, 1)
		return
	u.fit(wallet, g.money.detailed() if g.money.e < 2 else g.money.fmt(), 43)
	for item in gaps:
		var delta = item[1].sub(g.money)
		var line = (
			tr2("Ещё ", "Need ") + (delta.detailed() if delta.e < 2 else delta.fmt())
			if g.money.cmp(item[1]) < 0
			else item[2]
		)
		if item[0].text != line:
			u.fit(item[0], line, 34)


func render():
	gaps.clear()
	opened_level = s.level
	var p = u.popup
	wallet = u.label(p, "", 560, 310, 345, 84, 43, u.INK)
	u.text_at(
		p,
		42,
		307,
		513,
		88,
		41,
		(
			tr2("Открыто ", "Owned ")
			+ "%d/10  ·  " % s.businesses.size()
			+ B.total(s).fmt()
			+ tr2("/с", "/s")
		),
		u.MINT
	)
	if focus >= 0:
		detail()
	elif district:
		u.action(p, 48, 408, 850, 106, tr2("К предприятиям", "All businesses"), show)
		grid()
	else:
		u.action(
			p,
			48,
			408,
			413,
			106,
			tr2("Свернуть", "Collapse") if full else tr2("Весь план", "Full plan"),
			plan
		)
		u.action(p, 482, 408, 416, 106, tr2("Обзор района", "District"), overview)
		var list = body()
		var ids = []
		var locked = false
		for i in C.BUSINESS.size():
			var r = C.BUSINESS[i]
			if s.level < r[1] and locked and not full:
				break
			if s.level < r[1]:
				locked = true
			ids.append(i)
		list.custom_minimum_size = Vector2(842, ids.size() * 238)
		for j in ids.size():
			card(list, ids[j], j * 238)
		scroll.set_deferred("scroll_vertical", offset)
	refresh()


func body():
	scroll = u.place(u.popup, ScrollContainer.new(), 45, 537, 866, 953)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	scroll.scroll_deadzone = 14
	var list = Control.new()
	list.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.add_child(list)
	return list


func grid():
	var list = body()
	var j = 0
	for i in C.BUSINESS.size():
		var r = C.BUSINESS[i]
		var n = s.businesses.get(r[0], 0)
		if not n:
			continue
		var b = u.button(
			list, (j % 2) * 423, int(j / 2) * 394, 407, 378, "e4f0f7", inspect.bind(i), 28
		)
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		u.picture(b, "sites/%d-%d" % [i, B.tier(n)], 53, -8, 300, 300)
		u.text_at(b, 8, 284, 390, 72, 40, title(r) + " · " + str(n))
		j += 1
	list.custom_minimum_size = Vector2(842, maxi(790, ceili(j / 2.) * 394))
	if not j:
		u.picture(list, "sites/0-0", 204, 30, 430, 430)
		u.text_at(
			list,
			12,
			465,
			810,
			86,
			44,
			tr2("Здесь появятся ваши здания", "Your buildings will appear here")
		)
		u.action(list, 120, 592, 610, 120, title(C.BUSINESS[0]), show.bind(0))


func detail():
	var r = C.BUSINESS[focus]
	var n = s.businesses.get(r[0], 0)
	var tier = B.tier(n)
	u.action(u.popup, 55, 410, 840, 103, tr2("К предприятиям", "All businesses"), show)
	var stage = u.box(u.popup, 55, 540, 840, 544, "e4f1f8", 40)
	u.picture(stage, "sites/%d-%d" % [focus, tier], 12 if tier < 2 else 158, -4, 520, 520)
	if tier < 2:
		u.picture(stage, "sites/%d-%d" % [focus, tier + 1], 519, 93, 305, 305)
		u.text_at(stage, 510, 400, 322, 70, 37, tr2("Ур. ", "Lv. ") + str([10, 25][tier]), u.BLUE)
	var reward = B.bonus(r, [10, 25, 25][tier])
	u.text_at(
		u.popup,
		50,
		1090,
		850,
		72,
		38,
		(
			("+%d XP " % reward + tr2("за перестройку", "on rebuild"))
			if tier < 2 and reward and s.level < 100
			else tr2("Автоматический доход", "Automatic income")
		),
		u.BLUE
	)
	card(u.popup, focus, 1195, 53)


func card(parent, i, y, x = 0):
	var r = C.BUSINESS[i]
	var n = s.businesses.get(r[0], 0)
	var locked = s.level < r[1]
	var wrap = u.box(
		parent, x, y, 839, 224, "eef3f8" if locked else "fff4e0" if not n else "e5f5ec", 27
	)
	var b = u.button(wrap, 4, 10, 205, 205, "ffffff00", inspect.bind(i) if x == 0 else show, 28)
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	u.picture(b, "sites/%d-%d" % [i, B.tier(n)], 0, 0, 205, 205)
	var name_text = title(r) + (tr2(" · ур. ", " · Lv. ") + str(n) if n else "")
	u.text_at(wrap, 208, 15, 369, 62, 41, name_text)
	var rate = B.income(r, n).fmt()
	if n < B.MAX_LEVEL:
		rate += " → " + B.income(r, n + 1).fmt()
	u.text_at(wrap, 201, 81, 388, 62, 37, rate + tr2("/с", "/s"), "305983")
	if locked or n == B.MAX_LEVEL:
		u.text_at(
			wrap,
			579,
			48,
			249,
			128,
			40,
			tr2("Ур. ", "Lv. ") + str(r[1]) if locked else tr2("Макс.", "Max"),
			u.BLUE
		)
		if locked:
			u.text_at(
				wrap, 211, 149, 360, 54, 33, str(B.xp_to(s.level, r[1]) - s.xp) + " XP", "506684"
			)
		return
	var cost = B.cost(r, n)
	var pay = u.button(wrap, 587, 42, 238, 141, u.MINT, purchase.bind(i, n), 30)
	pay.mouse_filter = Control.MOUSE_FILTER_PASS
	u.text_at(
		pay, 6, 9, 226, 57, 35, tr2("Улучшить", "Upgrade") if n else tr2("Открыть", "Open"), u.WHITE
	)
	u.text_at(pay, 6, 66, 226, 64, 41, cost.fmt(), u.WHITE)
	u.offer(pay, cost)
	var note = tr2("Ур. ", "Lv. ") + str(n + 1)
	var reward = B.bonus(r, n + 1) if n else (100 if not s.businesses else 0)
	if reward and s.level < 100:
		note += "  ·  +%d XP" % reward
	gaps.append([u.label(wrap, "", 207, 148, 368, 56, 34, "506684"), cost, note])
