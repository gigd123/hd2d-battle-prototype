class_name BattleDeploy
extends RefCounted
## 野戰開戰站位（2026-12-27 Leo）：依裝備把小隊分成幾種角色，排成固定的基本陣型，再依對方的兵種比例微調。
## 只看對方「有哪些兵、各多少」，不看對方怎麼站，所以雙方可以同時算。玩家的軍隊開場、下集結命令時也用同一套。
##
## 基本陣型（從前到後）：盾兵與長槍兵 → 破陣兵（陌刀、雙手武器、突擊兵）→ 弓弩兵 → 預備隊（約一成最高階步兵）；騎兵在兩翼或全放一側。
## 同一排由中間往兩邊放，階級高、人數滿的先放，跟兵種清單的順序無關。
## 位置都是自己的方向：x 往右、y 往後（公尺），轉成世界座標由呼叫的人做。

enum Mode { OLD, BASIC, FULL }          # 舊站位（照清單由左排到右）、只有基本陣型、基本＋依對手微調
enum Role { SHIELD, SPEAR, BREAKER, ARCHER, CAVALRY, RESERVE }

const COLS := 6                 # 步兵一排最多幾隊
const COLS_WIDE := 8            # 對方弓弩多：盾兵排寬（騎兵也優先繞去打弓兵，見 BattleManager._ai_cavalry；
                                # 試過集中一翼去衝，60 場只贏 12，分兩翼贏 27，所以照樣分兩翼）
const RESERVE_SHARE := 0.1      # 預備隊佔全軍（最高階步兵，湊到這個人數為止）
const RESERVE_MAX_INF := 0.34   # 預備隊最多佔步兵的這個比例
const SMALL := 6                # 不到這麼多人的隊算零頭
const WING_ROW := 4             # 騎兵一翼一排最多幾隊
const WING_DEPTH := 8.0
## 對方這種兵佔全軍多少以上才算「多」
const FOE_CAV := 0.30
const FOE_ARCHER := 0.33
const FOE_HEAVY := 0.20         # 重步兵：盔甲減傷 ≥ HEAVY_ARMOR 的步兵
const FOE_SPEAR := 0.20
const HEAVY_ARMOR := 0.45

var mode := Mode.OLD
var one_wing := false           # 騎兵全放一側
var side := 1.0                 # 放一側時放哪邊（自己的右邊 = 1）：每場隨機，不讓對手猜到
var foe_cav := false
var foe_archer := false
var foe_heavy := false
var foe_spear := false


## foe：對方每一列 [配置, 人數]
func setup(p_mode: int, p_one: bool, seed_value: int, foe: Array) -> void:
	mode = p_mode as Mode
	one_wing = p_one
	var r := RandomNumberGenerator.new()
	r.seed = seed_value
	side = 1.0 if r.randf() < 0.5 else -1.0
	if mode != Mode.FULL:
		return
	var sum := 0.0
	var cav := 0.0
	var arc := 0.0
	var heavy := 0.0
	var spear := 0.0
	for g in foe:
		var n := float(g[1])
		var d := UnitDefs.get_def(int(g[0]))
		sum += n
		match int(d["unit"]):
			2:
				cav += n
			1:
				arc += n
			_:
				if float(_typical(d)["armor_reduce"]) >= HEAVY_ARMOR:
					heavy += n
				if role_of(int(g[0])) == Role.SPEAR:
					spear += n
	sum = maxf(sum, 1.0)
	foe_cav = cav / sum >= FOE_CAV
	foe_archer = arc / sum >= FOE_ARCHER
	foe_heavy = heavy / sum >= FOE_HEAVY
	foe_spear = spear / sum >= FOE_SPEAR


func note() -> String:
	var on := PackedStringArray()   # i18n:off 開發者紀錄
	if foe_cav: on.append("騎兵多")   # i18n:off
	if foe_archer: on.append("弓弩多")   # i18n:off
	if foe_heavy: on.append("重步兵多")   # i18n:off
	if foe_spear: on.append("長槍多")   # i18n:off
	return "站位 %s 騎兵%s 對方%s" % [Mode.keys()[mode], ("右" if side > 0 else "左") if one_wing else "兩翼", "、".join(on)]   # i18n:off


## 隨機配武器的兵種看比重最大的那一種
static func _typical(d: Dictionary) -> Dictionary:
	var mx: PackedInt32Array = d["mix"]
	return d if mx.is_empty() else UnitDefs.get_def(mx[0])


static func role_of(loadout: int) -> Role:
	var d := UnitDefs.get_def(loadout)
	match int(d["unit"]):
		1:
			return Role.ARCHER
		2:
			return Role.CAVALRY
	var w := _typical(d)
	var thrust := str(WeaponDefs.by_id(w["weapon_id"])["kind"]) == "thrust"
	if (d["tags"] as Array).has("assault") or (not bool(w["shield"]) and not thrust):
		return Role.BREAKER
	return Role.SPEAR if thrust else Role.SHIELD


## 挑預備隊：最高階的步兵小隊（領主本人不算）。items：每隊 {lo, n, role}，直接改 role
static func pick_reserve(items: Array) -> void:
	var total := 0
	var inf := 0
	var cand: Array = []
	for it in items:
		total += it["n"]
		if it["role"] <= Role.BREAKER:
			inf += it["n"]
			if not LordDefs.is_lord(UnitDefs.get_def(it["lo"])["id"]):
				cand.append(it)
	cand.sort_custom(_better)
	var got := 0
	for it in cand:
		if got >= roundi(total * RESERVE_SHARE) or got + it["n"] > inf * RESERVE_MAX_INF:
			break
		it["role"] = Role.RESERVE
		got += it["n"]


## 排序：滿編的隊（SMALL 人以上）先 → 階級高 → 人數多 → 原本的順序（零頭小隊不站中央）
static func _better(a: Dictionary, b: Dictionary) -> bool:
	if (int(a["n"]) >= SMALL) != (int(b["n"]) >= SMALL):
		return int(a["n"]) >= SMALL
	var ta := int(UnitDefs.get_def(a["lo"])["tier"])
	var tb := int(UnitDefs.get_def(b["lo"])["tier"])
	if ta != tb:
		return ta > tb
	if a["n"] != b["n"]:
		return a["n"] > b["n"]
	return a["i"] < b["i"]


## 排位置。items：每隊 {i 編號, lo 配置, n 人數, role}；回傳 {i: Vector2(右, 後)}
## col_w／row_d：步兵、弓兵一格的寬與深；cav_w：騎兵一格的寬
func layout(items: Array, col_w: float, row_d: float, cav_w: float) -> Dictionary:
	var by := {}
	for r in Role.values():
		by[r] = items.filter(func(it: Dictionary) -> bool: return it["role"] == r)
		by[r].sort_custom(_better)
	var out := {}
	var front: Array = by[Role.SHIELD] + by[Role.SPEAR]
	front.sort_custom(_better)
	var cols := COLS_WIDE if foe_archer else COLS
	if front.is_empty():
		front = by[Role.BREAKER]
		by[Role.BREAKER] = []
	# 第一排
	var n1 := mini(cols, front.size())
	var first: Array = front.slice(0, n1)
	var rest: Array = front.slice(n1)
	if foe_cav:
		# 長槍放最外側（左右最多各兩隊），中間留給盾兵
		var sp: Array = by[Role.SPEAR].slice(0, mini(4, n1))
		var mid: Array = front.filter(func(it: Dictionary) -> bool: return not sp.has(it))
		first = mid.slice(0, n1 - sp.size()) + sp      # 由中間往外放，長槍自然落在兩邊
		rest = front.filter(func(it: Dictionary) -> bool: return not first.has(it))
	_row(out, first, n1, 0.0, col_w)
	# 破陣兵站第二排；第一排放不下的盾兵、長槍兵補第二排的空位，再放不下往後排
	var depth := row_d if n1 > 0 else 0.0
	var br: Array = by[Role.BREAKER]
	var second: Array
	if foe_heavy or br.is_empty():
		second = br + rest             # 破陣兵集中中央
	else:
		second = rest + br if foe_cav else _spread(br, rest)      # 對方騎兵多：破陣兵（陌刀）往外；平常：交錯分散
	var width := n1 * col_w
	for k in range(0, second.size(), cols):
		var part := second.slice(k, k + cols)
		_row(out, part, part.size(), depth, col_w)
		width = maxf(width, part.size() * col_w)
		depth += row_d
	# 弓弩兵
	var arcs: Array = by[Role.ARCHER]
	if foe_heavy:
		arcs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:      # 破甲的弩放中央
			var pa := _pierce(a)
			var pb := _pierce(b)
			return pa > pb if pa != pb else _better(a, b))
	if not arcs.is_empty() and depth > 0.0:
		depth += 3.0
	for k in range(0, arcs.size(), COLS):
		var part := arcs.slice(k, k + COLS)
		_row(out, part, part.size(), depth, col_w)
		width = maxf(width, part.size() * col_w)
		depth += row_d
	# 預備隊
	var res: Array = by[Role.RESERVE]
	if not res.is_empty():
		if depth > 0.0:
			depth += 2.0
		_row(out, res, res.size(), depth, col_w)
	# 騎兵：近戰騎兵靠內、騎射與輕騎靠外；戰象最靠步兵
	var cav: Array = by[Role.CAVALRY]
	cav.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ra := _cav_rank(a)
		var rb := _cav_rank(b)
		return ra < rb if ra != rb else _better(a, b))
	if width <= 0.0:
		_row(out, cav, cav.size(), 0.0, cav_w)
		return out
	var gap := 1.5 + cav_w * 0.5
	for k in cav.size():
		var sd := side if one_wing else (1.0 if k % 2 == 0 else -1.0)
		var w := k if one_wing else k / 2
		out[cav[k]["i"]] = Vector2(sd * (width * 0.5 + gap + (w % WING_ROW) * cav_w), 2.0 + (w / WING_ROW) * WING_DEPTH)
	return out


static func _pierce(it: Dictionary) -> float:
	return float(_typical(UnitDefs.get_def(it["lo"]))["pierce"])


static func _cav_rank(it: Dictionary) -> int:
	var d := UnitDefs.get_def(it["lo"])
	if bool(TroopDefs.HORSES.get(d["horse"], {}).get("elephant", false)):
		return 0
	if str(WeaponDefs.by_id(d["weapon_id"])["kind"]) == "bow":
		return 3
	return 2 if (d["tags"] as Array).has("skirmish") else 1


## 兩組交錯（破陣兵平均分散在整排）
static func _spread(a: Array, b: Array) -> Array:
	var out: Array = []
	for k in maxi(a.size(), b.size()):
		if k < a.size():
			out.append(a[k])
		if k < b.size():
			out.append(b[k])
	return out


## 一排 n 格，list 由中間往兩邊放（同樣遠先右後左）
static func _row(out: Dictionary, list: Array, n: int, depth: float, col_w: float) -> void:
	for k in list.size():
		var off := 0.0
		if n % 2 == 1:
			off = ceilf(k * 0.5) * (1.0 if k % 2 == 1 else -1.0)
		else:
			off = (floorf(k * 0.5) + 0.5) * (1.0 if k % 2 == 0 else -1.0)
		out[list[k]["i"]] = Vector2(off * col_w, depth)
