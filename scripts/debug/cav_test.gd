extends Node
## 開發用：騎兵衝長槍陣的測試（長槍迎擊）。紅軍原地守住（搭配 --form-test=…,wall --form-hold=red 排成盾牆），
## 藍軍不交給電腦指揮官：步兵開戰立刻衝鋒，騎兵擺到指定方向、--cav-delay 秒後衝鋒。
## 用法：
##   godot --headless --path . --fixed-fps 60 -- --setup=res://tools/cav_anvil_test.json --form-test=line,wall --form-hold=red \
##       --cav-test=rear --cav-delay=12 --metrics --print-results
##   --cav-test=front|rear|side   front：騎兵留在藍軍開局位置（正面衝）；rear／side：搬到紅軍背後／側面最多 60 公尺（離地圖邊緣留 12 公尺）
##   --cav-delay=秒               騎兵幾秒後才衝鋒（讓步兵先接敵，模擬「步兵拖住、騎兵包抄」）
## 搭配 --no-spear-set 比較長槍迎擊的差別。

var mode := "front"
var delay := 0.0
var _frame := 0
var _cav_sent := false
var bm: BattleManager = null


func _ready() -> void:
	process_physics_priority = -90            # 在 form_test（-100）之後、BattleManager 之前
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--cav-test="):
			mode = a.get_slice("=", 1)
		elif a.begins_with("--cav-delay="):
			delay = float(a.get_slice("=", 1))


func _physics_process(_delta: float) -> void:
	if _cav_sent:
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
		bm.ai_team[0] = false                 # 第一步就收回（電腦指揮官「立即衝鋒」會在第一步下令）
	if _frame == 2:
		if mode == "rear" or mode == "side":
			_move_cavalry()
		bm.issue_order(0, BattleManager.Order.CHARGE, Vector3.ZERO, Vector3.ZERO, BattleManager.MASK_INF)
	if _frame >= 2 and bm.battle_time >= delay:
		_cav_sent = true
		bm.issue_order(0, BattleManager.Order.CHARGE, Vector3.ZERO, Vector3.ZERO, BattleManager.MASK_CAV)
		print("[cav_test] %.1f s 騎兵衝鋒（%s）" % [bm.battle_time, mode])


func _move_cavalry() -> void:
	var rc := bm._army_center(1)
	var rf := Vector3.ZERO
	for s in bm.squad_count:
		if bm.squad_team[s] == 1:
			rf += bm.squad_facing[s]
	rf = rf.normalized()
	var dir := -rf if mode == "rear" else Vector3(-rf.z, 0, rf.x)
	# 離地圖邊緣至少留 12 公尺：最多 60 公尺
	var half := bm.terrain.half_extent()
	var dist := 60.0
	var room := minf(half - 12.0 - absf(rc.x) if absf(dir.x) > 0.5 else half - 12.0 - absf(rc.z), 60.0)
	dist = maxf(room, 25.0)
	var k := 0
	for s in bm.squad_count:
		if bm.squad_team[s] != 0 or bm.squad_type[s] != BattleManager.UnitType.CAVALRY:
			continue
		var lat := Vector3(-dir.z, 0, dir.x) * (k - 0.5) * 14.0
		k += 1
		bm.squad_anchor[s] = bm.terrain.clamp_to_map(rc + dir * dist + lat, 8.0)
		bm.squad_facing[s] = -dir
		for i in bm.count:
			if bm.squad[i] != s:
				continue
			var p := bm.slot_position(s, bm.slot[i])
			p.y = bm.terrain.get_height(p.x, p.z)
			bm.pos[i] = p
			bm.prev_pos[i] = p
			bm.facing[i] = -dir
	print("[cav_test] 藍軍騎兵 %d 隊搬到紅軍%s %.0f 公尺（紅軍中心 %s）" % [k, "背後" if mode == "rear" else "側面", dist, str(rc)])
