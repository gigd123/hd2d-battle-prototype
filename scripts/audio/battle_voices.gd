class_name BattleVoices
extends Node3D
## 戰場上的 3D 音效：固定數量的發聲器＋每種音效的每秒上限，千人混戰也不會變成噪音牆、不會拖慢遊戲。
##
## 規則：
## - 離鏡頭太遠、聽不到的直接略過，不佔名額（以前遠處的刀槍聲會把近處的名額用掉）
## - 每一類有自己的名額（秒），名額剩一半以下時只留近處的
## - 發聲器用完時，搶走「最不重要」的那個；新的更不重要就放棄

## 類別：[每秒上限, 重要性]
const KINDS := {
	&"clash": [10.0, 1.0],      # 士兵刀槍相擊、砍中
	&"arrow": [8.0, 0.8],       # 放箭、中箭
	&"step": [8.0, 0.3],        # 士兵腳步
	&"voice": [3.0, 1.6],       # 士兵陣亡的叫聲
	&"horse": [0.7, 1.6],       # 馬叫
	&"heavy": [8.0, 2.0],       # 衝撞、破盾
	&"key": [30.0, 4.0],        # 城門、戰吼、號角、猛擊：一定要聽到
}
const NEAR := 25.0
const VOICES := 24

@export var max_distance := 90.0
@export var unit_size := 16.0        # 幾公尺以內是原音量；再遠依距離變小（遠處的主戰場要隱約聽得到）

var played := 0                 # 統計（檢查用）
var dropped := 0

var _players: Array[AudioStreamPlayer3D] = []
var _score := PackedFloat32Array()
var _tokens: Dictionary = {}


func _ready() -> void:
	for i in VOICES:
		var a := AudioStreamPlayer3D.new()
		a.bus = &"SFX"
		a.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		a.attenuation_filter_db = -12.0          # 預設 -24 會讓遠處的刀槍聲悶到聽不見
		add_child(a)
		_players.append(a)
		_score.append(0.0)
	for k in KINDS:
		_tokens[k] = _cap(k)


func _cap(kind: StringName) -> float:
	return maxf(KINDS[kind][0] * 0.25, 2.0 if KINDS[kind][0] >= 2.0 else 1.0)      # 最多連續放四分之一秒的量，避免一瞬間全擠在一起


func _process(delta: float) -> void:
	var dt := minf(delta / maxf(Engine.time_scale, 0.001), 0.1)     # 命中停頓時照真實時間補名額
	for k in KINDS:
		_tokens[k] = minf(_tokens[k] + KINDS[k][0] * dt, _cap(k))


## 目前聽的位置：Godot 預設用畫面上的鏡頭
func ear() -> Vector3:
	var cam := get_viewport().get_camera_3d()
	return cam.global_position if cam else global_position


## reach = 聽得多遠的倍率（戰吼、城門這類大聲音傳得比較遠）。回傳有沒有真的放出來
func play(kind: StringName, name: StringName, at: Vector3, pitch := 1.0, db := 0.0, reach := 1.0) -> bool:
	var d := at.distance_to(ear())
	if d > max_distance * reach:
		return false
	var tokens: float = _tokens[kind]
	if tokens < 1.0 or (kind != &"key" and d > NEAR and tokens < _cap(kind) * 0.5):
		dropped += 1
		return false
	var stream := SoundBank.pick(name)
	if stream == null:
		return false
	var score: float = KINDS[kind][1] / (1.0 + d * 0.05)
	var slot := -1
	var worst := score
	for i in _players.size():
		if not _players[i].playing:
			slot = i
			break
		if _score[i] < worst:
			worst = _score[i]
			slot = i
	if slot == -1:
		dropped += 1
		return false
	_tokens[kind] = tokens - 1.0
	_score[slot] = score
	var a := _players[slot]
	a.unit_size = unit_size * reach
	a.max_distance = max_distance * reach
	a.global_position = at
	a.stream = stream
	a.pitch_scale = pitch
	a.volume_db = db + SoundBank.trim(name)
	SoundBank.start(a)
	played += 1
	return true
