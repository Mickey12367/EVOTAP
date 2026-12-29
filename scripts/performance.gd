extends RefCounted
var last = 0
var refresh = 0
var stamps = []
var cooldown = 0
var queue = []
var results = []
var phase = []
var warm = 0
var start = 0
var times = []
var sent = 0
var initial = 0
var restore = []
var stop_button
var scale_3d = 1.
var running = false
var hidden = false


func reset():
	last = 0
	refresh = 0
	stamps.clear()
	cooldown = Time.get_ticks_msec() + 8000
	if running:
		warm = Time.get_ticks_usec() + 5000000
		start = 0
		times.clear()
		sent = 0


func web(js):
	if OS.has_feature("web"):
		return JavaScriptBridge.eval(js, true)


func begin(m, mode):
	if not m.game.demo or running:
		return
	var s = m.game.state
	restore = [
		s.stage,
		s.active.duplicate(),
		s.quality,
		s.auto_quality,
		s.show_fps,
		s.pets.duplicate(),
		s.slots
	]
	s.auto_quality = false
	s.show_fps = true
	results.clear()
	queue.clear()
	if mode == 2:
		for stage in [1, 7]:
			for quality in [0, 2]:
				for pets in [0, 1, 5]:
					for speed in [0, 15]:
						queue.append([stage, quality, range(pets), speed, 5])
	else:
		queue.append([s.stage, s.quality, s.active.duplicate(), -1 if mode else 0, 5])
		if not mode:
			queue.append([s.stage, s.quality, s.active.duplicate(), 15, 0])
	running = true
	m.test_hits = 0
	m.ui.open(2)
	stop_button = m.ui.button(m.ui, 300, 510, 480, 88, "b73551", finish.bind(m))
	m.ui.label(stop_button, "STOP", 0, 0, 480, 88, 40)
	next(m)


func next(m):
	if queue.is_empty():
		finish(m)
		return
	phase = queue.pop_front()
	if m.game.state.stage != phase[0]:
		m.stage_demo(phase[0])
	if m.game.state.active != phase[2]:
		m.set_team(phase[2])
	m.game.state.quality = phase[1]
	m.apply_settings()
	m.get_viewport().scaling_3d_scale = scale_3d
	warm = Time.get_ticks_usec() + phase[4] * 1000000


func finish(m):
	if not running:
		return
	running = false
	stop_button.queue_free()
	web("window.evoProbe=null")
	var s = m.game.state
	s.quality = restore[2]
	s.auto_quality = restore[3]
	s.show_fps = restore[4]
	if s.stage != restore[0]:
		m.stage_demo(restore[0])
	m.set_team(restore[1])
	s.pets = restore[5]
	s.slots = restore[6]
	m.apply_settings()
	m.ui.open(13)


func measure(m, now, dt):
	if now < warm:
		return
	if not start:
		start = now
		initial = m.game.state.taps
		web(
			"""(()=>{const a=window.evoProbe={d:[],t:performance.now()};
  function tick(){if(a!==window.evoProbe||document.hidden)return;
  const t=performance.now();a.d.push(Math.round((t-a.t)*100)/100);a.t=t;requestAnimationFrame(tick)}
  requestAnimationFrame(tick)})()"""
		)
		return
	times.append(snappedf(dt * .001, .01))
	var sec = (now - start) * .000001
	if phase[3] > 0:
		while sent < floori(minf(20, sec) * phase[3]):
			m.strike(0)
			sent += 1
	if sec < 20:
		return
	var v = m.get_viewport()
	var ordered = times.duplicate()
	ordered.sort()
	var data = {
		"version": "0.2.0",
		"stage": phase[0],
		"tier": phase[1],
		"pets": phase[2].size(),
		"tps": phase[3],
		"hits": m.game.state.taps - initial,
		"limit": m.game.state.fps,
		"window": str(v.size),
		"target3D": str(Vector2i(Vector2(v.size) * v.scaling_3d_scale)),
		"scale": snappedf(v.scaling_3d_scale, .01),
		"fps": snappedf(times.size() / sec, .01),
		"p95ms": ordered[ceili(.95 * times.size()) - 1],
		"godotMs": times.duplicate()
	}
	if OS.has_feature("web"):
		var js = web(
			(
				"""JSON.stringify({dpr:devicePixelRatio,css:[innerWidth,innerHeight],canvas:[Module.canvas.width,Module.canvas.height],rafMs:window.evoProbe.d})"""
				. replace("Module.canvas", "document.querySelector('canvas')")
			)
		)
		if js:
			data.merge(JSON.parse_string(js))
	results.append(data)
	next(m)


func report(full = false):
	var out = ""
	for item in results:
		var r = item.duplicate()
		if r.has("rafMs") and r.rafMs.size() > 0:
			r.rafFPS = snappedf(
				1000. * r.rafMs.size() / r.rafMs.reduce(func(a, b): return a + b, 0.), .01
			)
		if not full:
			for key in ["godotMs", "rafMs"]:
				if r.has(key):
					r[key] = r[key].slice(0, 6)
		out += JSON.stringify(r) + "\n"
	return out


func rate(now, duration):
	var idx = stamps.bsearch(now - duration)
	if idx > 0:
		idx -= 1
	return (stamps.size() - 1 - idx) * 1e6 / maxi(1, now - stamps[idx])


func sample(m):
	if hidden:
		return
	var now = Time.get_ticks_usec()
	var dt = now - last
	last = now
	stamps.append(now)
	while stamps.size() > 2 and stamps[1] < now - 10000000:
		stamps.pop_front()
	if running:
		measure(m, now, dt)
	if now < refresh or stamps.size() < 2:
		return
	refresh = now + 300000
	var fps = rate(now, 1000000)
	var avg = rate(now, 10000000)
	var s = m.game.state
	m.ui.diagnostics.visible = s.show_fps
	if s.show_fps:
		m.ui.diagnostics.text = (
			"MAX %d  ·  1s %.1f FPS  ·  10s %.1f  ·  %.1f ms"
			% [s.fps, fps, avg, 1000 / maxf(.001, fps)]
		)
		if running:
			stop_button.get_child(0).text = (
				"STOP   %d  /  %ds" % [results.size() + 1, ceili((warm + 20000000 - now) * .000001)]
			)
	if s.auto_quality and now / 1000 >= cooldown:
		var vp = m.get_viewport()
		var diff = -.05 if avg < s.fps * .84 else .05 if avg > s.fps * .96 else 0.
		vp.scaling_3d_scale = clampf(vp.scaling_3d_scale + diff, .65, 1.)
		cooldown = now / 1000 + 8000
