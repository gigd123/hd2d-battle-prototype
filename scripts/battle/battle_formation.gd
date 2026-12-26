class_name BattleFormation
extends RefCounted
## 陣型完整性（戰術第 3 步，只在野戰）。全部在 GDScript 小隊層算，數值都在這裡調；
## C++ 只收到每個士兵一個「強度」數字（set_formation），乘在原本的盾牆／衝撞公式上。
##
## 每個小隊的完整度 0～1 由實際站位算出來，不看陣型名稱：
## - 鄰兵距離：每個隊員離最近兩個隊友的平均距離，和這個陣型「應有的間距」比。
##   擠在一起不扣分；拉開到應有間距的 GAP_OK 倍開始扣，GAP_BAD 倍以上算這個人脫離隊形。
## - 面向一致：隊員面向（水平單位向量）平均起來的長度。全隊朝同一邊 = 1，各看各的 → 接近 0。
## - 散開範圍：小隊中心到最遠隊員的距離，和理想陣型的同一個距離比（分成兩團、被衝散時會變大）。
## - 人數：活著少於 FULL_N 人時按比例打折（兩三個人排不成盾牆）。
## 完整度 = 鄰兵分數 × 散開分數 × (1 − FACE_WEIGHT + FACE_WEIGHT × 面向分數) × 人數分數
##
## 效果（強度 = 完整度從 STR_LO 到 STR_HI 線性對應到 0～1）：
## - 盾牆：擋箭、近戰擋下、擋衝撞的盾牆額外加成 × 強度。站好的盾牆和改版前一樣；被衝散、側面被打到轉身、剩沒幾人時加成變小。
##   （舉盾本身的效果不變，只有「盾牆多出來的那一份」會縮水。）
## - 楔形（騎兵）：衝撞傷害 +WEDGE_DMG × 強度、撞人後馬速保留 0.6 → WEDGE_KEEP（× 強度內插），排整齊衝進去才有。
## - 緊密（非騎兵小隊）：被騎兵衝撞時傷害 −TIGHT_CHARGE、擊退 −TIGHT_KNOCK、撞進來的馬速度多掉 TIGHT_SLOW（× 強度）。
##   玩家騎馬撞進去也一樣減傷減擊退（玩家的馬不會因撞人減速，這點沒動）。
## - 鬆散（非騎兵小隊）：被騎兵衝撞時傷害 +LOOSE_CHARGE、撞進來的馬速度少掉一些（LOOSE_FAST，比較容易衝穿）。
##   弓箭這一面不用另外加：箭是真的飛過去打到誰算誰，站得密自然被射中多（實測命中率 緊密 62%／橫隊 50%／鬆散 42%）。
##   士氣不受緊密／鬆散影響（Leo 2026-12-07 決定）。
## - 其他陣型：只算完整度、顯示在部隊面板，沒有效果。

const TICK := 0.25          # 每個小隊每 0.25 秒算一次（小隊依編號分散到各個物理步，不會集中在同一幀）
const GAP_OK := 1.4         # 離最近兩個隊友的平均距離 ≤ 應有間距 × 這個：這個人滿分
const GAP_BAD := 2.2        # ≥ 應有間距 × 這個：這個人 0 分（脫離隊形）
const SPREAD_OK := 1.5      # 散開範圍 ≤ 理想範圍 × 這個：滿分
const SPREAD_BAD := 3.0     # ≥ 理想範圍 × 這個：0 分
const SPREAD_SLACK := 1.0   # 理想範圍再加這麼多公尺（人少時理想範圍很小，不要太嚴）
const FACE_OK := 0.9        # 面向一致度 ≥ 這個：滿分（約 ±25° 內）
const FACE_BAD := 0.5       # ≤ 這個：0 分
const FACE_WEIGHT := 0.5    # 面向佔完整度的比重（面向全亂最多扣一半）
const FULL_N := 4           # 活著少於這麼多人，完整度 × 人數 / FULL_N
const STR_LO := 0.4         # 完整度 ≤ 這個：效果 0
const STR_HI := 0.8         # 完整度 ≥ 這個：效果全額
const WEDGE_DMG := 0.25     # 楔形：衝撞傷害最多 +25%
const WEDGE_KEEP := 0.75    # 楔形：撞人後馬速最多保留 75%（一般 60%）
const TIGHT_CHARGE := 0.5   # 緊密：被衝撞傷害最多 −50%
const TIGHT_KNOCK := 0.5    # 緊密：被衝撞擊退最多 −50%（後排頂著）
const TIGHT_SLOW := 0.4    # 緊密：騎兵撞人後保留的馬速再 ×(1 − 0.4)，一般 60% → 36%（陷進人堆）
const LOOSE_CHARGE := 0.2   # 鬆散：被衝撞傷害最多 +20%（沒人互相支撐）
const LOOSE_FAST := 0.25    # 鬆散：騎兵撞人後保留的馬速再 ×(1 + 0.25)，一般 60% → 75%（容易衝穿）

var bm: BattleManager
## 每個小隊的完整度（0～1）；部隊面板、測試用
var cohesion := PackedFloat32Array()
## 每個士兵的強度（傳給 C++，GDScript 參考版也讀這個）：盾牆步兵 = 盾牆強度、楔形騎兵 = 楔形強度、其他 0
var strength := PackedFloat32Array()
## 每個士兵的密集度（傳給 C++ set_density）：緊密小隊 = +強度、鬆散小隊 = −強度、其他 0（騎兵小隊一律 0）
var dense := PackedFloat32Array()
var _dirty := true
var _frame := 0
var _first := true
var _period := 15            # 每個小隊幾個物理步算一次（= TICK × 物理幀率）
# 統計（測試用）：盾牆小隊在近身交戰中、楔形小隊在高速衝鋒中的平均強度（每次更新取樣一次）
var stat_wall_sum := 0.0
var stat_wall_n := 0
var stat_wedge_sum := 0.0
var stat_wedge_n := 0
var _log := OS.get_cmdline_user_args().has("--form-log")   # 命令列加 --form-log：每 2 秒印出各小隊的完整度
## 緊密／鬆散的戰鬥效果開關（命令列 --no-density 關掉，和改版前逐值相同）
var density_on := not OS.get_cmdline_user_args().has("--no-density")
var _ideal_r := {}            # 理想散開範圍快取：key = 陣型 × 100 + 人數（以「間距」為單位）


func _init(p_bm: BattleManager) -> void:
	bm = p_bm
	_period = maxi(1, roundi(TICK * Engine.physics_ticks_per_second))


## 開戰（士兵都生成完）後呼叫
func start() -> void:
	cohesion.resize(bm.squad_count)
	cohesion.fill(1.0)
	strength.resize(bm.count)
	strength.fill(0.0)
	dense.resize(bm.count)
	dense.fill(0.0)
	_dirty = true
	_first = true


## 每個物理步呼叫（在小隊層之後、舉盾之前）
func tick() -> void:
	if bm._sq_head.size() < bm.squad_count:
		return
	if _first:
		# 第一步（小隊成員串列建好後）全部算一次
		_first = false
		for s in bm.squad_count:
			_update(s)
		return
	_frame += 1
	var k := _frame % _period
	for s in range(k, bm.squad_count, _period):
		_update(s)
	if _log and _frame % 120 == 0:
		_print_log()


## 強度有變過（C++ 要重新拿一份）
func take_dirty() -> bool:
	var d := _dirty
	_dirty = false
	return d


func _update(s: int) -> void:
	var c := 0.0
	if bm.squad_alive[s] > 0:
		c = _measure(s)
	cohesion[s] = c
	var form := bm.squad_form[s]
	var str_v := 0.0
	var is_wall := form == BattleManager.Form.SHIELDWALL and bm.can_shieldwall(s)
	var is_wedge := form == BattleManager.Form.WEDGE and bm.squad_type[s] == BattleManager.UnitType.CAVALRY
	if is_wall or is_wedge:
		str_v = clampf((c - STR_LO) / (STR_HI - STR_LO), 0.0, 1.0)
		_sample(s, is_wedge, str_v)
	var den := 0.0
	if density_on and bm.squad_type[s] != BattleManager.UnitType.CAVALRY \
			and (form == BattleManager.Form.TIGHT or form == BattleManager.Form.LOOSE):
		den = clampf((c - STR_LO) / (STR_HI - STR_LO), 0.0, 1.0)
		if form == BattleManager.Form.LOOSE:
			den = -den
	var j := bm._sq_head[s]
	while j != -1:
		if strength[j] != str_v:
			strength[j] = str_v
			_dirty = true
		if dense[j] != den:
			dense[j] = den
			_dirty = true
		j = bm._sq_next[j]


## 小隊完整度（0～1），只看活著的隊員實際站位與面向
func _measure(s: int) -> float:
	var pts := PackedVector2Array()
	var fx := 0.0
	var fz := 0.0
	var j := bm._sq_head[s]
	while j != -1:
		var p := bm.pos[j]
		pts.append(Vector2(p.x, p.z))
		var f := bm.facing[j]
		var fl := Vector2(f.x, f.z).length()
		if fl > 0.001:
			fx += f.x / fl
			fz += f.z / fl
		j = bm._sq_next[j]
	var n := pts.size()
	if n <= 1:
		return 0.0
	var sp: float = BattleManager.U_SPACING[bm.squad_type[s]] * _spacing_mult(bm.squad_form[s])
	# 鄰兵距離：每個人離最近兩個隊友的平均距離（只剩 2 人時就是彼此的距離）
	var nsum := 0.0
	var cx := 0.0
	var cz := 0.0
	for a in n:
		var d1 := INF
		var d2 := INF
		var pa := pts[a]
		cx += pa.x
		cz += pa.y
		for b in n:
			if b == a:
				continue
			var d := pa.distance_squared_to(pts[b])
			if d < d1:
				d2 = d1
				d1 = d
			elif d < d2:
				d2 = d
		var gap := sqrt(d1) if d2 == INF else (sqrt(d1) + sqrt(d2)) * 0.5
		nsum += clampf((GAP_BAD - gap / sp) / (GAP_BAD - GAP_OK), 0.0, 1.0)
	var near_score := nsum / n
	# 散開範圍
	var ctr := Vector2(cx / n, cz / n)
	var far := 0.0
	for a in n:
		far = maxf(far, pts[a].distance_squared_to(ctr))
	var ideal := _ideal_radius(s, n) + SPREAD_SLACK
	var spread_score := clampf((SPREAD_BAD - sqrt(far) / ideal) / (SPREAD_BAD - SPREAD_OK), 0.0, 1.0)
	# 面向一致
	var align := Vector2(fx, fz).length() / n
	var face_score := clampf((align - FACE_BAD) / (FACE_OK - FACE_BAD), 0.0, 1.0)
	var size_score := minf(float(n) / FULL_N, 1.0)
	return near_score * spread_score * (1.0 - FACE_WEIGHT + FACE_WEIGHT * face_score) * size_score


## 陣型應有的鄰兵間距倍率（× 兵種間距），和 BattleManager.slot_position 對應
static func _spacing_mult(form: int) -> float:
	match form:
		BattleManager.Form.TIGHT:
			return 0.72
		BattleManager.Form.LOOSE:
			return 1.9
		BattleManager.Form.SHIELDWALL:
			return BattleManager.SW_SPACING
		BattleManager.Form.WEDGE:
			return 1.15        # 楔形相鄰兩排斜對角約 1.15 倍間距
	return 1.0


## 理想陣型（前 n 個槽位）中心到最遠槽位的距離（公尺）
func _ideal_radius(s: int, n: int) -> float:
	var form := bm.squad_form[s]
	var key := form * 100 + n
	if not _ideal_r.has(key):
		var offs := PackedVector2Array()
		var c := Vector2.ZERO
		for k in n:
			var o := _slot_offset(form, k)
			offs.append(o)
			c += o
		c /= n
		var r := 0.0
		for o in offs:
			r = maxf(r, o.distance_to(c))
		_ideal_r[key] = r
	return _ideal_r[key] * BattleManager.U_SPACING[bm.squad_type[s]]


## 槽位相對位置（以間距為單位，x 往右、y 往後），和 BattleManager.slot_position 相同
static func _slot_offset(form: int, k: int) -> Vector2:
	if form == BattleManager.Form.WEDGE:
		var row := int(floor((sqrt(8.0 * k + 1.0) - 1.0) * 0.5))
		var idx := k - row * (row + 1) / 2
		return Vector2((idx - row * 0.5) * 1.15, row)
	var m := _spacing_mult(form)
	return Vector2(((k % 5) - 2) * m, (k / 5) * m)


## 部隊面板：選取的小隊平均完整度（0～1），沒有小隊回傳 -1
func team_summary(sel: Array[int]) -> float:
	var sum := 0.0
	var n := 0
	for s in sel:
		if bm.squad_alive[s] > 0:
			sum += cohesion[s]
			n += 1
	return sum / n if n > 0 else -1.0


## 測試統計：盾牆有隊員在近身交戰、楔形平均速度超過衝撞門檻時，記一次當下強度
func _sample(s: int, wedge: bool, str_v: float) -> void:
	var j := bm._sq_head[s]
	var hit := false
	var spd := 0.0
	var n := 0
	while j != -1:
		if bm.state[j] == BattleManager.State.ENGAGE:
			hit = true
		spd += Vector2(bm.vel[j].x, bm.vel[j].z).length()
		n += 1
		j = bm._sq_next[j]
	if wedge:
		if n > 0 and spd / n > BattleManager.CAV_CHARGE_SPEED:
			stat_wedge_sum += str_v
			stat_wedge_n += 1
	elif hit:
		stat_wall_sum += str_v
		stat_wall_n += 1


## 結算／測試用一行文字
func summary_line() -> String:
	var parts: Array[String] = []
	if stat_wall_n > 0:
		parts.append(Lang.t("盾牆交戰中平均強度 {0}%", [roundi(stat_wall_sum / stat_wall_n * 100.0)]))
	if stat_wedge_n > 0:
		parts.append(Lang.t("楔形衝鋒中平均強度 {0}%", [roundi(stat_wedge_sum / stat_wedge_n * 100.0)]))
	return "　".join(parts)


func _print_log() -> void:
	var parts: Array[String] = []
	for s in bm.squad_count:
		if bm.squad_alive[s] <= 0:
			continue
		parts.append("%s%d%s%s %.2f" % ["藍" if bm.squad_team[s] == 0 else "紅", s, BattleManager.FORM_NAMES[bm.squad_form[s]],
			bm.order_name(bm.squad_order[s]), cohesion[s]])
	print("[form] t=%.1f " % bm.battle_time, "　".join(parts))


## 緊密／鬆散對騎兵衝撞的倍率（GDScript 參考版用；C++ 同一套算式）。d = 被撞的人的密集度（+緊密／−鬆散）
## 回傳 [傷害倍率, 擊退倍率, 撞人後馬速倍率]（用 64 位元，和 C++ 的 double 逐值相同）
static func density_mults(d: float) -> PackedFloat64Array:
	if d > 0.0:
		return PackedFloat64Array([1.0 - TIGHT_CHARGE * d, 1.0 - TIGHT_KNOCK * d, 1.0 - TIGHT_SLOW * d])
	if d < 0.0:
		return PackedFloat64Array([1.0 - LOOSE_CHARGE * d, 1.0, 1.0 - LOOSE_FAST * d])
	return PackedFloat64Array([1.0, 1.0, 1.0])


static func density_consts() -> PackedFloat64Array:
	return PackedFloat64Array([TIGHT_CHARGE, TIGHT_KNOCK, TIGHT_SLOW, LOOSE_CHARGE, LOOSE_FAST])
