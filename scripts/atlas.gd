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
	if not second and enter:
		u.text_at(c, 15, 311, 812, 70, 53, u.tr2("Империя денег", "Money Empire"), "ffffff")
		u.text_at(c, 15, 381, 812, 60, 40, u.tr2("Вернуться в город", "Return to town"), "ffdc9a")
		return
	if not second:
		var chip = u.box(c, 26, 24, 202, 70, "09765a", 35, 3)
		u.label(chip, u.tr2("Здесь", "Here"), 0, 0, 202, 70, 39)
		u.label(c, u.tr2("Империя денег", "Money Empire"), 29, 314, 496, 66, 50).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		u.map_title = u.label(c, u.world_percent(), 30, 382, 515, 57, 37, "b6dafe")
		u.map_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		u.text_at(
			c,
			507,
			315,
			309,
			62,
			38,
			u.tr2("Перерождения · ", "Rebirths · ") + str(int(u.state.cycles.get("0", 0))),
			"c4d9ff"
		)
		u.map_rate = u.text_at(
			c,
			525,
			379,
			282,
			62,
			39,
			"+" + u.game.live_passive().fmt(u.state.en) + u.tr2("/с", "/s"),
			"7affd3"
		)
		return
	if not opened:
		u.label(c, "?", 282, 0, 278, 294, 228, "fff7dc", 16)
		var badge = u.box(c, 706, 30, 106, 106, "211947", 53, 4)
		u.icon(badge, 14, 13, 12, 80)
	u.label(
		c,
		(
			u.tr2("Эпоха металлов", "Age of Metals")
			if opened
			else u.tr2("Неизвестный мир", "Unknown world")
		),
		13,
		311,
		816,
		70,
		53
	)
	u.text_at(
		c,
		20,
		381,
		802,
		60,
		40,
		(
			(u.tr2("Вы здесь", "You are here") if here else u.tr2("В карьер", "Enter quarry"))
			if opened
			else u.tr2("Переродись в первом мире 1 раз", "Rebirth once in the first world")
		),
		"ffdc9a" if opened else "daccff"
	)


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
