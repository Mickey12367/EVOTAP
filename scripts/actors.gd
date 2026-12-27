extends "res://scripts/town.gd"
const PETS = [
	preload("res://assets/cat.glb"),
	preload("res://assets/dog.glb"),
	preload("res://assets/ham.glb")
]
var coin
var pets = []
var time_idle = 0.
var kick = 0.
var tilt = 0.
var joy = 0.
var coin_shadow
var metals = []
var species = []
var base_positions = []
var pet_shadows = []


func setup(demo, active):
	coin = Node3D.new()
	var model = preload("res://assets/coin.glb").instantiate()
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
		mat.shader = preload("res://assets/shaders/mint.gdshader")
		var layer = {"Field": 0, "Recess": 1, "Reed": 3, "Fillet": 4}.get(key, 5)
		if key.ends_with("Shade"):
			layer = 1
		if key.ends_with("Stamp"):
			layer = 2
		mat.set_shader_parameter("layer", layer)
		n.material_override = mat
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		metals.append(mat)
	coin_shadow = contact(0, 0, .65, 3.8, 2.4, "005e736e")
	for slot in active.size():
		var i = int(active[slot])
		var pet = make_pet(i)
		add_child(pet)
		var positions = [
			[],
			[Vector2(0, 1.93)],
			[Vector2(-2.44, .55), Vector2(2.44, .55)],
			[Vector2(-2.61, .25), Vector2(2.61, .25), Vector2(0, 2.53)]
		]
		var at = (
			positions[active.size()][slot]
			if active.size() <= 3
			else Vector2(
				(slot % 2 * 2 - 1) * 2.68 if slot < 2 else (slot - 3) * 1.87,
				-.68 if slot < 2 else 2.15
			)
		)
		pet.position = Vector3(at.x, 1.827, at.y)
		base_positions.append(pet.position)
		pets.append(pet)
		species.append(i)
		pet_shadows.append(contact(at.x, at.y, .666, 2.59, 1.49, "04565eb3"))


func make_pet(i):
	var pet = PETS[i].instantiate()
	for n in pet.get_children():
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for s in n.mesh.get_surface_count():
			var color = n.mesh.surface_get_material(s).albedo_color
			var key = "fur" + color.to_html()
			if not mats.has(key):
				var m = ShaderMaterial.new()
				m.shader = preload("res://assets/shaders/porcelain.gdshader")
				m.set_shader_parameter("tint", color)
				m.set_shader_parameter("gloss", .6)
				mats[key] = m
			n.set_surface_override_material(s, mats[key])
	return pet


func react(x = 0., celebrate = false):
	time_idle = 0.
	tilt = x
	kick = 1.
	if celebrate:
		joy = 1.


func _process(dt):
	super(dt)
	time_idle += dt
	kick = maxf(0, kick - dt * 6)
	joy = maxf(0, joy - dt * 1.97)
	var pulse = kick * cos((1 - kick) * 5)
	var hover = sin(time * 1.81)
	coin.position.y = center_y + 1.429 + .082 * hover
	coin.rotation = Vector3(
		-.294 + .031 * cos(time),
		.453 + .045 * sin(time * .89) + tilt * pulse,
		.025 * sin(time) - .067 * pulse
	)
	coin.scale = Vector3.ONE * (1.006 - (.097 + joy * .03) * pulse)
	coin_shadow.scale = Vector3.ONE * (1. - .058 * hover + pulse * .084)
	for i in pets.size():
		animate_pet(i)


func animate_pet(i):
	var o = pets[i]
	var id = species[i]
	var t = time * (2.45 + id * .243) + i * 2.7
	var sleep = time_idle > 28
	var hop = pow(maxf(0, cos(t * .41)), 16.)
	var cheer = sin(joy * PI)
	var wag = sin(t * (4.1 if id == 1 else 1.45))
	var wash = pow(maxf(0, cos(t * .31)), 17.) if id == 0 and time_idle > 4 and not sleep else 0.
	var wave = .12 * sin(t) + (.39 if id == 1 else .27) * hop + .143 * sin(kick * PI) + .482 * cheer
	var base = base_positions[i]
	o.position.y = 1.559 if sleep else base.y + wave
	o.rotation = Vector3(
		-.164 + .05 * wash,
		signf(-o.position.x) * .31 + .087 * sin(t * .4),
		.154 * cos(t) + signf(base.x) * .138 + .18 * cheer + .145 * wash
	)
	o.scale = Vector3.ONE * (1.119 if pets.size() == 1 else 1.04 if pets.size() < 4 else .83)
	if id == 2:
		o.scale.x *= 1. + .067 * sin(t * 1.3)
	pet_shadows[i].scale = Vector3.ONE * (1. - .28 * wave)
	for side in ["L", "R"]:
		var sign_side = 1 if side == "R" else -1
		o.get_node("Eye" + side).scale.y = (
			.071 if sleep or sin(t * .63) > .991 or wash > .65 else 1.
		)
		o.get_node("Ear" + side).rotation.z = sign_side * (.125 * sin(t * 1.6) + .22 * cheer)
		var hand = o.get_node("Hand" + side)
		var lift = wash * (.341 + .107 * wag) if side == "L" else 0.
		hand.position.y = (
			-.346 + lift + .242 * cheer + (.093 * sin(t * 2.2 + i + sign_side) if id == 2 else .0)
		)
		hand.position.x = sign_side * (.627 - lift * .68)
		hand.position.z = .641 + lift * .43
	o.get_node("Tail").rotation.z = wag * (.74 if id == 1 else .32)
	if id == 1:
		o.get_node("Tongue").scale.y = 1. + .451 * sin(t * 2.83)
	if id == 2:
		o.get_node("Nose").position.y = .073 + .029 * wag
