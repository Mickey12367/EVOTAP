extends RefCounted


# Street frontage behind the roadway. Separate rows share the town palette.
func build(w, s):
	var palette = ["6aaee3", "478bbc", "6fc8d0", "b1827e", "6085ab", "49649c", "325776", "957672"][
		s - 8
	]
	var highlight = "ffcf78" if s >= 14 else "caf7ff"
	var width = 2.44 if s >= 11 else 1.94
	w.batch(0, .045, -11.76, 48, .094, 1.48, "e8e4de")
	if s >= 10:
		for i in range(-19, 20):
			if i % 2 == 0:
				w.batch(i, .032, -10.27, 1.12, .011, .036, "fff1bc")
		for side in [-1, 1]:
			for k in 5:
				w.batch(side * (1.9 + k * .41), .082, -5.18, .32, .067, 1.39, "d4dbeb")
			w.batch(side * 1.52, .392, -7.75, .081, .873, .081, "39516c")
			w.batch(side * 1.52, .92, -7.75, .322, .412, .322, "ffda74", true)
		for j in 5:
			w.batch(.33, .027, -6.42 - .683 * j, 1.82, .047, .659, "f4e3cc")
	for i in range(-10, 11):
		var x = i * width
		var tower = s == 15 and i == 0
		var floors = 5 + posmod(i * 3 + s, 4) + (3 if s >= 12 else 0)
		var h = floors * .443
		if tower:
			h = 5.1
		else:
			if s >= 9:
				var roof = .23 + posmod(i * 2 + s, 3) * .153
				w.batch(x, h + .5 * roof, -13.6, width * .635, roof, 1.43, palette)
				w.batch(x, h + roof, -13.6, width * .67, .061, 1.58, highlight)
				for k in range(-2, 3):
					w.batch(x + k * .205, h + .52 * roof, -12.86, .107, roof * .61, .061, "3f6895")
			if s >= 11 and i % 2 == 0:
				for side in [-1, 1]:
					w.batch(
						x + side * width * .322, h * .5, -12.405, .074, h + .15, .132, highlight
					)

		var tint = palette if i % 2 == 0 else "93c7da" if s < 12 else "6982a5"
		w.batch(x, h * .5, -13.6, width - .13, h, 1.92, tint)
		for side in [-1, 1]:
			w.batch(x + side * (width * .5 - .122), h * .5, -12.59, .094, h, .155, highlight)
		for j in floors:
			var y = .35 + j * .443
			if y >= h - .17:
				continue
			for k in range(-1, 2):
				w.batch(
					x + k * (width - .31) / 3,
					y,
					-12.603,
					(width - .41) / 3,
					.315,
					.049,
					"ffdc90" if posmod(i * 2 + k + j, 7) == 0 else "3974a0" if s >= 11 else "d3efff"
				)
			if s > 8:
				w.batch(x, y - .209, -12.54, width - .205, .034, .145, highlight, false, 1)
		w.batch(x, h, -13.6, width - .04, .121, 2.18, highlight)
		if tower:
			for j in 3:
				w.batch(x, h + .23 + j * .42, -13.62, 1.86 - j * .47, .42, 1.43, palette)
				w.batch(x, h + .44 + j * .42, -13.62, 1.91 - j * .47, .059, 1.5, highlight)
			w.batch(x, h + 1.63, -13.6, .062, .76, .062, highlight)
			w.batch(x, 3.54, -12.438, 2.3, .702, .174, "132c56")
			var badge = Label3D.new()
			badge.text = "EVOTAP"
			badge.font = preload("res://assets/Nunito.ttf")
			badge.font_size = 90
			badge.pixel_size = .005
			badge.outline_size = 8
			badge.modulate = Color("ffda63")
			badge.position = Vector3(x, 3.54, -12.33)
			w.add_child(badge)
		if s >= 10:
			for j in 7:
				w.batch(
					x + (j - 3) * (width - .2) / 7,
					.947,
					-12.323,
					(width - .2) / 7,
					.149,
					.587,
					"fff7d9" if j % 2 == 0 else "df595c" if s < 14 else "bf8943"
				)
		if s >= 13:
			var high = 5.51 + sin(i * 4.32)
			w.batch(x + .67, high * .5, -16.31, 1.91, high, 1.41, "99b9de")
			for k in 6:
				w.batch(x + .67, high - .21 - k * .33, -15.58, 1.72, .17, .06, "cbe9ff")
