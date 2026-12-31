extends RefCounted
# Build a single vertex-coloured mesh per facade. Front faces positive Z.
const C = preload("res://scripts/catalog.gd")
const B = preload("res://scripts/enterprise.gd")
const TRIM = "fff0cf"
const WOOD = "824334"
const DARK = "253756"
const LIGHT = "ffca57"
const COLORS = [
	"147366",
	"e97539",
	"168ed6",
	"cb4457",
	"892e52",
	"478b43",
	"2267a3",
	"704da5",
	"176876",
	"284886"
]
const SIGNS = [
	"CAFE", "BREAD", "WASH", "SHOP", "BISTRO", "MARKET", "HOTEL", "MALL", "BANK", "EVOTAP"
]
static var cache = {}
static var paint = StandardMaterial3D.new()
var st = SurfaceTool.new()
var cube = BoxMesh.new()
var round_part = CylinderMesh.new()
var crown = SphereMesh.new()


func piece(x, y, z, w, h, d, c, shape = 0, tilt = 0.):
	var a = [cube, round_part, crown][shape].get_mesh_arrays()
	var basis = Basis(Vector3.BACK, tilt)
	for i in a[Mesh.ARRAY_INDEX]:
		st.set_color(Color(c))
		st.set_normal(basis * a[Mesh.ARRAY_NORMAL][i])
		st.add_vertex(Vector3(x, y, z) + basis * (a[Mesh.ARRAY_VERTEX][i] * Vector3(w, h, d)))


func hedge(x, z):
	piece(x, .26, z, .29, .32, .29, WOOD, 1)
	for i in 3:
		piece(
			x + .08 * (i - 1),
			.5 + .09 * (i % 2),
			z,
			.27,
			.39,
			.3,
			["418457", "8bb54f", "56a75c"][i],
			2
		)


func facade(i, t):
	var accent = COLORS[i]
	var w = [2.4, 3.15, 3.9][t]
	var floors = [1, 1, 1, 1, 1, 1, 2, 1, 1, 2][i] + t * [0, 0, 0, 0, 1, 0, 2, 1, 1, 2][i]
	var h = 1.91 + (floors - 1) * .86
	piece(0, .07, 0, w + .54, .14, 2.4, "c2b9ae")
	piece(0, .15, .87, w + .23, .12, .58, "ede0c9")
	piece(0, h * .5, 0, w, h, 1.52, TRIM if i < 6 or i == 8 else DARK)
	for j in floors:
		var y = .85 if j == 0 else 1.59 + j * .86
		var panes = 3 + t if i != 2 else mini(t + 1, 2)
		for p in panes:
			var width = (w - .18) / panes
			var x = (p - (panes - 1) * .5) * width
			var door = j == 0 and p == 0
			var height = .62 if j else (1.38 if door or i == 2 else 1.)
			piece(x, y, .779, width - .055, height, .07, DARK)
			piece(
				x,
				y,
				.82,
				width - .15,
				height - .09,
				.02,
				"244465" if i == 2 else ("ffcc79" if (p + j) % 3 == 1 and i != 9 else "569ebe")
			)
			piece(x, y + height * .31, .84, width - .15, .065, .016, "acd6db")
			if door and i != 2:
				piece(x + width * .24, .78, .85, .042, .25, .056, TRIM)
			if i == 2:
				for side in [-1, 1]:
					piece(x + side * width * .32, .8, .91, .2, 1.15, .22, "55d9e8", 1)
		for side in [-1, 1]:
			for k in 2:
				piece(side * (w * .5 + .02), y, k * .63 - .32, .06, .55, .44, "477899")
		if j:
			piece(0, y + .38, 0, w + .1, .085, 1.67, TRIM)
	piece(0, h + .04, 0, w + .22, .15, 1.8, accent)
	piece(0, h + .136, 0, w + .25, .055, 1.82, TRIM)
	if t and i in [0, 1, 3]:
		for side in [-1, 1]:
			piece(side * w * .25, h + .38, 0, w * .55, .115, 1.96, accent, 0, -side * .29)
		if i == 1:
			piece(.62, .67, 1., .81, .94, .46, WOOD, 2)
			piece(.62, .66, 1.16, .52, .56, .27, DARK, 2)
			piece(.62, .58, 1.26, .34, .21, .17, LIGHT, 2)
	if t == 2 and i in [2, 3, 5]:
		piece(0, h + .5, -.05, w * .93, .76, 1.32, accent)
		for j in 7:
			piece((j - 3) * .49, h + .53, .63, .44, .47, .06, "92d4e4")
		piece(0, h + .92, -.05, w, .12, 1.56, TRIM)
	if i in [0, 1, 3, 4, 5]:
		for j in 13:
			piece(
				(j - 6) * w / 13.,
				1.61,
				1.,
				w / 13. + .002,
				.19,
				.52,
				accent if j % 2 == 0 else TRIM
			)
			piece(
				(j - 6) * w / 13., 1.5, 1.25, w / 13., .12, .06, accent if j % 2 == 0 else TRIM, 2
			)
		if i == 0 and not t:
			piece(0, .61, 1., 2., .8, .4, WOOD)
			piece(0, 1.04, 1., 2.08, .08, .51, TRIM)
		if i == 0:
			piece(-.68, h + .4 + t * .25, 0, .58, .52, .57, TRIM, 1)
			piece(-.68, h + .664 + t * .25, 0, .46, .02, .46, WOOD, 1)
			piece(-.39, h + .43 + t * .25, 0, .24, .23, .16, TRIM, 2)
		if i == 1:
			piece(w * .32, h + .36, -.3, .44, .74, .5, WOOD)
			piece(w * .32, h + .76, -.3, .54, .12, .6, accent)
			for k in 3:
				piece(-.45 + .32 * k, .55, .97, .22, .46, .2, LIGHT, 2, -.4)
		if i == 3 or i == 5:
			for k in 4:
				piece(
					.25 + k * .23, .49, .95, .22, .52, .24, ["c54732", "79b54a", LIGHT, "ce5f29"][k]
				)
			if i == 5 and t < 2:
				piece(0, h + .29, 0, w * .7, .32, 1.1, accent)
		if t == 2 and i in [0, 4]:
			for side in [-1, 1]:
				var x = side * 1.52
				piece(x, .4, 1.01, .07, .53, .07, WOOD)
				piece(x, .65, 1.01, .58, .08, .54, LIGHT, 1)
				piece(x, 1.05, 1.01, .04, .8, .04, WOOD)
				piece(x, 1.44, 1.01, .88, .29, .73, accent, 2)
	elif i == 2:
		piece(0, 1.78, 1, w + .33, .15, .87, accent)
		for side in [-1, 1]:
			piece(side * w * .48, .94, 1.28, .13, 1.7, .14, accent)
	elif i == 8:
		for j in 4:
			piece((j - 1.5) * w * .29, .94, 1.02, .16, 1.52, .16, TRIM, 1)
		for j in 7:
			piece(0, h + .17 + j * .07, 0, w * (1. - j * .14), .08, 1.71, TRIM)
	elif i == 7:
		piece(0, h + .14, 0, w * .69, .93, 1.3, "76cfdd", 2)
		for k in [-1, 1]:
			piece(k * w * .35, h * .5, .92, .17, h, .26, accent)
	elif i == 6:
		piece(-w * .4, h * .53, .92, .41, h, .26, accent)
		for j in 5:
			piece(-w * .4, h - .25 - .34 * j, 1.06, .17, .17, .06, LIGHT, 2)
	elif i == 9:
		piece(.32, h + .44, 0, w * .53, .64, 1.25, "477f99")
		piece(.32, h + .77, 0, w * .55, .08, 1.27, LIGHT)
		piece(-.25, h + 1.1, 0, .047, .74, .047, DARK)
		piece(-.25, h + 1.47, 0, .105, .1, .105, "e65535", 2)
	for side in [-1, 1]:
		hedge(side * (w * .5 + .05), .86)
		if t:
			piece(side * w * .45, 1.8, .9, .13, .16, .15, LIGHT, 2)
	piece(0, 1.91, .944, 1.66, .47, .12, DARK)
	piece(0, 1.69, 1.02, 1.6, .037, .04, LIGHT)


func make(i, t):
	var key = i * 3 + t
	if not cache.has(key):
		paint.vertex_color_use_as_albedo = true
		paint.roughness = .86
		round_part.height = 1.
		round_part.radial_segments = 12
		round_part.rings = 1
		crown.radial_segments = 10
		crown.rings = 5
		crown.height = 1.
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		facade(i, t)
		st.index()
		cache[key] = st.commit()
	var mesh = MeshInstance3D.new()
	mesh.mesh = cache[key]
	mesh.material_override = paint
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sign = Label3D.new()
	sign.font = preload("res://assets/Nunito.ttf")
	sign.font_size = 64
	sign.pixel_size = .005
	sign.outline_size = 0
	sign.modulate = Color("ffe7a4")
	sign.text = SIGNS[i]
	sign.position = Vector3(0, 1.91, 1.018)
	mesh.add_child(sign)
	return mesh
