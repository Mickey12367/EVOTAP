extends "res://scripts/town.gd"
const Animal = preload("res://scripts/animal.gd")
const C = preload("res://scripts/catalog.gd")
var coat = Animal.material()
var coin
var pets = []
var time_idle = 0.
var kick = 0.
var tilt = 0.
var joy = 0.
var coin_shadow
const PAPER_SCALE = .8
var metals = []


func setup(active):
	coin = Node3D.new()
	add_child(coin)
	var key = C.DENOMINATIONS[stage - 1][2]
	if stage >= 9:
		var sheet = MeshInstance3D.new()
		var plane = PlaneMesh.new()
		plane.orientation = PlaneMesh.FACE_Z
		plane.size = Vector2(6.4, 3.2)
		plane.subdivide_width = 32
		plane.subdivide_depth = 4
		sheet.mesh = plane
		var mat = ShaderMaterial.new()
		mat.shader = preload("res://assets/shaders/paper.gdshader")
		mat.set_shader_parameter("face_tex", load("res://assets/" + key + "_0.png"))
		mat.set_shader_parameter("reverse_tex", load("res://assets/" + key + "_1.png"))
		sheet.material_override = mat
		sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		coin.add_child(sheet)
		metals.append(mat)
	else:
		var model = load("res://assets/" + key + ".glb").instantiate()
		coin.add_child(model)
		model.rotation.x = PI / 2
		for n in model.get_children():
			var mat = ShaderMaterial.new()
			mat.shader = preload("res://assets/shaders/nickel.gdshader")
			var layer = (
				{"Field": 0, "Recess": 1, "Reed": 3, "Fillet": 4, "OneShade": 1, "OneStamp": 2}
				. get(str(n.name), 5)
			)
			mat.set_shader_parameter("layer", layer)
			mat.set_shader_parameter(
				"finish",
				[
					Vector3.ONE,
					Vector3(.66, .69, .78),
					Vector3(1.13, .804, .386),
					Vector3(1.4, 1.08, .48),
					Vector3(.95, 1.04, 1.19),
					Vector3(1.16, 1.23, 1.3),
					Vector3(1.31, 1.32, 1.36),
					Vector3(1.65, 1.16, .22)
				][stage - 1]
			)
			n.material_override = mat
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			metals.append(mat)
	coin_shadow = contact(0, 0, .66 if rich else .13, 3.8, 2.4, "005e736e" if rich else "332c348b")
	set_pets(active)


func set_pets(ids, arrival = false):
	for pet in pets:
		pet.hide()
		pet.shadow.queue_free()
		pet.queue_free()
	pets.clear()
	var points = [
		[],
		[[0, 1.64]],
		[[-2, .85], [2, .85]],
		[[-2.39, .31], [2.39, .31], [0, 2.24]],
		[[-2.45, .14], [2.45, .14], [-1.28, 2.22], [1.28, 2.22]],
		[[-2.66, .08], [2.66, .08], [0, .58], [-1.39, 2.30], [1.39, 2.30]]
	][ids.size()]
	var crowded = ids.size() == 5 and ids.filter(func(i): return C.RADIUS[i] >= 1.).size() >= 3
	if crowded:
		points = [[-2.84, -.16], [2.84, -.16], [0, .58], [-1.42, 2.88], [1.42, 2.88]]
	for j in ids.size():
		var id = int(ids[j])
		var pet = Animal.new()
		add_child(pet)
		pet.setup(id, coat, j)
		pet.rich = rich
		pet.ground_y = .65 if rich else .121
		var scale_factor = (
			C.SIZE[id] * (1.24 if ids.size() == 1 else 1.04 if ids.size() < 4 else .877)
		)
		if C.RADIUS[id] >= 1.08 and rich:
			scale_factor = minf(scale_factor, 1.052)
		if ids.size() >= 4:
			scale_factor = minf(scale_factor, 1.08 / C.RADIUS[id])
		if crowded:
			scale_factor = minf(scale_factor, .97 / C.RADIUS[id])
		pet.scale = Vector3.ONE * scale_factor
		pet.radius = C.RADIUS[id] * scale_factor
		pet.position = Vector3(points[j][0], pet.ground_y, points[j][1])
		pet.rotation.y = -signf(pet.position.x) * .46 if absf(pet.position.x) > .1 else .43
		if arrival and ids.size() == 1 and id == 0:
			pet.state = pet.ARRIVE
			pet.aim = Vector2(-1.93, -3.92)
			pet.remain = 9.
			pet.position = Vector3(-3.45, .061, -3.93)
			pet.rotation.y = 1.56
		pet.shadow = contact(
			pet.position.x,
			pet.position.z,
			pet.ground_y + .009,
			pet.radius * 1.65,
			pet.radius * 2.42,
			"171a2987"
		)
		pet.pose()
		pets.append(pet)


func react(x = 0., celebrate = false):
	tilt = x
	kick = 1.
	joy = float(celebrate)


func _process(dt):
	super(dt)
	var previous = kick
	kick = maxf(0, kick - dt * 5.2)
	if previous > 0:
		for m in metals:
			m.set_shader_parameter("flash", kick)
	var pulse = kick * cos((1 - kick) * 5)
	var hover = sin(time * 1.81)
	coin.position = Vector3(0, center_y + 1.329 + .069 * hover, -.16 * kick)
	coin.rotation = Vector3(
		-.294 + .031 * cos(time),
		.421 + .045 * sin(time * .89) + tilt * pulse,
		.025 * sin(time) - .067 * pulse
	)
	if stage >= 9:
		coin.rotation.y *= .31
	coin.scale = Vector3.ONE * (1.006 - (.083 + joy * .03) * pulse)
	coin_shadow.scale = Vector3.ONE * (1. - .058 * hover + pulse * .084)
	if stage >= 9:
		coin.scale *= PAPER_SCALE
		coin_shadow.scale *= PAPER_SCALE
	for pet in pets:
		pet.advance(minf(.1, dt), pets, quality)
