extends RefCounted
const Check = preload("res://scripts/session_check.gd")
var trial = Check.new()
var running = false
var reports = []
var jobs = []
var original
var demo
var overlay
var stop
var restart = false
var last_second = -1


func begin(m, short = false):
	if running or not m.game.demo or m.perf.running:
		return
	original = m.normal_game
	demo = m.game
	reports.clear()
	jobs = ["D"] if short else ["base"] + Check.CASES
	running = true
	restart = false
	overlay = CanvasLayer.new()
	overlay.layer = 40
	m.add_child(overlay)
	var shield = Control.new()
	overlay.add_child(shield)
	shield.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shield.mouse_filter = Control.MOUSE_FILTER_STOP
	stop = Button.new()
	shield.add_child(stop)
	stop.add_theme_font_size_override("font_size", 39)
	stop.add_theme_font_override("font", preload("res://assets/Nunito.ttf"))
	stop.set_anchors_preset(Control.PRESET_CENTER_TOP)
	stop.size = Vector2(570, 106)
	stop.position = Vector2(shield.size.x * .5 - 285, 23)
	stop.pressed.connect(finish.bind(m))
	next(m)


func next(m):
	if jobs.is_empty():
		finish(m)
		return
	trial.prepare(m, jobs.pop_front())
	last_second = -1


func finish(m):
	if not running:
		return
	running = false
	if trial.active and trial.rows.size() > 0:
		reports.append(trial.result())
	trial.active = false
	trial.cleanup()
	overlay.queue_free()
	m.normal_game = demo
	m.start(false)
	m.normal_game = original
	demo = null
	original = null
	m.ui.open(14)


func tick(m):
	if m.perf.hidden:
		restart = true
		return
	if restart:
		restart = false
		trial.cleanup()
		trial.prepare(m, trial.scenario)
		last_second = -1
	trial.sample(m)
	if last_second != trial.rows.size():
		last_second = trial.rows.size()
		stop.text = (
			"STOP   ·   %s   ·   %d / %d s" % [trial.scenario, last_second, trial.length_s()]
		)
	if not trial.active:
		reports.append(trial.result())
		next(m)


func rate(samples, key):
	var n = 0
	var total = 0.
	for sample in samples:
		for ms in sample.get(key, []):
			n += 1
			total += ms
	return n * 1000. / maxf(total, .001)


func summary():
	var out = "EVOTAP 0.2.1 / high 60 / 5 taps/s\n"
	for r in reports:
		var rows = r.rows
		if rows.is_empty():
			continue
		var first = rows.slice(0, 20)
		var last = rows.slice(-20)
		var start = rate(first, "ms")
		var end = rate(last, "ms")
		var max_save = 0
		var frames = []
		for sample in last:
			frames.append_array(sample.ms)
		frames.sort()
		for sample in rows:
			max_save = maxi(max_save, sample.get("maxSaveUs", 0))
		var tail = last.back()
		out += (
			"%s  %.1fs  stage %d-%d  %s\n"
			% [r.case, tail.t, first[0].stage, tail.stage, tail.buffer]
		)
		out += (
			"FPS %.2f / %.2f (%+.1f%%) p95 %.1fms\n"
			% [
				start,
				end,
				100 * (end / maxf(.01, start) - 1),
				frames[ceili(.95 * frames.size()) - 1]
			]
		)
		if tail.has("raf"):
			out += "rAF %.2f / %.2f\n" % [rate(first, "raf"), rate(last, "raf")]
		out += (
			"hits %d/%d  save %.2fms  nodes %d  VP %d  cam %d\n"
			% [r.credited, r.sent, max_save * .001, tail.nodes, tail.activeViews, tail.currentCams]
		)
	return out
