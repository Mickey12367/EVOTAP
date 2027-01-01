extends Node3D
var street = preload("res://scripts/street.gd").new()
var city_state
var stage = 1
var rich = true
var mats = {}
var moving = []
var sun = DirectionalLight3D.new()
var cam = Camera3D.new()
var time = 0.
var center_y = 3.45
var quality = 1
var extras = []
var groups = {}
var colors = {}
var palette = StandardMaterial3D.new()
var instances = {}
var spheres = SphereMesh.new()
var block = BoxMesh.new()
var ground
var bowl
var clouds
var birds = []
var spray = []
const W = "fff8ed"
const B = "224785"
const CLOUD = "f5fbff"


func paint(c):
	if not mats.has(c):
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(c)
		mat.roughness = .73
		mats[c] = mat
	return mats[c]


func model(key, x, y, z, s = 1.):
	var o = load("res://assets/" + key + ".glb").instantiate()
	add_child(o)
	o.position = Vector3(x, y, z)
	o.scale = Vector3.ONE * s
	if key in ["sunflower", "bench"]:
		key += str(chunk(x))
		if not instances.has(key):
			instances[key] = []
		instances[key].append(o)
	return o


func part(p, d, c, k = 0, a = 0.):
	var o = MeshInstance3D.new()
	o.mesh = spheres if k else block
	o.material_override = paint(c)
	o.position = Vector3(p[0], p[1], p[2])
	o.scale = Vector3(d[0], d[1], d[2])
	o.rotation.z = a
	add_child(o)
	return o


# Tiles, windows, hedges and grass are batched by mesh, tint and detail tier.
func chunk(x):
	return signf(x) if absf(x) > 5.75 else 0


func pane(x, y, z, w, h, d, c):
	batch(x, y, z, w, h, d, c, false, 0, 0., 1)


func batch(x, y, z, w, h, d, c, round_shape = false, tier = 0, angle = 0., style = 0):
	if z < -10. and y + h * .5 > 2.:
		street.include_roof(x, y, z, w, h, d, cam)
	var custom = mats.get(c) is ShaderMaterial
	var key = [c if custom else "", round_shape, tier, chunk(x), style]
	if not custom:
		if not colors.has(key):
			colors[key] = []
		colors[key].append(Color(c))
	if not groups.has(key):
		groups[key] = []
	groups[key].append(
		Transform3D(Basis(Vector3.BACK, angle).scaled_local(Vector3(w, h, d)), Vector3(x, y, z))
	)


func flush():
	for key in instances:
		var nodes = instances[key]
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = nodes[0].get_node("Part").mesh
		mm.instance_count = nodes.size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, nodes[i].transform)
			nodes[i].queue_free()
		var obj = MultiMeshInstance3D.new()
		obj.multimesh = mm
		obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(obj)
	instances.clear()
	palette.vertex_color_use_as_albedo = true
	palette.roughness = .74
	for key in groups:
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = spheres if key[1] else block
		mm.use_colors = key[0] == ""
		mm.instance_count = groups[key].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, groups[key][i])
			if mm.use_colors:
				mm.set_instance_color(i, colors[key][i])
		var obj = MultiMeshInstance3D.new()
		obj.multimesh = mm
		obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		obj.material_override = palette if mm.use_colors else paint(key[0])
		if key[4]:
			obj.material_override = street.panes if key[4] == 1 else street.wind
		if key[2]:
			extras.append([obj, key[2]])
		add_child(obj)
	colors.clear()
	groups.clear()


func contact(x, z, y, w, d, c = "18452080"):
	var o = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(w, d)
	o.mesh = plane
	var key = "shadow" + c
	if not mats.has(key):
		var mat = ShaderMaterial.new()
		mat.shader = preload("res://assets/shaders/contact.gdshader")
		mat.set_shader_parameter("tint", Color(c))
		mats[key] = mat
	o.material_override = mats[key]
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o.position = Vector3(x, y, z)
	add_child(o)
	return o


func layout_world():
	var v = get_viewport().get_visible_rect().size
	cam.size = 10. * v.x / 1080.
	center_y = 3.149 + clampf((v.y - 1920.) / 445., 0., 1.) * .56
	cam.position = Vector3(0, center_y, 0) + cam.basis.z * 30


func _ready():
	spheres.radial_segments = 10
	spheres.rings = 5
	spheres.height = 1.
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.rotation.x = -.306
	add_child(cam)
	layout_world()
	get_viewport().size_changed.connect(layout_world)
	var e = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("2acbff")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("eff5ff")
	e.ambient_light_energy = .35
	cam.environment = e
	add_child(sun)
	sun.rotation_degrees = Vector3(-51, -33, 0)
	sun.light_color = Color("fff4df")
	sun.light_energy = .353
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_opacity = .42
	sun.shadow_bias = .046
	sun.directional_shadow_max_distance = 58
	var sky = part([0, 5, -21], [95, 75, 1], W)
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky.material_override = ShaderMaterial.new()
	sky.material_override.shader = preload("res://assets/shaders/sky.gdshader")
	ground = part([0, -.17, 10], [80, .32, 46], "78d841")
	ground.material_override = ShaderMaterial.new()
	ground.material_override.shader = preload("res://assets/shaders/turf.gdshader")
	street.setup(self, sky.material_override)
	if rich:
		skyline()
		plaza()
		garden()
	else:
		preload("res://scripts/yard.gd").new().build(self)
	approach_path()
	atmosphere()
	flush()


func skyline():
	for i in 27 if stage < 8 else 0:
		var x = i * 1.52 - 19.76
		var h = .81 + [2.5, 2.1, 1.65, 2.5, 1.91, 2.8, 2.09, 2.56][i % 8]
		var c = ["7bb9ee", "89d7f0", "65a2e3", "90c9f8"][i % 4]
		batch(x, h / 2, -12.72, 1.422, h, 1.14, c)
		batch(x, h, -12.72, 1.51, .125, 1.28, "bce8ff")
		if i % 2:
			batch(x + .17, h + .21, -12.6, .71, .36, .723, c, false, 1)
		for j in 4:
			for s in [-1, 0, 1]:
				batch(
					x + s * .392, h - .352 - j * .486, -12.139, .264, .307, .041, "bce8ff", false, 1
				)
				pane(
					x + s * .392,
					h - .352 - j * .486,
					-12.108,
					.209,
					.266,
					.033,
					["ffdf95", "579bd7", "b2efff"][(i + j + s + 3) % 3]
				)
			if (i + j) % 3 == 0:
				batch(x, h - .537 - j * .486, -12.08, 1.209, .067, .244, "bce8ff", false, 1)
				batch(x, h - .461 - j * .486, -12.0, 1.15, .122, .054, "77c5e8", false, 1)
	if stage >= 8:
		preload("res://scripts/district.gd").new().build(self, stage)
	for x in [-17, -12, -8.7, -5.7, -1.47, .47, 1.9, 4.84, 8.35, 11.43, 16.3]:
		grow(x, -11.48, .83 + .14 * cos(x))


func atmosphere():
	# One cloud belt instead of 56 individually processed meshes.
	clouds = MultiMeshInstance3D.new()
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = spheres
	mm.instance_count = 22 * 4
	for i in 22:
		var x = i * 3.35 - 34.
		for j in 4:
			var p = Vector3(x + (j - 1.5) * .49, 4.16 + 1.35 * sin(i * 1.72) + .067 * (j % 3), -18.)
			mm.set_instance_transform(
				i * 4 + j,
				Transform3D(Basis.from_scale(Vector3(1.32, .56 + .503 * sin(j * .99), .856)), p)
			)
	clouds.multimesh = mm
	clouds.material_override = paint(CLOUD)
	clouds.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(clouds)
	for i in 3:
		for s in [-1, 1]:
			var wing = part([0, 0, -12], [.187, .039, .127], "39629b", 1)
			birds.append([wing, i, s])
			extras.append([wing, 2])


func plaza():
	batch(0, .01, -10.27, 48, .032, 1.39, "9cabce")
	batch(0, .005, -4.91, 48, .04, 2.1, "c1bdce")
	for i in range(-23, 24):
		for j in range(3):
			batch(
				i + .5 * (j % 2),
				.034,
				-5.59 + j * .687,
				.98,
				.035,
				.651,
				["e9e1eb", "e0d9e7", "d8d6e5"][(i + j + 24) % 3]
			)
		for z in [-6.01, -3.81]:
			batch(i, .051, z, .985, .137, .174, "f6ebdf")
	var bank = model("bank", -3.029, 0, -7.85, 1.015)
	decor = bank
	bank.rotation.y = .075
	contact(-3.06, -7.27, .061, 4.3, 1.97)
	batch(3.39, .04, -7.72, 3.54, .12, 3.29, "ebdde1")
	for j in range(-2, 3):
		batch(3.39 + j * .68, .105, -7.72, .664, .028, 3.18, "f8edf3")
	bowl = model("fountain", 3.39, .12, -7.72, 1.01)
	contact(3.39, -7.73, .13, 3.05, 2.74)
	var water = ShaderMaterial.new()
	water.shader = preload("res://assets/shaders/water.gdshader")
	for key in ["Water", "Jet", "Ripple"]:
		bowl.get_node(key).material_override = water
	for i in 8:
		var drop = part([0, 0, 0], [.052, .085, .052], "aeffff", 1)
		drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spray.append(drop)
		extras.append([drop, 1 + i % 2])
	for s in [-1, 1]:
		var lamp = model("lamp", 4.634 * s, .05, -6.2, 1.014)
		lamp.rotation.y = PI if s > 0 else 0.
		moving.append([lamp.get_node("Flag"), 2])
		model("bench", s * 4.154, .07, -4.41, 1.01).rotation.y = -s * .217
		contact(s * 4.154, -4.41, .061, 1.924, 1.06)
		for x in [6.8, 12.41, 16.4]:
			model("bench", x * s, .05, -4.43)
			model("lamp", (x + 1.159) * s, 0, -4.72)
			grow((x + .616) * s, -6.823, .91)
	for x in [-4.25, -1.91]:
		batch(x, .218, -6.64, .736, .371, .523, "b9c9df")
		batch(x, .427, -6.64, .819, .071, .584, W)
		for j in 3:
			model("sunflower", x + .22 * (j - 1), .448, -6.61, .371 + .094 * (j % 2))
	if stage >= 14:
		var marble = CylinderMesh.new()
		marble.top_radius = 4.49
		marble.bottom_radius = 4.53
		marble.height = .64
		marble.radial_segments = 72
		var plinth = MeshInstance3D.new()
		plinth.mesh = marble
		plinth.position.y = .32
		plinth.material_override = ShaderMaterial.new()
		plinth.material_override.shader = preload("res://assets/shaders/marble.gdshader")
		add_child(plinth)
	else:
		model("podium", 0, 0, 0)
	contact(0, .086, .013, 10.96, 10.93, "00583ea9")
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = block
	mm.instance_count = 26
	for j in 26:
		var t = j * TAU / 26
		mm.set_instance_transform(
			j,
			Transform3D(
				Basis(Vector3.UP, t).scaled_local(Vector3(.625, .019, .167)),
				Vector3(sin(t) * 4.095, .648, cos(t) * 4.095)
			)
		)
	var ring = MultiMeshInstance3D.new()
	ring.multimesh = mm
	var white = StandardMaterial3D.new()
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if stage >= 14:
		white.albedo_color = Color("f4b044" if stage == 15 else "678799")
	ring.material_override = white
	add_child(ring)


func grow(x, z, s):
	var tree = model("tree", x, 0, z, s)
	moving.append([tree.get_node("Crown"), 1, x])
	contact(x, z, .025, s * 2.7, s * 2.)


# Connect the left edge to the court without sending the first pet
# through the rear pavement, benches or traffic.
const ENTRY_Z = 1.38


func on_approach(x, z):
	return x < -4.1 and absf(z - ENTRY_Z) < 1.16


func approach_path():
	var y = .64 if rich else .114
	var edge = -3.91 if rich else -4.416
	batch(edge - 13., y * .5 - .018, ENTRY_Z, 26., y + .02, 1.46, "9e9283")
	for i in 26:
		batch(edge - i - .5, y - .005, ENTRY_Z, .985, .018, 1.42, "e6dcc8" if rich else "bdbbb2")


func garden():
	for s in [-1, 1]:
		for i in 7:
			var x = s * (5.69 + i * 2.28)
			grow(x, -1.91 + sin(i * 3), .756 + .17 * cos(i * 4))
			if i % 3 != 1:
				var z = 3.366 + sin(x * 1.35)
				grow(x + .507 * s, maxf(z, 2.98) if s < 0 else z, .68 + .173 * cos(x))
		for j in 53:
			var z = -3. + fmod(j * .635, 10.2)
			var x = s * (5.02 + absf(sin(j * .75)) * 1.36 + (j / 13) * 3.05)
			if on_approach(x, z):
				continue
			for k in 3:
				var r = .359 + .239 * absf(sin(k + j))
				batch(x + .22 * k, .134, z, r, r * 1.27, r, ["48b534", "60c639", "91dc4c"][k], true)
		for j in range(27):
			var x = s * (4.42 + (j % 8) * 1.48)
			var z = -2.044 + floorf(j / 8.) * 2.954 + .693 * sin(j * 1.73 + s)
			if not on_approach(x, z) and x * x + z * z > 23.65 and (j % 4 != 2 or absf(x) < 5):
				model("sunflower", x, 0, z, .721 + sin(j) * .16)
		if s > 0:
			model("sunflower", s * 5.19, 0, .49, 1.)
		for j in 191:
			var x = s * fmod(j * 1.3987, 16.)
			var z = fmod(j * .681, 12.) - 3.52
			if not on_approach(x, z) and x * x + z * z > 23.5:
				for k in [-1, 1]:
					batch(
						x + k * .063,
						.096,
						z,
						.123,
						.285,
						.145,
						"54b930",
						true,
						1 + (j % 2),
						-k * .397
					)


func set_quality(q):
	street.weather = -1.
	# The compatibility renderer uses a different additive pass without shadows.
	cam.environment.ambient_light_energy = .572 if q == 0 else .314
	sun.light_energy = .513 if q == 0 else .214
	for key in mats:
		if key.begins_with("fur"):
			mats[key].set_shader_parameter("gloss", [.18, .47, .77][int(q)])

	quality = int(q)
	sun.shadow_enabled = quality > 0
	sun.shadow_opacity = .37 if quality == 1 else .49
	sun.shadow_blur = 1.6 if quality == 2 else 1.
	for a in extras:
		a[0].visible = quality >= a[1]
	if not bowl:
		return
	for n in ["Water", "Jet", "Ripple"]:
		bowl.get_node(n).visible = quality > 0 or n != "Ripple"


func _process(dt):
	time += dt
	if city_state:
		street.update(self, city_state.playtime, city_state.fest, dt)
	clouds.position.x = 5.9 * sin(time * .016)
	for a in moving:
		var o = a[0]
		match a[1]:
			1:
				o.rotation.z = .058 * sin(time + a[2])
			2:
				o.rotation.x = .174 * sin(time * 3. + 1.)

	for i in spray.size():
		if not spray[i].visible:
			continue
		var u = fmod(time * 2. + i * .3394, 1.)
		var r = .77 + .24 * u
		spray[i].position = (
			bowl.position + Vector3(cos(i * 2.4) * r, .51 + .16 * sin(u * PI), sin(i * 2.4) * r)
		)
	if quality == 2:
		for a in birds:
			var flap = .67 * sin(time * 7 + a[1])
			a[0].position = Vector3(
				wrapf(time * 1.06, -21., 21.) - a[1] * .429 + a[2] * .078,
				4.24 + a[1] * .199 + .071 * sin(flap),
				-12.5
			)
			a[0].rotation.z = a[2] * flap


var decor
var site


func property_site(s, animate = false):
	city_state = s
	street.entry(null)
	if is_instance_valid(site):
		site.hide()
		site.queue_free()
	decor.visible = not s.businesses
	if not s.businesses:
		return
	var sites = preload("res://scripts/catalog.gd").BUSINESS
	for i in sites.size():
		if sites[i][0] != s.last_site:
			continue
		var tier = preload("res://scripts/enterprise.gd").tier(s.businesses[s.last_site])
		site = preload("res://scripts/storefront.gd").new().make(i, tier)
		add_child(site)
		site.position = Vector3(-3.34, .025, -8.04) if rich else Vector3(-3.22, .04, -5.24)
		var bounds = site.mesh.get_aabb().size
		var factor = minf(
			(3.75 if rich else 2.92) / bounds.x,
			minf(.78 if rich else .68, (4.1 if rich else 3.8) / bounds.y)
		)
		site.scale = Vector3.ONE * factor
		site.material_override = street.glass
		var panes = 3 + tier if i != 2 else mini(tier + 1, 2)
		var offset = -.5 * (panes - 1) * ([2.4, 3.15, 3.9][tier] - .18) / panes
		street.entry(site.position + Vector3(offset, .2, .96) * factor)
		if animate and not s.few:
			site.scale.y = .035
			var sign = site.get_child(0)
			sign.modulate = Color("403849")
			var tween = site.create_tween()
			tween.tween_property(site, "scale:y", factor, .49).set_trans(Tween.TRANS_BACK).set_ease(
				Tween.EASE_OUT
			)
			tween.tween_property(sign, "modulate", Color("ffe7a4"), .18)
		return
