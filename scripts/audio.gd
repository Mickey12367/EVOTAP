extends Node
var sounds = []
var players = []
var index = 0


func _ready():
	var noise = RandomNumberGenerator.new()
	noise.seed = 420
	for hz in [
		1250, 520, 760, 1680, 960, 398, 680, 0, 389, 502, 790, 1060, 1420, 1880, -1, -2, -3, -4
	]:
		var wav = AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = 22050
		var bytes = PackedByteArray()
		bytes.resize(8820)
		for i in 4410:
			var t = i / 22050.
			if hz < -1:
				var fall = exp(-t * (23. if hz == -3 else 53.))
				var grit = noise.randf_range(-1, 1) * (.49 if hz == -3 else .29)
				var thud = sin(TAU * t * (175. - t * 430.)) * .44 + sin(TAU * t * 719.) * .18
				var ring = sin(TAU * t * 1678.) * .27 * exp(-16. * t) if hz == -4 else 0.
				bytes.encode_s16(i * 2, int(19600 * ((grit + thud) * fall + ring)))
				continue
			if hz == -1:
				var snap = fmod(t, .047)
				bytes.encode_s16(
					i * 2, int(14300 * noise.randf_range(-1, 1) * exp(-160 * snap - 10 * t))
				)
				continue
			if hz == 0:
				bytes.encode_s16(
					i * 2,
					int(
						6120 * noise.randf_range(-1, 1) * sin(PI * t * 5) * (.68 + .3 * sin(t * 92))
					)
				)
				continue
			var a = t * TAU * hz
			var sweep = 0. if hz == 1250 else hz * .75 * t * t * TAU
			bytes.encode_s16(
				i * 2, int(10500 * exp(-27 * t) * (sin(a + sweep) + .32 * sin(a * 2.41)))
			)
		wav.data = bytes
		sounds.append(wav)
		var p = AudioStreamPlayer.new()
		add_child(p)
		players.append(p)


func play(id, state):
	if not state.volume:
		return
	var p = players[index]
	index = (index + 1) % players.size()
	p.stream = sounds[id]
	p.volume_db = linear_to_db(state.volume * .01) + (3 if id == 3 else 0)
	p.pitch_scale = randf_range(.96, 1.04)
	p.play()
