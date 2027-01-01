class_name BigNumber
extends RefCounted
# Signed mantissa in groups of three decimal places.
var m: float
var e: int
const SUFFIX = ["", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc"]


func _init(value = 0., power = 0):
	m = value
	e = power
	if m == 0:
		e = 0
	while absf(m) >= 1000:
		m /= 1000
		e += 1
	while m != 0 and absf(m) < 1:
		m *= 1000
		e -= 1


func add(b):
	var p = maxi(e, b.e)
	if m == 0:
		return BigNumber.new(b.m, b.e)
	if b.m == 0:
		return BigNumber.new(m, e)
	return BigNumber.new(m * pow(1000, e - p) + b.m * pow(1000, b.e - p), p)


func sub(b):
	return add(BigNumber.new(-b.m, b.e))


func mul(b):
	return BigNumber.new(m * b.m, e + b.e)


func div(b):
	assert(b.m != 0)
	return BigNumber.new(m / b.m, e - b.e)


func cmp(b):
	if e == b.e and absf(m - b.m) <= 1e-12 * absf(m):
		return 0
	return signf(sub(b).m)


func pack():
	return [m, e]


static func unpack(v):
	return BigNumber.new(v[0], int(v[1]))


static func decimal(value, places, en):
	return String.num(value, places).trim_suffix(".0").replace(".", "." if en else ",")


func fmt(en = false):
	var p = maxi(0, e)
	var x = roundf(m * pow(1000, e - p) * 100) / 100
	if x == 0:
		return "0 ₽"
	if absf(x) >= 1000:
		p += 1
		x /= 1000
	var s = ""
	if p < SUFFIX.size():
		s = SUFFIX[p]
	else:
		var n = p - SUFFIX.size() + 26
		while n >= 0:
			s = String.chr(65 + n % 26) + s
			n = floori(n / 26.) - 1
	return decimal(x, 2, en) + s + " ₽"


func detailed():
	if e > 4:
		return String.num(m, 14) + " × 10^" + str(3 * e) + " ₽"
	var parts = ("%.2f" % (m * pow(1000, e))).split(".")
	var major = parts[0]
	var pos = major.length() - 3
	while pos > 0:
		major = major.insert(pos, " ")
		pos -= 3
	return major + ("," + parts[1] if parts[1] != "00" else "") + " ₽"
