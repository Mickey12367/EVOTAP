extends RefCounted
const COST = [.25, 1., 2., 3., 5.]
const RATE = [1.28, 1.35, 1.45, 1.55, 1.65]
const TAP = .01
const AUTO = .05
const RABBIT_SHARE = .5
const BANK = .1
const BOOST = .2
const CRIT = .02
const STEP = .01
const MAX_CRIT = .8
const POWER = 5
const COMBO = {10: 1.5, 25: 2, 50: 3, 100: 5, 200: 10}
const GRACE = 1.5
const DECAY = 25
const PET = preload("res://scripts/catalog.gd").BASE
const DAILY = 2
const DAILY_SECONDS = 60.
const DAILY_TAPS = 25.
const DAILY_SHARE = .001
const TASK_SHARE = .00025
const GOAL = 100.
const SLOTS = 5
const WORLDS = [["money", "egg"], ["metal", "container"], ["space", "capsule"]]
const TABLES = {"egg": [40000, 30000, 18000, 8000, 3000, 900, 99, 1]}


static func chances(key, luck = 1.):
	var weights = []
	var total = 0.
	for i in TABLES[key].size():
		var w = TABLES[key][i] * pow(luck, i)
		weights.append(w)
		total += w
	return weights.map(func(v): return v / total)


static func roll(key, luck = 1., count = 1):
	var result = []
	var odds = chances(key, luck)
	for k in count:
		var r = randf()
		for i in odds.size():
			r -= odds[i]
			if r <= 0 or i == odds.size() - 1:
				result.append(i)
				break
	return result


const STAGES = 15


static func world_percent(stage, portion):
	return mini(100, floori(100. * (stage - 1 + portion) / (STAGES - 1)))


# Index order matches the egg weights. Only owned, modelled species appear.
const PET_NAMES = preload("res://scripts/catalog.gd").NAMES
const PET_RARITY = preload("res://scripts/catalog.gd").RARITY
const RARITY = [
	["Обычный", "Common", "738298"],
	["Необычный", "Uncommon", "159758"],
	["Редкий", "Rare", "117acf"],
	["Эпический", "Epic", "8439d8"],
	["Легендарный", "Legendary", "c77a05"],
	["Мифический", "Mythic", "e33141"],
	["Секретный", "Secret", "b344ca"]
]
