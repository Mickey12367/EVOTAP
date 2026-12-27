extends RefCounted
const N = preload("res://scripts/big.gd")
const R = preload("res://scripts/rules.gd")
var money = N.new()
var total = N.new()
var demo = false
var streak = 0
var idle = 0.
var crit = false
var fraction = 0.
var state = {
	"version": 2,
	"levels": [0, 0, 0, 0, 0],
	"taps": 0,
	"pets": [0],
	"active": [0],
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


func _init(show = false):
	demo = show
	if OS.has_feature("web"):
		state.quality = 0
	if demo:
		money = N.new(8640)
		total = N.new(68000)
		state.pets = [0, 1, 2]
		state.active = [0, 1, 2]


func price(i):
	var x = N.new(650 if demo and i == 0 else R.COST[i])
	var base = N.new(R.RATE[i])
	var n = int(state.levels[i])
	while n > 0:
		if n % 2:
			x = x.mul(base)
		n >>= 1
		base = base.mul(base)
	if x.e < 2:
		return N.new(roundf(x.m * pow(1000, x.e) * 100) / 100)
	return x


func boost(levels = state.levels):
	return N.unpack(state.global).mul(N.new(1 + R.BOOST * levels[4]))


func tap(levels = state.levels):
	return boost(levels).mul(N.new((25 if demo else R.TAP) * (1 + levels[0])))


func passive(levels = state.levels):
	var v = 119.94 if demo else 0.
	for i in state.active:
		v += R.PET[int(i)]
	return boost(levels).mul(N.new((v + R.AUTO * levels[1]) * (1 + R.BANK * levels[2])))


func earn(v):
	money = money.add(v)
	total = total.add(v)


func combo():
	var mult = 1.
	for k in R.COMBO:
		if streak >= k:
			mult = R.COMBO[k]
	return mult


func hit(r = randf()):
	streak += 1
	idle = 0
	state.taps += 1
	crit = r < crit_chance(state.levels)
	var v = tap().mul(N.new(combo() * (R.POWER if crit else 1)))
	earn(v)
	return v


func tick(dt):
	idle += dt
	if idle > R.GRACE:
		streak = maxi(0, streak - (floori(idle * R.DECAY) - floori((idle - dt) * R.DECAY)))
	fraction += dt
	if fraction >= 1:
		earn(passive().mul(N.new(floorf(fraction))))
		fraction = fmod(fraction, 1.)


func progress():
	var n = total.div(N.new(100000 if demo else R.GOAL))
	return 1. if n.e > 0 else minf(1, n.m * pow(1000, n.e))


func buy(i):
	var cost = price(i)
	if money.cmp(cost) < 0:
		return false
	money = money.sub(cost)
	state.levels[i] += 1
	save()
	return true


func gift():
	var day = floori(Time.get_unix_time_from_system() / 86400)
	if state.gift >= day:
		return false
	state.gift = day
	earn(N.new(R.DAILY))
	save()
	return true


var PATH = "user://evotap"


func save():
	if demo:
		return
	state.money = money.pack()
	state.total = total.pack()
	state.last = Time.get_unix_time_from_system()
	var raw = JSON.stringify(state, "", true, true)
	var checksum = raw.sha256_text()
	if OS.has_feature("web") and PATH == "user://evotap":
		# IDBFS flushes asynchronously. Keep the latest purchase through an immediate reload.
		var payload = JSON.stringify(checksum + "\n" + raw)
		(
			JavaScriptBridge
			. eval(
				(
					"""(function(){try {
				localStorage.setItem('EVOTAP.save.v2', %s);
			} catch(e) { /* Safari may restrict storage. Keep the normal file path. */ }})()"""
					% payload
				)
			)
		)
	for suffix in ["", ".bak"]:
		var f = FileAccess.open(PATH + suffix, FileAccess.WRITE)
		if f:
			f.store_line(checksum)
			f.store_line(raw)
			f.close()


func decode_save(checksum, raw):
	if raw.sha256_text() != checksum:
		return null
	var data = JSON.parse_string(raw)
	if (
		not data is Dictionary
		or not data.has_all(["money", "total", "version"])
		or data.version > 2
	):
		return null
	return data


func restore():
	if demo:
		return
	var data = null
	for suffix in ["", ".bak"]:
		var f = FileAccess.open(PATH + suffix, FileAccess.READ)
		if f:
			var checksum = f.get_line()
			data = decode_save(checksum, f.get_line())
			if data != null:
				break
	if OS.has_feature("web") and PATH == "user://evotap":
		var payload = (
			JavaScriptBridge
			. eval(
				"""(function(){try{return localStorage.getItem('EVOTAP.save.v2')}catch(e){return null}})()"""
			)
		)
		if payload is String:
			var lines = payload.split("\n", true, 1)
			if lines.size() == 2:
				var backup = decode_save(lines[0], lines[1])
				if backup != null and (data == null or backup.get("last", 0) > data.get("last", 0)):
					data = backup
	if data == null:
		return
	state.merge(data, true)
	if state.version == 1:
		state.active = state.pets.slice(0, R.SLOTS)
	state.version = 2
	money = N.unpack(state.money)
	total = N.unpack(state.total)


# Future unlocks only. No navigation into unfinished worlds in v0.1.
func rebirth(factor):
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
			return "×" + String.num(1 + R.BOOST * levels[4], 2).trim_suffix(".0").replace(".", ",")


func crit_chance(levels):
	return minf(R.MAX_CRIT, R.CRIT + R.STEP * levels[3])


func team_bonus():
	var sum = 0.
	for id in state.active:
		sum += R.PET[int(id)]
	return N.new(sum).mul(boost()).mul(N.new(1 + R.BANK * state.levels[2]))
