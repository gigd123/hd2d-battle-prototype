extends Node
## 開發用：陣型完整性測試。開戰第一步把雙方所有小隊直接排成指定陣型（站進槽位），可選擇把某一方打散。
## 用法：
##   godot --headless --path . --fixed-fps 60 -- --setup=res://tools/form_wall_vs_cav.json --form-test=wedge,wall --metrics --print-results
##   --form-test=藍軍陣型,紅軍陣型   line／tight／loose／wedge／wall（盾牆只套在持盾步兵上，楔形只套在騎兵上）
##   --form-scatter=red:2.5          把紅軍每個人隨機挪開最多 2.5 公尺、面向亂轉（模擬沒排好的陣型）
##   --form-hold=red                 紅軍不交給電腦指揮官（像玩家下了守位：原地守住陣型，只打靠近的敵人）
## 搭配 --no-formation 比較「陣型完整性」帶來的差別，--form-log 看每隊完整度變化。

const NAMES := {"line": 0, "tight": 1, "loose": 2, "wedge": 3, "wall": 4}

var forms := [-1, -1]
var scatter := [0.0, 0.0]
var hold := [false, false]
var _done := false


func _ready() -> void:
	process_physics_priority = -100           # 在 BattleManager 之前（第一步就排好）
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--form-test="):
			var v := a.get_slice("=", 1).split(",")
			for t in mini(v.size(), 2):
				forms[t] = int(NAMES.get(v[t], -1))
		elif a.begins_with("--form-scatter="):
			var v := a.get_slice("=", 1)
			scatter[1 if v.begins_with("red") else 0] = float(v.get_slice(":", 1))
		elif a.begins_with("--form-hold="):
			hold[1 if a.get_slice("=", 1) == "red" else 0] = true


func _physics_process(_delta: float) -> void:
	if _done:
		return
	var sc := get_tree().current_scene
	if sc == null:
		return
	var b = sc.get("battle")
	if not (b is BattleManager) or b.count == 0:
		return
	var bm: BattleManager = b
	_done = true
	for t in 2:
		if hold[t]:
			bm.ai_team[t] = false
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	for s in bm.squad_count:
		var f: int = forms[bm.squad_team[s]]
		if f == BattleManager.Form.SHIELDWALL and not bm.can_shieldwall(s):
			continue
		if f == BattleManager.Form.WEDGE and bm.squad_type[s] != BattleManager.UnitType.CAVALRY:
			continue
		if f >= 0:
			bm.squad_form[s] = f
		var sc_r: float = scatter[bm.squad_team[s]]
		for i in bm.count:
			if bm.squad[i] != s:
				continue
			var p := bm.slot_position(s, bm.slot[i])
			var fwd := bm.squad_facing[s]
			if sc_r > 0.0:
				p += Vector3(rng.randf_range(-sc_r, sc_r), 0, rng.randf_range(-sc_r, sc_r))
				fwd = fwd.rotated(Vector3.UP, rng.randf_range(-1.6, 1.6))
			p.y = bm.terrain.get_height(p.x, p.z)
			bm.pos[i] = p
			bm.prev_pos[i] = p
			bm.facing[i] = fwd
	print("[form_test] 陣型 藍 %d 紅 %d　打散 藍 %.1f 紅 %.1f" % [forms[0], forms[1], scatter[0], scatter[1]])
