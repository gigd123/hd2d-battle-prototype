class_name BattleSkills
extends RefCounted
## 指揮官的角色技能與靈氣（戰術第 4 步第一版，只在野戰）。全部在 GDScript，C++ 沒改；數值都在這裡調。
##
## 士氣沒開時（目前遊戲裡都是，見 BattleSetup.MORALE_SHIPPED）只剩戰士型的站前排、血量、傷害與猛擊；
## 靈氣、威名、戰吼、重整號令全是士氣效果，不作用也不出現，指揮型因此跟一般相同，選單不列。
##
## 指揮官就是帶隊的人（玩家那一方是玩家，電腦那一方是主將士兵，見 battle_morale.gd），每一方可以選一種類型：
##   一般（現行）：主將照一般規則（主將在後方弓兵隊、血 ×2、30 m 指揮靈氣）。
##   戰士型：衝在最前面打。主將放在最前排中間的步兵隊、血 ×5。
##     被動「猛擊」：每 STRIKE_CD 秒對正前方最多 3 人重擊（不吃格擋），電腦主將自動放；玩家按 R 手動放（player_strike：高舉武器砸地、前方扇形擊退，見 PLAYER_STRIKE_*），另外自己的攻擊傷害 ×1.2、血 ×1.5。
##     靈氣「勇武」：身邊 15 m 的友軍小隊，交戰造成的士氣下降 ×0.8。
##     「威名」：指揮官親手殺敵（猛擊、玩家擊殺）時，附近友軍士氣 +、附近敵軍士氣 −（間接打擊，不能單獨讓敵人潰散）。
##     主動「戰吼」（玩家按 E，電腦交戰中自動）：15 m 內友軍士氣 +12，敵軍 −5（間接）。冷卻 30 秒。
##   指揮型：待在陣線後方（和現行一樣在弓兵隊、血 ×2），不親自拚殺。
##     靈氣「統帥」：指揮靈氣範圍 30 → 45 m；範圍內士氣下降 ×0.75、回升 +4.5（現行 +3）、潰散後重新集結機率 +0.2（現行 +0.1）。
##     主動「重整號令」（玩家按 E，電腦有友軍潰散或快崩潰時自動）：60 m 內潰散中的小隊立刻擲一次集結骰（機率 +0.3），
##       沒潰散的小隊士氣 +8。冷卻 40 秒。
##
## 數值上限（CAP_*）：類型表裡的數字開戰時會先夾在上限內，之後加入技能等級、裝備、多名英雄時也不能超過；
## 同一個小隊被好幾個靈氣罩到時不疊加，取效果最強的那一個。

## 只給畫面／聲音用（scripts/fx/skill_fx.gd 接）：發出時不改任何戰鬥狀態、不用亂數，拿掉接收端戰鬥結果完全相同。
## kind：&"shout" 戰吼、&"call" 重整號令、&"strike" 猛擊。
## shout／call：pos＝指揮官位置、radius＝範圍、friends／foes＝這次受影響的小隊編號。
## strike：pos＝出手者位置、dir＝面向（水平）、radius＝攻擊距離、landed＝有沒有打中人。
signal skill_fx(kind: StringName, team: int, pos: Vector3, dir: Vector3, radius: float, friends: PackedInt32Array, foes: PackedInt32Array, landed: bool)

enum Type { NONE, WARRIOR, COMMANDER }
const TYPE_NAMES := ["一般（現行）", "戰士型（衝前線、猛擊、戰吼）", "指揮型（大範圍靈氣、重整號令）"]
const TYPE_NAMES_NO_MORALE := ["一般（現行）", "戰士型（衝前線、猛擊）"]
const TYPE_SHORT := ["一般", "戰士型", "指揮型"]

## 類型表（NONE 那一欄＝現行數值，改了就不再和改版前相同）
const TYPES := [
	{"hp_mult": BattleMorale.LORD_HP, "aura_r": 30.0, "aura_regen": 3.0, "aura_rally": 0.1, "aura_drain": 1.0,
		"front": false, "valor_r": 0.0, "valor_drain": 1.0, "strike": false, "active": ""},
	{"hp_mult": 5.0, "aura_r": 30.0, "aura_regen": 3.0, "aura_rally": 0.1, "aura_drain": 1.0,
		"front": true, "valor_r": 15.0, "valor_drain": 0.8, "strike": true, "active": "戰吼",
		"player_hp": 1.5, "player_dmg": 1.2},
	{"hp_mult": BattleMorale.LORD_HP, "aura_r": 45.0, "aura_regen": 4.5, "aura_rally": 0.2, "aura_drain": 0.75,
		"front": false, "valor_r": 0.0, "valor_drain": 1.0, "strike": false, "active": "重整號令"},
]

# --- 上限 ---
const CAP_HP_MULT := 5.0        # 主將血量倍率
const CAP_PLAYER_HP := 1.5      # 玩家血量倍率
const CAP_PLAYER_DMG := 1.25    # 玩家傷害倍率
const CAP_AURA_R := 50.0        # 靈氣半徑（公尺）
const CAP_DRAIN_CUT := 0.3      # 士氣下降最多減 30%（× 0.7）
const CAP_REGEN := 5.0          # 靈氣回升（每秒）
const CAP_RALLY := 0.25         # 靈氣讓重新集結機率最多 +0.25
const CAP_BOOST := 15.0         # 一次技能最多讓一隊士氣 +15／−15
const CAP_FAME_PER_S := 4.0     # 「威名」每隊每秒最多 ±4
const CAP_STRIKE_DMG := 40.0
const CAP_STRIKE_TARGETS := 3
const MIN_STRIKE_CD := 3.0
const MIN_ACTIVE_CD := 20.0

# --- 戰士型 ---
const STRIKE_CD := 4.0
const STRIKE_REACH := 2.4
const STRIKE_ARC_DEG := 140.0
const STRIKE_TARGETS := 3
const STRIKE_DMG := Vector2(30.0, 40.0)
const STRIKE_ACC := 0.85
const STRIKE_KNOCK := 1.6
# 玩家自己的猛擊（只有玩家那一份，電腦主將沿用上面的數值、AI 對打平衡不變）
# 2026-12-06：55～70、180°、6 人、硬直 1 秒、按下就打中。
# 2026-12-07 Leo 改版：高舉武器砸地 → 前方扇形範圍攻擊，傷害低一點、把人擊退一小段、限近戰武器、前方沒人也能放
const PLAYER_STRIKE_REACH := 3.5
const PLAYER_STRIKE_ARC_DEG := 150.0
const PLAYER_STRIKE_TARGETS := 8      # 扇形內最多打幾人（近的先算）
const PLAYER_STRIKE_DMG := Vector2(35.0, 45.0)
const PLAYER_STRIKE_KNOCK := 2.5      # 擊退力道：空地上約被推開 2 公尺，擠在陣線裡（後面有人頂著）約 1～1.4 公尺
const PLAYER_STRIKE_STUN := 0.8       # 被砸中的人站不穩這麼久（不能出手、不能移動）
const CAP_PLAYER_STRIKE_DMG := 45.0
const CAP_PLAYER_STRIKE_TARGETS := 8
const FAME_R := 15.0
const FAME_BOOST := 2.0         # 每殺一人：附近友軍 +
const FAME_FEAR := 2.0          # 每殺一人：附近敵軍 −（間接）
const SHOUT_R := 15.0
const SHOUT_BOOST := 12.0
const SHOUT_FEAR := 5.0
const SHOUT_CD := 30.0
const SHOUT_AI_MORALE := 70.0   # 電腦：交戰中、附近有友軍士氣低於這個就喊
# --- 指揮型 ---
const CALL_R := 60.0
const CALL_RALLY_ADD := 0.3
const CALL_BOOST := 8.0
const CALL_CD := 40.0
const CALL_MIN_ROUT_T := 1.0    # 潰散至少這麼久才聽得到號令
const CALL_SAFE := 8.0          # 最近的敵人比這更近就集結不了
const CALL_AI_MORALE := 38.0    # 電腦：附近有 CALL_AI_LOW_N 隊以上士氣低於這個（或有潰散中的）就下令
const CALL_AI_LOW_N := 2
const AI_TICK := 0.5

var bm: BattleManager
var mo: BattleMorale
var rng := RandomNumberGenerator.new()
var ctype := PackedInt32Array([0, 0])
var cfg: Array = [{}, {}]            # 夾過上限的類型數值
var strike_cd := PackedFloat32Array([0.0, 0.0])
var active_cd := PackedFloat32Array([0.0, 0.0])
var _ai_acc := 0.0
var _fame_t := PackedFloat32Array()  # 每隊：「威名」額度這一秒的起點
var _fame_used := PackedFloat32Array()
# 統計
var stat_strikes := PackedInt32Array([0, 0])
var stat_strike_kills := PackedInt32Array([0, 0])
var stat_hero_kills := PackedInt32Array([0, 0])   # 指揮官親手殺敵（猛擊＋玩家擊殺）
var stat_active := PackedInt32Array([0, 0])
var stat_called := PackedInt32Array([0, 0])       # 重整號令讓幾隊重新集結
var _log := OS.get_cmdline_user_args().has("--skill-log")


func _init(p_bm: BattleManager, p_mo: BattleMorale, types: Array, seed_value: int) -> void:
	bm = p_bm
	mo = p_mo
	rng.seed = hash(seed_value) ^ 0x736b696c6c
	for t in 2:
		ctype[t] = clampi(int(types[t]) if t < types.size() else 0, 0, Type.size() - 1)
		cfg[t] = _capped(TYPES[ctype[t]])


static func _capped(d: Dictionary) -> Dictionary:
	var c := d.duplicate()
	c["hp_mult"] = minf(c["hp_mult"], CAP_HP_MULT)
	c["aura_r"] = minf(c["aura_r"], CAP_AURA_R)
	c["aura_regen"] = minf(c["aura_regen"], CAP_REGEN)
	c["aura_rally"] = minf(c["aura_rally"], CAP_RALLY)
	c["aura_drain"] = maxf(c["aura_drain"], 1.0 - CAP_DRAIN_CUT)
	c["valor_drain"] = maxf(c["valor_drain"], 1.0 - CAP_DRAIN_CUT)
	c["player_hp"] = minf(c.get("player_hp", 1.0), CAP_PLAYER_HP)
	c["player_dmg"] = minf(c.get("player_dmg", 1.0), CAP_PLAYER_DMG)
	return c


## 主將用哪一隊：戰士型放最前排中間的步兵隊（BattleMorale._pick_lord 問這個）
func lord_in_front(t: int) -> bool:
	return bool(cfg[t]["front"])


func lord_hp_mult(t: int) -> float:
	return float(cfg[t]["hp_mult"])


## BattleMorale.start() 挑完主將後呼叫：玩家是指揮官時套用玩家的倍率
func start() -> void:
	_fame_t.resize(bm.squad_count)
	_fame_t.fill(-1.0)
	_fame_used.resize(bm.squad_count)
	_fame_used.fill(0.0)
	var pl := bm.player
	if pl != null:
		var c: Dictionary = cfg[pl.team]
		pl.apply_skill_hp_mult(float(c["player_hp"]))   # 騎士、英雄都乘，切換英雄不會掉
		pl.hp = pl.max_hp
		pl.skill_dmg_mult = float(c["player_dmg"])


# ---------------------------------------------------------------------------
# 給士氣用的靈氣數值（類型「一般」時全部等於 BattleMorale 原本的常數）
# ---------------------------------------------------------------------------
func aura_r(t: int) -> float:
	return float(cfg[t]["aura_r"])


func aura_regen(t: int) -> float:
	return float(cfg[t]["aura_regen"])


func aura_rally(t: int) -> float:
	return float(cfg[t]["aura_rally"])


## 小隊 s 的士氣下降倍率：被幾個靈氣罩到都只取最強的一個，而且不低於 1 − CAP_DRAIN_CUT
func drain_mult(s: int) -> float:
	var t := bm.squad_team[s]
	if ctype[t] == Type.NONE or not mo.cmd_up[t]:
		return 1.0
	var c: Dictionary = cfg[t]
	var m := 1.0
	var sc := bm.squad_center[s]
	var cp: Vector3 = mo.cmd_pos[t]
	var d := Vector2(sc.x - cp.x, sc.z - cp.z).length() - bm.squad_spread[s]
	if float(c["aura_drain"]) < 1.0 and d < float(c["aura_r"]):
		m = minf(m, float(c["aura_drain"]))
	if float(c["valor_drain"]) < 1.0 and d < float(c["valor_r"]):
		m = minf(m, float(c["valor_drain"]))
	return maxf(m, 1.0 - CAP_DRAIN_CUT)


# ---------------------------------------------------------------------------
# 每個物理步（士氣之後、士兵決策之前）
# ---------------------------------------------------------------------------
func tick(delta: float) -> void:
	for t in 2:
		strike_cd[t] = maxf(strike_cd[t] - delta, 0.0)
		active_cd[t] = maxf(active_cd[t] - delta, 0.0)
		if mo.lord[t] >= 0 and cfg[t]["strike"] and strike_cd[t] <= 0.0:
			_try_strike(t)
	_ai_acc += delta
	if _ai_acc < AI_TICK:
		return
	_ai_acc -= AI_TICK
	for t in 2:
		if mo.lord[t] >= 0 and active_cd[t] <= 0.0 and mo.cmd_up[t] and _ai_wants_active(t):
			use_active(t)


## 電腦主將什麼時候放主動技能
func _ai_wants_active(t: int) -> bool:
	if not mo.on:
		return false
	match ctype[t]:
		Type.WARRIOR:
			var l := mo.lord[t]
			var tg := bm.target[l]
			if tg < 0 or bm.state[tg] == BattleManager.State.DEAD:
				return false
			if bm.pos[l].distance_to(bm.pos[tg]) > BattleMorale.MELEE_R:
				return false
			for s in _squads_near(t, SHOUT_R, true):
				if not mo.is_routing(s) and mo.morale[s] < SHOUT_AI_MORALE:
					return true
		Type.COMMANDER:
			# 有潰散中、還聽得到號令的小隊就下令；不然要兩隊以上快崩潰才下令（太早喊會在真正潰散時還在冷卻）
			var low := 0
			for s in _squads_near(t, CALL_R, true):
				if mo.is_routing(s):
					if mo.fate[s] == 0 and mo.rout_t[s] >= CALL_MIN_ROUT_T and mo._nearest_enemy(s, []) >= CALL_SAFE:
						return true
				elif mo.morale[s] < CALL_AI_MORALE:
					low += 1
			return low >= CALL_AI_LOW_N
	return false


## 主動技能（玩家按 E、電腦自動）。回傳提示文字（冷卻中、沒有技能時回傳原因）
func use_active(t: int) -> String:
	if not mo.on:
		return "主動技能 1 尚未設定"
	if ctype[t] == Type.NONE:
		return "指揮官類型「一般」沒有主動技能（開戰前在選單選戰士型或指揮型）"
	if not mo.cmd_up[t]:
		return "指揮官已重傷退場"
	if active_cd[t] > 0.0:
		return Lang.t("{0}冷卻中（{1} 秒）", [cfg[t]["active"], ceili(active_cd[t])])
	stat_active[t] += 1
	_play_anim(t, &"warcry")
	if ctype[t] == Type.WARRIOR:
		_shout(t)
		active_cd[t] = maxf(SHOUT_CD, MIN_ACTIVE_CD)
	else:
		_rally_call(t)
		active_cd[t] = maxf(CALL_CD, MIN_ACTIVE_CD)
	mo._msg(t, Lang.t("{who}發動「{skill}」！", {"who": "主將" if mo.lord[t] >= 0 else "指揮官", "skill": cfg[t]["active"]}))
	mo._flush_msgs()
	return ""


func _shout(t: int) -> void:
	var boost := minf(SHOUT_BOOST, CAP_BOOST)
	var fear := minf(SHOUT_FEAR, CAP_BOOST)
	var nf := 0
	var ne := 0
	var fr := PackedInt32Array()
	var fo := PackedInt32Array()
	for s in _squads_near(t, SHOUT_R, true):
		if not mo.is_routing(s):
			mo.morale[s] = minf(mo.morale[s] + boost, maxf(mo._cap(s), mo.morale[s]))
			nf += 1
			fr.append(s)
	for s in _squads_near(t, SHOUT_R, false):
		if not mo.is_routing(s):
			mo.morale[s] = mo._hit_indirect(s, mo.morale[s], -fear)
			ne += 1
			fo.append(s)
	skill_fx.emit(&"shout", t, mo.cmd_pos[t], Vector3.ZERO, SHOUT_R, fr, fo, nf + ne > 0)
	if _log:
		print("[skill] t=%.1f %s 戰吼：友軍 %d 隊、敵軍 %d 隊" % [bm.battle_time, BattleSetup.SIDE_NAMES[t], nf, ne])


func _rally_call(t: int) -> void:
	var boost := minf(CALL_BOOST, CAP_BOOST)
	var ok := 0
	var tried := 0
	var fr := PackedInt32Array()
	for s in _squads_near(t, CALL_R, true):
		if mo.is_routing(s):
			if mo.fate[s] != 0 or mo.rout_t[s] < CALL_MIN_ROUT_T:
				continue
			if mo._nearest_enemy(s, []) < CALL_SAFE:
				continue
			tried += 1
			var p := minf(mo.rally_chance(s) + CALL_RALLY_ADD, BattleMorale.P_MAX)
			if rng.randf() < p:
				mo._rally(s)
				ok += 1
				fr.append(s)
		else:
			mo.morale[s] = minf(mo.morale[s] + boost, maxf(mo._cap(s), mo.morale[s]))
			fr.append(s)
	stat_called[t] += ok
	skill_fx.emit(&"call", t, mo.cmd_pos[t], Vector3.ZERO, CALL_R, fr, PackedInt32Array(), not fr.is_empty())
	if _log:
		print("[skill] t=%.1f %s 重整號令：潰散 %d 隊擲骰、%d 隊重新集結" % [bm.battle_time, BattleSetup.SIDE_NAMES[t], tried, ok])


## 陣營 t 的指揮官附近 r 公尺內（扣掉小隊散開範圍）的友軍（friend = true）或敵軍小隊
func _squads_near(t: int, r: float, friend: bool) -> Array[int]:
	var out: Array[int] = []
	var cp: Vector3 = mo.cmd_pos[t]
	for s in bm.squad_count:
		if bm.squad_alive[s] <= 0 or (bm.squad_team[s] == t) != friend:
			continue
		var c := bm.squad_center[s]
		var rr := r + bm.squad_spread[s]
		if (c.x - cp.x) * (c.x - cp.x) + (c.z - cp.z) * (c.z - cp.z) < rr * rr:
			out.append(s)
	return out


## 戰士型主將的「猛擊」：正前方扇形內最近的幾個敵人
func _try_strike(t: int) -> void:
	var l := mo.lord[t]
	if bm.state[l] == BattleManager.State.DEAD or bm.stun[l] > 0.0 or mo.is_routing(bm.squad[l]):
		return
	var p := bm.pos[l]
	var f := bm.facing[l]
	f.y = 0.0
	if f.length_squared() < 0.0001:
		return
	f = f.normalized()
	var cand := _strike_cands(t, p, f)
	if cand.is_empty():
		return
	strike_cd[t] = maxf(STRIKE_CD, MIN_STRIKE_CD)
	stat_strikes[t] += 1
	var landed := false
	for k in mini(cand.size(), mini(STRIKE_TARGETS, CAP_STRIKE_TARGETS)):
		var j := int(cand[k].y)
		if rng.randf() >= STRIKE_ACC:
			continue
		var to := bm.pos[j] - p
		to.y = 0.0
		var dir := to.normalized() if to.length_squared() > 0.0001 else f
		var dmg := minf(rng.randf_range(STRIKE_DMG.x, STRIKE_DMG.y), CAP_STRIKE_DMG)
		var kp := bm.pos[j]
		landed = true
		if bm.apply_damage(j, dmg, dir * 0.15 * STRIKE_KNOCK, BattleManager.Src.MELEE):
			stat_strike_kills[t] += 1
			on_hero_kill(t, kp)
	bm.atk_anim[l] = 0.45
	bm.atk_cooldown[l] = maxf(bm.atk_cooldown[l], 0.6)
	_play_anim(t, &"slam")
	bm.soldier_struck.emit(p + f * 0.6 + Vector3(0, 1.2, 0), landed)
	skill_fx.emit(&"strike", t, p, f, STRIKE_REACH, PackedInt32Array(), PackedInt32Array(), landed)


## 猛擊的目標：p 點朝 f（已正規化、水平）方向扇形內的敵人，回傳依距離排好的 Vector2(距離, 士兵編號)
## skip_dead：跳過這一步稍早才倒下、還留在小隊串列裡的人（玩家用；電腦主將維持原本行為，戰鬥結果不變）
func _strike_cands(t: int, p: Vector3, f: Vector3, skip_dead := false, reach := STRIKE_REACH, arc_deg := STRIKE_ARC_DEG) -> Array:
	var cos_half := cos(deg_to_rad(arc_deg * 0.5))
	var cand: Array = []
	for s in bm.squad_count:
		if bm.squad_team[s] == t or bm.squad_alive[s] <= 0:
			continue
		var c := bm.squad_center[s]
		var rr := reach + bm.squad_spread[s] + 1.0
		if (c.x - p.x) * (c.x - p.x) + (c.z - p.z) * (c.z - p.z) > rr * rr:
			continue
		var j := bm._sq_head[s]
		while j != -1:
			var to := bm.pos[j] - p
			to.y = 0.0
			var d := to.length()
			if not (skip_dead and bm.state[j] == BattleManager.State.DEAD) and d <= reach and (d < 0.3 or to.dot(f) / d >= cos_half):
				cand.append(Vector2(d, j))
			j = bm._sq_next[j]
	cand.sort()
	return cand


## 玩家（戰士型指揮官）的「猛擊」（按 R，2026-12-07 改版）：把武器高舉、砸在地上，對正前方扇形（PLAYER_STRIKE_*）裡的所有敵人
## 造成傷害（不吃格擋、不會落空）並往外擊退約 PLAYER_STRIKE_KNOCK 公尺，沒被打死的人站不穩 PLAYER_STRIKE_STUN 秒。
## 限近戰武器（拿弓不能放）；前方沒有敵人也能放（一樣進冷卻）。
## 分兩段：player_strike() 檢查能不能放、開始冷卻與舉武器動作；武器砸到地上那一刻玩家呼叫 player_strike_impact() 才結算。
## 電腦主將的猛擊仍是 STRIKE_*（2.4 m、140°、3 人、按下就打中），沒改。
## 傷害夾在 CAP_PLAYER_STRIKE_DMG 內、不再乘玩家的傷害倍率；算玩家親手擊殺（威名、擊殺數照算）。
## 回傳空字串＝開始出招；否則是不能放的原因（給畫面提示）
func player_strike(pl) -> String:
	var t: int = pl.team
	if not bool(cfg[t]["strike"]):
		return "只有戰士型指揮官有猛擊（開戰前在選單選戰士型）"
	if not mo.cmd_up[t]:
		return "指揮官已重傷退場"
	if pl.is_bow():
		return Lang.t("猛擊要用近戰武器（按 {0} 換武器）", [InputBindings.key_text("switch_weapon")])
	if strike_cd[t] > 0.0:
		return Lang.t("猛擊冷卻中（{0} 秒）", ["%.1f" % strike_cd[t]])
	if not pl.can_start_slam():
		pl.queue_slam()       # 揮擊中：記住，這一刀收招完立刻接（其他情況：倒地、上下馬、已經在放，忽略）
		return ""
	strike_cd[t] = maxf(STRIKE_CD, MIN_STRIKE_CD)
	stat_strikes[t] += 1
	pl.start_slam()
	return ""


## 猛擊砸到地面：結算扇形內的敵人（玩家的 start_slam 計時到了呼叫）。回傳命中結果文字
func player_strike_impact(pl) -> String:
	var t: int = pl.team
	var p: Vector3 = pl.global_position
	var f: Vector3 = pl.facing
	f.y = 0.0
	if f.length_squared() < 0.0001:
		f = Vector3.FORWARD
	f = f.normalized()
	var cand := _strike_cands(t, p, f, true, PLAYER_STRIKE_REACH, PLAYER_STRIKE_ARC_DEG)
	var hits := 0
	var kills := 0
	for k in mini(cand.size(), mini(PLAYER_STRIKE_TARGETS, CAP_PLAYER_STRIKE_TARGETS)):
		var j := int(cand[k].y)
		var to := bm.pos[j] - p
		to.y = 0.0
		var dir := to.normalized() if to.length_squared() > 0.0001 else f
		var dmg := minf(rng.randf_range(PLAYER_STRIKE_DMG.x, PLAYER_STRIKE_DMG.y), CAP_PLAYER_STRIKE_DMG)
		var point := bm.pos[j] + Vector3(0, 1.2, 0) - dir * 0.3
		hits += 1
		# Src.PLAYER：擊殺時 battle_manager 會呼叫 on_hero_kill（威名）。knock 的長度≈被推開的距離
		var killed := bm.apply_damage(j, dmg, dir * PLAYER_STRIKE_KNOCK, BattleManager.Src.PLAYER)
		if not killed:
			bm.stun[j] = maxf(bm.stun[j], PLAYER_STRIKE_STUN)
		pl.credit(dmg, killed, "")     # 猛擊不是武器：只給經驗
		if killed:
			kills += 1
			stat_strike_kills[t] += 1
		pl.hit_detail.emit(point, dmg, killed, 0.0)
	bm.soldier_struck.emit(p + f * 0.6 + Vector3(0, 1.2, 0), hits > 0)
	skill_fx.emit(&"strike", t, p, f, PLAYER_STRIKE_REACH, PackedInt32Array(), PackedInt32Array(), hits > 0)
	if _log:
		print("[skill] t=%.1f %s 玩家猛擊：命中 %d、擊殺 %d" % [bm.battle_time, BattleSetup.SIDE_NAMES[t], hits, kills])
	if hits == 0:
		return ""
	return Lang.t("猛擊！命中 {0} 人{1}", [hits, Lang.t("、擊殺 {0}", [kills]) if kills > 0 else ""])


## 技能動作（只給畫面用，不改戰鬥狀態）：電腦主將由士兵畫面播，玩家那一方由玩家角色播
func _play_anim(t: int, kind: StringName) -> void:
	var l := mo.lord[t]
	if l >= 0:
		bm.play_skill_anim(l, kind)
	elif bm.player != null and int(bm.player.team) == t and bm.player.has_method("play_skill_anim"):
		bm.player.play_skill_anim(kind)


## 指揮官親手殺敵（猛擊、玩家擊殺）：「威名」（只有戰士型）
func on_hero_kill(t: int, at: Vector3) -> void:
	stat_hero_kills[t] += 1
	if float(cfg[t]["valor_r"]) <= 0.0 or not mo.on:
		return
	var now := bm.battle_time
	for s in bm.squad_count:
		if bm.squad_alive[s] <= 0:
			continue
		var c := bm.squad_center[s]
		var rr := FAME_R + bm.squad_spread[s]
		if (c.x - at.x) * (c.x - at.x) + (c.z - at.z) * (c.z - at.z) > rr * rr:
			continue
		if now - _fame_t[s] >= 1.0:
			_fame_t[s] = now
			_fame_used[s] = 0.0
		var amt := minf(FAME_BOOST if bm.squad_team[s] == t else FAME_FEAR, CAP_FAME_PER_S - _fame_used[s])
		if amt <= 0.0:
			continue
		_fame_used[s] += amt
		mo._near[s] += amt if bm.squad_team[s] == t else -amt


# ---------------------------------------------------------------------------
# 顯示、統計
# ---------------------------------------------------------------------------
## 玩家 HUD 一行：類型與主動技能狀態
func status_line(t: int) -> String:
	if ctype[t] == Type.NONE:
		return ""
	var a := "就緒" if active_cd[t] <= 0.0 else Lang.t("冷卻 {0} 秒", [ceili(active_cd[t])])
	var line := Lang.t("指揮官：{0}", [TYPE_SHORT[ctype[t]]]) if not mo.on else Lang.t("指揮官：{0}　［{1}］{2} {3}", [TYPE_SHORT[ctype[t]], InputBindings.key_text("skill_1"), cfg[t]["active"], a])
	if bool(cfg[t]["strike"]) and mo.lord[t] < 0:
		var st := "就緒" if strike_cd[t] <= 0.0 else Lang.t("冷卻 {0} 秒", ["%.1f" % strike_cd[t]])
		line += Lang.t("　［{0}］猛擊 {1}", [InputBindings.key_text("skill_2"), st])
	return line


func summary_line() -> String:
	if ctype[0] == Type.NONE and ctype[1] == Type.NONE:
		return ""
	var parts: Array[String] = []
	for t in 2:
		var s := Lang.t("{0} {1}", [BattleSetup.SIDE_NAMES[t], TYPE_SHORT[ctype[t]]])
		match ctype[t]:
			Type.WARRIOR when not mo.on:
				s += Lang.t("（親手擊殺 {0}、猛擊 {1} 次）", [stat_hero_kills[t], stat_strikes[t]])
			Type.WARRIOR:
				s += Lang.t("（親手擊殺 {0}、猛擊 {1} 次、戰吼 {2} 次）", [stat_hero_kills[t], stat_strikes[t], stat_active[t]])
			Type.COMMANDER when mo.on:
				s += Lang.t("（重整號令 {0} 次、讓 {1} 隊重新集結）", [stat_active[t], stat_called[t]])
		parts.append(s)
	return Lang.t("指揮官　{0}", ["　".join(parts)])
