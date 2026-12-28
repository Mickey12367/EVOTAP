extends RefCounted
const P = preload("res://scripts/progression.gd")
const V = 3
const KEY = "EVOTAP.save.v3"


static func web(key, payload = null):
	if not OS.has_feature("web"):
		return null
	var action = (
		"return localStorage.getItem('%s')" % key
		if payload == null
		else "localStorage.setItem('%s',%s);return true" % [key, JSON.stringify(payload)]
	)
	return JavaScriptBridge.eval("(function(){try{%s}catch(e){return null}})()" % action)


static func pack(s):
	var raw = JSON.stringify(s, "", true, true)
	return raw.sha256_text() + "\n" + raw


static func decode(payload):
	if not payload is String:
		return null
	var lines = payload.split("\n", true, 1)
	if lines.size() != 2:
		return null
	var raw = lines[1].strip_edges()
	if raw.sha256_text() != lines[0]:
		return null
	var d = JSON.parse_string(raw)
	if not d is Dictionary or not d.has_all(["money", "total", "version", "levels", "pets"]):
		return null
	if d.version < 1 or d.version > V or d.levels.size() != 5:
		return null
	return d


static func write(path, payload):
	var f = FileAccess.open(path, FileAccess.WRITE)
	if not f:
		return false
	f.store_string(payload + "\n")
	f.flush()
	var ok = f.get_error() == OK
	f.close()
	return ok


static func save(g):
	if g.demo or g.read_only:
		return
	g.state.last = Time.get_unix_time_from_system()
	g.state.money = g.money.pack()
	g.state.total = g.total.pack()
	var payload = pack(g.state)
	if g.PATH == "user://evotap":
		web(KEY, payload)
	if write(g.PATH, payload):
		write(g.PATH + ".bak", payload)


static func restore(g):
	if g.demo:
		return
	var candidates = []
	for suffix in ["", ".bak"]:
		if FileAccess.file_exists(g.PATH + suffix):
			candidates.append(FileAccess.get_file_as_string(g.PATH + suffix))
	if g.PATH == "user://evotap":
		candidates.append_array([web(KEY), web("EVOTAP.save.v2")])
	var d = null
	var original
	for raw in candidates:
		var item = decode(raw)
		if item != null and (d == null or item.get("last", 0) > d.get("last", 0)):
			d = item
			original = raw
	if d == null:
		return
	var migrating = d.version < V
	if migrating:
		var backup = g.PATH + ".pre-v3"
		var ok = (
			FileAccess.file_exists(backup) and decode(FileAccess.get_file_as_string(backup)) != null
		)
		if not ok:
			ok = write(backup, original.strip_edges())
		if g.PATH == "user://evotap" and OS.has_feature("web"):
			if not web("EVOTAP.pre-v3"):
				web("EVOTAP.pre-v3", original)
			ok = ok or decode(web("EVOTAP.pre-v3")) != null
		g.read_only = not ok
		if g.read_only:
			push_error("Migration backup unavailable. Saving disabled.")
		if d.version == 1:
			d.active = d.pets.slice(0, 5)
	var s = g.state
	s.merge(d, true)
	for key in [
		"level",
		"xp",
		"slots",
		"avatar",
		"taps",
		"peak",
		"crits",
		"quality",
		"stage",
		"fps",
		"world",
		"rebirths",
		"denomination"
	]:
		s[key] = int(s[key])
	for key in ["levels", "pets", "active", "claimed", "new_pets", "pet_levels"]:
		s[key] = s[key].map(func(i): return int(i))
	if migrating:
		s.slots = 5
		s.tutorial = true
		s.cat_notice = s.pets.has(0)
		P.event(s, "tap", s.taps)
		for n in s.levels:
			P.event(s, "upgrade", n)
		P.event(s, "new_pet", s.pets.size())
		s.legacy_taps = s.taps
		s.version = V
	s.slots = clampi(maxi(s.slots, s.active.size()), 1, 5)
	if not s.pets.has(s.avatar):
		s.avatar = -1
	g.money = g.N.unpack(s.money)
	g.total = g.N.unpack(s.total)
	if migrating:
		g.save()
