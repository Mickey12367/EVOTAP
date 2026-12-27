extends "res://scripts/town.gd"
var coin
var pets = []
var time_idle = 0.
var kick = 0.
var tilt = 0.
var sparkle


func setup(demo):
	coin = Node3D.new()
	var model = preload("res://assets/coin.glb").instantiate()
	add_child(coin)
	coin.add_child(model)
	model.rotation.x = PI / 2
	for n in model.get_children():
		if n.name.begins_with("Five"):
			n.visible = demo
		if n.name.begins_with("One"):
			n.visible = !demo
	sparkle = OmniLight3D.new()
	sparkle.omni_range = 2
	sparkle.light_energy = .24
	coin.add_child(sparkle)
	part([0, .64, 0], [3, .016, 2], "12b8ad", 1)
	for i in 3 if demo else 1:
		var o = (
			[
				preload("res://assets/cat.glb"),
				preload("res://assets/dog.glb"),
				preload("res://assets/ham.glb")
			][i]
			. instantiate()
		)
		add_child(o)
		o.position = Vector3([-2.63, 2.63, 0][i], 1.6, [.2, .2, 2.45][i])
		part([o.position.x, .651, o.position.z], [1.84, .025, 1.26], "079992", 1)
		pets.append(o)


func react(x = 0.):
	time_idle = 0
	tilt = x
	kick = 1


func _process(dt):
	super(dt)
	time_idle += dt
	kick = maxf(0, kick - dt * 6)
	var pulse = kick * cos((1 - kick) * 5)
	coin.position.y = 4.56 + .082 * sin(time * 2)
	coin.rotation = Vector3(
		-.25 + .043 * cos(time), .39 + .135 * sin(time * .89) + tilt * pulse, .045 * sin(time)
	)
	coin.scale = Vector3.ONE * (1.065 - .097 * pulse)
	sparkle.position = Vector3(fmod(time * 3, 14) - 6, 1, 1.35)
	for i in pets.size():
		var o = pets[i]
		var t = time * (2.5 + i * .32) + i * 2
		var sleep = time_idle > 28
		o.position.y = (
			1.5
			if sleep
			else 1.77 + .146 * sin(t) + .32 * sin(kick * PI) + .37 * pow(maxf(0, cos(t * .25)), 24)
		)
		o.rotation = Vector3(-.18, signf(-o.position.x) * .36 + .11 * sin(t * .4), .15 * cos(t))
		for n in o.get_children():
			if n.name.begins_with("Eye"):
				n.scale.y = .09 if sleep or sin(t * .63) > .993 else 1.
			if n.name.begins_with("Tail"):
				n.rotation.x = sin(t * 2) * .49
			if n.name.begins_with("Ear"):
				n.rotation.x = .15 * sin(t * 1.6)
