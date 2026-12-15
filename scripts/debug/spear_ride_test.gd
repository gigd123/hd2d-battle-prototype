extends Node
## 開發用：玩家騎馬衝長槍陣的測試（長槍迎擊套到玩家）。紅軍原地守住（搭配 --form-test=line,wall --form-hold=red 排成盾牆），
## 玩家上馬、從紅軍正面／背後／側面 45 公尺外全速直衝穿過去，連衝幾輪，每輪印出：撞到幾人、被刺幾次、扣多少血、
## 撞前／撞後馬速、撞死幾人。每輪結束補滿血（若重傷退場就記一筆、直接扶起來）。
## 用法：
##   godot --headless --path . --fixed-fps 60 -- --setup=res://tools/spear_ride_test.json --form-test=line,wall --form-hold=red \
##       --spear-ride=front --spear-ride-runs=6
##   --spear-ride=front|rear|side   從哪一面衝
##   --spear-ride-delay=秒          藍軍步兵開戰就衝向紅軍，玩家等這麼久才開始衝（紅軍正跟步兵交戰時從背後／側面衝）
## 搭配 --no-spear-set 比較長槍迎擊的差別。
##   --spear-ride-couch             衝刺時一路按住左鍵（舊的平舉方式；2026-12-13 起拿長槍奔馳就自動平舉，不加也會平舉），結束印出平舉騎槍統計（tools/couch_ride*.json）

const RUN_TIME := 6.0
const START_DIST := 45.0

var mode := "front"
var runs := 6
var delay := 0.0
var couch := false
var bm: BattleManager = null
var pl: PlayerController = null
var rig: OrbitFollowCamera = null
var _frame := 0
var _run := -1
var _t := 0.0
var _dir := Vector3.ZERO          # 玩家衝刺方向
var _hp0 := 0.0
var _hits0 := 0
var _kills0 := 0
var _tr0 := 0
var _spd_before := 0.0
var _spd_after := -1.0
var _down := false
var _trampled := 0
var _sum := {"hits": 0, "dmg": 0.0, "kills": 0, "down": 0, "tramples": 0}


func _ready() -> void:
	process_physics_priority = -80
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--spear-ride="):
			mode = a.get_slice("=", 1)
		elif a.begins_with("--spear-ride-runs="):
			runs = int(a.get_slice("=", 1))
		elif a == "--spear-ride-couch":
			couch = true
		elif a.begins_with("--spear-ride-delay="):
			delay = float(a.get_slice("=", 1))


func _physics_process(delta: float) -> void:
	if bm == null:
		var sc := get_tree().current_scene
		if sc == null:
			return
		var b = sc.get("battle")
		if not (b is BattleManager) or b.count == 0 or sc.get("player") == null:
			return
		bm = b
		pl = sc.get("player")
		rig = sc.get("cam_rig")
		bm.trampled.connect(func(_p, _s, _k): _trampled += 1)
	_frame += 1
	if _frame == 1:
		bm.ai_team[0] = false
		return
	if _frame == 2 and delay > 0.0:
		bm.issue_order(0, BattleManager.Order.CHARGE, Vector3.ZERO, Vector3.ZERO, BattleManager.MASK_INF)
	if _run < 0 and bm.battle_time < delay:
		return
	if _run < 0 or _t >= RUN_TIME:
		if _run >= 0:
			_finish_run()
		_run += 1
		if _run >= runs:
			_report()
			get_tree().quit()
			return
		_start_run()
	_t += delta
	if pl.dead and not _down:
		_down = true
	if pl.mounted and pl.horse:
		rig.yaw = atan2(-_dir.x, -_dir.z)
		var spd: float = pl.horse.speed
		if bm.dbg_set_pl_hits == _hits0 and _trampled == _tr0:
			_spd_before = spd
		elif _spd_after < 0.0:
			_spd_after = spd


func _start_run() -> void:
	if pl.dead:
		pl.call("_respawn")
	if pl.horse.dead:
		pl.horse.revive()              # 每輪換一匹馬（馬被刺死的次數記在 horse_kills_taken）
	pl.down_t = 0.0
	var rc := bm._army_center(1)
	var rf := Vector3.ZERO
	for s in bm.squad_count:
		if bm.squad_team[s] == 1:
			rf += bm.squad_facing[s]
	rf = rf.normalized()
	# 從哪一面來：front = 紅軍面向的那一側
	var from := rf if mode == "front" else (-rf if mode == "rear" else Vector3(-rf.z, 0, rf.x))
	_dir = -from
	var lat := Vector3(-_dir.z, 0, _dir.x) * ((_run % 3) - 1) * 2.5
	var p := rc + from * START_DIST + lat
	p.y = bm.terrain.get_height(p.x, p.z) + 0.1
	if not pl.mounted:
		pl.mount_instant()
	pl.horse.teleport(p, atan2(_dir.x, _dir.z))
	pl.global_position = p
	pl.hp = pl.max_hp
	rig.yaw = atan2(-_dir.x, -_dir.z)
	Input.action_press("move_forward")
	if couch:
		Input.action_press("attack")
	_t = 0.0
	_hp0 = pl.hp
	_hits0 = bm.dbg_set_pl_hits
	_kills0 = pl.total_kills
	_tr0 = _trampled
	_spd_before = 0.0
	_spd_after = -1.0
	_down = false


func _finish_run() -> void:
	Input.action_release("move_forward")
	if couch:
		Input.action_release("attack")
	var hits := bm.dbg_set_pl_hits - _hits0
	var dmg := _hp0 - pl.hp if not _down else _hp0
	var kills := pl.total_kills - _kills0
	var tr := _trampled - _tr0
	print("[spear_ride] 第 %d 輪（%s）撞到 %d 人　被刺 %d 次　扣血 %.0f / %.0f%s　馬速 撞前 %.1f → 撞後 %.1f　撞死 %d" % [
		_run + 1, mode, tr, hits, dmg, pl.max_hp, "（重傷退場）" if _down else "", _spd_before, maxf(_spd_after, 0.0), kills])
	_sum["hits"] += hits
	_sum["dmg"] += dmg
	_sum["kills"] += kills
	_sum["tramples"] += tr
	if _down:
		_sum["down"] += 1


func _report() -> void:
	print("[spear_ride] 合計 %d 輪（%s）：撞到 %d 人、被刺 %d 次、平均每輪扣血 %.0f（玩家生命 %.0f）、重傷退場 %d 次、撞死 %d 人" % [
		runs, mode, _sum["tramples"], _sum["hits"], _sum["dmg"] / maxf(runs, 1), pl.max_hp, _sum["down"], _sum["kills"]])
	print("[spear_ride] " + bm.spear_set_line())
	if couch or pl.wdef.get("couch_dmg", 0.0) > 0.0:     # 2026-12-13 起玩家平舉不用按鍵，不按左鍵也印
		print("[spear_ride] 平舉騎槍 %s　玩家盾耐久 %.0f" % [bm.couch_metrics(), pl.shield_hp])
	print("[spear_ride] 玩家的馬被打死 %d 次（馬 %d 血）" % [pl.horse_kills_taken, pl.horse.max_hp])
