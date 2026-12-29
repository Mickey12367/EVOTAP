extends Control
signal settled(index)
signal gesture
const STEP = 304.
var strip
var threshold = 10.


func _ready():
	if OS.has_feature("web"):
		threshold = (
			10.
			* get_viewport_rect().size.x
			/ maxf(
				1.,
				JavaScriptBridge.eval(
					"document.querySelector('canvas').getBoundingClientRect().width", true
				)
			)
		)
	else:
		threshold = 10. / maxf(.01, get_screen_transform().x.length())


var pointer = -2
var start
var origin
var last
var stamp
var speed = 0.
var axis = 0
var slide
var offset = 0.:
	set(v):
		offset = clampf(v, 0, STEP * 5)
		strip.position.x = position_center() - offset
		for i in strip.get_child_count():
			var b = strip.get_child(i)
			var f = clampf(absf(offset / STEP - i), 0, 1)
			b.scale = Vector2.ONE * (1. - .134 * f)
			b.modulate.a = 1. - .26 * f


func position_center():
	return (size.x - 292.) * .5


func busy():
	return pointer != -2 or (slide and slide.is_running())


func snap(i):
	var j = clampi(i, 0, 5)
	if slide:
		slide.kill()
	slide = create_tween()
	slide.tween_property(self, "offset", STEP * j, .175).set_trans(Tween.TRANS_CUBIC).set_ease(
		Tween.EASE_OUT
	)
	slide.tween_callback(func(): settled.emit(j))


func cancel():
	if strip:
		strip.modulate = Color.WHITE
	if pointer != -2:
		pointer = -2
		snap(roundi(offset / STEP))


func _notification(what):
	if what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_WM_MOUSE_EXIT]:
		cancel()


func _input(e):
	if not is_visible_in_tree():
		return
	if e is InputEventKey and e.pressed and e.keycode in [KEY_LEFT, KEY_RIGHT] and pointer == -2:
		snap(roundi(offset / STEP) + (1 if e.keycode == KEY_RIGHT else -1))
		get_viewport().set_input_as_handled()
		return
	var touch = e is InputEventScreenTouch or e is InputEventScreenDrag
	if not touch and (not e is InputEventMouse or e.device == -1):
		return
	if e is InputEventMouseButton and e.button_index != 1:
		return
	var id = e.index if touch else -1
	var pos = get_global_transform_with_canvas().affine_inverse() * e.position
	var click = e is InputEventMouseButton or e is InputEventScreenTouch
	var now = Time.get_ticks_usec()
	if click and e.pressed:
		if pointer != -2:
			if id != pointer:
				get_viewport().set_input_as_handled()
			return
		if not Rect2(Vector2.ZERO, size).has_point(pos):
			return
		if slide:
			slide.kill()
		pointer = id
		start = pos
		origin = offset
		axis = 0
		if pos.y < 213:
			strip.modulate = Color(.84, .9, 1.)
		speed = 0.
		stamp = now
		last = pos.x
	elif pointer == id:
		var d = pos - start
		if not axis and d.length() >= threshold:
			axis = 1 if absf(d.x) > absf(d.y) else 2
		if axis or click:
			strip.modulate = Color.WHITE
		if axis == 1:
			offset = origin - d.x
			if not click and now > stamp:
				speed = lerpf(
					speed, clampf((last - pos.x) * 1e6 / (now - stamp), -2250., 2250.), .65
				)
				last = pos.x
				stamp = now
		if click:
			pointer = -2
			var dest = offset
			if not e.canceled:
				if axis == 1:
					gesture.emit()
					if now - stamp < 120000:
						dest += speed * .061
				elif (
					not axis
					and pos.y < 213
					and absf(fposmod(offset + pos.x - position_center(), STEP) - 146) < 146
				):
					dest += pos.x - size.x * .5
			snap(roundi(dest / STEP))
		if axis == 2:
			return
	else:
		return
	get_viewport().set_input_as_handled()
