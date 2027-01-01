class_name BattleWeaponSets
extends RefCounted
## 一個人帶好幾種武器、依戰況自己換（2026-12-24，鴻翼背嵬；Leo：遠用弩、逼近換長戟、貼身或城牆上換刀盾；騎兵先射幾箭再衝鋒）。
## 場上有這種兵種時才建立（BattleManager.weapon_sets，沒有就是 null，戰鬥結果跟以前逐值相同）。
##
## 兵種資料：kit 的 "ranged"（弓弩）與 "close"（貼身武器＋盾）。TroopTree 每種拿法各生成一個配置，配置的 ws_role 是這個配置的角色，
## ws_main／ws_bow／ws_close 是同一個人其他拿法的編號。換武器 = 換 lo（步兵拿弩時 utype 也換成弓兵），
## 所以射箭、出手、受傷都照 C++ 原本的規則，C++ 不用改，--sim=check 照樣可比對。小隊的兵種不變（步兵隊、騎兵隊）。
##
## 步兵（小隊照步兵隊指揮、站前排）：
##   主武器 → 弩    附近沒有敵人、有敵隊進到射程、還有箭。攻城時只有守方會射，攻方只有下馬的騎兵會射（見下）
##   弩 → 主武器    步行的敵人進到 STOW_FOOT、騎兵進到 STOW_CAV；箭射完；潰散
##   主武器 → 刀盾  身邊 CROWD_R 內擠了 CROWD_N 個以上步行的敵人；攻城時在雲梯上，或在城牆上有敵人靠近
##   刀盾 → 主武器  身邊 CLEAR_R 內沒有敵人
## 騎兵：
##   騎槍或刀 → 弓  附近（收弓距離再遠一點）沒有敵人、有敵隊進到射程、還有箭，離上次收弓超過 CAV_REST 秒
##   弓 → 騎槍      射了 CAV_VOLLEY 箭、步行的敵人進到 CAV_STOW、騎兵進到 CAV_STOW_CAV（留衝刺距離）、玩家的行進命令、射完
## 騎兵下馬、落馬後（kit 的 foot_ranged，2026-12-27 鐵岩騎士）：照步兵的規則先射再近戰；沒寫的落馬後只剩近戰武器，
## 自己下馬的照樣有弓弩（2026-12-28 Leo，ws_led）。攻城時（BattleManager._siege_archers_first）：
##   攻方  守在弓兵那一排射牆上的守軍，射完再收起來爬梯；改衝鋒就收弓
##   守方  站上牆頂射；在城內地面的等城門破了、守軍出城才射（之前隔著牆射不到）
## 遇到弓弩舉盾（kit 的 cover，馬上、步戰、攻守城都一樣）：
##   主武器 → 單手武器加盾  進到敵方弓弩隊的射程（COVER_RANGE）、附近沒有敵人；盾還沒破
##   單手武器加盾 → 主武器  敵人進到 COVER_FOOT（騎馬 COVER_CAV）、盾破了，或已經離開弓弩隊的射程
## 帶兩把近戰武器（kit 的 second，彭季楚的騎戟與大劍，馬上、步戰都一樣；2027-01-01 Leo）：
##   主武器 → 另一把  身邊 DUO_R 內有 DUO_N 個以上步行的敵人、沒有騎兵：大劍掃得寬、一次打得多
##   另一把 → 主武器  人變少了，或有騎兵靠近：戟比較長
## 換武器要 SWITCH 秒，這段時間不能出手。射掉的箭、弩上弦的進度、盾的耐久都記在這裡，換來換去不會補滿。
## 不用亂數。

const PERIOD := 0.2              # 每人多久判斷一次
const SWITCH := 0.6
const STOW_FOOT := 12.0
const STOW_CAV := 22.0
const BOW_MARGIN := 8.0          # 要比收弓距離再遠這麼多才重新拿出來（避免來回換）
const CROWD_R := 1.5
const CROWD_N := 2
const CROWD_T := 0.4
const WALL_R := 5.0
const CLEAR_R := 4.0
const CLEAR_T := 1.2
const CAV_VOLLEY := 4
const CAV_STOW := 22.0           # 步行的敵人
const CAV_STOW_CAV := 60.0       # 敵方騎兵在這個距離內就不射箭：停下來射會被對方先平舉騎槍撞上（試過 24、30、36 都慘輸）
const CAV_MARGIN := 4.0
const CAV_REST := 20.0
const COVER_RANGE := 50.0
const COVER_FOOT := 5.0
const COVER_CAV := 10.0          # 馬快，要早一點換回來
const COVER_MARGIN := 3.0
const DUO_R := 2.5
const DUO_N := 3
const DUO_CAV := 6.0
const DUO_BACK_T := 1.0
const COVER_T := 1.0            # 附近沒有敵人要連續這麼久才拿盾（人群裡一進一退不要一直換）

enum Role { NONE, MAIN, BOW, CLOSE }
const ROLE_IDS := {"main": Role.MAIN, "bow": Role.BOW, "close": Role.CLOSE}

var bm: BattleManager
var _role := PackedByteArray()        # 每個配置的角色
var _main := PackedInt32Array()
var _bow := PackedInt32Array()
var _close := PackedInt32Array()
var _volley := PackedInt32Array()     # 騎兵一次射幾支就收弓
var _led := PackedByteArray()         # 1 = 弓弩只有自己下馬的騎兵拿得到
var _cover := PackedByteArray()       # 1 = 遇到弓弩改拿盾的那一種（主武器與拿盾的配置都是 1）
var _duo := PackedByteArray()         # 1 = 帶兩把近戰武器，依身邊的敵人換
var _men := PackedInt32Array()        # 帶好幾種武器的士兵
var _foot_ut := {}                    # 步兵 → 原本的類型（守城的步兵是 SWORDSMAN），拿弩時暫時換成弓兵
var _seen := 0                        # 看過幾個士兵（援軍加進來時接著看）
var _next := {}                       # 士兵 → 下次判斷的時間
var _shots := {}                      # 士兵 → 已經射掉幾支
var _ready_at := {}                   # 士兵 → 弩、弓下一發好了的時間
var _drawn := {}                      # 士兵 → 拿著弓弩：這次拿出來時已經射掉幾支
var _rest := {}                       # 騎兵 → 什麼時候可以再拿弓
var _shield := {}                     # 士兵 → 背著的盾還剩多少耐久
var _hold := {}                       # 士兵 → 換貼身武器或換回來的條件連續成立了幾秒
# 統計 [藍, 紅]
var n_bow := PackedInt32Array([0, 0])
var n_main := PackedInt32Array([0, 0])
var n_close := PackedInt32Array([0, 0])


static func role_of(l: int) -> int:
	return ROLE_IDS.get(UnitDefs.get_def(l)["ws_role"], Role.NONE)


static func any(m: BattleManager) -> bool:
	for l in m.lo_spawn:
		if role_of(l) != Role.NONE:
			return true
	return false


func _init(m: BattleManager) -> void:
	bm = m
	for l in UnitDefs.count():
		var d := UnitDefs.get_def(l)
		_role.append(role_of(l))
		_main.append(int(d["ws_main"]))
		_bow.append(int(d["ws_bow"]))
		_close.append(int(d["ws_close"]))
		_cover.append(int(d["ws_cover"]))
		_duo.append(int(d["ws_duo"]))
		_led.append(int(d["ws_led"]))
		_volley.append(int(d["ws_volley"]) if int(d["ws_volley"]) > 0 else CAV_VOLLEY)


## 每步在移動之後呼叫（野戰、攻城戰都是）
func tick() -> void:
	while _seen < bm.count:
		if _role[bm.lo[_seen]] != Role.NONE:
			_men.append(_seen)
			_next[_seen] = bm.battle_time + PERIOD * float(_seen % 12) / 12.0
		_seen += 1
	for i in _men:
		if bm.battle_time < float(_next[i]) or bm.state[i] == BattleManager.State.DEAD:
			continue
		_next[i] = bm.battle_time + PERIOD
		var r := _role[bm.lo[i]]
		if r == Role.NONE:
			_drawn.erase(i)              # 落馬：只剩刀盾
			continue
		if r != Role.BOW and _drawn.has(i) and bm.utype[i] != BattleManager.UnitType.CAVALRY and not _foot_ut.has(i):
			_drawn.erase(i)              # 拿著弓弩時馬死了或下馬：剩下的箭還在身上
		if r != Role.BOW and _drawn.has(i):
			_shots[i] = _ammo(_bow[bm.lo[i]])      # 箭射完，戰鬥程式已經換成主武器
			_drawn.erase(i)
			_restore_ut(i)
		elif r == Role.BOW:
			if not _drawn.has(i):
				# 落馬又上馬：戰鬥程式換回落馬那一刻的配置，箭數不能重算
				_swap(i, _main[bm.lo[i]])
				continue
			_shots[i] = int(bm.engage_t[i])
		if bm.stun[i] > 0.0 or bm.atk_hit_at[i] > 0.0:
			continue
		if _cover[bm.lo[i]] == 1:
			_guard_or_strike(i, r)
		elif _duo[bm.lo[i]] == 1:
			_pick_melee(i, r)
		elif bm.utype[i] == BattleManager.UnitType.CAVALRY:
			_cavalry(i, r)
		else:
			_foot(i, r)


func _ammo(l: int) -> int:
	return int(UnitDefs.get_def(l)["ammo"]) if l >= 0 else 0


func _foot(i: int, r: int) -> void:
	var l := bm.lo[i]
	var s := bm.squad[i]
	var order := bm.squad_order[s]
	var siege := bm.siege != null
	var ladder := siege and bm.lvl[i] == 2
	var led := bm._led_horse.has(i)
	var att := siege and bm.team[i] == bm.siege_attacker
	if r == Role.BOW:
		if ladder or (att and order != BattleManager.Order.HOLD) or order == BattleManager.Order.ROUT or _enemy_near(i, STOW_FOOT, STOW_CAV):
			_put_away(i)
		return
	# 貼身武器
	if _close[l] >= 0 or r == Role.CLOSE:
		var want := ladder or (siege and bm.lvl[i] == 1 and _count_foot(i, WALL_R) > 0)
		if r == Role.MAIN:
			var crowd := _count_foot(i, CROWD_R) >= CROWD_N
			_hold[i] = float(_hold.get(i, 0.0)) + PERIOD if crowd else 0.0
			if want or float(_hold[i]) >= CROWD_T:
				_to_close(i)
				return
		else:
			_hold[i] = 0.0 if want or bm._enemy_within(i, CLEAR_R) else float(_hold.get(i, 0.0)) + PERIOD
			if float(_hold[i]) < CLEAR_T:
				return
			_from_close(i)
			return
	if order == BattleManager.Order.ROUT or ladder or (_led[l] == 1 and not led):
		return
	if att and not (led and order == BattleManager.Order.HOLD and bm.lvl[i] == 0):
		return
	if siege and led and not att and bm.lvl[i] == 0 and not bm.siege.gate_broken and not bm.sortie:
		return
	if _can_shoot(i) and not _enemy_near(i, STOW_FOOT + BOW_MARGIN, STOW_CAV + BOW_MARGIN):
		_take_bow(i)


func _cavalry(i: int, r: int) -> void:
	if bm.siege != null:
		if r == Role.BOW:
			_put_away(i)
		return
	var s := bm.squad[i]
	var order := bm.squad_order[s]
	# 玩家下的行進命令不停下來射；電腦指揮的騎兵繞側翼途中會先停下射一輪
	var moving := order == BattleManager.Order.ROUT or (order == BattleManager.Order.MOVE and bm._cav_task[s] == BattleManager.CavTask.NONE)
	if r == Role.BOW:
		if moving or int(_shots[i]) - int(_drawn[i]) >= _volley[bm.lo[i]] or _enemy_near(i, CAV_STOW, 0.0) or _cav_near(i, CAV_STOW_CAV):
			_rest[i] = bm.battle_time + CAV_REST
			_put_away(i)
		return
	if moving or bm.disengage_t[i] > 0.0 or bm.battle_time < float(_rest.get(i, 0.0)):
		return
	if _can_shoot(i) and not _cav_near(i, CAV_STOW_CAV + CAV_MARGIN) and not _enemy_near(i, CAV_STOW + BOW_MARGIN, 0.0):
		_take_bow(i)


## 遇到弓弩舉盾，近身換回主武器
func _guard_or_strike(i: int, r: int) -> void:
	var near := COVER_CAV if bm.utype[i] == BattleManager.UnitType.CAVALRY else COVER_FOOT
	if r == Role.MAIN:
		var sh := float(_shield.get(i, 1.0))      # 還沒拿出來過 = 好盾
		var clear := sh != 0.0 and not _enemy_near(i, near + COVER_MARGIN, near + COVER_MARGIN) and _under_fire(i)
		_hold[i] = float(_hold.get(i, 0.0)) + PERIOD if clear else 0.0
		if float(_hold[i]) >= COVER_T:
			_to_close(i)
	elif bm.shield_hp[i] == 0.0 or _enemy_near(i, near, near) or not _under_fire(i):
		_from_close(i)


## 帶兩把近戰武器：被步兵圍住拿另一把，其他時候拿主武器
func _pick_melee(i: int, r: int) -> void:
	if r == Role.MAIN and _close[bm.lo[i]] < 0:
		return                       # 正拿著騎槍衝鋒
	var n := _count_foot(i, DUO_R)
	var cav := _enemy_near(i, 0.0, DUO_CAV)
	if r == Role.MAIN:
		_hold[i] = float(_hold.get(i, 0.0)) + PERIOD if n >= DUO_N and not cav else 0.0
		if float(_hold[i]) >= CROWD_T:
			_to_close(i)
	else:
		_hold[i] = float(_hold.get(i, 0.0)) + PERIOD if cav or n < DUO_N - 1 else 0.0
		if float(_hold[i]) >= DUO_BACK_T:
			_from_close(i)


## 在哪一隊敵方弓弩（騎射也算）的射程裡
func _under_fire(i: int) -> bool:
	var p := bm.pos[i]
	for s in bm.squad_count:
		if bm.squad_team[s] != bm.team[i] and bm.squad_alive[s] > 0 \
				and (bm.squad_type[s] == BattleManager.UnitType.ARCHER or (bm._l_tags[bm.squad_lo[s]] & BattleManager.Tag.HORSE_ARCHER) != 0) \
				and Vector2(bm.squad_center[s].x - p.x, bm.squad_center[s].z - p.z).length() - bm.squad_spread[s] <= COVER_RANGE:
			return true
	return false


## 帶著弓弩而且還有箭
func has_arrows(i: int) -> bool:
	var b := _bow[bm.lo[i]]
	if b < 0:
		return false
	return (int(bm.engage_t[i]) if _drawn.has(i) else int(_shots.get(i, 0))) < _ammo(b)


## 還有箭、有敵隊（或玩家）在射程內
func _can_shoot(i: int) -> bool:
	var b := _bow[bm.lo[i]]
	if b < 0 or int(_shots.get(i, 0)) >= _ammo(b):
		return false
	var p := bm.pos[i]
	var rng := bm.archer_range_l(b, 0.0)
	for s in bm.squad_count:
		if bm.squad_team[s] != bm.team[i] and bm.squad_alive[s] > 0 \
				and Vector2(bm.squad_center[s].x - p.x, bm.squad_center[s].z - p.z).length() - bm.squad_spread[s] <= rng:
			return true
	var pl = bm.player
	return pl != null and pl.is_targetable() and pl.team != bm.team[i] and pl.global_position.distance_to(p) <= rng


## foot 公尺內有步行的敵人，或 cav 公尺內有騎兵（含玩家）。攻城時只算同一層的（牆下的敵人不算逼近）
func _enemy_near(i: int, foot: float, cav: float) -> bool:
	return _scan(i, foot, cav, true) > 0


## d 公尺內有沒有敵方騎兵隊（或騎馬的玩家）。距離遠，只看小隊中心減散開的範圍，不逐格找
func _cav_near(i: int, d: float) -> bool:
	var p := bm.pos[i]
	for s in bm.squad_count:
		if bm.squad_team[s] != bm.team[i] and bm.squad_alive[s] > 0 and bm.squad_type[s] == BattleManager.UnitType.CAVALRY \
				and Vector2(bm.squad_center[s].x - p.x, bm.squad_center[s].z - p.z).length() - bm.squad_spread[s] <= d:
			return true
	var pl = bm.player
	return pl != null and pl.is_targetable() and pl.team != bm.team[i] and pl.mounted and pl.global_position.distance_to(p) <= d


## r 公尺內有幾個步行的敵人
func _count_foot(i: int, r: float) -> int:
	return _scan(i, r, 0.0, false)


func _scan(i: int, foot: float, cav: float, first: bool) -> int:
	var p := bm.pos[i]
	var n := 0
	var pl = bm.player
	if pl != null and pl.is_targetable() and pl.team != bm.team[i] and absf(pl.global_position.y - p.y) < BattleManager.SIDEARM_SIEGE_DY \
			and pl.global_position.distance_to(p) <= (cav if pl.mounted else foot):
		n += 1
	var r := maxf(foot, cav)
	# 遠的先用小隊中心篩掉，附近沒有敵隊就不用逐格找
	var close := false
	for s in bm.squad_count:
		if bm.squad_team[s] != bm.team[i] and bm.squad_alive[s] > 0 \
				and Vector2(bm.squad_center[s].x - p.x, bm.squad_center[s].z - p.z).length() - bm.squad_spread[s] <= r + 2.0:
			close = true
			break
	if not close or (first and n > 0):
		return n
	var layered := bm.siege != null
	var rc := int(ceil(r / bm.cell_size))
	var cx := clampi(int((p.x - bm._grid_origin) / bm.cell_size), 0, bm._grid_w - 1)
	var cz := clampi(int((p.z - bm._grid_origin) / bm.cell_size), 0, bm._grid_w - 1)
	for gz in range(maxi(cz - rc, 0), mini(cz + rc + 1, bm._grid_w)):
		for gx in range(maxi(cx - rc, 0), mini(cx + rc + 1, bm._grid_w)):
			var j := bm._cell_head[gz * bm._grid_w + gx]
			while j != -1:
				if bm.team[j] != bm.team[i] and bm.state[j] != BattleManager.State.DEAD:
					var q := bm.pos[j]
					var lim := cav if bm.utype[j] == BattleManager.UnitType.CAVALRY else foot
					var dx := q.x - p.x
					var dz := q.z - p.z
					if dx * dx + dz * dz <= lim * lim and (not layered or absf(q.y - p.y) < BattleManager.SIDEARM_SIEGE_DY):
						n += 1
						if first:
							return n
				j = bm._cell_next[j]
	return n


func _take_bow(i: int) -> void:
	var wait := maxf(SWITCH, float(_ready_at.get(i, 0.0)) - bm.battle_time)
	_swap(i, _bow[bm.lo[i]])
	_drawn[i] = int(_shots.get(i, 0))
	bm.engage_t[i] = float(_drawn[i])
	bm.atk_cooldown[i] = wait
	if bm.utype[i] != BattleManager.UnitType.CAVALRY:
		_foot_ut[i] = bm.utype[i]
		bm.utype[i] = BattleManager.UnitType.ARCHER
	n_bow[bm.team[i]] += 1


## 拿著弓弩步戰的騎兵要上馬：先收起來（上馬只認步兵）
func stow(i: int) -> void:
	if _drawn.has(i) and _foot_ut.has(i):
		_put_away(i)


func _put_away(i: int) -> void:
	_ready_at[i] = bm.battle_time + maxf(bm.atk_cooldown[i], 0.0)
	_swap(i, _main[bm.lo[i]])


func _to_close(i: int) -> void:
	var c := _close[bm.lo[i]]
	var sh := float(_shield.get(i, bm._l_shield_hp[c] if bm._shields_on else -1.0))
	if sh == 0.0 and bm._l_broken[c] >= 0:
		c = bm._l_broken[c]
	_swap(i, c)
	bm.shield_hp[i] = sh
	n_close[bm.team[i]] += 1


func _from_close(i: int) -> void:
	_shield[i] = bm.shield_hp[i]
	_swap(i, _main[bm.lo[i]])
	bm.shield_hp[i] = 0.0 if bm._shields_on else -1.0
	bm.guard[i] = Vector3.ZERO


func _swap(i: int, l: int) -> void:
	if _role[bm.lo[i]] == Role.BOW:
		_drawn.erase(i)
		bm.engage_t[i] = 0.0
		_restore_ut(i)
	if _role[l] == Role.MAIN:
		n_main[bm.team[i]] += 1
	bm.lo[i] = l
	bm.alt_t[i] = 0.0
	_hold[i] = 0.0
	bm.atk_cooldown[i] = SWITCH
	bm.atk_anim[i] = 0.0
	bm._dismounted_dirty = true          # 畫面重新分配士兵圖集


func _restore_ut(i: int) -> void:
	if _foot_ut.has(i):
		bm.utype[i] = _foot_ut[i]
		_foot_ut.erase(i)


func metrics() -> Dictionary:
	return {"bow": n_bow, "main": n_main, "close": n_close}


func summary_line(t: int) -> String:
	return Lang.t("拿弓弩 {0} 次、換回長兵器 {1} 次、拔刀舉盾 {2} 次", [n_bow[t], n_main[t], n_close[t]])
