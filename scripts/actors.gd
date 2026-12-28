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
var metals = []


func setup(demo, active):
	coin = Node3D.new()
	var model = load("res://assets/" + C.DENOMINATIONS[6 if demo else 0][2] + ".glb").instantiate()
	add_child(coin)
	coin.add_child(model)
	model.rotation.x = PI / 2
	for n in model.get_children():
		var key = str(n.name)
		if key.begins_with("Five"):
			n.visible = demo
		if key.begins_with("One"):
			n.visible = !demo
		var mat = ShaderMaterial.new()
		mat.shader = (
			preload("res://assets/shaders/mint.gdshader")
			if demo
			else preload("res://assets/shaders/nickel.gdshader")
		)
		var layer = {"Field": 0, "Recess": 1, "Reed": 3, "Fillet": 4}.get(key, 5)
		if key.ends_with("Shade"):
			layer = 1
		if key.ends_with("Stamp"):
			layer = 2
		mat.set_shader_parameter("layer", layer)
		n.material_override = mat
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		metals.append(mat)
	coin_shadow = contact(0, 0, .66 if rich else .13, 3.8, 2.4, "005e736e" if rich else "332c348b")
	set_pets(active)


func set_pets(ids, arrival = false):
	for pet in pets:
		pet.shadow.queue_free()
		pet.queue_free()
	pets.clear()
	var points = [
		[],
		[[0, 1.64]],
		[[-2, .85], [2, .85]],
		[[-2.39, .31], [2.39, .31], [0, 2.24]],
		[[-2.45, .14], [2.45, .14], [-1.28, 2.22], [1.28, 2.22]],
		[[-2.66, .08], [2.66, .08], [0, .2], [-1.39, 2.24], [1.39, 2.24]]
	][ids.size()]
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
		if id == 4 and rich:
			scale_factor = minf(scale_factor, 1.052)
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
	if previous > 0 and not rich:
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
	coin.scale = Vector3.ONE * (1.006 - (.083 + joy * .03) * pulse)
	coin_shadow.scale = Vector3.ONE * (1. - .058 * hover + pulse * .084)
	for pet in pets:
		pet.advance(minf(.1, dt), pets, quality)
