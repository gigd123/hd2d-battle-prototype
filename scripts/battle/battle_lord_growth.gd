class_name BattleLordGrowth
extends RefCounted
## 電腦主將的人物成長（2026-12-17）：兩方主將（BattleMorale.lord）跟玩家用同一套 CharacterStats 成長規則。
##
## C++ BattleSim 與 GDScript 參考版在「追蹤的士兵」（BattleManager._track）打中、射中別人時記事件 13
## （攻擊者、被打的人、傷害、有沒有打死、近戰／箭），騎兵衝撞與長槍截停由 _apply_move_events 直接回報。
## 這裡把它們換成 CharacterStats.on_hit（熟練度：有效命中 +1、擊殺 +10）＋on_kill（擊殺看對方階級的經驗）。
## 戰鬥結束時給勝負經驗、自動分配技能點數（電腦主將沒人幫它配點）。
## 主將在戰鬥中用到的人物能力（Leo 2026-12-17：主將＝領主、國王，要跟玩家一樣吃）：
##   體魄   開戰時乘生命（BattleMorale）
##   熟練度 近戰出手間隔、放箭間隔（玩家的每點 0.2%）
##   近戰技能   近戰傷害；弓術 箭傷
## 主將本來的兵種已經有階級給的熟練度、近戰技能、弓術（烘在配置裡）：取「人物」跟「兵種」比較高的那個，只會變強、不會變弱。
## 倍率傳給 C++（BattleManager._track_params），C++ 與 GDScript 參考版同一套；人物能力全 0 的主將跟以前逐值相同。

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


## 人物能力 → 倍率（BattleManager._tr_*）
func apply_stats() -> void:
	for t in 2:
		var l := lord[t]
		if l < 0:
			continue
		var st := GameConfig.lord_stats(t)
		var d := UnitDefs.get_def(bm.lo[l])
		var uprof: Dictionary = d.get("prof", {})
		var usk: Dictionary = d.get("skills", {})
		var mc := weapon_class(l, Kind.MELEE)
		var rc := weapon_class(l, Kind.ARROW)
		bm._tr_cd[t] = _time_ratio(st, uprof, mc)
		bm._tr_scd[t] = _time_ratio(st, uprof, rc)
		bm._tr_dmg[t] = maxf(1.0, (1.0 + st.power_bonus()) / (1.0 + CharacterStats.POWER_PER * float(usk.get("power", 0))))
		bm._tr_adm[t] = maxf(1.0, st.bow_dmg_mult() / (1.0 + CharacterStats.BOW_DMG_PER * float(usk.get("archery", 0))))


## 出手時間倍率：人物熟練度（玩家的公式）對兵種熟練度（士兵的公式），只取比較快的（≤ 1）
static func _time_ratio(st: CharacterStats, uprof: Dictionary, cls: String) -> float:
	if cls == "":
		return 1.0
	var mine := CharacterStats.hero_time_mult(float(st.prof.get(cls, 0)))
	var unit := CharacterStats.prof_time_mult(float(uprof.get(cls, 0)))
	return minf(1.0, mine / maxf(unit, 0.01))


## 結算、量測用：「近戰出手 ×0.90、傷害 ×1.15、箭傷 ×1.00」
func stat_text(t: int) -> String:
	return Lang.t("出手間隔 ×{0}、放箭間隔 ×{1}、近戰傷害 ×{2}、箭傷 ×{3}", ["%.2f" % bm._tr_cd[t], "%.2f" % bm._tr_scd[t], "%.2f" % bm._tr_dmg[t], "%.2f" % bm._tr_adm[t]])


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
	return class_used(bm, i, kind)


static func class_used(p_bm: BattleManager, i: int, kind: int) -> String:
	if kind == Kind.CHARGE:
		return ""
	var d := UnitDefs.get_def(p_bm.lo[i])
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
## pool[t]：那一方每個參戰角色分到的戰後全軍經驗
func finish(winner: int, pool := PackedFloat64Array([0.0, 0.0])) -> void:
	for t in 2:
		if lord[t] < 0:
			continue
		var st := GameConfig.lord_stats(t)
		st.gain_pool(pool[t])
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
		if st.battle.is_empty() or (st.battle["counts"].is_empty() and float(st.battle.get("xp", 0.0)) <= 0.0):
			continue
		var sk: Array[String] = []
		for d in CharacterStats.SKILLS:
			if st.skill(d["id"]) > 0:
				sk.append(Lang.t("{0} {1}", [d["name"], st.skill(d["id"])]))
		out.append(Lang.t("{0}主將成長：{1}　技能 {2}　（這場：{3}）", [BattleSetup.SIDE_NAMES[t], st.battle_summary(), Lang.list(sk) if not sk.is_empty() else "無", stat_text(t)]))
	return out
