extends Node
## 攻城配置檢查：測試場＋每座有 "siege" 欄位的據點，欄位合不合理、攻城座標和據點座標來回換算對不對。
## godot --headless --path . res://scenes/siege_layout_check.tscn

var _bad := 0


func _ready() -> void:
	for id: String in [SiegeLayout.PROTO] + TownLayouts.FILES:
		var l := SiegeLayout.of(id)
		if l == null:
			_expect(id != SiegeLayout.PROTO, "攻城測試場要有配置")
			continue
		print("%s：%d 道雲梯、牆高 %.1f m、城門 z = %.1f、城門耐久 %d" % [id, l.ladder_z.size(), l.wall_h, l.gate_z, l.gate_hp])
		for p in l.problems():
			_expect(false, "%s：%s" % [id, p])
		for kit: Array in GameConfig.ENGINE_KITS:
			GameConfig.siege_id = id
			GameConfig.siege_engines = kit[0]
			for p in GameConfig.siege_layout().problems():
				_expect(false, "%s 加 %s：%s" % [id, kit[1], p])
		GameConfig.siege_engines = ""
		if l.has_town():
			_check_spots(id, l)
	_check_town_frame()
	print("PASS" if _bad == 0 else "FAIL（%d 項）" % _bad)
	get_tree().quit(0 if _bad == 0 else 1)


## 據點變成戰場以後：守軍站位、坡道口、門洞後面不能壓在城內建築上（士兵不會找路，會卡住）
func _check_spots(id: String, l: SiegeLayout) -> void:
	var t := SiegeTownTerrain.new()
	t.setup_siege(l, l.town_layout())
	t._build_obstacles()
	var spots := {"城門後": Vector2(l.wall_x1 + 2.0, l.gate_z), "守方的馬": l.def_horse}
	for z in l.ramp_z:
		spots["坡道口 %.1f" % z] = Vector2(l.wall_x1 + l.ramp_run + 1.2, z)
	for k in l.reserve_z.size():
		spots["預備隊 %d" % k] = Vector2(l.reserve_spot(k).x, l.reserve_spot(k).z)
	for k in l.yard.size():
		spots["退守位置 %d" % k] = Vector2(l.yard[k].x, l.gate_z + l.yard[k].y)
	for z in l.ladder_z:
		spots["梯腳 %.1f" % z] = Vector2(l.ladder_foot_x() - 1.0, z)
	for s: String in spots:
		for ob in t.obstacles:
			_expect((spots[s] as Vector2).distance_to(Vector2(ob.x, ob.y)) > ob.z + 0.5, "%s：%s 壓在建築上" % [id, s])
	t.free()


## 借 A 國城堡的南門當例子：城門對到城門，城外那一側朝南（據點世界的 +Z），來回換算回到原點
func _check_town_frame() -> void:
	var town := TownLayouts.layout("a_castle").duplicate()
	town["siege"] = {"faces": [{"gate_z": 5.0, "plan_gate": Vector2(664, 640), "plan_out": Vector2(0, 1)}]}
	var l := SiegeLayout.from_layout(town)
	var gate := TownLayouts.at(town, Vector2(664, 640))
	_expect(l.to_town(Vector3(l.wall_x0, 0, l.gate_z)).distance_to(gate) < 0.001, "城門位置")
	var outside := l.to_town(Vector3(l.wall_x0 - 10.0, 0, l.gate_z))
	_expect(outside.distance_to(gate + Vector3(0, 0, 10)) < 0.001, "城外方向")
	for p: Vector3 in [Vector3(-40, 1, 22), Vector3(30, 0, -17), Vector3(8, 6.5, 0)]:
		_expect(l.from_town(l.to_town(p)).distance_to(p) < 0.001, "來回換算 %s" % p)


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_bad += 1
		print("不對：", what)
