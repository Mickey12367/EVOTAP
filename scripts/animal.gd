extends Node3D
const C = preload("res://scripts/catalog.gd")
enum { IDLE, WALK, SIT, LIE_DOWN, REST, SLEEP, LOOK_AROUND, GROOM, PLAY, INTERACT, ARRIVE }
const DUR = [
	[3, 10], [3, 12], [5, 20], [1, 1.35], [10, 30], [20, 60], [3, 6], [3, 7], [3, 6], [3, 6], [2, 9]
]
static var compare_rc4 = false
const SCULPTS = [0, 3, 4, 7, 11, 12, 24]
var rig_id
var id
var sk
var bone = {}
var state = IDLE
var remain = 0.
var clock = 0.
var step_phase = 0.
var speed = 0.
var radius
var aim = Vector2.ZERO
var rest = 0.
var sit = 0.
var groom = 0.
var play = 0.
var stride = 0.
var pose_delta = 0.
var body_origin
var shadow
var rng = RandomNumberGenerator.new()
var rich = false
var facing = 0.
var planted = {}
var turn = 0.
var ground_y = 0.


static func material():
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/coat.gdshader")
	mat.set_shader_parameter("fibres", preload("res://assets/fibres.png"))
	mat.set_shader_parameter("roughness_map", preload("res://assets/coat_roughness.png"))
	mat.set_shader_parameter("normal_tex", preload("res://assets/fur_normal.png"))
	return mat


func setup(species, mat, index = 0, detail = false):
	id = species
	rig_id = C.RIG[id]
	rng.seed = randi() + index * 123
	clock = rng.randf_range(0, 6)
	remain = rng.randf_range(3., 9.)
	var directory = "res://assets/rc4/" if compare_rc4 and id in SCULPTS else "res://assets/"
	var model = load(directory + C.MESH[id] + ("_detail" if detail else "") + ".glb").instantiate()
	add_child(model)
	sk = model.find_children("*", "Skeleton3D", true, false)[0]
	var mesh = model.find_children("*", "MeshInstance3D", true, false)[0]
	if id == C.BAO:
		var hood = ShaderMaterial.new()
		hood.shader = preload("res://assets/shaders/expedition.gdshader")
		hood.set_shader_parameter("coat", mesh.mesh.surface_get_material(0).albedo_texture)
		mesh.material_override = hood
	else:
		mesh.material_override = mat
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in sk.get_bone_count():
		bone[sk.get_bone_name(i)] = i
	body_origin = sk.get_bone_rest(bone.Body).origin


func point():
	return Vector2(position.x, position.z)


func allowed(p):
	if rich:
		if C.RADIUS[id] >= 1.1 and absf(p.x) < 1.9 and p.y < .56:
			return false
		return p.length() <= 4.36 - radius and p.y >= -.36
	if p.y > 3.013 - radius and absf(p.x) > 3.14 - radius:
		return false
	return absf(p.x) <= 4.43 - radius and p.y >= -1.42 + radius and p.y < 4.53 - radius


# Orthographic pitch is 0.306 radians. Include the raised body above each
# footprint, allowing more depth separation when viewed almost head-on.
func projected(p):
	return Vector2(p.x, p.y * .301)


func overlap(p, other, gap):
	var r = radius + other.radius + gap
	if p.distance_squared_to(other.point()) < r * r:
		return true
	var v = projected(p - other.point())
	return Vector2(v.x * .79, v.y).length_squared() < pow(.49 * r, 2)


func clear_at(p, team, gap = 0.):
	if not allowed(p):
		return false
	for other in team:
		if other != self and overlap(p, other, gap):
			return false
	return true


func route(team):
	var best = -1.
	var dense = rich and team.size() == 5
	for trial in 42 if dense else 18:
		var target = Vector2(rng.randf_range(-3.9, 3.9), rng.randf_range(-.34, 3.86))
		if dense and trial >= 12:
			target = point() + Vector2.from_angle(trial * 2.4) * rng.randf_range(.43, 1.18)
		var distance = point().distance_to(target)
		if (
			distance < (.41 if dense else .88)
			or distance > remain * C.SPEED[id]
			or not clear_at(target, team, .085)
		):
			continue
		var ok = true
		for other in team:
			if other == self:
				continue
			var nearest = Geometry2D.get_closest_point_to_segment(other.point(), point(), target)
			var screen = Geometry2D.get_closest_point_to_segment(
				projected(other.point()), projected(point()), projected(target)
			)
			if (
				other.point().distance_to(nearest) < radius + other.radius + .018
				or screen.distance_to(projected(other.point())) < .49 * (radius + other.radius)
			):
				ok = false
		if ok and distance > best:
			aim = target
			best = distance
	return best > 0.


func enter(next, team):
	state = next
	remain = rng.randf_range(DUR[next][0], DUR[next][1])
	speed = 0.
	if next == WALK or next == PLAY:
		if not route(team):
			state = LOOK_AROUND
	if next == INTERACT:
		var closest = 10.
		for other in team:
			var d = point().distance_to(other.point())
			if other != self and d < closest:
				closest = d
				aim = other.point()
		if closest >= 10.:
			state = LOOK_AROUND


func choose(team):
	if state == LIE_DOWN:
		enter(SLEEP if rng.randf() < .35 else REST, team)
	elif state in [REST, SLEEP, ARRIVE]:
		enter(LOOK_AROUND, team)
	elif state == WALK:
		enter([GROOM, LOOK_AROUND, IDLE, INTERACT, SIT][rng.randi_range(0, 4)], team)
	else:
		enter(
			[WALK, SIT, WALK, PLAY, GROOM, LIE_DOWN, LOOK_AROUND, WALK, INTERACT, IDLE][
				rng.randi_range(0, 9)
			],
			team
		)


func cycle_distance():
	if id == C.BAO:
		return .54
	if id in [15, 16]:
		return .60 if id == 15 else .64
	if id in [5, 22]:
		return 1.05
	return [.82, .645, .325, .78, 1.16][rig_id]


# First adoption only. A straight walk tangent to a quarter circle lets
# the cat turn towards the camera while keeping the same ground speed.
const ENTRY_RADIUS = 1.40
const TANGENT_X = -2.72
var approach = 0.


func begin_arrival(half_view):
	state = ARRIVE
	position = Vector3(-half_view - radius - .18, ground_y, get_parent().ENTRY_Z)
	rotation.y = PI * .5
	approach = TANGENT_X - position.x + ENTRY_RADIUS * PI * .5


func arrive(dt, team):
	speed = move_toward(speed, minf(C.SPEED[id] * 1.78, sqrt(approach * 3.)), dt * 1.95)
	var ds = minf(approach, speed * dt)
	approach -= ds
	var arc = ENTRY_RADIUS * PI * .5
	rotation.y = minf(PI * .5, approach / ENTRY_RADIUS)
	position.x = TANGENT_X - maxf(0., approach - arc) + ENTRY_RADIUS * cos(rotation.y)
	position.z = get_parent().ENTRY_Z + ENTRY_RADIUS * (1. - sin(rotation.y))
	step_phase += ds / (scale.x * cycle_distance())
	if approach <= .00001:
		enter(LOOK_AROUND, team)
	return ds


func advance(dt, team, tier):
	remain -= dt
	clock += dt
	if remain <= 0 and state != ARRIVE:
		choose(team)
	var walking = state in [WALK, PLAY]
	var diff = aim - point()
	var yaw = rotation.y
	if walking or state == INTERACT:
		facing = atan2(diff.x, diff.y)
		rotation.y = rotate_toward(rotation.y, facing, dt * (3.25 if rig_id == 2 else 2.27))
	turn = angle_difference(yaw, rotation.y)
	if absf(turn) > .0001:
		# Long torsos and short legs need a smaller turning arc per contact.
		var cadence = [1.32, 2.03, 1.42, 1.23, 1.23][rig_id]
		step_phase += absf(turn) * (2.12 if id == 16 else cadence)
	var ds = 0.
	if state == ARRIVE:
		ds = arrive(dt, team)
	elif walking and absf(angle_difference(rotation.y, facing)) < .09:
		var cap = C.SPEED[id] * (1.78 if state == PLAY else 1.)
		speed = move_toward(speed, minf(cap, sqrt(diff.length() * 3.)), dt * 1.95)
		ds = minf(diff.length(), speed * dt)
		var next = point() + diff.normalized() * ds
		if clear_at(next, team):
			position.x = next.x
			position.z = next.y
			step_phase += ds / (scale.x * cycle_distance())
			if diff.length() < .046:
				enter(LOOK_AROUND, team)
		else:
			ds = 0.
			enter(IDLE, team)
	stride = move_toward(stride, float(ds > 0 or absf(turn) > .0001), dt * 7.)
	rest = move_toward(rest, float(state in [LIE_DOWN, REST, SLEEP]), dt * .994)
	sit = move_toward(sit, float(state == SIT), dt * 1.4)
	groom = move_toward(groom, float(state == GROOM), dt * 1.8)
	play = move_toward(play, float(state == PLAY), dt * 2.)
	position.y = ground_y
	if shadow:
		shadow.position = Vector3(position.x, position.y + .01, position.z)
		shadow.rotation.y = rotation.y
	if id == 6:
		position.y += .143 * stride * absf(sin(step_phase * PI * .5))
	if id == 9:
		position.y += stride * (.29 + .048 * sin(clock * 9.))
	pose_delta += dt
	if ds > 0 or absf(turn) > .0001 or pose_delta >= [.087, .049, .016][tier]:
		pose_delta = 0.
		pose()


func bend(key, x, y = 0., z = 0.):
	sk.set_bone_pose_rotation(bone[key], Quaternion.from_euler(Vector3(x, y, z)))


func traveller():
	var phase = TAU * step_phase
	bend(
		"Cloak",
		.021 * sin(clock * 2.2) + .052 * stride * absf(sin(phase)),
		.062 * stride * sin(phase)
	)
	var rise = .008 * sin(clock * 2.2) + .013 * stride * absf(sin(phase)) - .038 * (sit + rest)
	sk.set_bone_pose_position(bone.Head, sk.get_bone_rest(bone.Head).origin + Vector3(0, rise, 0))
	bend(
		"Head",
		.07 * sin(clock * 1.6) + .19 * rest - .14 * play,
		(.113 + .13 * float(state == LOOK_AROUND)) * sin(clock * 1.31),
		.065 * sin(clock * 1.14)
	)
	for side in ["L", "R"]:
		var theta = phase + (0. if side == "L" else PI)
		var walk = stride * cos(theta)
		var lift = stride * maxf(0., -sin(theta))
		var leg = bone["Leg" + side]
		var ankle = bone["Foot" + side]
		var at = sk.get_bone_rest(leg).origin
		var foot = sk.get_bone_rest(ankle).origin
		var angle = -.26 * walk
		var step = 1. if speed > 0. and state in [WALK, PLAY, ARRIVE] else stride
		var reach = .135 * step * (1. - 2. * acos(clampf(cos(theta), -1., 1.)) / PI)
		var delta = Vector3(0, .075 * lift, reach)
		if absf(turn) > .0001:
			delta.z *= .18
		if sin(theta) >= 0. and stride > .15:
			if not planted.has(ankle):
				planted[ankle] = transform * (body_origin + at + foot + delta)
			delta = (
				(transform.affine_inverse() * planted[ankle] - body_origin - at - foot)
				. limit_length(.16)
			)
		else:
			planted.erase(ankle)
		bend("Leg" + side, angle)
		sk.set_bone_pose_position(ankle, Basis(Vector3.RIGHT, -angle) * (foot + delta * .86))
		bend("Foot" + side, -angle + .1 * lift)
		bend("Arm" + side, .127 * walk + .037 * sin(clock * 2.2) + .11 * groom, .08 * play)
		sk.set_bone_pose_position(leg, at + delta * .14)


func pose():
	if id == C.BAO:
		traveller()
		return
	if id == 9:
		var flap = stride * sin(step_phase * TAU)
		bend("Head", .05 * sin(clock * 3.), .31 * sin(clock * 1.65), .11 * sin(clock * 4.))
		bend("Tail0", .17 * stride + .064 * sin(clock * 2.))
		for k in ["L", "R"]:
			bend("Wing" + k, 0., 0., stride * (1.17 + .77 * flap) * (-1 if k == "L" else 1))
			bend("Hind" + k, -stride * .76)
		return
	var dog = rig_id in [1, 4]
	var ham = rig_id == 2
	var pulse = sin(clock * (6.9 if ham else 3.8))
	var breathe = sin(clock * (4.8 if ham else 2.15))
	var sleep = state == SLEEP
	var glance = sin(clock * 1.708) * (.63 if state == LOOK_AROUND else .15)
	var sniff = (.27 + .14 * pulse) if dog and state == WALK else 0.
	if id == 25:
		sniff -= .38 * maxf(0., sin(clock * .57)) ** 4
	if id == 22:
		glance += .32 * sin(clock * 2.7)
	var tuck = (.31 if ham else .54) * rest
	var reach = groom * (.688 + .19 * pulse)
	var rear = play * .05 if not ham else groom * .61
	var crouch = body_origin.y * (tuck + sit * .233)
	sk.set_bone_pose_position(
		bone.Body,
		(
			body_origin
			+ Vector3(0, .01 * breathe - crouch + .013 * stride * sin(4 * PI * step_phase), 0)
		)
	)
	bend("Body", -.315 * sit - rear, .21 * rest, .038 * stride * sin(TAU * step_phase))
	bend(
		"Chest",
		(
			-.046 * breathe
			- .12 * sit
			+ (.28 * maxf(0, sin(clock * 1.6)) * groom if not dog and not ham else 0.)
		),
		.36 * rest
	)
	bend(
		"Head",
		.137 + .177 * sit + sniff + .13 * breathe + .194 * rest + reach * .46 + rear * .82,
		glance - .28 * groom + .57 * rest,
		.14 * pulse * groom + .048 * breathe
	)
	var blink = sleep or sin(clock * 1.73) > .996
	for side in ["L", "R"]:
		var sign_side = 1. if side == "R" else -1.
		sk.set_bone_pose_scale(bone["Eye" + side], Vector3(1, .085 if blink else 1., 1.))
		bend(
			"Ear" + side,
			.134 * maxf(0., sin(clock * 4.3 + sign_side)) ** 8,
			.094 * breathe * sign_side
		)
		for prefix in ["Fore", "Hind"]:
			var front = prefix == "Fore"
			var limb = prefix + side
			var phase = fposmod(
				(
					step_phase
					+ (.5 if side == "L" else 0.)
					+ (0. if front else [.19, .32, .44, .21, .255][rig_id])
				),
				1.
			)
			# Half-cycle on the ground, half returning. Match the planted paw to travel.
			if id == 6:
				phase = fposmod(step_phase * 0.5 + (0. if front else .215), 1.)
			var swing = (phase * 2. - .5) if phase < .5 else (.5 - smoothstep(.5, 1., phase))
			var lift = sin(maxf(0., phase - .5) * TAU) * stride
			if id == 19 and front:
				reach += groom * .22 * sin(clock * 11)
			var reach_lift = reach if (ham and front or side == "L" and front != dog) else 0.
			var fold = rest * .98 + (.93 if not front else -.18) * sit + lift * .43
			var theta = swing * stride * cycle_distance() * .5 / body_origin.y
			var bend_upper = theta * (.23 if absf(turn) > .0001 else 1.) - fold - .96 * reach_lift
			bend(limb, bend_upper, 0., sign_side * .12 * rest)
			bend("Shin" + limb, fold * 1.78 - .907 * reach_lift)
			bend("Foot" + limb, -bend_upper - fold * 1.78)
			var foot = bone["Foot" + limb]
			var origin = sk.get_bone_rest(foot).origin
			sk.set_bone_pose_position(foot, origin)
			# A hopping rabbit has no planted foot during the airborne arc.
			var airborne = id == 6 and position.y > ground_y + .022
			if not airborne and phase < .5 and stride > .15 and groom + rest + sit < .03:
				var shin = sk.get_bone_global_pose(bone["Shin" + limb])
				if not planted.has(foot):
					var pos = shin * origin
					pos.y = sk.get_bone_global_rest(foot).origin.y
					planted[foot] = transform * pos
				var wanted = shin.affine_inverse() * (transform.affine_inverse() * planted[foot])
				sk.set_bone_pose_position(
					foot, origin + (wanted - origin).limit_length(body_origin.y * .37)
				)
			else:
				planted.erase(foot)
	var wag = sin(clock * (5.6 if dog else 1.64)) * (.103 if sleep else .29 if dog else .157)
	for i in 4:
		bend("Tail" + str(i), .064 * sin(clock + i * .44), .17 + wag + .295 * rest)
	if dog and bone.has("Tongue"):
		sk.set_bone_pose_scale(bone.Tongue, Vector3(1, .61 + .39 * pulse, 1))
	if ham:
		sk.set_bone_pose_scale(bone.Nose, Vector3.ONE * (1. + .118 * sin(clock * 15.)))
		sk.set_bone_pose_scale(bone.Seed, Vector3.ONE * maxf(.001, groom))
