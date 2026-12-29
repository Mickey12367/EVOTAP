extends "res://scripts/session_check.gd"
# Keep the scripted D input in session_check unchanged.
const RUN = "E-iPhone"
const PAIRS = ["H0", "L0", "H+", "L+", "Hx", "Lx", "Lx", "Hx", "L+", "H+", "L0", "H0"]
var lite = false


func prepare(m, key):
	super(m, key)
	var home = m.game
	home.state.stage = 1
	home.state.level = 1
	home.state.levels.fill(0)
	home.state.pets = []
	home.state.active = []
	home.money = home.N.new()
	home.total = home.N.new()
	home.pets.refresh()
	m.switch_mode()
	var s = m.game.state
	s.show_fps = true
	s.vibrate = false
	s.quality = 0 if key.begins_with("L") or key == RUN else 2
	m.apply_settings()
	m.game.pets.rng.seed = 301
	lite = key == "H-lite"
	events = [[2, "settings"], [3, "high"], [4, "close"], [7, "gift"], [8, "claim"]]
	if key == RUN:
		events.append_array(
			[
				[15, "team"],
				[16, "best"],
				[17, "equip"],
				[18, "eggs"],
				[19, "one"],
				[22, "done"],
				[23, "ten"],
				[26, "done"],
				[27, "chip"],
				[28, "train"],
				[29, "close"],
				[31, "catalog"],
				[32, "unlock"],
				[33, "big"],
				[34, "close"],
				[42, "menu"],
				[43, "back"]
			]
		)
	else:
		if key.ends_with("0") or lite:
			events.resize(3)
		elif key.ends_with("x"):
			events[4][1] = "close"
	prev = Time.get_ticks_usec() + 5000000


func length_s():
	return 55 if scenario == RUN else 18


func target_hits(sec):
	var total = minf(sec, 2.) + clampf(sec - 4., 0., 3.)
	if scenario == RUN:
		total += clampf(sec - 8., 0., 7.) + clampf(sec - 34., 0., 8.) + clampf(sec - 43., 0., 12.)
	else:
		total += clampf(sec - 8., 0., 10.)
	return floori(total * 5.)


func action(m, kind):
	var u = m.ui
	var g = m.game
	match kind:
		"settings":
			u.open(7)
		"high":
			if g.state.quality != 2:
				u.set_quality(2)
		"best":
			u.set_tab(5)
		"equip":
			u.panel.set_team(g.pets.best(g.pets.selected_goal))
		"eggs":
			u.set_tab(2)
		"one", "ten":
			u.panel.buy(0, 1 if kind == "one" else 10, g.state.revision)
		"done":
			u.panel.done()
		"chip":
			u.panel.choose(2)
		"train":
			u.panel.train(2)
		"catalog":
			u.open(18)
		"unlock":
			u.panel.unlock()
		"big":
			u.panel.set_team([4, 25, 27, 28, 29])
		"back":
			m.switch_mode()
		_:
			super(m, kind)


func resources(m):
	if not lite:
		return super(m)
	return {
		"stage": m.game.state.stage,
		"buffer": str(m.get_viewport().size),
		"nodes": 0,
		"activeViews": 0,
		"currentCams": 0
	}
