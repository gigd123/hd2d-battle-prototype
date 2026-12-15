extends Node
## 開發用：騎兵衝鋒地形測試（衝鋒動能）。紅軍步兵擺在指定位置原地守住（不交給電腦指揮官、不追出去），
## 藍軍騎兵擺在指定方向 dist 公尺外，第 1 秒就衝鋒。看騎兵跑過的地形（平地、上坡、樹林、涉水）對衝鋒動能與衝撞的影響。
## 用法：
##   godot --headless --path . --fixed-fps 60 -- --setup=騎兵對步兵.json --charge-test=x,z,dirx,dirz,dist --metrics --print-results
##   x,z：紅軍步兵中心；dirx,dirz：從步兵往騎兵的方向；dist：騎兵離步兵中心幾公尺（預設 60）
##   --charge-river=淺|深：河谷場地把 x 換成「河道中心 + x」（x 填離河道中心幾公尺）

var spec := PackedFloat64Array([0, 0, -1, 0, 60])
var river_rel := false
var _frame := 0
var _done := false
var bm: BattleManager = null


func _ready() -> void:
	process_physics_priority = -90
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--charge-test="):
			var v := a.get_slice("=", 1).split(",")
			for k in mini(v.size(), 5):
				spec[k] = float(v[k])
		elif a == "--charge-river":
			river_rel = true


func _physics_process(_delta: float) -> void:
	if _done:
		return
	if bm == null:
		var sc := get_tree().current_scene
		if sc == null:
			return
		var b = sc.get("battle")
		if not (b is BattleManager) or b.count == 0:
			return
		bm = b
	_frame += 1
	if _frame == 1:
		bm.ai_team[0] = false
		bm.ai_team[1] = false
		var x := spec[0]
		var z := spec[1]
		if river_rel:
			x += bm.terrain.river_center(z)
		var inf_c := Vector3(x, 0, z)
		var dir := Vector3(spec[2], 0, spec[3]).normalized()
		_place(1, inf_c, dir)
		_place(0, inf_c + dir * spec[4], -dir)
		print("[charge_test] 步兵 %s　騎兵從 %s 方向 %.0f m" % [str(inf_c), str(dir), spec[4]])
	elif _frame == 2:
		_done = true
		bm.issue_order(0, BattleManager.Order.CHARGE, Vector3.ZERO, Vector3.ZERO, BattleManager.MASK_ALL)


## 把一隊的小隊排成橫隊放到 c，面向 face
func _place(t: int, c: Vector3, face: Vector3) -> void:
	var sqs := []
	for s in bm.squad_count:
		if bm.squad_team[s] == t:
			sqs.append(s)
	var lat := Vector3(-face.z, 0, face.x)
	for k in sqs.size():
		var s: int = sqs[k]
		bm.squad_anchor[s] = bm.terrain.clamp_to_map(c + lat * (k - (sqs.size() - 1) * 0.5) * 10.0, 8.0)
		bm.squad_facing[s] = face
		bm.squad_order[s] = BattleManager.Order.HOLD
		for i in bm.count:
			if bm.squad[i] != s:
				continue
			var p := bm.slot_position(s, bm.slot[i])
			p.y = bm.terrain.get_height(p.x, p.z)
			bm.pos[i] = p
			bm.prev_pos[i] = p
			bm.facing[i] = face
			bm.vel[i] = Vector3.ZERO
