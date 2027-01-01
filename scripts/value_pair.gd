extends Control
# Text and arrow share a baseline and scale together. Arrow geometry is font independent.
var font
var tint
var font_size
var before = ""
var after = ""
var centered = false


func display(a, b = ""):
	if a != before or b != after:
		before = a
		after = b
		queue_redraw()


func _draw():
	var fs = font_size
	var left
	var width
	while true:
		left = font.get_string_size(before, 0, -1, fs).x
		width = (
			left
			if after.is_empty()
			else left + fs * 1.65 + font.get_string_size(after, 0, -1, fs).x
		)
		if width <= size.x or fs <= 16:
			break
		fs -= 1
	var x = (size.x - width) * .5 if centered else 0.
	var baseline = (size.y + font.get_ascent(fs) - font.get_descent(fs)) * .5
	draw_string(font, Vector2(x, baseline), before, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, tint)
	if after.is_empty():
		return
	var mid = Vector2(x + left + .825 * fs, baseline - .33 * fs)
	var tip = mid + Vector2(.48 * fs, 0)
	draw_line(mid - Vector2(.48 * fs, 0), tip, tint, .10 * fs, true)
	draw_polyline(
		PackedVector2Array(
			[tip - Vector2(.31 * fs, .31 * fs), tip, tip + Vector2(-.31 * fs, .31 * fs)]
		),
		tint,
		.105 * fs,
		true
	)
	draw_string(
		font,
		Vector2(x + left + 1.65 * fs, baseline),
		after,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		fs,
		tint
	)
