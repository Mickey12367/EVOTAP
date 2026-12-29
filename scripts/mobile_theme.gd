extends Theme
const INK = "192e50"
const PAPER = "fffbf3"
const BLUE = "2362bc"
const GREEN = "068460"
const GAP = 18
const RADIUS = 32
const RUBIK = preload("res://assets/Rubik.ttf")
var heading


func weight(w):
	var font = FontVariation.new()
	font.base_font = RUBIK
	font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): w}
	font.opentype_features = {TextServerManager.get_primary_interface().name_to_tag("tnum"): 1}
	return font


func _init():
	default_font = weight(500)
	heading = weight(680)
	default_font_size = 44
	set_constant("line_spacing", "Label", 3)
	set_color("font_color", "LineEdit", Color(INK))
	set_stylebox("normal", "LineEdit", surface("edf3f9", 24))


func surface(c, r, b = 0, d = 0):
	var s = StyleBoxFlat.new()
	s.bg_color = Color(c)
	s.set_corner_radius_all(r)
	s.set_border_width_all(mini(4, b))
	s.border_color = Color.WHITE
	if d:
		s.shadow_color = Color("10234836")
		s.shadow_size = 20 if d > 10 else 7
		s.shadow_offset = Vector2(0, minf(d, 9))
	return s


# A single rounded style per state. No overlay on the hit area or animated pass.
var actions = {}


func action_surface(tint, radius, enabled = true):
	var key = [tint, radius, enabled]
	if actions.has(key):
		return actions[key]
	var s = surface(tint if enabled else "617287", radius)
	actions[key] = s
	return s


func keyboard_ring(radius):
	var ring = surface("00000000", radius, 4)
	ring.draw_center = false
	ring.border_color = Color(INK)
	return ring
