class_name TownFolk
extends Node3D
## 據點裡站著或來回走的人（只有畫面）。守衛用各國兵種的圖；居民（folk）用各國平民男、女的圖，只有站與走。
## 之後的店主、領主、任務人物可以接在這裡（有名字、能對話的另外加 interactable，見 Interaction）。

## 國家 → 外觀 → [圖集, 圖層]
const LOOKS := {
	"a": {"guard": ["look_a_spearman", ["body", "shield", "spear"]], "swordsman": ["look_a_swordsman", ["body", "shield", "sword"]],
		"archer": ["look_a_archer", ["body", "bow"]]},
	"b": {"guard": ["look_b_spearman", ["body", "shield", "spear"]], "swordsman": ["look_b_dao_shield", ["body", "shield", "sword"]],
		"archer": ["look_b_crossbow", ["body", "crossbow"]]},
	"c": {"guard": ["look_c_infantry", ["body", "shield", "spear"]], "swordsman": ["look_c_heavy_inf", ["body", "shield", "axe_hl"]],
		"archer": ["look_c_archer", ["body", "bow"]]},
	"d": {"guard": ["look_d_sword_warrior", ["body", "shield", "sword"]], "swordsman": ["look_d_heavy_sword", ["body", "shield", "axe_hl"]],
		"archer": ["look_d_archer", ["body", "bow"]]},
	"e": {"guard": ["look_e_infantry", ["body", "shield", "sword"]], "swordsman": ["look_e_heavy_inf", ["body", "shield", "axe_hl"]],
		"archer": ["look_e_xbow", ["body", "crossbow"]]},
	# 蠻族四群
	"n": {"guard": ["look_n_lancer", ["body", "shield", "spear"]], "swordsman": ["look_n_heavy_lancer", ["body", "shield", "sword"]],
		"archer": ["look_n_horse_archer", ["body", "bow"]]},
	"o": {"guard": ["look_o_spearman", ["body", "shield", "spear"]], "swordsman": ["look_o_scimitar", ["body", "shield", "sword"]],
		"archer": ["look_o_archer", ["body", "bow"]]},
	"f": {"guard": ["look_f_spearman", ["body", "shield", "spear"]], "swordsman": ["look_f_mace", ["body", "shield", "mace_hl"]],
		"archer": ["look_f_archer", ["body", "bow"]]},
	"m": {"guard": ["look_m_spearman", ["body", "shield", "spear"]], "swordsman": ["look_m_assault", ["body", "shield", "sword"]],
		"archer": ["look_m_xbow", ["body", "crossbow"]]},
}
const GUARD_TINTS := {"a": PlayerController.PLAYER_TINT, "b": Color(0.62, 0.16, 0.12), "c": Color(0.34, 0.33, 0.33), "d": Color(0.50, 0.34, 0.18), "e": Color(0.30, 0.32, 0.37),
	"n": Color(0.24, 0.40, 0.54), "o": Color(0.62, 0.40, 0.12), "f": Color(0.24, 0.23, 0.23), "m": Color(0.34, 0.34, 0.32)}
## 平民主要那件衣服的布色，輪流用：A 染色羊毛、B 麻布與草木染、C 沒染的羊毛與冰藍、D 赭黃與暗紅、E 磚紅、苔綠、赭黃、灰藍、棕、灰（只有士兵才一身灰黑）
const CLOTHS := {
	"a": [Color(0.46, 0.30, 0.19), Color(0.33, 0.40, 0.25), Color(0.42, 0.18, 0.14), Color(0.28, 0.36, 0.52), Color(0.58, 0.47, 0.27)],
	"b": [Color(0.52, 0.43, 0.30), Color(0.34, 0.11, 0.09), Color(0.27, 0.36, 0.36), Color(0.38, 0.40, 0.26), Color(0.42, 0.30, 0.22)],
	"c": [Color(0.49, 0.48, 0.45), Color(0.34, 0.34, 0.36), Color(0.27, 0.39, 0.50), Color(0.43, 0.36, 0.29)],
	"d": [Color(0.54, 0.38, 0.16), Color(0.42, 0.13, 0.11), Color(0.36, 0.36, 0.24), Color(0.40, 0.31, 0.22), Color(0.27, 0.33, 0.38)],
	"e": [Color(0.40, 0.17, 0.12), Color(0.27, 0.33, 0.19), Color(0.48, 0.34, 0.15), Color(0.21, 0.30, 0.40), Color(0.36, 0.25, 0.17), Color(0.24, 0.26, 0.30)],
	"n": [Color(0.23, 0.36, 0.48), Color(0.50, 0.36, 0.18), Color(0.42, 0.16, 0.13), Color(0.48, 0.45, 0.38), Color(0.28, 0.35, 0.24)],
	"o": [Color(0.56, 0.48, 0.36), Color(0.52, 0.30, 0.12), Color(0.20, 0.36, 0.38), Color(0.44, 0.15, 0.11), Color(0.32, 0.28, 0.26)],
	"f": [Color(0.27, 0.24, 0.22), Color(0.34, 0.15, 0.12), Color(0.30, 0.33, 0.24), Color(0.38, 0.30, 0.22), Color(0.30, 0.34, 0.38)],
	"m": [Color(0.36, 0.36, 0.35), Color(0.40, 0.30, 0.20), Color(0.24, 0.31, 0.40), Color(0.34, 0.24, 0.31), Color(0.44, 0.40, 0.32)],
}
## 有好幾套平民服裝的國家：每種性別幾套（第 2 套起圖集名稱後面加編號），沒寫 = 1
const OUTFITS := {"e": 3}
const SPEED := 1.25
const STRIDE := 1.9
const WOMAN_SPEED := 1.05               # 穿長裙步子小：一步跨多遠要跟圖上的腿一致，腳才不會滑
const WOMAN_STRIDE := 1.05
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
var _speed := SPEED
var _stride := STRIDE
var fallen := -1.0                       # 倒下多久了（投石機的人手會被殺）；< 0 = 站著


## kind：folk 居民、LOOKS 裡的兵種、"lord:<LordDefs 的 id>" 有名字的領主（不拿武器）、"as:<圖集>" 指定的外型
## 回傳 false = 沒有圖（舊美術或檔案不在），這個人不出現。no = 這座據點的第幾個居民：男女、服裝、布色都輪流，旁邊的人才不會撞衫
func setup(kind: String, path: Array[Vector3], face: Vector2, rng: RandomNumberGenerator, nation := "a", no := 0) -> bool:
	var folk := kind == "folk"
	var woman := no % 2 == 0
	var outfit := no / 2 % int(OUTFITS.get(nation, 1)) + 1
	var lk: Array
	if folk:
		lk = ["look_p_%s_%s%s" % [nation, "woman" if woman else "man", "" if outfit == 1 else str(outfit)], ["body"]]
	elif kind.begins_with("lord:"):
		lk = [LordDefs.look_set(kind.get_slice(":", 1)), ["body"]]
	elif kind.begins_with("as:"):              # 指定的一套圖（旅店裡的夥伴）
		lk = [kind.get_slice(":", 1), ["body"]]
	else:
		lk = LOOKS[nation][kind]
	_set = GameConfig.baked_set(lk[0])
	if _set == null:
		return false
	if folk and woman:
		_speed = WOMAN_SPEED
		_stride = WOMAN_STRIDE
	var cloths: Array = CLOTHS[nation]
	_vis = LayeredActorVisual.new()
	_vis.setup_main_baked(_set, (lk[1] as Array).filter(func(l: String) -> bool: return _set.has_layer(l)),
		cloths[(no + no / cloths.size()) % cloths.size()] if folk else GUARD_TINTS[nation])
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
	if fallen >= 0.0:
		fallen += delta
		_vis.update_visual(_pos, _face, cam, _set.row_at_time("death", fallen))
		return
	var moving := false
	if _path.size() > 1:
		_wait -= delta
		var to := _path[_i + _dir] - _pos
		to.y = 0.0
		if _wait <= 0.0 and not _player_ahead(to):
			moving = true
			_face = _face.lerp(to.normalized(), minf(delta * 6.0, 1.0)).normalized()
			_pos += to.normalized() * minf(_speed * delta, to.length())
			_phase += _speed * delta / _stride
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


func fall() -> void:
	fallen = 0.0


## 玩家擋在前面就停下來等
func _player_ahead(to: Vector3) -> bool:
	if player == null:
		return false
	var d := player.global_position - _pos
	d.y = 0.0
	return d.length() < 1.6 and d.dot(to) > 0.0
