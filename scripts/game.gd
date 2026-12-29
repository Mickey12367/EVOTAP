extends RefCounted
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
var state = {
	"version": 5,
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


func price(i):
	return U.price(i, int(state.levels[i])).mul(discount())


func discount():
	return N.new(1 - pets.mods.get("discount", 0) * .01)


func quote(i, mode = 1):
	return U.quote(self, i, mode)


func boost(levels = state.levels):
	return N.unpack(state.global).mul(
		N.new((1 + R.BOOST * levels[4]) * current()[5] * pets.factor("all"))
	)


func tap(levels = state.levels):
	return boost(levels).mul(N.new(R.TAP * (1 + levels[0]) * pets.factor("tap")))


func passive(levels = state.levels):
	var raw = pets.income + R.AUTO * levels[1] * pets.factor("auto")
	return boost(levels).mul(
		N.new(raw * (1 + R.BANK * levels[2] * pets.factor("bank")) * pets.factor("passive"))
	)


func earn(v):
	money = money.add(v)
	total = total.add(v)


func combo():
	var mult = 1.
	for k in R.COMBO:
		if streak >= k:
			mult = R.COMBO[k]
	return (
		mult
		* (pets.factor("combo") if streak >= 200 else 1.)
		* (pets.factor("series") if streak >= 50 else 1.)
	)


func hit(r = randf()):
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
	var v = tap().mul(N.new(combo() * (R.POWER * pets.factor("power") if crit else 1)))
	if pets.mods.has("double") and randf() < pets.mods.double * .01:
		v = v.mul(N.new(2))
	earn(v)
	return v


func tick(dt):
	state.playtime += dt
	idle += dt
	if idle > R.GRACE * pets.factor("grace"):
		streak = maxi(0, streak - (floori(idle * R.DECAY) - floori((idle - dt) * R.DECAY)))
	fraction += dt
	if fraction >= 1:
		earn(passive().mul(N.new(floorf(fraction))))
		fraction = fmod(fraction, 1.)


func current():
	return C.DENOMINATIONS[state.stage - 1]


func face(stage = state.stage):
	var v = C.DENOMINATIONS[stage - 1][0]
	if v < 1:
		return str(roundi(v * 100)) + (" kop." if state.en else " коп.")
	return str(int(v)) + " ₽"


func final_stage():
	return state.stage == C.DENOMINATIONS.size()


func remaining():
	if final_stage():
		return N.new()
	var value = N.new(C.DENOMINATIONS[state.stage][4]).sub(total)
	return N.new() if value.m < 0 else value


func eligible():
	return not final_stage() and total.cmp(N.new(C.DENOMINATIONS[state.stage][4])) >= 0


func progress():
	if final_stage() or eligible():
		return 1.
	var start = current()[4]
	var n = total.sub(N.new(start)).div(N.new(C.DENOMINATIONS[state.stage][4] - start))
	return clampf(n.m * pow(1000, n.e), 0., 1.)


func evolve(expected, skip = false):
	if expected != state.stage or not eligible():
		return false
	while eligible():
		state.stage += 1
		pets.xp("evolution")
		if not skip:
			break
	save()
	return true


func spend(cost):
	var compare = money.cmp(cost)
	if compare < 0:
		return false
	money = N.new() if compare == 0 else money.sub(cost)
	return true


func buy(i, mode = 1):
	if i < 0 or i >= 5 or not mode in U.MODES:
		return false
	var q = quote(i, mode)
	if not q.ok or not spend(q.cost):
		return false
	state.levels[i] = q.level
	pets.xp("upgrade", q.n)
	save()
	return true


func adopt():
	if state.pets.has(0) or not spend(N.new(C.COST)):
		return false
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


func daily_reward():
	var scaled = passive().mul(N.new(R.DAILY_SECONDS * pets.factor("daily")))
	if scaled.e < 4:
		scaled = N.new(roundf(scaled.m * pow(1000, scaled.e) * 100) / 100)
	return N.new(R.DAILY) if scaled.cmp(N.new(R.DAILY)) < 0 else scaled


var last_gift


func gift():
	var day = floori(Time.get_unix_time_from_system() / 86400)
	if state.gift >= day:
		return false
	state.gift = day
	last_gift = daily_reward()
	earn(last_gift)
	save()
	return true


var PATH = "user://evotap"


func save():
	Store.save(self)


func restore():
	Store.restore(self)


# Future unlocks only. No navigation into unfinished worlds in v0.1.
func rebirth(factor):
	state.rebirths += 1
	state.global = N.unpack(state.global).mul(factor).pack()
	money = N.new()
	state.levels = [0, 0, 0, 0, 0]
	save()


func transition(index, bonus):
	if index < 0 or index >= R.WORLDS.size() or index == state.world:
		return
	state.worlds[str(int(state.world))] = [
		money.pack(), total.pack(), state.levels.duplicate(), state.stage
	]
	var key = str(index)
	if not state.worlds.has(key):
		state.global = N.unpack(state.global).mul(bonus).pack()
		state.worlds[key] = [[0, 0], [0, 0], [0, 0, 0, 0, 0], 1]
	var snapshot = state.worlds[key]
	state.world = index
	money = N.unpack(snapshot[0])
	total = N.unpack(snapshot[1])
	state.levels = snapshot[2].duplicate()
	state.stage = snapshot[3]
	save()


# Project the next level without mutating inventory, currency or save data.
func benefit(i, increment = 0):
	var levels = state.levels.duplicate()
	levels[i] += increment
	match i:
		0:
			return tap(levels).fmt()
		1:
			return passive(levels).fmt()
		2:
			return "+%d%%" % roundi(levels[2] * R.BANK * 100)
		3:
			return "%d%%" % roundi(100 * crit_chance(levels))
		_:
			return (
				"×"
				+ String.num((1 + R.BOOST * levels[4]) * current()[5], 2).trim_suffix(".0").replace(
					".", ","
				)
			)


func crit_chance(levels):
	return minf(.99, minf(R.MAX_CRIT, R.CRIT + R.STEP * levels[3]) + pets.mods.get("crit", 0) * .01)


func team_bonus():
	return team_base().mul(team_factor())


func team_factor():
	return boost().mul(
		N.new(
			(
				(1 + R.BANK * state.levels[2] * pets.factor("bank"))
				* pets.factor("passive")
				* pets.factor("team")
			)
		)
	)


func team_base():
	return N.new(pets.mods.raw)
