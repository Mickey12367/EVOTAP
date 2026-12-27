extends Node2D
# A single reusable burst. Fast taps rewind the envelope instead of stacking tweens.
var age = 1.
var count = 0
var critical = false


func burst(center, crit, tier, reduced):
	position = center
	age = 0.
	count = 2 if reduced else 2 + int(tier) + (2 if crit else 0)
	critical = crit
	queue_redraw()


func _process(dt):
	if age < 1:
		age = minf(1, age + dt * 3.8)
		queue_redraw()


func _draw():
	if age >= 1:
		return
	var alpha = 1 - age * age
	for side in [-1, 1]:
		for i in count:
			var angle = -.74 + float(i) / count * 1.26
			var dir = Vector2(side * cos(angle), sin(angle))
			var a = dir * (231 + age * 45)
			var b = a + dir * (56 if i % 2 == 0 else 34) * (1. - age) * (1.42 if critical else 1.)
			draw_line(a, b, Color(.06, .13, .29, alpha), 21, true)
			draw_line(
				a, b, Color(1., .86 if critical else 1., .24 if critical else 1., alpha), 14, true
			)
