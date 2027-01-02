extends RefCounted


static func art(u, parent, x, y, second, opened):
	var art_node = u.place(parent, ColorRect.new(), x - 26, y - 32, 894, 526)
	art_node.name = "Panorama"
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/fog.gdshader")
	mat.set_shader_parameter("second", second)
	mat.set_shader_parameter(
		"moving", second and not opened and u.state.quality > 0 and not u.state.few
	)
	mat.set_shader_parameter("haze", preload("res://assets/mist.png"))
	mat.set_shader_parameter(
		"landscape",
		(
			preload("res://assets/epoch.svg")
			if second
			else load(
				(
					"res://assets/"
					+ (
						"square"
						if (
							(
								u.state.worlds["0"].data.stage
								if u.state.world == 1
								else u.state.stage
							)
							>= 7
						)
						else "yard"
					)
					+ ".png"
				)
			)
		)
	)
	mat.set_shader_parameter("reveal", float(opened))
	art_node.material = mat
	return mat


static func gem(u, p, x, y, w):
	var tex = TextureRect.new()
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.texture = preload("res://assets/energy.svg")
	return u.place(p, tex, x, y, w, w)


static func travel(u, index):
	u.transact(u.controller.portal_to.bind(index))


static func card(u, body, y, second, opened):
	var target = int(second)
	var here = u.state.world == target
	var enter = opened and not here
	var c = (
		u.place(body, Control.new(), 26, y, 842, 462)
		if second and not enter
		else u.button(
			body,
			26,
			y,
			842,
			462,
			"00000000",
			travel.bind(u, target) if enter else u.open.bind(3, 0),
			43
		)
	)
	if not second or enter:
		c.mouse_filter = Control.MOUSE_FILTER_PASS
	art(u, c, 0, 0, second, opened)
	if enter:
		var enter_btn = u.box(c, 549, 33, 258, 109, "087855", 32)
		u.text_at(enter_btn, 0, 0, 258, 109, 48, u.tr2("Войти", "Enter"), "ffffff")
	if here or opened:
		if here:
			var chip = u.box(c, 26, 24, 202, 70, "09765a", 35, 3)
			u.label(chip, u.tr2("Здесь", "Here"), 0, 0, 202, 70, 39)
		var title = (
			u.tr2("Эпоха металлов", "Age of Metals")
			if second
			else u.tr2("Империя денег", "Money Empire")
		)
		u.label(c, title, 29, 312, 504, 66, 48).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		u.text_at(
			c,
			507,
			315,
			309,
			62,
			38,
			u.tr2("Перерождения · ", "Rebirths · ") + str(int(u.state.cycles.get(str(target), 0))),
			"c4d9ff"
		)
		var info = u.label(c, "", 28, 380, 486, 62, 38, "b6dafe")
		info.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		u.map_fields[target] = [info, u.label(c, "", 510, 379, 316, 62, 39, "7affd3")]
		return
	u.label(c, "?", 282, 0, 278, 294, 228, "fff7dc", 16)
	var badge = u.box(c, 706, 30, 106, 106, "211947", 53, 4)
	u.icon(badge, 14, 13, 12, 80)
	u.label(c, u.tr2("Неизвестный мир", "Unknown world"), 13, 311, 816, 70, 53)
	u.text_at(
		c,
		20,
		381,
		802,
		60,
		40,
		u.tr2("Переродись в первом мире 1 раз", "Rebirth once in the first world"),
		"daccff"
	)


# Project the inactive ledger without consuming the offline interval.
static func progress_at(g, id, now):
	var s = g.state
	var N = g.N
	if s.world == id:
		return [
			s.stage,
			g.Mine.progress(g) if id else g.progress(),
			g.passive() if id else g.live_passive()
		]
	if not s.worlds.has(str(id)):
		return [1, 0., N.new()]
	var slot = s.worlds[str(id)]
	var dt = clampf(now - slot.at, 0., slot.limit)
	var rate = N.unpack(slot.rate).mul(N.new(slot.eff * .01))
	var earned = N.unpack(slot.earned).add(rate.mul(N.new(dt)))
	var n = int(slot.data.stage)
	var start = 0.
	var end = 1.
	if id:
		start = g.Mine.GOALS[n - 2] if n > 1 else 0.
		end = g.Mine.GOALS[n - 1]
	elif n < 15:
		start = g.C.DENOMINATIONS[n - 1][4]
		end = g.C.DENOMINATIONS[n][4]
		earned = earned.add(N.unpack(slot.data.evolution_credit))
	var pct = (
		1.
		if not id and n == 15
		else clampf((g.Mine.scalar(earned) - start) / (end - start), 0., 1.)
	)
	return [n, pct, rate if dt < slot.limit else N.new()]


static func refresh(u):
	for id in u.map_fields:
		var pair = u.map_fields[id]
		if not is_instance_valid(pair[0]):
			continue
		var reading = progress_at(u.game, id, Time.get_unix_time_from_system())
		u.fit(
			pair[0],
			u.tr2("Этап ", "Stage ") + str(reading[0]) + "/15   ·   " + u.stage_percent(reading[1]),
			39
		)
		var units = (
			u.game.Mine.mass(u.game.Mine.scalar(reading[2]), u.state.en)
			if id
			else reading[2].fmt(u.state.en)
		)
		u.fit(pair[1], "+" + units + u.tr2("/с", "/s"), 39)


static func scroll(u, y, h):
	var sc = u.place(u.popup, ScrollContainer.new(), 28, y, 894, h)
	sc.mouse_filter = Control.MOUSE_FILTER_STOP
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	sc.scroll_deadzone = 14
	var body = u.place(sc, Control.new(), 0, 0, 894, 0)
	body.mouse_filter = Control.MOUSE_FILTER_PASS
	return body


static func build(u):
	u.map_fields.clear()
	var wallet = u.button(u.popup, 54, 187, 842, 130, "ece6ff", u.open.bind(19), 34)
	u.text_at(wallet, 4, 5, 346, 56, 38, u.tr2("Перерождение", "Rebirth"), "483977")
	u.text_at(
		wallet,
		4,
		57,
		346,
		66,
		50,
		u.combo_number(u.game.Evo.multiplier(u.state.rebirths)),
		"543aba"
	)
	u.box(wallet, 350, 24, 3, 82, "cec3f4", 1)
	gem(u, wallet, 369, 27, 73)
	u.text_at(wallet, 439, 4, 108, 122, 45, str(int(u.state.energy)), "452788")
	var entry = u.box(wallet, 551, 12, 279, 106, "593fac", 27)
	u.text_at(entry, 0, 0, 279, 106, 38, u.tr2("Улучшения", "Upgrades"), "ffffff")
	var body = scroll(u, 328, u.popup.size.y - 358)
	body.custom_minimum_size = Vector2(894, 1088)
	card(u, body, 14, false, u.state.world == 1)
	for i in [0, 1, 6, 7]:
		u.box(body, 442, 480 + i * 16, 10, 10, "9287da", 5)
	u.icon(body, 6, 405, 494, 84)
	card(u, body, 596, true, u.game.Evo.unlocked(u.state, 1))
	refresh(u)

	if (
		u.state.cycles.get("1", 0) > 0
		or (u.state.world == 1 and u.game.final_stage())
		or u.state.get("quarry_done", false)
	):
		body.custom_minimum_size.y = 1632
		body.get_parent().vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		var unknown = u.place(body, Control.new(), 26, 1130, 842, 462)
		var fog = art(u, unknown, 0, 0, true, false)
		fog.set_shader_parameter("landscape", preload("res://assets/mist.png"))
		u.label(unknown, "?", 240, 0, 362, 288, 207, "fff7dc", 16)
		u.icon(unknown, 14, 710, 40, 78)
		u.text_at(unknown, 0, 332, 842, 86, 48, u.tr2("Неизвестный мир", "Unknown world"), "ffffff")
