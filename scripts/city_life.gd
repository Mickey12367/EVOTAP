extends RefCounted
const C = preload("res://scripts/catalog.gd")
const N = preload("res://scripts/big.gd")
# Per site, one director at a time. Stable ID = site key and column.
const AT = [1, 5, 10]
const TYPES = [
	["это предприятие", "this site"],
	["нажатия", "taps"],
	["питомцы", "pets"],
	["автокликер", "auto"],
	["весь бизнес", "all businesses"]
]
const STAFF = [
	[["Вера", "Vera", 0, 35], ["Павел", "Pavel", 3, 6], ["Майя", "Maya", 1, 1]],
	[["Лев", "Lev", 0, 38], ["Ольга", "Olga", 2, 7], ["Иван", "Ivan", 4, 4]],
	[["Денис", "Denis", 0, 41], ["Лилия", "Lily", 1, 1], ["Айрат", "Airat", 3, 9]],
	[["Ника", "Nika", 0, 44], ["Ян", "Yan", 4, 3], ["Зоя", "Zoya", 2, 10]],
	[["Руслан", "Ruslan", 0, 47], ["Анна", "Anna", 3, 7], ["Кирилл", "Kirill", 1, 2]],
	[["Алла", "Alla", 0, 50], ["Марк", "Mark", 2, 8], ["Соня", "Sonya", 4, 5]],
	[["Тимур", "Timur", 0, 53], ["Лада", "Lada", 1, 2], ["Егор", "Egor", 3, 10]],
	[["Алиса", "Alice", 0, 56], ["Лука", "Luka", 4, 6], ["Яна", "Yana", 2, 12]],
	[["Глеб", "Gleb", 0, 59], ["Ирина", "Irina", 3, 8], ["Эмиль", "Emil", 1, 3]],
	[["Дина", "Dina", 0, 62], ["Максим", "Maxim", 2, 9], ["Эмма", "Emma", 4, 8]]
]
# Display name, seconds, manual, all passive, pets only, businesses only.
const FEST = [
	["Ярмарка", "Street fair", 45, .25, 0., 0., 0.],
	["Час пик", "Rush hour", 60, 0., .35, 0., 0.],
	["Парад лап", "Paw parade", 60, 0., 0., .60, 0.],
	["Туристы", "City tour", 50, 0., 0., 0., .75],
	["Фестиваль", "Festival", 40, .15, .15, 0., 0.]
]
var rng = RandomNumberGenerator.new()
var bonus = [1., 1., 1., 1., 1.]


func refresh(s):
	var valid = {}
	bonus = [1., 1., 1., 1., 1.]
	for i in STAFF.size():
		var id = C.BUSINESS[i][0]
		var j = int(s.directors.get(id, s.waiting.get(id, -1)))
		if j not in range(3) or s.businesses.get(id, 0) < AT[j]:
			continue
		s.waiting.erase(id)
		valid[id] = j
		var r = STAFF[i][j]
		if r[2]:
			bonus[r[2]] += r[3] * .01
	s.directors = valid
	s.trade = bonus[4]
	s.fest = clampi(int(s.fest), -1, 4)
	s.fest_left = clampi(int(s.fest_left), 1, 240)


func appoint(g, i, j):
	var s = g.state
	if g.read_only or i not in range(STAFF.size()) or j not in [-1, 0, 1, 2]:
		return false
	var id = C.BUSINESS[i][0]
	if s.businesses.get(id, 0) < AT[maxi(j, 0)] or s.directors.get(id, -1) == j:
		return false
	var old = s.directors.duplicate()
	var before = g.passive()
	s.directors[id] = j
	refresh(s)
	if not g.Store.save(g):
		s.directors = old
		refresh(s)
		return false
	g.partial_site = g.partial_site.add(g.passive().sub(before).mul(N.new(g.fraction)))
	return true


static func site(s, row, n):
	var id = row[0]
	if s.directors.get(id, -1) == 0:
		return 1. + .01 * STAFF[C.BUSINESS.find(row)][0][3] + (s.trade - 1.)
	return s.trade


func pulse(s):
	s.fest_left -= 1
	if s.fest_left > 0:
		return
	if s.fest >= 0:
		s.fest = -1
		s.fest_left = rng.randi_range(95, 165)
		return
	var options = [0, 4]
	if s.active or s.levels[1] or s.businesses:
		options.append(1)
	if s.active:
		options.append(2)
	if s.businesses:
		options.append(3)
	if options.has(s.previous_fest):
		options.erase(s.previous_fest)
	s.fest = options[rng.randi_range(0, options.size() - 1)]
	s.previous_fest = s.fest
	s.fest_left = FEST[s.fest][2]


func caption(s):
	var f = FEST[s.fest]
	var en = int(s.en)
	var what = ["Все доходы", "All income"][en]
	if f[4] == 0:
		what = TYPES[1 if f[3] else 2 if f[5] else 4][en]
	elif f[3] == 0:
		what = ["пассивно", "passive"][en]
	return (
		"%s · %s +%d%% · %d%s"
		% [f[en], what, roundi(max(f[3], f[4], f[5], f[6]) * 100), s.fest_left, ["с", "s"][en]]
	)
