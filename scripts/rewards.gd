extends RefCounted

const N = preload("res://scripts/big.gd")
const P = preload("res://scripts/progression.gd")
const CHAINS = {
	"tap": [25, 100, 500, 2000, 10000, 50000],
	"combo": [10, 25, 50, 100, 150, 200],
	"crit": [1, 10, 50, 200, 1000, 5000],
	"stage": [2, 4, 6, 9, 12, 15],
	"level": [3, 5, 10, 25, 50, 100],
	"pets": [1, 3, 5, 10, 20, 31],
	"egg": [1, 5, 15, 50, 100, 300],
	"train": [2, 5, 10, 20, 35, 50],
	"sites": [1, 2, 3, 5, 8, 10],
	"build": [5, 15, 35, 75, 150, 250]
}
const FRAMES = {"tap.2": 41, "sites.3": 42, "pets.4": 43}
const TITLES = {
	41: ["Медный старт", "Copper dawn"],
	42: ["Городской мастер", "City builder"],
	43: ["Коллекционер", "Collector"],
	44: ["Солнечный месяц", "Solar month"]
}
const DAYS = [
	0, 1, 0, 1, 0, 1, 4, 0, 1, 0, 1, 0, 1, 6, 0, 1, 0, 1, 0, 1, 8, 0, 1, 0, 1, 0, 1, 0, 1, 10
]
const TIME = [120, 300, 600, 900]
const IDLE = 90
var owner_ref
var g:
	get:
		return owner_ref.get_ref()
var s
var b:
	get:
		return s.book
var clock = -1
var inactive = IDLE
var changed = 0
var save_us = 0
var rng = RandomNumberGenerator.new()


func _init(game):
	owner_ref = weakref(game)
	s = game.state
	rng.randomize()
	ensure()


func now():
	return int(clock) if g.demo and clock >= 0 else int(Time.get_unix_time_from_system())


func ensure():
	var day = floori(now() / 86400.)
	if s.book.is_empty():
		s.book = {
			"day": -1,
			"week": -1,
			"daily": [],
			"weekly": [],
			"past": {},
			"taken": {},
			"frames": [],
			"visits": int(s.gift >= 0),
			"hint": false,
			"active": 0.0
		}
	day = maxi(day, maxi(int(s.gift), int(b.day)))
	if day == int(b.day):
		return false
	for item in timers():
		archive(item)
	b.time_taken = []
	b.active = 0.
	var monday = day - posmod(day + 3, 7)
	for span in ["daily", "weekly"]:
		if span == "weekly" and b.week == monday:
			continue
		for item in b[span]:
			archive(item)
		b[span] = assign(span == "weekly", monday if span == "weekly" else day)
	b.day = day
	b.week = monday
	changed += 1
	return true


func archive(item):
	if complete(item) and not item.done:
		b.past[item.id] = item


func activity(dt):
	if g.demo or dt <= 0 or dt > 1 or inactive >= IDLE:
		return
	if floori((b.active + dt) / 60.) > floori(b.active / 60.) and b.active < 900:
		event("minutes")
	b.active = minf(900, b.active + minf(dt, IDLE - inactive))
	inactive += dt


func capacity(key):
	match key:
		"egg":
			return 100 if s.pets.has(0) or s.stage >= 4 else 0
		"crit":
			return 100 if g.crit_chance(s.levels) > 0 else 0
		"train":
			var n = 0
			for id in s.pets:
				n += 50 - s.pet_levels[id]
			return n
		"build":
			var n = 0
			for row in g.C.BUSINESS:
				if s.level >= row[1]:
					n += 25 - s.businesses.get(row[0], 0)
			return n
		"evolve":
			return 15 - s.stage
	return 1000000000


func pick(pool, used):
	var valid = []
	for key in pool:
		if not key in used and capacity(key) > 0:
			valid.append(key)
	if valid.is_empty():
		return pick(["tap", "combo", "earn", "shop", "spend", "minutes"], used)
	return valid[rng.randi_range(0, valid.size() - 1)]


func assign(week, period):
	var pool = ["combo", "crit", "egg", "train", "build", "earn", "shop", "evolve"]
	var used = []
	var result = []
	var power = clampi(1 + int(s.stage / 3.), 1, 5)
	var income = g.passive().add(g.tap().mul(N.new(2)))
	var target = clampi(
		roundi(minf(1e9, income.m * pow(1000, mini(10, income.e)) * 30)), 1, 100000000
	)
	for i in 5 if week else 3:
		var options = pool
		if i == 0:
			options = ["tap", "earn"]
		if i == 1:
			options = ["shop", "build", "train", "evolve"]
		if s.taps == 0 and s.stage == 1 and b.day < 0 and not week:
			options = [["tap"], ["shop"], ["combo"]][i]
		var key = pick(options, used)
		used.append(key)
		var goal = {
			"tap": 50 * power,
			"combo": 10 * power,
			"crit": 2 * power,
			"egg": mini(3, power),
			"train": 1,
			"build": power,
			"earn": target,
			"shop": power,
			"evolve": 1,
			"spend": 1,
			"minutes": 2
		}[key]
		if week:
			goal *= 2 if key in ["combo", "evolve"] else 4
		if key in ["egg", "train", "build", "shop"]:
			var unit = g.price(0)
			if key == "egg":
				unit = N.new(30 if s.pets.has(0) else 500)
			if key == "train":
				unit = N.new(1e100)
				for id in s.pets:
					var q = g.pets.quote(id, 1)
					if q.count and q.cost.cmp(unit) < 0:
						unit = q.cost
			if key == "build":
				unit = N.new(1e100)
				for row in g.C.BUSINESS:
					var lv = s.businesses.get(row[0], 0)
					if row[1] <= s.level and lv < 25 and g.B.cost(row, lv).cmp(unit) < 0:
						unit = g.B.cost(row, lv)
			var budget = g.money.add(income.mul(N.new(900 if week else 180)))
			if budget.cmp(unit) < 0:
				key = pick(["tap", "earn", "combo", "crit", "spend"], used)
				used[-1] = key
				goal = {
					"tap": 100,
					"earn": target,
					"combo": 15,
					"crit": 2,
					"spend": 1,
					"minutes": 2,
					"shop": 1
				}[key]
			elif budget.cmp(unit.mul(N.new(goal * 2))) < 0:
				goal = 1
		var prize = income.mul(N.new(10 if week else 3))
		var floor_reward = g.progress_prize(g.R.DAILY_SHARE if week else g.R.TASK_SHARE)
		if prize.cmp(floor_reward) < 0:
			prize = floor_reward
		if not g.final_stage():
			var limit = N.new((g.C.DENOMINATIONS[s.stage][4] - g.current()[4]) * .015)
			if prize.cmp(limit) > 0:
				prize = limit
		var item = entry(
			("w" if week else "d") + str(period) + "." + str(i),
			key,
			mini(goal, capacity(key)),
			0,
			150 if week else 50,
			1 if week else 0
		)
		if prize.e < 4:
			prize = N.new(roundf(prize.m * pow(1000, prize.e) * 100) / 100)
		item.cash = prize.pack()
		result.append(item)
	return result


func repair():
	for group in [b.daily, b.weekly]:
		var used = group.map(func(t): return t.key)
		for t in group:
			if not t.done and not complete(t) and t.goal - t.value > capacity(t.key):
				var key = pick(["tap", "combo", "earn", "crit"], used)
				used.append(key)
				var goal = {
					"tap": 100,
					"combo": 20,
					"earn": 10,
					"crit": 2,
					"shop": 1,
					"spend": 2,
					"minutes": 2
				}[key]
				t.value = floori(goal * t.value / float(t.goal))
				t.goal = goal
				t.key = key
				changed += 1


func event(key, n = 1):
	for group in [b.daily, b.weekly]:
		for t in group:
			if t.key == key and t.value < t.goal:
				if key == "earn":
					var sum = N.unpack(t.get("sum", [0, 0])).add(n)
					t.sum = sum.pack()
					t.value = (
						t.goal
						if sum.cmp(N.new(t.goal)) >= 0
						else floori(sum.m * pow(1000, sum.e) + 1e-8)
					)
				else:
					t.value = mini(t.goal, maxi(t.value, n) if key == "combo" else t.value + n)
				if t.value >= t.goal:
					changed += 1


func paid(key, n):
	event(key, n)
	event("spend")
	if key in ["train", "build", "evolve"]:
		repair()


func entry(id, key, goal, value, xp = 0, tokens = 0, frame = 0):
	return {
		"id": id,
		"key": key,
		"goal": goal,
		"value": value,
		"xp": xp,
		"tokens": tokens,
		"frame": frame,
		"done": false
	}


func timers():
	var out = []
	if b.day < 0:
		return out
	for i in 4:
		var t = entry(
			"t%d.%d" % [b.day, i],
			"time",
			TIME[i],
			int(b.active),
			50 if i % 2 == 0 else 0,
			int(i % 2 == 1)
		)
		t.done = b.get("time_taken", []).has(t.id)
		out.append(t)
	return out


func stats():
	var sum = 0
	for n in s.businesses.values():
		sum += n
	var high = 1
	for id in s.pets:
		high = maxi(high, s.pet_levels[id])
	return {
		"tap": s.taps,
		"combo": s.peak,
		"crit": s.crits,
		"stage": maxi(s.stage, s.records.get("stage", 0)),
		"level": s.level,
		"pets": s.pets.size(),
		"egg": s.opened,
		"train": high,
		"sites": maxi(s.businesses.size(), s.records.get("sites", 0)),
		"build": maxi(sum, s.records.get("build", 0))
	}


func badge(key, i, values):
	var id = key + "." + str(i)
	var t = entry(id, key, CHAINS[key][i], values[key], 50 * (i + 1), i / 2, FRAMES.get(id, 0))
	t.done = b.taken.has(id)
	return t


func count():
	var v = stats()
	var n = 0
	for key in CHAINS:
		for goal in CHAINS[key]:
			n += int(v[key] >= goal)
	return n


func calendar():
	var i = int(b.visits) % 30
	var t = entry(
		"gift%d" % b.day, "gift", 1, int(s.gift < b.day), 0, DAYS[i], 44 if i == 29 else 0
	)
	t.cash = g.daily_reward().pack()
	t.done = s.gift >= b.day
	return t


func complete(t):
	return t.value >= t.goal


# Every receipt belongs to one destination, including carried-over tasks.
enum Lane { TODAY, WEEK, BADGES, CALENDAR }


func address(item):
	if item.key == "gift":
		return Lane.CALENDAR
	if item.id.get_slice(".", 0) in CHAINS:
		return Lane.BADGES
	return Lane.WEEK if item.id.begins_with("w") else Lane.TODAY


func pending():
	var data = {"ids": {}, "lanes": [[], [], [], []]}
	var v = stats()
	var items = timers() + b.daily + b.weekly + b.past.values()
	if s.gift < b.day:
		items.append(calendar())
	for key in CHAINS:
		for i in 6:
			if v[key] < CHAINS[key][i]:
				break
			if not b.taken.has(key + "." + str(i)):
				items.append(badge(key, i, v))
	for item in items:
		if item.done or not complete(item) or data.ids.has(item.id):
			continue
		data.ids[item.id] = item
		data.lanes[address(item)].append(item.id)
	return data


func ready():
	return pending().ids.values()


func preferred(previous = -1):
	var lanes = pending().lanes
	for dest in [previous, Lane.BADGES, Lane.TODAY, Lane.WEEK, Lane.CALENDAR]:
		if dest >= 0 and lanes[dest]:
			return dest
	var best = -1.
	var choice = Lane.TODAY
	for item in b.daily + b.weekly + timers():
		if not item.done and float(item.value) / item.goal > best:
			best = float(item.value) / item.goal
			choice = address(item)
	return choice


func prize(t):
	var xp = int(t.xp)
	var tokens = int(t.tokens)
	var frame = int(t.frame)
	if t.done:
		var actual = b.taken.get(t.id, t.get("receipt", null))
		if actual is Array:
			return [N.unpack(actual[0]), actual[1], actual[2], actual[3]]
	if frame in b.frames:
		frame = 0
	elif frame == 44:
		tokens = 0
	if xp and s.level >= 100:
		tokens += ceili(xp / 100.)
		xp = 0
	return [N.unpack(t.get("cash", [0, 0])), xp, tokens, frame]


func take(items):
	if s.world != 0 or items.is_empty() or g.read_only:
		return {}
	ensure()
	var actual = {}
	for t in ready():
		actual[t.id] = t
	var prior = s.duplicate(true)
	var cash = g.money
	var total = g.total
	var previous_gift = g.last_gift
	var report = {"n": 0, "tokens": 0, "cash": N.new(), "xp": 0, "frames": []}
	for request in items:
		var id = request.id
		if not actual.has(id):
			continue
		var t = actual[id]
		actual.erase(id)
		var p = prize(t)
		if b.past.has(id):
			b.past.erase(id)
		elif t.key == "gift":
			s.gift = b.day
			b.visits += 1
			g.last_gift = p[0]
		elif t.key == "time":
			if not b.has("time_taken"):
				b.time_taken = []
			b.time_taken.append(id)
		elif id.begins_with("d") or id.begins_with("w"):
			t.receipt = [p[0].pack(), p[1], p[2], p[3]]
			t.done = true
		else:
			b.taken[id] = [p[0].pack(), p[1], p[2], p[3]]
		if p[3]:
			b.frames.append(p[3])
			report.frames.append(p[3])
		if p[1]:
			P.quest(s, p[1])
		s.tokens += p[2]
		report.tokens += p[2]
		report.cash = report.cash.add(p[0])
		report.xp += p[1]
		report.n += 1
	if not report.n:
		return {}
	g.earn(report.cash)
	var before = Time.get_ticks_usec()
	if not g.Store.save(g):
		s.clear()
		s.merge(prior)
		g.money = cash
		g.total = total
		g.last_gift = previous_gift
		return {}
	save_us = Time.get_ticks_usec() - before
	changed += 1
	return report
