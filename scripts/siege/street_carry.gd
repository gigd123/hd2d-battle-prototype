class_name StreetCarry
extends RefCounted
## 城鎮兩段式攻城：第一段（守城牆）打完，把剩下的人帶進第二段（街道戰）。
## 格局檔同時有 "siege" 和 "raid" 的據點才有兩段；GameConfig.street 是目前這一段街道戰帶進來的東西，null = 不是街道戰。
##
## 帶過去的：每個人的兵種、傷勢、馬、盾的耐久、整場開戰時的人數（士氣上限照整場的損失算）、玩家的血與戰績。
## 換場時兩方都重新補滿箭和標槍（中間有整隊的時間）。騎兵在城牆戰和街道戰都一律下馬（2026-12-28 Leo，BattleManager._cav_on_foot），馬只有玩家能騎。

var attacker := 0                         # 哪一個陣營是攻方（玩家永遠是陣營 0）
var spectator := false                    # 沒有玩家（電腦對打）
var men: Array = [[], []]                 # 每個陣營活著的人：{"lo", "unit", "hp", "horse", "shield"（剩幾成）}
var start_n: Array = [0, 0]               # 整場開戰時的人數；0 = 沒打第一段，直接開始街道戰
var wall_time := 0.0                      # 第一段打了多久
var wall: BattleResult = null             # 第一段的戰果
var retreated := false                    # 守方自己撤進街道的
var player := {}                          # 玩家的血、馬、戰績


static func capture(bm: BattleManager, p: PlayerController, p_retreated := false) -> StreetCarry:
	var c := StreetCarry.new()
	c.attacker = bm.siege_attacker
	c.retreated = p_retreated
	c.wall_time = bm.battle_time
	c.wall = BattleResult.capture(bm)
	for t in 2:
		c.start_n[t] = c.wall.total(t, "start")
	for i in bm.count:
		if bm.state[i] != BattleManager.State.DEAD:
			(c.men[bm.team[i]] as Array).append(_man(bm, i))
	if p != null:
		c.player = {"hp": 0.0 if p.dead else p.hp / p.max_hp, "horse": 0.0 if p.horse.dead else p.horse.hp / p.horse.max_hp,
			"total_kills": p.total_kills, "dmg_dealt": p.dmg_dealt, "dmg_taken": p.dmg_taken,
			"arrows_fired": p.arrows_fired, "arrows_hit": p.arrows_hit, "deaths": p.deaths}
	return c


static func _man(bm: BattleManager, i: int) -> Dictionary:
	var l: int = bm.lo_troop[i]
	var u := int(bm.ut0[i])
	var horse := 1.0
	var hp := bm.hp[i]
	if u == BattleManager.UnitType.CAVALRY:
		var led: Array = bm._led_horse.get(i, [])
		if not led.is_empty():
			hp /= float(led[1])
		if not bm._horses_on:
			horse = 1.0                    # 攻城戰的馬沒有獨立血量（傷都算在騎兵身上），到街上是一匹好馬
		elif not led.is_empty() or bm.utype[i] == BattleManager.UnitType.CAVALRY:
			var full := float(TroopDefs.HORSES.get(UnitDefs.get_def(l)["horse"], {}).get("hp", 1.0))
			horse = (float(led[0]) if not led.is_empty() else bm.horse_hp[i]) / full
		else:
			horse = 0.0
			l = int(UnitDefs.get_def(l)["dismount"])
			u = BattleManager.UnitType.INFANTRY
	var shield_full: float = bm._l_shield_hp[bm.lo_spawn[i]]
	return {"lo": str(UnitDefs.get_def(l)["id"]), "unit": 0 if u == BattleManager.UnitType.SWORDSMAN else u,
		"hp": hp / maxf(_full_hp(bm, l, u, horse > 0.0), 1.0), "horse": horse,
		"shield": clampf(bm.shield_hp[i] / shield_full, 0.0, 1.0) if shield_full > 0.0 else 1.0}


## 這個配置滿血是多少（跟 BattleManager._add_soldier 同一個算法）
static func _full_hp(bm: BattleManager, l: int, u: int, riding: bool) -> float:
	var d := UnitDefs.get_def(l)
	var base: float = BattleManager.U_HP[u]
	if riding and bm._horses_on and u == BattleManager.UnitType.CAVALRY and TroopDefs.HORSES.has(d["horse"]):
		base = TroopDefs.get_def(u)["rider_hp"]
	return base * float(d["hp_mult"])


## 街道戰的編成：[藍, 紅]，格式同 BattleSetup.armies
func armies() -> Array:
	var out := [[], []]
	for t in 2:
		var at := {}
		for m: Dictionary in men[t]:
			if not at.has(m["lo"]):
				at[m["lo"]] = {"unit": m["unit"], "loadout": m["lo"], "lo": UnitDefs.index_of(m["lo"]), "count": 0}
				(out[t] as Array).append(at[m["lo"]])
			at[m["lo"]]["count"] += 1
	return out


## 士兵都生成好以後：把傷勢、盾放回每個人身上
func apply(bm: BattleManager) -> void:
	if start_n[0] == 0:
		return
	var left := [{}, {}]
	for t in 2:
		for m: Dictionary in men[t]:
			if not left[t].has(m["lo"]):
				left[t][m["lo"]] = []
			left[t][m["lo"]].append(m)
	for i in bm.count:
		var list: Array = left[bm.team[i]].get(str(UnitDefs.get_def(bm.lo_troop[i])["id"]), [])
		if list.is_empty():
			continue
		var m: Dictionary = list.pop_front()
		bm.hp[i] = maxf(bm.hp[i] * clampf(m["hp"], 0.0, 1.0), 1.0)
		if bm.horse_hp[i] > 0.0:
			bm.horse_hp[i] = maxf(bm.horse_hp[i] * float(m["horse"]), 1.0)
		if bm.shield_hp[i] > 0.0:
			# 盾破了的人在城裡撿一面快壞的，擋一下就碎
			bm.shield_hp[i] = maxf(bm.shield_hp[i] * float(m["shield"]), 1.0)


## 士氣從整場的損失算起：上限 = 100 − 損失比例 × CAP_ARMY_LOSS，一開始就在上限
func apply_morale(mo: BattleMorale) -> void:
	if start_n[0] == 0 or not mo.on:
		return
	for t in 2:
		mo.start_n[t] = start_n[t]
	for s in mo.morale.size():
		mo.morale[s] = mo._cap(s)


func apply_player(p: PlayerController) -> void:
	if player.is_empty():
		return
	# 第一段倒下的玩家扶起來，帶三成血
	p.hp = p.max_hp * maxf(float(player["hp"]), 0.3)
	p.horse.hp = p.horse.max_hp * (float(player["horse"]) if float(player["horse"]) > 0.0 else 1.0)
	for k in ["total_kills", "dmg_dealt", "dmg_taken", "arrows_fired", "arrows_hit", "deaths"]:
		p.set(k, player[k])


## 陣營 t 是攻方還是守方
func side_name(t: int) -> String:
	return "攻方" if t == attacker else "守方"


## 第一段的戰果（換場畫面與結算用）
func wall_lines() -> Array[String]:
	var out: Array[String] = []
	if start_n[0] == 0:
		return out
	out.append(Lang.t("第一段守城牆：{0}:{1}，{2}", [int(wall_time) / 60, "%02d" % (int(wall_time) % 60), "守軍主動撤進街道" if retreated else "城牆失守"]))
	for t: int in [attacker, 1 - attacker]:
		out.append(Lang.t("{0}　開場 {1}　陣亡 {2}　進入街道 {3}", [side_name(t), start_n[t], start_n[t] - men[t].size(), men[t].size()]))
	return out
