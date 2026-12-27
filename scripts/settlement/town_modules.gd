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
		"tower", "bridge", "crag", "dock", "mill", "part",
		"office", "plaza", "windmill", "manor", "tents", "shipyard", "harbor", "fishery", "graveyard", "lumber", "hunters", "beacon", "mine", "armoury", "watch",
		"winery", "springs", "garden", "lighthouse", "waterfall"]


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


## 沿街一排房子：ln 街長；v 整排用第幾種房子；shops 店招牌清單（排在最前面；"left"／"right" 決定從哪頭開始）、gap 房子間距
static func row(c: TownCompose, o: Dictionary) -> void:
	var ln: float = o["ln"]
	var gap: float = o.get("gap", 1.4)
	var farm: bool = o.get("farm", c.kind == "村莊")
	var pool: Array = c.st("farms" if farm else "houses")
	if o.has("v"):
		pool = [pool[int(o["v"])]]            # 整排同一種房子（整齊的官街）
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
			var inn: bool = e[1]["shop"] == "mug"
			c.place(TownStyle.SHOP_NAMES[e[1]["shop"]], cx + float((e[1] as Dictionary).get("door", 0.0) if (e[1] as Dictionary).get("door", 0.0) != null else 0.0), 2.0, "" if inn else "之後開放買賣", "inn" if inn else "")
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
	_seat(c, c.st("hall"), o, o.get("name", "領主大廳"), "hall")


## 城堡主堡（B 國是主殿、D 國是大長屋）
static func keep(c: TownCompose, o: Dictionary) -> void:
	_seat(c, c.st("keep"), o, o["name"] if o.has("name") else {"b": "主殿", "d": "領主長屋"}.get(c.nation, "主堡"), "keep")


## e = [零件, 選項, 正面台階伸出多少]；door = 哪一種門（RoomLayouts.doors）；配方寫 "door": "" 就進不去（浴場之類）
static func _seat(c: TownCompose, e: Array, o: Dictionary, nm: String, door: String) -> void:
	var p: Dictionary = (e[1] as Dictionary).duplicate()
	p.merge(o.get("opt", {}), true)
	var out: float = e[2]
	c.part(e[0], 0, -out - float(p["d"]) * 0.5, 0, p)
	c.foot(e[0], 0, -out - float(p["d"]) * 0.5, float(p["w"]) + 1.5, float(p["d"]) + 1.5)
	c.place(nm, 0, 1.5, "", o.get("door", door))
	for s: float in [-1.0, 1.0]:
		c.person("guard", [Vector2(s * 4.2, 1.5)], FACE)
		c.part(c.flag(), s * minf(float(p["w"]) * 0.42, 8.0), 0.6, 0, {"h": 7.0})


static func barracks(c: TownCompose, o: Dictionary) -> void:
	var e: Array = c.st("barracks")
	var w := _building(c, e, 0.0, o.get("opt", {}), 0.3)
	c.place(o.get("name", "兵營"), 0, 2.0, "室內之後再做")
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
	c.place(o.get("name", "馬廄"), 0, 2.5, "")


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
	c.place(o.get("name", "穀倉"), 0, 2.6, "")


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
## 市集廣場：w × d；mid 中央放什麼："well" 水井、"fire" 營火（伊斯卡爾王國預設）、"none"；stalls 攤位數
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
	c.place(o.get("name", "訓練場"), 0, 1.0, "")


## 補給場：推車、木箱、柴堆
static func supply(c: TownCompose, _o: Dictionary) -> void:
	c.part("cart", -3.0, -1.2, 70, {"load": "crate"})
	c.part("cart", 2.6, 1.6, 15, {})
	c.part("clutter", 0.2, -2.6, 0, {"n": 6})
	c.part("clutter", 4.4, -1.6, 40, {"n": 5})
	c.part("woodpile", -4.6, 2.2, 0, {})
	c.place("補給場", 0, 0.4, "")


## 田：w × d；crop 0 菜、1 麥、2 豆架（B 國 paddy = true 是水田）；伊斯卡爾王國只有積雪的犁溝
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
		# n 頭馴鹿，排成兩列再隨機錯開
		var n: int = o.get("n", 3)
		var cols := ceili(n * 0.5)
		for i in n:
			c.horse(-hw + 2.4 + (i / 2 + 0.5) * (w - 4.8) / cols + c.rng.randf_range(-0.6, 0.6), (-0.5 if i % 2 == 0 else 0.6) * (hd - 2.4) + 0.4, i * 70, "reindeer")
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


## 池塘（只有伊斯卡爾王國有結冰的）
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
		c.place(o["name"], 0, float(p["r"]) + 2.0, "", o.get("door", ""))


## 橋（沿 x）：ln 長、w 寬
static func bridge(c: TownCompose, o: Dictionary) -> void:
	c.part("bridge", 0, 0, 0, {"ln": o.get("ln", 11.0), "w": o.get("w", 4.6), "y": o.get("y", 0.02), "arch": o.get("arch", false)})
	c.place(o.get("name", "橋"), 0, 0, "")


## 岩壁（沿 x 長 ln、高 h，正面朝前）。稜角岩柱，D 國用圓岩
static func crag(c: TownCompose, o: Dictionary) -> void:
	c.part("cliff" if c.nation == "d" else "crag", 0, 0, 0, {"ln": o.get("ln", 16.0), "h": o.get("h", 7.0), "stakes": false, "w": o.get("ln", 16.0), "d": 2.4})
	c.foot("岩壁", 0, 0, o.get("ln", 16.0), 2.4)


static func dock(c: TownCompose, o: Dictionary) -> void:
	c.part("dock", 0, 0, 0, {"ln": o.get("ln", 7.0), "w": 2.8, "y": 0.0})
	if not o.get("bare", false):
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


# ---------------------------------------------------------------------------
# 各城的招牌場所
# ---------------------------------------------------------------------------
## 官署：該國的大廳，門前兩排旗與告示牌
static func office(c: TownCompose, o: Dictionary) -> void:
	_seat(c, c.st("hall"), o, o.get("name", "官署"), "office")
	for s: float in [-1.0, 1.0]:
		c.part(c.flag(), s * 6.0, 5.0, 0, {"h": 6.0})
	c.part("signpost", 8.6, 3.4, 0, {})
	c.person("folk", [Vector2(7.4, 4.8)], Vector2(1, -1))


## 中央廣場（不擺攤）：w × d 鋪石；mid "monument" 紀念碑、"well" 水井；四角旗、沿邊長凳
static func plaza(c: TownCompose, o: Dictionary) -> void:
	var hw: float = float(o.get("w", 26.0)) * 0.5
	var hd: float = float(o.get("d", 22.0)) * 0.5
	c.ground("pave", [Vector2(-hw, -hd), Vector2(hw, -hd), Vector2(hw, hd), Vector2(-hw, hd)])
	var mid: String = o.get("mid", "well")
	if mid != "none":
		c.part(mid, 0, 0, 0, {"h": 7.0} if mid == "monument" else {})
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			c.part(c.flag(), x * (hw - 1.0), y * (hd - 1.0), 0, {"h": 6.4})
		c.part("bench", x * (hw - 2.0), 0, -90.0 * x, {})
	c.person("folk", [Vector2(-5.0, 4.0), Vector2(5.0, 4.4), Vector2(5.4, -4.0), Vector2(-5.2, -4.2)])
	c.person("guard", [Vector2(hw - 2.4, hd - 2.4)], Vector2(-1, 0))
	c.place(o.get("name", "中央廣場"), 0, 4.8, "")


## 風車磨坊：風車、麥草堆、推車
static func windmill(c: TownCompose, _o: Dictionary) -> void:
	c.part("windmill", 0, 0, 0, {})
	c.foot("風車", 0, 0, 6.4, 6.4)
	c.part("haystack", -5.0, 1.4, 0, {"s": 0.8})
	c.part("cart", 5.4, 1.6, 40, {})
	c.person("folk", [Vector2(2.4, 5.0)], Vector2(-0.4, -1))
	c.place("風車磨坊", 0, 5.4, "")


## 城外莊園：大農舍、穀倉、果樹、圍牆；原點 = 院子正中
static func manor(c: TownCompose, o: Dictionary) -> void:
	c.ground("dirt", [Vector2(-9, -6), Vector2(9, -6), Vector2(9, 8), Vector2(-9, 8)], 0.75)
	var farms: Array = c.st("farms")
	_at(c, 0, -5.0, func() -> void: _building(c, farms[farms.size() - 1], 0.0))
	var b: Array = c.st("barn")
	c.part(b[0], -12.0, 1.0, 90, b[1])
	c.foot("穀倉", -12.0, 1.0, b[1]["d"], b[1]["w"])
	c.part("haystack", 6.8, 0.6, 0, {"s": 1.0})
	c.part("cart", 3.4, 4.0, 30, {})
	c.part("woodpile", 8.0, -3.4, 90, {})
	c.fence(c.st("fence"), [Vector2(2.4, 9), Vector2(10, 9), Vector2(10, -7)])
	for i in 3:
		c.part("animal", -3.0 + i * 1.6, 3.4 + i % 2, 60 * i, {"kind": "chicken"})
	c.person("folk", [Vector2(1.6, 0.6)], FACE)
	c.place(o.get("name", "莊園"), 0, 1.6, "")


## 暫時把原點移過去放東西（方向不變）
static func _at(c: TownCompose, x: float, y: float, fn: Callable) -> void:
	var old := c._org
	c._org = c.pt(Vector2(x, y))
	fn.call()
	c._org = old


## 軍帳群：nx × ny 頂排成方陣，中間走道，帳前營火
static func tents(c: TownCompose, o: Dictionary) -> void:
	var nx: int = o.get("nx", 3)
	var ny: int = o.get("ny", 2)
	const SX := 6.6
	const SY := 8.6
	var hw := nx * SX * 0.5
	var hd := ny * SY * 0.5
	c.ground("dirt", [Vector2(-hw, -hd), Vector2(hw, -hd), Vector2(hw, hd), Vector2(-hw, hd)], 0.8)
	for i in nx:
		for j in ny:
			c.part("tent", (i + 0.5) * SX - hw, (j + 0.5) * SY - hd - 1.0, 0, {"w": 4.6, "d": 5.4, "c": (i + j) % 3})
	c.foot("軍帳", 0, -1.0, hw * 2.0 - 1.6, hd * 2.0 - 2.0)
	c.part("rack", -hw + 1.8, hd - 0.4, 0, {"w": 2.6})
	c.part("bonfire" if c.snow else "brazier", 0, hd + 0.8, 0, {})
	c.person("guard", [Vector2(1.6, hd + 1.4)], Vector2(-1, 0))
	c.place(o.get("name", "營帳"), 0, hd + 2.6, "")


## 造船場：岸邊朝水（+y）的船台；原點 = 岸線
static func shipyard(c: TownCompose, o: Dictionary) -> void:
	c.ground("dirt", [Vector2(-11, -13), Vector2(11, -13), Vector2(11, 0), Vector2(-11, 0)], 0.85)
	c.part("slipway", -4.6, -5.0, 0, {"y": 0.0})
	c.part("slipway", 5.4, -5.0, 0, {"y": 0.0, "done": o.get("done", true)})
	c.foot("船台", -4.6, -5.2, 6.4, 14.0)
	c.foot("船台", 5.4, -5.2, 6.4, 14.0)
	c.part("sawpit", 0, -16.6, 0, {})
	c.foot("鋸木架", 0, -16.6, 6.2, 5.6)
	c.part("woodpile", 8.6, -15.0, 0, {})
	c.person("folk", [Vector2(0.4, -10.6), Vector2(0.4, -4.0)])
	c.person("folk", [Vector2(-3.4, -13.0)], Vector2(0, -1))
	c.place("造船場", 0.4, -12.6, "")


## 港口：n 座伸進水裡（+y）的棧橋，中間停船；ship 船種（longship、cog）、crane 起重架；原點 = 岸線正中
static func harbor(c: TownCompose, o: Dictionary) -> void:
	var n: int = o.get("n", 2)
	var gap: float = o.get("gap", 14.0)
	var ln: float = o.get("ln", 16.0)
	var ship: String = o.get("ship", "longship")
	var wy: float = c.lay.get("water_y", -0.35)
	var hw := (n - 1) * gap * 0.5 + 5.0
	c.ground("pave" if c.st("street") == "pave" else "dirt", [Vector2(-hw, -6), Vector2(hw, -6), Vector2(hw, 0), Vector2(-hw, 0)], 0.9)
	for i in n:
		var x := (i - (n - 1) * 0.5) * gap
		c.part("dock", x, 0, 0, {"ln": ln, "w": 3.4, "y": 0.0})
		if i < n - 1 or n == 1:
			c.part(ship, x + (3.8 if ship == "longship" else 4.4), ln * 0.58, 0 if i % 2 == 0 else 180, {"y": wy - 0.15})
		if i > 0 and gap > 12.0:
			c.part("boat", x - 3.0, ln * 0.45, 170, {"y": wy})
	if o.get("crane", false):
		c.part("crane", -hw + 1.6, -1.6, 0, {})
		c.foot("起重架", -hw + 1.6, -1.6, 3.4, 3.4)
	c.part("clutter", hw - 2.4, -2.4, 0, {"n": 6})
	c.part("clutter", -1.6 if n % 2 == 0 else 5.4, -5.0, 30, {"n": 5})
	c.person("folk", [Vector2(-(n - 1) * gap * 0.5, -2.0), Vector2((n - 1) * gap * 0.5, -2.4)])
	c.place(o.get("name", "碼頭"), 0.0 if n % 2 == 1 else 2.6, -2.4, "")


## 漁獲市場：魚攤、曬魚架、木桶；原點 = 空地正中
static func fishery(c: TownCompose, o: Dictionary) -> void:
	var n: int = o.get("racks", 3)
	c.ground("dirt", [Vector2(-9, -6), Vector2(9, -6), Vector2(9, 6), Vector2(-9, 6)], 0.85)
	for i in n:
		c.part("fishrack", (i - (n - 1) * 0.5) * 5.0, -4.2, 0, {"w": 3.6})
	for s: float in [-1.0, 1.0]:
		c.part("stall", s * 5.6, 2.2, -90.0 * s, {"w": 3.8, "c": 2})
		c.person("folk", [Vector2(s * 3.2, 2.4)], Vector2(s, 0))
	c.part("clutter", 0.6, -1.0, 0, {"n": 5})
	c.place(o.get("name", "漁市"), 0, 2.4, "之後開放買賣")


## 家族墓園：紀念碑在後、兩排墓碑、鐵柵欄圍起來；原點 = 正中，入口在前
static func graveyard(c: TownCompose, o: Dictionary) -> void:
	var hw: float = float(o.get("w", 22.0)) * 0.5
	var hd: float = float(o.get("d", 18.0)) * 0.5
	c.ground("grass", [Vector2(-hw, -hd), Vector2(hw, -hd), Vector2(hw, hd), Vector2(-hw, hd)], 0.9)
	c.ground("pave", [Vector2(-1.8, -hd + 6), Vector2(1.8, -hd + 6), Vector2(1.8, hd + 1), Vector2(-1.8, hd + 1)])
	c.part("monument", 0, -hd + 4.4, 0, {"h": o.get("h", 9.0)})
	for s: float in [-1.0, 1.0]:
		c.part("graves", s * (hw * 0.5 + 1.2), 1.6, 0, {"n": int((hw - 3.0) / 2.5), "m": 2})
		c.fence(c.st("fence"), [Vector2(s * 1.8, hd), Vector2(s * hw, hd), Vector2(s * hw, -hd), Vector2(0, -hd)])
	c.foot("墓園", 0, 0, hw * 2.0, hd * 2.0)
	c.person("guard", [Vector2(2.6, hd + 1.2)], FACE)
	c.place("祖先紀念碑", 0, -hd + 9.2, "")


## 木材場：鋸木架、原木堆、柴棚
static func lumber(c: TownCompose, _o: Dictionary) -> void:
	c.ground("dirt", [Vector2(-9, -6), Vector2(9, -6), Vector2(9, 6), Vector2(-9, 6)], 0.8)
	c.part("sawpit", -3.8, -0.6, 0, {})
	c.part("logs", 5.0, -3.4, 0, {})
	c.part("logs", 5.4, 0.6, 12, {})
	c.part("woodpile", 0.6, -5.0, 0, {})
	c.part("cart", 5.6, 4.0, -70, {})
	c.foot("木材場", 0, -0.8, 16.0, 9.0)
	c.person("folk", [Vector2(-3.6, 4.2)], Vector2(0, -1))
	c.place("木材場", 0, 4.8, "")


## 獵人營地：帳篷、獸皮架、火
static func hunters(c: TownCompose, _o: Dictionary) -> void:
	c.part("tent", -4.6, -3.0, 25, {"w": 4.0, "d": 4.6, "c": 1})
	c.part("tent", 4.4, -3.4, -20, {"w": 4.0, "d": 4.6, "c": 2})
	c.part("hides", 0, -5.0, 0, {})
	c.part("bonfire", 0, 0.6, 0, {})
	c.part("woodpile", -6.4, 2.4, 80, {})
	c.foot("獵人營地", 0, -1.8, 13.0, 8.6)
	c.person("archer", [Vector2(2.6, 1.6)], Vector2(-1, 0))
	c.person("folk", [Vector2(-2.4, 2.0)], Vector2(1, -0.4))
	c.place("獵人營地", 0, 4.2, "")


static func beacon(c: TownCompose, o: Dictionary) -> void:
	c.part("beacon", 0, 0, 0, {"h": o.get("h", 5.0), "w": 6.0, "d": 6.0})
	c.foot("烽火台", 0, 0, 6.0, 6.0)
	c.place(o.get("name", "海岸烽火台"), 0, 5.0, "")


## 礦坑口：背後是山壁（前面朝 +y），木板道通出來
static func mine(c: TownCompose, o: Dictionary) -> void:
	var ln: float = o.get("ln", 9.0)
	c.part("mine", 0, -1.5, 0, {"w": 10.0, "d": 3.0, "y": 0.0} if not o.has("y") else {"w": 10.0, "d": 3.0, "y": o["y"]})
	c.foot("礦坑", 0, -1.5, 10.0, 3.4)
	c.part("track", 0, 1.0, 0, {"pts": [Vector2(0, 0), Vector2(0, ln * 0.6), Vector2(1.4, ln)]})
	c.part("minecart", 0, 3.6, 0, {"load": "ore"})
	c.part("coal", 4.2, 3.4, 0, {"s": 0.8, "ore": true})
	c.person("folk", [Vector2(-3.0, 5.0)], Vector2(1, 0))
	c.place("礦坑", -2.6, 7.6, "")


## 軍械庫：該國倉房，門前兵器架與盾架
static func armoury(c: TownCompose, _o: Dictionary) -> void:
	var e: Array = c.st("barn")
	var w := _building(c, e, 0.0)
	for i in 3:
		c.part("rack", (i - 1) * 3.4, 1.4, 0, {"w": 2.6})
	c.part("clutter", w * 0.5 + 1.6, 0.4, 0, {"n": 4})
	c.person("guard", [Vector2(-1.7, 2.6)], FACE)
	c.place("軍械庫", 1.7, 3.0, "")


## 木造多層瞭望塔（林子裡、城外的哨站）
static func watch(c: TownCompose, o: Dictionary) -> void:
	c.part("watch", 0, 0, 0, {"n": o.get("n", 3), "r": 2.2, "w": 4.6, "d": 4.6})
	c.foot("瞭望塔", 0, 0, 4.6, 4.6)
	c.person("archer", [Vector2(2.6, 3.4)], FACE)
	c.place("瞭望塔", 0, 4.4, "")


## 酒窖：倉房、門前一排橡木桶與推車
static func winery(c: TownCompose, o: Dictionary) -> void:
	var w := _building(c, c.st("barn"), 0.0)
	c.part("barrels", -w * 0.5 + 2.4, 1.8, 0, {"n": 6})
	c.part("barrels", w * 0.5 + 2.2, -1.6, 90, {"n": 8})
	c.person("folk", [Vector2(0.6, 3.0)], Vector2(-1, -0.6))
	c.place(o.get("name", "酒窖"), 0, 2.8, "")


## 溫泉浴場：兩三池冒煙的熱泉、池邊木棧台與長凳；原點 = 正中
static func springs(c: TownCompose, o: Dictionary) -> void:
	c.ground("pave", [Vector2(-12, -7), Vector2(12, -7), Vector2(12, 6), Vector2(-12, 6)], 0.9)
	c.part("spring", -6.0, -1.4, 0, {"rx": 4.6, "rz": 3.4, "w": 9.6, "d": 7.4})
	c.part("spring", 5.4, -2.6, 0, {"rx": 3.8, "rz": 2.8, "w": 8.0, "d": 6.2})
	c.part("spring", 6.6, 3.4, 0, {"rx": 1.9, "rz": 1.5, "w": 4.2, "d": 3.4})
	c.foot("溫泉", 0, -0.6, 21.0, 11.0)
	c.part("bench", 0.2, 2.6, 180, {})
	c.person("folk", [Vector2(0.6, 4.4)], Vector2(-1, -0.6))
	c.place(o.get("name", "溫泉浴場"), 0, 5.6, "")


## 宮苑：亭子、池子（格局另外寫 waters）、樹；原點 = 亭子
static func garden(c: TownCompose, o: Dictionary) -> void:
	c.part("pavilion", 0, 0, 0, {"w": 5.6, "d": 5.6})
	c.foot("亭子", 0, 0, 5.6, 5.6)
	for q: Vector2 in [Vector2(-5.4, -3.6), Vector2(5.2, -4.4), Vector2(-5.8, 3.4)]:
		c.tree(q.x, q.y, 0.75)
	c.place(o.get("name", "涼亭"), 0, 4.6, "")


static func lighthouse(c: TownCompose, o: Dictionary) -> void:
	c.part("lighthouse", 0, 0, 0, {"h": o.get("h", 15.0), "w": 6.0, "d": 6.0})
	c.foot("燈塔", 0, 0, 6.0, 6.0)
	c.place(o.get("name", "燈塔"), 0, 5.0, "")


## 瀑布：背後靠岩壁，水往前（+y）落；w 寬、h 高
static func waterfall(c: TownCompose, o: Dictionary) -> void:
	c.part("waterfall", 0, 0, 0, {"ww": o.get("w", 8.0), "h": o.get("h", 14.0), "y": o.get("y", -0.4)})
	if o.has("name"):
		c.place(o["name"], 0, float(o.get("look", 9.0)), "")
