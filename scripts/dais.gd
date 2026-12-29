extends Control
var theme_id = 0
const TONES = ["de9a4f", "389764", "dc8618", "249ccc", "9156b3", "294077"]


func oval(y, w, h, c):
	draw_set_transform(Vector2(size.x / 2, y), 0, Vector2(w, h))
	draw_circle(Vector2.ZERO, 1., c)
	draw_set_transform(Vector2.ZERO)


func _draw():
	var tone = Color(TONES[theme_id])
	var gold = Color("f7c262")
	for i in 12:
		oval(size.y * .49, 310 - i * 13, size.y * (.48 - i * .017), Color(1, 1, .97, .087))
	for side in [-1, 1]:
		for j in 6:
			var a = Vector2(
				size.x * .5 + side * (209 + j * 27), size.y * (.68 - .24 * sin(j * 1.72) - .02 * j)
			)
			var v = Vector2(12 + 3 * (j % 3), 0)
			var w = Vector2(0, 20 + j * 2)
			match theme_id:
				0, 1:
					draw_set_transform(a, side * (.6 + j * .19))
					draw_circle(Vector2.ZERO, 1., tone)
					draw_set_transform(
						a, side * (.6 + j * .19), Vector2(7 if not theme_id else 14, 30)
					)
					draw_circle(Vector2.ZERO, 1., tone.lightened(.32))
					draw_set_transform(Vector2.ZERO)
				2, 4:
					draw_circle(a, 13, gold)
					draw_circle(a, 9, tone)
				_:
					draw_colored_polygon([a - w, a + v, a + w, a - v], tone)
					draw_colored_polygon([a - w, a + v, a + w], Color("8ff6ee"))
			draw_line(a - w * .7, a + w * .7, Color.WHITE, 2)
	var h = size.y * .825
	oval(h + 27, 247, 30, Color(0, 0, .1, .11))
	oval(h + 14, 227, 35, tone.darkened(.24))
	oval(h + 9, 227, 35, gold)
	oval(h + 5, 227, 35, tone)
	oval(h, 219, 34, tone.lightened(.68))
	for i in 8:
		oval(h - 4, 143 - i * 8, 22 - i, Color(.14, .06, .02, .048))
