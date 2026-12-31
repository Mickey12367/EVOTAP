extends Node2D
const MAX_SCALE = 1.15
const OUTER = 106
var frame = 0
var display = 0.
var pulse = 0.


func update(dt, percent):
	var value = clampf(percent, 0, 1)
	if absf(value - display) < .00001 and pulse <= 0:
		return
	display = value
	pulse = maxf(0, pulse - dt * 1.27)
	get_parent().scale = Vector2.ONE * (1. + (MAX_SCALE - 1.) * sin(pulse * PI))
	queue_redraw()


func _draw():
	if frame:
		draw_arc(Vector2.ZERO, 93, 0, TAU, 82, Color("ffba30"), 7, true)
		if frame == 30:
			var a = PI / 6.
			for i in 6:
				draw_circle(
					Vector2.from_angle(a + i * TAU / 6) * 93, 6, Color.from_hsv(i / 6., .6, 1)
				)
	draw_arc(Vector2.ZERO, 81, 0, TAU, 82, Color("13264c"), 19, true)
	if display > 0:
		draw_arc(Vector2.ZERO, 81, -PI / 2, -PI / 2 + display * TAU, 82, Color("3bfacd"), 11, true)
	if pulse > 0:
		draw_arc(Vector2.ZERO, 88, 0, TAU, 72, Color(1, .8, .2, pulse), 13, true)
		for i in 12:
			draw_circle(
				Vector2.from_angle(i * TAU / 12) * (OUTER - 8 - 12 * pulse),
				8,
				Color(1, 1, .6, pulse)
			)
