extends Node
# Manual UI probe. No game mutations, no automatic input or writes.
var samples = {}
var gestures = 0
var mistakes = 0
var attempts = 0
var worst = 0.
var context = ""
var event = "F"
var prev = 0

var ui
var begin = 0


func mark(key):
	event = key


func record(key, value):
	if not samples.has(key):
		samples[key] = []
	samples[key].append(value)


func after_draw(key, start):
	RenderingServer.frame_post_draw.connect(
		func():
			if is_inside_tree():
				record(key, (Time.get_ticks_usec() - start) * .001),
		CONNECT_ONE_SHOT
	)


func _input(e):
	if (
		(e is InputEventScreenTouch or (e is InputEventMouseButton and e.device != -1))
		and e.pressed
	):
		mark("down %d/%d" % [ui.page, ui.tab])
		after_draw("press", Time.get_ticks_usec())


func _process(_dt):
	var now = Time.get_ticks_usec()
	if prev and (now - prev) * .001 > worst:
		worst = (now - prev) * .001
		context = event
	prev = now


func summary():
	var out = (
		"0.5.1 RC2 F · swipes %d · purchases %d · on drag %d\nmax frame %.1f ms @ %s\nGodot – frame_post_draw ms p50/95/max\n"
		% [gestures, attempts, mistakes, worst, context]
	)
	for k in samples:
		var a = samples[k].duplicate()
		a.sort()
		out += (
			"%s n%d %.1f/%.1f/%.1f\n"
			% [k, a.size(), a[ceili(.5 * a.size()) - 1], a[ceili(.95 * a.size()) - 1], a.back()]
		)
	return out


func publish():
	if OS.has_feature("web"):
		var row = {
			"egg": ui.pc.egg,
			"qty": ui.pc.batch,
			"gestures": gestures,
			"bought": attempts,
			"report": summary(),
			"page": ui.page,
			"revision": ui.state.revision,
			"opened": ui.state.opened,
			"ready": ui.page == 15 and ui.panel.opened
		}
		JavaScriptBridge.eval("window.evoF=" + JSON.stringify(row), true)
