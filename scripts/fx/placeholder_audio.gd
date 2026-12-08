class_name PlaceholderAudio
extends RefCounted
## 程式合成的佔位音效（不使用任何外部音檔）。之後換成正式音效時，
## 只要讓 CombatFX 改讀 .wav/.ogg 即可。

const RATE := 22050

static var _cache: Dictionary = {}


## 揮空聲：濾波白噪音，音量先升後降，濾波頻率隨時間掃過，聽起來像「咻」。
static func whoosh() -> AudioStreamWAV:
	if not _cache.has("whoosh"):
		var n := int(RATE * 0.22)
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		var data := PackedFloat32Array()
		data.resize(n)
		var lp := 0.0
		for i in n:
			var t := float(i) / n
			var env := sin(t * PI) * (1.0 - t * 0.4)
			var cutoff := lerpf(0.05, 0.35, sin(t * PI))
			lp += (rng.randf_range(-1.0, 1.0) - lp) * cutoff
			data[i] = lp * env * 1.6
		_cache["whoosh"] = _make(data)
	return _cache["whoosh"]


## 砍中聲：高頻「嚓」的切割噪音＋低頻「咚」。
static func hit() -> AudioStreamWAV:
	if not _cache.has("hit"):
		var body := _thump_data(0.16, 150.0, 55.0, 0.0, 0.8)
		var slice := _noise_burst(0.07, 0.75, 3)
		_cache["hit"] = _make(_mix(body, slice, 0.8))
	return _cache["hit"]


## 遠程命中確認：兩個短促的高音（「叮」），讓玩家在遠處也知道箭射中了；kill = 再加一個更高的音
static func hit_confirm(kill := false) -> AudioStreamWAV:
	var key := "confirm_k" if kill else "confirm"
	if not _cache.has(key):
		var n := int(RATE * (0.22 if kill else 0.12))
		var data := PackedFloat32Array()
		data.resize(n)
		for i in n:
			var t := float(i) / RATE
			var f := 1500.0 if t < 0.06 or not kill else 2100.0
			var tt := fmod(t, 0.06) if kill else t
			data[i] = sin(TAU * f * t) * exp(-tt * 45.0) * 0.55
		_cache[key] = _make(data)
	return _cache[key]


## 金屬碰撞聲（士兵之間刀槍相擊）：幾個不成倍數的正弦快速衰減，像「鏘」。
static func clang() -> AudioStreamWAV:
	if not _cache.has("clang"):
		var n := int(RATE * 0.35)
		var data := PackedFloat32Array()
		data.resize(n)
		var partials := [[1240.0, 1.0, 9.0], [1810.0, 0.7, 12.0], [2730.0, 0.5, 16.0], [3920.0, 0.35, 22.0]]
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		for i in n:
			var t := float(i) / RATE
			var v := 0.0
			for pr in partials:
				v += sin(TAU * pr[0] * t) * pr[1] * exp(-pr[2] * t)
			if t < 0.008:
				v += rng.randf_range(-1.0, 1.0) * (1.0 - t / 0.008)
			data[i] = v * 0.35
		_cache["clang"] = _make(data)
	return _cache["clang"]


## 撞擊聲（騎馬衝撞）：很低的重擊＋粗糙的碎裂噪音。
static func impact() -> AudioStreamWAV:
	if not _cache.has("impact"):
		var body := _thump_data(0.32, 90.0, 32.0, 0.0, 1.0)
		var crunch := _noise_burst(0.12, 0.25, 9)
		_cache["impact"] = _make(_mix(body, crunch, 0.9))
	return _cache["impact"]


## 擊殺聲：較長、較低的命中聲。
static func kill() -> AudioStreamWAV:
	if not _cache.has("kill"):
		_cache["kill"] = _thump(0.28, 110.0, 38.0, 0.06, 1.0)
	return _cache["kill"]


## 玩家受傷聲：悶重的鈍擊＋短促帶顫音的「呃」（低頻方波感），跟砍中敵人的聲音明顯不同。
static func hurt() -> AudioStreamWAV:
	if not _cache.has("hurt"):
		var n := int(RATE * 0.3)
		var data := PackedFloat32Array()
		data.resize(n)
		for i in n:
			var t := float(i) / RATE
			var f := lerpf(210.0, 120.0, t / 0.3) * (1.0 + 0.04 * sin(TAU * 28.0 * t))
			var tone := clampf(sin(TAU * f * t) * 2.5, -1.0, 1.0)
			var env := minf(t / 0.015, 1.0) * exp(-9.0 * t)
			data[i] = tone * env * 0.45
		_cache["hurt"] = _make(_mix(_thump_data(0.2, 120.0, 45.0, 0.0, 1.0), data, 0.8))
	return _cache["hurt"]


## 放箭聲：撥弦（快速衰減的低音加泛音）＋箭離弦的短促氣音。
static func bow() -> AudioStreamWAV:
	if not _cache.has("bow"):
		var n := int(RATE * 0.25)
		var data := PackedFloat32Array()
		data.resize(n)
		for i in n:
			var t := float(i) / RATE
			var v := sin(TAU * 196.0 * t) * exp(-18.0 * t) + sin(TAU * 392.0 * t) * 0.5 * exp(-26.0 * t)
			data[i] = v * 0.6
		_cache["bow"] = _make(_mix(data, _noise_burst(0.09, 0.5, 21), 0.35))
	return _cache["bow"]


## 中箭／箭插地聲：很短的悶響。
static func thunk() -> AudioStreamWAV:
	if not _cache.has("thunk"):
		_cache["thunk"] = _make(_mix(_thump_data(0.07, 260.0, 120.0, 0.0, 0.6), _noise_burst(0.025, 0.4, 13), 0.6))
	return _cache["thunk"]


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


## 猛擊砸地：很低的重擊＋碎石噪音拖尾（比騎兵衝撞更沉、更長）。
static func ground_slam() -> AudioStreamWAV:
	if not _cache.has("ground_slam"):
		var body := _thump_data(0.45, 75.0, 28.0, 0.0, 1.0)
		var rubble := _noise_burst(0.35, 0.18, 17)
		for i in rubble.size():
			rubble[i] *= exp(-float(i) / RATE * 7.0)
		_cache["ground_slam"] = _make(_mix(body, rubble, 0.7))
	return _cache["ground_slam"]


## 盾牌破裂：木頭裂開的「喀啦」（幾段短促的高頻爆裂）＋中低頻的悶響
static func shield_crack() -> AudioStreamWAV:
	if not _cache.has("shield_crack"):
		var body := _thump_data(0.22, 190.0, 70.0, 0.0, 0.8)
		var crack := PackedFloat32Array()
		crack.resize(body.size())
		for k in 4:
			var burst := _noise_burst(0.03, 0.85, 21 + k)
			var at := int(RATE * (0.005 + 0.028 * k))
			for i in burst.size():
				if at + i < crack.size():
					crack[at + i] += burst[i] * (1.0 - 0.18 * k)
		_cache["shield_crack"] = _make(_mix(body, crack, 1.0))
	return _cache["shield_crack"]


static func _thump(length: float, f0: float, f1: float, noise_len: float, gain: float) -> AudioStreamWAV:
	return _make(_thump_data(length, f0, f1, noise_len, gain))


## 短噪音爆裂；brightness 越高越尖（一階濾波係數）。
static func _noise_burst(length: float, brightness: float, seed_v: int) -> PackedFloat32Array:
	var n := int(RATE * length)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var data := PackedFloat32Array()
	data.resize(n)
	var lp := 0.0
	var prev := 0.0
	for i in n:
		var k := float(i) / n
		lp += (rng.randf_range(-1.0, 1.0) - lp) * brightness
		var hp := lp - prev * 0.6
		prev = lp
		data[i] = hp * pow(1.0 - k, 2.0)
	return data


static func _mix(a: PackedFloat32Array, b: PackedFloat32Array, b_gain: float) -> PackedFloat32Array:
	var out := a.duplicate()
	if b.size() > out.size():
		out.resize(b.size())
	for i in b.size():
		out[i] = clampf(out[i] + b[i] * b_gain, -1.0, 1.0)
	return out


static func _thump_data(length: float, f0: float, f1: float, noise_len: float, gain: float) -> PackedFloat32Array:
	var n := int(RATE * length)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var data := PackedFloat32Array()
	data.resize(n)
	var phase := 0.0
	for i in n:
		var t := float(i) / RATE
		var k := t / length
		var f := lerpf(f0, f1, k)
		phase += TAU * f / RATE
		var body := sin(phase) * pow(1.0 - k, 2.0)
		var crack := 0.0
		if t < noise_len:
			crack = rng.randf_range(-1.0, 1.0) * (1.0 - t / noise_len)
		data[i] = clampf((body * 0.9 + crack * 0.6) * gain, -1.0, 1.0)
	return data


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
