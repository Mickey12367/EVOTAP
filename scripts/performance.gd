extends RefCounted
var last
var frames
var seconds
var avg
var started
var cooldown


func reset():
	last = Time.get_ticks_usec()
	frames = 0
	seconds = 0.
	avg = 0.
	started = 0.
	cooldown = 5.


func sample(m):
	var now = Time.get_ticks_usec()
	var dt = (now - last) * .000001
	last = now
	if dt > 1.:
		return
	frames += 1
	seconds += dt
	cooldown -= dt
	if seconds < .52:
		return
	var fps = frames / seconds
	avg = (started * avg + frames) / (started + seconds)
	started += seconds
	var s = m.game.state
	m.ui.diagnostics.visible = s.show_fps
	if s.show_fps:
		m.ui.diagnostics.text = "%.1f FPS  ·  Ø %.1f  ·  %.1f ms" % [fps, avg, 1000 / fps]
	if s.auto_quality and cooldown <= 0:
		var q = m.world.quality
		if fps < s.fps * .79 and q > 0:
			m.render_quality(q - 1)
			cooldown = 10.
		elif fps > s.fps * .965 and q < 2:
			m.render_quality(q + 1)
			cooldown = 16.
	frames = 0
	seconds = 0.
