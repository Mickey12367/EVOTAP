extends Node2D
var display = 0.
var pulse = 0.


func update(dt, percent):
	var value = lerpf(display, percent, minf(1, dt * 11))
	if absf(value - display) < .00001 and pulse <= 0:
		return
	display = value
	pulse = maxf(0, pulse - dt * 1.27)
	get_parent().scale = Vector2.ONE * (1. + .15 * sin(pulse * PI))
	queue_redraw()


func _draw():
	draw_arc(Vector2.ZERO, 81, 0, TAU, 82, Color("13264c"), 19, true)
	if display > .00001:
		draw_arc(Vector2.ZERO, 81, -PI / 2, -PI / 2 + display * TAU, 82, Color("3bfacd"), 11, true)
	if pulse > 0:
		draw_arc(Vector2.ZERO, 88, 0, TAU, 72, Color(1, .8, .2, pulse), 13, true)
		for i in 12:
			draw_circle(
				Vector2.from_angle(i * TAU / 12) * (149 - 55 * pulse), 8, Color(1, 1, .6, pulse)
			)
