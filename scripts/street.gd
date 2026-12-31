extends RefCounted

# A single moving crowd batch. All distances in scene metres.
var walkers = MultiMesh.new()
var used = 0
var count = 0
var lamps = []
var flags = []
var signals = []
var road
var stop
var cars = []
var phase = -1
var rich
var balloon
var visitor_target
var visited = false
var sky
var weather = -1.
var accumulator = 0.
var elapsed = 0.
var panes
var glass
var wind
var night = 0.
const LOOP = 1800.
const SHIRTS = [
	"aa4751",
	"4079bf",
	"ffbc46",
	"239b8c",
	"cc668b",
	"ef8148",
	"4867a3",
	"e29b56",
	"5387ba",
	"b74d45"
]
const SKINS = ["ecaa7e", "f7ce9e", "a86847", "ffd3b3"]
const HAIR = ["492e29", "272139", "974b25", "ffcf60"]


func setup(w, sky_material):
	sky = sky_material
	rich = w.rich
	panes = ShaderMaterial.new()
	panes.shader = preload("res://assets/shaders/lit_panes.gdshader")
	glass = panes.duplicate()
	glass.set_shader_parameter("shop", true)
	wind = ShaderMaterial.new()
	wind.shader = preload("res://assets/shaders/breeze.gdshader")
	walkers.transform_format = MultiMesh.TRANSFORM_3D
	walkers.use_colors = true
	walkers.mesh = w.spheres
	walkers.instance_count = 210
	walkers.visible_instance_count = 0
	var crowd = MultiMeshInstance3D.new()
	crowd.multimesh = walkers
	crowd.material_override = w.palette
	crowd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(crowd)
	road = -10.27 if rich else -7.31
	stop = 2.3 if rich else 4.01
	for i in 6:
		w.batch(stop + .45, .061, road + (i - 2.5) * .216, .64, .018, .116, "faf3de")
	w.batch(stop - .12, .063, road, .073, .02, 1.31, "f2f1e4")
	w.batch(stop, .57, road + .8, .064, 1.1, .064, "26324b")
	w.batch(stop, 1.2, road + .8, .249, .585, .145, "1c2a39")
	for i in 3:
		var color = ["ff4936", "ffc945", "30ed98"][i]
		var light = w.part([stop, 1.384 - i * .178, road + .885], [.156, .156, .08], color, 1)
		light.cast_shadow = 0
		light.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		signals.append([light, light.material_override])
	for dir in [-1, 1]:
		var x = dir * (4.634 if rich else 4.73)
		var z = -6.2 if rich else -4.08
		var h = 2.67 if w.stage == 1 else 2.45 * (1.014 if rich else .89) + (.05 if rich else 0.)
		var orb = w.part([x, h, z + .01], [.35, .38, .35], "ffd589", 1)
		orb.cast_shadow = 0
		orb.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lamps.append(orb)
		var pool = w.contact(x, z, .135, 2.1, 1.56, "ffe19572")
		pool.material_override = pool.material_override.duplicate()
		flags.append(pool)
	for i in 6 if rich else 3:
		var car = w.model("car" if rich else "sedan", 0, .055, road, .86 if rich else .63)
		var mesh = car.get_node("Part")
		mesh.set_surface_override_material(
			0, w.paint(["cc3744", "f5c34c", "5ca9d4", "5c7996", "f4793c", "efefe1"][i])
		)
		if w.stage >= 12:
			car.scale = Vector3(.961, .689, .84)
		var head = w.part([0, 0, 0], [.09, .118, .15], "ffeba8", 1)
		head.cast_shadow = 0
		head.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		head.reparent(car, false)
		head.position = Vector3(.709 if rich else 1.07, .26, .216 if rich else .32)
		lamps.append(head)
		cars.append(car)
	balloon = Node3D.new()
	w.add_child(balloon)
	for b in [
		[0, 0, 0, .63, .74, .62, "e55842"],
		[0, -.52, 0, .22, .146, .2, "844233"],
		[0, -.39, 0, .1, .16, .12, "c8813e"],
		[0, 0, 0, .641, .18, .631, "ffd070"]
	]:
		var obj = w.part([0, 0, 0], b.slice(3, 6), b[6], int(b[1] == 0))
		obj.cast_shadow = 0
		obj.reparent(balloon, false)
		obj.position.y = b[1]
	balloon.visible = false


func entry(target):
	visitor_target = target
	visited = false


func illuminate(w, seconds):
	var angle = TAU * seconds / LOOP
	var daylight = cos(angle)
	night = 1. - smoothstep(-.36, .41, daylight)
	var dusk = 1. - smoothstep(.0, .43, absf(daylight))
	sky.set_shader_parameter("night", night)
	sky.set_shader_parameter("dusk", dusk)
	for mat in [panes, glass]:
		mat.set_shader_parameter("night", night)
	w.sun.light_color = Color("fff4df").lerp(Color("879cdc"), night).lerp(
		Color("ffb071"), dusk * .68
	)
	w.sun.light_energy = (.513 if w.quality == 0 else .214) * lerpf(1., .52, night)
	w.cam.environment.ambient_light_color = Color("eff5ff").lerp(Color("91abec"), night)
	w.cam.environment.ambient_light_energy = (
		(.572 if w.quality == 0 else .314) * lerpf(1., .66, night)
	)
	for l in lamps:
		l.visible = night > .23
	for pool in flags:
		pool.visible = night > .05
		pool.material_override.set_shader_parameter("tint", Color(1., .8, .34, night * .55))
	if w.bowl:
		w.bowl.get_node("Water").material_override.set_shader_parameter("night", night)


func traffic(w, t):
	# One-way loop. Equal headway, stop at crossing; accelerate and coast together.
	var step = fposmod(t, 16.)
	var state = 0 if step >= 10. else 1 if step >= 8. else 2
	if state != phase:
		phase = state
		for i in 3:
			signals[i][0].material_override = signals[i][1] if i == phase else w.paint("403c47")
	var delta = (
		step * step * .5
		if step < 1.
		else step - .5 if step < 9. else 9. - .5 * pow(10. - step, 2) if step < 10. else 9.
	)
	var dist = 16. * (floorf(t / 16.) + delta / 9.)
	var gap = 8. if rich else 16.
	for i in cars.size():
		cars[i].position.x = wrapf(stop - .99 + dist - i * gap, -24., 24.)


func blob(base, x, y, z, width, height, depth, color, rot = 0.):
	var pose = Transform3D(
		Basis(Vector3.RIGHT, rot).scaled_local(Vector3(width, height, depth)), Vector3(x, y, z)
	)
	walkers.set_instance_transform(used, base * pose)
	walkers.set_instance_color(used, Color(color))
	used += 1


func person(i, pos, yaw, stride, scale):
	var base = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * scale), pos)
	var c = SHIRTS[i % SHIRTS.size()]
	var skin = SKINS[i % 4]
	var swing = sin(stride) * .49
	var bob = absf(swing) * .033
	blob(base, 0, .005, 0, .32, .009, .29, "646279")
	blob(base, 0, .391 + bob, 0, .226, .312, .163, c)
	blob(base, 0, .593 + bob, .009, .168, .193, .162, skin)
	blob(base, 0, .655 + bob, -.01, .188, .104, .183, HAIR[(i * 3 + 1) % 4])
	if i % 3 == 0:
		blob(base, 0, .663 + bob, .066, .213, .04, .16, c)
	for side in [-1, 1]:
		var angle = swing * side
		blob(base, .058 * side, .167, .063 * angle, .085, .29, .092, "273947", -.67 * angle)
		blob(
			base,
			.058 * side,
			.042 + .039 * maxf(0., cos(stride) * side),
			.133 * angle + .018,
			.092,
			.081,
			.152,
			"35273c"
		)
		blob(base, .122 * side, .386 + bob, -.11 * angle, .067, .196, .083, c, angle)
		blob(base, .122 * side, .31 + bob, -.18 * angle, .064, .071, .074, skin)
	if i % 2:
		blob(base, -.142, .237, .06 * swing, .092, .129, .15, "855230")


func crowd(w, t):
	used = 0
	count = [4, 6, 9][w.quality]
	var y = .054 if rich else .083 if w.stage >= 5 else .061
	var z = -5.36 if rich else -3.4
	for i in count:
		var sign_dir = 1 if i % 2 == 0 else -1
		var pace = .52 if i % 2 else .65
		var x = (
			sign_dir
			* wrapf((i >> 1) * 5.43 + pace * t - 3.68 + (1.35 if i % 2 else 0.), -13.575, 13.575)
		)
		var lane = z if i % 2 == 0 else z - .36 if rich else -8.67
		person(i, Vector3(x, y, lane), sign_dir * PI / 2, t * pace * 10. + i, .88 + .063 * (i % 4))
	# Alternating foot traffic crosses during the stopped portion only.
	var crossing = fposmod(t, 16.)
	if crossing > 10. and crossing < 16.:
		var side = 1 if int(t / 16.) % 2 == 0 else -1
		var amount = smoothstep(10., 16., crossing)
		var dist = 1.19 if rich else 1.31
		var z_cross = road + side * (2. * amount - 1.) * dist
		var x_cross = stop + .45 + side * signf(amount - .5) * maxf(0., absf(amount - .5) - .4) * 7.
		person(4, Vector3(x_cross, .078, z_cross), 0. if side == 1 else PI, t * 6., 1.)
		count += 1
	if visitor_target != null:
		var door = visitor_target
		var p = fposmod(t, 24.)
		var dist = absf(p - 12.)
		if dist > 1.:
			var approach = clampf((dist - 1.) / 2., 0., 1.)
			var pos = door.lerp(Vector3(door.x, y, z + .38 if rich else z - .37), approach)
			pos.x -= maxf(0., dist - 3.) * .72
			var yaw = PI * .5 if dist >= 3. else PI
			if p > 12.:
				yaw += PI
			person(9, pos, yaw, t * 7., .94)
			count += 1
		else:
			visited = true
	walkers.visible_instance_count = used


func update(w, seconds, event, dt):
	elapsed += dt
	accumulator += dt
	if absf(weather - seconds) > .35 or weather < 0:
		illuminate(w, seconds)
		weather = seconds
	if accumulator < 1. / [18., 26., 40.][w.quality]:
		return
	accumulator = 0.
	traffic(w, elapsed)
	crowd(w, elapsed)
	balloon.visible = event >= 0
	if balloon.visible:
		balloon.position = Vector3(3.92 * cos(elapsed * .22), 5.17 + .32 * sin(elapsed * .55), -13.)
