extends Node3D
const Mine = preload("res://scripts/mining.gd")
const VEIN = [
	"adb3c2",
	"596375",
	"c8d1d6",
	"eb7b34",
	"e57644",
	"e8ba6e",
	"83dbb6",
	"af9263",
	"e2f5ff",
	"ffc33d",
	"bae7ff",
	"f6e5bb",
	"af864b",
	"81ecfb",
	"4faff9"
]
const WIDTH = [
	.014, 0., .019, .098, .044, .036, .034, .014, .057, .091, .012, .014, .026, .032, .016
]
var cam
var task_light
var pit
var env
var sun
var rock
var ore
var stage
var mat
var phase = 0.
var kick = 0.
var shards
var shatter_mat
var flight = -1.
var intro = 0.
var time = 0.
var reduced = false
var chips = []
var turn = 0
var light_color
var s
static var grain
var split = 0.
var quality = 1


func setup(state, first = false):
	s = state
	reduced = s.few or not s.fx
	cam = Camera3D.new()
	add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 21.5
	cam.far = 130.
	cam.make_current()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 26.
	env.fog_depth_end = 56.
	env.fog_density = .38
	env.fog_sky_affect = .1
	cam.environment = env
	sun = DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-52, -34, 0)
	sun.directional_shadow_max_distance = 44.
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_opacity = .63
	sun.shadow_bias = .1
	task_light = OmniLight3D.new()
	add_child(task_light)
	task_light.position = Vector3(-2.2, 5.6, 3.8)
	task_light.omni_range = 10.
	task_light.omni_attenuation = 1.28
	task_light.light_color = Color("e0edff")
	task_light.light_specular = .44
	if not grain:
		var noise = FastNoiseLite.new()
		noise.frequency = .034
		noise.fractal_octaves = 5
		noise.fractal_gain = .59
		noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		grain = ImageTexture.create_from_image(noise.get_seamless_image(256, 256))
	make_chips()
	set_stage(s.stage)
	intro = 2.35 if first and not reduced else 0.
	update(0.)


func set_stage(id):
	if is_instance_valid(pit):
		pit.hide()
		pit.queue_free()
		rock.hide()
		rock.queue_free()
	stage = id
	pit = preload("res://scripts/pit.gd").new()
	add_child(pit)
	pit.build(id)
	rock = load("res://assets/quarry/ore%02d.glb" % id).instantiate()
	add_child(rock)
	rock.position.y = .263
	rock.rotation.y = .18 * sin(s.mine.breaks * 2.7)
	ore = rock.find_child("Outcrop", true, false)
	shards = rock.find_child("Fracture", true, false)
	flight = -1.
	shards.hide()
	shards.extra_cull_margin = 6.
	mat = ShaderMaterial.new()
	mat.shader = preload("res://assets/quarry/stone.gdshader")
	mat.set_shader_parameter("grain", grain)
	mat.set_shader_parameter("fissures", preload("res://assets/quarry/crack.svg"))
	mat.set_shader_parameter("metal", Color(VEIN[id - 1]))
	mat.set_shader_parameter("seam", WIDTH[id - 1])
	mat.set_shader_parameter("carbon", float(stage == 2))
	mat.set_shader_parameter("gold", float(stage == 10))
	ore.material_override = mat
	shatter_mat = mat.duplicate()
	shards.material_override = shatter_mat
	shards.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	light_color = Color(VEIN[id - 1])
	kick = 0.
	split = 0.
	scars()
	update(0.)


func scars():
	var d = s.mine.damage / Mine.cap(stage)
	mat.set_shader_parameter("level", .0 if d <= 0 or s.mine.get("clean", false) else .19 + .81 * d)
	var first = s.mine.get("origin", [0., 0.])
	mat.set_shader_parameter("origin", Vector2(first[0], first[1]))
	var last = s.mine.get("dent", [0., 0.])
	mat.set_shader_parameter("strike", Vector2(last[0], last[1]))


func make_chips():
	var m = SphereMesh.new()
	m.radial_segments = 5
	m.rings = 2
	m.height = .88
	m.radius = .42
	var spark = StandardMaterial3D.new()
	spark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark.albedo_color = Color("ffcc59")
	var dust = StandardMaterial3D.new()
	dust.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dust.albedo_color = Color(.94, .77, .56, .14)
	var cloud = SphereMesh.new()
	cloud.radial_segments = 7
	cloud.rings = 4
	cloud.radius = .5
	cloud.height = 1.
	var stone = StandardMaterial3D.new()
	for j in 52:
		var n = MeshInstance3D.new()
		n.mesh = cloud if j >= 44 else m
		n.material_override = dust if j >= 44 else spark if j >= 36 else stone
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
		n.hide()
		chips.append(
			{
				"node": n,
				"vel": Vector3.ZERO,
				"ttl": 0.,
				"size": .1,
				"dust": j >= 44,
				"spin": randf_range(-10, 10)
			}
		)


func contact(pixel):
	var mid = cam.unproject_position(Vector3(0, 2.32, 0))
	var scale = cam.size / get_viewport().get_visible_rect().size.y
	return (pixel - mid) * Vector2(scale, -scale)


func strike(p, broken):
	if intro > 0:
		intro = 0.
	kick = 1.
	var uv = p.limit_length(2.27)
	if broken:
		s.mine.erase("origin")
		s.mine.erase("dent")
		s.mine.clean = true
	else:
		s.mine.erase("clean")
		s.mine.dent = [uv.x, uv.y]
	if not broken and not s.mine.has("origin"):
		s.mine.origin = [uv.x * .52, uv.y * .52]
	scars()
	if broken:
		if not reduced:
			flight = 0.
			shatter_mat.set_shader_parameter("flight", flight)
			shatter_mat.set_shader_parameter("night", phase)
			shards.show()
		split = 1.
		var old = rock.rotation.y
		rock.rotation.y = .18 * sin(s.mine.breaks * 2.7)
		shards.rotation.y = old - rock.rotation.y
	elif split > 0:
		# Give the next strike a full target immediately.
		split = 0.
		if flight >= 0:
			flight = maxf(flight, .145)
	if reduced:
		return
	chips[0].node.material_override.albedo_color = light_color.darkened(.49)
	var count = (32 if quality else 18) if broken else (4 if quality else 2)
	var sparks = stage >= 3
	for j in count + (6 if sparks else 0) + (5 if broken else 1):
		var smoke = j >= count + (6 if sparks else 0)
		var idx = (44 + (turn + j) % 8) if smoke else ((36 + turn % 8) if j >= count else turn % 36)
		turn += 1
		var c = chips[idx]
		var a = randf_range(0, TAU)
		var point = Vector3(uv.x, 2.32 + uv.y + 1., 2.)
		if broken:
			point = Vector3(cos(a) * 1.46, randf_range(1., 3.86), sin(a) * 1.3)
		c.node.position = point
		var speed = randf_range(3., 7.) if broken else randf_range(1.7, 3.8)
		c.vel = Vector3(cos(a) * speed, randf_range(1., 6.), sin(a) * speed + 1.5)
		c.ttl = randf_range(.68, 1.15) if broken else .54
		c.size = randf_range(.15, .46) if broken else randf_range(.09, .24)
		if j >= count:
			c.size = 1.5 if smoke else .055
			c.ttl = .48 if smoke else .24
			c.vel *= .41 if smoke else 1.87
		c.node.scale = Vector3.ONE * c.size
		c.node.show()


func update(dt):
	var clock = s.mine
	var d = clock.dusk
	var night = (
		clampf(-cos(clock.time * TAU / 1800.) * 1.72 + .05, 0., 1.) if not d else float(d == 3)
	)
	var dusk = 1. - absf(cos(clock.time * TAU / 1800.)) if not d else float(d == 2)
	phase = night
	var sky = Color("8bcced").lerp(Color("fda36b"), dusk * dusk).lerp(Color("162544"), night)
	env.background_color = sky
	env.fog_light_color = Color("bcd6e1").lerp(Color("ddafa0"), dusk).lerp(Color("5576aa"), night)
	task_light.light_energy = .94 + 1.6 * night + .5 * dusk
	env.fog_light_energy = .94
	env.ambient_light_color = Color("dbdeff").lerp(Color("acc9ff"), night)
	env.ambient_light_energy = .46 + .036 * night
	sun.light_color = Color("fff2d6").lerp(Color("ffc99e"), dusk).lerp(Color("8badff"), night)
	sun.light_energy = .79 - night * .31
	mat.set_shader_parameter("night", night)
	pit.animate(clock.time, night)
	intro = maxf(0., intro - dt)
	var w = smoothstep(.0, 2.35, intro)
	var ratio = get_viewport().get_visible_rect().size.aspect()
	cam.size = clampf(9.81 / ratio, 18.3, 25.8) + w * 10.
	var focus = Vector3(-3.7 * w, 3.15 + w * 1.8 + smoothstep(5., 15., stage) * .72, -7 * w)
	cam.position = focus + Vector3(8 * w, 8.5 + 6 * w, 22.)
	cam.look_at(focus)
	kick = maxf(0., kick - dt * 7.)
	split = maxf(0., split - dt * 4.7)
	var emerge = smoothstep(.22, 1., 1. - split) if not reduced else 1. - .045 * split
	ore.scale = Vector3.ONE * maxf(.001, emerge) * (1. - (.012 if reduced else .045) * kick)
	if flight >= 0.:
		flight += dt
		if flight >= .34 or reduced:
			flight = -1.
			shards.hide()
		else:
			shatter_mat.set_shader_parameter("flight", flight)
	mat.set_shader_parameter(
		"pulse", 0. if s.mine.get("clean", false) else kick * (.24 if reduced else 1.)
	)
	for c in chips:
		if c.ttl <= 0:
			continue
		var n = c.node
		c.ttl -= dt
		if c.ttl <= 0:
			n.hide()
			continue
		if not c.dust:
			c.vel.y -= 22 * dt
		n.position += c.vel * dt
		if n.position.y < .24 and c.vel.y < 0:
			n.position.y = .24
			c.vel.y *= -.31
			c.vel *= .77
		n.rotation += Vector3(c.spin, 2., 4.) * dt
		n.scale = (
			Vector3(1., .79, 1.31)
			* c.size
			* minf(1., c.ttl * 5.)
			* (1. - c.ttl * 1.94 if c.dust else 1.)
		)


func set_quality(tier):
	quality = tier
	sun.shadow_enabled = tier > 0
