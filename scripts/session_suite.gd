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

const Phone = preload("res://scripts/phone_check.gd")
const City = preload("res://scripts/city_check.gd")
const SLOT = "user://rc502-latest.json"
const WebStore = preload("res://scripts/storage.gd")
const WEB_REPORT = "session.latest"
var report_stored = true


func store_report():
	var payload = JSON.stringify(reports)
	if OS.has_feature("web"):
		# Bound the diagnostic slot to leave room for the player's profile.
		# Keep long suites available in memory for manual JSON export.
		if payload.length() <= 262144:
			WebStore.web(WEB_REPORT, payload)
			report_stored = str(WebStore.web(WEB_REPORT)) == payload
		else:
			WebStore.web(WEB_REPORT, "")
			report_stored = false
		return
	var file = FileAccess.open(SLOT, FileAccess.WRITE)
	report_stored = file != null
	if file:
		file.store_string(payload)
		file.close()


func restore_report():
	if reports:
		return
	var raw = WebStore.web(WEB_REPORT)
	if raw == null and FileAccess.file_exists(SLOT):
		raw = FileAccess.get_file_as_string(SLOT)
	if raw is String and not raw.is_empty():
		var saved = JSON.parse_string(raw)
		if saved is Array:
			reports = saved


func begin(m, short = false, mode = 0):
	if running or not m.game.demo or m.perf.running:
		return
	trial = City.new() if mode == 3 else Phone.new() if mode else Check.new()
	original = m.normal_game
	demo = m.game
	reports.clear()
	jobs = ["D"] if short else ["base"] + Check.CASES
	if mode == 3:
		jobs = [City.RUN]
	if mode == 1:
		jobs = [Phone.RUN]
	if mode == 2:
		jobs = Phone.PAIRS.duplicate() + ["H-lite", "H0", "H-lite"]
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
	if reports:
		store_report()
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
	var out = "EVOTAP 0.5.1 RC1 / 60 / 5 taps/s (active)\n"
	for r in reports:
		var rows = r.rows
		if rows.is_empty():
			continue
		if r.case == City.RUN:
			out += City.report(rows)
		var phone = r.case == Phone.RUN or r.case.length() == 2 or r.case == "H-lite"
		var first = rows.slice(4, 6) if phone else rows.slice(0, 20)
		if first.is_empty():
			first = rows
		var last = rows.slice(9, 15) if phone and rows.size() >= 15 else rows.slice(-20)
		if r.case == City.RUN:
			first = City.window(rows, 0)
			last = City.window(rows, 2)
			if not first or not last:
				out += "STOP · %d/%d taps\n" % [r.credited, r.sent]
				continue
		var start = rate(first, "ms")
		var end = rate(last, "ms")
		var max_save = 0
		var frames = []
		for sample in last:
			frames.append_array(sample.ms)
		frames.sort()
		for sample in rows:
			max_save = maxi(max_save, sample.get("maxSaveUs", 0))
		var tail = rows.back()
		out += (
			"%s  %.1fs  stage %d-%d  %s\n"
			% [r.case, tail.t, rows[0].stage, tail.stage, tail.buffer]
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
		var raw = []
		var low = INF
		var recovery = -1.
		var reference = rate(rows.slice(4, 6), "ms")
		for row in rows:
			raw.append_array(row.ms)
			low = minf(low, row.fps)
			if phone and recovery < 0 and row.t >= 9 and row.t < 15 and row.fps >= .9 * reference:
				recovery = row.t - 8
		if r.get("worst", {}):
			var w = r.worst
			var slow = rows.filter(func(a): return a.fps == low)[0]
			out += (
				"max %.1fms %.3f–%.3f s last %s page %d visible %s · min n%d/%.3fs gaps %d\n"
				% [
					w.ms,
					w.from,
					w.to,
					w.last,
					w.page,
					str(w.visible),
					slow.frames,
					slow.span,
					slow.skipped
				]
			)
		raw.sort()
		out += (
			"min %.1f p50/95/99 %.1f/%.1f/%.1f >33/50 %.1f%%/%.1f%%\n"
			% [
				low,
				raw[ceili(.5 * raw.size()) - 1],
				raw[ceili(.95 * raw.size()) - 1],
				raw[ceili(.99 * raw.size()) - 1],
				100. * raw.filter(func(x): return x > 33.3).size() / raw.size(),
				100. * raw.filter(func(x): return x > 50.).size() / raw.size()
			]
		)
		if phone:
			out += (
				"pre 4–6s / post 9–15s · rec90 %.1fs (-1 n/a) end %.1f FPS\n"
				% [recovery, rate(rows.slice(-7), "ms")]
			)
		if phone or r.case == City.RUN:
			if first[0].has("web") and first[0].web:
				var meta = first[0].web
				out += (
					"CSS %s DPR %.1f · 3D %s · %.0f%% MSAA %d auto %s\n"
					% [
						meta.css,
						meta.dpr,
						first[0].buffer,
						100 * first[0].scale,
						first[0].msaa,
						first[0].auto
					]
				)
		if tail.has("raf"):
			out += "rAF %.2f / %.2f\n" % [rate(first, "raf"), rate(last, "raf")]
		out += (
			"hits %d/%d  save %.2fms  nodes %d  VP %d  cam %d\n"
			% [r.credited, r.sent, max_save * .001, tail.nodes, tail.activeViews, tail.currentCams]
		)
	return out
