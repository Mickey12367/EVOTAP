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
# Face value, finish, model, plaza, cumulative earned RUB, absolute income, RU, EN
const DENOMINATIONS = [
	[0.01, "aged_nickel", "kopeck", 0, 0, 1, "Старый двор", "Old yard"],
	[0.05, "dark_silver", "mint2", 1, 100, 1.8, "Новые лавки", "New benches"],
	[0.1, "worn_brass", "mint3", 1, 600, 3, "Ремонт дороги", "Road repairs"],
	[0.5, "brass", "mint4", 2, 3000, 6, "Светлая улица", "Bright street"],
	[1, "steel", "mint5", 2, 15000, 12, "Зелёный двор", "Green courtyard"],
	[2, "polished_steel", "mint6", 3, 60000, 25, "Площадь", "Plaza"],
	[5, "bright_metal", "mint7", 4, 250000, 55, "Банковский сквер", "Bank square"],
	[10, "gold", "mint8", 5, 1000000, 120, "Новый квартал", "New district"],
	[50, "paper", "note9", 5, 4000000, 280, "Офисный центр", "Office park"],
	[100, "paper", "note10", 5, 16000000, 650, "Торговая улица", "Market street"],
	[200, "paper", "note11", 5, 64000000, 1600, "Деловой район", "Business district"],
	[500, "paper", "note12", 6, 256000000, 4000, "Высотки", "High rises"],
	[1000, "paper", "note13", 6, 1000000000, 10000, "Мегаполис", "Metropolis"],
	[2000, "paper", "note14", 6, 4000000000, 25000, "Мраморная площадь", "Marble square"],
	[5000, "paper", "note15", 6, 16000000000, 65000, "Башня EVOTAP", "EVOTAP Tower"]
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
