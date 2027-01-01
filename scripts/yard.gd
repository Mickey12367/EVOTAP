extends RefCounted
var w
const TRIM = "ede5d7"
const PIPE = "55616a"
const SILL = "c9c4b8"
const FRAME = "736459"
const PAINT = "547f87"
const SEAT = "b98357"
const LEAVES = ["64844a", "80a54b", "a4bb5c"]


func aged(color, index):
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/patina.gdshader")
	mat.set_shader_parameter("tint", Color(color))
	mat.set_shader_parameter("surface", index)
	w.mats[color] = mat


func build(world):
	w = world
	aged("9ba759", 1)
	w.ground.material_override = w.mats["9ba759"]
	for color in ["aaa297", "c9c5ba", "bcbcb5", "d2cdc1", "888586", "69696c", "888588", "adacaa"]:
		aged(color, 0)
	aged("decab0", 2)
	aged("b78167", 3)
	for i in range(-3, 4):
		house(i * 6.99 - 1.34, i % 2 != 0)
	# Footway, local access road and parking bay.
	w.batch(0, .026, -9.41, 48, .09, 1.9, "aaa297")
	w.batch(0, .003, -7.31, 48, .042, 2.13, "888586")
	w.batch(-3.45, .013, -5.27, 3.05, .05, 2.04, "888588")
	for j in range(-23, 24):
		for z in [-8.41, -6.18, -3.69, -2.31]:
			if z == -6.18 and j in [-5, -4, -3, -2]:
				continue
			w.batch(
				j,
				.06 if w.stage >= 3 else .06 + .017 * sin(j * 17),
				z,
				.989,
				.132,
				.11,
				SILL,
				false,
				0,
				0. if w.stage >= 3 else .026 * cos(j * 2.9)
			)
		if j % 3 == 0 and w.stage < 3:
			w.batch(j, .025, -7.6 + .32 * sin(j), 1.08, .012, .59, "69696c")
	w.batch(0, .017, -3, 48, .081, 1.28, "adacaa")
	w.decor = w.model("sedan", -3.31, .04, -5.47, 1.14)
	w.decor.rotation.y = -.194
	w.contact(-3.49, -5.27, .06, 2.64, 1.38, "241914db")
	if w.stage >= 3:
		w.batch(0, .026, -7.31, 48, .011, 2.095, "62687b")
		for i in range(-11, 12):
			w.batch(i * 2, .034, -7.32, 1.02, .006, .071, "f8eed8")
	for z in [-7.17, -2.84] if w.stage < 3 else []:
		var x = 2.17 if z < -4 else -2.35
		w.batch(x, .04 if z < -4 else .06, z, 1.27, .021, .48, "84949a", true)
		w.batch(x + .1, .045 if z < -4 else .067, z, .97, .019, .34, "b4ced4", true)
		w.batch(x + .19, .053 if z < -4 else .076, z, .34, .01, .093, "eee7d7", true)
	if w.stage == 6:
		clock_square()
	else:
		playground()
	for side in [-1, 1]:
		for off in [0., 6., 11.]:
			if w.stage >= 2:
				w.model("bench", side * (3.74 + off), .062, -3, .96)
				w.contact(side * (3.74 + off), -3, .067, 2.22, 1.29)
			else:
				bench(side * (3.74 + off))
			if w.stage >= 2:
				w.model("lamp", side * (4.73 + off), 0, -4.08, .89).rotation.y = (
					PI if side > 0 else 0
				)
			else:
				lantern(side * (4.73 + off), -4.08)
			tree(side * (5.48 + off), -5.3, 1.19)
			tree(side * (5.66 + off), 2.98 if side < 0 else 1.64, .89)
			tree(side * (2.35 + off), -9.05, .72)
		plants(side)
	if w.stage >= 5:
		w.ground.material_override = w.paint("88cb57")
		for side in [-1, 1]:
			for i in 8:
				if w.on_approach(side * 4.68, -1.92 + i * .76):
					continue
				w.model("sunflower", side * 4.68, 0, -1.92 + i * .76, .54)
				w.batch(side * 4.92, .17, -1.92 + i * .76, .67, .51, .73, "44a646", true)
		for i in range(-23, 24):
			w.batch(i, .065, -3, .98, .014, 1.204, "efd5b3")
	court()
	# Low drifting clouds and weathered rooftop antennae.
	for i in 12:
		var cloud = Node3D.new()
		w.add_child(cloud)
		cloud.position = Vector3(i * 3.86 - 21., 5.22 + .293 * sin(i * 3.09 + 1.), -15)
		for j in 4:
			var tuft = w.part([0, 0, 0], [1.49, .47 + .41 * sin(j), .962], "fffefd", 1)
			tuft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			tuft.reparent(cloud, false)
			tuft.position = Vector3(j * .508, .08 * sin(j * 2.1), 0)
		w.moving.append([cloud, 0])
	for x in [-10.2, -3.76, 3.8, 11.31]:
		w.batch(x, 4.846, -11.99, .037, .81, .048, PIPE)
		for j in 3:
			w.batch(x, 5.21 - .142 * j, -11.99, .677 - j * .16, .026, .057, PIPE, false, 1, .083)
	for s in [-1, 1]:
		for j in 14:
			var x = s * (4.16 + .611 * absf(sin(j * 2.319)))
			var z = 3.92 + j * .14
			w.batch(x, .144, z, .04, .334, .036, "5b823c")
			w.batch(x, .33, z, .191, .174, .198, "ffe275", true)
			for k in [-1, 1]:
				w.batch(x + .099 * k, .107, z, .127, .345, .157, LEAVES[j % 3], true, 0, -.69 * k)


func house(x, brick):
	var z = -10.64
	var height = 4.63 if brick else 4.52
	w.part(
		[x, height * .5, -11.79],
		[6.91, height, 2.3],
		("e6a980" if brick else "98cbe5") if w.stage >= 4 else "b78167" if brick else "decab0"
	)
	w.batch(x, .142, z, 6.91, .307, .077, "89817e")
	w.batch(x, height, -11.79, 6.98, .116, 2.48, PIPE)
	for k in range(-4, 5):
		w.batch(x + k * .76, height + .139, -11.79, .019, .039, 2.337, "958877", false, 1)
	w.batch(x, height + .161, -10.567, 6.94, .13, .083, TRIM)
	w.batch(x, height + .156, -12.941, 6.94, .122, .093, TRIM)
	w.batch(x, height + .089, -11.79, 6.87, .08, 2.35, SILL)
	w.batch(x + 2, height + .25, -11.94, .76, .53, .42, SILL)
	w.batch(x + 2, height + .52, -11.94, .83, .068, .51, PIPE)
	for floor_id in 5:
		var y = .723 + floor_id * .816
		if not brick:
			w.batch(x, y + .402, z, 6.908, .023, .027, "ada293")
		for i in range(-3, 4):
			var u = x + i * .954
			if floor_id == 0 and i == 0:
				continue
			var alt = posmod(i * 5 + floor_id * 3, 7)
			var trim = TRIM if alt > 1 else FRAME
			if not brick:
				w.batch(u - .473, y, z, .019, .815, .027, "ada293", false, 1)
			w.batch(u, y, z + .03, .61, .596, .08, trim)
			w.pane(
				u,
				y,
				z + .08,
				.533,
				.521,
				.048,
				(
					["4e84ac", "97dafe", "fff0ac", "ffca61"][alt % 4]
					if w.stage >= 4
					else ["69849a", "75919c", "e9ce93", "526477"][alt % 4]
				)
			)
			w.batch(u + .049, y, z + .119, .027, .539, .046, trim)
			w.batch(u, y + .129, z + .119, .544, .021, .043, trim, false, 1)
			w.batch(u, y - .29, z + .102, .683, .053, .172, SILL)
			if alt == 4:
				w.batch(u - .177, y, z + .112, .157, .486, .023, "c9c0a3", false, 1)
			if abs(i) == 2 and floor_id >= 1:
				var color = [PAINT, "899597", "ae7054", TRIM][alt % 4]
				w.batch(u, y - .35, z + .228, .892, .064, .461, SILL)
				w.batch(u, y - .18, z + .432, .872, .321, .046, color)
				for dx in [-.42, .42]:
					w.batch(u + dx, y - .18, z + .24, .054, .32, .377, color)
				for j in 6:
					w.batch(
						u + (j - 2.5) * .135, y - .154, z + .46, .014, .286, .025, TRIM, false, 2
					)
				if alt % 2 == 1:
					w.batch(u, y + .144, z + .416, .865, .352, .052, "8ca4ab")
					for dx in [-.408, -.14, .14, .408]:
						w.batch(u + dx, y + .144, z + .45, .025, .366, .036, TRIM)
	w.batch(x, .51, z + .088, .771, .991, .185, FRAME)
	w.batch(x, .5, z + .197, .683, .896, .038, PAINT)
	w.batch(x + .215, .482, z + .226, .047, .165, .05, TRIM)
	w.batch(x, .992, z + .285, 1.226, .099, .612, SILL)
	for j in 2:
		w.batch(x, .122 - j * .049, z + .267 + j * .245, 1.132, .099, .252, "aaa297")
	w.batch(x + .511, .802, z + .075, .238, .137, .077, PAINT)
	w.batch(x + 3.33, 2.2, z + .142, .061, 4.52, .092, PIPE)


func bench(x):
	for side in [-1, 1]:
		var u = x + side * .59
		w.batch(u, .281, -3.09, .119, .45, .457, PIPE)
		w.batch(u, .598, -3.28, .071, .617, .067, PIPE)
		for y in [.671, .852]:
			w.batch(u, y, -3.158, .048, .048, .044, PIPE, true, 1)
	for i in 3:
		w.batch(x, .486, -3.087 + (i - 1) * .177, 1.688, .087, .148, SEAT)
	for y in [.671, .852]:
		w.batch(x, y, -3.211, 1.692, .159, .079, SEAT)
	for j in 15:
		w.batch(
			x + .697 * sin(j * 2.4),
			.653 + (j % 2) * .184 + .04 * cos(j * 2.6),
			-3.169,
			.145,
			.012,
			.012,
			"86583e",
			false,
			2
		)
	w.contact(x, -3, .067, 2.22, 1.29, "362e239e")


func lantern(x, z):
	w.batch(x, 1.37, z, .087, 2.74, .092, PIPE)
	w.batch(x, .265, z, .178, .53, .171, FRAME)
	w.batch(x, 2.778, z, .48, .076, .101, PIPE)
	w.batch(x, 2.672, z, .473, .253, .313, "fff2d6", true)
	w.batch(x, 2.77, z, .561, .139, .352, PIPE, true)


func tree(x, z, s):
	if z < -8:
		w.batch(x, .08, z, 1.046, .164, .84, SILL)
		w.batch(x, .159, z, .935, .029, .74, "685037")
	w.contact(x, z, .079 if z < -8 else .018, s * 3., s * 2.2)

	w.batch(x, .81 * s, z, .198 * s, 1.62 * s, .192 * s, FRAME)
	for j in 7:
		var dx = .545 * cos(j * 2.12) * s
		w.batch(x + dx * .44, 1.325 * s, z, .092 * s, .832 * s, .111 * s, FRAME, false, 0, -dx)
		var y = (1.61 + .825 * absf(sin(j * .635))) * s
		w.batch(
			x + dx,
			y,
			z + .298 * sin(j),
			1.21 * s,
			1.398 * s,
			1.157 * s,
			LEAVES[j % 3],
			true,
			0,
			0.,
			2
		)
		w.batch(
			x + dx * 1.58,
			y - .15,
			z + .514 * sin(j),
			.578 * s,
			.554 * s,
			.542 * s,
			LEAVES[(j + 1) % 3],
			true,
			1,
			0.,
			2
		)


func playground():
	var x = 3.128
	w.batch(x, .002, -5., 2.52, .079, 1.62, "c7a676", true)
	for s in [-1, 1]:
		w.batch(x + s * .88, .825, -5, .083, 1.667, .079, PAINT, false, 0, s * .175)
		w.batch(x + s * .303, .95, -5, .028, 1.267, .038, PIPE)
	w.batch(x, 1.624, -5, 1.707, .101, .092, "bc5841")
	w.batch(x, .351, -5, .752, .089, .42, "bc5841")
	for j in 6:
		w.batch(1.48, .121 + j * .166, -5.23, .511, .048, .081, "c06c47")
	for s in [-1, 1]:
		w.batch(1.48 + s * .28, .561, -5.23, .071, 1.24, .073, PAINT)


func plants(s):
	for j in 68:
		var z = -1.928 + fmod(j * .732, 10.69)
		var x = s * (4.72 + fmod(j * 1.457, 6.2))
		if w.on_approach(x, z):
			continue
		if j % 4 == 0:
			w.batch(x, .19, z, .635, .673, .615, LEAVES[j % 3], true, 0, 0., 2)
		else:
			if j % 2 == 1:
				w.batch(x, .123, z, .023, .24, .036, "5b823c")
				w.batch(x, .247, z, .141, .095, .13, "ffe275", true)
			for k in [-1, 1]:
				w.batch(x + .064 * k, .083, z, .084, .257, .107, LEAVES[j % 3], true, 1, -.38 * k)


func court():
	if w.stage == 6:
		w.batch(0, .043, 1.06, 8.845, .127, 6.273, "948679")
		for i in range(-7, 8):
			for j in 11:
				w.batch(
					.59 * i,
					.047,
					-1.8 + j * .572,
					.577,
					.144,
					.56,
					["e9c9b2", "ffeedb", "c7cad4"][posmod(abs(i) + j, 3)]
				)
		return
	# A continuous mortar bed sits just under the paving stones.
	w.batch(0, .046, .486, 8.91, .121, 5.138, "817d76")
	w.batch(0, .046, 3.711, 6.36, .121, 1.27, "817d76")
	for j in 5:
		for i in range(-3, 4):
			if j == 4 and abs(i) == 3:
				continue
			var x = i * 1.276
			var z = -1.449 + j * 1.29
			w.batch(
				x,
				.039,
				z,
				1.259,
				.161,
				1.27,
				["c9c5ba", "bcbcb5", "d2cdc1"][posmod(i * i + j * 5 + i * j, 3)]
			)


func clock_square():
	# The playground parcel becomes a small civic clock with a stepped roof.
	var x = 3.23
	var z = -5.04
	w.batch(x, .053, z, 2.52, .111, 1.79, "ccc6b3")
	for i in 3:
		w.batch(x, .154 + i * .113, z, 1.52 - i * .23, .125, 1.47 - i * .22, "f3e5cd")
	w.batch(x, 1.54, z, .85, 2.27, .79, "b66046")
	for side in [-1, 1]:
		w.batch(x + .38 * side, 1.5, z + .408, .09, 2.19, .08, "ffdfad")
	for i in 5:
		w.batch(
			x,
			2.735 + i * .13,
			z,
			1.29 - .218 * i,
			.138,
			1.26 - .214 * i,
			"304b62" if i % 2 == 0 else "46778b"
		)
	w.batch(x, 3.386, z, .138, .311, .138, "e5ac59", true)
	for i in 2:
		w.batch(
			x,
			2.11,
			z + .435 + i * .043,
			1.13 - .135 * i,
			1.13 - .135 * i,
			.107,
			"273854" if not i else "fff4d7",
			true
		)
	for i in 12:
		var a = TAU * i / 12
		w.batch(
			x + .398 * sin(a),
			2.11 + .398 * cos(a),
			z + .54,
			.042,
			.087,
			.024,
			"253650",
			false,
			0,
			-a
		)
	for a in [-1.04, .98]:
		w.batch(
			x + .153 * sin(a),
			2.11 + .153 * cos(a),
			z + .566,
			.049,
			.336,
			.027,
			"162c49",
			false,
			0,
			-a
		)
	w.contact(x, z, .115, 1.94, 1.62)
