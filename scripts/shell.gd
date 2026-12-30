extends Node3D
signal cracked
signal revealed
var has_cracked = false
var has_revealed = false
# Profile of revolution with a shared broken rim for both shell fragments.
const PALETTE = ["fff1d2", "22985c", "ffad17", "41bfff", "6136bb", "1c2358"]
const TRIM = ["cf8952", "b9fb67", "fff395", "baffff", "ffce58", "ffc648"]
var parts = []
var elapsed = 0.
var splitting = false
var k
var pet
var shine
var premium = false
var cracks = []
var preview = false
var materials = {}


func mat(c):
	if materials.has(c):
		return materials[c]
	var m = StandardMaterial3D.new()
	m.albedo_color = Color(c)
	m.roughness = .42 if k in [0, 1] else .24
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if k >= 2:
		m.metallic = .23
		m.emission_enabled = true
		m.emission = Color(c) * (.25 if k == 3 else .11)
	materials[c] = m
	return m


func mesh(node, geo, c, pos):
	var instance = MeshInstance3D.new()
	node.add_child(instance)
	instance.position = pos
	instance.mesh = geo
	instance.material_override = mat(c)
	return instance


var bead = {}


func gem(node, v, extent, c, flat = false):
	if not bead.has(flat):
		var primitive = SphereMesh.new()
		primitive.radial_segments = 5 if flat else 12
		primitive.rings = 2 if flat else 6
		bead[flat] = primitive
	var sphere = bead[flat]
	var m = mesh(node, sphere, c, v)
	m.scale = extent * 2
	return m


func point(theta, y):
	var radius = .83 * sqrt(maxf(0, 1 - y * y)) * (1 - .18 * y)
	return Vector3(sin(theta) * radius, y, cos(theta) * radius)


# Bake the jagged seam and the thinner forks into one emissive surface per half.
func fissures(part, sign_y, segments):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in segments:
		var az = TAU * i / segments
		var lip = .11 if i % 2 else -.05
		var opposite = -.05 if i % 2 else .11
		stroke(st, Vector2(az, lip), Vector2(az + TAU / segments, opposite), .021)
		if i % 4 == 0:
			var start = Vector2(az, lip)
			var elbow = start + Vector2(.11, .18 * sign_y)
			var end = elbow + Vector2(-.07, .15 * sign_y)
			stroke(st, start, elbow, .019)
			stroke(st, elbow, end, .013)
			stroke(st, elbow, elbow + Vector2(.16, .05 * sign_y), .011)
			stroke(st, end, end + Vector2(.14, .14 * sign_y), .008)
	var seam = mesh(part, st.commit(), "fff1aa", Vector3.ZERO)
	seam.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	seam.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	seam.hide()
	cracks.append(seam)


func stroke(st, a, b, width):
	var side = (b - a).orthogonal().normalized() * width
	for q in [a - side, a + side, b + side, a - side, b + side, b - side]:
		st.add_vertex(point(q.x, q.y) * 1.012)


func setup(index):
	k = index
	var segments = 16 if k == 3 else 40
	for sign_y in [-1, 1]:
		var part = Node3D.new()
		add_child(part)
		parts.append(part)
		var st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in segments:
			var edge = []
			for a in [j, j + 1]:
				var theta = TAU * a / segments
				var lip = .11 if a % 2 else -.05
				var line = []
				for b in 13:
					line.append(point(theta, lerpf(lip, sign_y, sin(PI * .5 * b / 12))))
				edge.append(line)
			for b in 12:
				for q in [[0, b], [1, b + 1], [1, b], [0, b], [0, b + 1], [1, b + 1]]:
					var v = edge[1 - q[0] if sign_y < 0 else q[0]][q[1]]
					st.set_normal((v * Vector3(1, .73, 1) + Vector3(0, .12, 0)).normalized())
					if k == 3:
						st.set_color(Color.WHITE * (1. - .085 * ((j + b) % 3)))
					st.add_vertex(v)
		fissures(part, sign_y, segments)
		var skin = mesh(part, st.commit(), PALETTE[k], Vector3.ZERO)
		if k == 3:
			skin.material_override.vertex_color_use_as_albedo = true
		for i in 10:
			var a = TAU * i / 10 + .25 * sign_y
			var pt = point(a, sign_y * (.38 + .14 * (i % 2)))
			if k == 0:
				gem(part, pt, Vector3.ONE * (.07 + .032 * (i % 3)), TRIM[k])
			elif k == 1:
				var leaf = gem(part, pt, Vector3(.12, .25, .041), TRIM[k] if i % 2 else "6ad464")
				leaf.rotation = Vector3(-.32 * sign_y, a, .53 * sign_y)
			else:
				var jewel = gem(
					part,
					pt,
					Vector3(.11, .18, .09),
					TRIM[k] if k < 5 else ["e24294", "68fffa", "aa79ff"][i % 3],
					true
				)
				jewel.rotation.y = a
		if k >= 2:
			var ring = TorusMesh.new()
			var r = point(0, sign_y * .183).z
			ring.inner_radius = r - .044
			ring.outer_radius = r + .045
			ring.rings = 36
			ring.ring_segments = 7
			mesh(part, ring, TRIM[k], Vector3(0, sign_y * .183, 0))
	if k >= 4:
		for i in 9:
			var a = i * TAU / 9
			var cone = CylinderMesh.new()
			cone.top_radius = 0
			cone.bottom_radius = .177
			cone.height = .465
			cone.radial_segments = 6
			mesh(parts[1], cone, TRIM[k], Vector3(sin(a) * .37, .966, cos(a) * .37))
			gem(parts[1], Vector3(sin(a) * .37, 1.18, cos(a) * .37), Vector3.ONE * .064, "ff578e")
	shine = gem(self, Vector3.ZERO, Vector3.ONE * .08, "fffad7")
	shine.material_override.emission_enabled = true
	shine.material_override.emission = Color("fff3ae")


# Visible mesh bounds sampled offline, including tail sweep. Avoid GPU
# readbacks while opening an egg. x = ortho size, y = camera lift.
const FIT = [
	Vector2(1.88677, -0.04613),
	Vector2(1.59463, -0.20299),
	Vector2(0.94947, -0.43828),
	Vector2(1.83808, -0.07382),
	Vector2(2.27630, 0.09227),
	Vector2(1.85026, -0.08766),
	Vector2(2.03285, 0.00000),
	Vector2(2.10588, 0.03691),
	Vector2(0.82775, -0.46596),
	Vector2(1.44856, -0.22145),
	Vector2(1.14343, -0.48903),
	Vector2(2.20326, 0.05536),
	Vector2(1.95981, -0.00923),
	Vector2(2.09371, 0.02307),
	Vector2(1.88677, -0.09227),
	Vector2(1.31692, -0.31833),
	Vector2(1.31692, -0.28142),
	Vector2(2.59279, 0.21222),
	Vector2(2.42237, 0.16608),
	Vector2(1.87460, -0.05998),
	Vector2(2.27630, 0.08304),
	Vector2(2.82407, 0.29988),
	Vector2(2.10588, 0.01845),
	Vector2(2.58062, 0.20761),
	Vector2(2.14240, 0.05075),
	Vector2(2.60497, 0.21683),
	Vector2(2.26413, 0.06920),
	Vector2(1.77722, -0.09688),
	Vector2(1.95981, -0.01845),
	Vector2(1.87460, -0.06920),
	Vector2(1.94, .08),
]
var lens
var base_camera
var framing

var pending = -1
var probe


func hatch(id, trace = null):
	probe = trace
	lens = get_viewport().get_camera_3d()
	base_camera = lens.position
	framing = FIT[id]
	splitting = true
	premium = preload("res://scripts/catalog.gd").RARITY[id] >= 4
	elapsed = 0
	pending = id


func load_pet():
	var start = Time.get_ticks_usec()
	var id = pending
	pending = -1
	pet = preload("res://scripts/animal.gd").new()
	add_child(pet)
	pet.setup(id, pet.material(), 0, true)
	pet.hide()
	if probe:
		probe.record("pet + material", (Time.get_ticks_usec() - start) * .001)
		probe.mark("pet loaded")


func _process(dt):
	elapsed += dt
	if not splitting:
		rotation.y = elapsed * .49
		position.y = .05 * sin(elapsed * 2)
		return
	# Do not block confirmation on model import. Warm it during the rock.
	if pending >= 0 and elapsed >= .19:
		load_pet()
	if elapsed >= .64 and not has_cracked:
		has_cracked = true
		cracked.emit()
	var f = smoothstep(.86, 1.53, elapsed)
	if parts[0].visible:
		rotation.z = .18 * sin(elapsed * 29) * smoothstep(.15, .83, elapsed) * (1 - f)
		position.y = -.44 + .44 * smoothstep(0, .34, elapsed)
		for c in cracks:
			c.visible = elapsed > .49 + .12 * cracks.find(c)
		shine.scale = (
			Vector3.ONE * (.02 + (.65 if premium else .44) * smoothstep(.64, 1., elapsed) * (1 - f))
		)
		for j in 2:
			var dir = j * 2 - 1
			parts[j].position = Vector3(dir * f * 1.65, dir * f * 1.23, 0)
			parts[j].rotation.z = -f * dir * 1.07
			parts[j].scale = Vector3.ONE * maxf(.001, 1 - f * .998)
		var zoom = smoothstep(.22, 1., f)
		lens.size = lerpf(3.24, framing.x, zoom)
		lens.position = base_camera + lens.basis.y * framing.y * zoom
		if f >= 1.:
			parts[0].hide()
			parts[1].hide()
			shine.hide()
	if f > .08:
		pet.show()
		pet.clock += dt
		pet.play = 1.
		# The idle shell may have turned for minutes before a purchase.
		var sweep = .12 if pet.id in [10, 16, 29] else .24
		pet.rotation.y = sweep * sin(elapsed * 3.) - rotation.y
		pet.position.y = -.65 + .085 * sin(f * PI)
		pet.scale = Vector3.ONE * (f * (1 + .17 * sin(PI * f)))
		pet.pose()
		if elapsed >= 1.61 and not has_revealed:
			has_revealed = true
			revealed.emit()
