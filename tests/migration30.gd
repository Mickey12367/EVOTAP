extends SceneTree
const G = preload("res://scripts/game.gd")


func _initialize():
	for v in range(1, 5):
		var g = G.new()
		g.PATH = "user://legacy_%s_%s" % [v, Time.get_ticks_usec()]
		var data = {
			"version": v, "money": [32.5, 1], "total": [6.8, 2], "stage": 12,
			"pets": [0, 1, 2, 3, 4], "active": [0, 1, 2, 3, 4], "slots": 5,
			"pet_levels": [10, 5, 6, 8, 1], "avatar": 3, "level": 12, "xp": 80,
			"levels": [33, 22, 11, 5, 4], "quality": 2, "taps": 357
		}
		var payload = G.Store.pack(data)
		assert(G.Store.write(g.PATH, payload))
		g.restore()
		var s = g.state
		assert(s.version == 10 and s.slots == 5 and s.stage == 12 and s.active == data.active)
		assert(s.pet_levels.size() == G.C.NAMES.size() and s.pet_levels.slice(0, 5) == data.pet_levels)
		assert(s.quality == 2 and s.avatar == 3 and s.levels == data.levels)
		assert(FileAccess.get_file_as_string(g.PATH + ".pre-v10") == payload + "\n")
		var xp = s.xp
		g.restore()
		assert(s.xp == xp and g.money.cmp(G.N.new(32500)) == 0)
		print("Migration ", v, " PASS")
	quit()
