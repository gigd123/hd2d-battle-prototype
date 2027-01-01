class_name WeaponTest
extends TroopParade
## 測試武器的場景（測試功能；Leo 2027-01-01）：試馬上、步戰攻擊距離一樣的武器（WeaponDefs 裡 test = true 的）。
## GameConfig.weapon_test = "yard" 打木人：敵人站著不還手、打不死，騎過去或走過去砍都可以，右上角寫打中時離多遠；
## "fight" 跟士兵實戰：各 24 人，玩家開局騎馬，倒下會重生。
## 木人借用閱兵場的排法（BattleManager.spawn_parade），只是站在敵方。

## 玩家帶的武器，Q 依序換。最後一把是現在遊戲裡的單手劍，當對照（馬上會自動加長）
const WEAPONS := ["test_cav_sword1", "test_cav_sword2", "test_sword", "test_cav_greatsword", "test_greatsword", "test_dagger", "sword"]
const DUMMY_HP := 100000.0
const DUMMY_FOOT := "tt:b:b_modao"          # 不拿盾，不會把刀彈開
const DUMMY_CAV := "tt:b:b_light_cav"

var bf: Battlefield
var _hit_text := "還沒打中"
var _hurt := {}                             # 木人 → 還要晃多久


func _build() -> void:
	map_size = 160
	for k in 9:
		_dummy(DUMMY_FOOT, 0, Vector3(-20.0 + k * 6.0, 0, 0), 1)
	for k in 6:
		_dummy(DUMMY_CAV, 2, Vector3(-20.0 + k * 9.0, 0, 16), 1)
	for k in 4:
		_dummy(DUMMY_FOOT, 0, Vector3(-16.0 + k * 13.0, 0, -16), 8)


func _dummy(loadout: String, unit: int, at: Vector3, n: int) -> void:
	groups.append({"fac": "b", "troop": "", "unit": unit, "loadout": UnitDefs.index_of(loadout), "count": n, "big": false, "lord": {},
		"anchor": at, "width": 2.0, "team": 1})


func make_setup() -> BattleSetup:
	var s := BattleSetup.make_default()
	s.terrain_type = BattleTerrain.Type.PLAINS
	s.player_side = 0
	s.player_mounted = true
	s.player_weapons = WEAPONS.duplicate()
	s.player_respawn = true
	s.player_counts = false
	s.player_hero = false
	s.map_size = map_size
	s.armies = [[], []]
	if GameConfig.weapon_test != "yard":
		for side in 2:
			s.armies[side] = [{"unit": 0, "loadout": "tt:a:a_heavy_inf", "count": 18}, {"unit": 2, "loadout": "tt:a:a_light_cav", "count": 6}]
		s.nation = ["a", "a"]
	s.morale = false
	return s


func start_position() -> Vector3:
	return Vector3(-36, 0, 2.2)


func build_labels(terrain: BattleTerrain) -> void:
	for r: Array in [["單獨的步兵", 0.0], ["騎兵", 16.0], ["擠在一起的步兵", -16.0]]:
		_label(r[0], Vector3(-27, 0, r[1]), 2.6, 60, Color(1.0, 0.84, 0.45), terrain)


## 木人沒有兵種說明（閱兵場靠近時會查兵種表），右上角改寫 info()
func info_at(_p: Vector3) -> String:
	return ""


func _ready() -> void:
	bf = get_parent() as Battlefield


func _physics_process(delta: float) -> void:
	if bf == null or bf.player == null or bf.battle == null:
		return
	if not bf.player.hit_detail.is_connected(_on_hit):
		bf.player.hit_detail.connect(_on_hit)
	if bf.parade != self:
		return
	var b := bf.battle
	for i in b.count:
		b.hp[i] = DUMMY_HP
		if b.horse_hp[i] > 0.0:
			b.horse_hp[i] = DUMMY_HP
		b.vel[i] = Vector3.ZERO
		if _hurt.has(i):
			_hurt[i] -= delta
			if _hurt[i] <= 0.0:
				_hurt.erase(i)
				b.stun[i] = 0.0
		elif b.stun[i] > 0.0:
			_hurt[i] = 0.35


func _on_hit(point: Vector3, damage: float, _killed: bool, _closing: float) -> void:
	var p := bf.player.global_position
	# hit_detail 的點在敵人中心往玩家 0.3 公尺
	_hit_text = "%.1f 公尺，傷害 %d（%s）" % [Vector2(point.x - p.x, point.z - p.z).length() + 0.3, roundi(damage), "馬上" if bf.player.mounted else "步戰"]


## 右上角的說明，每幀更新
func info() -> String:
	var pl := bf.player
	if pl == null or bf.battle == null:
		return ""
	var near := INF
	for i in bf.battle.count:
		if bf.battle.team[i] != pl.team and bf.battle.state[i] != BattleManager.State.DEAD:
			var q := bf.battle.pos[i]
			near = minf(near, Vector2(q.x - pl.global_position.x, q.z - pl.global_position.z).length())
	return "%s\n%s，攻擊距離 %.2f 公尺\n最近的敵人：%s\n上次打中：%s\n（距離算到對方身體中心）" % [pl.weapon_name(), "馬上" if pl.mounted else "步戰", pl.reach(),
		"%.1f 公尺" % near if near < 99.0 else "沒有", _hit_text]
