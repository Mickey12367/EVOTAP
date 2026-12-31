extends RefCounted
# Simulation uses actual popup callbacks and a non-persistent normal profile.
const CASES = ["A", "B", "C-close", "C-claim", "D", "E"]
var events = []
var rows = []
var intervals = []
var marks = []
var started = 0
var prev = 0
var worst = {}
var sent = 0
var credited = 0
var scenario = ""
var active = false
var raf = false
var sandbox_path = ""


class TrialGame:
	extends "res://scripts/game.gd"
	var write_us = 0
	var max_us = 0

	func save():
		var t = Time.get_ticks_usec()
		super()
		var dt = Time.get_ticks_usec() - t
		write_us += dt
		max_us = maxi(max_us, dt)


func cleanup():
	if raf:
		JavaScriptBridge.eval("window.evoSession=null; if(window.rcStop)window.rcStop()", true)
		raf = false
	if sandbox_path != "":
		for suffix in ["", ".bak"]:
			var file = sandbox_path + suffix
			if FileAccess.file_exists(file):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	sandbox_path = ""


func prepare(m, key):
	scenario = key
	active = true
	started = 0
	sent = 0
	credited = 0
	rows = []
	worst = {}
	intervals = []
	marks = []
	events = []
	var g = TrialGame.new()
	sandbox_path = "user://trial-" + str(Time.get_ticks_usec()) + "-" + str(g.get_instance_id())
	g.PATH = sandbox_path

	g.state.merge(
		{
			"stage": 5,
			"level": 7,
			"pets": [0],
			"active": [0],
			"levels": [39, 23, 13, 0, 15],
			"quality": 2,
			"fps": 60,
			"auto_quality": false,
			"show_fps": true,
			"tutorial": true,
			"cat_notice": true,
			"vibrate": false,
			"en": m.game.state.en
		},
		true
	)
	g.total = g.N.new(g.C.DENOMINATIONS[5][4]-6100 if key == "D" else g.C.DENOMINATIONS[4][4]+18900)
	g.money = g.N.new(1860)
	g.pets.refresh()
	m.normal_game = g
	m.start(false)
	m.autosave = 0
	if key == "D":
		events.append_array(
			[[22, "menu"], [23, "demo"], [28, "menu"], [29, "back"], [34, "shop"], [38, "close"]]
		)
	if key in ["B", "D"]:
		events.append_array([[48, "team"], [49, "preview"], [52, "close"]])
	if key in ["C-close", "C-claim", "D"]:
		events.append_array([[57, "gift"], [58, "close" if key == "C-close" else "claim"]])
	if key == "D":
		events.append_array([[85, "growth"], [86, "advance"]])
	if key == "E":
		for i in 20:
			var t = 21 + 2 * i if i < 12 else 90 + 2 * (i - 12)
			events.append_array([[t, "team"], [t + .4, "preview"], [t + 1.45, "close"]])
	prev = Time.get_ticks_usec() + 5000000


func action(m, kind):
	match kind:
		"menu":
			m.ui.open(4)
		"demo", "back":
			m.switch_mode()
			m.game.state.quality = 2
			m.game.state.show_fps = true
			m.apply_settings()
		"shop":
			m.ui.open(0)
		"team":
			m.ui.open(1)
		"preview":
			m.ui.select_pet(0)
		"close":
			m.ui.open(2)
		"gift":
			m.ui.open(5)
		"claim":
			m.ui.claim()
		"growth":
			m.ui.open(3)
		"advance":
			m.advance(5, false)


func resources(m):
	var root = m.get_tree().root
	var views = root.find_children("*", "SubViewport", true, false)
	var cams = root.find_children("*", "Camera3D", true, false)
	var materials = {}
	for n in root.find_children("*", "GeometryInstance3D", true, false):
		if n.material_override:
			materials[n.material_override] = true
	var vp = m.get_viewport()
	var web = {}
	if OS.has_feature("web"):
		web = (
			JSON
			. parse_string(
				(
					JavaScriptBridge
					. eval(
						"""JSON.stringify({dpr:devicePixelRatio,css:[innerWidth,innerHeight],canvas:[document.querySelector('canvas').width,document.querySelector('canvas').height],viewports:window.rcViews||{}})""",
						true
					)
				)
			)
		)
	var scenes = m.find_children("*", "Skeleton3D", true, false)
	var shown = scenes.filter(func(n): return n.is_visible_in_tree()).size()
	return {
		"web": web,
		"window": str(vp.size),
		"msaa": vp.msaa_3d,
		"auto": m.game.state.auto_quality,
		"sound": m.audio.players.filter(func(n): return n.playing).size(),
		"objects": Performance.get_monitor(Performance.OBJECT_COUNT),
		"drawn": Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		"animating":
		(
			root
			. find_children("*", "AnimationPlayer", true, false)
			. filter(func(n): return n.is_playing())
			. size()
		),
		"nodes": m.get_tree().get_node_count(),
		"views": views.size(),
		"activeViews":
		(
			(
				views
				. filter(func(v): return v.render_target_update_mode != SubViewport.UPDATE_DISABLED)
				. size()
			)
			+ 1
		),
		"cameras": cams.size(),
		"currentCams": cams.filter(func(c): return c.current).size(),
		"shownRigs": shown,
		"hiddenRigs": scenes.size() - shown,
		"materials": materials.size(),
		"timers": root.find_children("*", "Timer", true, false).size(),
		"tweens": m.get_tree().get_processed_tweens().size(),
		"players": root.find_children("*", "AnimationPlayer", true, false).size(),
		"particles": root.find_children("*", "GPUParticles3D", true, false).size(),
		"effects": m.effects.filter(func(e): return e.life > 0).size(),
		"calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"bytes": OS.get_static_memory_usage(),
		"scale": vp.scaling_3d_scale,
		"buffer": str(Vector2i(Vector2(vp.size) * vp.scaling_3d_scale)),
		"stage": m.game.state.stage,
		"tier": m.world.quality,
		"cap": Engine.max_fps,
		"page": m.ui.page,
		"resizeHandlers": vp.size_changed.get_connections().size()
	}


func sample(m):
	var now = Time.get_ticks_usec()
	if now < prev:
		return
	if started == 0:
		started = now
		prev = now
		raf = OS.has_feature("web") and scenario != "H-lite"
		if raf:
			(
				JavaScriptBridge
				. eval(
					"""(()=>{const a=window.evoSession={frames:[],t:0};const gl=document.querySelector('canvas').getContext('webgl2');window.rcViews={};if(gl){const old=gl.viewport;gl.viewport=function(x,y,w,h){if(h>150)window.rcViews[w+'x'+h]=1;return old.call(this,x,y,w,h)};window.rcStop=()=>{gl.viewport=old;window.rcStop=null}};function frame(){if(a!==window.evoSession)return;const t=performance.now();if(a.t)a.frames.push(Math.round((t-a.t)*100)/100);a.t=t;requestAnimationFrame(frame)}requestAnimationFrame(frame)})()""",
					true
				)
			)
		return
	var sec = (now - started) * .000001
	var dt = (now - prev) * .001
	if dt > worst.get("ms", 0.):
		worst = {
			"ms": dt,
			"from": sec - dt * .001,
			"to": sec,
			"last": marks.back()[1] if marks else "start",
			"page": m.ui.page,
			"stage": m.game.state.stage,
			"visible": not JavaScriptBridge.eval("document.hidden", true) if raf else null
		}
	intervals.append(dt)
	prev = now
	var target = target_hits(sec)
	while sent < target:
		var count = m.game.state.taps
		m.strike(0)
		credited += m.game.state.taps - count
		sent += 1
	while not events.is_empty() and events[0][0] <= sec:
		var ev = events.pop_front()
		var t = Time.get_ticks_usec()
		action(m, ev[1])
		marks.append([snappedf(sec, .001), ev[1], Time.get_ticks_usec() - t, m.game.state.stage])
	if sec >= floorf(rows.back().t) + 1 if rows else sec >= 1.:
		var sample_start = Time.get_ticks_usec()
		var data = resources(m)
		if m.game is TrialGame:
			data.saveUs = m.game.write_us
			data.maxSaveUs = m.game.max_us
			m.game.write_us = 0
			m.game.max_us = 0
		data.burst = m.impact.count if m.impact.age < 1 else 0
		data.activePets = m.world.pets.size()
		data.scenes = (
			m
			. find_children("*", "Node3D", true, false)
			. filter(func(n): return n.get_script() == preload("res://scripts/actors.gd"))
			. size()
		)
		data.activeAnimations = data.activePets + int(is_instance_valid(m.ui.preview))
		data.fps = snappedf(
			1000. * intervals.size() / intervals.reduce(func(a, b): return a + b, 0.), .01
		)
		var ordered = intervals.duplicate()
		ordered.sort()
		data.p95 = ordered[ceili(.95 * ordered.size()) - 1]
		data.ms = intervals
		data.t = sec
		data.frames = intervals.size()
		data.span = sec - (rows.back().t if rows else 0.)
		data.skipped = maxi(0, floori(sec) - floori(sec - data.span + .0000001) - 1)
		if raf:
			data.raf = JSON.parse_string(
				JavaScriptBridge.eval("JSON.stringify(window.evoSession.frames.splice(0))", true)
			)
		data.p50 = ordered[ceili(.5 * ordered.size()) - 1]
		data.p99 = ordered[ceili(.99 * ordered.size()) - 1]
		data.over33 = 100. * ordered.filter(func(x): return x > 33.3).size() / ordered.size()
		data.over50 = 100. * ordered.filter(func(x): return x > 50.).size() / ordered.size()
		data.probeUs = Time.get_ticks_usec() - sample_start
		if raf:
			JavaScriptBridge.eval("window.rcViews={}", true)
		rows.append(data)
		intervals = []
	if sec >= length_s():
		active = false
		cleanup()


func length_s():
	return 20 if scenario == "base" else 135


func result():
	return {
		"worst": worst,
		"case": scenario,
		"events": marks,
		"rows": rows,
		"sent": sent,
		"credited": credited
	}


func target_hits(sec):
	return roundi(
		(
			floor(minf(sec, 20.) * 5)
			+ floor(clampf(sec - 59., 0., 23.) * 5)
			+ floor(clampf(sec - 110., 0., 25.) * 5)
		)
	)
