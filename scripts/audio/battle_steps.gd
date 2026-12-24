class_name BattleSteps
extends Node
## 腳步聲：玩家照步伐一步一聲，附近走動的士兵隨機抽幾個出聲（只聽、不影響戰鬥）。
## 騎兵與騎馬的玩家是馬蹄聲；步行的玩家多一層盔甲聲。

const TICK := 0.12            # 秒：多久抽一次士兵
const SAMPLES := 48           # 每次看幾個士兵（人越多，附近抽到的自然越多）
const SOLDIER_R := 22.0       # 離鏡頭多遠以內才算「附近」
const MOVING := 0.9           # 每秒走超過這麼多公尺才有腳步聲
const HORSE_STRIDE := 1.5     # 騎馬每走幾公尺一聲

var battle: BattleManager
var player: PlayerController   # 觀戰時為 null
var voices: BattleVoices

var _t := 0.0
var _step := 0
var _ride := 0.0
var _audio: Array[AudioStreamPlayer] = []      # 0 = 腳步或馬蹄，1 = 盔甲


func _ready() -> void:
	for i in 2:
		var a := AudioStreamPlayer.new()
		a.bus = &"SFX"
		a.max_polyphony = 3
		add_child(a)
		_audio.append(a)


func _process(delta: float) -> void:
	if player:
		_player_steps(delta)
	_t -= delta
	if _t <= 0.0:
		_t = TICK
		_soldier_steps()


func _player_steps(delta: float) -> void:
	if player.mounted:
		_ride += player.move_velocity().length() * delta
		if _ride >= HORSE_STRIDE:
			_ride = 0.0
			_play_own(0, &"hoof", -7.0)
		return
	var n := player.step_count()
	if n == _step:
		return
	_step = n
	var spd := player.move_velocity().length()
	if spd > 0.5 and player.is_on_floor():
		var db := -9.0 if spd > player.walk_spd() + 0.5 else -14.0
		_play_own(0, surface(player.global_position), db)
		_play_own(1, &"armor", db - 2.0)


func _play_own(slot: int, name: StringName, db: float) -> void:
	var stream := SoundBank.pick(name)
	if stream == null:
		return
	var a := _audio[slot]
	a.stream = stream
	a.volume_db = db + SoundBank.trim(name)
	a.pitch_scale = randf_range(0.92, 1.08)
	SoundBank.start(a)


func _soldier_steps() -> void:
	if battle == null or battle.count == 0:
		return
	var ear := voices.ear()
	for k in mini(SAMPLES, battle.count):
		var i := randi() % battle.count
		if battle.state[i] == BattleManager.State.DEAD:
			continue
		var cav: bool = battle.utype[i] == BattleManager.UnitType.CAVALRY
		var v: Vector3 = battle.vel[i]
		if v.x * v.x + v.z * v.z < MOVING * MOVING:
			continue
		var p: Vector3 = battle.pos[i]
		if p.distance_squared_to(ear) > SOLDIER_R * SOLDIER_R:
			continue
		if not voices.play(&"step", &"hoof" if cav else surface(p), p, randf_range(0.85, 1.12), -9.0 if cav else -14.0):
			return                       # 名額用完，這一輪不用再抽


## 腳下是什麼：城牆、橋等比地形高的地方是石地，雪地是雪，其他是草地
func surface(p: Vector3) -> StringName:
	var t := battle.terrain
	if t == null:
		return &"step_grass"
	if battle.siege != null and p.y - t.get_height(p.x, p.z) > 0.6:
		return &"step_stone"
	return &"step_snow" if t.terrain_type == BattleTerrain.Type.SNOW else &"step_grass"
