class_name BattleHeroAI
extends RefCounted
## 英雄 AI（戰鬥風格，HeroStyles）：目前作用在電腦那一方的主將（BattleMorale.lord）。只在野戰、而且士氣有開時才有主將。
##
## 主將本來就是一個士兵（C++ BattleSim 管它的出手、傷害、移動推擠），這裡不改那套規則，只在兩個地方插手：
##   pre_decide   士兵決策之前：依風格幫主將挑目標（寫 target、把 think_timer 撐住，C++ 就不會換掉它）
##   post_decide  士兵決策之後、移動之前：要跑開或回本隊時，覆寫主將想走的方向（_mv_desired／_mv_face）
## 不用亂數；風格 "" 時整個不建立（battle_manager.hero_ai == null），戰鬥結果跟改版前逐值相同。
## C++ 和 GDScript 參考版看到的是同一份輸入，--sim=check 照樣逐值比對。

enum Mode { FOLLOW, ENGAGE, RUN, RETURN, ROUT }
const MODE_NAMES := ["跟隊", "交戰", "跑開", "回本隊", "潰散"]   # i18n:off

const DECIDE_TICK := 0.25
const THINK_HOLD := 0.3          # 有目標時把主將的 think_timer 撐在這個值以上（C++ 不會換目標）
const KEEP_RATIO := 0.8          # 換目標的門檻：新目標分數要比目前的高過 1 / 0.8
const RETURN_SLACK := 3.0        # 離守護點超過 leash + 這個、又沒目標 → 自己走回去
const FALLBACK_SEEK := 5.0       # 撤退中：只打身邊這麼近的人
const FALLBACK_LEASH := 6.0
const RUN_ESCAPE_R := 7.0        # 跑開時看這麼近的敵人決定往哪跑
const HOLD_R := 2.5              # 回本隊／撤退：離目的地這麼近就站住
const SAFE_BACK := 8.0           # 撤退點：最靠近的己方弓兵隊再往後這麼多（沒有弓兵就用己方後方線）

var bm: BattleManager
var style := ["", ""]             # 每方的風格 id（"" = 不用）
var cfg: Array = [{}, {}]         # HeroStyles.resolve 之後的數值
var hp0 := PackedFloat32Array([0.0, 0.0])
var mode := PackedInt32Array([0, 0])
var tgt := PackedInt32Array([-1, -1])
var run_left := PackedFloat32Array([0.0, 0.0])
var run_dir: Array = [Vector3.ZERO, Vector3.ZERO]
var hits := PackedInt32Array([0, 0])
var _acc := PackedFloat32Array([0.0, DECIDE_TICK * 0.5])   # 兩方錯開半拍，不擠在同一步
var _last_anim := PackedFloat32Array([0.0, 0.0])
var _last_tgt_alive := [false, false]
var _home: Array = [Vector3.ZERO, Vector3.ZERO]
# 統計（METRICS 與戰後結算用）
var st_kills := PackedInt32Array([0, 0])        # 主將的目標在它身邊倒下（約略的親手擊殺）
var st_swings := PackedInt32Array([0, 0])
var st_runs := PackedInt32Array([0, 0])
var st_mode_t: Array = [PackedFloat32Array([0, 0, 0, 0, 0]), PackedFloat32Array([0, 0, 0, 0, 0])]
var st_dist_sum := PackedFloat32Array([0.0, 0.0])   # 離自己小隊中心的距離（每次決策取樣）
var st_dist_n := PackedInt32Array([0, 0])
var st_dist_max := PackedFloat32Array([0.0, 0.0])
var st_down_t := PackedFloat32Array([-1.0, -1.0])
var _log := OS.get_cmdline_user_args().has("--hero-log")
## --hero-stats：沒設風格的主將也記統計（只看不動，量「改前」用；戰鬥結果跟沒加時逐值相同）
var observe := OS.get_cmdline_user_args().has("--hero-stats")
var watch := [false, false]


func _init(p_bm: BattleManager, styles: Array) -> void:
	bm = p_bm
	for t in 2:
		style[t] = String(styles[t]) if t < styles.size() and HeroStyles.has(String(styles[t])) else ""


static func any(styles: Array) -> bool:
	if OS.get_cmdline_user_args().has("--hero-stats"):
		return true
	for s in styles:
		if HeroStyles.has(String(s)):
			return true
	return false


## 主將放哪一隊（BattleMorale._pick_lord 問這個）："" = 照原本規則
func lord_at(t: int) -> String:
	return String(HeroStyles.get_style(style[t]).get("lord_at", "")) if style[t] != "" else ""


## BattleMorale.start() 挑完主將、乘完血量之後呼叫
func start() -> void:
	for t in 2:
		var l: int = bm.morale.lord[t]
		if l < 0:
			style[t] = ""
		watch[t] = l >= 0 and (style[t] != "" or observe)
		if not watch[t]:
			continue
		hp0[t] = bm.hp[l]
		if style[t] == "":
			continue
		var wclass := CharacterStats.weapon_class(WeaponDefs.by_id(String(UnitDefs.get_def(bm.lo[l])["weapon_id"])))
		cfg[t] = HeroStyles.resolve(style[t], GameConfig.lord_stats(t), bm.utype[l] == BattleManager.UnitType.CAVALRY, wclass)
		if _log:
			print("[hero] %s 主將 #%d（%s）風格 %s：找敵 %.0f m、範圍 %.0f m、被圍上限 %d、撤退血線 %.0f%%" % [
				BattleSetup.SIDE_NAMES[t], l, BattleManager.UnitType.keys()[bm.utype[l]], HeroStyles.display_name(style[t]),
				cfg[t]["seek_r"], cfg[t]["leash"], cfg[t]["crowd_max"], float(cfg[t]["retreat_hp"]) * 100.0])


func active(t: int) -> bool:
	return style[t] != "" and bm.morale != null and bm.morale.lord[t] >= 0


# ---------------------------------------------------------------------------
# 士兵決策之前
# ---------------------------------------------------------------------------
func pre_decide(delta: float) -> void:
	for t in 2:
		if not watch[t]:
			continue
		var l: int = bm.morale.lord[t]
		if bm.state[l] == BattleManager.State.DEAD:
			if st_down_t[t] < 0.0:
				st_down_t[t] = bm.battle_time
				if _log:
					print("[hero] t=%.1f %s 主將倒下（約擊殺 %d、出手 %d、跑開 %d 次）" % [bm.battle_time, BattleSetup.SIDE_NAMES[t], st_kills[t], st_swings[t], st_runs[t]])
			continue
		if bm.duel:                            # 單挑：從頭到尾只追著玩家打，不跑開、不回本隊
			if bm.player.is_targetable():
				bm.target[l] = BattleManager.TARGET_PLAYER
				bm.think_timer[l] = maxf(bm.think_timer[l], THINK_HOLD)
			continue
		_track(t, l)
		if style[t] == "":
			_observe(t, l)
			continue
		st_mode_t[t][mode[t]] += delta
		run_left[t] = maxf(run_left[t] - delta, 0.0)
		_acc[t] += delta
		if _acc[t] >= DECIDE_TICK:
			_acc[t] -= DECIDE_TICK
			_decide(t, l)
			if _log and int(bm.battle_time * 4.0) % 8 == 0:
				print("[hero] t=%.1f %s 主將 %s 生命 %d/%d 馬 %d 位置 (%.0f, %.0f) 目標 %d" % [bm.battle_time, BattleSetup.SIDE_NAMES[t], MODE_NAMES[mode[t]],
					bm.hp[l], hp0[t], bm.horse_hp[l] if l < bm.horse_hp.size() else 0, bm.pos[l].x, bm.pos[l].z, bm.target[l]])
		# 每步都撐住：有目標就鎖住，跑開／回本隊就清掉目標
		match mode[t]:
			Mode.ENGAGE:
				if _valid(t, tgt[t]):
					bm.target[l] = tgt[t]
					bm.think_timer[l] = maxf(bm.think_timer[l], THINK_HOLD)
				else:
					mode[t] = Mode.FOLLOW
			Mode.RUN, Mode.RETURN:
				bm.target[l] = BattleManager.NO_TARGET
				bm.think_timer[l] = maxf(bm.think_timer[l], THINK_HOLD)


# ---------------------------------------------------------------------------
# 士兵決策之後、移動之前：跑開／回本隊時覆寫想走的方向
# ---------------------------------------------------------------------------
func post_decide() -> void:
	for t in 2:
		if not active(t) or (mode[t] != Mode.RUN and mode[t] != Mode.RETURN):
			continue
		var l: int = bm.morale.lord[t]
		if bm.state[l] == BattleManager.State.DEAD or bm.stun[l] > 0.0 or l % bm.sim_div != bm._sim_phase:
			continue
		if l >= bm._mv_desired.size():
			continue
		var dir: Vector3 = run_dir[t] if mode[t] == Mode.RUN else _flat(_home[t] - bm.pos[l])
		if mode[t] == Mode.RETURN and dir.length() < HOLD_R:
			bm._mv_desired[l] = Vector3.ZERO     # 到了：站著等（撤退中只打貼身的人）
			continue
		if dir.length_squared() < 0.0001:
			continue
		dir = dir.normalized()
		bm._mv_desired[l] = dir * float(BattleManager.U_RUN[bm.utype[l]])
		bm._mv_face[l] = dir


## 沒設風格（--hero-stats）：只記目標與離本隊距離，不改任何東西
func _observe(t: int, l: int) -> void:
	var g: int = bm.target[l]
	if g != tgt[t]:
		_last_tgt_alive[t] = g >= 0 and bm.state[g] != BattleManager.State.DEAD
		tgt[t] = g
	_acc[t] += 1.0 / 60.0
	if _acc[t] >= DECIDE_TICK:
		_acc[t] -= DECIDE_TICK
		var sq: int = bm.squad[l]
		var d := _flat(bm.pos[l] - bm.squad_center[sq]).length() if bm.squad_alive[sq] > 1 else 0.0
		st_dist_sum[t] += d
		st_dist_n[t] += 1
		st_dist_max[t] = maxf(st_dist_max[t], d)


func _track(t: int, l: int) -> void:
	# 出手次數（動作從 0 變成 > 0）
	var a: float = bm.atk_anim[l]
	if a > _last_anim[t] + 0.01 and _last_anim[t] <= 0.05:
		st_swings[t] += 1
		hits[t] += 1
	_last_anim[t] = a
	# 目標在身邊倒下 → 算主將擊殺（約略）
	var g := tgt[t]
	if g >= 0:
		var alive: bool = bm.state[g] != BattleManager.State.DEAD
		if _last_tgt_alive[t] and not alive and bm.pos[l].distance_to(bm.pos[g]) < float(bm._l_reach[bm.lo[l]]) + 1.5:
			st_kills[t] += 1
		_last_tgt_alive[t] = alive
	elif g == BattleManager.TARGET_PLAYER:
		_last_tgt_alive[t] = true


func _decide(t: int, l: int) -> void:
	var c: Dictionary = cfg[t]
	var sq: int = bm.squad[l]
	if bm.squad_order[sq] == BattleManager.Order.ROUT:
		_set_mode(t, Mode.ROUT, -1)      # 主將的小隊潰散：照潰散跑（士氣系統管）
		return
	var p: Vector3 = bm.pos[l]
	_home[t] = _home_point(t, l)
	var dh := _flat(p - _home[t]).length()
	st_dist_sum[t] += _flat(p - bm.squad_center[sq]).length() if bm.squad_alive[sq] > 1 else dh
	st_dist_n[t] += 1
	st_dist_max[t] = maxf(st_dist_max[t], dh)
	if mode[t] == Mode.RUN and run_left[t] > 0.0:
		return
	var low := bm.hp[l] < hp0[t] * float(c["retreat_hp"])
	var seek := FALLBACK_SEEK if low else float(c["seek_r"])
	var leash := FALLBACK_LEASH if low else float(c["leash"])
	# 被圍太多人：先跑開
	var crowd := _crowd(t, p)
	if crowd > int(c["crowd_max"]):
		_start_run(t, l, p, "敵人比友軍多 %d 人" % crowd)   # i18n:off 開發者紀錄
		return
	# 游擊：打幾下就跑開
	if int(c["hit_run"]) == 1 and hits[t] >= int(c["hits"]) and not low:
		_start_run(t, l, p, "打了 %d 下" % hits[t])   # i18n:off 開發者紀錄
		return
	if low:
		# 撤退：回到己方後排（弓兵附近），只打貼到身邊的人；不交還給一般士兵決策（不然又會被拉去打）
		_home[t] = _safe_point(t, p)
	var best := _pick_target(t, l, p, seek, leash)
	if best != BattleManager.NO_TARGET:
		_set_mode(t, Mode.ENGAGE, best)
	elif low:
		_set_mode(t, Mode.RETURN, -1)
	elif dh > leash + RETURN_SLACK:
		_set_mode(t, Mode.RETURN, -1)
	else:
		_set_mode(t, Mode.FOLLOW, -1)


func _set_mode(t: int, m: int, g: int) -> void:
	if _log and (m != mode[t] or (m == Mode.ENGAGE and g != tgt[t] and mode[t] != Mode.ENGAGE)):
		print("[hero] t=%.1f %s 主將 %s → %s%s" % [bm.battle_time, BattleSetup.SIDE_NAMES[t], MODE_NAMES[mode[t]], MODE_NAMES[m],
			("（目標 %s）" % ("玩家" if g == BattleManager.TARGET_PLAYER else "#%d" % g)) if m == Mode.ENGAGE else ""])   # i18n:off
	if m != Mode.ENGAGE and mode[t] == Mode.ENGAGE:
		# 不再鎖目標：交還給一般士兵決策（下一次 think 重新找）
		var l: int = bm.morale.lord[t]
		bm.think_timer[l] = minf(bm.think_timer[l], 0.0) if m == Mode.FOLLOW else bm.think_timer[l]
	if g != tgt[t]:
		_last_tgt_alive[t] = g >= 0 and bm.state[g] != BattleManager.State.DEAD
	mode[t] = m
	tgt[t] = g


func _start_run(t: int, l: int, p: Vector3, why: String) -> void:
	var acc := [Vector3.ZERO]          # lambda 抓的是值，用陣列帶回來
	_for_enemies_near(t, p, RUN_ESCAPE_R, func(_j: int, q: Vector3):
		var d := _flat(p - q)
		acc[0] += d / maxf(d.length_squared(), 0.25))
	var away: Vector3 = acc[0]
	var home := _flat(_home[t] - p)
	if home.length_squared() > 0.01:
		away = away.normalized() * 0.6 + home.normalized() * 0.4 if away.length_squared() > 0.0001 else home
	if away.length_squared() < 0.0001:
		away = -_flat(bm.facing[l])
	run_dir[t] = away.normalized()
	run_left[t] = maxf(float(cfg[t]["run_t"]), 1.5)
	hits[t] = 0
	st_runs[t] += 1
	if _log:
		print("[hero] t=%.1f %s 主將跑開 %.1f 秒（%s）" % [bm.battle_time, BattleSetup.SIDE_NAMES[t], run_left[t], why])
	_set_mode(t, Mode.RUN, -1)


## 守護點：護衛＝最近的自己弓兵隊中心（沒有就自己小隊）；其他＝自己小隊中心（小隊只剩主將時，找最近的友軍小隊）
func _home_point(t: int, l: int) -> Vector3:
	var p: Vector3 = bm.pos[l]
	var sq: int = bm.squad[l]
	var want_arc: bool = style[t] == "guardian"
	var best := -1
	var best_d := INF
	for s in bm.squad_count:
		if bm.squad_team[s] != t or bm.squad_alive[s] <= 0 or s == sq:
			continue
		if bm.squad_order[s] == BattleManager.Order.ROUT:
			continue
		if want_arc and bm.squad_type[s] != BattleManager.UnitType.ARCHER:
			continue
		var d := _flat(bm.squad_center[s] - p).length_squared()
		if d < best_d:
			best_d = d
			best = s
	if want_arc and best >= 0:
		return bm.squad_center[best]
	if bm.squad_alive[sq] > 1:
		return bm.squad_center[sq]
	if best < 0:
		for s in bm.squad_count:
			if bm.squad_team[s] == t and bm.squad_alive[s] > 0 and s != sq and bm.squad_order[s] != BattleManager.Order.ROUT:
				var d := _flat(bm.squad_center[s] - p).length_squared()
				if d < best_d:
					best_d = d
					best = s
	return bm.squad_center[best] if best >= 0 else p


## 身邊被「多圍」了幾個人：CROWD_R 內的敵人 − 友軍（不含自己）。在陣線裡兩邊人一樣多時是 0
## 撤退點：最近的己方弓兵隊後方；沒有弓兵就是己方後方線（rear_x）上、跟自己同一條 z
func _safe_point(t: int, p: Vector3) -> Vector3:
	var back := Vector3(signf(bm.rear_x[t]) if bm.rear_x[t] != 0.0 else (-1.0 if t == 0 else 1.0), 0.0, 0.0)
	var best := -1
	var best_d := INF
	for s in bm.squad_count:
		if bm.squad_team[s] == t and bm.squad_alive[s] > 0 and bm.squad_type[s] == BattleManager.UnitType.ARCHER \
				and bm.squad_order[s] != BattleManager.Order.ROUT:
			var d := _flat(bm.squad_center[s] - p).length_squared()
			if d < best_d:
				best_d = d
				best = s
	if best >= 0:
		return bm.squad_center[best] + back * SAFE_BACK
	return Vector3(bm.rear_x[t], 0.0, p.z)


func _crowd(t: int, p: Vector3) -> int:
	var n := [0]
	_for_enemies_near(t, p, HeroStyles.CROWD_R, func(_j: int, _q: Vector3): n[0] += 1)
	if bm.player != null and bm.player.team != t and bm.player.is_targetable() and _flat(bm.player.global_position - p).length() < HeroStyles.CROWD_R:
		n[0] += 1
	var l: int = bm.morale.lord[t]
	_for_enemies_near(1 - t, p, HeroStyles.CROWD_R, func(j: int, _q: Vector3): if j != l: n[0] -= 1)
	return n[0]


## 陣營 t 的敵人（也就是 t 以外那方）r 公尺內活著的士兵（小隊層級先篩，再看隊員）
func _for_enemies_near(t: int, p: Vector3, r: float, f: Callable) -> void:
	var r2 := r * r
	for s in bm.squad_count:
		if bm.squad_team[s] == t or bm.squad_alive[s] <= 0:
			continue
		var rr: float = r + bm.squad_spread[s] + 1.0
		if _flat(bm.squad_center[s] - p).length_squared() > rr * rr:
			continue
		var j: int = bm._sq_head[s]
		while j != -1:
			var q: Vector3 = bm.pos[j]
			if bm.state[j] != BattleManager.State.DEAD and _flat(q - p).length_squared() < r2:
				f.call(j, q)
			j = bm._sq_next[j]


func _pick_target(t: int, l: int, p: Vector3, seek: float, leash: float) -> int:
	var c: Dictionary = cfg[t]
	var home: Vector3 = _home[t]
	var best := BattleManager.NO_TARGET
	var best_score := 0.0
	var cur_score := -1.0
	var enemy_lord: int = bm.morale.lord[1 - t]
	var odds_max := int(c["odds_max"])
	var bonus_max := float(c["w_rear"]) + float(c["w_lord"]) + (1.0 if float(c["protect_r"]) > 0.0 else 0.0)
	for s in bm.squad_count:
		if bm.squad_team[s] == t or bm.squad_alive[s] <= 0:
			continue
		var w := _type_w(c, bm.squad_type[s])
		if w <= 0.0:
			continue
		var rr: float = seek + bm.squad_spread[s] + 1.0
		if _flat(bm.squad_center[s] - p).length_squared() > rr * rr:
			continue
		var size_n: float = minf(float(bm.squad_alive[s]), 12.0) / 12.0
		var sq_bonus := float(c["w_big"]) * size_n + float(c["w_lone"]) * (1.0 - size_n)
		# 這隊最好的情況也贏不過目前最好的目標：跳過（省下面的計算）
		if w * 1.2 + sq_bonus + bonus_max <= best_score:
			continue
		# 那裡敵人比友軍多太多（例如還沒接戰的整條敵陣）就不衝進去
		if _odds_at(t, bm.squad_center[s], l) > odds_max:
			continue
		# 看這隊每個人（一隊十來人，主將每 0.25 秒才算一次）
		var j: int = bm._sq_head[s]
		while j != -1:
			if bm.state[j] != BattleManager.State.DEAD:
				var q: Vector3 = bm.pos[j]
				var d := _flat(q - p).length()
				if d < seek and _flat(q - home).length() < leash:
					var sc := w * (1.2 - d / seek) + sq_bonus
					var pr := float(c["protect_r"])
					if pr > 0.0:
						sc += maxf(0.0, 1.0 - _flat(q - home).length() / pr)
					if float(c["w_rear"]) > 0.0 and d > 0.01:
						var fj: Vector3 = _flat(bm.facing[j])
						sc += float(c["w_rear"]) * maxf(0.0, fj.dot(_flat(q - p) / d))   # 對方背對我（面向跟「我→他」同向）
					if j == enemy_lord:
						sc += float(c["w_lord"])
					if j == tgt[t]:
						cur_score = sc
					if sc > best_score:
						best_score = sc
						best = j
			j = bm._sq_next[j]
	# 敵方指揮官是玩家
	var pl := bm.player
	if pl != null and pl.team != t and pl.is_targetable():
		var q := pl.global_position
		var d := _flat(q - p).length()
		if d < seek and _flat(q - home).length() < leash and _odds_at(t, q, l) <= odds_max:
			var pw := _type_w(c, BattleManager.UnitType.CAVALRY if pl.mounted else BattleManager.UnitType.INFANTRY)
			var sc := pw * (1.2 - d / seek) + float(c["w_lord"])
			if tgt[t] == BattleManager.TARGET_PLAYER:
				cur_score = sc
			if sc > best_score:
				best_score = sc
				best = BattleManager.TARGET_PLAYER
	# 目前的目標還不錯就不換（避免來回換）
	if cur_score > 0.0 and cur_score >= best_score * KEEP_RATIO:
		return tgt[t]
	return best


## 某處 ODDS_R 內：敵方人數 − 友軍人數（小隊層級估算，不含主將自己）
func _odds_at(t: int, at: Vector3, l: int) -> int:
	var n := 0
	var ax := at.x
	var az := at.z
	var alive := bm.squad_alive
	var cen := bm.squad_center
	var spr := bm.squad_spread
	for s in bm.squad_count:
		var a: int = alive[s]
		if a <= 0:
			continue
		var c: Vector3 = cen[s]
		var rr: float = HeroStyles.ODDS_R + spr[s]
		if (c.x - ax) * (c.x - ax) + (c.z - az) * (c.z - az) > rr * rr or bm.squad_order[s] == BattleManager.Order.ROUT:
			continue
		if bm.squad_team[s] == t:
			n -= a - (1 if s == bm.squad[l] else 0)
		else:
			n += a
	return n


static func _type_w(c: Dictionary, ut: int) -> float:
	match ut:
		BattleManager.UnitType.ARCHER:
			return float(c["w_arc"])
		BattleManager.UnitType.CAVALRY:
			return float(c["w_cav"])
	return float(c["w_inf"])


func _valid(t: int, g: int) -> bool:
	if g == BattleManager.TARGET_PLAYER:
		return bm.player != null and bm.player.team != t and bm.player.is_targetable()
	return g >= 0 and bm.state[g] != BattleManager.State.DEAD


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


# ---------------------------------------------------------------------------
# 統計
# ---------------------------------------------------------------------------
func metrics() -> Dictionary:
	var r := {}
	for t in 2:
		if not watch[t]:
			continue
		var mt := {}
		for k in MODE_NAMES.size():
			mt[MODE_NAMES[k]] = snappedf(st_mode_t[t][k], 0.1)
		r[str(t)] = {"style": style[t], "kills": st_kills[t], "swings": st_swings[t], "runs": st_runs[t],
			"down_t": snappedf(st_down_t[t], 0.1), "hp_left": snappedf(_hp_left(t), 0.01),
			"dist_avg": snappedf(st_dist_sum[t] / maxf(st_dist_n[t], 1), 0.1), "dist_max": snappedf(st_dist_max[t], 0.1), "mode_t": mt}
	return r


func _hp_left(t: int) -> float:
	var l: int = bm.morale.lord[t] if bm.morale != null else -1
	if l < 0 or hp0[t] <= 0.0 or bm.state[l] == BattleManager.State.DEAD:
		return 0.0
	return bm.hp[l] / hp0[t]


func summary_line(t: int) -> String:
	if not watch[t]:
		return ""
	var fate := (Lang.t("{0}:{1} 重傷退場", [int(st_down_t[t]) / 60, "%02d" % (int(st_down_t[t]) % 60)])) if st_down_t[t] >= 0.0 else (Lang.t("存活（生命 {0}%）", [roundi(_hp_left(t) * 100.0)]))
	return Lang.t("{0}主將風格「{1}」：約親手擊殺 {2}、出手 {3} 次、跑開 {4} 次、離本隊平均 {5} m、{6}", [BattleSetup.SIDE_NAMES[t], HeroStyles.display_name(style[t]), st_kills[t], st_swings[t], st_runs[t], "%.0f" % (st_dist_sum[t] / maxf(st_dist_n[t], 1)), fate])
