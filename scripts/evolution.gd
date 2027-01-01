extends RefCounted

const N = preload("res://scripts/big.gd")
const GLOBAL = [1., 2., 3.5, 5., 7.5, 10.]
const START_TEAM = [.35, .8, 2., 5., 12., 32., 90.]
const BASE = 5.
const GRANT = 5
# Russian, English, cap, value per level, initial price, price interval.
const ITEMS = {
	"tap": ["Сила эволюции", "Evolution power", 20, 5., 2, 4],
	"rate": ["Вечный двигатель", "Perpetual motion", 20, 5., 2, 4],
	"crit": ["Счастливый случай", "Lucky strike", 10, .5, 4, 3],
	"luck": ["Удача", "Egg luck", 10, 2., 4, 3],
	"time": ["Накопление", "Storage", 8, 1800., 4, 2],
	"site": ["Предприниматель", "Entrepreneur", 20, 5., 2, 4],
	"start": ["Быстрый старт", "Quick start", 10, .10, 2, 4],
	"xp": ["Наставник", "Mentor", 10, 5., 2, 4],
	"cost": ["Экономист", "Economist", 10, 1., 4, 2],
	"chain": ["Усиленное комбо", "Combo boost", 10, 3., 4, 3]
}
# Future releases can register a scene without changing earned unlocks.
const SCENES = {"0": "res://Main.tscn", "1": "res://Quarry.tscn"}


static func unlocked(s, id):
	return id == 0 or (id == 1 and s.cycles.get("0", 0) >= 1)


static func can_visit(s, id, registry = SCENES):
	return unlocked(s, id) and registry.has(str(id)) and ResourceLoader.exists(registry[str(id)])


static func multiplier(n):
	return GLOBAL[n] if n < GLOBAL.size() else 2. * n


static func grant(n):
	return GRANT + floori(sqrt(n - 1))


static func level(s, id):
	return int(s.perks.get(id, 0))


static func value(s, id):
	return level(s, id) * ITEMS[id][3]


static func factor(s, id):
	return 1. + value(s, id) * .01


static func price(id, n):
	return ITEMS[id][4] + floori(float(n) / ITEMS[id][5])


static func normalize(s):
	s.energy = maxi(0, int(s.energy))
	if not s.cycles.has("0"):
		s.cycles["0"] = maxi(0, s.rebirths)
	s.rebirths = 0
	for k in s.cycles:
		s.cycles[k] = maxi(0, int(s.cycles[k]))
		s.rebirths += s.cycles[k]
	for id in s.perks.keys():
		if id in ITEMS:
			s.perks[id] = clampi(s.perks[id], 0, ITEMS[id][2])
	s.global = N.new(multiplier(s.rebirths)).pack()


static func run_id(s):
	return "%d:%d" % [s.world, s.cycles.get(str(s.world), 0)]


# Save a complete candidate. No live object or UI reference changes on failure.
static func publish(g, data, wallet, earned, reset):
	var tmp = g.get_script().new(true, true)
	tmp.state.merge(data, true)
	tmp.money = wallet
	tmp.total = earned
	tmp.life.refresh(tmp.state)
	tmp.pets.refresh()
	tmp.PATH = g.PATH
	tmp.stamp = g.stamp
	tmp.demo = g.demo
	if not g.Store.save(tmp):
		g.read_only = tmp.read_only
		return false
	var prior = g.passive()
	g.stamp = tmp.stamp
	g.state.clear()
	g.state.merge(tmp.state)
	g.money = wallet
	g.total = earned
	g.life.refresh(g.state)
	g.pets.refresh()
	if reset:
		g.idle = 0.
		g.streak = 0
		g.crit = false
		g.milestone = false
		g.fraction = 0.
		g.partial_site = N.new()
	else:
		g.partial_site = g.partial_site.add(g.passive().sub(prior).mul(N.new(g.fraction)))
	g.rewards.changed += 1
	return true


static func buy(g, id, expected, token):
	var s = g.state
	if (
		g.read_only
		or token != run_id(s)
		or not id in ITEMS
		or level(s, id) != expected
		or expected >= ITEMS[id][2]
	):
		return false
	var cost = price(id, expected)
	if s.energy < cost:
		return false
	var next = s.duplicate(true)
	next.energy -= cost
	next.perks[id] = expected + 1
	return publish(g, next, g.money, g.total, false)


static func reset(g, token):
	var s = g.state
	if (
		g.read_only
		or s.world not in [0, 1]
		or not g.final_stage()
		or token != run_id(s)
		or s.away_secs > 0
	):
		return false
	var data = s.duplicate(true)
	if s.world == 1:
		data.cycles["1"] = int(s.cycles.get("1", 0)) + 1
		normalize(data)
		data.energy += grant(data.rebirths)
		data.mine = g.Mine.fresh()
		data.stage = 1
		data.away_until = Time.get_unix_time_from_system()
		return publish(g, data, N.new(), N.new(), true)
	var stats = g.rewards.stats()
	for key in ["stage", "build", "sites"]:
		data.records[key] = stats[key]
	data.archive = g.lifetime().pack()
	data.cycles["0"] = int(data.cycles.get("0", 0)) + 1
	normalize(data)
	data.energy += grant(data.rebirths)
	data.waiting.merge(s.directors, true)
	data.merge(
		{
			"stage": 1,
			"levels": [0, 0, 0, 0, 0],
			"extras": {},
			"legacy_bank": 0.,
			"hundred_count": 0,
			"businesses": {},
			"directors": {},
			"trade": 1.,
			"last_site": "",
			"evolution_credit": [0, 0],
			"fest": -1,
			"fest_left": 120,
			"previous_fest": -1,
			"pending_pay": [0, 0],
			"away_secs": 0,
			"last_income": [0, 0],
			"away_until": Time.get_unix_time_from_system()
		},
		true
	)
	data.worlds.erase("0")
	# Preserve task IDs, progress, history and dates. Rebase outstanding cash only.
	for t in data.book.daily + data.book.weekly + data.book.past.values():
		if not t.done and N.unpack(t.get("cash", [0, 0])).cmp(N.new(1.5)) > 0:
			t.cash = N.new(1.5).pack()
	if data.rebirths != s.rebirths + 1 or data.energy <= s.energy or data.active != s.active:
		return false
	return publish(g, data, N.new(BASE * value(data, "start")), N.new(), true)
