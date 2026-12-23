class_name PlaceholderAudio
extends RefCounted
## 程式合成的佔位音效：還沒有錄音素材的兩種（戰吼、號角）。
## 只由 SoundBank 使用；audio/sfx/ 放進同名音檔後就不會再用到這裡。

const RATE := 22050

static var _cache: Dictionary = {}


## 戰吼：好幾個略微走音的低沉鋸齒波（一群人一起吼），音高先往上推再落下，加一點喉音噪音，約 1 秒。
static func war_cry() -> AudioStreamWAV:
	if not _cache.has("war_cry"):
		var len_s := 1.05
		var n := int(RATE * len_s)
		var data := PackedFloat32Array()
		data.resize(n)
		var rng := RandomNumberGenerator.new()
		rng.seed = 31
		var voices := [[1.0, 0.0], [1.013, 0.3], [0.987, 0.7], [1.5, 0.15], [0.75, 0.5]]
		var phase := PackedFloat32Array([0, 0, 0, 0, 0])
		var lp := 0.0
		var nlp := 0.0
		for i in n:
			var t := float(i) / RATE
			var k := t / len_s
			var base := lerpf(115.0, 165.0, minf(k / 0.35, 1.0)) - maxf(0.0, k - 0.6) * 90.0
			var v := 0.0
			for j in voices.size():
				var f: float = base * float(voices[j][0]) * (1.0 + 0.012 * sin(TAU * (5.5 + j) * t + float(voices[j][1]) * TAU))
				phase[j] = fmod(phase[j] + f / RATE, 1.0)
				v += (phase[j] * 2.0 - 1.0) * (0.6 if j < 3 else 0.35)
			lp += (v - lp) * 0.18                     # 拿掉刺耳高頻
			nlp += (rng.randf_range(-1.0, 1.0) - nlp) * 0.3
			var env := minf(t / 0.06, 1.0) * (1.0 - smoothstep(0.55, 1.0, k))
			data[i] = (lp * 0.32 + nlp * 0.25) * env
		_cache["war_cry"] = _make(data)
	return _cache["war_cry"]


## 號角（重整號令）：兩個五度音的柔和方波，慢起音、長尾音。
static func horn() -> AudioStreamWAV:
	if not _cache.has("horn"):
		var len_s := 1.2
		var n := int(RATE * len_s)
		var data := PackedFloat32Array()
		data.resize(n)
		var lp := 0.0
		for i in n:
			var t := float(i) / RATE
			var v := clampf(sin(TAU * 220.0 * t) * 1.8, -1.0, 1.0) + 0.6 * clampf(sin(TAU * 330.0 * t) * 1.8, -1.0, 1.0)
			lp += (v - lp) * 0.12
			var env := minf(t / 0.15, 1.0) * (1.0 - smoothstep(0.8, len_s, t))
			data[i] = lp * env * 0.4
		_cache["horn"] = _make(data)
	return _cache["horn"]


static func _make(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = bytes
	return w
