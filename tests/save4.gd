extends SceneTree
const G = preload("res://scripts/game.gd")


func _initialize():
	var g = G.new()
	assert("--fixture" in OS.get_cmdline_user_args() or "--verify" in OS.get_cmdline_user_args())
	g.PATH = "user://rc4-migration-test"
	var path = "res://tests/rc3.save"
	if "--fixture" in OS.get_cmdline_user_args():
		g.money = G.N.new(1e12)
		g.total = G.N.new(1e14)
		var s = g.state
		s.pets = range(30)
		s.slots = 5
		s.stage = 13
		s.level = 41
		s.active = [6, 0, 2, 29, 25]
		s.pinned = [6, 29]
		s.avatar = 6
		s.badges = [5, 25, 30]
		s.frame = 30
		s.stars[2] = 3
		s.copies[6] = 4
		s.pet_levels[2] = 37
		s.levels[3] = 11
		s.claimed = [2, 3]
		s.xp = 842
		s.scale3d = 85
		g.pets.refresh()
		assert(g.pets.hatch(5, 10, 0))
		var file = FileAccess.open(path, FileAccess.WRITE)
		file.store_string(FileAccess.get_file_as_string(g.PATH))
	else:
		var data = FileAccess.get_file_as_string(path)
		assert(G.Store.write(g.PATH, data.strip_edges()))
		var expected = G.Store.decode(data.strip_edges())
		for j in 2:
			g.restore()
			for key in [
				"pinned",
				"stage",
				"xp",
				"level",
				"active",
				"pets",
				"avatar",
				"frame",
				"slots",
				"badges",
				"claimed",
				"receipt",
				"stars",
				"copies",
				"pet_levels",
				"history",
				"revision",
				"levels",
				"scale3d",
				"opened"
			]:
				if key in ["stars","copies","pet_levels"] and expected[key].size()==30:
					expected[key].append(1.0 if key=="pet_levels" else 0.0)
				assert(
					expected[key] == JSON.parse_string(JSON.stringify(g.state[key])),
					key + str([expected[key], g.state[key]])
				)
			assert(g.money.cmp(G.N.unpack(expected.money)) == 0)
			assert(not g.pets.hatch(5, 10, 0))
			g.save()
		print("RC3 receipt and progress PASS")
	quit()
