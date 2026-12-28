extends RefCounted
# Indices 0,1,2 are permanent save identifiers.
const NAMES = [
	["Рыжик", "Ginger"],
	["Плюша", "Fluffy"],
	["Чип", "Chip"],
	["Луна", "Luna"],
	["Мухтар", "Mukhtar"]
]
const BREEDS = [
	["Дворовый кот", "Domestic tabby"],
	["Корги", "Corgi"],
	["Сирийский хомяк", "Syrian hamster"],
	["Шотландская вислоухая", "Scottish Fold"],
	["Немецкая овчарка", "German shepherd"]
]
const RARITY = [0, 1, 1, 2, 3]
const BASE = [.05, .02, .03, .12, .25]
const COST = 5
const MAX_PET_LEVEL = 50
const MESH = ["ginger", "corgi", "chip", "luna", "shepherd"]
const SIZE = [1., 1.08, .72, 1., 1.12]
const SPEED = [.71, .89, .97, .56, .94]
const RADIUS = [.89, .9, .55, .88, 1.15]
const DENOMINATIONS = [
	[.01, "aged_nickel", "kopeck", 0],
	[.05, "dark_silver", "", 1],
	[.10, "worn_brass", "", 1],
	[.50, "brass", "", 2],
	[1, "steel", "", 2],
	[2, "polished_steel", "", 3],
	[5, "bright_metal", "coin", 4],
	[10, "gold", "", 5],
	[50, "paper", "", 5],
	[100, "paper", "", 5],
	[200, "paper", "", 5],
	[500, "paper", "", 6],
	[1000, "paper", "", 6],
	[2000, "paper", "", 6],
	[5000, "paper", "", 6]
]
const PLAZAS = [
	"worn_concrete", "repaired_concrete", "pavers", "stone", "decorative", "marble", "gilded"
]
const FUTURE_UPGRADES = [
	"double_tap",
	"luck",
	"combo",
	"magnet",
	"golden_touch",
	"deposit",
	"investments",
	"offline",
	"training",
	"entrepreneurship"
]
const BUSINESS = [
	["lemonade", 2, "Ларёк с лимонадом", "Lemonade stand", 50, 0.2],
	["news", 5, "Газетный киоск", "Newsstand", 350, 1.1],
	["coffee", 10, "Кофейня", "Coffee shop", 2500, 7],
	["grocery", 15, "Продуктовый магазин", "Grocery store", 18000, 45],
	["wash", 20, "Автомойка", "Car wash", 90000, 170],
	["bakery", 25, "Пекарня", "Bakery", 350000, 570],
	["food", 30, "Ресторан", "Restaurant", 1500000, 2000],
	["market", 40, "Супермаркет", "Supermarket", 12000000, 14000],
	["mall", 50, "Торговый центр", "Shopping mall", 85000000, 90000],
	["builder", 60, "Строительная компания", "Construction firm", 600000000, 550000],
	["factory", 70, "Завод", "Factory", 4000000000, 3000000],
	["bank", 80, "Банк", "Bank", 30000000000, 18000000],
	["oil", 90, "Нефтяная компания", "Oil company", 210000000000, 120000000],
	["corp", 100, "Международная корпорация", "Global corporation", 1500000000000, 750000000]
]


static func business(row, level):
	return {
		"id": row[0],
		"name": [row[2], row[3]],
		"required": row[1],
		"eligible": level >= row[1],
		"cost": row[4],
		"base_income": row[5],
		"level": 0,
		"rate": 1.45,
		"max_level": 100,
		"plot": "plot_" + row[0],
		"upgrades": ["staff", "equipment", "capacity"],
		"owned": false
	}


static func available_at(level):
	for row in BUSINESS:
		if row[1] == level:
			return business(row, level)
	return null


static func visible(owned):
	var ids = []
	for id in NAMES.size():
		if RARITY[id] != 6 or owned.has(id):
			ids.append(id)
	return ids
