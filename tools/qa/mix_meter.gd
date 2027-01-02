extends RefCounted
## WP-249 (D-316): how loud the running game is, as an ear hears it. Listens at the end of some of the mix's buses and says for a stretch of time:
## peak (dBFS), mean and loudest loudness (LUFS: ITU-R BS.1770's K-weighting, no gate; loudest: of any 0.4 s, or 0.1 s for what is shorter), and each ear's own.
##   var m := preload("res://tools/qa/mix_meter.gd").new(["Master", "World"])
##   m.clear(); ...; m.listen() at least every 2 s; var r : Dictionary = m.level("World")     # {peak, mean, loud, left, right, seconds}
##   m.remove()
## The sound runs by the clock even where the game runs faster (--fixed-fps), so measure at the clock's pace.

const ROOM := 4.0
var taps := {}                       # bus -> AudioEffectCapture
var heard := {}                      # bus -> [PackedVector2Array, ...] in order


func _init(buses: Array) -> void:
	for b in buses:
		var i := AudioServer.get_bus_index(b)
		if i < 0:
			continue
		var c := AudioEffectCapture.new()
		c.buffer_length = ROOM
		AudioServer.add_bus_effect(i, c)
		taps[b] = c
		heard[b] = []


func remove() -> void:
	for b in taps:
		var i := AudioServer.get_bus_index(b)
		for k in range(AudioServer.get_bus_effect_count(i) - 1, -1, -1):
			if AudioServer.get_bus_effect(i, k) == taps[b]:
				AudioServer.remove_bus_effect(i, k)
	taps.clear()


func clear() -> void:
	for b in taps:
		(taps[b] as AudioEffectCapture).clear_buffer()
		heard[b] = []


func listen() -> void:
	for b in taps:
		var c : AudioEffectCapture = taps[b]
		var n := c.get_frames_available()
		if n > 0:
			heard[b].append(c.get_buffer(n))


func all_of(bus: String) -> PackedVector2Array:
	var out := PackedVector2Array()
	for part in heard[bus]:
		out.append_array(part)
	return out


## What was heard on [param bus] since [method clear], or the part of it from [param from] to [param to] seconds.
func level(bus: String, from := 0.0, to := 1e6) -> Dictionary:
	var rate := AudioServer.get_mix_rate()
	var all := all_of(bus)
	return of(all.slice(mini(int(from * rate), all.size()), mini(int(minf(to, 1e5) * rate), all.size())), rate)


static func of(s: PackedVector2Array, rate: float) -> Dictionary:
	var k := _weights(rate)
	var z1 := Vector2.ZERO; var z2 := Vector2.ZERO; var z3 := Vector2.ZERO; var z4 := Vector2.ZERO
	var b0 : float = k[0]; var b1 : float = k[1]; var b2 : float = k[2]; var a1 : float = k[3]; var a2 : float = k[4]
	var c1 : float = k[5]; var c2 : float = k[6]
	var step := int(rate * 0.1)
	var blocks : Array[Vector2] = []
	var sum := Vector2.ZERO
	var peak := Vector2.ZERO
	var n := 0
	for x in s:
		peak = Vector2(maxf(peak.x, absf(x.x)), maxf(peak.y, absf(x.y)))
		var y := x * b0 + z1                        # the head: highs up by 4 dB
		z1 = x * b1 - y * a1 + z2
		z2 = x * b2 - y * a2
		var w := y + z3                             # no rumble: a high pass at 38 Hz
		z3 = y * -2.0 - w * c1 + z4
		z4 = y - w * c2
		sum += w * w
		n += 1
		if n == step:
			blocks.append(sum / n)
			sum = Vector2.ZERO
			n = 0
	var total := Vector2.ZERO
	var loud := 0.0
	var wide := mini(4, maxi(blocks.size() / 3, 1))
	for i in blocks.size():
		total += blocks[i]
		if i >= wide - 1:
			var e := 0.0
			for j in wide:
				e += blocks[i - j].x + blocks[i - j].y
			loud = maxf(loud, e / wide)
	var m := total / maxi(blocks.size(), 1)
	return {"peak": linear_to_db(maxf(peak.x, peak.y)), "mean": _lufs(m.x + m.y), "loud": _lufs(loud), "left": _lufs(m.x * 2.0), "right": _lufs(m.y * 2.0), "seconds": s.size() / rate}


static func _lufs(e: float) -> float:
	return -0.691 + 10.0 * log(maxf(e, 1e-12)) / log(10.0)


## BS.1770's two filters for any rate: [b0, b1, b2, a1, a2] of the shelf, [a1, a2] of the high pass (its b: 1, -2, 1).
static func _weights(rate: float) -> Array:
	var f := 1681.974450955533; var g := 3.999843853973347; var q := 0.7071752369554196
	var t := tan(PI * f / rate)
	var vh := pow(10.0, g / 20.0); var vb := pow(vh, 0.4996667741545416)
	var a0 := 1.0 + t / q + t * t
	var out := [(vh + vb * t / q + t * t) / a0, 2.0 * (t * t - vh) / a0, (vh - vb * t / q + t * t) / a0, 2.0 * (t * t - 1.0) / a0, (1.0 - t / q + t * t) / a0]
	f = 38.13547087602444; q = 0.5003270373238773
	t = tan(PI * f / rate)
	a0 = 1.0 + t / q + t * t
	return out + [2.0 * (t * t - 1.0) / a0, (1.0 - t / q + t * t) / a0]


func save_wav(bus: String, path: String) -> void:
	var s := all_of(bus)
	var d := PackedByteArray(); d.resize(s.size() * 8)
	for i in s.size():
		d.encode_float(i * 8, s[i].x); d.encode_float(i * 8 + 4, s[i].y)
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_buffer("RIFF".to_ascii_buffer()); f.store_32(36 + d.size()); f.store_buffer("WAVEfmt ".to_ascii_buffer())
	f.store_32(16); f.store_16(3); f.store_16(2); f.store_32(int(AudioServer.get_mix_rate())); f.store_32(int(AudioServer.get_mix_rate()) * 8); f.store_16(8); f.store_16(32)
	f.store_buffer("data".to_ascii_buffer()); f.store_32(d.size()); f.store_buffer(d)
