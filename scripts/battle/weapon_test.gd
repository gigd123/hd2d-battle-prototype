class_name WeaponTest
extends TroopParade
## 測試武器的場景（測試功能；Leo 2027-01-01）：試各種近戰武器馬上、步戰同一個攻擊距離，每把有幾種距離可以切。
## GameConfig.weapon_test = "yard" 打木人：敵人站著不還手、打不死，騎過去或走過去砍都可以，右上角寫打中時離多遠；
## "fight" 跟士兵實戰：各 24 人，玩家開局騎馬，倒下會重生。
## 按鍵：Q 換同類的下一把、T 換距離、U 換單手／雙手／長柄。
## 木人借用閱兵場的排法（BattleManager.spawn_parade），只是站在敵方。

## 每一類的武器：id（WeaponDefs）、三種距離（短、正式、長；馬上步戰一樣）、old = 2027-01-01 改之前的 [步戰, 馬上]
## （正式的那一欄就是正式武器的距離。玩家有的武器寫玩家以前的距離，玩家沒有的是士兵的）
const SETS := [
	{"name": "單手武器", "weapons": [
		{"id": "test_cav_sword", "r": [1.45, 1.55, 1.7], "old": [1.5, 1.9]},
		{"id": "sword", "r": [1.35, 1.45, 1.6], "old": [1.45, 2.2]},
		{"id": "axe_hl", "r": [1.35, 1.5, 1.65], "old": [1.55, 2.3]},
		{"id": "axe_hs", "r": [1.1, 1.25, 1.4], "old": [1.2, 2.0]},
		{"id": "mace_hl", "r": [1.35, 1.5, 1.65], "old": [1.5, 2.25]},
		{"id": "mace_hs", "r": [1.05, 1.2, 1.35], "old": [1.15, 1.9]},
		{"id": "test_dagger", "r": [1.0, 1.25, 1.4], "old": [1.4, 1.4]}]},
	{"name": "雙手武器", "weapons": [
		{"id": "test_cav_greatsword", "r": [1.85, 2.0, 2.15], "old": [2.0, 2.3]},
		{"id": "greatsword", "r": [1.75, 1.9, 2.05], "old": [2.05, 2.7]},
		{"id": "axe_ts", "r": [1.55, 1.7, 1.85], "old": [1.7, 2.4]},
		{"id": "mace_ts", "r": [1.45, 1.6, 1.75], "old": [1.6, 2.3]},
		{"id": "modao", "r": [2.05, 2.2, 2.35], "old": [2.35, 3.0]}]},
	{"name": "長柄武器", "weapons": [
		{"id": "spear", "r": [2.1, 2.4, 2.7], "old": [2.7, 3.6]},
		{"id": "axe_tl", "r": [2.2, 2.4, 2.6], "old": [2.6, 3.3]},
		{"id": "mace_tl", "r": [2.0, 2.15, 2.3], "old": [2.3, 3.0]}]},
]
const OPTIONS := ["短", "正式", "長", "舊版"]

static var set_i := 0                       # 重新載入場景後留在同一類
static var opt := 1                         # 換武器時距離選項不變，方便比較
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
	s.player_weapons = SETS[set_i]["weapons"].map(func(w): return w["id"])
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
	_apply()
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


## 目前這把武器在 SETS 的資料
func _cur() -> Dictionary:
	var id: String = WeaponDefs.ALL[bf.player.weapon]["id"]
	for w: Dictionary in SETS[set_i]["weapons"]:
		if w["id"] == id:
			return w
	return {}


func _apply() -> void:
	var w := _cur()
	if w.is_empty() or bf.player.hero:
		bf.player.test_reach = Vector2.ZERO
	elif opt < 3:
		bf.player.test_reach = Vector2.ONE * float(w["r"][opt])
	else:
		bf.player.test_reach = Vector2(w["old"][0], w["old"][1])


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo or bf == null or bf.player == null:
		return
	if k.physical_keycode == KEY_T:
		opt = (opt + 1) % OPTIONS.size()
	elif k.physical_keycode == KEY_U:
		set_i = (set_i + 1) % SETS.size()
		bf.player.configure(bf.player.team, SETS[set_i]["weapons"].map(func(w): return w["id"]))
		bf.player.weapon_changed.emit(bf.player.weapon_name())
	else:
		return
	_apply()
	get_viewport().set_input_as_handled()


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
	var w := _cur()
	var row := PackedStringArray()
	if not w.is_empty():
		for k in 4:
			var t: String = "%s %.2f" % [OPTIONS[k], w["r"][k]] if k < 3 else "舊版 步%.2f／馬%.2f" % w["old"]
			row.append("【%s】" % t if k == opt else t)
	return "%s：%s\n%s，攻擊距離 %.2f 公尺（%s）\n%s\n最近的敵人：%s\n上次打中：%s\n（距離算到對方身體中心）\nQ 換武器　T 換距離　U 換單手、雙手、長柄" % [SETS[set_i]["name"], pl.weapon_name(),
		"馬上" if pl.mounted else "步戰", pl.reach(), OPTIONS[opt], "　".join(row), "%.1f 公尺" % near if near < 99.0 else "沒有", _hit_text]
