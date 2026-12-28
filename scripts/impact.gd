extends Node2D
# A single reusable burst. Fast taps rewind the envelope instead of stacking tweens.
var premium = false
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
			var b = (
				a
				+ (
					dir
					* (56 if i % 2 == 0 else 34)
					* (1. - age)
					* (1.42 if critical and premium else 1.)
				)
			)
			draw_line(a, b, Color(.06, .13, .29, alpha), 21, true)
			draw_line(
				a,
				b,
				Color(
					1.,
					.86 if critical and premium else 1.,
					.24 if critical and premium else 1.,
					alpha
				),
				14,
				true
			)

		for i in count:
			var offset = Vector2(
				side * (260 + age * (105 + i * 14)), (i - 1.6) * 51 + age * (age - .81) * 321
			)
			draw_circle(
				offset,
				(8 + i % 2 * 4) * (1. - age),
				Color(1., .844, .154, alpha) if premium else Color(.85, .94, 1., alpha)
			)
