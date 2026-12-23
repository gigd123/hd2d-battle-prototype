class_name BattleMorale
extends RefCounted
## 士氣與潰散（第一版，只在野戰）。全部在 GDScript 小隊層算，C++ 只認得「潰散」這個小隊命令
## （潰散的士兵不找目標、不出手，以跑步速度 × ROUT_SPEED 跑向小隊集結點），數值都在這裡調。
##
## 每支軍隊的指揮官就是帶隊的人：玩家那一方是玩家；電腦那一方是一名「主將」士兵（開戰時挑在後方，血量較多，頭上有旗）。
## 指揮官不會戰死，倒下 = 重傷退場（玩家陣亡、主將血量歸零或逃離戰場）。
##
## 小隊士氣 0～100，每個小隊每 TICK 秒更新一次（小隊分兩半輪流，每 TICK/2 秒算一半，工作量不會集中在同一幀）：
## - 下降：自己小隊有人陣亡、附近別隊友軍陣亡、被側面／背後攻擊、被包圍（攻擊來自多個方向）、附近有友軍正在潰散、
##   指揮官倒下（附近的小隊立刻大跌，遠的等消息傳到才跌）。
## - 回升：沒在交戰時慢慢回升（指揮官在附近回得更快）、附近有敵人陣亡。
## - 上限：全軍陣亡越多上限越低，指揮官倒下（消息傳到後）再低一截。
## 低於這隊的潰散門檻（各隊在 18～30 之間不同）就潰散：整隊往自己後方的地圖邊緣跑（避開最近的敵人）。跑了 RALLY_MIN_T 秒、附近沒有敵人時擲一次骰：
## 成功 = 重新集結（士氣回到 RALLY_MORALE）；失敗 = 一路逃出戰場（到地圖邊緣就離開，不算陣亡）。
## 重新集結機率不是固定兩段，而是依指揮官在不在、全軍與小隊傷亡、潰散時被包圍的程度、附近友軍逐步變化
## （參考點：指揮官在場、傷亡不重 ≈ 7 成集結；指揮官倒下＋傷亡慘重 ≈ 1 成）。
## 一方所有小隊都在潰散（而且玩家不在那一方或已倒下）持續 BROKEN_WIN 秒 → 另一方獲勝。

const TICK := 0.5
const START := 100.0
const ROUT_AT := 30.0           # 士氣低於這個就潰散（每隊開戰時在 ROUT_AT − ROUT_AT_SPREAD ～ ROUT_AT 之間抽一個，
                                # 各隊韌性不同，整條陣線不會在同一刻一起崩）
const ROUT_AT_SPREAD := 12.0
const LOSS_EACH := 0.6          # 自己小隊每陣亡一人：扣 (100 / 開場人數) × 這個
const NEAR_DEATH := 0.4         # 附近（NEAR_R 內）別隊友軍每陣亡一人
const NEAR_KILL := 0.4          # 附近每陣亡一名敵人：回升
const NEAR_R := 15.0
const MELEE_R := 3.5            # 攻擊者離目標這麼近才算近身攻擊（算側擊、包圍用；弓兵遠射不算）
const FIGHT_DRAIN := 0.5        # 每秒：近身交戰中（× 壓力）。正面硬碰硬約 6 成傷亡才潰散
const FLANK_DRAIN := 4.0        # 每秒：側面／背後受攻擊（加權比例 × 壓力）。前後以小隊面向（命令給的方向）為準
const SURROUND_DRAIN := 4.0     # 每秒：被包圍（攻擊來自多個方向）× 壓力
const SURROUND_FROM := 0.35     # 包圍程度超過這個才算（混戰時攻擊方向本來就有點分散）
const ROUT_NEAR_DRAIN := 0.4    # 每秒：附近每一隊正在潰散的友軍（最多算 2 隊）
## 間接打擊（指揮官倒下、附近友軍陣亡、附近友軍潰散）不能單獨把傷亡輕的小隊打到潰散：
## 這些只能把士氣壓到「間接下限」，下限 = INDIRECT_FLOOR − 小隊損失比例 × INDIRECT_LOSS。
## 沒傷亡的小隊最低只到 45，損失 30% 是 37.5、一半是 32.5（都還在潰散門檻 18～30 之上），損失 6 成以上才可能因此潰散，全滅前最低 20。
## 真正讓小隊潰散的還是自己的傷亡、近身交戰、被側擊和包圍。
const INDIRECT_FLOOR := 45.0
const INDIRECT_LOSS := 25.0
const ROUT_NEAR_R := 25.0
const REGEN := 1.5              # 每秒：沒在交戰時回升（指揮官在場）
const REGEN_DOWN := 0.5         # 指揮官倒下（消息傳到後）
const AURA_R := 30.0            # 指揮官附近：回升更快、重新集結機率較高
const AURA_REGEN := 3.0
const CAP_ARMY_LOSS := 50.0     # 士氣上限 = 100 − 全軍損失比例 × 這個
const CAP_CMD_DOWN := 15.0      # 指揮官倒下（消息傳到後）上限再扣
const CMD_SHOCK_NEAR := 15.0    # 指揮官倒下：CMD_NEAR_R 內的小隊立刻扣（受間接下限限制）
const CMD_SHOCK_FAR := 10.0     # 遠處的小隊等消息傳到再扣（受間接下限限制）
const CMD_NEAR_R := 30.0
const NEWS_SPEED := 6.0         # 消息傳開的速度（m/s）：200 公尺外約 28 秒後才知道
const RALLY_MIN_T := 5.0        # 潰散後至少跑這麼久才可能重新集結
const SAFE_R := 15.0            # 敵人在這距離內（扣掉敵隊散開範圍）不會重新集結
const RALLY_MORALE := 50.0
const BROKEN_WIN := 4.0
const EDGE := 6.0               # 逃兵離地圖邊緣這麼近就離開戰場
const LORD_HP := 3.0            # 主將血量倍率
const ROUT_SPEED := 0.9         # 潰散時的速度（× 跑步速度），追兵追得上（交給 C++ 的常數）
# 重新集結機率
const P_BASE := 0.85            # 指揮官在場
const P_BASE_DOWN := 0.55       # 指揮官倒下（消息已傳到）
const P_ARMY_LOSS := 0.4        # × 全軍損失比例
const P_SQUAD_LOSS := 0.2       # × 小隊損失比例
const P_SURROUND := 0.2         # × 潰散當下被包圍程度
const P_ROUT_NEAR := 0.03       # 附近每一隊潰散中的友軍（最多算 2 隊）
const P_STEADY_NEAR := 0.05     # 附近每一隊沒潰散的友軍（最多 3 隊）
const P_AURA := 0.1             # 在指揮官附近
const P_REPEAT := 0.6           # 已經重新集結過幾次：機率再乘上這個的次方
const P_MIN := 0.05
const P_MAX := 0.95

var bm: BattleManager
var rng := RandomNumberGenerator.new()
var _acc := 0.0
var _half := 0                         # 這一輪算哪一半的小隊（編號奇偶）
# 小隊
var morale := PackedFloat32Array()
var rout_at := PackedFloat32Array()   # 這隊的潰散門檻（見 ROUT_AT_SPREAD）
var size0 := PackedInt32Array()
var rout_t := PackedFloat32Array()
var fate := PackedByteArray()          # 潰散中：0 還沒決定、1 決定逃離戰場
var rallies := PackedInt32Array()
var pre_order := PackedByteArray()     # 潰散前的命令（潰散中玩家又對這個兵種下令就改記新的），重新集結後照這個回去執行
var knows_down := PackedByteArray()    # 1 = 已經知道指揮官倒下
var surround := PackedFloat32Array()   # 最近一次的被包圍程度（0～1）
var _loss := PackedInt32Array()        # 這一輪自己小隊陣亡人數
var _near := PackedFloat32Array()      # 這一輪附近陣亡造成的增減
var _deaths: Array[Vector4] = []       # 這一輪的陣亡：x、z、陣營、小隊
var _news: Array = []                  # [時間, 小隊, 扣多少]
# 陣營
var lord := PackedInt32Array([-1, -1]) # 主將士兵編號（玩家那一方是 -1，指揮官是玩家）
var cmd_up := [true, true]
var cmd_pos := [Vector3.ZERO, Vector3.ZERO]
var cmd_down_at := [-1.0, -1.0]
var start_n := PackedInt32Array([0, 0])
var broken_t := PackedFloat32Array([0.0, 0.0])
# 統計
var stat_fled := PackedInt32Array()    # 陣營 × 4 + 兵種
var stat_routs := PackedInt32Array([0, 0])
var stat_rallies := PackedInt32Array([0, 0])
var first_rout_at := [-1.0, -1.0]
var _msgs: Array[String] = []
var _log := OS.get_cmdline_user_args().has("--morale-log")   # 命令列加 --morale-log：印出每次潰散、重新集結的原因
var _lord_down_at := -1.0             # 開發用 --lord-down-at=秒：那一刻讓紅軍主將倒下（測指揮官倒下的效果）
var _routing := PackedInt32Array()     # 這一輪開頭正在潰散的小隊
var _why := PackedVector4Array()       # 最近一輪：x 側擊加權、y 包圍、z 壓力、w 附近潰散友軍
var _flag: Node3D = null
var _flags: Array[Node3D] = [null, null]


func _init(p_bm: BattleManager, seed_value: int) -> void:
	bm = p_bm
	rng.seed = hash(seed_value) ^ 0x6d6f72616c65
	stat_fled.resize(8)


## 開戰（士兵都生成完）後呼叫：建立小隊資料、挑主將
func start() -> void:
	var n := bm.squad_count
	morale.resize(n); morale.fill(START)
	rout_at.resize(n)
	for s in n:
		rout_at[s] = ROUT_AT - rng.randf() * ROUT_AT_SPREAD
	size0.resize(n); size0.fill(0)
	rout_t.resize(n); rout_t.fill(0.0)
	fate.resize(n); fate.fill(0)
	rallies.resize(n); rallies.fill(0)
	pre_order.resize(n); pre_order.fill(BattleManager.Order.HOLD)
	knows_down.resize(n); knows_down.fill(0)
	surround.resize(n); surround.fill(0.0)
	_loss.resize(n); _loss.fill(0)
	_near.resize(n); _near.fill(0.0)
	for i in bm.count:
		size0[bm.squad[i]] += 1
	for t in 2:
		start_n[t] = bm.alive_count[t]
		lord[t] = -1
		if bm.player != null and bm.player.team == t:
			continue
		lord[t] = _pick_lord(t)
		if lord[t] >= 0:
			bm.hp[lord[t]] *= bm.skills.lord_hp_mult(t) if bm.skills != null else LORD_HP
			bm.hp[lord[t]] *= GameConfig.lord_stats(t).hp_mult()   # 領主的人物技能「體魄」（0 點 = ×1.0）
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--lord-down-at="):
			_lord_down_at = float(a.get_slice("=", 1))
	for t in 2:
		cmd_up[t] = commander_alive(t)
		cmd_pos[t] = commander_pos(t)
		_make_flag(t)


## 主將：放在後方的弓兵隊（指揮官待在陣線後面）；沒有弓兵就挑最靠後、最靠中間的步兵隊，再沒有就任一隊。取隊伍第一人
## 戰士型（battle_skills.gd）改放最前排、最靠中間的步兵隊
func _pick_lord(t: int) -> int:
	# 英雄風格指定主將位置（衝陣最前排、護衛靠弓兵的步兵隊、游擊騎兵隊）；沒設風格照原本規則
	var at := bm.hero_ai.lord_at(t) if bm.hero_ai != null else ""
	if at == "cavalry":
		var cv := _pick_type(t, BattleManager.UnitType.CAVALRY)
		if cv >= 0:
			return cv
		at = "front"
	if at == "rear":
		var rr := _pick_near_archers(t)
		if rr >= 0:
			return rr
		at = "front"
	if at == "front":
		var fh := _pick_front(t)
		if fh >= 0:
			return fh
	if bm.skills != null and bm.skills.lord_in_front(t):
		var fb := _pick_front(t)
		if fb >= 0:
			return fb
	var best := -1
	var best_score := -1e9
	for s in bm.squad_count:
		if bm.squad_team[s] != t or bm.squad_alive[s] <= 0:
			continue
		var ut := bm.squad_type[s]
		var a := bm.squad_anchor[s]
		var score := absf(a.x) * 0.2 - absf(a.z)          # 越後面（離中線越遠）、越靠中間越好
		if ut == BattleManager.UnitType.ARCHER:
			score += 1000.0
		elif ut == BattleManager.UnitType.INFANTRY or ut == BattleManager.UnitType.SWORDSMAN:
			score += 500.0
		if score > best_score:
			best_score = score
			best = s
	if best < 0:
		return -1
	for i in bm.count:
		if bm.squad[i] == best:
			return i
	return -1


## 這種兵種裡最靠中間的一隊，取隊伍第一人（英雄風格「游擊」用騎兵隊）
func _pick_type(t: int, ut: int) -> int:
	var best := -1
	var best_score := -1e9
	for s in bm.squad_count:
		if bm.squad_team[s] != t or bm.squad_alive[s] <= 0 or bm.squad_type[s] != ut:
			continue
		var score := -absf(bm.squad_anchor[s].z)
		if score > best_score:
			best_score = score
			best = s
	if best < 0:
		return -1
	for i in bm.count:
		if bm.squad[i] == best:
			return i
	return -1


## 離自己弓兵隊最近的近戰步兵隊（英雄風格「護衛」），取隊伍第一人
func _pick_near_archers(t: int) -> int:
	var arcs: Array[Vector3] = []
	for s in bm.squad_count:
		if bm.squad_team[s] == t and bm.squad_alive[s] > 0 and bm.squad_type[s] == BattleManager.UnitType.ARCHER:
			arcs.append(bm.squad_anchor[s])
	if arcs.is_empty():
		return -1
	var best := -1
	var best_d := INF
	for s in bm.squad_count:
		if bm.squad_team[s] != t or bm.squad_alive[s] <= 0:
			continue
		var ut := bm.squad_type[s]
		if ut != BattleManager.UnitType.INFANTRY and ut != BattleManager.UnitType.SWORDSMAN:
			continue
		for a in arcs:
			var d := bm.squad_anchor[s].distance_squared_to(a)
			if d < best_d:
				best_d = d
				best = s
	if best < 0:
		return -1
	for i in bm.count:
		if bm.squad[i] == best:
			return i
	return -1


func _pick_front(t: int) -> int:
	var best := -1
	var best_score := -1e9
	for s in bm.squad_count:
		if bm.squad_team[s] != t or bm.squad_alive[s] <= 0:
			continue
		var ut := bm.squad_type[s]
		if ut != BattleManager.UnitType.INFANTRY and ut != BattleManager.UnitType.SWORDSMAN:
			continue
		var a := bm.squad_anchor[s]
		var score := -absf(a.x) * 0.2 - absf(a.z)          # 越前面（離中線越近）、越靠中間越好
		if score > best_score:
			best_score = score
			best = s
	if best < 0:
		return -1
	# 隊伍中最靠前的人（離敵方最近）
	var bi := -1
	var bx := 1e9
	for i in bm.count:
		if bm.squad[i] == best and absf(bm.pos[i].x) < bx:
			bx = absf(bm.pos[i].x)
			bi = i
	return bi


func commander_alive(t: int) -> bool:
	if lord[t] < 0:
		return bm.player != null and bm.player.team == t and not bm.player.dead
	return bm.state[lord[t]] != BattleManager.State.DEAD


func commander_pos(t: int) -> Vector3:
	if lord[t] < 0:
		return bm.player.global_position if (bm.player != null and bm.player.team == t) else cmd_pos[t]
	return bm.pos[lord[t]]


func is_routing(s: int) -> bool:
	return bm.squad_order[s] == BattleManager.Order.ROUT


## 陣亡（段末事件）：記下來，下一輪結算
func on_death(i: int) -> void:
	var s := bm.squad[i]
	if s < _loss.size():
		_loss[s] += 1
		_deaths.append(Vector4(bm.pos[i].x, bm.pos[i].z, bm.team[i], s))


# ---------------------------------------------------------------------------
func tick(delta: float) -> void:
	for t in 2:
		if bm.alive_count[t] > 0 and _army_broken(t):
			broken_t[t] += delta
		else:
			broken_t[t] = 0.0
	_acc += delta
	if _acc < TICK * 0.5:
		return
	var dt := TICK                     # 每個小隊兩輪才算一次
	_acc -= TICK * 0.5
	_half = 1 - _half
	if _lord_down_at >= 0.0 and bm.battle_time >= _lord_down_at and lord[1] >= 0:
		_lord_down_at = -1.0
		bm.apply_damage(lord[1], 1e9, Vector3.ZERO, BattleManager.Src.MELEE)
		if _log:
			print("[morale] t=%.1f 開發用：紅軍主將倒下　雙方剩 %d／%d" % [bm.battle_time, bm.alive_count[0], bm.alive_count[1]])
	_update_commanders()
	_apply_news()
	var n := bm.squad_count
	_routing.clear()
	for s in n:
		if bm.squad_alive[s] > 0 and is_routing(s):
			_routing.append(s)
	# 1. 小隊的正面＝命令給的面向（守位、行進、開戰時朝敵軍；潰散後重新集結時朝敵軍）
	var front := bm.squad_facing
	# 2. 近身攻擊：幾人在打這隊、從哪個方向（側面、背後加權）、方向分散程度（包圍）
	var att := PackedInt32Array(); att.resize(n)
	var flank := PackedFloat32Array(); flank.resize(n)
	var sum := PackedVector3Array(); sum.resize(n)
	for i in bm.count:
		var tg := bm.target[i]
		if tg < 0 or bm.state[i] == BattleManager.State.DEAD or bm.state[tg] == BattleManager.State.DEAD:
			continue
		var dp := bm.pos[i] - bm.pos[tg]
		dp.y = 0.0
		if dp.length_squared() > MELEE_R * MELEE_R:
			continue
		var vs := bm.squad[tg]
		var dir := bm.pos[i] - bm.squad_center[vs]
		dir.y = 0.0
		var dl := dir.length()
		if dl < 0.01:
			continue
		dir /= dl
		att[vs] += 1
		sum[vs] += dir
		# 正面 0、側面 0.5、背後 1
		flank[vs] += clampf(0.5 - dir.dot(front[vs]), 0.0, 1.0)
	# 3. 陣亡的影響（附近的友軍下降、敵軍回升）
	for d in _deaths:
		for s in n:
			if bm.squad_alive[s] <= 0 or s == int(d.w):
				continue
			var c := bm.squad_center[s]
			var r := NEAR_R + bm.squad_spread[s]
			if (c.x - d.x) * (c.x - d.x) + (c.z - d.y) * (c.z - d.y) > r * r:
				continue
			_near[s] += -NEAR_DEATH if bm.squad_team[s] == int(d.z) else NEAR_KILL
	_deaths.clear()
	_why.resize(n)
	# 4. 每個小隊（這一輪只算編號奇偶符合的那一半；陣亡、附近陣亡的影響先累積著）
	for s in range(_half, n, 2):
		if bm.squad_alive[s] <= 0:
			_loss[s] = 0
			_near[s] = 0.0
			continue
		var t := bm.squad_team[s]
		var m := morale[s]
		var dm := bm.skills.drain_mult(s) if bm.skills != null else 1.0   # 指揮官靈氣（battle_skills.gd）
		m -= _loss[s] * 100.0 / maxf(size0[s], 1) * LOSS_EACH * dm
		var ind := _near[s]            # 間接（附近陣亡）：最後再套下限
		_loss[s] = 0
		_near[s] = 0.0
		if is_routing(s):
			morale[s] = clampf(m + ind, 0.0, 100.0)
			_rout_step(s, dt)
			continue
		var alive := bm.squad_alive[s]
		var pressure := minf(float(att[s]) / alive, 1.0)
		var sur := 0.0
		if att[s] >= 3:
			sur = clampf((1.0 - sum[s].length() / att[s] - SURROUND_FROM) / (1.0 - SURROUND_FROM), 0.0, 1.0)
		surround[s] = sur
		var fl := flank[s] / att[s] if att[s] > 0 else 0.0
		m -= dt * (FIGHT_DRAIN + FLANK_DRAIN * fl + SURROUND_DRAIN * sur) * pressure * dm
		var rn := mini(_friends_near(s, true), 2)
		ind -= dt * ROUT_NEAR_DRAIN * rn
		m = _hit_indirect(s, m, ind)
		_why[s] = Vector4(fl, sur, pressure, rn)
		var cap := _cap(s)
		if att[s] == 0 and m < cap:
			var regen := REGEN_DOWN if knows_down[s] == 1 else REGEN
			if _in_aura(s):
				regen += bm.skills.aura_regen(t) if bm.skills != null else AURA_REGEN
			m = minf(m + regen * dt, cap)
		elif m > cap:
			m = maxf(cap, m - 2.0 * dt)
		m = clampf(m, 0.0, 100.0)
		morale[s] = m
		if m <= rout_at[s]:
			_start_rout(s)
	_flush_msgs()


func _army_loss(t: int) -> float:
	return 1.0 - float(bm.alive_count[t]) / maxf(start_n[t], 1)


func _cap(s: int) -> float:
	return 100.0 - _army_loss(bm.squad_team[s]) * CAP_ARMY_LOSS - (CAP_CMD_DOWN if knows_down[s] == 1 else 0.0)


func _in_aura(s: int) -> bool:
	var t := bm.squad_team[s]
	if not cmd_up[t]:
		return false
	var c := bm.squad_center[s]
	var cp: Vector3 = cmd_pos[t]
	var ar := bm.skills.aura_r(t) if bm.skills != null else AURA_R
	return Vector2(c.x - cp.x, c.z - cp.z).length() < ar + bm.squad_spread[s]


## 附近（ROUT_NEAR_R 內）有幾隊友軍正在潰散（routing = true）或沒在潰散（false）
func _friends_near(s: int, routing: bool) -> int:
	var t := bm.squad_team[s]
	var c := bm.squad_center[s]
	var k := 0
	if routing:
		# 只看這一輪開頭在潰散的小隊（通常很少），不用每隊都掃全部小隊
		for o in _routing:
			if o == s or bm.squad_team[o] != t or bm.squad_alive[o] <= 0:
				continue
			var r0 := ROUT_NEAR_R + bm.squad_spread[o]
			if Vector2(bm.squad_center[o].x - c.x, bm.squad_center[o].z - c.z).length_squared() < r0 * r0:
				k += 1
		return k
	for o in bm.squad_count:
		if o == s or bm.squad_team[o] != t or bm.squad_alive[o] <= 0 or is_routing(o) != routing:
			continue
		var r := ROUT_NEAR_R + bm.squad_spread[o]
		if Vector2(bm.squad_center[o].x - c.x, bm.squad_center[o].z - c.z).length_squared() < r * r:
			k += 1
	return k


## 離小隊中心最近的敵方小隊距離（扣掉那隊的散開範圍）；out_dir 填「遠離它」的方向
func _nearest_enemy(s: int, out_dir: Array) -> float:
	var t := bm.squad_team[s]
	var c := bm.squad_center[s]
	var best := 1e9
	var away := Vector3.ZERO
	for e in bm.squad_count:
		if bm.squad_team[e] == t or bm.squad_alive[e] <= 0:
			continue
		var to := c - bm.squad_center[e]
		to.y = 0.0
		var d := maxf(to.length() - bm.squad_spread[e], 0.0)
		if d < best:
			best = d
			away = to.normalized()
	if bm.player != null and bm.player.team != t and not bm.player.dead:
		var tp := c - bm.player.global_position
		tp.y = 0.0
		if tp.length() < best:
			best = tp.length()
			away = tp.normalized()
	if not out_dir.is_empty():
		out_dir[0] = away
	return best


# ---------------------------------------------------------------------------
func _start_rout(s: int) -> void:
	var t := bm.squad_team[s]
	pre_order[s] = bm.squad_order[s]
	bm.squad_order[s] = BattleManager.Order.ROUT
	rout_t[s] = 0.0
	fate[s] = 0
	stat_routs[t] += 1
	if first_rout_at[t] < 0.0:
		first_rout_at[t] = bm.battle_time
	# 立刻放掉目標（不等下次決策）；攻擊名額每段開頭會重算
	var j := bm._sq_head[s]
	while j != -1:
		bm.target[j] = BattleManager.NO_TARGET
		bm.atk_hit_at[j] = 0.0
		j = bm._sq_next[j]
	_set_flee_anchor(s)
	bm.squad_morale_event.emit(&"rout", s)   # 畫面通知由 HUD 合併、分級（BattleNews），這裡不再逐隊跳提示
	if _log:
		var w := _why[s] if s < _why.size() else Vector4.ZERO
		print("[morale] t=%.1f 潰散 %s%s 隊%d 剩 %d/%d 全軍損失 %.0f%% 側擊 %.2f 包圍 %.2f 壓力 %.2f 附近潰散 %d 上限 %.0f 知道指揮官倒下 %d" % [
			bm.battle_time, BattleSetup.SIDE_NAMES[t], _type_name(s), s, bm.squad_alive[s], size0[s], _army_loss(t) * 100.0,
			w.x, w.y, w.z, int(w.w), _cap(s), knows_down[s]])


func _rout_step(s: int, dt: float) -> void:
	rout_t[s] += dt
	var near_d := _set_flee_anchor(s)
	# 跑到地圖邊緣的逃兵離開戰場
	var half := bm.terrain.half_extent() - EDGE
	var j := bm._sq_head[s]
	while j != -1:
		var nj := bm._sq_next[j]
		var p := bm.pos[j]
		if absf(p.x) > half or absf(p.z) > half:
			_flee(j)
		j = nj
	if bm.squad_alive[s] <= 0 or fate[s] != 0 or rout_t[s] < RALLY_MIN_T:
		return
	if near_d < SAFE_R:
		return
	var pr := rally_chance(s)
	var ok := rng.randf() < pr
	if _log:
		print("[morale] t=%.1f %s%s 隊%d 擲骰 集結機率 %.2f → %s" % [bm.battle_time, BattleSetup.SIDE_NAMES[bm.squad_team[s]], _type_name(s), s, pr, "重新集結" if ok else "逃離戰場"])
	if ok:
		_rally(s)
	else:
		fate[s] = 1


## 重新集結機率（見檔頭說明）
func rally_chance(s: int) -> float:
	var t := bm.squad_team[s]
	var down: bool = knows_down[s] == 1 or not cmd_up[t]
	var p := P_BASE_DOWN if down else P_BASE
	p -= P_ARMY_LOSS * _army_loss(t)
	p -= P_SQUAD_LOSS * (1.0 - float(bm.squad_alive[s]) / maxf(size0[s], 1))
	p -= P_SURROUND * surround[s]
	p -= P_ROUT_NEAR * mini(_friends_near(s, true), 2)
	p += P_STEADY_NEAR * mini(_friends_near(s, false), 3)
	if _in_aura(s):
		p += bm.skills.aura_rally(t) if bm.skills != null else P_AURA
	p *= pow(P_REPEAT, rallies[s])
	return clampf(p, P_MIN, P_MAX)


func _rally(s: int) -> void:
	var t := bm.squad_team[s]
	rallies[s] += 1
	stat_rallies[t] += 1
	morale[s] = minf(RALLY_MORALE, _cap(s))
	var c := bm.squad_center[s]
	var dir := bm._army_center(1 - t) - c
	dir.y = 0.0
	dir = dir.normalized() if dir.length_squared() > 0.01 else bm.squad_facing[s]
	bm.squad_facing[s] = dir
	bm.squad_anchor[s] = Vector3(c.x, 0, c.z)
	# 電腦指揮的一方已經衝鋒：步兵騎兵重新加入衝鋒；電腦那一方的弓兵原地守位（交給電腦指揮官）
	# 玩家那一方：回去執行潰散前（或潰散中玩家對這個兵種下）的命令。衝鋒／攻擊目標 → 衝鋒，跟隨 → 跟隨，守位／行進 → 在集結處守位。
	# （以前玩家那一方一律原地守位等命令：玩家倒地或沒注意時，集結回來的小隊就一直站在遠處發呆）
	if bm.ai_team[t]:
		if bm._ai_phase[t] >= 2 and bm.squad_type[s] != BattleManager.UnitType.ARCHER:
			bm.squad_order[s] = BattleManager.Order.CHARGE
		else:
			bm.squad_order[s] = BattleManager.Order.HOLD
	else:
		match int(pre_order[s]):
			BattleManager.Order.CHARGE, BattleManager.Order.ATTACK:
				bm.squad_order[s] = BattleManager.Order.CHARGE
			BattleManager.Order.FOLLOW:
				bm.squad_order[s] = BattleManager.Order.FOLLOW
			_:
				bm.squad_order[s] = BattleManager.Order.HOLD
	bm.squad_morale_event.emit(&"rally", s)


## 逃跑方向：往自己後方的地圖邊緣，同時避開最近的敵人
## 回傳最近敵人的距離（_nearest_enemy），重新集結的判斷沿用，不用再掃一次
func _set_flee_anchor(s: int) -> float:
	var t := bm.squad_team[s]
	var c := bm.squad_center[s]
	var back := Vector3(signf(bm.rear_x[t]) if bm.rear_x[t] != 0.0 else (-1.0 if t == 0 else 1.0), 0, 0)
	var away := [Vector3.ZERO]
	var d := _nearest_enemy(s, away)
	var w := 0.8 if d < 60.0 else 0.0
	var dir: Vector3 = (back + away[0] * w)
	dir.y = 0.0
	dir = dir.normalized() if dir.length_squared() > 0.01 else back
	bm.squad_facing[s] = dir
	bm.squad_anchor[s] = bm.terrain.clamp_to_map(Vector3(c.x, 0, c.z) + dir * 1000.0, 1.0)
	return d


## 逃兵離開戰場：不算陣亡，屍體也不留
func _flee(j: int) -> void:
	var t := bm.team[j]
	bm.state[j] = BattleManager.State.DEAD
	bm.dead_time[j] = bm.battle_time - bm.corpse_time - 1.0
	bm.target[j] = BattleManager.NO_TARGET
	bm.atk_anim[j] = 0.0
	bm.atk_hit_at[j] = 0.0
	bm.vel[j] = Vector3.ZERO
	bm.guard[j] = Vector3.ZERO
	bm.squad_alive[bm.squad[j]] -= 1
	bm.alive_count[t] -= 1
	stat_fled[t * 4 + bm.ut0[j]] += 1
	bm.fled[j] = 1


# ---------------------------------------------------------------------------
func _update_commanders() -> void:
	for t in 2:
		var up := commander_alive(t)
		if up:
			cmd_pos[t] = commander_pos(t)
		if cmd_up[t] and not up:
			_commander_down(t)
		elif not cmd_up[t] and up:
			# 玩家重生：指揮官回到戰場，倒下的影響解除（已經扣掉的士氣不還）
			for s in bm.squad_count:
				if bm.squad_team[s] == t:
					knows_down[s] = 0
			var keep: Array = []
			for nw in _news:
				if bm.squad_team[int(nw[1])] != t:
					keep.append(nw)
			_news = keep
			_msg(t, "指揮官回到戰場")
		cmd_up[t] = up


## 指揮官倒下：附近的小隊立刻大跌，遠的等消息傳到（距離 / NEWS_SPEED 秒）
func _commander_down(t: int) -> void:
	cmd_down_at[t] = bm.battle_time
	var cp: Vector3 = cmd_pos[t]
	for s in bm.squad_count:
		if bm.squad_team[s] != t or bm.squad_alive[s] <= 0:
			continue
		var c := bm.squad_center[s]
		var d := Vector2(c.x - cp.x, c.z - cp.z).length()
		if d <= CMD_NEAR_R:
			morale[s] = _hit_indirect(s, morale[s], -CMD_SHOCK_NEAR)
			knows_down[s] = 1
		else:
			_news.append([bm.battle_time + (d - CMD_NEAR_R) / NEWS_SPEED, s, CMD_SHOCK_FAR])
	_msg(t, "主將重傷退場！" if lord[t] >= 0 else "指揮官（你）重傷退場！")
	if _flags[t] != null:
		_flags[t].visible = false


## 間接打擊：amount < 0 時最多只把士氣壓到這隊的間接下限（已經比下限低就不再往下壓）
func _hit_indirect(s: int, m: float, amount: float) -> float:
	if amount >= 0.0:
		return minf(m + amount, 100.0)
	var loss := 1.0 - float(bm.squad_alive[s]) / maxf(size0[s], 1)
	var floor_s := maxf(INDIRECT_FLOOR - loss * INDIRECT_LOSS, 0.0)
	return maxf(m + amount, minf(m, floor_s))


func _apply_news() -> void:
	if _news.is_empty():
		return
	var keep: Array = []
	for nw in _news:
		if float(nw[0]) <= bm.battle_time:
			var s := int(nw[1])
			knows_down[s] = 1
			morale[s] = _hit_indirect(s, morale[s], -float(nw[2]))
		else:
			keep.append(nw)
	_news = keep


func _army_broken(t: int) -> bool:
	if bm.player != null and bm.player.team == t and not bm.player.dead:
		return false
	for s in bm.squad_count:
		if bm.squad_team[s] == t and bm.squad_alive[s] > 0 and not is_routing(s):
			return false
	return true


## 一方全軍潰散夠久 → 另一方獲勝（BattleManager._check_victory 用）
func broken_loser() -> int:
	for t in 2:
		if broken_t[t] >= BROKEN_WIN:
			return t
	return -1


# ---------------------------------------------------------------------------
# 提示、畫面、統計
# ---------------------------------------------------------------------------
func _type_name(s: int) -> String:
	return ["步兵", "弓兵", "騎兵", "步兵"][bm.squad_type[s]]


func _msg(t: int, text: String) -> void:
	var pt := bm.player.team if bm.player != null else -1
	var side: String = ("我方" if t == pt else "敵方") if pt >= 0 else BattleSetup.SIDE_NAMES[t]
	_msgs.append(side + text)


func _flush_msgs() -> void:
	if _msgs.is_empty():
		return
	bm.morale_event.emit("　".join(_msgs.slice(0, 3)) + ("…" if _msgs.size() > 3 else ""))
	_msgs.clear()


## 主將頭上的旗子（陣營色），每幀跟著主將
func _make_flag(t: int) -> void:
	if lord[t] < 0 or not bm.is_inside_tree():
		return
	var root := Node3D.new()
	var col := Color(0.25, 0.45, 1.0) if t == 0 else Color(0.95, 0.25, 0.2)
	var pole := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.03
	pm.bottom_radius = 0.03
	pm.height = 1.6
	pole.mesh = pm
	pole.position = Vector3(0, 2.6, 0)
	var pmat := StandardMaterial3D.new()
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pmat.albedo_color = Color(0.35, 0.25, 0.15)
	pole.material_override = pmat
	root.add_child(pole)
	var flag := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.8, 0.5)
	flag.mesh = qm
	flag.position = Vector3(0.42, 3.15, 0)
	var fmat := StandardMaterial3D.new()
	fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	fmat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	fmat.albedo_color = col
	flag.material_override = fmat
	root.add_child(flag)
	bm.add_child(root)
	_flags[t] = root


func update_visual() -> void:
	for t in 2:
		var f := _flags[t]
		if f == null or not f.visible:
			continue
		var l := lord[t]
		if bm.state[l] == BattleManager.State.DEAD:
			f.visible = false
			continue
		f.position = bm.prev_pos[l].lerp(bm.pos[l], bm.interp_fraction(l & 1))


func free_visual() -> void:
	for t in 2:
		if _flags[t] != null:
			_flags[t].queue_free()
			_flags[t] = null


## 陣營 t 的平均士氣（沒潰散的小隊）與潰散中的小隊數：HUD 用
func team_summary(t: int, mask: int) -> Vector2:
	var sum := 0.0
	var n := 0
	var routing := 0
	for s in bm.squad_count:
		if bm.squad_team[s] != t or bm.squad_alive[s] <= 0 or (mask & (1 << bm.squad_type[s])) == 0:
			continue
		if is_routing(s):
			routing += 1
		else:
			sum += morale[s]
			n += 1
	return Vector2(sum / n if n > 0 else 0.0, routing)


func fled_total(t: int) -> int:
	var k := 0
	for ut in 4:
		k += stat_fled[t * 4 + ut]
	return k


## 結算用一行文字
func summary_line() -> String:
	var parts: Array[String] = []
	for t in 2:
		var cmd := "指揮官在場"
		if cmd_down_at[t] >= 0.0:
			cmd = "指揮官 %d:%02d 重傷退場" % [int(cmd_down_at[t]) / 60, int(cmd_down_at[t]) % 60]
			if cmd_up[t]:
				cmd += "（已回到戰場）"
		parts.append("%s：潰散 %d 次、重新集結 %d 次、逃離 %d 人、%s" % [BattleSetup.SIDE_NAMES[t], stat_routs[t], stat_rallies[t], fled_total(t), cmd])
	return "士氣　" + "　".join(parts)
