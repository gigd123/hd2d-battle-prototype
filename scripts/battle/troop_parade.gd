class_name TroopParade
extends Node3D
## 兵種閱兵場（測試功能；Leo 2026-12-23）：平原上把各國所有兵種排好，玩家騎馬一國一國看。
## 一國一排（步兵線 → 弓兵線 → 騎兵線，各線由低階到高階），每種兵一組、頭上掛名牌；騎近時右上角顯示裝備說明。
## 名單直接讀 TroopTree.nations()：國家檔加了兵種或新國家（有預設軍團 army 的），這裡自動多出來。
## 每國最左邊先站國王與領主（LordDefs，一人一組），再接兵種。
## 只負責排位置與名牌；士兵由 BattleManager.spawn_parade() 生成，站著不打。

const PER_TROOP := 5
const PER_TROOP_MIX := 10               # 每人隨機配武器的兵種多站一排，才看得到不同武器
const LORD_W := {true: 3.4, false: 2.0}  # 領主一人佔多寬（騎馬、步行）
const GAP := 3.2                        # 兩組之間（公尺）
const ROW_GAP := 24.0                   # 兩國之間
const PATH := 6.5                       # 玩家騎馬的路線離前排多遠
const FACE := Vector3(0, 0, 1)          # 士兵面向
const INFO_RANGE := 9.0                 # 多近才顯示說明
const EDGE := 0.8                       # 地圖外圍 20% 是抬高的邊界（BattleTerrain._height_at），隊伍排在裡面

## 每組：{fac, troop, unit, loadout, count, anchor（前排中央）, width, lord（LordDefs 的一筆，兵種 = 空）}
var groups: Array = []
## 每國一排：{id, name, x0（最左邊）, z}
var rows: Array = []
var map_size := 240


func _init() -> void:
	name = "TroopParade"
	_build()


func _build() -> void:
	var nations := TroopTree.nations()
	nations.sort_custom(func(a, b): return a["name"] < b["name"])     # A、B、C、D、E
	var longest := 0.0
	for r in nations.size():
		var fac := TroopTree.faction(nations[r]["id"])
		var z := (r - (nations.size() - 1) * 0.5) * ROW_GAP
		var x := 0.0
		var from := groups.size()
		for l in LordDefs.of(fac["id"]):
			var lu := int(TroopTree.LINES[fac["troops"][l["troop"]]["line"]])
			var lw: float = LORD_W[lu == 2]
			groups.append({"fac": fac["id"], "troop": l["troop"], "unit": lu, "loadout": UnitDefs.index_of(LordDefs.config_id(l["id"])),
				"count": 1, "big": false, "lord": l, "anchor": Vector3(x + lw * 0.5, 0, z), "width": lw})
			x += lw + 2.0
		if x > 0.0:
			x += GAP
		for tid in _sorted_troops(fac):
			var t: Dictionary = fac["troops"][tid]
			var unit := int(TroopTree.LINES[t["line"]])
			var w: float = 4.0 * float(TroopDefs.get_def(unit)["spacing"])
			var big := bool(TroopDefs.HORSES.get(t.get("horse", ""), {}).get("elephant", false))      # 戰象：只站一頭
			if big:
				w *= 0.5
			groups.append({"fac": fac["id"], "troop": tid, "unit": unit,
				"loadout": UnitDefs.index_of(TroopTree.config_id(fac["id"], tid)),
				"count": 1 if big else (PER_TROOP_MIX if TroopTree.kits_of(t).size() > 1 else PER_TROOP), "big": big, "lord": {},
				"anchor": Vector3(x + w * 0.5, 0, z), "width": w})
			x += w + GAP
		var len := x - GAP
		longest = maxf(longest, len)
		for k in range(from, groups.size()):
			groups[k]["anchor"].x -= len * 0.5
		rows.append({"id": fac["id"], "name": fac["name"], "x0": -len * 0.5, "z": z})
	var need := maxf(longest + 24.0, nations.size() * ROW_GAP) / EDGE
	for m in BattleSetup.MAP_SIZES:
		map_size = m
		if m >= need:
			break


## 步兵線、弓兵線、騎兵線，各線由低階到高階；同階照國家檔的順序
static func _sorted_troops(fac: Dictionary) -> Array:
	var ids: Array = (fac["order"] as Array).duplicate()
	var key := func(tid: String) -> int:
		var t: Dictionary = fac["troops"][tid]
		return int(TroopTree.LINES[t["line"]]) * 10000 + int(t["tier"]) * 100 + (fac["order"] as Array).find(tid)
	ids.sort_custom(func(a, b): return key.call(a) < key.call(b))
	return ids


func make_setup() -> BattleSetup:
	var s := BattleSetup.make_default()
	s.terrain_type = BattleTerrain.Type.PLAINS
	s.map_size = map_size
	s.armies = [[], []]
	s.player_mounted = true
	s.morale = false
	s.formation = false
	return s


## 玩家起點：第一國那排的最左邊前方，面向整排
func start_position() -> Vector3:
	return Vector3(rows[0]["x0"] - 9.0, 0, rows[0]["z"] + FACE.z * PATH)


func build_labels(terrain: BattleTerrain) -> void:
	for g in groups:
		var t: Dictionary = TroopTree.faction(g["fac"])["troops"][g["troop"]]
		var up := 3.9 if TroopDefs.get_def(g["unit"])["mounted"] else 2.9
		if g["big"]:
			up = 5.6
		if not (g["lord"] as Dictionary).is_empty():
			_label(LordDefs.full_name(g["lord"]).replace(" ", "\n"), g["anchor"], up + 0.3, 36, Color(1.0, 0.84, 0.45), terrain)
			continue
		_label("%s\n%d 階" % [t["name"], int(t["tier"])], g["anchor"], up, 36, Color(1.0, 0.97, 0.88), terrain)
	for r in rows:
		_label(r["name"], Vector3(r["x0"] - 7.0, 0, r["z"]), 3.2, 84, Color(1.0, 0.84, 0.45), terrain)


func _label(text: String, at: Vector3, up: float, size: int, c: Color, terrain: BattleTerrain) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.pixel_size = 0.012
	l.outline_size = 12
	l.modulate = c
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	l.position = Vector3(at.x, terrain.get_height(at.x, at.z) + up, at.z)
	l.visibility_range_end = 60.0       # 遠處的不畫，不然整片都是字
	add_child(l)


## 離 p 最近的一組的說明（太遠回傳空字串）
func info_at(p: Vector3) -> String:
	var best := {}
	var bd := INFO_RANGE
	for g in groups:
		var a: Vector3 = g["anchor"]
		var d := Vector2(maxf(absf(p.x - a.x) - g["width"] * 0.5, 0.0), p.z - a.z).length()
		if d < bd:
			bd = d
			best = g
	if best.is_empty():
		return ""
	var fac := TroopTree.faction(best["fac"])
	var t: Dictionary = fac["troops"][best["troop"]]
	var lord: Dictionary = best["lord"]
	if not lord.is_empty():
		t = LordDefs.troop_of(fac, lord)
	var from: String = fac["name"] + ("・" + TribeFlags.TRIBES[lord["tribe"]]["name"] if lord.has("tribe") else "")
	var lines: Array[String] = [from, "%s　%s線第 %d 階" % [t["name"], TroopTree.LINE_NAMES[t["line"]], int(t["tier"])] if lord.is_empty() else "%s（名字與外型暫定，數值%s%s）" % [LordDefs.full_name(lord), "以底子兵種為準、另有加強：" if lord.has("own") or lord.has("prof") else "除了血量都同", t["name"]],
		"生命 %d" % roundi(float(UnitDefs.get_def(best["loadout"])["hp_mult"]) * TroopDefs.BASE_HP),
		"盔甲減傷 %d%%" % roundi(float(UnitDefs.get_def(best["loadout"])["armor_reduce"]) * 100.0)]
	if t.has("horse"):
		lines.append("馬：%s" % TroopDefs.HORSES[t["horse"]]["name"])
	lines.append("武器：" if TroopTree.kits_of(t).size() < 2 else "武器（每人隨機一組）：")
	lines.append(TroopTree.equip_text(t).replace("｜", "\n"))
	return "\n".join(lines)


## 從選單進閱兵場。要讀七十幾種兵的圖，會停幾秒：先蓋一張「讀取中」再換場景
static func enter(tree: SceneTree) -> void:
	GameConfig.parade = true
	GameConfig.siege_mode = false
	GameConfig.siege_side = -1
	var cover := CanvasLayer.new()
	cover.layer = 100
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.08, 0.1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	cover.add_child(bg)
	var l := Label.new()
	l.text = "讀取各國兵種的圖，請稍等…"
	l.add_theme_font_size_override("font_size", 30)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	cover.add_child(l)
	tree.root.add_child(cover)
	for i in 2:
		await tree.process_frame
	tree.paused = false
	tree.change_scene_to_file("res://scenes/battlefield.tscn")
	for i in 3:
		await tree.process_frame
	cover.queue_free()
