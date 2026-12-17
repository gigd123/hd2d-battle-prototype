class_name BattleLordGrowth
extends RefCounted
## 電腦主將的人物成長（2026-12-17）：兩方主將（BattleMorale.lord）跟玩家用同一套 CharacterStats 成長規則。
##
## C++ BattleSim 與 GDScript 參考版在「追蹤的士兵」（BattleManager._track）打中、射中別人時記事件 13
## （攻擊者、被打的人、傷害、有沒有打死、近戰／箭），騎兵衝撞與長槍截停由 _apply_move_events 直接回報。
## 這裡把它們換成 CharacterStats.on_hit（熟練度：有效命中 +1、擊殺 +10）＋on_kill（擊殺看對方階級的經驗）。
## 戰鬥結束時給勝負經驗、自動分配技能點數（電腦主將沒人幫它配點）。
## 主將在戰鬥中能用到的目前只有「體魄」（開戰時乘生命）；熟練度、強擊等要接到士兵的出手間隔與傷害，另外再做。
## 不用亂數、不改任何士兵數值：戰鬥結果跟沒有成長時逐值相同（--sim=check 照樣比對事件）。

enum Kind { MELEE, ARROW, CHARGE, SPEAR_SET }


var bm: BattleManager
var lord := PackedInt32Array([-1, -1])
var levels0 := PackedInt32Array([1, 1])


func _init(p_bm: BattleManager) -> void:
	bm = p_bm


## BattleMorale 挑完主將之後呼叫。回傳要追蹤的士兵編號（給 BattleManager._track）
func start() -> PackedInt32Array:
	for t in 2:
		lord[t] = bm.morale.lord[t] if bm.morale != null else -1
		if lord[t] >= 0:
			var st := GameConfig.lord_stats(t)
			st.begin_battle()
			levels0[t] = st.level
	return lord


func active() -> bool:
	return lord[0] >= 0 or lord[1] >= 0


## 主將 i 打中 j（kind：Kind）
func on_hit(i: int, j: int, dmg: float, killed: bool, kind: int) -> void:
	if i < 0 or j < 0 or j >= bm.count:
		return
	var t := 0 if i == lord[0] else (1 if i == lord[1] else -1)
	if t < 0:
		return
	var st := GameConfig.lord_stats(t)
	st.on_hit(weapon_class(i, kind), dmg, killed)
	if killed:
		st.on_kill(int(UnitDefs.get_def(bm.lo[j]).get("tier", 1)))


## 這一下用的是哪類熟練度：近戰看主武器（弓兵近身用副武器），箭看遠程武器，衝撞不算武器
func weapon_class(i: int, kind: int) -> String:
	if kind == Kind.CHARGE:
		return ""
	var d := UnitDefs.get_def(bm.lo[i])
	var w := WeaponDefs.by_id(String(d.get("weapon_id", "sword")))
	var ranged: bool = w.get("kind", "") == "bow"
	if kind == Kind.ARROW:
		if ranged:
			return CharacterStats.weapon_class(w)
		var thr := String(d.get("throw_id", ""))
		return CharacterStats.weapon_class(WeaponDefs.by_id(thr)) if thr != "" else ""
	if ranged:
		var side := String(d.get("sidearm_id", ""))
		return CharacterStats.weapon_class(WeaponDefs.by_id(side)) if side != "" else "one_hand"
	return CharacterStats.weapon_class(w)


## 戰鬥結束：勝負經驗、自動配點
func finish(winner: int) -> void:
	for t in 2:
		if lord[t] < 0:
			continue
		var st := GameConfig.lord_stats(t)
		st.end_battle(winner == t)
		st.auto_spend(_style(t))


func _style(t: int) -> String:
	return String(bm.hero_ai.style[t]) if bm.hero_ai != null else ""


## 結算畫面：「藍軍主將：等級 3（升 1 級）…」（這一場有打中人才列）
func summary_lines() -> Array[String]:
	var out: Array[String] = []
	for t in 2:
		if lord[t] < 0:
			continue
		var st := GameConfig.lord_stats(t)
		if st.battle.is_empty() or st.battle["counts"].is_empty():
			continue
		var sk: Array[String] = []
		for d in CharacterStats.SKILLS:
			if st.skill(d["id"]) > 0:
				sk.append("%s %d" % [d["name"], st.skill(d["id"])])
		out.append("%s主將成長：%s　技能 %s" % [BattleSetup.SIDE_NAMES[t], st.battle_summary(), "、".join(sk) if not sk.is_empty() else "無"])
	return out
