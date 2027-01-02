extends RefCounted
const Mine = preload("res://scripts/mining.gd")
const Evo = preload("res://scripts/evolution.gd")
const N = preload("res://scripts/big.gd")
const R = preload("res://scripts/rules.gd")
const C = preload("res://scripts/catalog.gd")
const P = preload("res://scripts/progression.gd")
const U = preload("res://scripts/upgrades.gd")
const Store = preload("res://scripts/storage.gd")
var read_only = false
var money = N.new()
var total = N.new()
var demo = false
var streak = 0
var idle = 0.
var crit = false
var fraction = 0.
var partial_site = N.new()
var life = preload("res://scripts/city_life.gd").new()
var state = {
	"directors": {},
	"trade": 1.,
	"fest": -1,
	"fest_left": 120,
	"previous_fest": -1,
	"book": {},
	"version": 11,
	"perks": {},
	"energy": 0,
	"archive": [0, 0],
	"cycles": {"0": 0},
	"records": {},
	"waiting": {},
	"mentor_rest": 0.,
	"evolution_credit": [0, 0],
	"tips": [],
	"last_site": "",
	"coffee_seen": false,
	"legacy_bank": 0.,
	"extras": {},
	"seen_extras": [],
	"hundred_count": 0,
	"last_limit": 14400,
	"level": 1,
	"xp": 0,
	"claimed": [],
	"avatar": -1,
	"nickname": "",
	"crits": 0,
	"peak": 0,
	"playtime": 0.0,
	"rebirths": 0,
	"legacy_taps": 0,
	"tutorial": false,
	"cat_notice": false,
	"slots": 1,
	"new_pets": [],
	"pet_levels": [1, 1, 1, 1, 1],
	"auto_quality": false,
	"show_fps": false,
	"businesses": {},
	"levels": [0, 0, 0, 0, 0],
	"taps": 0,
	"pets": [],
	"active": [],
	"stage": 1,
	"global": [1, 0],
	"world": 0,
	"worlds": {},
	"mine": Mine.fresh(),
	"gift": -1,
	"volume": 60,
	"fx": true,
	"vibrate": true,
	"quality": 1,
	"fps": 60,
	"en": false,
	"few": false
}

var pets
var rewards
var stamp = ""


func _init(show = false, fresh = false):
	demo = show
	if OS.has_feature("web"):
		state.quality = 0
	if demo and not fresh:
		state.tutorial = true
		state.cat_notice = true
		state.slots = 5
		state.stage = 7
		money = N.new(8640)
		total = N.new()
		state.pets = [0, 1, 2, 3, 4]
		state.active = [0, 1, 2]
	pets = preload("res://scripts/kennel.gd").new(self)
	rewards = preload("res://scripts/rewards.gd").new(self)


func extra(key):
	return int(state.extras.get(key, 0))


func grace(n = extra("reserve")):
	return (R.GRACE + n * U.EXTRA.reserve.step) * pets.factor("grace")


func critical_power(n = extra("impact")):
	return (R.POWER + n * U.EXTRA.impact.step) * pets.factor("power")


func offline_limit(n = extra("shift")):
	if state.world == 1:
		return U.BASE_LIMIT + int(Evo.value(state, "time"))
	return U.BASE_LIMIT + int(Evo.value(state, "time")) + n * U.EXTRA.shift.step


func hundred(n = extra("jubilee")):
	return 0 if n == 0 else U.EXTRA.jubilee.first + (n - 1) * U.EXTRA.jubilee.step


func rabbit_percent(value):
	# Old effect as a percentage of passive income with the permanent contribution.
	return value * maxf(R.RABBIT_SHARE, state.legacy_bank / (1. + state.legacy_bank))


func bank_factor(modifiers = pets.mods):
	return (1. + state.legacy_bank) * (1. + rabbit_percent(modifiers.get("bank", 0)) * .01)


func price(i):
	if i is String:
		return U.extra_cost(self, i, 1)
	return U.price(i, int(state.levels[i])).mul(discount())


func discount():
	return N.new((1 - pets.mods.get("discount", 0) * .01) * (1. - Evo.value(state, "cost") * .01))


func quote(i, mode = 1):
	return U.quote(self, i, mode)


func boost(levels = state.levels):
	return N.unpack(state.global).mul(
		N.new((1 + R.BOOST * levels[4]) * current()[5] * pets.factor("all"))
	)


func tap(levels = state.levels):
	if state.world == 1:
		return N.new(Mine.stat(self, 0))
	return boost(levels).mul(
		N.new(
			R.TAP * Evo.factor(state, "tap") * life.bonus[1] * (1 + levels[0]) * pets.factor("tap")
		)
	)


const B = preload("res://scripts/enterprise.gd")


func passive(levels = state.levels):
	if state.world == 1:
		return N.new(Mine.stat(self, 1))
	var raw = (
		pets.income * team_scale(pets.mods.raw) * life.bonus[2]
		+ R.AUTO * life.bonus[3] * levels[1] * pets.factor("auto")
	)
	return (
		boost(levels)
		. mul(
			N.new(
				(
					raw
					* Evo.factor(state, "rate")
					* passive_scale()
					* bank_factor()
					* pets.factor("passive")
				)
			)
		)
		. add(B.total(state))
	)


func live_tap():
	return tap().mul(N.new(1. + life.FEST[state.fest][3])) if state.fest >= 0 else tap()


func live_passive():
	var rate = passive()
	if state.fest < 0:
		return rate
	var f = life.FEST[state.fest]
	if f[5]:
		return rate.add(team_bonus().mul(N.new(f[5])))
	if f[6]:
		return rate.add(B.total(state).mul(N.new(f[6])))
	return rate.mul(N.new(1. + f[4])) if f[4] else rate


func earn(v):
	money = money.add(v)
	total = total.add(v)
	if state.world == 1 and final_stage():
		state.quarry_done = true


func combo(chain = streak):
	var mult = 1.
	for k in R.COMBO:
		if chain >= k:
			mult = R.COMBO[k]
	return (
		mult
		* (Evo.factor(state, "chain") if mult > 1 else 1.)
		* (1.65 if chain >= 200 and state.stage >= 7 else 1.)
		* (pets.factor("combo") if chain >= 200 else 1.)
		* (pets.factor("series") if chain >= 50 else 1.)
	)


var milestone = false


func hit(r = randf()):
	if state.world == 1:
		var result = Mine.hit(self, r)
		return N.new(result[0] + result[1])
	rewards.ensure()
	streak += 1
	idle = 0
	state.taps += 1
	crit = state.taps > 1 and r < crit_chance(state.levels)
	if crit:
		state.crits += 1
	state.peak = maxi(state.peak, streak)
	if state.taps >= 4:
		state.tutorial = true
	pets.xp("crit" if crit else "tap")
	var v = live_tap().mul(N.new(combo() * (critical_power() if crit else 1)))
	if pets.mods.has("double") and randf() < pets.mods.double * .01:
		v = v.mul(N.new(2))
	milestone = false
	if extra("jubilee"):
		state.hundred_count = (state.hundred_count + 1) % U.INTERVAL
		milestone = state.hundred_count == 0
		if milestone:
			v = v.add(live_tap().mul(N.new(hundred())))
	earn(v)
	rewards.event("tap")
	rewards.event("combo", streak)
	if crit:
		rewards.event("crit")
	rewards.event("earn", v)
	return v


func tick(dt):
	if state.world == 1:
		state.playtime += dt
		Mine.tick(self, dt)
		return
	state.playtime += dt
	idle += dt
	if idle > grace():
		streak = maxi(0, streak - (floori(idle * R.DECAY) - floori((idle - dt) * R.DECAY)))
	fraction += dt
	if fraction >= 1:
		var income = N.new()
		for sec in floori(fraction):
			income = income.add(live_passive())
			if state.taps or state.fest >= 0:
				life.pulse(state)
		income = income.sub(partial_site)
		rewards.ensure()
		earn(income)
		rewards.event("earn", income)
		partial_site = N.new()
		fraction = fmod(fraction, 1.)


func current():
	return C.DENOMINATIONS[state.stage - 1]


func face(stage = state.stage):
	var v = C.DENOMINATIONS[stage - 1][0]
	if v < 1:
		return str(roundi(v * 100)) + (" kop." if state.en else " коп.")
	return str(int(v)) + " ₽"


func final_stage():
	if state.world == 1:
		return state.stage == 15 and Mine.ready(self)
	return state.stage == C.DENOMINATIONS.size()


func progress_total():
	return total.add(N.unpack(state.evolution_credit))


# Rebase the bar, never the wallet or lifetime earnings. Keep unclaimed stages.
const RC412_GOALS = [
	0,
	100,
	600,
	4500,
	120000,
	1100000,
	9400000,
	78000000,
	610000000,
	1930000000,
	6700000000,
	27000000000,
	116000000000,
	409000000000,
	1520000000000
]


func migrate_bar(goals = LEGACY_GOALS):
	var earned = progress_total()
	var i = state.stage - 1
	while i < 14 and earned.cmp(N.new(goals[i + 1])) >= 0:
		i += 1
	var next = N.new(C.DENOMINATIONS[i][4])
	var part = earned.sub(N.new(goals[i]))
	if part.m > 0:
		if i < 14:
			part = part.mul(
				N.new(
					(
						(C.DENOMINATIONS[i + 1][4] - C.DENOMINATIONS[i][4])
						/ float(goals[i + 1] - goals[i])
					)
				)
			)
		next = next.add(part)
	state.evolution_credit = next.sub(total).pack()


func remaining():
	if final_stage():
		return N.new()
	var value = N.new(C.DENOMINATIONS[state.stage][4]).sub(progress_total())
	return N.new() if value.m < 0 else value


func eligible():
	if state.world != 0:
		return false
	return not final_stage() and progress_total().cmp(N.new(C.DENOMINATIONS[state.stage][4])) >= 0


func progress():
	if final_stage() or eligible():
		return 1.
	var start = current()[4]
	var n = progress_total().sub(N.new(start)).div(N.new(C.DENOMINATIONS[state.stage][4] - start))
	return clampf(n.m * pow(1000, n.e), 0., 1.)


func evolve(expected, skip = false):
	if state.world != 0:
		return false
	if expected != state.stage or not eligible():
		return false
	rewards.ensure()
	while eligible():
		state.stage += 1
		pets.xp("evolution")
		rewards.event("evolve")
		if not skip:
			break
	rewards.repair()
	save()
	return true


func spend(cost):
	var compare = money.cmp(cost)
	if compare < 0:
		return false
	money = N.new() if compare == 0 else money.sub(cost)
	return true


func buy(i, mode = 1):
	if state.world != 0:
		return false
	if not U.valid(i) or not mode in U.MODES:
		return false
	rewards.ensure()
	var q = quote(i, mode)
	if not q.ok or not spend(q.cost):
		return false
	if i is String:
		state.extras[i] = q.level
	else:
		state.levels[i] = q.level
	pets.xp("upgrade", q.n)
	rewards.paid("shop", q.n)
	save()
	return true


func adopt():
	if state.world != 0:
		return false
	rewards.ensure()
	if state.pets.has(0) or not spend(N.new(C.COST)):
		return false
	rewards.event("spend")
	state.pets.append(0)
	state.new_pets.append(0)
	state.cat_notice = true
	if state.active.size() < state.slots:
		state.active.append(0)
	pets.refresh()
	pets.xp("new_pet")
	save()
	return true


func equip(id):
	if state.world != 0:
		return false
	if not state.pets.has(id):
		return false
	if state.active.has(id):
		state.active.erase(id)
		state.pinned.erase(id)
	elif state.active.size() < state.slots:
		state.active.append(id)
	else:
		return false
	pets.refresh()
	save()
	return true


func avatar(id):
	if id != -1 and not state.pets.has(id):
		return false
	state.avatar = id
	save()
	return true


func claim(level = 0):
	if state.world != 0:
		return false
	var received = false
	if level == 0:
		for i in range(2, state.level + 1):
			if P.claim(self, i):
				received = true
	else:
		received = P.claim(self, level)
	if received:
		save()
	return received


# Cumulative earnings survive spending. Bound the floor at the final world goal.
func progress_prize(share):
	var basis = total
	var stage_floor = N.new(LEGACY_GOALS[state.stage - 1])
	if basis.cmp(stage_floor) < 0:
		basis = stage_floor
	var limit = N.new(C.DENOMINATIONS.back()[4])
	if basis.cmp(limit) > 0:
		basis = limit
	return basis.mul(N.new(share))


func daily_reward():
	var scaled = passive().mul(N.new(R.DAILY_SECONDS))
	for option in [tap().mul(N.new(R.DAILY_TAPS)), progress_prize(R.DAILY_SHARE)]:
		if option.cmp(scaled) > 0:
			scaled = option
	scaled = scaled.mul(N.new(pets.factor("daily")))
	if scaled.e < 4:
		scaled = N.new(roundf(scaled.m * pow(1000, scaled.e) * 100) / 100)
	return N.new(R.DAILY) if scaled.cmp(N.new(R.DAILY)) < 0 else scaled


var last_gift


func gift():
	if state.world != 0:
		return false
	rewards.ensure()
	return not rewards.take([rewards.calendar()]).is_empty()


var PATH = "user://preview51rc2"


func save():
	return Store.save(self)


func restore():
	Store.restore(self)


func lifetime():
	if state.world == 1:
		return N.unpack(state.archive).add(N.unpack(state.worlds["0"].earned))
	return N.unpack(state.archive).add(total)


func rebirth(token):
	return Evo.reset(self, token)


func transition(index, now = Time.get_unix_time_from_system()):
	if (
		read_only
		or index == state.world
		or not Evo.can_visit(state, index)
		or state.away_secs
		or state.receipt
	):
		return false
	var ledger = preload("res://scripts/world_ledger.gd")
	var tmp = get_script().new(true, true)
	tmp.state.merge(state.duplicate(true), true)
	tmp.money = money
	tmp.total = total
	tmp.life.refresh(tmp.state)
	tmp.pets.refresh()
	# Settle only the already played fraction, at the departing city's live rate.
	# Inactive time starts at the portal with the ordinary passive rate.
	if state.world == 0 and fraction > 0.:
		var carry = live_passive().mul(N.new(fraction)).sub(partial_site)
		if carry.m > 0.:
			tmp.earn(carry)
	var dest = R.WORLDS[index][0]
	if not tmp.state.worlds.has(str(index)):
		if index != 1:
			return false
		ledger.first(tmp, now, dest)
	ledger.pause_world(tmp, now, R.WORLDS[state.world][0])
	if not ledger.resume_world(tmp, index, now, dest):
		return false
	if not Evo.publish(self, tmp.state, tmp.money, tmp.total, true):
		return false
	if index == 0:
		rewards.ensure()
	return true


func mine_away(now):
	if demo or state.world != 1 or not state.has("last"):
		return
	var duration = clampf(now - maxf(state.last, state.away_until), 0, state.last_limit)
	if duration <= 0:
		return
	earn(N.unpack(state.last_income).mul(N.new(duration * state.last_eff * .01)))
	state.away_until = now
	state.last = now
	save()


# Project the next level without mutating inventory, currency or save data.
func benefit(i, increment = 0):
	if i is String:
		var n = extra(i) + increment
		var point = "." if state.en else ","
		match i:
			"reserve":
				return String.num(grace(n), 4).replace(".", point) + (" s" if state.en else " с")
			"impact":
				return "×" + String.num(critical_power(n), 4).trim_suffix(".0").replace(".", point)
			"jubilee":
				return "+%d" % hundred(n) + (" taps" if state.en else " тап.")
			"shift":
				return (
					String.num(offline_limit(n) / 3600., 1).trim_suffix(".0").replace(".", point)
					+ (" h" if state.en else " ч")
				)
	var levels = state.levels.duplicate()
	levels[i] += increment
	match i:
		0:
			return tap(levels).fmt(state.en)
		1:
			return passive(levels).fmt(state.en)
		3:
			return (
				String.num(100 * crit_chance(levels), 1).trim_suffix(".0").replace(
					".", "." if state.en else ","
				)
				+ "%"
			)
		_:
			return "×" + N.decimal((1 + R.BOOST * levels[4]) * current()[5], 2, state.en)


func crit_chance(levels):
	return minf(
		.99,
		(
			minf(R.MAX_CRIT, R.CRIT + R.STEP * levels[3])
			+ (pets.mods.get("crit", 0) + Evo.value(state, "crit")) * .01
		)
	)


func team_bonus():
	return team_base().mul(team_factor())


func team_scale(raw):
	if state.rebirths == 0 or state.stage > Evo.START_TEAM.size():
		return 1.
	var base = Evo.START_TEAM[state.stage - 1]
	if raw <= base:
		return 1.
	return (base + log(1. + raw - base) * .07) / raw


func team_factor():
	return boost().mul(
		N.new(
			(
				team_scale(pets.mods.raw)
				* passive_scale()
				* Evo.factor(state, "rate")
				* life.bonus[2]
				* bank_factor()
				* pets.factor("passive")
				* pets.factor("team")
			)
		)
	)


func team_base():
	return N.new(pets.mods.raw)


# City growth also improves the return on upgrading the team and auto-clicker.
func passive_scale():
	return [1., 1., 1., 1., 1., 3., 4., 5., 6., 6., 6., 6., 6., 6., 6.][state.stage - 1]


const LEGACY_GOALS = [
	0,
	100,
	600,
	3000,
	15000,
	60000,
	360000,
	2800000,
	20800000,
	136000000,
	720000000,
	3840000000,
	16800000000,
	68000000000,
	240000000000
]
