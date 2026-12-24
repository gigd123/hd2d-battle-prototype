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
		print("%s：%d 道雲梯、牆高 %.1f m、城門 z = %.1f" % [id, l.ladder_z.size(), l.wall_h, l.gate_z])
		for p in l.problems():
			_expect(false, "%s：%s" % [id, p])
	_check_town_frame()
	print("PASS" if _bad == 0 else "FAIL（%d 項）" % _bad)
	get_tree().quit(0 if _bad == 0 else 1)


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
