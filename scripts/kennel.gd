extends RefCounted
const C = preload("res://scripts/catalog.gd")
const E = preload("res://scripts/eggs.gd")
const N = preload("res://scripts/big.gd")
const SLOTS = [[1, 0], [5, 100], [10, 5000], [20, 100000], [35, 5000000]]
const STAR = [1., 1.5, 2., 3., 5., 10.]
const PRICE = [2, 6, 25, 120, 800, 4000]
const CAPS = {"discount": 40, "crit": 25, "double": 35, "luck": 100, "offline": 65, "journey": 10}
const MILE = [5, 10, 15, 20, 25, 30]
const GROW = .026
const STAR_GROW = .18
var ref
var g:
	get:
		return ref.get_ref()
var s
var mods = {}
var income = 0.
var rng = RandomNumberGenerator.new()
var force = -1
var busy = false
var selected_goal = 0


func _init(game):
	ref = weakref(game)
	s = game.state
	s.merge(
		{
			"stars": [],
			"copies": [],
			"pinned": [],
			"badges": [],
			"history": [],
			"tokens": 0,
			"opened": 0,
			"duplicates": 0,
			"frame": 0,
			"egg_seen": [],
			"xp_rest": 0.0,
			"scale3d": 0,
			"pending_pay": [0, 0],
			"away_secs": 0,
			"away_rate": 25.0,
			"last_income": [0, 0],
			"last_eff": 25.0,
			"away_until": 0.0,
			"receipt": [],
			"revision": 0,
			"extra_luck": 0.0
		}
	)
	normalize()


func normalize():
	for key in ["stars", "copies", "pet_levels"]:
		var a = s[key]
		while a.size() < C.NAMES.size():
			a.append(1 if key == "pet_levels" else 0)
		for i in C.NAMES.size():
			a[i] = clampi(
				a[i],
				1 if key == "pet_levels" else 0,
				50 if key == "pet_levels" else 5 if key == "stars" else 2147483647
			)
	for key in ["badges", "pinned", "egg_seen", "active", "pets", "new_pets"]:
		var clean = []
		for i in s[key]:
			if (
				(
					int(i)
					in range(31 if key == "badges" else 6 if key == "egg_seen" else C.NAMES.size())
				)
				and not clean.has(int(i))
			):
				clean.append(int(i))
		s[key] = clean
	for key in ["tokens", "opened", "duplicates", "frame", "scale3d", "revision", "away_secs"]:
		s[key] = int(s[key])
	s.active = s.active.filter(func(i): return i < C.NAMES.size() and i in s.pets).slice(0, 5)
	s.pinned = s.pinned.filter(func(i): return i in s.active)
	refresh()


func power(i, level = -1, stars = -1):
	var lv = s.pet_levels[i] if level < 0 else level
	var count = s.stars[i] if stars < 0 else stars
	return minf(CAPS.get(C.SKILL[i], 150), C.POWER[i] * (1 + GROW * (lv - 1) + STAR_GROW * count))


func base(i, level = -1, stars = -1):
	return (
		C.BASE[i]
		* (1 + .12 * ((s.pet_levels[i] if level < 0 else level) - 1))
		* STAR[s.stars[i] if stars < 0 else stars]
	)


func stats(ids):
	var m = {
		"luck": minf(100., s.extra_luck + g.Evo.value(s, "luck") + (5 if 15 in s.badges else 0)),
		"team": (5 if 5 in s.badges else 0) + (10 if 25 in s.badges else 0),
		"all": 10 if 30 in s.badges else 0
	}
	var raw = 0.
	for id in ids:
		raw += base(id)
		var k = C.SKILL[id]
		m[k] = minf(CAPS.get(k, 300), m.get(k, 0) + power(id))
	if 26 in ids:
		raw += (raw - base(26)) * m.peers * .01
	m.raw = raw
	return m


func refresh():
	mods = stats(s.active)
	income = mods.raw * factor("team")


func factor(k):
	return 1. + mods.get(k, 0) * .01


func xp(key, n = 1):
	var bonus = g.P.XP.get(key, 0) * n * factor("xp") + s.xp_rest
	s.xp_rest = bonus - floor(bonus)
	g.P.gain(s, floori(bonus))


func slot(expected):
	if (
		expected != s.slots
		or expected >= 5
		or s.level < SLOTS[expected][0]
		or not g.spend(N.new(SLOTS[expected][1]))
	):
		return false
	s.slots += 1
	g.save()
	return true


func quote(i, mode):
	var lv = s.pet_levels[i]
	var count = 0
	var cost = 0.
	var tokens = 0
	while lv + count < 50 and (mode == -1 or count < mode):
		var unit = roundf(PRICE[C.RARITY[i]] * pow(1.38, lv + count - 1) * 100) / 100
		var use = tokens < s.tokens
		var next = cost + unit * (.75 if use else 1.)
		if mode == -1 and g.money.cmp(N.new(next)) < 0:
			break
		tokens += int(use)
		cost = next
		count += 1
	return {"cost": N.new(cost), "tokens": tokens, "level": lv + count, "count": count}


func level_up(i, mode):
	if not i in s.pets or not mode in [1, 5, 10, -1]:
		return false
	g.rewards.ensure()
	var q = quote(i, mode)
	if not q.count or not g.spend(q.cost):
		return false
	s.tokens -= q.tokens
	s.pet_levels[i] = q.level
	g.rewards.paid("train", q.count)
	refresh()
	xp("pet_level", q.count)
	g.save()
	return true


func ready_star(i):
	return i in s.pets and s.stars[i] < 5 and s.copies[i] >= (2 << s.stars[i])


func star(i):
	if not ready_star(i):
		return false
	s.copies[i] -= 2 << s.stars[i]
	s.stars[i] += 1
	if s.stars[i] == 5:
		s.tokens += s.copies[i]
		s.copies[i] = 0
	refresh()
	g.save()
	return true


func table(k):
	return E.table(k, mods.luck, s.pets.has(0))


var roll_us = 0
var commit_us = 0


func hatch(k, count, expected, reward = 0):
	if (
		busy
		or g.read_only
		or expected != s.revision
		or not k in range(6)
		or not count in [1, 3, 10]
		or not s.receipt.is_empty()
	):
		return false
	if reward:
		if (
			not reward in [10, 20]
			or k != (1 if reward == 10 else 3)
			or count != 1
			or not available(reward)
		):
			return false
	elif not E.unlocked(s, k) or g.money.cmp(N.new(count * E.COST[k])) < 0:
		return false
	var stamp = Time.get_ticks_usec()
	busy = true
	var t = table(k)
	g.rewards.ensure()
	var prior = s.duplicate(true)
	var cash = g.money
	if reward:
		s.badges.append(reward)
	else:
		g.spend(N.new(count * E.COST[k]))
	for j in count:
		var id = E.draw(t, rng, force if g.demo and force in range(6) else -1)
		var fresh = not id in s.pets
		if fresh:
			s.pets.append(id)
			s.new_pets.append(id)
			xp("new_pet", 1)
		else:
			s.duplicates += 1
			if s.stars[id] == 5:
				s.tokens += 1
			else:
				s.copies[id] += 1
		s.opened += 1
		s.receipt.append([id, fresh, k])
		s.history.push_front([id, fresh, k])
		if s.history.size() > 30:
			s.history.pop_back()
	g.rewards.event("egg", count)
	if not reward:
		g.rewards.event("spend")
	s.revision += 1
	roll_us = Time.get_ticks_usec() - stamp
	stamp = Time.get_ticks_usec()
	if not g.demo and not g.Store.save(g):
		s.clear()
		s.merge(prior)
		g.money = cash
		busy = false
		return false
	commit_us = Time.get_ticks_usec() - stamp if not g.demo else 0
	busy = false
	return true


func available(n):
	return n in MILE and s.pets.size() >= n and not n in s.badges


func reward(n):
	if not available(n):
		return false
	if n in [10, 20]:
		return hatch(1 if n == 10 else 3, 1, s.revision, n)
	s.badges.append(n)
	refresh()
	g.save()
	return true


func notice():
	return (
		not s.new_pets.is_empty()
		or MILE.any(available)
		or s.pets.any(ready_star)
		or range(6).any(func(k): return E.unlocked(s, k) and not k in s.egg_seen)
	)


func apply(ids):
	if ids.size() > s.slots:
		return false
	var old = []
	for id in ids:
		if id in old or not id in s.pets:
			return false
		old.append(id)
	s.active = old
	s.pinned = s.pinned.filter(func(i): return i in old)
	refresh()
	g.save()
	return true


func scores(ids):
	var m = stats(ids)
	var lv = s.levels
	var all = 1 + m.all * .01
	var rate = (
		all
		* (
			g.life.bonus[2] * g.team_scale(m.raw) * m.raw * (1 + .01 * m.team)
			+ g.life.bonus[3] * g.R.AUTO * lv[1] * (1 + .01 * m.get("auto", 0))
		)
		* g.bank_factor(m)
		* g.passive_scale()
		* (1 + .01 * m.get("passive", 0))
	)
	var crit = minf(
		.99,
		(
			minf(g.R.MAX_CRIT, g.R.CRIT + lv[3] * g.R.STEP)
			+ (m.get("crit", 0) + g.Evo.value(s, "crit")) * .01
		)
	)
	var hit = (
		all
		* g.life.bonus[1]
		* (1 + .01 * m.get("tap", 0))
		* (1 + .01 * m.get("double", 0))
		* (
			1
			+ (
				crit
				* (
					(
						(g.R.POWER + g.extra("impact") * g.U.EXTRA.impact.step)
						* (1 + .01 * m.get("power", 0))
					)
					- 1
				)
			)
		)
	)
	rate *= g.Evo.factor(s, "rate")
	hit *= g.Evo.factor(s, "tap") * g.R.TAP * (1 + lv[0])
	var balanced = (
		log(1 + rate)
		+ log(1 + 5 * hit)
		+ (
			.01
			* (
				m.luck
				+ m.get("xp", 0)
				+ m.get("combo", 0)
				+ m.get("discount", 0)
				+ m.get("series", 0)
				+ m.get("journey", 0)
			)
		)
	)
	return [rate, hit, m.luck, m.get("xp", 0), balanced]


func best(goal):
	var ids = s.pinned.duplicate()
	while ids.size() < mini(s.slots, s.pets.size()):
		var chosen = -1
		var top = -1.
		for i in s.pets:
			if i in ids:
				continue
			var value = scores(ids + [i])[goal]
			if value > top:
				chosen = i
				top = value
		ids.append(chosen)
	return ids


func offline_rate():
	return (25. + mods.get("offline", 0)) * factor("journey")


func away(now):
	if g.demo or not s.has("last") or s.last <= 0:
		return
	var start = maxf(s.last, s.away_until)
	var duration = clampi(floori(now - start), 0, maxi(0, int(s.last_limit) - s.away_secs))
	if duration < 30:
		return
	var amount = N.unpack(s.last_income).mul(N.new(duration * s.last_eff * .01))
	s.away_until = now
	if amount.m > 0:
		s.pending_pay = N.unpack(s.pending_pay).add(amount).pack()
		s.away_secs += duration
		s.away_rate = s.last_eff
	g.save()


func collect():
	if s.away_secs <= 0:
		return false
	g.earn(N.unpack(s.pending_pay))
	s.pending_pay = [0, 0]
	s.away_secs = 0
	g.save()
	return true
