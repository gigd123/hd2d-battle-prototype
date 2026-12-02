extends Node
## 開發用：包抄／側擊的效果測試（士氣）。開戰第一步把藍軍一半的小隊搬到紅軍側面（距離和正面一樣），面向紅軍，人數不變，兩路差不多同時接敵。
## 用法（--flank-test=front 不搬，當對照組）：
##   godot --headless --path . --fixed-fps 60 -- --setup=res://tools/flank_test.json --flank-test=flank --metrics --print-results
## tools/flank_test.json：藍紅各 40 名長槍盾步兵（4 隊），藍軍開戰立即衝鋒、紅軍守位（敵人逼近才迎戰）、觀戰。
## 搭配 --no-morale 比較「有士氣時包抄多出來的效果」。

var bm: BattleManager = null
var mode := "front"
var _done := false


func _ready() -> void:
	process_physics_priority = -100           # 在 BattleManager 之前（第一步就搬好）
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--flank-test="):
			mode = a.get_slice("=", 1)


func _physics_process(_delta: float) -> void:
	if _done:
		return
	var sc := get_tree().current_scene
	if sc == null:
		return
	var b = sc.get("battle")
	if not (b is BattleManager) or b.count == 0:
		return
	bm = b
	_done = true
	if mode != "flank":
		return
	var blue: Array[int] = []
	for s in bm.squad_count:
		if bm.squad_team[s] == 0:
			blue.append(s)
	# 搬到紅軍側面（南側），距離和正面那一半到紅軍的距離一樣，兩邊差不多同時接敵
	var rc := bm._army_center(1)
	var bc := bm._army_center(0)
	var dist := absf(rc.x - bc.x)
	var moved := 0
	for k in range(blue.size() / 2, blue.size()):
		var s := blue[k]
		var lat := (moved - 0.5) * 10.0
		moved += 1
		bm.squad_anchor[s] = bm.terrain.clamp_to_map(Vector3(rc.x + lat, 0, rc.z + dist), 8.0)
		bm.squad_facing[s] = Vector3(0, 0, -1)
		for i in bm.count:
			if bm.squad[i] != s:
				continue
			var p := bm.slot_position(s, bm.slot[i])
			p.y = bm.terrain.get_height(p.x, p.z)
			bm.pos[i] = p
			bm.prev_pos[i] = p
			bm.facing[i] = Vector3(0, 0, -1)
	print("[flank_test] 藍軍 %d 隊搬到紅軍側面 %.0f 公尺" % [moved, dist])
