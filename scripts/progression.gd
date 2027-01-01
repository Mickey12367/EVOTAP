extends RefCounted
const N = preload("res://scripts/big.gd")
const CAP = 100
const BASE = 100
const EXPONENT = 1.45
const XP = {
	"tap": 1,
	"crit": 3,
	"upgrade": 10,
	"new_pet": 50,
	"pet_level": 15,
	"first_business": 100,
	"evolution": 150
}
const FUTURE = {40: ["Улучшения", "Upgrades"], 75: ["Особый питомец", "Exclusive pet"]}


static func need(level):
	return roundi(BASE * pow(level, EXPONENT))


static func gain(s, amount):
	if amount <= 0 or s.level >= CAP:
		return
	if s.get("perks", {}).has("xp"):
		var v = amount * preload("res://scripts/evolution.gd").factor(s, "xp") + s.mentor_rest
		amount = floori(v + .00000001)
		s.mentor_rest = maxf(0., v - amount)
	s.xp += amount
	while s.level < CAP and s.xp >= need(s.level):
		s.xp -= need(s.level)
		s.level += 1
	if s.level == CAP:
		s.xp = 0


static func event(s, key, count = 1):
	gain(s, XP.get(key, 0) * count)


static func quest(s, xp):
	gain(s, clampi(xp, 50, 500))


static func pending(s):
	return maxi(0, s.level - 1 - s.claimed.size())


static func reward(g, level):
	var tap_value = g.tap().mul(N.new(25))
	var passive_value = g.passive().mul(N.new(10))
	var base = passive_value if passive_value.cmp(tap_value) > 0 else tap_value
	var award = base.mul(N.new(1. + .1 * level))
	if not g.final_stage():
		var cap = N.new((g.C.DENOMINATIONS[g.state.stage][4] - g.current()[4]) * .1)
		if award.cmp(cap) > 0:
			return cap
	return award


static func claim(g, level):
	var s = g.state
	if level < 2 or level > s.level or s.claimed.has(level):
		return false
	s.claimed.append(level)
	g.earn(reward(g, level))
	return true
