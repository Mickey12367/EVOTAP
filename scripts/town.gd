extends Node3D
var mats = {}
var moving = []
var sun = DirectionalLight3D.new()
var cam = Camera3D.new()
var time = 0.
const W = "fff8ed"
const B = "224785"


func part(p, d, c, k = 0, a = 0.):
	var o = MeshInstance3D.new()
	if k == 1:
		var m = SphereMesh.new()
		m.radial_segments = 14
		m.rings = 8
		m.height = 1
		o.mesh = m
	elif k == 2:
		var m = CylinderMesh.new()
		m.height = 1
		m.radial_segments = 64 if d[0] > 2 else 16
		o.mesh = m
	else:
		o.mesh = BoxMesh.new()
	if not mats.has(c):
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(c)
		mat.roughness = .54
		mats[c] = mat
	o.material_override = mats[c]
	o.position = Vector3(p[0], p[1], p[2])
	o.scale = Vector3(d[0], d[1], d[2])
	o.rotation.z = a
	add_child(o)
	return o


func _ready():
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.size = 10
	cam.rotation.x = -.32
	cam.position = Vector3(0, 3.35, 0) + cam.basis.z * 30
	add_child(cam)
	var e = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("2acbff")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("fffaff")
	e.ambient_light_energy = .31
	cam.environment = e
	add_child(sun)
	sun.rotation_degrees = Vector3(-47, -32, 0)
	sun.light_energy = .38
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_opacity = .49
	sun.shadow_bias = .06
	sun.directional_shadow_max_distance = 60
	part([0, -.17, 10], [22, .32, 43], "60ce30")
	part([0, 0, -4.1], [18, .05, 2.4], "e3d8d8")
	part([0, 0, -8], [16, .06, 1.3], "9cabce")
	for i in 9:
		var x = i * 1.52 - 6
		var h = [3, 3.7, 2, 4, 2.5, 3.6, 2.7, 3.1, 4][i]
		part([x, h / 2, -10], [1.45, h, 1], ["61bbff", "85dff9", "539aea"][i % 3])
		part([x, h, -10], [1.51, .17, 1.12], "98dcff")
		for j in 4:
			for s in [-1, 1]:
				part(
					[x + s * .33, h - .44 - j * .61, -9.48],
					[.35, .38, .04],
					["ffde80", "529ddf", "b1efff"][(i + j + s + 3) % 3]
				)
	for i in 5:
		for j in 3:
			moving.append(
				[
					part(
						[i * 3 + j * .62 - 6, 5.2 + sin(i * 4) + .25 * (j % 2), -9],
						[1.49, .62 + .45 * (j % 2), 1],
						W,
						1
					),
					0
				]
			)
	for x in [-4.7, -1.3, .5, 2.2, 4.6]:
		part([x, 1, -7], [.25, 2, .25], "975737", 2)
		for j in 3:
			moving.append(
				[
					part(
						[x + .43 * (j - 1), 1.95 + .54 * (j % 2), -7],
						[1.23, 1.43, 1.25],
						["60c828", "90ed34", "54bb28"][j],
						1
					),
					1
				]
			)
	for s in [-1, 1]:
		var x = s * 4.58
		part([x, 1.25, -4.87], [.11, 2.5, .11], B, 2)
		part([x, 2.55, -4.87], [.25, .25, .25], B, 1)
		moving.append([part([x - s * .31, 2, -4.85], [.51, .81, .085], "ffcb10"), 2])
		x = s * 4.1
		for j in [-1, 1]:
			part([x + j * .44, .24, -3.3], [.11, .48, .42], "905427")
		for j in 3:
			part(
				[x, .46 + j * .2, -3.3 - mini(j, 1) * .27],
				[1.34, .14, .53 if j == 0 else .14],
				"ed933b"
			)
		for i in 14:
			x = s * (4.22 + .56 * sin(i * 7))
			var z = i * .61 - 2.7
			part([x, .2, z], [.65, .62, .65], "50bf2d", 1)
			if i % 3 == 0:
				for j in 6:
					part(
						[x + .18 * cos(j * PI / 3), .68 + .18 * sin(j * PI / 3), z],
						[.21, .23, .17],
						"ffdf12",
						1
					)
				part([x, .68, z + .09], [.24, .24, .15], "ab5723", 1)
	part([-2.86, 1.14, -6], [2.96, 2.28, 1.31], "b6cef6")
	part([-2.86, .8, -5.3], [.94, 1.6, .18], "1475d7")
	for s in [-1, 1]:
		part([-2.86 + s * .11, .8, -5.17], [.072, .26, .1], "ffcf00")
		part([-2.86 + s * 1.15, 1, -5.22], [.36, 2, .36], W, 2)
		part([-2.86 + s * .8, 2.84, -5.86], [1.98, .2, 1.8], W, 0, -s * .54)
	for j in 3:
		part([-2.86, .05 + .1 * j, -5.1], [3 - j * .17, .14, 1.1 - .2 * j], "d8e0ff")
	part([-2.86, 2.23, -5.85], [3.29, .35, 1.91], W)
	part([-2.86, 2.24, -4.83], [1.65, .56, .14], "ffdfa9")
	for j in 2:
		var l = Label3D.new()
		l.font = preload("res://assets/Nunito.ttf")
		l.text = ["БАНК", "₽"][j]
		l.font_size = 90
		l.pixel_size = [.0048, .009][j]
		l.modulate = [Color(B), Color.GOLD][j]
		l.outline_size = 4
		l.position = Vector3(-2.86, 2.24 + j * .78, -4.72)
		add_child(l)
	part([3.32, .26, -5.56], [2, .52, 2], "dbe2f7", 2)
	part([3.32, .54, -5.56], [1.83, .07, 1.83], "12bdff", 2)
	for j in 17:
		var t = j * PI / 16
		moving.append(
			[
				part(
					[3.32 + .58 * cos(t), .57 + sin(t) * 1.03, -5.56], [.19, .42, .19], "53e8ff", 1
				),
				3
			]
		)
	for j in 2:
		moving.append(
			[part([0, .31 + .29 * j, -8], [1.32 - .54 * j, .37, .75], ["fb5656", W][j]), 4]
		)
	for j in 3:
		part(
			[0, .14 + j * .16, 0],
			[9 - j * .04, .32, 9 - j * .04],
			["008676", "08bdac", "29e5d6"][j],
			2
		)
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = BoxMesh.new()
	mm.instance_count = 28
	for j in 28:
		var t = j * TAU / 28
		mm.set_instance_transform(
			j,
			Transform3D(
				Basis(Vector3.UP, t).scaled_local(Vector3(.57, .023, .174)),
				Vector3(sin(t) * 4.07, .63, cos(t) * 4.07)
			)
		)
	var ring = MultiMeshInstance3D.new()
	ring.multimesh = mm
	var white = StandardMaterial3D.new()
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.material_override = white
	add_child(ring)


func _process(dt):
	time += dt
	for a in moving:
		var o = a[0]
		match a[1]:
			0:
				o.position.x = wrapf(o.position.x + .11 * dt, -7.5, 7.5)
			1:
				o.rotation.z = .09 * sin(time + o.position.x)
			2:
				o.rotation.y = .35 * sin(time * 3)
			3:
				o.position.y += dt * .32 * sin(time * 6 + o.position.x * 8)
			4:
				o.position.x = wrapf(time * 2, -16, 16)
