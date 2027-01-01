extends RefCounted
# Inactive worlds have a separate wallet and a single offline time cursor.
# No background scenes. The caller activates a snapshot only once, by removing it.
const N = preload("res://scripts/big.gd")
const LOCAL = [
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
		"at": now,
		"rate": g.passive().pack(),
		"limit": maxi(0, g.offline_limit() - g.state.away_secs),
		"eff": g.pets.offline_rate()
	}


static func resume_world(g, id, now, currency):
	var slot = g.state.worlds.get(str(id), {})
	if slot.get("currency", "") != currency or id == g.state.world:
		return false
	var elapsed = clampi(now - slot.at, 0, slot.limit)
	var credit = N.unpack(slot.rate).mul(N.new(elapsed * .01 * slot.eff))
	g.state.worlds.erase(str(id))
	g.state.world = id
	g.state.merge(slot.data, true)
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
