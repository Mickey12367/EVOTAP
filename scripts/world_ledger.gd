extends RefCounted
# Inactive worlds have a separate wallet and a single offline time cursor.
# No background scenes. The caller activates a snapshot only once, by removing it.
const N = preload("res://scripts/big.gd")
const LOCAL = [
	"mine",
	"levels",
	"extras",
	"hundred_count",
	"legacy_bank",
	"stage",
	"last_site",
	"businesses",
	"directors",
	"waiting",
	"fest",
	"fest_left",
	"previous_fest",
	"evolution_credit",
	"coffee_seen",
	"seen_extras",
	"away_secs",
	"away_rate",
	"away_until",
	"pending_pay"
]


static func pause_world(g, now, currency):
	var fields = {}
	for key in LOCAL:
		fields[key] = g.state[key]
	g.state.worlds[str(g.state.world)] = {
		"data": fields.duplicate(true),
		"currency": currency,
		"wallet": g.money.pack(),
		"earned": g.total.pack(),
		"at": maxf(now, g.state.away_until),
		"rate": g.passive().pack(),
		"limit": maxi(0, g.offline_limit() - g.state.away_secs),
		"eff": 25. if g.state.world == 1 else g.pets.offline_rate()
	}


static func resume_world(g, id, now, currency):
	var slot = g.state.worlds.get(str(id), {})
	if slot.get("currency", "") != currency or id == g.state.world:
		return false
	var elapsed = clampf(now - slot.at, 0, slot.limit)
	var credit = N.unpack(slot.rate).mul(N.new(elapsed * .01 * slot.eff))
	g.state.worlds.erase(str(id))
	g.state.world = id
	g.state.merge(slot.data, true)
	g.state.stage = int(g.state.stage)
	g.state.mine.tools = g.state.mine.tools.map(func(n): return int(n))
	g.state.mine.breaks = int(g.state.mine.breaks)
	g.state.mine.hits = int(g.state.mine.hits)
	g.state.levels = g.state.levels.map(func(n): return int(n))
	g.B.normalize(g.state)
	for table in [g.state.directors, g.state.waiting, g.state.extras]:
		for key in table:
			table[key] = int(table[key])
	g.state.away_until = maxf(slot.at, now)
	g.state.last = g.state.away_until
	g.money = N.unpack(slot.wallet).add(credit)
	g.total = N.unpack(slot.earned).add(credit)
	g.life.refresh(g.state)
	g.pets.refresh()
	g.fraction = 0.
	g.partial_site = N.new()
	g.streak = 0
	g.idle = 0.
	return true


static func first(g, now, currency):
	var blank = g.get_script().new(true, true)
	blank.state.world = 1
	pause_world(blank, now, currency)
	g.state.worlds["1"] = blank.state.worlds["1"]
