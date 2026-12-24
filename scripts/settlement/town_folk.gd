class_name TownFolk
extends Node3D
## 據點裡站著或來回走的人（只有畫面）。暫時借用各國兵種的圖：守衛用長槍兵；居民用低階兵的衣服，不拿武器。
## 之後的店主、領主、任務人物可以接在這裡（有名字、能對話的另外加 interactable，見 Interaction）。

## 國家 → 外觀 → [圖集, 圖層]；folk 從 FOLK 裡隨機挑
const LOOKS := {
	"a": {"guard": ["look_a_spearman", ["body", "shield", "spear"]], "swordsman": ["look_a_swordsman", ["body", "shield", "sword"]],
		"archer": ["look_a_archer", ["body", "bow"]], "folk": ["", ["body"]]},
	"b": {"guard": ["look_b_spearman", ["body", "shield", "spear"]], "swordsman": ["look_b_dao_shield", ["body", "shield", "sword"]],
		"archer": ["look_b_strongbow", ["body", "bow"]], "folk": ["", ["body"]]},
	"c": {"guard": ["look_c_infantry", ["body", "shield", "spear"]], "swordsman": ["look_c_heavy_inf", ["body", "shield", "axe_hl"]],
		"archer": ["look_c_archer", ["body", "bow"]], "folk": ["", ["body"]]},
	"d": {"guard": ["look_d_sword_warrior", ["body", "shield", "sword"]], "swordsman": ["look_d_heavy_sword", ["body", "shield", "axe_hl"]],
		"archer": ["look_d_archer", ["body", "bow"]], "folk": ["", ["body"]]},
	"e": {"guard": ["look_e_infantry", ["body", "shield", "sword"]], "swordsman": ["look_e_heavy_inf", ["body", "shield", "axe_hl"]],
		"archer": ["look_e_xbow", ["body", "crossbow"]], "folk": ["", ["body"]]},
}
const FOLK := {"a": ["look_a_militia", "look_a_squire", "look_a_militia_archer"], "b": ["look_b_levy", "look_b_levy_archer", "look_b_levy_rider"],
	"c": ["look_c_militia", "look_c_militia_archer"], "d": ["look_d_tribal", "look_d_tribal_rider", "look_d_skirmisher"],
	"e": ["look_e_levy", "look_e_levy", "look_e_light_cav"]}
const GUARD_TINTS := {"a": PlayerController.PLAYER_TINT, "b": Color(0.62, 0.16, 0.12), "c": Color(0.34, 0.33, 0.33), "d": Color(0.50, 0.34, 0.18), "e": Color(0.30, 0.32, 0.37)}
const FOLK_TINTS := [Color(0.46, 0.32, 0.22), Color(0.34, 0.42, 0.28), Color(0.56, 0.30, 0.24), Color(0.52, 0.48, 0.38), Color(0.30, 0.36, 0.50)]
const CLOTH_TINTS := [Color(1.0, 0.86, 0.68), Color(0.94, 0.84, 0.74), Color(1.0, 0.93, 0.78), Color(0.90, 0.93, 0.78)]
const SPEED := 1.25
const STRIDE := 1.9
const SEE := 75.0                        # 比這更遠的人不更新

var player: PlayerController
var terrain: BattleTerrain
var _vis: LayeredActorVisual
var _set: BakedSpriteSet
var _path: Array[Vector3] = []
var _i := 0
var _dir := 1
var _pos := Vector3.ZERO
var _face := Vector3(0, 0, 1)
var _wait := 0.0
var _phase := 0.0
var _t := 0.0


## 回傳 false = 沒有圖（舊美術或檔案不在），這個人不出現
func setup(kind: String, path: Array[Vector3], face: Vector2, rng: RandomNumberGenerator, nation := "a") -> bool:
	var lk: Array = LOOKS[nation][kind]
	_set = GameConfig.baked_set(lk[0] if lk[0] != "" else FOLK[nation][rng.randi() % (FOLK[nation] as Array).size()])
	if _set == null:
		return false
	_vis = LayeredActorVisual.new()
	_vis.setup_main_baked(_set, (lk[1] as Array).filter(func(l: String) -> bool: return _set.has_layer(l)),
		GUARD_TINTS[nation] if kind != "folk" else FOLK_TINTS[rng.randi() % FOLK_TINTS.size()])
	if kind == "folk":
		_vis.set_main_tint(CLOTH_TINTS[rng.randi() % CLOTH_TINTS.size()])   # 兵種圖的藍白制服壓成粗布的顏色
	add_child(_vis)
	_path = path
	_pos = path[0]
	if face != Vector2.ZERO:
		_face = Vector3(face.x, 0, face.y).normalized()
	_t = rng.randf() * 10.0
	_wait = rng.randf() * 4.0
	return true


func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	_t += delta
	var moving := false
	if _path.size() > 1:
		_wait -= delta
		var to := _path[_i + _dir] - _pos
		to.y = 0.0
		if _wait <= 0.0 and not _player_ahead(to):
			moving = true
			_face = _face.lerp(to.normalized(), minf(delta * 6.0, 1.0)).normalized()
			_pos += to.normalized() * minf(SPEED * delta, to.length())
			_phase += SPEED * delta / STRIDE
			if to.length() < 0.15:
				_i += _dir
				if _i + _dir < 0 or _i + _dir >= _path.size():
					_dir = -_dir
					_wait = 4.0
	var near := _pos.distance_squared_to(cam.global_position) < SEE * SEE
	_vis.visible = near
	if not near:
		return
	_pos.y = terrain.get_height(_pos.x, _pos.z)
	_vis.update_visual(_pos, _face, cam, _set.row_at_progress("walk", fmod(_phase, 1.0)) if moving else _set.row_at_time("idle", _t))


## 玩家擋在前面就停下來等
func _player_ahead(to: Vector3) -> bool:
	if player == null:
		return false
	var d := player.global_position - _pos
	d.y = 0.0
	return d.length() < 1.6 and d.dot(to) > 0.0
