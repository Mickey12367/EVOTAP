extends Node2D


# The bundled mobile font has no arrow glyph.
func _draw():
	for width in [22, 12]:
		var tint = Color("142d54") if width == 22 else Color.WHITE
		draw_line(Vector2.ZERO, Vector2(0, 35), tint, width, true)
		draw_polyline(
			PackedVector2Array([Vector2(-24, 17), Vector2(0, 41), Vector2(24, 17)]),
			tint,
			width,
			true
		)
