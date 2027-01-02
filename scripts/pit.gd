extends Node3D
# Static quarry architecture is batched. Animated machines own one small mesh each.
var st
var mat = StandardMaterial3D.new()
var rng = RandomNumberGenerator.new()
var actors = []
var beacons = []
var bulbs = StandardMaterial3D.new()
var level
var lamps = []


func rand(lo, hi):
	return rng.randf_range(lo, hi)


func begin():
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)


var remote = false
var far_scale = Vector3.ONE
const EDGE = Vector3(0, 0, -7.2)


# A shallower background diorama keeps the skyline below the mobile HUD.
func beyond(p):
	return (p - EDGE) * far_scale + EDGE


func tri(a, b, c, col):
	if remote:
		a = beyond(a)
		b = beyond(b)
		c = beyond(c)
	var n = (b - a).cross(c - a).normalized()
	st.set_normal(n)
	st.set_color(col.srgb_to_linear())
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(b)


func quad(a, b, c, d, col):
	tri(a, b, c, col)
	tri(a, c, d, col)


func box(p, dim, tint, angle = 0., axis = Vector3.BACK):
	var basis = Basis(axis, angle)
	var a = basis.x * dim.x * .5
	var b = basis.y * dim.y * .5
	var c = basis.z * dim.z * .5
	var col = Color(tint)
	for j in 3:
		quad(p + c - a - b, p + c + a - b, p + c + a + b, p + c - a + b, col)
		quad(p - c + a - b, p - c - a - b, p - c - a + b, p - c + a + b, col)
		var temp = a
		a = b
		b = c
		c = temp


func rod(a, b, d, col):
	var v = b - a
	var axis = Vector3.UP.cross(v.normalized())
	box(
		(a + b) * .5,
		Vector3(d, v.length(), d),
		col,
		Vector3.UP.angle_to(v),
		axis.normalized() if axis.length() > .001 else Vector3.RIGHT
	)


func ring(p, r, h, tint, sides = 8, top = .76, axis = Vector3.UP, rough = 0.):
	var prev = []
	for j in sides:
		var dir = Vector3(cos(j * TAU / sides), 0, sin(j * TAU / sides))
		if axis == Vector3.BACK:
			dir = Vector3(dir.x, dir.z, 0)
		prev.append(dir * r * rand(1. - rough, 1. + rough))
	for j in sides:
		var a = prev[j]
		var b = prev[j - 1]
		var col = Color(tint).darkened(rand(0, .1))
		quad(p + a, p + b, p + b * top + axis * h, p + a * top + axis * h, col)
		tri(p + axis * h, p + a * top + axis * h, p + b * top + axis * h, col)


func finish():
	var obj = MeshInstance3D.new()
	obj.mesh = st.commit()
	obj.material_override = mat
	add_child(obj)
	return obj


func field():
	# Rock benches with irregular split faces, exposed strata and ledges.
	box(Vector3(0, -.55, 0), Vector3(70, 1, 65), "b3a08c")
	remote = true
	var strata = ["915e48", "ae7050", "da9766", "b67850", "825142", "dc9e72", "b16a4d", "704439"]
	for tier in 5:
		var z = -7.6 - 3.75 * tier
		var h = 1.45 + tier * .10
		var y = 1.43 * tier + .05 * tier * (tier - 1)
		var left = []
		for j in 59:
			var x = (j - 29) * 1.03
			var front = z + minf(4.6, x * x * .027) + rand(-.45, .45)
			var edge = []
			for k in 5:
				edge.append(
					Vector3(
						x + rand(-.17, .17),
						y + h * [-.25, .25, .36, .83, 1.][k] + rand(-.07, .07),
						front + rand(-.19, .19) - k * .112
					)
				)
			if left:
				for k in 4:
					var col = Color(strata[[tier % 3, 6, 3 + tier % 2, 5][k]]).darkened(
						rand(0, .24)
					)
					col = col.lerp(Color("8293a1"), .11 + tier * .074)
					tri(left[k], edge[k], left[k + 1], col)
					tri(edge[k], edge[k + 1], left[k + 1], col.lightened(.025))
				quad(
					left[4],
					edge[4],
					edge[4] - Vector3(0, 0, 6),
					left[4] - Vector3(0, 0, 6),
					Color("ad947b").lerp(Color("8393a2"), tier * .13)
				)
			left = edge
	for j in 42:
		var x = rand(-36, 36)
		ring(
			Vector3(x, 4, rand(-30, -27)),
			rand(2, 5),
			rand(4., 10.),
			["736f7b", "937d7b", "615d6b"][j % 3],
			7,
			.13,
			Vector3.UP,
			.36
		)
	for j in 64:
		var x = rand(-23, 23)
		var k = rng.randi_range(1, 4)
		var p = Vector3(x, 1.43 * k + .05 * k * (k - 1), -6.1 - 3.75 * k + minf(4.6, x * x * .027))
		if level >= 5 and absf(x) < 5.3:
			continue
		var h = rand(.55, 1.37)
		box(p + Vector3(0, h * .4, 0), Vector3(.09, h, .09), "5a3d32")
		for i in 2:
			ring(
				p + Vector3(0, h * (.25 + .34 * i), 0),
				h * (.37 - .09 * i),
				h * .75,
				["285052", "3d6652", "436865"][j % 3],
				6,
				.02
			)
	remote = false
	# Compacted gravel and a sunken, chipped plinth
	ring(Vector3(0, -.05, 0), 4.4, .15, "7e5946", 19, .98, Vector3.UP, .035)
	ring(Vector3(0, .09, 0), 4.07, .13, "baa080", 24, .98, Vector3.UP, .03)
	ring(Vector3(0, .21, 0), 3.12, .025, "887462", 19, .99, Vector3.UP, .05)
	ring(Vector3(0, .23, 0), 2.65, .018, "5f493e", 19, .99)
	for j in 620:
		var x = rand(-10, 10)
		var z = rand(-4.5, 10)
		var dist = Vector2(x, z).length()
		if dist < 2.1:
			continue
		var r = rand(.022, .18) * (1.65 if absf(x) > 3.3 else .85)
		var p = Vector3(x, .21 if dist < 4 else -.05, z)
		var col = ["a57757", "816253", "9d7657", "654b40", "d5af82", "766661"][j % 6]
		ring(p, r, r * rand(.34, 1.63), col, 5, .53, Vector3.UP, .35)
	for j in 15:
		var x = (j - 7) * .54
		box(
			Vector3(x, .07, 5 + rand(-.08, .08)),
			Vector3(.51, .21, 2.52 + rand(-.25, .15)),
			["714732", "865039", "9f6446"][j % 3],
			rand(-.03, .03),
			Vector3.UP
		)
		for z in [4.1, 5.9]:
			ring(Vector3(x, .18, z), .045, .025, "443d38", 6)
	for x in [-4.24, 4.24]:
		for j in 5:
			box(Vector3(x, .47, j * 1.6 - 1), Vector3(.19, 1.2, .19), "805137")
			box(Vector3(x, .79, j * 1.6 - 1), Vector3(.20, .10, .20), "f2dba0")
			box(Vector3(x, 1.04, j * 1.6 - 1), Vector3(.21, .17, .22), "efb13a")
		for y in [.47, .91]:
			box(Vector3(x, y, 2.2), Vector3(.12, .12, 6.51), "855138")
	for j in 6:
		var x = -6.1 + j * 2.35
		var p = Vector3(x, 0, -6.8)
		for k in [0, 1.94]:
			box(p + Vector3(k, 1.35, 0), Vector3(.14, 2.7, .16), "724530")
		rod(p + Vector3(0, .33, 0), p + Vector3(2, 2.51, 0), .11, "8f5936")
		box(p + Vector3(.97, 2.49, .02), Vector3(2.42, .16, .28), "7c4c33")
		for m in 4:
			box(p + Vector3(.2 + .48 * m, 2.61, .02), Vector3(.46, .13, 1.16), "a06640")
	if level >= 2:
		var p = Vector3(-2.51, 0, -7.)
		box(p + Vector3(0, 1.12, .22), Vector3(2.45, 2.42, .15), "241e26")
		for k in 3:
			box(
				p + Vector3(0, 2.49 - k * .26, .56 + .04 * k),
				Vector3(3 - k * .3, .19, .3),
				"b67b45"
			)
			for side in [-1, 1]:
				box(
					p + Vector3(side * (1.31 - k * .15), 1.1, .56 + .04 * k),
					Vector3(.2, 2.3, .28),
					"a96334",
					-.07 * side
				)
	# Branch line in the foreground on the first two levels, main line from tin.
	for j in range(-43, 44):
		if level < 3 and abs(j) > 8:
			continue
		box(Vector3(j * .58, .017, -5.04), Vector3(.22, .14, 1.32), "644337")
	for z in [-5.47, -4.61]:
		box(Vector3(0, .153, z), Vector3(10 if level < 3 else 50, .133, .123), "45404a")
		box(Vector3(0, .226, z), Vector3(10 if level < 3 else 50, .035, .14), "a39787")
	for side in [-1, 1]:
		var x = side * 3.86
		var p = Vector3(x, 0, -3.38)
		box(p + Vector3(0, 1.84, 0), Vector3(.115, 3.8, .115), "413b3d")
		rod(p + Vector3(0, 3.66, 0), p + Vector3(-.42 * side, 3.98, 0), .133, "51403a")
		box(p + Vector3(-.42 * side, 3.92, 0), Vector3(.71, .34, .28), "42383b")
		lamps.append(p + Vector3(-.42 * side, 3.89, .16))


func headframe(x, z, y, h):
	var p = Vector3(x, y, z)
	for side in [-1, 1]:
		for back in [-.5, .5]:
			rod(p + Vector3(side * 1.09, 0, back), p + Vector3(side * .48, h, back), .16, "413841")
		rod(p + Vector3(side * 1., .6, .51), p + Vector3(-side * .65, h - .45, .51), .112, "b7642b")
	for k in 4:
		box(p + Vector3(0, k * h / 4., .5), Vector3(2.2 - k * .28, .14, .15), "533e35")
	box(p + Vector3(0, h - .3, 0), Vector3(1.95, .32, 1.65), "ef9c24")
	for a in range(-3, 4):
		box(p + Vector3(.275 * a, h - .3, .839), Vector3(.13, .33, .02), "413738", -.31)
	for sign_x in [-1, 1]:
		var tip = p + Vector3(.82 * sign_x, h + .12, .78)
		box(tip, Vector3(.39, .38, .28), "344354")
		lamps.append(beyond(tip + Vector3(0, 0, .17)))
	for j in 9:
		box(p + Vector3(-.84 + j * .047, .32 + j * .429, .599), Vector3(.31, .059, .074), "ffb54c")
	ring(p + Vector3(0, h + .25, .04), .62, .24, "543e33", 14, 1., Vector3.BACK)
	ring(p + Vector3(0, h + .25, .29), .43, .04, "eb9236", 14, 1., Vector3.BACK)
	rod(p + Vector3(.46, h + .63, .2), p + Vector3(2.64, .1, .2), .045, "251f26")


func factory(x, y, z, w, h, color):
	var p = Vector3(x, y, z)
	box(p + Vector3(0, h * .49, 0), Vector3(w, h, 1.8), color)
	for j in range(1, int(w / .25)):
		box(p + Vector3(-w * .5 + .25 * j, h * .86, .912), Vector3(.143, .19, .04), "24394c")
	box(p + Vector3(0, h, 0), Vector3(w + .18, .22, 2.05), "293745")
	for j in range(1, int(w / .47)):
		box(p + Vector3(j * .47 - w * .5, h * .67, .91), Vector3(.34, .55, .13), "213447")
		lamps.append(beyond(p + Vector3(j * .47 - w * .5, h * .67, 1.)))
	for side in [-1, 1]:
		box(p + Vector3(side * w * .45, h * .46, .96), Vector3(.14, h * .92, .17), "ccd0be")
	box(p + Vector3(0, .53, .98), Vector3(w * .62, 1.06, .12), "36404b")
	for j in 4:
		box(p + Vector3(0, .2 + j * .24, 1.05), Vector3(w * .54, .047, .045), "606d71")


func works():
	remote = true
	if level >= 5:
		headframe(2.46, -9.6, 1.44, 4.57)
	if level >= 6:
		factory(-2.54, 1.44, -9.5, 2.69, 2.78, "d78a28")
		ring(Vector3(-2.5, 4.28, -9.5), .5, .92, "676970", 9, 2.25)
	if level >= 7:
		var a = Vector3(-4, 3.81, -7.42)
		var b = Vector3(2.8, 1.97, -7.42)
		rod(a, b, .38, "2c3340")
		rod(a + Vector3(0, -.17, .18), b + Vector3(0, -.17, .18), .18, "f09621")
		for j in 8:
			var p = a.lerp(b, j / 8.)
			rod(Vector3(p.x, 0, p.z), p, .115, "3f3d42")
	if level >= 8:
		for j in range(-10, 11):
			var p = Vector3(j * 1.01, 2.9, -12.1)
			box(p + Vector3(0, .22, 0), Vector3(1.1, .35, 1.87), "594f48")
			box(p + Vector3(0, .71, .83), Vector3(.06, .68, .06), "dc8827")
			box(p + Vector3(0, 1.04, .83), Vector3(1.08, .06, .06), "eeb243")
	if level >= 10:
		for j in 3:
			var p = Vector3(-4 + j * 1.32, 2.93, -13.95)
			ring(p, .46, 2.77, "448788", 11, 1.31)
			for y in [1.01, 2.41]:
				ring(p + Vector3(0, y, 0), .65, .16, "d7ded0", 11, 1.)
		box(Vector3(-2.61, 5.9, -13.9), Vector3(4.1, .18, .22), "529dab")
	if level >= 11:
		factory(.65, 4.45, -16.92, 3.17, 3.17, "446583")
	if level >= 12:
		ring(Vector3(3.92, 3, -13.85), .87, 3.9, "a74431", 11, .82)
		for j in 3:
			ring(Vector3(3.92, 4 + j, -13.85), .91, .24, "3f4446", 11, .95)
		box(Vector3(3.92, 5.6, -12.95), Vector3(.89, .82, .22), "ff7925")
	if level >= 13:
		for i in 3:
			var p = Vector3(-3.92 + 1.15 * i, 4.41, -16)
			box(p + Vector3(0, 1., 0), Vector3(1., 2., 1.), ["d5b436", "38938f", "ae4433"][i])
			ring(p + Vector3(0, 2, 0), .3, .7, "303e48", 6, 2.)
	if level >= 14:
		for side in [-1, 1]:
			var p = Vector3(side * 3.97, 1.44, -8.84)
			ring(p, .31, .83, "374455", 9, 1.)
			rod(p + Vector3(0, .84, 0), p + Vector3(side * .65, 2.6, 0), .32, "dc6329")
			ring(p + Vector3(side * .65, 2.6, -.18), .35, .45, "374354", 8, 1., Vector3.BACK)
	if level >= 15:
		for i in range(-2, 3):
			factory(i * 4., 6., -20.35, 3.9, rand(3.3, 5.7), "455775")
		for i in [-1, 1]:
			var p = Vector3(i * 2.81, 4.52, -17.35)
			ring(p, .59, 5.44, "6c8194", 12, .55)
			for h in [3.5, 4.26, 5.11]:
				ring(p + Vector3(0, h, 0), .42, .37, "de6126", 12, .99)
			lamps.append(beyond(p + Vector3(0, 5.45, 0)))


func running_lights(vehicle, points):
	begin()
	for pt in points:
		box(pt, Vector3(.138, .114, .092), "ffcb76")
	var beam = finish()
	beam.reparent(vehicle, false)
	beam.material_override = bulbs
	beacons.append(beam)


func machines():
	begin()
	box(Vector3(0, .35, 0), Vector3(1.76, .18, 1.), "433943")
	for x in [-.56, .56]:
		for z in [.32, -.54]:
			ring(Vector3(x, .23, z), .23, .22, "2c2d34", 12, 1., Vector3.BACK)
			ring(Vector3(x, .23, z + .225), .105, .02, "938780", 9, 1., Vector3.BACK)
	for x in [-.89, .89]:
		box(Vector3(x, .41, 0), Vector3(.138, .21, 1.08), "343441")
		box(Vector3(x, .61, 0), Vector3(.094, .16, .89), "f7a932")
	for i in 3:
		box(
			Vector3(0, .51 + i * .25, 0),
			Vector3(1.44 + i * .24, .24, .87 + i * .09),
			["915331", "b36c39", "c78446"][i]
		)
	for x in [-.58, .58]:
		box(Vector3(x, .78, .56), Vector3(.15, .83, .09), "393640")
	for j in 11:
		ring(
			Vector3(rand(-.71, .71), 1.11, rand(-.28, .28)), .275, rand(.19, .42), "4d4848", 5, .53
		)
	for x in [-.58, .58]:
		for y in [.56, .78, 1.]:
			ring(Vector3(x, y, .61), .043, .038, "d3bda5", 6, 1., Vector3.BACK)
		box(Vector3(x, .46, .56), Vector3(.26, .2, .11), "263442")
	var cart = finish()
	actors.append([cart, 0, 0])
	running_lights(cart, [Vector3(-.58, .46, .645), Vector3(.58, .46, .645)])
	if level >= 7:
		for j in 8:
			begin()
			ring(Vector3.ZERO, .21, .23, "684a39", 6, .61)
			actors.append([finish(), 1, j])
	if level >= 9:
		begin()
		box(Vector3(0, .51, 0), Vector3(2.87, .36, 1.19), "37373c")
		box(Vector3(-.47, 1., 0), Vector3(2.17, .65, 1.42), "f5a324", .085)
		for k in 5:
			box(Vector3(-1.3 + .39 * k, 1., .733), Vector3(.13, .68, .08), "bf711a", -.15)
		box(Vector3(1, 1.02, 0), Vector3(.82, 1., 1.24), "e38920")
		box(Vector3(1, 1.35, .05), Vector3(.77, .41, 1.26), "284356")
		box(Vector3(1.24, 1.75, 0), Vector3(.18, .09, .18), "433937")
		box(Vector3(1, 1.66, 0), Vector3(1., .13, 1.42), "ffe062")
		for x in [-1, -.28, 1.02]:
			ring(Vector3(x, .35, -.77), .35, 1.55, "292d37", 12, 1., Vector3.BACK)
			ring(Vector3(x, .35, .8), .19, .06, "e9a323", 10, 1., Vector3.BACK)
		for z in [-.65, .65]:
			box(Vector3(.97, .83, z), Vector3(.71, .061, .035), "ffe8a6")
			box(Vector3(.76, 1.36, z), Vector3(.043, .44, .055), "523e36")
			box(Vector3(1.33, .68, z), Vector3(.19, .21, .08), "423d35")
		var truck = finish()
		actors.append([truck, 2, 0])
		running_lights(
			truck, [Vector3(1.36, .68, .71), Vector3(1.36, .68, -.71), Vector3(1.24, 1.8, 0)]
		)
	if level >= 12:
		begin()
		ring(Vector3.ZERO, .27, .68, "413b3c", 9, 1.63)
		ring(Vector3(0, .65, 0), .4, .06, "ffad29", 10, .98)
		actors.append([finish(), 3, 0])
		ring_receiver()
		begin()
		ring(Vector3.ZERO, .063, .56, "ffbd43", 6, 1.)
		var pour = finish()
		pour.material_override = bulbs
		actors.append([pour, 5, 0])
	if level >= 14:
		for side in [-1, 1]:
			begin()
			rod(Vector3.ZERO, Vector3(-side * 1., -.66, 0), .22, "f6a12b")
			box(Vector3(-side, -.84, 0), Vector3(.4, .45, .43), "2d3f55")
			actors.append([finish(), 4, side])


func ring_receiver():
	remote = true
	begin()
	ring(Vector3(1.86, 2.94, -13.5), .44, 1.27, "544443", 8, 1.62)
	finish()
	remote = false


func animate(t, night):
	bulbs.emission_energy_multiplier = .025 + night * .89
	for beam in beacons:
		beam.visible = night > .12
	for node in lamps:
		node.visible = night > .16
	for entry in actors:
		var a = entry[0]
		var j = entry[2]
		match entry[1]:
			0:
				a.position = Vector3(3.19 if level < 4 else 6.1 * sin(t * .4), .2435, -5.04)
			1:
				a.position = Vector3(-4, 4., -7.42).lerp(
					Vector3(2.8, 2.16, -7.42), fmod(t * .17 + j * .125, 1.)
				)
			2:
				a.position = Vector3(8.6 * sin(.28 * t), 3.295, -12.19)
				a.rotation.y = 0. if cos(t * .28) > 0 else PI
			3:
				var k = (1 - cos(t * 1.12)) * .5
				a.position = Vector3(3.2 - .84 * k, 5.46 - .61 * k, -13.5)
				a.rotation.z = smoothstep(.72, 1., k) * 1.97
			4:
				a.position = Vector3(4.62 * j, 4.04, -8.84)
				a.rotation.z = j * .41 * sin(t * 2.3)
			5:
				var k = (1 - cos(t * 1.12)) * .5
				a.visible = k > .84
				a.position = Vector3(1.86, 4.16, -13.5)
		if entry[1] != 0:
			a.position = beyond(a.position)
			a.scale = far_scale


func build(stage):
	level = stage
	far_scale = Vector3.ONE.lerp(Vector3(.81, .543, .55), smoothstep(6., 15., stage))
	rng.seed = 824
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = false
	mat.roughness = .92
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	begin()
	field()
	works()
	remote = false
	finish()
	bulbs.emission_enabled = true
	bulbs.emission = Color("ed8a38")
	bulbs.albedo_color = Color("db9e4e")
	begin()
	for point in lamps:
		box(point, Vector3(.29, .18, .06), "ffe2a1")
	var lights = finish()
	lights.material_override = bulbs
	lamps.clear()
	for side in [-1, 1]:
		var spot = SpotLight3D.new()
		add_child(spot)
		spot.position = Vector3(3.48 * side, 3.9, -3.12)
		spot.look_at(Vector3(.86 * side, .23, .7))
		spot.light_color = Color("ffda9a")
		spot.spot_angle = 28.
		spot.spot_range = 10
		spot.light_energy = 5.5
		lamps.append(spot)
	machines()
