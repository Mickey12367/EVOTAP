extends Control
const MobileStyle = preload("res://scripts/mobile_theme.gd")
const INK = MobileStyle.INK
const WHITE = "ffffff"
const BLUE = MobileStyle.BLUE
var skin = MobileStyle.new()
var F = skin.default_font
var game
var state
var audio
var world
var balance
var reward_dot
var reward_view
var week = 0
var expanded = ""
var last_lane = -1
var reward_offset = -1
var checked_at = -1

var settings_button
var balance_sizes = {}
var avatar_edge
var settings_edge
var pixel_scale
var tap
var rate
var meter
var bar
var upgrade
var festival
var combo
var popup
var page = -1
var footer
var portal
var backdrop
var next_row
var next_fill
var next_label
var next_xp
var shop_lines = []
var pending_views = {}
var preview_ms = 0.
var shop_balance
var rarity_badges = []
var volume
var effects_layer
var close_animation
var selected = []
var shop_body
var transaction = false
var transaction_lock
const Energy = preload("res://scripts/energy_panel.gd")
var map_title
var ring
var badge_level
var dot
var tutorial
var empire
var shown_level
var quote_key = []
var notice_time = 0.
var mode = 1
var tab = 0
var focus_id = 0
var pet_cost
var preview
var preview_pause = 0.
var pointer = -1
var portrait
var diagnostics
var current_streak
var controller
const C = preload("res://scripts/catalog.gd")
const P = preload("res://scripts/progression.gd")


func tr2(ru, en):
	return en if state.en else ru


func title(i):
	return tr2(
		[
			"Магазин",
			"Питомцы",
			"Главная",
			"Рост",
			"Меню",
			"Награды",
			"Карта миров",
			"Настройки",
			"Профиль",
			"Сброс",
			"Удалить всё?",
			"Питомец",
			"Деморежим",
			"FPS",
			"Проверка просадки",
			"Открытие",
			"С возвращением!",
			"Мой образ",
			"Мир питомцев",
			"Энергия",
			"Перерождение",
			"Демо · Эволюция"
		],
		[
			"Shop",
			"Pets",
			"Home",
			"Growth",
			"Menu",
			"Rewards",
			"World map",
			"Settings",
			"Profile",
			"Reset",
			"Delete all?",
			"Pet",
			"Demo",
			"FPS",
			"Session stability",
			"Hatch",
			"Welcome back!",
			"Appearance",
			"Pet World",
			"Energy",
			"Rebirth",
			"Demo · Evolution"
		]
	)[i]


func place(parent, o, x, y, w, h):
	parent.add_child(o)
	o.position = Vector2(x, y)
	o.size = Vector2(w, h)
	o.mouse_filter = MOUSE_FILTER_IGNORE
	return o


func style(c, r, b = 0, shadow = 0):
	return skin.surface(c, r, b, shadow)


func clipped_fill(parent, x, y, w, h, tint):
	var clip = place(parent, Control.new(), x, y, 0, h)
	clip.clip_contents = true
	box(clip, 0, 0, w, h, tint, int(h * .5))
	return clip


func box(p, x, y, w, h, c, r, b = 0, d = 0):
	var o = place(p, Panel.new(), x, y, w, h)
	o.add_theme_stylebox_override("panel", style(c, r, b, d))
	return o


func label(p, s, x, y, w, h, sz, c = WHITE, stroke = 0):
	var l = place(p, Label.new(), x, y, w, h)
	l.text = s
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var logo = s in ["EVO", "TAP"]
	l.add_theme_font_override(
		"font", preload("res://assets/Nunito.ttf") if logo else skin.heading if sz >= 49 else F
	)
	if not logo:
		stroke = 0 if stroke <= 6 else mini(8, stroke / 2)
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", Color(c))
	l.add_theme_color_override("font_outline_color", Color(INK))
	l.add_theme_constant_override("outline_size", stroke)
	if stroke:
		l.add_theme_color_override("font_shadow_color", Color(INK))
		l.add_theme_constant_override("shadow_offset_y", int(stroke * .45))
		l.add_theme_constant_override("shadow_outline_size", stroke)
	l.clip_text = true
	return l


var offers = []


func availability(control, enabled, radius = 30):
	if control.has_meta("available") and control.get_meta("available") == enabled:
		return
	control.set_meta("available", enabled)
	control.mouse_default_cursor_shape = CURSOR_POINTING_HAND if enabled else CURSOR_ARROW
	if control is BaseButton:
		control.disabled = not enabled
		control.add_theme_stylebox_override("disabled", skin.action_surface(MINT, radius, false))
		for mode in ["normal", "hover"]:
			control.add_theme_stylebox_override(mode, skin.action_surface(MINT, radius))
	else:
		control.focus_mode = FOCUS_ALL if enabled else FOCUS_NONE
		control.set_meta("armed", false)
		control.modulate = Color.WHITE
		control.add_theme_stylebox_override("panel", skin.action_surface(MINT, radius, enabled))


func offer(control, cost, radius = 30):
	offers.append([control, cost, radius])
	availability(control, game.money.cmp(cost) >= 0, radius)


func button(p, x, y, w, h, c, cb, r = 48, b = 0, d = 9):
	var o = box(p, x, y, w, h, c, r, 0, 0)
	o.focus_mode = FOCUS_ALL
	var ring = skin.keyboard_ring(r)
	o.draw.connect(
		func():
			if o.has_focus() and o.get_meta("keyboard", false):
				ring.draw(o.get_canvas_item(), Rect2(Vector2.ZERO, o.size))
	)
	o.focus_entered.connect(
		func():
			o.set_meta("keyboard", true)
			o.queue_redraw()
	)
	o.focus_exited.connect(
		func():
			o.modulate = Color.WHITE
			o.set_meta("key_down", false)
			o.queue_redraw()
	)
	if c in [MINT, BLUE] and h >= 88:
		o.add_theme_stylebox_override("panel", skin.action_surface(c, r))
	o.pivot_offset = o.size * .5
	o.mouse_filter = MOUSE_FILTER_STOP
	o.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	o.gui_input.connect(
		func(ev):
			if not o.get_meta("available", true):
				return
			if ev is InputEventKey and ev.is_action("ui_accept") and not ev.echo:
				var was_down = o.get_meta("key_down", false)
				o.set_meta("key_down", ev.pressed)
				o.modulate = Color(.85, .85, .85) if ev.pressed else Color.WHITE
				o.accept_event()
				if was_down and not ev.pressed:
					cb.call()
				return
			if ev is InputEventMouseButton:
				o.set_meta("keyboard", false)
				o.queue_redraw()
			if ev is InputEventMouseMotion and o.get_meta("armed", false):
				if (
					not Rect2(Vector2.ZERO, o.size).has_point(ev.position)
					or (
						o.mouse_filter == MOUSE_FILTER_PASS
						and (
							ev.global_position.distance_to(o.get_meta("origin", ev.global_position))
							> 22
						)
					)
				):
					o.modulate = Color.WHITE
					o.set_meta("armed", false)
			if ev is InputEventMouseButton and ev.button_index == 1:
				if ev.pressed:
					o.set_meta("origin", ev.global_position)
				var armed = o.get_meta("armed", false)
				o.set_meta("armed", ev.pressed)
				o.modulate = Color(.85, .85, .85) if ev.pressed else Color.WHITE
				if (
					armed
					and not ev.pressed
					and not ev.canceled
					and Rect2(Vector2.ZERO, o.size).has_point(ev.position)
				):
					audio.play(1, state)
					cb.call()
	)
	return o


func icon(p, i, x, y, w):
	var tex = TextureRect.new()
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.texture = load("res://assets/icon%d.svg" % i)
	return place(p, tex, x, y, w, w)


func build():
	clear_feedback()
	theme = skin
	selected.clear()
	for n in get_children():
		if n == effects_layer:
			continue
		remove_child(n)
		n.queue_free()
	mouse_filter = MOUSE_FILTER_IGNORE
	diagnostics = label(self, "", 0, 0, 1040, 40, 34, WHITE, 6)
	var avatar = button(self, 22, 22, 171, 171, "ffd529", open.bind(8), 90, 10)
	controller = get_parent().get_parent()
	avatar.clip_children = CLIP_CHILDREN_DISABLED
	portrait = face(avatar, 12, 10, 147)
	ring = preload("res://scripts/ring.gd").new()
	avatar.add_child(ring)
	ring.position = Vector2(85, 85)
	badge_level = label(box(avatar, 40, 134, 91, 51, INK, 25, 4), "", 0, -1, 91, 51, 35)
	dot = box(avatar, 128, 0, 42, 42, "ff384a", 21, 5)
	shown_level = state.level
	empire = preload("res://scripts/enterprise_panel.gd").new(self)
	tutorial = label(self, tr2("Нажми на монету", "Tap the coin"), 203, 0, 674, 85, 56, WHITE, 13)

	var pointer = preload("res://scripts/pointer.gd").new()
	tutorial.clip_text = false
	tutorial.add_child(pointer)
	pointer.position = Vector2(337, 80)
	settings_button = button(self, 926, 21, 128, 128, INK, open.bind(7), 65, 8)
	icon(settings_button, 7, 22, 22, 84)
	label(self, "EVO", 294, 0, 259, 120, 105, WHITE, 23)
	for side in [-1, 1]:
		for j in 2:
			var ray = box(self, 519 + side * (265 - j * 8), 67 - 29 * j, 39, 13, "ffda16", 7, 1, 3)
			ray.pivot_offset = ray.size * .5
			ray.rotation = -side * (.04 + j * .58)
	label(self, "TAP", 527, 0, 253, 120, 105, "ffda14", 23)
	balance = label(self, "", 0, 101, 0, 184, 158, WHITE, 24)
	tap = label(box(self, 204, 302, 360, 73, INK, 42), "", 0, 0, 360, 73, 42)
	rate = label(box(self, 584, 302, 298, 73, INK, 42), "", 0, 0, 298, 73, 42)
	for i in 2:
		var pict = icon(
			button(
				self, 21 + 884 * i, 331, 155, 155, ["ffd324", "944dff"][i], open.bind(5 + i), 45, 10
			),
			5 + i,
			15,
			14,
			125
		)
		if i == 0:
			reward_dot = box(pict.get_parent(), 115, -5, 40, 40, "e43a4e", 20, 4)
		if i == 1:
			portal = pict
			portal.pivot_offset = portal.size * .5
	festival = label(box(self, 199, 383, 682, 64, "32426c", 30), "", 7, 0, 668, 64, 36, "ffe0a6")
	combo = label(self, "", 250, 0, 580, 65, 43, "ffed39", 15)
	footer = place(self, Control.new(), 0, 0, 1080, 505)
	var target = button(footer, 119, -10, 842, 132, "00000000", open_progress, 48)
	var track = box(target, 0, 15, 842, 101, INK, 51)
	box(track, 16, 15, 810, 71, "253f78", 37)
	bar = clipped_fill(track, 16, 15, 810, 71, "1bc88e")
	meter = label(track, "", 0, 0, 842, 101, 55, WHITE, 14)
	var buy = button(footer, 102, 136, 876, 136, MINT, purchase.bind(0), 64, 4, 19)
	upgrade = label(buy, "", 0, 0, 876, 136, 65, WHITE, 17)
	box(footer, 9, 319, 1062, 170, "fffaf4", 58, 5, 10)
	for i in 5:
		var home = i == 2
		var btn = button(
			footer,
			15 + i * 211,
			329,
			206,
			144,
			BLUE if home else "fffaf4",
			open.bind(i),
			40,
			5 if home else 0,
			7 if home else 0
		)
		selected.append(btn)
		if i == 1:
			pet_dot = box(btn, 145, 3, 36, 36, "ed355a", 18, 4)
		icon(btn, i, 52, 0, 101)
		label(btn, title(i), 0, 93, 206, 50, 37, WHITE if home else INK, 9 if home else 0)
	effects_layer = (
		place(self, Control.new(), 0, 0, 1080, 1920) if not effects_layer else effects_layer
	)
	move_child(effects_layer, -1)
	layout()
	refresh()


func layout():
	var v = get_viewport_rect().size
	var inset = Vector2.ZERO
	var sides = Vector2.ZERO
	pixel_scale = v.x / maxf(1, get_window().size.x)
	if OS.has_feature("web"):
		# Safari normally excludes the notch. Fullscreen/PWA additionally exposes safe-area insets.
		var css = (
			JavaScriptBridge
			. eval(
				"""(function(){
   const el=document.createElement('div');
   el.style.cssText='padding:env(safe-area-inset-top) env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left)';
   document.body.appendChild(el);
   const style=getComputedStyle(el);
   const result=[parseFloat(style.paddingTop)||0,parseFloat(style.paddingBottom)||0,window.innerHeight,window.innerWidth,parseFloat(style.paddingLeft)||0,parseFloat(style.paddingRight)||0];
   el.remove();return JSON.stringify(result);
  })()"""
			)
		)
		if css:
			var bounds = JSON.parse_string(css)
			pixel_scale = v.x / maxf(1, bounds[3])
			sides = Vector2(bounds[4], bounds[5]) * pixel_scale
			inset = Vector2(bounds[0], bounds[1]) * v.y / maxf(1, bounds[2])
	elif OS.has_feature("mobile"):
		var safe = DisplayServer.get_display_safe_area()
		var window = DisplayServer.window_get_size()
		if safe.size.y > 0:
			sides = Vector2(safe.position.x, maxi(0, window.x - safe.end.x)) * pixel_scale
			pixel_scale *= maxf(1, DisplayServer.screen_get_dpi() / 160.)
			inset = Vector2(safe.position.y, maxi(0, window.y - safe.end.y)) * v.y / window.y
	position.y = inset.x
	v.y -= inset.x + inset.y
	position.x = (v.x - 1080) / 2
	size = Vector2(1080, v.y)
	if state.world == 1:
		layout_mine()
		return
	layout_amount(maxf(0, sides.x - position.x), maxf(0, sides.y - position.x))
	world.street.layout_flight(world, self)
	footer.position.y = v.y - 505
	combo.position.y = 451
	combo.position.x = 250
	diagnostics.position = Vector2(20, v.y - 555)
	if is_instance_valid(backdrop):
		backdrop.position = -position
		backdrop.size = get_viewport_rect().size
	if is_instance_valid(popup):
		popup.position.y = (v.y - popup.size.y) * .5


func layout_mine():
	pass


func layout_amount(left, right):
	var avatar = ring.get_parent()
	avatar.position.x = 22 + left
	settings_button.position.x = 926 - right
	var extent = maxf(
		ring.position.x + ring.OUTER,
		maxf(dot.get_rect().end.x, badge_level.get_parent().get_rect().end.x)
	)
	avatar_edge = (
		avatar.position.x
		+ avatar.pivot_offset.x
		+ (extent - avatar.pivot_offset.x) * ring.MAX_SCALE
	)
	settings_edge = settings_button.position.x
	var half = floorf(minf(540 - avatar_edge, settings_edge - 540) - 9 * pixel_scale)
	if balance.size.x != 2 * half:
		balance.position.x = 540 - half
		balance.size.x = 2 * half
		balance_sizes.clear()
		balance.text = ""
		display_amount(game.money.fmt(state.en))


func display_amount(value):
	if balance.text == value:
		return
	# Tabular Rubik digits. Reserve both fractional places through integer ticks.
	var number = value.trim_suffix(" ₽")
	var stop = 0
	while stop < number.length() and number[stop] in "0123456789,":
		stop += 1
	var shape = (
		"8".repeat(number.left(stop).get_slice(",", 0).length())
		+ ",88"
		+ number.substr(stop)
		+ " ₽"
	)
	if not balance_sizes.has(shape):
		var font = balance.get_theme_font("font")
		var limit = balance.size.x - 2 * (balance.get_theme_constant("outline_size") + 5)
		var lo = 1
		var hi = 158
		while lo < hi:
			var mid = ceili((lo + hi) * .5)
			if font.get_string_size(shape, 0, -1, mid).x <= limit:
				lo = mid
			else:
				hi = mid - 1
		balance_sizes[shape] = lo
	var px = balance_sizes[shape]
	if balance.get_theme_font_size("font_size") != px:
		balance.add_theme_font_size_override("font_size", px)
	balance.text = value


func fit(l, s, sz):
	if l.text == s:
		return
	l.text = s
	l.add_theme_font_size_override(
		"font_size",
		mini(
			sz,
			int(
				(
					(l.size.x - 36)
					* sz
					/ maxf(1, l.get_theme_font("font").get_string_size(s, 0, -1, sz).x)
				)
			)
		)
	)


var draft_id = -1
var draft_frame = 0
var frame_mode = false


func face(p, x, y, w, id = -2, trim = -1):
	if id == -2:
		id = state.avatar
	if trim == -1:
		trim = state.frame
	var outline = box(
		p,
		x,
		y,
		w,
		w,
		(
			"ffcb42"
			if trim == 25
			else (
				"6d42ac"
				if trim == 30
				else {41: "b76033", 42: "246997", 43: "138668", 44: "ef9326"}.get(trim, WHITE)
			)
		),
		int(w / 2)
	)
	var rim = roundi(w * (.06 if trim else .028))
	var d = w - 2 * rim
	var frame = box(outline, rim, rim, d, d, "77a3c6", int(d / 2))
	frame.clip_children = CLIP_CHILDREN_AND_DRAW
	if id < 0:
		icon(frame, 8, 0, 0, d)
	else:
		picture(frame, "portrait%d" % id, 0, 0, d, d)
	if trim:
		var points = {30: 8, 41: 6, 42: 8, 43: 5, 44: 12}.get(trim, 4)
		for j in points:
			var v = Vector2.from_angle(PI / 4 + TAU * j / points) * w * .459
			var jewel = box(
				outline,
				w * .463 + v.x,
				w * .463 + v.y,
				w * .074,
				w * .074,
				{30: "82fbe7", 41: "ffd3a0", 42: "b5efff", 43: "fff49e", 44: "fffed2"}.get(
					trim, "ffffe2"
				),
				3
			)
			jewel.pivot_offset = jewel.size * .5
			jewel.rotation = TAU * j / points if trim >= 41 else PI * .25
	return outline


func edit_face():
	draft_id = state.avatar
	draft_frame = state.frame
	frame_mode = false
	open(17)


func commit_face():
	if draft_frame and draft_frame not in state.badges and draft_frame not in state.book.frames:
		return
	if draft_id != -1 and draft_id not in state.pets:
		return
	state.frame = draft_frame
	ring.frame = draft_frame
	ring.queue_redraw()
	set_face(draft_id)


func refresh():
	if state.level > shown_level:
		ring.pulse = 1.
		ring.display = 0.
		shown_level = state.level
		audio.play(4, state)
	var q = game.rewards
	if checked_at != q.now():
		checked_at = q.now()
		q.ensure()
		reward_dot.visible = not q.ready().is_empty()
		if page == 5 and is_instance_valid(reward_view):
			reward_view.tick()
	badge_level.text = str(state.level)
	dot.visible = P.pending(state) > 0
	pet_dot.visible = game.pets.notice()
	ring.frame = state.frame
	tutorial.visible = not state.tutorial and page < 0
	if page == 8 and tab == 1 and is_instance_valid(current_streak):
		fit(current_streak, combo_number(game.combo()), 41)
	if is_instance_valid(pet_cost):
		update_cost()

	display_amount(game.money.fmt(state.en))
	if state.fest >= 0:
		fit(festival, game.life.caption(state), 36)
	fit(tap, "+" + game.live_tap().fmt(state.en) + tr2(" за тап", " / tap"), 43)
	fit(rate, "+" + game.live_passive().fmt(state.en) + tr2("/с", "/s"), 43)
	var cost = game.price(0)
	fit(upgrade, tr2("Улучшить тап   ", "Upgrade tap   ") + cost.fmt(state.en), 66)
	availability(upgrade.get_parent(), game.money.cmp(cost) >= 0, 64)
	for entry in offers:
		if is_instance_valid(entry[0]):
			availability(entry[0], game.money.cmp(entry[1]) >= 0, entry[2])
	if page == 1 and tab == 3 and is_instance_valid(panel):
		panel.refresh_training()
	meter_goal = clampf(game.progress(), 0, 1)
	bar.size.x = 810 * meter_goal
	bar.visible = meter_goal > 0
	var caption = tr2("Эволюция ", "Evolution ") + stage_percent(meter_goal)
	if game.eligible():
		caption = tr2("Эволюция до ", "Evolve to ") + game.face(state.stage + 1)
	if game.final_stage():
		caption = tr2("Переродиться", "Rebirth")
	fit(meter, caption, 55)
	if page == 3 and tab == 1:
		empire.refresh()
	if page == 3 and tab == 0 and is_instance_valid(growth_readout):
		refresh_growth()
	combo.text = (
		(combo_number(game.combo()) + "   •   " + str(game.streak)) if game.streak >= 10 else ""
	)

	if page == 1 and tab == 2 and is_instance_valid(panel):
		panel.refresh_wallet()
	if page == 0:
		refresh_shop()
	if page == 6 and is_instance_valid(map_title):
		map_title.text = world_percent()
		fit(map_rate, "+" + game.live_passive().fmt(state.en) + tr2("/с", "/s"), 39)


var meter_goal = 0.


func animate(dt):
	if page == 0:
		check_stock_views()
	if page == 3 and tab == 1:
		empire.check_view()
	var t = Time.get_ticks_msec() * .002
	ring.update(dt, 1. if state.level == P.CAP else float(state.xp) / P.need(state.level))
	if tutorial.visible:
		tutorial.position.y = size.y * .5 - 521 + 10 * sin(t * 3)
	if page == 11 and is_instance_valid(preview):
		if pointer == -1:
			preview_pause = maxf(0., preview_pause - dt)
			if preview_pause == 0.:
				preview.rotation.y += dt * .68
		preview.clock += dt
		preview.pose()
	if notice_time > 0.:
		notice_time -= dt
		if notice_time <= 0.:
			clear_feedback()
	festival.get_parent().visible = page < 0 and state.fest >= 0

	portal.scale = Vector2.ONE * (1. + .037 * sin(t * 1.6))
	portal.rotation = .046 * sin(t)
	for badge in rarity_badges:
		badge.modulate = Color.from_hsv(fmod(t * .14, 1.), .78, 1.)


func purchase(i):
	if game.buy(i, mode if page == 0 else 1):
		checked_at = -1
		audio.play(2, state)
		world.react(0., true)
		refresh()
		if page == 0 and i != 0:
			flash(tr2("Куплено!", "Purchased!"))
	else:
		flash(tr2("Недостаточно средств", "Need more coins"), true)


var notice
var row_y
var modal_height
const MINT = MobileStyle.GREEN
var feedback_target


func clear_feedback():
	notice_time = 0.
	if is_instance_valid(notice):
		notice.hide()
		notice.queue_free()
	if is_instance_valid(feedback_target):
		feedback_target.show()
	notice = null
	feedback_target = null


# Local, non-interactive feedback lives only as long as its owner.
func flash(message, failed = false):
	clear_feedback()
	if page < 0 and not failed:
		return
	feedback_target = popup_title if page >= 0 else upgrade
	if not is_instance_valid(feedback_target):
		return
	var target = feedback_target
	target.hide()
	notice = label(
		target.get_parent(),
		"",
		target.position.x,
		target.position.y,
		target.size.x,
		target.size.y,
		42,
		WHITE if page < 0 else "a02d35" if failed else "006e59"
	)
	fit(notice, message, 43)
	notice_time = 2.8 if failed else 1.65


func row(s, cb = Callable(), c = BLUE):
	var item = (
		button(popup, 55, row_y, 840, 112, c, cb, 42, 0, 8)
		if cb.is_valid()
		else box(popup, 55, row_y, 840, 112, MobileStyle.PAPER, 24)
	)
	fit(label(item, "", 0, 0, 840, 112, 48, WHITE if cb.is_valid() else INK), s, 48)
	row_y += 136
	return item


func picture(parent, path, x, y, w, h):
	var tex = TextureRect.new()
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.texture = load("res://assets/" + path + ".png")
	return place(parent, tex, x, y, w, h)


func stop_preview():
	if is_instance_valid(panel) and is_instance_valid(panel.viewport):
		panel.viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		panel.viewport.process_mode = Node.PROCESS_MODE_DISABLED

	if not is_instance_valid(preview):
		return
	var view = preview.get_viewport()
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	view.process_mode = Node.PROCESS_MODE_DISABLED
	preview = null


func hide_panel():
	clear_feedback()
	offers.clear()
	stop_preview()
	var prev = popup
	var veil = backdrop
	popup = null
	backdrop = null
	if not is_instance_valid(prev):
		return
	prev.mouse_filter = MOUSE_FILTER_IGNORE
	prev.hide()
	prev.queue_free()
	veil.queue_free()


func open(i, requested_tab = -1):
	if transaction or is_instance_valid(controller.cinematic):
		return
	if i == 20:
		if not game.final_stage() or state.world != 0:
			return
		if state.away_secs > 0:
			open(16)
			return
	if i in [18, 21] and not game.demo:
		return
	if i == 1 and (requested_tab == 10 or (requested_tab < 0 and page == 1 and tab == 10)):
		requested_tab = 2
	if (
		i == 1
		and state.receipt
		and (requested_tab in [-1, 2] or (requested_tab == 0 and page == 11))
	):
		i = 15
	if controller.perf.running and i != 2:
		return
	rarity_badges.clear()
	pending_views.clear()
	shop_lines.clear()
	quote_key = []
	if requested_tab >= 0:
		tab = requested_tab
	elif page != i and not (i == 1 and page == 11):
		tab = 0
	clear_feedback()
	var prev_page = page
	if close_animation and close_animation.is_running():
		close_animation.kill()
	for j in selected.size():
		selected[j].modulate = Color.WHITE if i == 2 or i == j else Color(.82, .87, 1)
	if i == 2:
		stop_preview()
		if is_instance_valid(popup):
			close_animation = create_tween()
			close_animation.set_parallel()
			close_animation.tween_property(popup, "scale", Vector2.ONE * .91, .114)
			close_animation.tween_property(popup, "modulate:a", 0., .114)
			close_animation.tween_property(backdrop, "modulate:a", 0., .114)
			close_animation.chain().tween_callback(hide_panel)
		page = -1
		world.react()
		return
	hide_panel()
	page = i
	if prev_page != i:
		audio.play(5, state)
	backdrop = place(self, ColorRect.new(), 0, 0, 1080, 1920)
	backdrop.color = Color("071939a8")
	backdrop.mouse_filter = MOUSE_FILTER_STOP
	modal_height = [
		1550,
		1540,
		0,
		1540,
		1305,
		1720,
		1456,
		1716,
		1540,
		659,
		659,
		1530,
		1790,
		1600,
		1640,
		1490,
		812,
		1530,
		1530,
		1560,
		1550,
		1600
	][i]
	popup = box(self, 65, 0, 950, modal_height, MobileStyle.PAPER, 56, 4, 16)
	popup.pivot_offset = popup.size * .5
	layout()
	popup.mouse_filter = MOUSE_FILTER_STOP
	var header = box(popup, 22, 22, 906, 134, MobileStyle.PAPER, 39)
	icon(
		header, [0, 1, 2, 3, 4, 5, 6, 7, 8, 14, 14, 1, 7, 7, 7, 1, 5, 1, 1, 6, 6, 6][i], 22, 11, 113
	)
	var start_x = 136
	popup_title = label(header, "", start_x, 0, 763 - start_x, 128, 60, INK)
	fit(popup_title, title(i), 60)
	box(popup, 55, 164, 840, 3, "e8e4de", 1)
	label(
		button(header, 765, 0, 132, 132, "edf2f7", open.bind(6 if i == 19 else 2), 66, 0, 0),
		"×",
		0,
		-4,
		132,
		132,
		65,
		INK
	)
	if prev_page != page and page != 15:
		popup.scale = Vector2.ONE * .89
		(
			popup
			. create_tween()
			. tween_property(popup, "scale", Vector2.ONE, .212)
			. set_ease(Tween.EASE_OUT)
			. set_trans(Tween.TRANS_BACK)
		)
		backdrop.modulate.a = .43
		backdrop.create_tween().tween_property(backdrop, "modulate:a", 1., .139)
	row_y = 196
	match i:
		0:
			shop()
		1, 15, 16, 17, 18:
			collection()
		3:
			action(
				popup,
				49,
				185,
				417,
				107,
				tr2("Эволюция", "Evolution"),
				open.bind(3, 0),
				BLUE if not tab else "617287"
			)
			action(
				popup,
				482,
				185,
				417,
				107,
				tr2("Бизнес", "Business"),
				empire.show,
				BLUE if tab else "617287"
			)
			if not tab and empire.coffee_ready():
				box(popup, 850, 194, 32, 32, "ed355a", 16, 3).name = "CoffeeDot"
			if tab:
				empire.render()
				return
			var city = box(popup, 55, 319, 840, 216, "84dcff", 42)
			city.clip_children = CLIP_CHILDREN_ONLY
			picture(city, "square" if world.rich else "yard", 0, -24, 840, 384)
			fit(
				label(city, "", 0, 99, 840, 90, 59, WHITE, 14),
				game.current()[6 + int(state.en)],
				57
			)
			growth_readout = text_at(popup, 50, 544, 850, 74, 47, "")
			growth_target = text_at(popup, 50, 618, 850, 70, 43, "")
			var lane = box(popup, 72, 704, 806, 20, "dce4ef", 10)
			growth_fill = clipped_fill(lane, 0, 0, 806, 20, MINT)
			growth_left = text_at(popup, 50, 737, 850, 76, 40, "", "48618a")
			var pair = values_line(popup, 54, 828, 842, 96, 44, BLUE, true)
			var current = (
				tr2("Множитель этапа ", "Stage multiplier ") + combo_number(game.current()[5])
			)
			pair.display(
				current, "" if game.final_stage() else combo_number(C.DENOMINATIONS[state.stage][5])
			)
			row_y = 974
			if not game.final_stage():
				evolve_button = row(
					tr2("Перейти к ", "Advance to ") + game.face(state.stage + 1),
					controller.advance.bind(state.stage, false),
					MINT
				)
				var ratio = float(C.DENOMINATIONS[state.stage][5]) / game.current()[5]
				var delta = game.N.decimal((ratio - 1.) * 100, 2, state.en)
				growth_change = text_at(
					popup,
					54,
					1106,
					842,
					101,
					39,
					tr2("Базовый доход за тап +", "Base tap income +") + delta + "%",
					"46617c"
				)
				skip_button = row(
					tr2("Все этапы без анимации", "All available · skip animations"),
					controller.advance.bind(state.stage, true)
				)
			else:
				row(tr2("Переродиться", "Rebirth"), open.bind(20), MINT)
			row(empire.goal(), empire.show)
			row(title(0), open.bind(0), BLUE)
			refresh_growth()
		8:
			profile()
		11:
			inspect_pet()
		12:
			demo_panel()
		13:
			benchmark()
		14:
			suite_panel()
		4:
			face(popup, 387, 181, 176)
			label(popup, "EVOTAP  v0.5.1 RC2", 55, 350, 840, 85, 56, INK)
			label(
				popup,
				(
					tr2("Демо · прогресс не сохраняется", "Demo · progress is temporary")
					if game.demo
					else tr2("Каждый клик меняет мир.", "Every tap changes the world.")
				),
				55,
				431,
				840,
				69,
				41,
				"4c70a5"
			)
			row_y = 540
			row(title(8) + "   ·   " + state.nickname, open.bind(8))
			row_y += 65
			row(title(7), open.bind(7))
			row(
				tr2(
					"Обычная игра" if game.demo else "Деморежим",
					"Normal game" if game.demo else "Demo"
				),
				get_parent().get_parent().switch_mode,
				"506587"
			)
			if game.demo:
				row(title(12), open.bind(12), MINT)
				row(
					tr2("Первый вход в карьер", "First quarry visit"),
					controller.mine_demo,
					"7352be"
				)
			elif (
				not state.taps
				and not state.rebirths
				and not game.total.m
				and not state.pets
				and not state.get("imported", false)
			):
				for entry in [["preview50rc2", "0.5.0 RC2"], ["preview51rc1", "0.5.1 RC1"]]:
					if game.Store.legacy(entry[0]):
						row(
							tr2("Импорт копии ", "Import copy ") + entry[1],
							ask_copy.bind(entry[0], entry[1]),
							"7352be"
						)
		5:
			game.rewards.ensure()
			if requested_tab < 0:
				var lane = game.rewards.preferred(last_lane)
				reward_offset = -1
				expanded = ""
				tab = maxi(0, lane - 1)
				week = int(lane == 1)
			last_lane = week if tab == 0 else tab + 1
			reward_view = preload("res://scripts/reward_panel.gd").new()
			popup.add_child(reward_view)
			reward_view.start(self)
		19:
			Energy.shop(self)
		20:
			Energy.confirm(self)
		21:
			Energy.demo(self)
		6:
			world_map()
		7:
			settings()
		9, 10:
			icon(popup, 14, 397, 205, 156)
			label(
				popup, tr2("Действие необратимо", "This cannot be undone"), 0, 367, 950, 80, 47, INK
			)
			row_y = 472
			if i == 9:
				row(tr2("Сбросить прогресс?", "Reset progress?"), open.bind(10), "ed4a59")
			else:
				row(tr2("Да, удалить", "Yes, delete"), get_parent().get_parent().reset, "ed4a59")


var store_scroll
var sku = []


func jump_extra(key):
	if page != 0:
		open(0)
	if page == 0 and key in sku:
		var target = store_scroll
		await get_tree().process_frame
		if is_instance_valid(target) and target == store_scroll:
			target.scroll_vertical = maxi(0, sku.find(key) * 211 - 230)


func next_upgrade():
	var start = 1
	for key in game.U.EXTRA:
		var item = game.U.EXTRA[key]
		if state.level >= item.at:
			start = item.at
			continue
		var goal = 0
		var done = state.xp
		for lv in range(start, item.at):
			goal += P.need(lv)
			if lv < state.level:
				done += P.need(lv)
		fit(next_label, tr2("Ур. ", "Lv. ") + str(item.at) + " · " + item.title[int(state.en)], 39)
		fit(next_xp, tr2("Ещё ", "Need ") + str(goal - done) + " XP", 34)
		next_fill.size.x = 746. * done / goal
		return
	next_row.hide()
	store_scroll.position.y = 422
	store_scroll.size.y = 1070


func shop():
	var wallet = box(popup, 50, 189, 850, 96, INK, 42)
	icon(wallet, 16, 22, 7, 84)
	shop_balance = label(wallet, "", 108, 0, 699, 94, 52)
	for i in 4:
		var amount = game.U.MODES[i]
		action(
			popup,
			49 + i * 216,
			308,
			203,
			88,
			["×1", "×10", "×100", "MAX"][i],
			buy_mode.bind(amount),
			BLUE if amount == mode else "83a2c2"
		)
	next_row = box(popup, 50, 413, 850, 102, "e8eef5", 24)
	box(next_row, 32, 22, 38, 44, INK, 19)
	box(next_row, 40, 30, 22, 30, "e8eef5", 11)
	box(next_row, 24, 44, 54, 38, INK, 8)
	next_label = label(next_row, "", 88, 2, 482, 62, 39, INK)
	next_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	next_xp = label(next_row, "", 570, 2, 269, 62, 34, "385779")
	box(next_row, 90, 70, 746, 14, "c6d4e4", 7)
	next_fill = clipped_fill(next_row, 90, 70, 746, 14, BLUE)
	store_scroll = place(popup, ScrollContainer.new(), 38, 526, 875, 966)
	store_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	store_scroll.mouse_filter = MOUSE_FILTER_STOP
	var list = Control.new()
	list.mouse_filter = MOUSE_FILTER_PASS
	store_scroll.add_child(list)
	sku = game.U.BASE.duplicate()
	refresh_shop()


func append_stock():
	var list = store_scroll.get_child(0)
	for key in game.U.EXTRA:
		if state.level >= game.U.EXTRA[key].at and key not in sku:
			sku.append(key)
	list.custom_minimum_size = Vector2(848, sku.size() * 211)
	var names = {
		0: tr2("Сила нажатия", "Tap power"),
		1: tr2("Автокликер", "Auto tap"),
		3: tr2("Критический удар", "Critical hit"),
		4: tr2("Усилитель дохода", "Income boost")
	}
	for pos in range(shop_lines.size(), sku.size()):
		var j = sku[pos]
		var item = game.U.EXTRA.get(j)
		var title = item.title[int(state.en)] if item else names[j]
		var card = box(list, 0, pos * 211, 848, 206, MobileStyle.PAPER, 24)
		box(card, 10, 204, 821, 2, "e7dfd7", 1)
		box(card, 11, 26, 142, 142, ["fff3cd", "dcf4ff", "ffe1ec", "f0e2ff"][pos % 4], 46)
		icon(card, item.icon if item else j + 9, 20, 35, 124)
		var name_label = text_at(card, 164, 11, 437, 64, 43, title)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var lvl = label(card, "", 174, 72, 413, 49, 34, "536883")
		lvl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var stats = values_line(card, 164, 119, 422, 66, 38, "194581")
		var buy = button(card, 596, 29, 245, 133, MINT, purchase.bind(j), 36, 0, 8)
		buy.mouse_filter = MOUSE_FILTER_PASS
		var verb = label(buy, tr2("Купить", "Buy"), 0, 5, 245, 54, 36, WHITE, 5)
		var price = label(buy, "", 0, 53, 245, 70, 40, WHITE, 6)
		shop_lines.append([lvl, stats, buy, price, null, verb])
		if item and j not in state.seen_extras:
			var tag = label(card, tr2("Новое", "New"), 426, 73, 145, 48, 33, "007650")
			pending_views[j] = tag


func check_stock_views():
	if pending_views.is_empty() or not is_instance_valid(store_scroll):
		return
	for key in pending_views.keys():
		var tag = pending_views[key]
		if not is_instance_valid(tag):
			pending_views.erase(key)
		elif store_scroll.get_global_rect().encloses(tag.get_global_rect()):
			state.seen_extras.append(key)
			tag.create_tween().tween_callback(tag.hide).set_delay(1.6)
			pending_views.erase(key)
			game.save()


func buy_mode(amount):
	var y = store_scroll.scroll_vertical
	mode = amount
	open(0)
	store_scroll.set_deferred("scroll_vertical", y)


func refresh_shop():
	var snapshot = [
		game.money.pack(),
		state.levels.duplicate(),
		state.extras.duplicate(),
		mode,
		state.level,
		state.xp
	]
	if quote_key == snapshot:
		return
	var changed = quote_key.is_empty() or quote_key[4] != state.level
	var xp_changed = changed or quote_key[5] != state.xp
	quote_key = snapshot
	if xp_changed:
		next_upgrade()
	if changed:
		append_stock()
	fit(shop_balance, tr2("Баланс    ", "Balance    ") + game.money.fmt(state.en), 52)
	for pos in shop_lines.size():
		var line = shop_lines[pos]
		var i = sku[pos]
		var q = game.quote(i, mode)
		var n = q.level - q.n
		var capped = i is String and n >= game.U.EXTRA[i].cap
		var effect = game.benefit(i)
		var signature = [n, q.ok, q.n, effect]
		if line[4] == signature:
			continue
		line[4] = signature
		fit(line[0], tr2("Ур. ", "Lv. ") + str(n) + ("  +%d" % q.n if q.n else ""), 36)
		var unit = (
			tr2(" за тап", " /tap")
			if i is int and i == 0
			else tr2("/с", "/s") if i is int and i == 1 else ""
		)
		if str(i) == "jubilee":
			unit = tr2(" / 100", " / 100")
		if q.n:
			line[1].display(effect, game.benefit(i, q.n) + unit)
		else:
			line[1].display(effect + unit)
		availability(line[2], q.ok, 36)
		line[5].visible = not capped
		line[3].position.y = 30 if capped else 53
		fit(line[3], tr2("Макс.", "Max.") if capped else q.cost.fmt(state.en) if q.n else "—", 43)


func values_line(parent, x, y, w, h, font_size, tint, centered = false):
	var pair = place(parent, preload("res://scripts/value_pair.gd").new(), x, y, w, h)
	pair.font = skin.heading if font_size >= 49 else F
	pair.tint = Color(tint)
	pair.font_size = font_size
	pair.centered = centered
	return pair


func text_at(p, x, y, w, h, sz, s, col = INK):
	var l = label(p, "", x, y, w, h, sz, col)
	fit(l, s, sz)
	return l


func action(p, x, y, w, h, s, callback, c = BLUE):
	return text_at(button(p, x, y, w, h, c, callback, 32, 0, 6), 0, 0, w, h, 41, s, WHITE)


func set_tab(n):
	tab = n
	open(page)


func tabs(names):
	for j in names.size():
		action(
			popup,
			44 + 290 * j,
			188,
			281,
			99,
			names[j],
			set_tab.bind(j),
			BLUE if tab == j else "829dbe"
		)


var pc = {
	"offset": 0,
	"query": "",
	"sorting": 0,
	"filter": 0,
	"egg": 0,
	"pool": -1,
	"batch": 0,
	"mode": 0,
	"pulse": false
}
var panel
var popup_title
var trace


func manual_f():
	if not game.demo:
		return
	if is_instance_valid(trace):
		var report = trace.summary()
		DisplayServer.clipboard_set(report)
		trace.publish()
		var sheet = box(popup, 37, 200, 876, 1000, "f7faff", 37, 2, 12)
		sheet.mouse_filter = MOUSE_FILTER_STOP
		var field = place(sheet, TextEdit.new(), 25, 24, 826, 765)
		field.mouse_filter = MOUSE_FILTER_STOP
		field.editable = false
		field.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
		field.add_theme_font_size_override("font_size", 34)
		field.text = report
		action(
			sheet,
			33,
			822,
			810,
			120,
			tr2("Копировать и закрыть", "Copy and close"),
			func():
				DisplayServer.clipboard_set(report)
				sheet.queue_free()
		)
		print(report)
		return
	var m = controller
	m.simulate(true)
	var q = m.ui
	q.adopt()
	q.game.money = m.Game.N.new(1e14)
	m.stage_demo(13)
	q.trace = preload("res://scripts/gesture_check.gd").new()
	q.trace.ui = q
	q.add_child(q.trace)
	q.open(1, 2)
	q.trace.publish()


var pet_dot


func collection():
	panel = preload("res://scripts/pet_panel.gd").new()
	popup.add_child(panel)
	panel.build(self)


func upgrade_pet(id):
	focus_id = id
	open(1, 3)


func status(id):
	if not id in state.pets:
		return tr2("Купить за 5 ₽", "Buy for 5 ₽")
	return tr2("В команде", "Equipped") if id in state.active else tr2("В запасе", "Reserve")


func pet_card(id):
	var card = box(popup, 47, 821, 856, 660, WHITE, 46, 0, 7)
	picture(card, "portrait%d" % id, 16, 19, 346, 346)
	text_at(card, 353, 32, 486, 91, 65, C.NAMES[id][int(state.en)])
	text_at(card, 353, 123, 486, 66, 38, C.BREEDS[id][int(state.en)], "5074a2")
	var badge = game.R.RARITY[C.RARITY[id]]
	text_at(
		box(card, 432, 206, 321, 62, badge[2], 31), 0, 0, 321, 62, 38, badge[int(state.en)], WHITE
	)
	text_at(
		card, 349, 279, 490, 88, 44, "+" + game.N.new(game.pets.base(id)).fmt() + tr2("/с", "/s")
	)
	if id not in state.pets:
		pet_cost = text_at(card, 10, 377, 836, 91, 42, "")
		update_cost()
		action(card, 355, 492, 468, 120, tr2("Купить за 5 ₽", "Buy for 5 ₽"), adopt, MINT)
	else:
		text_at(
			card,
			10,
			377,
			836,
			91,
			42,
			(
				tr2("Уровень ", "Level ")
				+ "%d / %d · " % [state.pet_levels[id], C.MAX_PET_LEVEL]
				+ status(id)
			)
		)
		equip_button(card, id, 355, 492, 468)
	action(card, 32, 492, 299, 120, tr2("Смотреть 3D", "View 3D"), select_pet.bind(id))


func update_cost():
	var delta = game.N.new(C.COST).sub(game.money)
	var enough = delta.m <= 0
	fit(
		pet_cost,
		(
			tr2("Можно забрать домой!", "Ready to come home!")
			if enough
			else tr2("Осталось заработать ", "Still needed  ") + delta.fmt()
		),
		43
	)


func adopt():
	if game.adopt():
		world.set_pets(state.active, true)
		open(2)
		audio.play(6, state)
	else:
		flash(tr2("Недостаточно средств", "Not enough money"), true)


func equip_button(p, id, x, y, w):
	var active = id in state.active
	action(
		p,
		x,
		y,
		w,
		120,
		tr2("Снять", "Unequip") if active else tr2("В команду", "Equip"),
		equip.bind(id),
		"7958d4" if active else MINT
	)


func equip(id):
	if game.equip(id):
		world.set_pets(state.active)
		open(1, 0)
	else:
		flash(tr2("Нет свободного места", "Team is full"), true)


func select_pet(id):
	if id != 0 and not id in state.pets:
		return
	focus_id = id
	if state.new_pets.has(id):
		state.new_pets.erase(id)
		game.save()
	open(11)


func show_rendered(view, image, placeholder, started):
	# A transparent TextureRect cannot drive UPDATE_WHEN_VISIBLE.
	await RenderingServer.frame_pre_draw
	await RenderingServer.frame_post_draw
	if (
		not is_instance_valid(view)
		or not is_instance_valid(preview)
		or preview.get_viewport() != view
	):
		return
	preview_ms = (Time.get_ticks_usec() - started) / 1000.
	image.modulate.a = 1
	view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	placeholder.queue_free()


func turn_pet(e):
	if page != 11 or not is_instance_valid(preview):
		return
	if e is InputEventScreenTouch:
		if e.pressed and pointer == -1:
			pointer = e.index
		elif not e.pressed and e.index == pointer:
			pointer = -1
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and pointer < 0:
		pointer = -2 if e.pressed else -1
	elif (
		(e is InputEventScreenDrag and e.index == pointer)
		or (e is InputEventMouseMotion and pointer == -2)
	):
		preview.rotation.y += e.relative.x * TAU / 836.
		preview_pause = 2.5


func inspect_pet():
	var started = Time.get_ticks_usec()
	var id = focus_id
	var panel = box(popup, 57, 184, 836, 475, "b3d3e2", 40)
	var placeholder = picture(panel, "portrait%d" % id, 202, 20, 434, 434)
	var view = SubViewport.new()
	view.size = Vector2i(704, 400)
	view.transparent_bg = true
	view.own_world_3d = true
	panel.add_child(view)
	var cam = Camera3D.new()
	view.add_child(cam)
	cam.rotation.x = -.224
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	preview = preload("res://scripts/animal.gd").new()
	view.add_child(preview)
	preview.setup(id, preview.material(), 0, true)
	# Swept radius about the rig pivot, including the tail. Fit both axes.
	var mesh = preview.find_children("*", "MeshInstance3D", true, false)[0]
	var bounds = mesh.mesh.get_aabb()
	var radius = 0.
	for j in 8:
		var point = bounds.get_endpoint(j)
		radius = maxf(radius, Vector2(point.x, point.z).length())
	cam.position = Vector3(0, bounds.get_center().y, 0) + cam.basis.z * 6
	var vertical = bounds.size.y * cos(cam.rotation.x) + 2 * radius * absf(sin(cam.rotation.x))
	cam.size = maxf(vertical, 2 * radius * view.size.y / view.size.x) * 1.12
	var image = place(panel, TextureRect.new(), 0, 0, 836, 475)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.texture = view.get_texture()
	image.modulate.a = 0
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	show_rendered(view, image, placeholder, started)
	pointer = -1
	preview_pause = 2.5 if id == 16 else 0.
	preview.rotation.y = .63 if id == 16 else .56
	panel.mouse_filter = MOUSE_FILTER_STOP
	panel.gui_input.connect(turn_pet)
	var own = id in state.pets
	var active = id in state.active
	var st = state.stars[id]
	var panel_api = preload("res://scripts/pet_panel.gd").new()
	popup.add_child(panel_api)
	panel_api.lang = int(state.en)
	panel_api.p = game.pets
	text_at(
		popup,
		33,
		666,
		884,
		74,
		55,
		C.NAMES[id][int(state.en)] + "   ·   " + C.BREEDS[id][int(state.en)]
	)
	text_at(
		popup,
		38,
		741,
		874,
		65,
		41,
		(
			game.R.RARITY[C.RARITY[id]][int(state.en)]
			+ "   ·   "
			+ tr2("Ур. ", "Lv. ")
			+ str(state.pet_levels[id])
			+ "   ·   "
			+ panel_api.rate(id)
		)
	)
	text_at(popup, 42, 807, 866, 69, 42, panel_api.ability(id), BLUE)
	action(
		popup,
		55,
		1362,
		840,
		120,
		tr2("К коллекции", "Back to collection"),
		open.bind(1, pc.get("return_tab", 0)),
		"536c87"
	)
	if not own:
		pet_cost = text_at(popup, 48, 974, 850, 75, 43, "")
		update_cost()
		offer(
			action(popup, 55, 1080, 840, 138, status(id), adopt, MINT).get_parent(),
			game.N.new(C.COST),
			32
		)
		return
	var stars = button(popup, 55, 884, 840, 112, "f9ebce", upgrade_pet.bind(id))
	for j in 5:
		var star = place(stars, TextureRect.new(), 28 + 83 * j, 19, 73, 73)
		star.texture = preload("res://assets/petstar.svg")
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		if j >= st:
			star.modulate = Color(.47, .56, .67, .5)
	text_at(
		stars,
		464,
		0,
		359,
		112,
		41,
		tr2("Копии ", "Copies ") + ("%d/%d" % [state.copies[id], 2 << st] if st < 5 else "MAX")
	)
	var q = game.pets.quote(id, 1)
	if q.count:
		text_at(
			popup,
			45,
			1004,
			860,
			74,
			40,
			(
				tr2("Ур. ", "Lv. ")
				+ str(q.level)
				+ "  ·  "
				+ panel_api.rate(id, q.level)
				+ "   ·   "
				+ panel_api.ability(id, q.level)
			)
		)
	else:
		text_at(popup, 55, 1004, 840, 74, 44, "MAX")
	if active:
		if q.count:
			var pay = action(
				popup,
				55,
				1087,
				840,
				126,
				(
					tr2("Улучшить за ", "Upgrade for ")
					+ q.cost.detailed()
					+ ("  (−1)" if q.tokens else "")
				),
				single_level.bind(id, state.pet_levels[id]),
				MINT
			)
			offer(pay.get_parent(), q.cost, 32)
		else:
			text_at(popup, 55, 1087, 840, 126, 42, tr2("Максимальный уровень", "Maximum level"))
		action(popup, 55, 1231, 220, 110, tr2("Снять", "Remove"), equip.bind(id), "647990")
		action(
			popup,
			290,
			1231,
			300,
			110,
			tr2("Открепить", "Unpin") if id in state.pinned else tr2("Закрепить", "Pin"),
			toggle_pin.bind(id)
		)
		action(popup, 605, 1231, 290, 110, "×5 / MAX", upgrade_pet.bind(id))
	else:
		var full = state.active.size() >= state.slots
		action(
			popup,
			55,
			1087,
			840,
			126,
			tr2("Заменить…", "Replace…") if full else tr2("В команду", "Equip"),
			open.bind(1, 7) if full else equip.bind(id),
			MINT
		)
		action(
			popup,
			55,
			1231,
			840,
			110,
			tr2("Развитие · ×5 / MAX", "Training · ×5 / MAX"),
			upgrade_pet.bind(id)
		)


func single_level(id, expected):
	if state.pet_levels[id] == expected and game.pets.level_up(id, 1):
		open(11)
	else:
		flash(tr2("Недостаточно средств", "Not enough funds"), true)


func toggle_pin(id):
	if id in state.pinned:
		state.pinned.erase(id)
	elif id in state.active:
		state.pinned.append(id)
	game.save()
	open(11)


func combo_number(n):
	return "×" + game.N.decimal(n, 8, state.en)


func combo_help():
	var series = game.pets.factor("series")
	var top = game.pets.factor("combo")
	var terms = [tr2("База ", "Base ") + combo_number(game.R.COMBO[200])]
	if state.stage >= 7:
		terms.append(tr2("этап ", "stage ") + combo_number(1.65))
	if game.Evo.level(state, "chain"):
		terms.append(tr2("эвол. ", "evo ") + combo_number(game.Evo.factor(state, "chain")))
	var hint = box(popup, 44, 1115, 862, 335, "e4f2fb", 26)
	text_at(
		hint, 4, 5, 854, 60, 43, tr2("С 5 ₽ серия от 200 нажатий", "From ₽5, a streak of 200+ taps")
	)
	text_at(hint, 4, 62, 854, 56, 43, tr2("даёт ×16,5 вместо ×10", "gives ×16.5 instead of ×10"))
	text_at(hint, 4, 125, 854, 53, 39, "   ·   ".join(terms), "395678")
	var factors = []
	if series != 1.:
		factors.append("50+ " + combo_number(series))
	if top != 1.:
		factors.append("200+ " + combo_number(top))
	var bonus = (
		tr2("Питомцы  ", "Pets  ") + "   ·   ".join(factors)
		if factors
		else tr2("Без бонуса комбо от питомцев", "No pet combo bonus")
	)
	text_at(hint, 4, 182, 854, 56, 38, bonus, "395678")
	var line = tr2("Итог при 200", "Total at 200") + "  " + combo_number(game.combo(200))
	text_at(hint, 4, 252, 854, 64, 42, line + tr2("   ·   Крит отдельно", "   ·   Crit is separate"), "006e59").name = "ComboTotal"


func profile():
	if tab:
		action(popup, 44, 187, 410, 111, tr2("К профилю", "Back"), set_tab.bind(0))
		action(
			popup, 479, 187, 429, 111, tr2("О питомцах", "Pet stats"), open.bind(17, 3), "597189"
		)
	if tab == 1:
		var legacy = state.legacy_taps > 0
		var labels = tr2(
			[
				"Нажатия",
				"Всего заработано",
				"Критические",
				"Лучшее комбо",
				"В игре",
				"Питомцы",
				"Мир",
				"Перерождения",
				"Этап %d из 15" % state.stage,
				"Текущая серия"
			],
			[
				"Taps",
				"Earned",
				"Critical hits",
				"Top combo",
				"Play time",
				"Pets",
				"World",
				"Rebirths",
				"Stage %d of 15" % state.stage,
				"Current streak"
			]
		)
		var vals = [
			state.taps,
			game.lifetime().fmt(state.en),
			state.crits,
			state.peak,
			(
				"%02d:%02d:%02d"
				% [
					int(state.playtime / 3600),
					int(state.playtime / 60) % 60,
					int(state.playtime) % 60
				]
			),
			state.pets.size(),
			tr2("Империя денег", "Money Empire"),
			"%d  ·  " % state.rebirths + combo_number(game.Evo.multiplier(state.rebirths)),
			game.face() + "  ·  " + combo_number(game.current()[5]),
			combo_number(game.combo())
		]
		for j in labels.size():
			var item = box(popup, 44, 316 + j * 79, 862, 74, WHITE if j % 2 == 0 else "e5effb", 23)
			text_at(
				item,
				0,
				0,
				438,
				74,
				39,
				labels[j] + (" *" if legacy and j in [2, 3, 4] else ""),
				"48618a"
			)
			var value = text_at(
				item,
				442,
				0,
				420,
				74,
				41,
				str(vals[j]),
				"5131a6" if j == 7 else BLUE if j == 8 else "006e59" if j == 9 else INK
			)
			if j == 9:
				current_streak = value
		combo_help()
		if legacy:
			text_at(popup, 35, 1461, 880, 57, 30, tr2("* С версии 0.3.0", "* Since version 0.3.0"))
		return
	if tab == 2:
		rewards()
		return
	var pb = button(popup, 340, 185, 270, 270, "f4e3bf", edit_face, 135)
	face(pb, 4, 4, 262)
	var edit = place(popup, LineEdit.new(), 119, 463, 712, 108)
	edit.mouse_filter = MOUSE_FILTER_STOP
	edit.max_length = 16
	edit.placeholder_text = tr2("Игрок", "Player")
	edit.text = state.nickname
	edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	edit.add_theme_font_override("font", F)
	edit.add_theme_font_size_override("font_size", 46)
	edit.add_theme_color_override("font_color", Color(INK))
	edit.add_theme_color_override("font_placeholder_color", Color("6683ac"))
	edit.add_theme_stylebox_override("focus", style("edf6ff", 33, 4))
	edit.add_theme_stylebox_override("normal", style(WHITE, 33))
	edit.text_submitted.connect(func(_value): edit.release_focus())
	edit.focus_exited.connect(
		func():
			if state.nickname != edit.text.strip_edges():
				rename_player(edit)
	)
	var pen = box(edit, 654, 22, 17, 51, BLUE, 5)
	pen.rotation = .65
	text_at(popup, 30, 582, 890, 69, 46, tr2("Уровень ", "Level ") + str(state.level))
	var req = P.need(state.level)
	var full = state.level >= P.CAP
	var track = box(popup, 72, 654, 806, 76, INK, 38)
	clipped_fill(track, 7, 7, 792, 62, "118b71").size.x = (
		792 * (1. if full else float(state.xp) / req)
	)
	label(track, "MAX" if full else "%d / %d XP" % [state.xp, req], 0, 0, 806, 76, 43, WHITE)
	var pending = P.pending(state)
	var next = state.level + 1
	for lv in range(2, state.level + 1):
		if lv not in state.claimed:
			next = lv
			break
	if next <= P.CAP:
		text_at(
			popup,
			47,
			736,
			856,
			68,
			39,
			(
				tr2("Награда за ур. ", "Reward for lv. ")
				+ str(next)
				+ "   ·   "
				+ P.reward(game, next).fmt()
			)
		)
	for j in 3:
		var card = box(
			popup, 49 + 288 * j, 818, 273, 235, ["fff0cd", "eee8fc", "d5f2eb"][j], 36, 0, 5
		)
		if j == 2:
			if not state.pets:
				icon(card, 1, 87, 9, 92)
			for i in mini(state.pets.size(), 3):
				picture(
					card,
					"portrait%d" % state.pets[i],
					(273 - 65 * mini(3, state.pets.size()) - 27) / 2 + i * 65,
					9,
					92,
					92
				)
		else:
			var badge = place(card, TextureRect.new(), 89, 7, 94, 94)
			badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			badge.texture = (
				preload("res://assets/wallet4.svg") if not j else preload("res://assets/bolt4.svg")
			)
		text_at(
			card,
			4,
			106,
			265,
			50,
			36,
			tr2(["Заработано", "Рекорд комбо", "Коллекция"], ["Earned", "Best combo", "Collection"])[j]
		)
		text_at(
			card,
			6,
			157,
			261,
			64,
			47,
			[game.lifetime().fmt(state.en), str(state.peak), "%d / 31" % state.pets.size()][j]
		)
	var city = box(popup, 49, 1073, 849, 141, "e4edf5", 32)
	city.clip_children = CLIP_CHILDREN_ONLY
	picture(city, "square" if world.rich else "yard", 0, 0, 268, 141)
	text_at(city, 280, 2, 557, 69, 41, game.current()[6 + int(state.en)])
	text_at(
		city,
		284,
		68,
		548,
		62,
		38,
		(
			game.face()
			+ (
				"  ·  MAX"
				if game.final_stage()
				else tr2("   Далее ", "   Next ") + game.face(state.stage + 1)
			)
		),
		BLUE
	)
	action(
		popup,
		49,
		1230,
		418,
		135,
		tr2("Уровни · ", "Levels · ") + str(pending),
		set_tab.bind(2),
		MINT if pending else BLUE
	)
	action(
		popup,
		479,
		1230,
		419,
		135,
		tr2("Достижения ", "Badges ") + "%d/60" % game.rewards.count(),
		reward_tab.bind(1)
	)
	action(
		popup,
		477,
		1388,
		419,
		112,
		tr2("Бизнес · ", "Business · ") + str(state.businesses.size()) + "/10",
		empire.show
	)
	action(popup, 55, 1388, 404, 112, tr2("Статистика", "Statistics"), set_tab.bind(1), "5a718a")
	if 30 in state.badges:
		text_at(popup, 0, 177, 294, 116, 38, tr2("Повелитель", "Pet Master"), "9247e6")


func set_face(id):
	if game.avatar(id):
		portrait.queue_free()
		portrait = face(ring.get_parent(), 12, 10, 147)
		portrait.get_parent().move_child(portrait, 0)
		open(8, 0)


func rename_player(edit):
	state.nickname = edit.text.strip_edges()
	game.save()
	if page == 8 and edit.is_visible_in_tree():
		flash(tr2("Имя сохранено", "Name saved"))


func collect(level):
	var before = game.money
	if game.claim(level):
		open(8)
		flash(
			"+" + game.money.sub(before).fmt() + tr2(" · Награда получена!", " · Reward claimed!")
		)


func rewards():
	var count = P.pending(state)
	var claim_button = action(
		popup,
		51,
		322,
		848,
		105,
		tr2("Забрать всё", "Claim all") + "  ·  %d" % count,
		collect.bind(0),
		MINT
	)
	availability(claim_button.get_parent(), count > 0, 32)
	var scroll = place(popup, ScrollContainer.new(), 41, 471, 868, 1004)
	scroll.mouse_filter = MOUSE_FILTER_STOP
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list = Control.new()
	scroll.add_child(list)
	var goals = []
	for lv in range(1, mini(P.CAP, state.level + 4) + 1):
		if lv >= state.level - 1 or (lv > 1 and not lv in state.claimed):
			goals.append(lv)
	list.custom_minimum_size = Vector2(825, goals.size() * 151)
	list.mouse_filter = MOUSE_FILTER_PASS
	for i in goals:
		var done = i == 1 or i in state.claimed
		var ready = not done and i <= state.level
		var card = box(
			list, 4, goals.find(i) * 151, 822, 137, WHITE if i <= state.level else "d4e4f6", 36
		)
		text_at(
			box(card, 15, 16, 102, 102, MINT if done else BLUE if ready else "879fbe", 51),
			0,
			0,
			102,
			102,
			46,
			str(i),
			WHITE
		)
		var about = C.available_at(i)
		var note = about.name[int(state.en)] if about else ""
		if i in P.FUTURE:
			note += (" / " if note else "") + P.FUTURE[i][int(state.en)] + tr2(" позже", " later")
		var caption = (
			tr2("Старт", "Start")
			if i == 1
			else ("+" + P.reward(game, i).fmt() if not done else tr2("Награда", "Reward"))
		)
		text_at(card, 118, 5 if note else 28, 414, 71, 43, caption)
		if note:
			text_at(card, 101, 70, 480, 56, 30, note, "6f5296")
		if ready:
			action(card, 565, 18, 240, 96, tr2("Забрать", "Claim"), collect.bind(i), MINT)
		else:
			text_at(
				card,
				552,
				22,
				263,
				85,
				37,
				tr2("Получено", "Received") if done else tr2("Закрыто", "Locked"),
				"09815e" if done else "577499"
			)


const PetRig = preload("res://scripts/animal.gd")


func compare_models(old):
	if game.demo:
		PetRig.compare_rc4 = old
		demo_team([0, 3, 4])


func test_rewards(i):
	if not game.demo:
		return
	controller.simulate()
	var q = controller.game.rewards
	var s = controller.game.state
	q.clock = (
		Time.get_unix_time_from_datetime_string("2030-01-06T23:59:50") if i == 4 else 1900022400
	)
	if i in [1, 2, 3]:
		s.tutorial = true
		s.level = 20 if i == 1 else 100
		s.stage = 7 if i == 1 else 15
		controller.game.money = game.N.new(1e8)
		s.pets = range(5 if i != 3 else 31)
		s.taps = 700 if i != 3 else 50000
		s.crits = 5000
		s.peak = 200
		s.opened = 300
		s.pet_levels[0] = 50
		for row in C.BUSINESS:
			if s.level >= row[1]:
				s.businesses[row[0]] = 25
		s.last_site = "coffee"
		s.coffee_seen = true
		controller.ui.shown_level = s.level
		controller.rebuild()
	s.book = {}
	q.ensure()
	if i == 4:
		s.book.daily[0].value = s.book.daily[0].goal
		s.book.weekly[0].value = s.book.weekly[0].goal
		s.book.active = 900
		controller.countdown_utc = 10
	if i in [5, 6]:
		s.book.visits = 6 if i == 5 else 29
	if i == 7:
		controller.game.gift()
		var saved = s.duplicate(true)
		s.clear()
		s.merge(saved)
		controller.game.gift()
	if i == 8:
		s.taps = 25
		s.peak = 0
		s.stage = 2
		s.level = 5
		s.businesses = {"coffee": 5}
		s.coffee_seen = true
		controller.ui.shown_level = s.level
		controller.game.rewards.take(q.ready().filter(func(item): return item.id != "build.0"))
		controller.rebuild()
	elif i == 9:
		s.taps = 25
		s.peak = 10
		for task in [s.book.daily[0], s.book.daily[1], s.book.weekly[0]]:
			task.value = task.goal
	elif i == 10:
		s.taps = 2499
		controller.game.gift()
	elif i == 11:
		s.taps = 25
		q.take(q.ready())
	controller.ui.shown_level = s.level
	controller.ui.refresh()
	if i >= 8:
		controller.ui.open(5)
	else:
		controller.ui.reward_tab(1 if i in [1, 2, 3] else 2 if i >= 5 else 0, 0)


func demo_panel():
	if not game.demo:
		return
	if tab == 3:
		row(
			tr2("I · Живой город · 65 с", "I · Living city · 65 s"),
			controller.suite.begin.bind(controller, false, 3),
			MINT
		)
		row(tr2("Освещение · цикл 30 минут", "Light · 30-minute cycle"))
		for i in 3:
			action(
				popup,
				55 + i * 285,
				row_y,
				270,
				115,
				tr2(["День", "Закат", "Ночь"], ["Day", "Dusk", "Night"])[i],
				show_city.bind(i, -1)
			)
		row_y += 145
		row(tr2("Показать событие", "Try a city event"))
		for j in 5:
			var r = game.life.FEST[j]
			row(r[int(state.en)] + " · " + str(r[2]) + tr2(" с", " s"), show_city.bind(-1, j))
		row(tr2("Назад", "Back"), open.bind(12, 0))
		return
	if tab == 2:
		var cases = t_cases()
		for j in cases.size():
			action(
				popup,
				44 + (j % 2) * 438,
				200 + int(j / 2) * 201,
				424,
				166,
				cases[j],
				test_rewards.bind(j)
			)
		row_y = 1440
		row(tr2("Назад", "Back"), open.bind(12, 0))
		return
	if tab == 1:
		row(tr2("Бизнес-империя", "Business empire"))
		var names = tr2(
			[
				"До кофейни",
				"Первая покупка",
				"Перестройка 9–10",
				"Все 10 предприятий",
				"Максимальный район"
			],
			["Before coffee", "First purchase", "Rebuild 9–10", "All ten sites", "Max district"]
		)
		for i in names.size():
			row(names[i], controller.business_demo.bind(i))
		row(
			tr2("Смена купюры по тапу на баланс", "Tap balance to cycle notes"),
			controller.interface_demo
		)
		row(tr2("Назад", "Back"), open.bind(12, 0))
		return
	action(popup, 50, row_y, 412, 112, tr2("Новая игра", "Fresh start"), controller.simulate)
	action(popup, 473, row_y, 428, 112, tr2("Бизнес-империя", "Business empire"), open.bind(12, 1))
	row_y += 136
	row(tr2("Покупка Рыжика · 5 ₽", "Try adoption · 5 ₽"), controller.simulate.bind(true), MINT)
	for j in 3:
		for i in 5:
			var stage = 1 + i + j * 5
			action(
				popup,
				49 + i * 172,
				row_y + j * 100,
				163,
				91,
				game.face(stage),
				controller.stage_demo.bind(stage),
				MINT if state.stage == stage else "7851c5"
			)
	row_y += 310
	text_at(popup, 44, row_y, 414, 74, 40, tr2("Сравнить трио", "Compare trio"))
	for i in 2:
		action(
			popup,
			465 + i * 223,
			row_y,
			212,
			80,
			"RC4" if i == 0 else "RC7",
			compare_models.bind(i == 0),
			MINT if PetRig.compare_rc4 == (i == 0) else BLUE
		)
	row_y += 96
	for n in 6:
		action(popup, 48 + n * 144, row_y, 129, 106, str(n), demo_team.bind(range(n)))
	row_y += 145
	for id in 5:
		picture(
			button(popup, 49 + 172 * id, row_y, 158, 144, WHITE, demo_team.bind([id])),
			"portrait%d" % id,
			8,
			3,
			140,
			140
		)
	row_y += 182
	action(popup, 50, row_y, 416, 107, tr2("+1 уровень", "+1 level"), demo_level, MINT)
	action(popup, 480, row_y, 420, 107, tr2("Награды", "Rewards"), demo_rewards, MINT)
	row_y += 140
	action(popup, 50, row_y, 400, 112, tr2("Тест FPS", "FPS test"), open.bind(13))
	action(
		popup,
		461,
		row_y,
		438,
		112,
		tr2("Проверка просадки", "Session stability"),
		open.bind(14),
		"7151bd"
	)
	row_y += 136
	action(popup, 50, row_y, 412, 112, tr2("Мир питомцев", "Pet World"), open.bind(18))
	action(popup, 474, row_y, 427, 112, tr2("Награды · тест", "Rewards test"), open.bind(12, 2))
	row_y += 136
	action(popup, 50, row_y, 412, 112, tr2("Живой город", "Living city"), open.bind(12, 3), MINT)
	action(popup, 474, row_y, 427, 112, tr2("Перерождение", "Rebirth"), open.bind(21), "7952cc")


func show_city(i, j):
	if not game.demo:
		return
	if i >= 0:
		state.playtime = i * 450.
	if j >= 0:
		if j == 2 and not state.active:
			controller.set_team([0])
		if j == 3 and not state.businesses:
			state.businesses = {"coffee": 5}
			state.last_site = "coffee"
			world.property_site(state)
		if j == 1 and not game.passive().m:
			state.levels[1] = 1
		state.fest = j
		state.fest_left = game.life.FEST[j][2]
	open(2)
	refresh()


func demo_rewards():
	open(8)
	set_tab(2)


func demo_level():
	if not game.demo:
		return
	open(2)
	P.gain(state, P.need(state.level))


func demo_team(ids):
	if game.demo:
		controller.set_team(ids)
		open(2)


var growth_readout
var growth_target
var growth_fill
var growth_left
var evolve_button
var skip_button
var growth_change


func stage_percent(progress):
	if progress > 0 and progress < .01:
		var percent = floori(progress * 10000 + 1e-8) * .01
		return (
			(game.N.decimal(percent, 2, state.en) if percent > 0 else tr2("<0,01", "<0.01")) + "%"
		)
	return str(mini(99, floori(progress * 100 + 1e-8)) if progress < 1. else 100) + "%"


func refresh_growth():
	var pct = game.R.world_percent(state.stage, game.progress())
	var progress = tr2("Мир пройден на %d%%", "World %d%% complete") % pct
	fit(growth_readout, game.face() + "   ·   " + progress, 47)
	var stage_name = tr2("Этап %d из 15", "Stage %d of 15") % state.stage
	var ready = game.eligible()
	var portion = game.progress()
	growth_fill.size.x = 806 * portion
	growth_fill.visible = portion > 0
	var status_text = (
		tr2("готов к переходу", "ready to advance") if ready else stage_percent(portion)
	)
	if game.final_stage():
		status_text = tr2("завершён", "complete")
	fit(growth_target, stage_name + "  ·  " + status_text, 43)
	growth_target.add_theme_color_override(
		"font_color", Color("057358" if ready or game.final_stage() else INK)
	)
	if game.final_stage():
		fit(growth_left, tr2("Денежный мир пройден", "Money world complete"), 40)
		return
	var detail = tr2("Дальше · ", "Next · ") + C.DENOMINATIONS[state.stage][6 + int(state.en)]
	if not ready:
		var remaining = game.remaining()
		var amount = (
			remaining.fmt(state.en)
			if remaining.cmp(game.N.new(.01)) >= 0
			else tr2("<0,01 ₽", "<0.01 ₽")
		)
		detail += tr2("  ·  Осталось ", "  ·  Left ") + amount
	fit(growth_left, detail, 40)
	availability(evolve_button, game.eligible(), 42)
	evolve_button.mouse_filter = MOUSE_FILTER_STOP if game.eligible() else MOUSE_FILTER_IGNORE
	skip_button.visible = (
		state.stage < 14
		and game.progress_total().cmp(game.N.new(C.DENOMINATIONS[state.stage + 1][4])) >= 0
	)
	growth_change.visible = not skip_button.visible


func world_percent():
	return (
		tr2("Этап ", "Stage ")
		+ str(int(state.stage))
		+ "/15    •    "
		+ str(game.R.world_percent(state.stage, game.progress()))
		+ tr2("% мира", "% of world")
	)


const Atlas = preload("res://scripts/atlas.gd")
var map_rate


func world_map():
	Atlas.build(self)


func settings():
	var keys = [
		"volume", "fx", "vibrate", "quality", "fps", "en", "few", "auto_quality", "show_fps"
	]
	var names = tr2(
		[
			"Громкость",
			"Эффекты",
			"Вибрация",
			"Графика",
			"Лимит FPS",
			"Язык",
			"Меньше частиц",
			"Автокачество",
			"Показывать FPS"
		],
		[
			"Volume",
			"Effects",
			"Vibration",
			"Quality",
			"FPS cap",
			"Language",
			"Fewer particles",
			"Auto quality",
			"Show FPS"
		]
	)
	if tab == 1:
		row(tr2("Назад", "Back"), set_tab.bind(0))
		row(tr2("Диагностика", "Diagnostics"))
		row(names[8] + "   ·   " + ("ON" if state.show_fps else "OFF"), change.bind("show_fps"))
		row_y += 172
		row(tr2("Управление данными", "Game data"))
		row(title(9), open.bind(9), "c8354a")
		return
	for j in [0, 1, 2, 3, 4, 7, 5, 6]:
		if j in [0, 3, 5]:
			label(
				popup,
				{
					0: tr2("Звук и отклик", "Audio and feedback"),
					3: tr2("Графика", "Graphics"),
					5: tr2("Доступность", "Accessibility")
				}[j],
				60,
				row_y,
				830,
				52,
				39,
				BLUE
			)
			row_y += 55
		var key = keys[j]
		var item = box(popup, 51, row_y, 848, 221 if j == 3 else 122, MobileStyle.PAPER, 24)
		var left = label(item, names[j], 31, 21, 431, 77, 43, INK)
		left.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		if j == 0:
			volume = label(item, str(int(state.volume)) + "%", 647, 20, 176, 77, 42, INK)
			var slider = place(item, HSlider.new(), 329, 17, 332, 87)
			slider.mouse_filter = MOUSE_FILTER_STOP
			slider.value = state.volume
			slider.add_theme_stylebox_override("slider", style("c9dded", 13))
			slider.get_theme_stylebox("slider").content_margin_top = 12
			slider.get_theme_stylebox("slider").content_margin_bottom = 12
			slider.add_theme_stylebox_override("grabber_area", style(BLUE, 13))
			slider.add_theme_stylebox_override("grabber_area_highlight", style(BLUE, 13))
			var knob = box(slider, 0, 16, 53, 53, BLUE, 27, 6, 4)
			knob.position.x = 279. * state.volume / 100.
			slider.value_changed.connect(
				func(value):
					state.volume = int(value)
					knob.position.x = 279. * value / 100.
					volume.text = str(int(value)) + "%"
			)
			slider.drag_ended.connect(
				func(_changed):
					game.save()
					audio.play(1, state)
			)
		elif j == 3:
			var options = tr2(["Низкая", "Средняя", "Высокая"], ["Low", "Medium", "High"])
			for i in 3:
				var active = i == state.quality and not state.auto_quality
				var choice = button(
					item,
					22 + 272 * i,
					104,
					258,
					89,
					BLUE if active else "dfedff",
					set_quality.bind(i),
					31,
					0,
					5
				)
				label(choice, options[i], 0, 0, 258, 89, 38, WHITE if active else INK)
		elif j == 4 or j == 5:
			var choice = button(item, 506, 17, 313, 83, BLUE, change.bind(key), 32, 0, 5)
			label(
				choice,
				str(int(state.fps)) if j == 4 else tr2("Русский", "English"),
				0,
				0,
				313,
				83,
				41
			)
		else:
			var switch = button(
				item, 656, 19, 155, 80, MINT if state[key] else "acbfd9", change.bind(key), 42, 0, 4
			)
			box(switch, 83 if state[key] else 8, 8, 64, 64, WHITE, 32, 0, 3)
		row_y += 230 if j == 3 else 137
	action(
		popup,
		52,
		1550,
		483,
		102,
		(
			tr2("3D · ", "3D · ")
			+ (str(state.scale3d) + "%" if state.scale3d else tr2("По качеству", "Preset"))
		),
		cycle_scale
	)
	action(popup, 559, 1550, 337, 102, tr2("Ещё", "More"), set_tab.bind(1), BLUE)
	label(popup, "EVOTAP  0.5.1 RC2", 55, 1665, 840, 45, 28, "6182a4")


func cycle_scale():
	var scales = [0, 65, 75, 85, 90, 100]
	state.scale3d = scales[(scales.find(state.scale3d) + 1) % scales.size()]
	state.auto_quality = false
	apply_changes()


func set_quality(q):
	state.scale3d = 0
	state.auto_quality = false
	state.quality = q
	apply_changes()


func reward_tab(index, span = -1):
	week = (
		int(
			(
				game.rewards.pending().lanes[0].is_empty()
				and not game.rewards.pending().lanes[1].is_empty()
			)
		)
		if span < 0 and index == 0
		else maxi(0, span)
	)
	expanded = ""
	reward_offset = -1
	open(5, index)


func claim():
	if game.gift():
		# Legacy D/E scripts continue on the main screen. Interactive
		# claims stay inside reward_panel and own their feedback.
		open(2)
		audio.play(4, state)
	else:
		flash(tr2("Уже получено", "Already claimed"), true)


func apply_changes():
	game.save()
	get_parent().get_parent().apply_settings()
	open(7)


func change(k):
	match k:
		"volume":
			state.volume = (int(state.volume) + 20) % 120
		"quality":
			state.quality = (int(state.quality) + 1) % 3
		"fps":
			state.fps = 90 - int(state.fps)
		_:
			state[k] = !state[k]
	if k == "en":
		hide_panel()
		build()
	apply_changes()


func benchmark():
	if not game.demo:
		return
	var probe = controller.perf
	row(
		tr2("Старт · покой + 15/с · 45 с", "Start · idle + 15/s · 45 s"),
		probe.begin.bind(controller, 0),
		MINT
	)
	row(tr2("Мои касания · 25 с", "Manual taps · 25 s"), probe.begin.bind(controller, 1))
	row(tr2("Все 24 теста · 10 мин", "All 24 runs · 10 min"), probe.begin.bind(controller, 2))
	for j in 3:
		var factor = [1., .85, .7][j]
		action(
			popup,
			55 + j * 282,
			row_y,
			270,
			105,
			"3D · %d%%" % roundi(factor * 100),
			change_scale.bind(factor),
			MINT if probe.scale_3d == factor else BLUE
		)
	row_y += 136
	row(tr2("200 тапов · 20/с", "200 taps · 20/s"), controller.stress)
	row(
		(
			tr2("F · Отчёт о жестах", "F · Gesture report")
			if is_instance_valid(trace)
			else tr2("F · Жесты и открытие яиц", "F · Gestures and hatching")
		),
		manual_f
	)
	var field = place(popup, TextEdit.new(), 55, row_y, 840, 341)
	field.editable = false
	field.add_theme_stylebox_override("read_only", style("142c51", 25))
	field.add_theme_color_override("font_readonly_color", Color.WHITE)
	field.add_theme_color_override("font_placeholder_color", Color("d8edff"))
	field.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	field.add_theme_font_size_override("font_size", 32)
	field.text = probe.report()
	field.placeholder_text = tr2(
		"5 с на прогрев. Результаты появятся здесь.", "5 s warmup. Results appear here."
	)
	row_y += 369
	action(
		popup,
		55,
		row_y,
		410,
		111,
		tr2("Копировать", "Copy"),
		func():
			DisplayServer.clipboard_set(field.text)
			field.select_all()
	)
	action(
		popup,
		480,
		row_y,
		415,
		111,
		tr2("Все кадры", "All frames"),
		func(): field.text = probe.report(true)
	)


func change_scale(factor):
	controller.perf.scale_3d = factor
	open(13)


func suite_panel():
	if not game.demo:
		return
	var suite = controller.suite
	suite.restore_report()
	row(
		tr2("E · Сессия iPhone · 60 с", "E · iPhone session · 60 s"),
		suite.begin.bind(controller, false, 1),
		MINT
	)
	row(
		tr2("Сравнить · 15 проб · 5 мин 45 с", "Compare · 15 trials · 5m45"),
		suite.begin.bind(controller, false, 2)
	)
	row(
		tr2("Все сценарии · 14 мин 05 с", "All scenarios · 14 min 05 s"),
		suite.begin.bind(controller, false),
		MINT
	)
	row(
		tr2("Только запись D · 2 мин 20 с", "Replay D only · 2 min 20 s"),
		suite.begin.bind(controller, true)
	)
	action(
		popup,
		55,
		row_y,
		840,
		104,
		tr2("I · Живой город · 65 с", "I · Living city · 65 s"),
		suite.begin.bind(controller, false, 3),
		MINT
	)
	row_y += 114
	text_at(
		popup,
		55,
		row_y,
		840,
		74,
		36,
		tr2(
			"Не сворачивайте игру. STOP завершит тест.", "Keep this tab visible. STOP ends the run."
		)
	)
	row_y += 87
	var field = place(popup, TextEdit.new(), 55, row_y, 840, 489)
	field.editable = false
	field.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	field.add_theme_stylebox_override("read_only", style("142c51", 25))
	field.add_theme_font_size_override("font_size", 32)
	field.add_theme_color_override("font_readonly_color", Color.WHITE)
	field.text = (
		suite.summary()
		if suite.reports.size()
		else tr2(
			"Прогрев 5 с перед каждым тестом.\n\nБаза 20 с\nA   Без окон\nB   Осмотр кота\nC   Подарок без получения и с ним\nD   Демо, магазин, кот, подарок, рост\nE-old   20 осмотров подряд\n\nРезультаты появятся здесь.",
			"5 s warmup before each test.\n\n20 s baseline\nA   No windows\nB   Cat preview\nC   Gift with and without claim\nD   Demo, shop, cat, gift, growth\nE-old   20 previews\n\nResults appear here."
		)
	)
	if not suite.report_stored:
		field.text = (
			tr2(
				"Скопируйте до выхода. Отчёт только в памяти.",
				"Copy before leaving. Report in memory only."
			)
			+ "\n"
			+ field.text
		)
	row_y += 521
	action(
		popup,
		55,
		row_y,
		415,
		112,
		tr2("Копировать", "Copy"),
		func():
			DisplayServer.clipboard_set(field.text)
			field.select_all()
	)
	action(
		popup,
		480,
		row_y,
		415,
		112,
		tr2("Кадры JSON", "JSON frames"),
		func(): field.text = JSON.stringify(suite.reports)
	)


func t_cases():
	return tr2(
		[
			"Новая игра",
			"Середина игры",
			"Уровень 100",
			"Все 60 достижений",
			"Новая неделя через 10 секунд",
			"Календарь · день 7",
			"Календарь · день 30",
			"После восстановления",
			"Одна награда ниже экрана",
			"Готово в разных вкладках",
			"Несколько ступеней",
			"Все забрано"
		],
		[
			"New game",
			"Mid game",
			"Level 100",
			"All 60 achievements",
			"New week in 10 seconds",
			"Day 7",
			"Day 30",
			"Retry after restore",
			"One below the fold",
			"Mixed rewards",
			"Multiple tiers",
			"All claimed"
		]
	)


func open_progress():
	open(20 if game.final_stage() else 3, 0)


func save_warning():
	flash(
		(
			tr2("Ошибка записи · обновите страницу", "Save failed · reload the page")
			if game.read_only
			else tr2("Ошибка записи · повторите", "Save failed · try again")
		),
		true
	)


func transact(commit):
	if transaction:
		return
	if game.demo or not OS.has_feature("web") or not JavaScriptBridge.eval("!!navigator.locks"):
		commit.call()
		return
	transaction = true
	var owner = popup
	transaction_lock = JavaScriptBridge.create_callback(
		func(_args):
			transaction = false
			if is_instance_valid(owner) and owner == popup and owner.is_visible_in_tree():
				commit.call()
	)
	JavaScriptBridge.get_interface("navigator").locks.request(
		"preview51rc2.reward", transaction_lock
	)


func confirm_birth(token):
	if page != 20 or transaction:
		return
	transact(
		func():
			if state.away_secs > 0:
				open(16)
			elif game.rebirth(token):
				controller.celebrate_birth()
			else:
				save_warning()
	)


func ask_copy(source, version):
	var shade = box(popup, 0, 0, 950, 1305, "19264cbb", 53)
	shade.mouse_filter = MOUSE_FILTER_STOP
	var card = box(shade, 57, 290, 836, 733, "fffaf3", 43)
	text_at(card, 15, 51, 806, 79, 53, tr2("Копия профиля ", "Copy profile ") + version + "?")
	text_at(
		card,
		15,
		157,
		806,
		73,
		43,
		tr2("Копия заменит пустой профиль теста.", "Replaces this empty test profile.")
	)
	text_at(
		card,
		15,
		234,
		806,
		73,
		43,
		tr2("Исходный прогресс сохранится.", "The original stays intact.")
	)
	action(card, 58, 357, 720, 131, tr2("Импортировать", "Import"), do_copy.bind(source), MINT)
	action(card, 58, 524, 720, 131, tr2("Отмена", "Cancel"), shade.queue_free, "526588")


func do_copy(source):
	transact(
		func():
			if game.Store.import_copy(game, source):
				game.restore()
				controller.mount()
			else:
				open(4)
				save_warning()
	)
