class_name TownModules
extends RefCounted
## 可以拼的模組：一個模組 = 一組建築、道具、地面、圍籬、居民與地點名稱。配方檔（recipes/*.gd）的 mods 用名稱叫它們。
## 模組只往 TownCompose 的格局裡加現成零件，不碰網格；各國外觀由 TownStyle 決定，所以同一份配方換國家就換一套外型。
##
## 自己的座標：x 往右、y 往前（公尺，配方轉 0 度時前面 = 南）。
##   建築類（row、house、shop、lord、keep、barracks、stable、smithy、barn、farmstead）原點 = 門口那條線的正中間，房子往後長
##   空地類（market、training、supply、field、pen、green、pond、orchard、camp）原點 = 空地正中央

const FACE := Vector2(0, 1)


static func add(c: TownCompose, id: String, o: Dictionary) -> void:
	Callable(TownModules, id).call(c, o)


static func has(id: String) -> bool:
	return id in ["row", "house", "shop", "lord", "keep", "barracks", "stable", "smithy", "barn", "farmstead", "market", "training", "supply", "field", "pen", "green", "pond", "orchard",
		"tower", "bridge", "crag", "dock", "mill", "part"]


# ---------------------------------------------------------------------------
# 建築
# ---------------------------------------------------------------------------
## 一棟房子：v 第幾種外型（不寫 = 隨機）、farm 用農舍、opt 另外蓋掉的零件選項
static func house(c: TownCompose, o: Dictionary) -> void:
	var list: Array = c.st("farms" if o.get("farm", c.kind == "村莊") else "houses")
	var e: Array = list[int(o.get("v", c.rng.randi())) % list.size()]
	_building(c, e, o.get("x", 0.0), o.get("opt", {}))


## 門口在 (x, 0) 的一棟房子；回傳寬度
static func _building(c: TownCompose, e: Array, x: float, more := {}, setback := 0.0) -> float:
	var p: Dictionary = (e[1] as Dictionary).duplicate()
	p.merge(more, true)
	c.part(e[0], x, -float(p["d"]) * 0.5 - setback, 0, p)
	c.foot(e[0], x, -float(p["d"]) * 0.5 - setback, p["w"], p["d"])
	return p["w"]


## 沿街一排房子：ln 街長；shops 店招牌清單（排在最前面；"left"／"right" 決定從哪頭開始）、gap 房子間距
static func row(c: TownCompose, o: Dictionary) -> void:
	var ln: float = o["ln"]
	var gap: float = o.get("gap", 1.4)
	var farm: bool = o.get("farm", c.kind == "村莊")
	var pool: Array = c.st("farms" if farm else "houses")
	var pick: Array = []
	var used := 0.0
	for s: String in o.get("shops", []):
		var e: Array = c.st("shops")
		var p: Dictionary = (e[1] as Dictionary).duplicate()
		p["shop"] = s
		pick.append([e[0], p])
		used += _slot(c, pick[-1]) + gap
	var i := c.rng.randi() % pool.size()
	var miss := 0
	while miss < pool.size():
		var e: Array = pool[i % pool.size()]
		i += 1
		if float(e[1]["d"]) > float(o.get("deep", 99.0)) or used + _slot(c, e) > ln + 0.01:
			miss += 1
			continue
		miss = 0
		pick.append(e)
		used += _slot(c, e) + gap
	if pick.is_empty():
		push_error("%s：row 長 %.1f 放不下任何房子" % [c.id, ln])
		return
	if o.get("from", "left") == "right":
		pick.reverse()
	var spare := (ln - (used - gap)) / pick.size()
	var x := -ln * 0.5
	for e: Array in pick:
		var w := _slot(c, e)
		x += spare * 0.5
		var cx := x + w * 0.5
		_building(c, e, cx, {}, _front(e))
		if (e[1] as Dictionary).has("shop"):
			c.place(TownStyle.SHOP_NAMES[e[1]["shop"]], cx + float((e[1] as Dictionary).get("door", 0.0) if (e[1] as Dictionary).get("door", 0.0) != null else 0.0), 2.0, "之後開放買賣")
			c.person("folk", [Vector2(cx + w * 0.32, 1.6)], Vector2(0, 1))
		elif c.rng.randf() < 0.45 and spare + gap > 2.2:
			c.part("clutter", x + w + (spare + gap) * 0.5 - spare * 0.5, -1.4, 0, {"n": 3})
		x += w + spare * 0.5 + gap


## 這棟佔街面多寬（B 國店面的廊柱比牆身寬 3 公尺）、門廊伸出多少
static func _slot(_c: TownCompose, e: Array) -> float:
	return float(e[1]["w"]) + (3.0 if e[0] == "shop" else 0.0)


static func _front(e: Array) -> float:
	return 2.4 if e[0] == "shop" else 0.3


## 單獨一間店：sign 招牌
static func shop(c: TownCompose, o: Dictionary) -> void:
	row(c, {"ln": o.get("ln", 14.0), "shops": [o["sign"]]})


## 領主大廳：後面靠牆、前面留廣場。opt 蓋掉零件選項
static func lord(c: TownCompose, o: Dictionary) -> void:
	_seat(c, c.st("hall"), o, "領主大廳")


## 城堡主堡（B 國是主殿、D 國是大長屋）
static func keep(c: TownCompose, o: Dictionary) -> void:
	_seat(c, c.st("keep"), o, {"b": "主殿", "d": "領主長屋"}.get(c.nation, "主堡"))


## e = [零件, 選項, 正面台階伸出多少]
static func _seat(c: TownCompose, e: Array, o: Dictionary, nm: String) -> void:
	var p: Dictionary = (e[1] as Dictionary).duplicate()
	p.merge(o.get("opt", {}), true)
	var out: float = e[2]
	c.part(e[0], 0, -out - float(p["d"]) * 0.5, 0, p)
	c.foot(e[0], 0, -out - float(p["d"]) * 0.5, float(p["w"]) + 1.5, float(p["d"]) + 1.5)
	c.place(nm, 0, 1.5, "室內之後再做")
	for s: float in [-1.0, 1.0]:
		c.person("guard", [Vector2(s * 3.6, 0.8)], FACE)
		c.part(c.flag(), s * minf(float(p["w"]) * 0.42, 8.0), 0.6, 0, {"h": 7.0})


static func barracks(c: TownCompose, o: Dictionary) -> void:
	var e: Array = c.st("barracks")
	var w := _building(c, e, 0.0, o.get("opt", {}), 0.3)
	c.place("兵營", 0, 2.0, "室內之後再做")
	c.part("rack", -w * 0.5 + 2.6, 1.2, 0, {"w": 2.6})
	c.part("table", w * 0.5 - 3.0, 2.2, 10, {})
	c.person("guard", [Vector2(1.6, 1.8)], FACE)


## 馬廄：stalls 隔間；馬綁在裡面
static func stable(c: TownCompose, o: Dictionary) -> void:
	var n: int = o.get("stalls", 4)
	var p: Dictionary = (c.st("stable") as Dictionary).duplicate()
	p["stalls"] = n
	p["w"] = n * 3.2
	var w: float = p["w"]
	var d: float = p["d"]
	c.ground("straw", [Vector2(-w * 0.5 - 0.5, 2.5), Vector2(w * 0.5 + 0.5, 2.5), Vector2(w * 0.5 + 0.5, -d), Vector2(-w * 0.5 - 0.5, -d)], 0.8)
	c.part("stable", 0, -d * 0.5, 0, p)
	c.foot("stable", 0, -d * 0.5, w, d)
	c.part("trough", w * 0.5 + 1.8, 1.0, 90, {})
	c.part("haystack", -w * 0.5 - 2.4, -d * 0.4, 0, {"s": 0.8})
	for i in n:
		if i % 3 != 2:
			c.horse(-w * 0.5 + (i + 0.5) * w / n, -d * 0.45, 0)
	c.place("馬廄", 0, 2.5, "")


## 鐵匠鋪。E 國是鍛造廠房＋熔爐
static func smithy(c: TownCompose, _o: Dictionary) -> void:
	if c.nation == "e":
		c.part("workshop", -3.0, -3.0, 0, {"w": 10.0, "d": 5.4, "fires": 2, "stack": -0.4})
		c.foot("workshop", -3.0, -3.0, 10.0, 5.4)
		c.part("furnace", 6.4, -2.6, -20, {"w": 5.0, "d": 4.4, "s": 0.95})
		c.foot("furnace", 6.4, -2.6, 5.2, 4.6)
		c.part("coal", 6.0, 2.0, 0, {"s": 0.8, "ore": true})
		c.part("coal", -8.8, 1.4, 0, {"s": 0.7})
	else:
		var e: Array = c.st("shops")
		_building(c, e, -2.5, {"shop": "sword"}, _front(e))
		if c.nation == "d":
			c.part("shed", 6.6, -2.0, 0, {"fill": "forge"})
		else:
			c.part("forge", 6.4, -1.6, 0, {})
		c.part("woodpile", 6.6, -5.2, 0, {})
	c.part("rack", -5.0, 1.6, 0, {"w": 2.6})
	c.place("鍛造場" if c.nation == "e" else "武器店", 0, 2.4, "之後開放買賣")
	c.person("folk", [Vector2(4.2, 1.6)], Vector2(1, -0.6))


static func barn(c: TownCompose, o: Dictionary) -> void:
	var e: Array = c.st("barn")
	if c.nation == "d":
		_building(c, e, -3.0)
		_building(c, e, 3.0)
	else:
		_building(c, e, 0.0, o.get("opt", {}))
	c.part("cart", 7.6, 1.4, 60, {})
	c.part("bales", -7.6, 0.6, 20, {})
	c.place("穀倉", 0, 2.6, "")


## 一戶農家：農舍、籬笆菜園、柴堆、幾隻雞。garden 菜園在哪一側（−1 左、1 右）
static func farmstead(c: TownCompose, o: Dictionary) -> void:
	house(c, {"farm": true, "v": o.get("v", c.rng.randi())})
	var s: float = o.get("garden", 1.0)
	var x := s * 11.5
	_plot(c, x, -3.6, 9.0, 6.6, c.rng.randi() % 2 if not c.snow else -1)
	c.fence(c.st("fence") if c.nation != "b" else "wattle", [Vector2(x - s * 4.9, 0.2), Vector2(x + s * 4.9, 0.2), Vector2(x + s * 4.9, -7.4), Vector2(x - s * 4.9, -7.4)])
	c.foot("菜園", x, -3.6, 9.8, 7.6)
	c.part("woodpile", -s * 7.2, -2.6, 90, {})
	for i in 3:
		c.part("animal", -s * (3.0 + i * 1.3), 1.8 + i % 2, 70 * i, {"kind": "chicken"})
	c.person("folk", [Vector2(s * 2.4, 2.2)], FACE)


# ---------------------------------------------------------------------------
# 空地
# ---------------------------------------------------------------------------
## 市集廣場：w × d；mid 中央放什麼："well" 水井、"fire" 營火（雪國預設）、"none"；stalls 攤位數
static func market(c: TownCompose, o: Dictionary) -> void:
	var w: float = o.get("w", 24.0)
	var d: float = o.get("d", 18.0)
	var hw := w * 0.5
	var hd := d * 0.5
	c.ground("dirt" if c.st("street") == "dirt" else "pave", [Vector2(-hw, -hd), Vector2(hw, -hd), Vector2(hw, hd), Vector2(-hw, hd)])
	var mid: String = o.get("mid", "fire" if c.snow else "well")
	if mid == "well":
		c.part("well", 0, 0, 0, {})
		c.place("水井", 0, 3.2, "")
	elif mid == "fire":
		c.part("bonfire", 0, 0, 0, {})
		c.part("bench", 2.4, 2.6, -140, {})
		c.part("bench", -3.3, 0.6, 100, {})
		c.place("營火", 0, 4.2, "")
	var n: int = o.get("stalls", 6)
	var side := 0
	for i in n:
		# 左右兩排，面向中央
		var s := -1.0 if side % 2 == 0 else 1.0
		var rows := ceili(n * 0.5)
		var y := (i / 2 + 0.5 - rows * 0.5) * minf(5.2, d / rows)
		c.part("stall", s * (hw - 2.6), y, -90.0 * s, {"w": 3.8, "c": i % 4})
		c.person("folk", [Vector2(s * (hw - 5.0), y + 0.4)], Vector2(s, 0))
		side += 1
	c.part("clutter", -hw + 2.0, hd - 1.4, 0, {"n": 5})
	c.part("clutter", hw - 2.0, -hd + 1.4, 0, {"n": 4})
	c.part("cart", hw - 7.2, -hd + 1.6, 12, {"load": "crate"})
	c.place("市集", -hw + 5.4, 0, "之後開放買賣")
	c.person("folk", [Vector2(-3.4, 3.4), Vector2(3.4, 3.8), Vector2(3.8, -3.4), Vector2(-3.4, -3.8)])


## 訓練場
static func training(c: TownCompose, o: Dictionary) -> void:
	var w: float = o.get("w", 16.0)
	var d: float = o.get("d", 11.0)
	var hw := w * 0.5
	var hd := d * 0.5
	c.ground("straw", [Vector2(-hw, -hd), Vector2(hw, -hd), Vector2(hw, hd), Vector2(-hw, hd)], 0.9)
	for i in 4:
		c.part("dummy", -hw + 2.4 + (i % 2) * 2.6, -hd + 2.6 + (i / 2) * 3.4, i * 20 - 20, {})
	for i in 3:
		c.part("target", hw - 1.0, -hd + 2.0 + i * 2.5, -90, {})
	c.part("rack", -hw + 3.0, hd - 0.8, 180, {"w": 2.8})
	c.part("rack", 1.0, -hd + 0.6, 0, {"w": 2.8})
	if not o.get("open", false):
		c.fence("rail", [Vector2(-hw + 5.5, hd), Vector2(hw, hd), Vector2(hw, hd - 2.0)])
		c.fence("rail", [Vector2(-hw, -hd + 1.0), Vector2(-hw, hd - 2.0)])
	c.person("swordsman", [Vector2(-hw + 2.4, -hd + 4.1)], Vector2(0, -1))
	c.person("swordsman", [Vector2(-hw + 5.0, hd - 2.6)], Vector2(0, -1))
	c.person("archer", [Vector2(1.0, -hd + 2.2)], Vector2(1, 0))
	c.person("archer", [Vector2(1.0, -hd + 4.8)], Vector2(1, 0))
	c.place("訓練場", 0, 1.0, "")


## 補給場：推車、木箱、柴堆
static func supply(c: TownCompose, _o: Dictionary) -> void:
	c.part("cart", -3.0, -1.2, 70, {"load": "crate"})
	c.part("cart", 2.6, 1.6, 15, {})
	c.part("clutter", 0.2, -2.6, 0, {"n": 6})
	c.part("clutter", 4.4, -1.6, 40, {"n": 5})
	c.part("woodpile", -4.6, 2.2, 0, {})
	c.place("補給場", 0, 0.4, "")


## 田：w × d；crop 0 菜、1 麥、2 豆架（B 國 paddy = true 是水田）；雪國只有積雪的犁溝
static func field(c: TownCompose, o: Dictionary) -> void:
	var w: float = o.get("w", 16.0)
	var d: float = o.get("d", 9.0)
	if o.get("paddy", false):
		c.part("paddy", 0, 0, 0, {"w": w, "d": d})
	else:
		_plot(c, 0, 0, w, d, -1 if c.snow else int(o.get("crop", c.rng.randi() % 2)))
	c.foot("田", 0, 0, w, d)


static func _plot(c: TownCompose, x: float, y: float, w: float, d: float, crop: int) -> void:
	c.ground("soil", [Vector2(x - w * 0.5, y - d * 0.5), Vector2(x + w * 0.5, y - d * 0.5), Vector2(x + w * 0.5, y + d * 0.5), Vector2(x - w * 0.5, y + d * 0.5)])
	if crop >= 0:
		c.part("field", x, y, 0, {"w": w - 1.0, "d": d - 1.0, "crop": crop})


## 牲畜圍欄：kinds 養什麼；門開在前面
static func pen(c: TownCompose, o: Dictionary) -> void:
	var w: float = o.get("w", 13.0)
	var d: float = o.get("d", 9.0)
	var hw := w * 0.5
	var hd := d * 0.5
	c.ground("dirt", [Vector2(-hw, -hd), Vector2(hw, -hd), Vector2(hw, hd), Vector2(-hw, hd)], 0.7)
	c.fence("rail", [Vector2(-1.6, hd), Vector2(-hw, hd), Vector2(-hw, -hd), Vector2(hw, -hd), Vector2(hw, hd), Vector2(1.6, hd)])
	var ks: Array = o.get("kinds", ["sheep", "sheep", "goat", "pig"])
	if c.snow:
		for i in 3:
			c.horse(-hw + 3.0 + i * (w - 6.0) / 2.0, -1.0 + i % 2 * 2.0, i * 70, "reindeer")
	else:
		for i in ks.size():
			c.part("animal", -hw + 2.0 + i * (w - 4.0) / maxf(ks.size() - 1, 1), -hd + 2.4 + (i % 2) * (d - 5.4), i * 65, {"kind": ks[i]})
	c.part("trough", 0, -hd + 1.2, 0, {})
	c.foot("圍欄", 0, 0, w, d)
	c.place("牲畜圍欄", 0, hd + 1.6, "")


## 村中綠地：水井、長桌、一棵大樹
static func green(c: TownCompose, _o: Dictionary) -> void:
	c.part("well", 0, 0, 0, {})
	c.part("table", 4.4, 1.6, 20, {})
	c.part("trough", -3.6, 1.6, 30, {})
	c.tree(-4.4, -3.4, 1.2)
	c.place("水井", 0, 3.4, "")
	c.person("folk", [Vector2(1.6, 2.4)], Vector2(-0.5, -1))
	c.person("folk", [Vector2(4.4, 3.0)], Vector2(0, -1))


## 池塘（只有雪國有結冰的）
static func pond(c: TownCompose, o: Dictionary) -> void:
	c.part("pond", 0, 0, 0, {"rx": o.get("rx", 9.0), "rz": o.get("rz", 6.0)})
	c.place("冰池", 0, float(o.get("rz", 6.0)) + 1.6, "")


## 果園、小樹林：w × d，間隔 step
static func orchard(c: TownCompose, o: Dictionary) -> void:
	var w: float = o.get("w", 16.0)
	var d: float = o.get("d", 12.0)
	var step: float = o.get("step", 5.0)
	for i in int(w / step) + 1:
		for j in int(d / step) + 1:
			c.tree(-w * 0.5 + i * step + c.rng.randf_range(-0.6, 0.6), -d * 0.5 + j * step + c.rng.randf_range(-0.6, 0.6), c.rng.randf_range(0.6, 0.85))


# ---------------------------------------------------------------------------
# 單件
# ---------------------------------------------------------------------------
## 獨立的塔（內院高塔、瞭望塔）；alt = 該國的第二種塔
static func tower(c: TownCompose, o: Dictionary) -> void:
	var p: Dictionary = (c.st("tower2" if o.get("alt", false) else "tower") as Dictionary).duplicate()
	p.merge(o.get("opt", {}), true)
	c.part("tower", 0, 0, 0, p)
	c.foot("塔", 0, 0, float(p["r"]) * 2.0, float(p["r"]) * 2.0)
	if o.has("name"):
		c.place(o["name"], 0, float(p["r"]) + 2.0, "")


## 橋（沿 x）：ln 長、w 寬
static func bridge(c: TownCompose, o: Dictionary) -> void:
	c.part("bridge", 0, 0, 0, {"ln": o.get("ln", 11.0), "w": o.get("w", 4.6), "y": o.get("y", 0.02)})
	c.place(o.get("name", "橋"), 0, 0, "")


## 岩壁（沿 x 長 ln、高 h，正面朝前）。E 國用稜角岩柱，其他國用 D 國的圓岩
static func crag(c: TownCompose, o: Dictionary) -> void:
	c.part("crag" if c.nation == "e" else "cliff", 0, 0, 0, {"ln": o.get("ln", 16.0), "h": o.get("h", 7.0), "stakes": false, "w": o.get("ln", 16.0), "d": 2.4})
	c.foot("岩壁", 0, 0, o.get("ln", 16.0), 2.4)


static func dock(c: TownCompose, o: Dictionary) -> void:
	c.part("dock", 0, 0, 0, {"ln": o.get("ln", 7.0), "w": 2.8, "y": 0.0})
	c.part("boat", 3.2, 4.4, 10, {"y": -0.35})
	c.part("fishrack", -4.4, -2.2, 0, {})
	c.place("碼頭", 0, -1.2, "")


static func mill(c: TownCompose, _o: Dictionary) -> void:
	c.part("mill", 0, 0, 0, {"y": 0.0, "w": 5.0, "d": 5.0})
	c.foot("水車", 0, 0, 5.0, 5.0)
	c.place("水車小屋", 0, 4.4, "")


## 直接放一個零件：id 零件名、opt 選項
static func part(c: TownCompose, o: Dictionary) -> void:
	c.part(o["id"], 0, 0, 0, (o.get("opt", {}) as Dictionary).duplicate())
