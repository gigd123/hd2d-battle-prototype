class_name BattleCrowd
extends Node3D
## 大軍的底噪：混戰聲（din）、步兵行軍聲（march）、馬群奔跑聲（cavalry）三段循環音，
## 加上兩軍剛接觸時的一聲吶喊（roar）。
## 每 0.25 秒抽樣士兵，看有多少人在交戰／移動、離鏡頭多遠，音量與左右方向慢慢跟過去。只聽、不影響戰鬥。

const TICK := 0.25
const SAMPLES := 160
const HEAR := 45.0             # 公尺：一個士兵在這個距離時，貢獻降到一半
const FULL := 120.0            # 折算成「耳邊有幾個人」；到這個數就是最大音量
const MAX_DB := {&"din": -3.5, &"march": -5.0, &"cavalry": -3.0}
const ROAR_AT := 0.25           # 混戰聲升到這個音量（0..1）就吶喊一次
const ROAR_CALM := 20.0         # 秒：要先安靜這麼久，下次接觸才會再吶喊
const FADE := 3.0              # 每秒靠近目標的速度

var battle: BattleManager

var _t := 0.0
var _players: Dictionary = {}      # 名稱 → AudioStreamPlayer3D
var _level := {&"din": 0.0, &"march": 0.0, &"cavalry": 0.0}
var _target := {&"din": 0.0, &"march": 0.0, &"cavalry": 0.0}
var _side := {&"din": Vector3.ZERO, &"march": Vector3.ZERO, &"cavalry": Vector3.ZERO}
var _calm := ROAR_CALM
var _roar: AudioStreamPlayer


func _ready() -> void:
	_roar = AudioStreamPlayer.new()
	_roar.bus = &"SFX"
	_roar.volume_db = -9.0
	add_child(_roar)
	for k in _level:
		var s := SoundBank.pick(k)
		if s == null:
			continue
		if s is AudioStreamOggVorbis:
			(s as AudioStreamOggVorbis).loop = true
		var a := AudioStreamPlayer3D.new()
		a.bus = &"SFX"
		a.stream = s
		a.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED     # 遠近由下面的人數折算決定，這裡只要左右方向
		a.attenuation_filter_cutoff_hz = 20500.0
		a.panning_strength = 0.6
		a.volume_db = -80.0
		add_child(a)
		_players[k] = a


func _process(delta: float) -> void:
	var dt := minf(delta / maxf(Engine.time_scale, 0.001), 0.1)
	_t -= dt
	if _t <= 0.0:
		_t = TICK
		_sample()
	if _target[&"din"] < ROAR_AT:
		_calm += dt
	else:
		if _calm >= ROAR_CALM:
			_roar.stream = SoundBank.pick(&"roar")
			SoundBank.start(_roar)
		_calm = 0.0
	var cam := get_viewport().get_camera_3d()
	for k in _players:
		var a: AudioStreamPlayer3D = _players[k]
		_level[k] = lerpf(_level[k], _target[k], 1.0 - exp(-FADE * dt))
		var on: bool = _level[k] > 0.003
		if on != a.playing:
			if on:
				SoundBank.start(a, randf() * a.stream.get_length())
			else:
				a.stop()
		if on:
			a.volume_db = linear_to_db(_level[k]) + float(MAX_DB[k])
			if cam:
				a.global_position = a.global_position.lerp(cam.global_position + _side[k], minf(1.0, dt * 4.0))


func _sample() -> void:
	var cam := get_viewport().get_camera_3d()
	if battle == null or battle.count == 0 or cam == null:
		for k in _target:
			_target[k] = 0.0
		return
	var ear := cam.global_position
	var sum := {&"din": 0.0, &"march": 0.0, &"cavalry": 0.0}
	var dir := {&"din": Vector3.ZERO, &"march": Vector3.ZERO, &"cavalry": Vector3.ZERO}
	var n := mini(SAMPLES, battle.count)
	for q in n:
		var i := randi() % battle.count
		var st := battle.state[i]
		if st == BattleManager.State.DEAD:
			continue
		var to: Vector3 = battle.pos[i] - ear
		var w := 1.0 / (1.0 + to.length_squared() / (HEAR * HEAR))
		if st == BattleManager.State.ENGAGE:
			sum[&"din"] += w
			dir[&"din"] += to.normalized() * w
		elif battle.vel[i].length_squared() > 1.0:
			# 一匹馬四隻腳、又重，聲勢算兩個人
			var cav: bool = battle.utype[i] == BattleManager.UnitType.CAVALRY
			var k := &"cavalry" if cav else &"march"
			sum[k] += w * (2.0 if cav else 1.0)
			dir[k] += to.normalized() * w
	for k in sum:
		var people: float = sum[k] * battle.count / n
		_target[k] = clampf(sqrt(people / FULL), 0.0, 1.0)      # 開根號：人數多一倍，聲音不會也大一倍
		_side[k] = (dir[k] as Vector3).normalized() * 10.0
