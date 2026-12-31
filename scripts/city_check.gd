extends "res://scripts/session_check.gd"
const RUN = "I-City"


func prepare(m, key):
	super(m, key)
	var g = m.game
	var s = g.state
	s.stage = 12
	s.level = 65
	s.businesses = {"coffee": 25, "hotel": 10, "mall": 10}
	s.last_site = "hotel"
	s.directors = {"hotel": 0, "mall": 1}
	s.active = [0, 2, 4, 8, 7]
	s.pets = s.active.duplicate()
	s.slots = 5
	s.scale3d = 90
	s.fest = 0
	s.fest_left = 110
	s.playtime = 0.
	s.tips = ["veteran"]
	g.life.refresh(s)
	g.pets.refresh()
	g.total = g.N.new(g.C.DENOMINATIONS[11][4])
	m.ui.shown_level = s.level
	m.rebuild()
	events = [[20., "night"], [40., "day"]]
	prev = Time.get_ticks_usec() + 5000000


func action(m, kind):
	m.game.state.playtime = 900. if kind == "night" else 0.


func resources(m):
	var r = super(m)
	r.light = m.world.street.night
	r.walkers = m.world.street.count
	r.cars = m.world.street.cars.size()
	r.signal = m.world.street.phase
	return r


func target_hits(sec):
	return mini(300, floori(sec * 5.))


func length_s():
	return 60


# Use the midpoint, so the sample ending just after a light change still
# describes the previous second. The same windows feed the overall summary.
static func window(rows, i):
	return rows.filter(func(r): return mini(2, floori((r.t - .5 * r.span) / 20.)) == i)


static func report(rows):
	var output = "Stage 12 · high 90% · 5 pets · 5 taps/s\n"
	for i in 3:
		var frames = []
		var raf = []
		var calls = 0.
		var n = 0
		for r in window(rows, i):
			frames.append_array(r.ms)
			raf.append_array(r.get("raf", []))
			n += 1
			calls += r.calls
		if not frames:
			continue
		frames.sort()
		var rate = 1000. * frames.size() / frames.reduce(func(a, b): return a + b, 0.)
		output += (
			"%s %.1f FPS · p95 %.1fms · calls %.0f"
			% [
				["day", "night", "return"][i],
				rate,
				frames[ceili(.95 * frames.size()) - 1],
				calls / n
			]
		)
		if raf:
			output += (
				" · rAF %.1f"
				% (1000. * raf.size() / maxf(1., raf.reduce(func(a, b): return a + b, 0.)))
			)
		output += "\n"
	return output
