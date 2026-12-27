class_name WorldMapParty
extends Node3D
## 大地圖上的一支軍隊（只有畫面）：領主騎馬帶旗，後面跟兩個人，用戰場的士兵圖。
## 領主 = 他自己的外型（WorldDefs 的 look → LordDefs），沒有的用名冊裡最高階的騎兵；跟班 = 人數最多的步兵與弓兵。看得出帶的是什麼兵。

const SCALE := 1.75                        # 比戰場的人放大多少，遠看才認得出來
const FLAG_SCALE := 1.6
const FLAG_UP := 2.0                       # 旗插在馬背後面，抬高才不會擋住領主
const FOLLOW := [Vector2(-2.5, -1.3), Vector2(-2.7, 1.2)]     # 跟班站在領主後方（x 往前、y 往右）
const FIGHT_GAP := 6.5
const GAIT := 1.3                          # 步伐快慢
const CRESTS := "res://art/hd/crests.png"

var _men: Array[Dictionary] = []           # {mmi, art, off}
var _flag: MultiMeshInstance3D
var _face := Vector2(1, 0)
var _phase := 0.0
var _last := 0.0
var _spot := Vector4.INF


func setup(p: Dictionary) -> void:
	var me: bool = p["id"] == WorldDefs.PLAYER
	var team: Color = WorldDefs.NATION_COLOR[p["nation"]]
	_face = Vector2(1, 0) if p["nation"] == "a" else Vector2(-1, 0)
	# 腳下一圈：玩家金色，其他國家色
	var ring := TorusMesh.new()
	ring.inner_radius = 2.05
	ring.outer_radius = 2.35
	ring.rings = 32
	ring.ring_segments = 4
	var base := MeshInstance3D.new()
	base.mesh = ring
	base.scale.y = 0.3
	base.position.y = 0.12
	base.material_override = WorldMapArt._mat(Color(0.95, 0.72, 0.25) if me else team)
	base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(base)
	var picks := men(p)
	for k in 3:
		if picks[k] != "":
			_add_man(picks[k], Vector2.ZERO if k == 0 else FOLLOW[k - 1], p["nation"])
	_add_flag(p, me)
	add_child(WorldMapArt.label("", 9.0, 34, Color(1.0, 0.9, 0.55) if me else team.lightened(0.6)))


## 畫哪三個人（配置 id，"" = 沒有）：領主、步兵、弓兵
static func men(p: Dictionary) -> Array:
	var lord := WorldBattle.lord_loadout(p)
	if lord == "":
		lord = _pick(p, 2, true)
	if lord == "" and p["id"] == WorldDefs.PLAYER:      # 開局沒有騎兵：自己還是騎著馬
		lord = WorldEco.first_rider(p["nation"])
	if WorldBandits.is_one(p):                 # 強盜頭子走路，排在最前面
		lord = _pick(p, 0, true)
	return [lord, _pick(p, 0, false), _pick(p, 1, false)]


## 名冊裡某一線（0 步、1 弓、2 騎）的代表：top = 最高階，否則人最多的。看編成不看現有人數，打完仗外觀不會變
static func _pick(p: Dictionary, unit: int, top: bool) -> String:
	var best := ""
	var score := -1.0
	for r in p["troops"]:
		if int(r["unit"]) == unit:
			var s: float = WorldBattle._worth(r["loadout"]) if top else float(r["cap"])
			if s > score:
				score = s
				best = r["loadout"]
	return best


func _add_man(loadout: String, off: Vector2, nation: String) -> void:
	var art := SoldierArt.for_loadout(UnitDefs.index_of(loadout))
	if art.hd == null:
		return                             # 佔位畫面風格：只有底座與旗子
	var mat := art.hd.material("res://shaders/soldier_hd.gdshader")
	mat.set_shader_parameter("pixel_size", art.hd.pixel_size * SCALE)
	var mmi := _single(mat)
	mmi.multimesh.set_instance_color(0, Color.BLUE if nation == "a" else Color.RED)
	HdAtlas.register_caster(mmi)
	add_child(mmi)
	_men.append({"mmi": mmi, "art": art, "off": off})


static func _single(mat: Material) -> MultiMeshInstance3D:
	var quad := QuadMesh.new()
	quad.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = 1
	# 沒設過的格子內容不固定，旗子會時有時無
	mm.set_instance_transform(0, Transform3D())
	mm.set_instance_color(0, Color.WHITE)
	mm.set_instance_custom_data(0, Color(0, 0, 0, 0))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.custom_aabb = AABB(Vector3(-6, -2, -6), Vector3(12, 12, 12))     # 紙片在著色器裡才轉向，引擎算不到範圍
	return mmi


## 每位領主一個家徽；邊框玩家金色、其他國家色
func _add_flag(p: Dictionary, me: bool) -> void:
	var idx := 0
	for k in WorldDefs.parties.size():
		if WorldDefs.parties[k]["id"] == p["id"]:
			idx = k
	_flag = flag_node(WorldTribes.flag_of(p["id"], p["nation"]), idx, 0.03125 * FLAG_SCALE, me)
	_flag.name = "Flag"
	add_child(_flag)


## 一面旗（桿底在原點）：國家底色＋家徽 crest。據點的旗也用這個。px = 一格像素多大
static func flag_node(nation: String, crest: int, px: float, gold_edge: bool) -> MultiMeshInstance3D:
	var tribe: Dictionary = TribeFlags.TRIBES.get(nation, {})      # 蠻族部落：旗色與圖騰照部落，不用領主家徽
	var crests := (load(CRESTS if tribe.is_empty() else TribeFlags.TOTEMS) as Texture2D).get_image()
	if crests.is_compressed():
		crests.decompress()
	var edge: Color = BattleFlags.EDGE[0 if nation == "a" else 1] if tribe.is_empty() else tribe["edge"]
	var img := Image.create(BattleFlags.CELL.x, BattleFlags.CELL.y, false, Image.FORMAT_RGBA8)
	BattleFlags.paint_flag(img, 0, nation, Color(0.95, 0.72, 0.25) if gold_edge else edge,
		crest % BattleFlags.CREST_COUNT if tribe.is_empty() else tribe["totem"], true, crests)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/battle_flag.gdshader")
	mat.set_shader_parameter("atlas", ImageTexture.create_from_image(img))
	mat.set_shader_parameter("cell", Vector2(BattleFlags.CELL))
	mat.set_shader_parameter("pole_x", float(BattleFlags.POLE_X))
	mat.set_shader_parameter("pixel_size", px)
	mat.set_shader_parameter("pitch_comp", GameConfig.pitch_compensation)
	mat.set_shader_parameter("lit", GameConfig.hd_units())
	return _single(mat)


## 每幀：朝著移動方向、走路或站著；交戰中朝對手揮武器
func animate(p: Dictionary, from: Vector2, running: bool, cam: Basis, clock: float) -> void:
	var dt := clampf(clock - _last, 0.0, 0.1)
	_last = clock
	var step: Vector2 = p["pos"] - from
	var walking := running and step.length() > 0.0001
	if walking:
		_face = step.normalized()
		_phase += dt * GAIT
	var fight: bool = p["fight"] != "" and running
	var side := Vector2(-_face.y, _face.x)
	var spot := Vector4(p["pos"].x, p["pos"].y, _face.x, _face.y)
	var moved := spot != _spot
	_spot = spot
	for k in _men.size():
		var m := _men[k]
		var off: Vector2 = _face * m["off"].x + side * m["off"].y
		var dir := DirectionUtil.resolve_with(Vector3(_face.x, 0, _face.y), cam, 8, true)
		var kind := SoldierArt.Kind.IDLE
		var progress := 0.0
		if fight:
			kind = SoldierArt.Kind.ATTACK
			progress = fposmod(clock * 0.9 + k * 0.37, 1.0)
		elif walking:
			kind = SoldierArt.Kind.WALK
		var row: int = m["art"].row_for(kind, _phase + k * 0.3 if walking else clock + k * 0.4, progress, 1.0)
		var mm: MultiMesh = m["mmi"].multimesh
		mm.set_instance_custom_data(0, Color(row * 8 + dir.x, float(dir.y), 0.0, 0.0))
		if moved:                              # 地面高度要查河與丘陵，站著不動就不重查
			m["mmi"].position = Vector3(off.x, WorldMapArt.stand(p["pos"] + off) - WorldMapArt.stand(p["pos"]), off.y)
	var at := -_face * 1.5
	_flag.position = Vector3(at.x, 0, at.y)
	_flag.multimesh.set_instance_custom_data(0, Color(0.0, 1.0 if _face.dot(Vector2(cam.x.x, cam.x.z)) > 0.0 else 0.0, position.x, FLAG_UP))


## 交戰中：面向對手，並且畫面上各退開一點，兩隊人才不會疊在一起
func face_foe(me: Vector2, foe: Vector2) -> void:
	var d := foe - me
	_face = d.normalized() if d.length() > 0.01 else _face
	var at := me - _face * maxf(FIGHT_GAP - d.length(), 0.0) * 0.5
	position = WorldMapArt.at3(at)
