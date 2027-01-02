extends RefCounted
const P = preload("res://scripts/progression.gd")
const V = 11
const KEY = "EVOTAP.save.v11"


static func web(key, payload = null):
	if not OS.has_feature("web"):
		return null
	key = "preview51rc2." + key
	var action = (
		"return localStorage.getItem('%s')" % key
		if payload == null
		else "localStorage.setItem('%s',%s);return true" % [key, JSON.stringify(payload)]
	)
	return JavaScriptBridge.eval("(function(){try{%s}catch(e){return null}})()" % action)


static func pack(s):
	var raw = JSON.stringify(s, "", true, true)
	return raw.sha256_text() + "\n" + raw


static func decode(payload, partial = false):
	if not payload is String:
		return null
	var lines = payload.split("\n", true, 1)
	if lines.size() != 2:
		return null
	var raw = lines[1].strip_edges()
	if raw.sha256_text() != lines[0]:
		return null
	var d = JSON.parse_string(raw)
	if partial:
		return (
			d
			if d is Dictionary and d.has_all(["base", "money", "total", "taps", "level", "xp"])
			else null
		)
	if not d is Dictionary or not d.has_all(["money", "total", "version", "levels", "pets"]):
		return null
	if d.version < 1 or d.version > V or d.levels.size() != 5:
		return null
	if d.get("world", 0) == 1 and (not d.has("mine") or not d.get("worlds", {}).has("0")):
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


# Only dirty tap fields. The parent revision prevents replay after reset, a
# purchase or another full save. No FileAccess or IDBFS writes in this path.
static func journal(g):
	if (
		g.demo
		or g.read_only
		or not OS.has_feature("web")
		or g.PATH not in ["user://evotap", "user://preview51rc2"]
	):
		return
	var delta = {"base": g.state.get("last", 0.), "money": g.money.pack(), "total": g.total.pack()}
	if g.state.world == 1:
		delta.mine = g.state.mine
		delta.at = Time.get_unix_time_from_system()
		delta.mentor_rest = g.state.mentor_rest
	for k in [
		"taps",
		"xp",
		"level",
		"crits",
		"peak",
		"tutorial",
		"cat_notice",
		"hundred_count",
		"book",
		"fest",
		"fest_left",
		"previous_fest",
		"playtime"
	]:
		delta[k] = g.state[k]
	if g.stamp == str(web(KEY)).left(64):
		web(KEY + ".delta", pack(delta))


static func recover(d, raw):
	var changes = decode(raw, true)
	if (
		changes == null
		or d.version < 3
		or changes.base != d.get("last", 0.)
		or (
			changes.taps <= d.taps
			and not (
				d.get("world", 0) == 1 and changes.has("mine") and changes.mine.hits > d.mine.hits
			)
		)
	):
		return false
	if changes.has("mine") and d.world == 1:
		d.mine = changes.mine
		d.mentor_rest = changes.get("mentor_rest", d.get("mentor_rest", 0.))
		d.last = maxf(changes.at, d.last)
	for k in [
		"money",
		"total",
		"taps",
		"xp",
		"level",
		"crits",
		"peak",
		"tutorial",
		"cat_notice",
		"hundred_count",
		"book",
		"fest",
		"fest_left",
		"previous_fest",
		"playtime"
	]:
		if changes.has(k):
			d[k] = changes[k]
	return true


static func save(g):
	if g.demo or g.read_only:
		return g.demo
	g.state.last_limit = g.offline_limit()
	g.state.last_income = g.passive().pack()
	g.state.last_eff = 25. if g.state.world == 1 else g.pets.offline_rate()
	g.state.last = Time.get_unix_time_from_system()
	g.state.money = g.money.pack()
	g.state.total = g.total.pack()
	var payload = pack(g.state)
	var ok = false
	if OS.has_feature("web") and g.PATH in ["user://evotap", "user://preview51rc2"]:
		var js = (
			"""(function(){try{
			const k='preview51rc2.EVOTAP.save.v11';
			if ((localStorage.getItem(k)||'').slice(0,64)!==%s)return -1;
			localStorage.setItem(k,%s);
			return 1;
		}catch(e){return 0}})()"""
			% [JSON.stringify(g.stamp), JSON.stringify(payload)]
		)
		var status = JavaScriptBridge.eval(js)
		if status != 1:
			if status == -1:
				g.read_only = true
			return false
		g.stamp = payload.left(64)
		web(KEY + ".delta", "")
		return true
	if (
		write(g.PATH + ".part", payload)
		and (
			DirAccess.rename_absolute(
				ProjectSettings.globalize_path(g.PATH + ".part"),
				ProjectSettings.globalize_path(g.PATH)
			)
			== OK
		)
	):
		write(g.PATH + ".bak", payload)
		ok = true
	return ok


static func restore(g):
	if g.demo:
		return
	var candidates = []
	for suffix in ["", ".bak"]:
		if FileAccess.file_exists(g.PATH + suffix):
			candidates.append(FileAccess.get_file_as_string(g.PATH + suffix))
	if g.PATH in ["user://evotap", "user://preview51rc2"]:
		var current = web(KEY)
		if current:
			g.stamp = current.left(64)
		candidates.append_array(
			[
				current,
				web("EVOTAP.save.v10"),
				web("EVOTAP.save.v9"),
				web("EVOTAP.save.v8"),
				web("EVOTAP.save.v7"),
				web("EVOTAP.save.v6"),
				web("EVOTAP.save.v5"),
				web("EVOTAP.save.v4"),
				web("EVOTAP.save.v3"),
				web("EVOTAP.save.v2")
			]
		)
	var d = null
	var original
	for raw in candidates:
		var item = decode(raw)
		if item != null and (d == null or item.get("last", 0) > d.get("last", 0)):
			d = item
			original = raw
	if d == null:
		if OS.has_feature("web") and g.PATH in ["user://evotap", "user://preview51rc2"]:
			g.save()
		return
	var recovered = false
	if OS.has_feature("web") and g.PATH in ["user://evotap", "user://preview51rc2"]:
		recovered = recover(d, web("EVOTAP.save.v%d.delta" % int(d.version)))
	var migrating = d.version < V
	if migrating:
		var backup = g.PATH + ".pre-v11"
		var ok = (
			FileAccess.file_exists(backup) and decode(FileAccess.get_file_as_string(backup)) != null
		)
		if not ok:
			ok = write(backup, original.strip_edges())
		if g.PATH in ["user://evotap", "user://preview51rc2"] and OS.has_feature("web"):
			if not web("EVOTAP.pre-v11"):
				web("EVOTAP.pre-v11", original)
			ok = decode(web("EVOTAP.pre-v11")) != null
		g.read_only = not ok
		if g.read_only:
			push_error("Migration backup unavailable. Saving disabled.")
		if d.version == 1:
			d.active = d.pets.slice(0, 5)
	var s = g.state
	s.merge(d, true)
	if d.version < 8:
		s.book = {}
	if d.version < 11:
		s.cycles = {"0": int(s.rebirths)}
	g.Evo.normalize(s)
	g.B.normalize(s)
	for id in s.waiting:
		s.waiting[id] = int(s.waiting[id])
	g.life.refresh(s)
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
	]:
		s[key] = int(s[key])
	for key in ["levels", "pets", "active", "claimed", "new_pets", "pet_levels"]:
		s[key] = s[key].map(func(i): return int(i))
	s.erase("denomination")
	s.stage = clampi(s.stage, 1, 15)
	if d.version < 3:
		s.slots = 5
		s.tutorial = true
		s.cat_notice = s.pets.has(0)
		P.event(s, "tap", s.taps)
		for n in s.levels:
			P.event(s, "upgrade", n)
		P.event(s, "new_pet", s.pets.size())
		s.legacy_taps = s.taps
	if d.version < 6:
		s.legacy_bank = g.R.BANK * s.levels[2]
		s.extras = {}
		s.hundred_count = 0
		s.last_limit = g.U.BASE_LIMIT
	for id in g.U.EXTRA:
		if not d.has("seen_extras") and s.level >= g.U.EXTRA[id].at:
			s.seen_extras.append(id)
		s.extras[id] = clampi(int(s.extras.get(id, 0)), 0, g.U.EXTRA[id].cap)
	s.hundred_count = clampi(int(s.hundred_count), 0, g.U.INTERVAL - 1)
	s.last_limit = clampi(int(s.last_limit), g.U.BASE_LIMIT, g.offline_limit(g.U.EXTRA.shift.cap))
	s.version = V
	g.pets.normalize()
	s.slots = clampi(maxi(s.slots, s.active.size()), 1, 5)
	if not s.pets.has(s.avatar):
		s.avatar = -1
	g.money = g.N.unpack(s.money)
	g.total = g.N.unpack(s.total)
	if d.version < 10:
		g.migrate_bar(g.RC412_GOALS if d.version == 9 else g.LEGACY_GOALS)
		s.tips = ["veteran"]
	if s.world == 1:
		s.book.frames = s.book.frames.map(func(i): return int(i))
		s.mine.tools = s.mine.tools.map(func(n): return int(n))
		s.mine.hits = int(s.mine.hits)
		s.mine.breaks = int(s.mine.breaks)
		g.mine_away(Time.get_unix_time_from_system())
		return
	g.rewards.ensure()
	s.book.frames = s.book.frames.map(func(i): return int(i))
	g.pets.away(Time.get_unix_time_from_system())
	if migrating or recovered:
		g.save()


static func legacy(source = "preview50rc2"):
	if source not in ["preview50rc2", "preview51rc1"]:
		return null
	if not OS.has_feature("web"):
		return null
	var raw = JavaScriptBridge.eval(
		(
			"(()=>{try{return localStorage.getItem('%s.EVOTAP.save.v11')}catch(e){return null}})()"
			% source
		)
	)
	var s = decode(raw)
	if not s or s.version != 11 or (source == "preview50rc2" and s.world != 0):
		return null
	recover(
		s,
		(
			JavaScriptBridge
			. eval(
				(
					"(()=>{try{return localStorage.getItem('%s.EVOTAP.save.v11.delta')}catch(e){return null}})()"
					% source
				)
			)
		)
	)
	return s


static func import_copy(g, source = "preview50rc2"):
	if (
		g.demo
		or g.read_only
		or g.state.taps
		or g.state.rebirths
		or g.state.pets
		or g.total.m
		or g.state.get("imported", false)
	):
		return false
	var data = legacy(source)
	if not data:
		return false
	data.imported = true
	var copy = g.get_script().new()
	copy.state.merge(data, true)
	copy.Evo.normalize(copy.state)
	copy.money = copy.N.unpack(data.money)
	copy.total = copy.N.unpack(data.total)
	# Reproduce pending city income from the source timestamp exactly once.
	var now = Time.get_unix_time_from_system()
	var s = copy.state
	if s.world == 1:
		var elapsed = clampf(now - maxf(s.last, s.away_until), 0, s.last_limit)
		var mined = copy.N.unpack(s.last_income).mul(copy.N.new(elapsed * s.last_eff * .01))
		s.away_until = maxf(now, s.away_until)
		return g.Evo.publish(g, s, copy.money.add(mined), copy.total.add(mined), true)
	var duration = clampi(
		floori(now - maxf(s.last, s.away_until)), 0, maxi(0, s.last_limit - s.away_secs)
	)
	if duration >= 30 and s.last_income[0] > 0:
		s.pending_pay = (
			copy
			. N
			. unpack(s.pending_pay)
			. add(copy.N.unpack(s.last_income).mul(copy.N.new(duration * s.last_eff * .01)))
			. pack()
		)
		s.away_secs += duration
		s.away_until = now
		s.away_rate = s.last_eff
	return g.Evo.publish(g, s, copy.money, copy.total, true)
