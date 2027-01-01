# Run inside the 0.4.2 RC2 source tree with an isolated XDG_DATA_HOME.
extends SceneTree


func _initialize():
	var g = load("res://scripts/game.gd").new()
	var s = g.state
	assert(s.version == 10)
	s.level = 91
	s.xp = 442
	s.taps = 12257
	s.claimed = [2, 3, 4, 5]
	s.slots = 5
	s.active = [0, 1, 2, 3, 4]
	s.pets = range(31)
	s.avatar = 3
	s.stars[2] = 4
	s.pinned = [1, 3]
	s.tutorial = true
	s.volume = 0
	s.stage = 15
	s.pet_levels[2] = 38
	s.levels = [58, 50, 82, 17, 14]
	s.tokens = 42
	s.book.visits = 12
	s.gift = s.book.day
	s.businesses = {"coffee": 15}
	s.directors = {"coffee": 2}
	s.last_site = "coffee"
	s.legacy_bank = 8.2
	s.last = 0.
	s.total = [2.09, 4]
	s.money = [12., 2]
	s.evolution_credit = [12, 0]
	s.fest = 1
	s.fest_left = 15
	s.frame = 25
	s.badges = [5, 10, 15, 20, 25]
	g.pets.refresh()
	var payload = g.Store.pack(s)
	assert(g.Store.write("res://build/legacy50.save", payload))
	quit()
