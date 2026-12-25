class_name RoomParts
extends RefCounted
## 室內的家具、燈火、擺設：各國共用同一批，顏色照 RoomShell.PAL 換；幾件各國專屬的（船首、先祖像、屏風…）也放這裡。
## 用法同 TownPartsA：座標是零件自己的，地面 y = 0，正面朝 +Z；靠牆零件（格局的 on_wall）的牆面是 z = 0。
## 選項 o 裡 "nat" = 國家（RoomBuilder 會補）。各國專屬、或要換掉共用版的零件寫在 room_parts_a.gd～room_parts_e.gd（那裡的 OWN 優先）。
## 沒列在這裡的零件轉給 TownPartsA（barrel、crate、woodpile、rack…）。

const L := TownKit.L
const GLOW := RoomShell.GLOW
const STEEL := Color(0.86, 0.88, 0.92)
const FUR := Color(0.66, 0.56, 0.44)
const FOOD := [Color(0.92, 0.66, 0.34), Color(0.80, 0.34, 0.22), Color(0.60, 0.70, 0.36), Color(0.90, 0.80, 0.52)]


const NATION := {"a": preload("room_parts_a.gd"), "b": preload("room_parts_b.gd"), "c": preload("room_parts_c.gd"), "d": preload("room_parts_d.gd"), "e": preload("room_parts_e.gd")}


static func build(id: String, k: TownKit, o: Dictionary) -> void:
	var own: GDScript = NATION[o["nat"]]
	if id in own.OWN:
		Callable(own, id).call(k, o)
	elif id in OWN:
		Callable(RoomParts, id).call(k, o)
	elif id == "column":
		RoomShell.column(k, o["style"], o["h"], pal(o))
	else:
		o["tint"] = pal(o)["trim"] * 1.6
		TownPartsA.build(id, k, o)


const OWN := ["table", "rtable", "stool", "bench", "chair", "throne", "fireplace", "hearth", "brazier", "stove", "chandelier", "lantern", "candles",
	"rug", "furrug", "banner", "hang", "shelf", "counter", "kegs", "jars", "sacks", "armor", "statue", "gallery", "stair", "prow", "hull", "oars", "net", "partition",
	"folding", "sandtable", "anvil", "minecart", "sled", "pine", "censer", "platform", "chest", "desk", "plaque", "shieldrow"]


static func pal(o: Dictionary) -> Dictionary:
	return RoomShell.PAL[o["nat"]]


static func _wood(o: Dictionary) -> Color:
	return pal(o)["wood"]


static func light(k: TownKit, p: Vector3, c: Color, energy: float, rng: float, shadow := false) -> void:
	var l := OmniLight3D.new()
	l.light_color = c
	l.light_energy = energy
	l.omni_range = rng
	l.omni_attenuation = 1.1
	l.shadow_enabled = shadow
	l.shadow_bias = 0.06
	l.shadow_blur = 0.6
	l.position = k.xf * p
	k.extra.append(l)


static func flame(k: TownKit, p: Vector3, s := 1.0) -> void:
	k.cyl(L.CLOTH, p, 0.035 * s, 0.045 * s, 0.05 * s, 5, GLOW, false)
	k.cyl(L.CLOTH, p + Vector3(0, 0.05 * s, 0), 0.045 * s, 0.0, 0.11 * s, 5, GLOW)


static func _candle(k: TownKit, p: Vector3, h := 0.16) -> void:
	k.cyl(L.CLOTH, p, 0.03, 0.03, h, 6, Color(1.0, 0.95, 0.80))
	flame(k, p + Vector3(0, h, 0), 0.8)


# ---------------------------------------------------------------------------
# 桌椅
# ---------------------------------------------------------------------------
## 長桌：ln 長、w 寬、bench 兩側長凳、set 桌上擺什麼（feast 酒菜、mugs 酒杯、tea 茶具、books 帳冊、map 地圖、空的 = 不擺）
static func table(k: TownKit, o: Dictionary) -> void:
	var ln: float = o.get("ln", 4.0) * 0.5
	var w: float = o.get("w", 1.0) * 0.5
	var h: float = o.get("h", 0.78)
	var c := _wood(o) * 0.95
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO))          # 木板順著桌子的長邊
	k.box(L.PLANK, Vector3(-w, h - 0.09, -ln), Vector3(w, h, ln), c, 2)
	k.pop()
	var n := maxi(roundi(ln * 2.0 / 2.2), 1)
	for i in n + 1:
		var x := -ln + 0.35 + (ln * 2.0 - 0.7) * i / n
		k.box(L.WOOD, Vector3(x - 0.08, 0, -w + 0.12), Vector3(x + 0.08, h - 0.08, w - 0.12), c * 0.72, 1, "-y")
		k.box(L.WOOD, Vector3(x - 0.12, 0, -w + 0.02), Vector3(x + 0.12, 0.1, w - 0.02), c * 0.66, 2, "-y")
	k.box(L.WOOD, Vector3(-ln + 0.3, 0.3, -0.05), Vector3(ln - 0.3, 0.42, 0.05), c * 0.66, 0)
	k.col_box(Vector3(-ln, 0, -w), Vector3(ln, h, w))
	if o.has("cloth"):
		k.box(L.CLOTH, Vector3(-ln - 0.02, h, -w * 0.45), Vector3(ln + 0.02, h + 0.015, w * 0.45), o["cloth"], -1, "-y")
	if o.get("bench", true):
		for s: float in [-1.0, 1.0]:
			k.push_at(Vector3(0, 0, s * (w + 0.42)))
			bench(k, {"nat": o["nat"], "ln": ln * 2.0 - 0.4})
			k.pop()
	_setting(k, o.get("set", "feast"), ln, w, h)


static func _setting(k: TownKit, what: String, ln: float, w: float, h: float) -> void:
	var r := k.rng
	match what:
		"feast", "mugs":
			var n := int(ln * 2.0 / 0.75)
			for i in n:
				var x := (i + 0.5 - n * 0.5) * 0.75
				for s: float in [-1.0, 1.0]:
					if r.randf() < 0.22:
						continue
					if what == "feast":
						k.cyl(L.WOOD, Vector3(x, h, s * w * 0.56), 0.15, 0.17, 0.03, 8, Color(1.05, 0.88, 0.70))
						k.blob(L.HAY, Vector3(x, h + 0.05, s * w * 0.56), Vector3(0.09, 0.06, 0.08), FOOD[r.randi() % 4], 6, 4)
					_mug(k, Vector3(x + 0.24, h, s * w * 0.66))
			for i in maxi(int(ln / 1.1), 1):
				var x := (i + 0.5) * ln * 2.0 / maxi(int(ln / 1.1), 1) - ln
				if i % 2 == 0 or what == "mugs":
					_candle(k, Vector3(x, h, 0.0), 0.2)
				if what == "feast":
					k.cyl(L.METAL, Vector3(x + 0.4, h, 0), 0.22, 0.27, 0.05, 9, Color(1.3, 1.3, 1.3))
					k.blob(L.HAY, Vector3(x + 0.4, h + 0.09, 0), Vector3(0.2, 0.12, 0.15), Color(0.82, 0.46, 0.24), 7, 4)
					k.cyl(L.ADOBE, Vector3(x - 0.4, h, 0.06), 0.09, 0.05, 0.26, 7, Color(0.80, 0.62, 0.50))
		"tea":
			k.blob(L.ADOBE, Vector3(0, h + 0.1, 0), Vector3(0.13, 0.11, 0.13), Color(0.62, 0.44, 0.36), 7, 5)
			for i in 4:
				var a := TAU * (i + 0.5) / 4.0
				k.cyl(L.CLOTH, Vector3(sin(a) * minf(ln * 0.6, 0.5), h, cos(a) * w * 0.6), 0.04, 0.065, 0.07, 6, Color(0.80, 0.88, 0.86))
		"books":
			for i in maxi(int(ln * 2.0 / 1.0), 1):
				var x := (i + 0.5) - int(ln * 2.0) * 0.5
				k.decor("ledger", Vector3(x, h - 0.02, 0.08), Vector3.RIGHT, 0.85, Color.WHITE, Vector3.FORWARD)
				k.box(L.CLOTH, Vector3(x - 0.42, h, -w * 0.8), Vector3(x - 0.1, h + 0.16, -w * 0.3), Color(0.40, 0.20, 0.16))
			_candle(k, Vector3(ln - 0.2, h, -w * 0.5), 0.2)
			k.cyl(L.METAL, Vector3(ln - 0.5, h, -w * 0.4), 0.05, 0.05, 0.08, 6, Color(1.0, 0.8, 0.5))
		"map":
			k.decor("map", Vector3(0, h - 0.015, 0), Vector3.RIGHT, minf(ln * 1.5, w * 2.2), Color.WHITE, Vector3.FORWARD)
			_candle(k, Vector3(-ln + 0.2, h, -w * 0.6), 0.22)
			_candle(k, Vector3(ln - 0.2, h, w * 0.5), 0.22)
			for i in 5:
				k.box(L.WOOD, Vector3(-0.5 + i * 0.24, h, -0.1 + 0.2 * (i % 2)), Vector3(-0.42 + i * 0.24, h + 0.1, -0.02 + 0.2 * (i % 2)), Color(0.8, 0.2, 0.15) if i < 3 else Color(0.3, 0.45, 0.8))


static func _mug(k: TownKit, p: Vector3) -> void:
	k.cyl(L.WOOD, p, 0.06, 0.055, 0.13, 6, Color(1.0, 0.82, 0.60))
	k.cyl(L.CLOTH, p + Vector3(0, 0.125, 0), 0.045, 0.045, 0.02, 6, Color(1.0, 0.95, 0.82))


static func bench(k: TownKit, o: Dictionary) -> void:
	var ln: float = o.get("ln", 2.0) * 0.5
	var c := _wood(o) * 0.88
	k.box(L.WOOD, Vector3(-ln, 0.40, -0.17), Vector3(ln, 0.47, 0.17), c, 0)
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * (ln - 0.25) - 0.05, 0, -0.14), Vector3(s * (ln - 0.25) + 0.05, 0.4, 0.14), c * 0.76, 1, "-y")
	if o.get("fur", false):
		k.box(L.FELT, Vector3(-ln * 0.8, 0.47, -0.2), Vector3(ln * 0.8, 0.51, 0.2), FUR)
	k.col_box(Vector3(-ln, 0, -0.17), Vector3(ln, 0.47, 0.17))


## 小桌：r 半徑、n 幾張凳子、square 方桌
static func rtable(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 0.62)
	var h: float = o.get("h", 0.76)
	var c := _wood(o)
	if o.get("square", false):
		k.box(L.PLANK, Vector3(-r, h - 0.08, -r), Vector3(r, h, r), c * 0.95)
		for i in 4:
			var a := Vector3(-r + 0.08 if i % 2 else r - 0.08, 0, -r + 0.08 if i < 2 else r - 0.08)
			k.box(L.WOOD, a + Vector3(-0.05, 0, -0.05), a + Vector3(0.05, h - 0.06, 0.05), c * 0.76, 1, "-y")
	else:
		k.cyl(L.PLANK, Vector3(0, h - 0.09, 0), r, r, 0.09, 12, c * 0.95)
		k.cyl(L.WOOD, Vector3.ZERO, 0.3, 0.12, 0.2, 7, c * 0.72, false)
		k.cyl(L.WOOD, Vector3(0, 0.1, 0), 0.1, 0.1, h - 0.18, 7, c * 0.72, false)
	k.col_cyl(Vector3.ZERO, r, h)
	_setting(k, o.get("set", "mugs"), r * 0.8, r * 0.8, h)
	var n: int = o.get("n", 3)
	var a0 := k.rng.randf() * TAU if not o.get("square", false) else 0.0
	for i in n:
		var a := a0 + TAU * i / n
		k.push_at(Vector3(sin(a), 0, cos(a)) * (r + 0.38), rad_to_deg(a))
		stool(k, o)
		k.pop()


static func stool(k: TownKit, o: Dictionary) -> void:
	var c := _wood(o) * 0.9
	k.cyl(L.WOOD, Vector3(0, 0.38, 0), 0.19, 0.2, 0.07, 8, c)
	for i in 3:
		var a := TAU * i / 3.0
		k.beam(Vector3(sin(a) * 0.17, 0, cos(a) * 0.17), Vector3(sin(a) * 0.09, 0.4, cos(a) * 0.09), 0.05, 0.05, c * 0.72)
	k.col_cyl(Vector3.ZERO, 0.17, 0.44)


## 有靠背的椅子（正面朝 +Z）
static func chair(k: TownKit, o: Dictionary) -> void:
	var c := _wood(o) * 0.86
	var b: float = o.get("back", 1.25)
	k.box(L.WOOD, Vector3(-0.27, 0.36, -0.25), Vector3(0.27, 0.46, 0.27), c, 0)
	for i in 4:
		var a := Vector3(-0.22 if i % 2 else 0.22, 0, -0.2 if i < 2 else 0.22)
		k.box(L.WOOD, a + Vector3(-0.04, 0, -0.04), a + Vector3(0.04, 0.38, 0.04), c * 0.8, 1, "-y")
	k.box(L.PLANK, Vector3(-0.27, 0.46, -0.27), Vector3(0.27, b, -0.2), c)
	if o.get("pad", true):
		k.box(L.CLOTH, Vector3(-0.23, 0.46, -0.18), Vector3(0.23, 0.51, 0.25), pal(o)["cloth"] * 1.3)
		k.box(L.CLOTH, Vector3(-0.2, 0.58, -0.2), Vector3(0.2, b - 0.12, -0.18), pal(o)["cloth"] * 1.3)
	k.col_box(Vector3(-0.27, 0, -0.27), Vector3(0.27, 0.6, 0.27))


## 主座：每國一種。big = 主位（旁座小一號）
static func throne(k: TownKit, o: Dictionary) -> void:
	var p := pal(o)
	var wood: Color = p["wood"]
	var s := 1.0 if o.get("big", true) else 0.78
	k.push(Transform3D(Basis().scaled(Vector3.ONE * s), Vector3.ZERO))
	match o["nat"]:
		"a":                                          # 高背石座：尖頂靠背、藍金椅墊
			k.box(L.ASHLAR, Vector3(-0.75, 0, -0.55), Vector3(0.75, 0.5, 0.5), p["stone"] * 0.96, -1, "-y")
			for x: float in [-0.75, 0.55]:
				k.box(L.ASHLAR, Vector3(x, 0.5, -0.5), Vector3(x + 0.2, 0.95, 0.45), p["stone"] * 1.05)
			k.box(L.WOOD, Vector3(-0.72, 0.5, -0.6), Vector3(0.72, 2.5, -0.42), wood * 0.8, 1)
			for x: float in [-0.72, 0.6]:
				k.box(L.GOLD, Vector3(x, 0.5, -0.62), Vector3(x + 0.12, 2.75, -0.38), Color.WHITE)
				k.cyl(L.GOLD, Vector3(x + 0.06, 2.75, -0.5), 0.09, 0.0, 0.28, 4, Color.WHITE)
			k.frustum(L.WOOD, Vector2(-0.6, -0.6), Vector2(0.6, -0.42), 2.5, Vector2(-0.06, -0.6), Vector2(0.06, -0.42), 3.1, wood * 0.8, false)
			k.box(L.CLOTH, Vector3(-0.5, 0.95, -0.42), Vector3(0.5, 2.35, -0.38), p["cloth"] * 1.2)
			k.decor("crest_a", Vector3(0, 1.85, -0.39), Vector3.RIGHT, 1.0, p["ink"])
		"b":                                          # 寬榻：矮腳、三面圍屏、金邊
			k.box(L.REDWALL, Vector3(-1.1, 0.12, -0.55), Vector3(1.1, 0.5, 0.5), Color(0.72, 0.44, 0.38))
			k.box(L.GOLD, Vector3(-1.14, 0.42, -0.58), Vector3(1.14, 0.5, 0.54), Color.WHITE)
			for x: float in [-1.05, 0.85]:
				k.box(L.GOLD, Vector3(x, 0, 0.25), Vector3(x + 0.2, 0.14, 0.45), Color.WHITE)
			k.box(L.CLOTH, Vector3(-0.95, 0.5, -0.42), Vector3(0.95, 0.6, 0.44), Color(0.78, 0.58, 0.24))
			for e: Array in [[-1.1, -0.55, 1.1, -0.45, 1.75], [-1.1, -0.45, -1.0, 0.4, 1.0], [1.0, -0.45, 1.1, 0.4, 1.0]]:
				k.box(L.REDWALL, Vector3(e[0], 0.5, e[1]), Vector3(e[2], e[4], e[3]), Color(0.62, 0.36, 0.30))
				k.box(L.GOLD, Vector3(e[0] - 0.03, e[4], e[1] - 0.03), Vector3(e[2] + 0.03, e[4] + 0.08, e[3] + 0.03), Color.WHITE)
			k.decor("crest_b", Vector3(0, 1.2, -0.44), Vector3.RIGHT, 1.3, p["ink"])
		"c":                                          # 粗木大椅，鋪熊皮，靠背兩側鹿角
			k.box(L.WOOD, Vector3(-0.7, 0, -0.5), Vector3(0.7, 0.48, 0.45), wood * 0.72, 0, "-y")
			k.box(L.PLANK, Vector3(-0.7, 0.48, -0.55), Vector3(0.7, 2.0, -0.38), wood * 0.80)
			for x: float in [-0.7, 0.5]:
				k.box(L.WOOD, Vector3(x, 0.48, -0.4), Vector3(x + 0.2, 0.92, 0.45), wood * 0.78, 2)
			k.box(L.FELT, Vector3(-0.5, 0.48, -0.36), Vector3(0.5, 0.58, 0.5), FUR * 0.8)
			k.box(L.FELT, Vector3(-0.48, 0.55, -0.38), Vector3(0.48, 1.8, -0.3), FUR * 0.8)
			k.decor("hide", Vector3(0, 0.3, 0.46), Vector3.RIGHT, 0.7, Color(0.8, 0.8, 0.8))
			k.decor("antlers", Vector3(0, 2.3, -0.4), Vector3.RIGHT, 1.7)
		"d":                                          # 高座：兩根雕花柱、長木座
			k.box(L.WOOD, Vector3(-0.95, 0, -0.5), Vector3(0.95, 0.5, 0.45), wood * 0.8, 0, "-y")
			k.box(L.PLANK, Vector3(-0.9, 0.5, -0.55), Vector3(0.9, 1.7, -0.42), wood * 0.9)
			for x: float in [-1.0, 1.0]:
				k.box(L.WOOD, Vector3(x - 0.13, 0, -0.58), Vector3(x + 0.13, 2.7, -0.32), wood * 0.72, 1)
				k.cyl(L.WOOD, Vector3(x, 2.7, -0.45), 0.2, 0.12, 0.2, 7, wood)
				for y: float in [0.75, 1.2, 1.65, 2.1]:
					k.decor("knot", Vector3(x, y, -0.31), Vector3.RIGHT, 0.17, wood * 1.2)
				k.box(L.WOOD, Vector3(x - 0.1, 0.5, -0.4), Vector3(x + 0.1, 0.95, 0.42), wood * 0.8, 2)
			k.box(L.FELT, Vector3(-0.8, 0.5, -0.4), Vector3(0.8, 0.58, 0.48), Color(0.52, 0.40, 0.30))
			k.decor("knot", Vector3(0, 1.45, -0.41), Vector3.RIGHT, 1.1, wood * 1.2)
			k.decor("shield3", Vector3(0, 2.15, -0.42), Vector3.RIGHT, 1.1)
		"e":                                          # 鐵骨高背椅：方正、鉚釘、暗紅椅墊
			k.box(L.WOOD, Vector3(-0.62, 0.1, -0.5), Vector3(0.62, 0.5, 0.45), wood * 0.9, 0)
			k.box(L.PLANK, Vector3(-0.62, 0.5, -0.55), Vector3(0.62, 2.35, -0.42), wood * 0.9)
			for x: float in [-0.68, 0.56]:
				k.box(L.METAL, Vector3(x, 0, -0.6), Vector3(x + 0.12, 2.6, -0.38), Color(0.8, 0.8, 0.86))
				k.box(L.METAL, Vector3(x, 0, 0.36), Vector3(x + 0.12, 0.98, 0.48), Color(0.8, 0.8, 0.86))
				k.box(L.METAL, Vector3(x, 0.9, -0.4), Vector3(x + 0.12, 1.0, 0.48), Color(0.8, 0.8, 0.86))
			k.box(L.METAL, Vector3(-0.68, 2.3, -0.6), Vector3(0.68, 2.45, -0.38), Color(0.8, 0.8, 0.86))
			k.box(L.CLOTH, Vector3(-0.5, 0.5, -0.4), Vector3(0.5, 0.58, 0.45), p["trim"])
			k.box(L.CLOTH, Vector3(-0.46, 0.7, -0.42), Vector3(0.46, 2.15, -0.38), p["cloth"] * 1.5)
			k.decor("crest_e", Vector3(0, 1.65, -0.39), Vector3.RIGHT, 1.1, p["ink"])
	k.pop()
	k.col_box(Vector3(-0.8, 0, -0.55) * s, Vector3(0.8, 1.6, 0.4) * s)


## 靠牆的桌子＋椅子（管事、帳房）
static func desk(k: TownKit, o: Dictionary) -> void:
	table(k, {"nat": o["nat"], "ln": o.get("ln", 1.8), "w": 0.8, "bench": false, "set": "books"})
	k.push_at(Vector3(0, 0, -0.8))
	chair(k, o)
	k.pop()


# ---------------------------------------------------------------------------
# 火與燈
# ---------------------------------------------------------------------------
## 靠牆壁爐：w 爐口寬、h 爐口高、top 煙罩頂高
static func fireplace(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 2.6) * 0.5
	var h: float = o.get("h", 1.7)
	var top: float = o.get("top", 6.0)
	var p := pal(o)
	var lay: int = {"e": L.REDBRICK, "a": L.ASHLAR}.get(o["nat"], L.RUBBLE)
	var c: Color = p["stone"] if lay != L.REDBRICK else Color(0.86, 0.80, 0.78)
	for s: float in [-1.0, 1.0]:
		k.box(lay, Vector3(minf(s * w, s * (w + 0.45)), 0, 0), Vector3(maxf(s * w, s * (w + 0.45)), h, 0.95), c, -1, "-y-z")
	k.quad(L.SLAB, [Vector3(-w, 0, 0.05), Vector3(w, 0, 0.05), Vector3(w, h, 0.05), Vector3(-w, h, 0.05)], Vector3.BACK, [Vector2(0, 0), Vector2(w * 2, 0), Vector2(w * 2, -h), Vector2(0, -h)], Color(0.30, 0.26, 0.24))
	k.box(lay, Vector3(-w - 0.6, h, 0), Vector3(w + 0.6, h + 0.4, 1.1), c * 1.08, -1, "-z")
	k.box(L.WOOD if o["nat"] != "e" else L.METAL, Vector3(-w - 0.7, h + 0.4, 0), Vector3(w + 0.7, h + 0.52, 1.2), p["wood"] * 0.8 if o["nat"] != "e" else Color(0.7, 0.7, 0.75), 0, "-z")
	k.frustum(lay, Vector2(-w - 0.45, 0), Vector2(w + 0.45, 0.95), h + 0.52, Vector2(-w * 0.55, 0), Vector2(w * 0.55, 0.5), top, c * 0.98, false, "-z")
	k.box(L.SLAB, Vector3(-w - 0.5, 0, 0.9), Vector3(w + 0.5, 0.08, 1.6), Color(0.75, 0.72, 0.70), -1, "-y")
	if o.has("over"):                               # 爐額上方掛什麼
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.12), Vector3(0, 0, 0)))
		k.decor(o["over"], Vector3(0, h + 1.5, 0.92), Vector3.RIGHT, o.get("over_s", 1.6), o.get("over_c", Color.WHITE))
		k.pop()
	_logs(k, Vector3(0, 0, 0.5), w * 0.7)
	_fire(k, Vector3(0, 0.2, 0.5), 0.9)
	light(k, Vector3(0, 1.1, 1.5), Color(1.0, 0.58, 0.26), o.get("e", 5.0), o.get("range", 11.0), true)
	k.col_box(Vector3(-w - 0.6, 0, 0), Vector3(w + 0.6, top, 1.0))


static func _logs(k: TownKit, c: Vector3, r: float) -> void:
	for i in 4:
		var z := (i % 2) * 0.24 - 0.12
		k.beam(c + Vector3(-r, 0.1 + 0.13 * (i / 2), z), c + Vector3(r, 0.1 + 0.13 * (i / 2), -z * 0.5), 0.15, 0.15, Color(0.50, 0.38, 0.30))
	k.box(L.HAY, c + Vector3(-r * 0.8, 0.02, -0.2), c + Vector3(r * 0.8, 0.1, 0.2), Color(1.0, 0.34, 0.10, 0.0))


static func _fire(k: TownKit, p: Vector3, s: float) -> void:
	var f := TownFx.fire(s, false)
	f.position = k.xf * p
	k.extra.append(f)


## 房間中央的長火塘：石框、灰、柴火。ln 長、w 寬；spit 架著鍋子
static func hearth(k: TownKit, o: Dictionary) -> void:
	var ln: float = o.get("ln", 5.0) * 0.5
	var w: float = o.get("w", 1.5) * 0.5
	var c: Color = pal(o)["stone"] * 0.9
	k.box(L.SOIL, Vector3(-ln, 0.0, -w), Vector3(ln, 0.12, w), Color(0.42, 0.40, 0.40), -1, "-y")
	for s: float in [-1.0, 1.0]:
		var n := roundi(ln * 2.0 / 0.5)
		for i in n:
			var x := -ln + (i + 0.5) * ln * 2.0 / n
			k.box(L.RUBBLE, Vector3(x - 0.235, 0, s * w - 0.17), Vector3(x + 0.235, 0.3 + k.rng.randf_range(-0.03, 0.05), s * w + 0.17), c * k.rng.randf_range(0.86, 1.1), -1, "-y")
		k.box(L.RUBBLE, Vector3(s * ln - 0.18, 0, -w - 0.17), Vector3(s * ln + 0.18, 0.33, w + 0.17), c, -1, "-y")
	var m := maxi(roundi(ln * 2.0 / 2.4), 1)
	for i in m:
		var x := (i + 0.5 - m * 0.5) * ln * 2.0 / m
		_logs(k, Vector3(x, 0.08, 0), 0.6)
		_fire(k, Vector3(x, 0.3, 0), 0.8)
	var lights := mini(m, 2)
	for i in lights:
		light(k, Vector3((i + 0.5 - lights * 0.5) * ln * 2.0 / lights, 1.5, 0), Color(1.0, 0.60, 0.28), o.get("e", 4.2) / sqrt(lights), o.get("range", 11.0), i == 0)
	if o.get("spit", true):
		for s: float in [-1.0, 1.0]:
			k.beam(Vector3(s * 0.75, 0, -w * 0.8), Vector3(s * 0.75, 1.75, 0), 0.07, 0.07, TownKit.IRON, L.ROCK)
			k.beam(Vector3(s * 0.75, 0, w * 0.8), Vector3(s * 0.75, 1.75, 0), 0.07, 0.07, TownKit.IRON, L.ROCK)
		k.beam(Vector3(-0.85, 1.72, 0), Vector3(0.85, 1.72, 0), 0.06, 0.06, TownKit.IRON, L.ROCK)
		k.beam(Vector3(0, 1.7, 0), Vector3(0, 1.2, 0), 0.03, 0.03, TownKit.IRON, L.ROCK)
		k.blob(L.ROCK, Vector3(0, 1.0, 0), Vector3(0.33, 0.27, 0.33), Color(0.36, 0.36, 0.40), 9, 5)
	k.col_box(Vector3(-ln - 0.18, 0, -w - 0.17), Vector3(ln + 0.18, 0.9, w + 0.17))


## 落地火盆；light = 有沒有照亮周圍
static func brazier(k: TownKit, o: Dictionary) -> void:
	var bronze: bool = o["nat"] == "b"
	for i in 3:
		var a := TAU * i / 3.0
		k.beam(Vector3(sin(a) * 0.32, 0, cos(a) * 0.32), Vector3(sin(a) * 0.2, 0.9, cos(a) * 0.2), 0.06, 0.06, Color(0.80, 0.62, 0.40) if bronze else TownKit.IRON, L.ROCK)
	k.cyl(L.GOLD if bronze else L.ROCK, Vector3(0, 0.8, 0), 0.2, 0.42, 0.28, 9, Color(0.72, 0.62, 0.5) if bronze else TownKit.IRON)
	k.cyl(L.HAY, Vector3(0, 1.08, 0), 0.34, 0.3, 0.05, 8, Color(1.0, 0.36, 0.10, 0.0))
	_fire(k, Vector3(0, 1.15, 0), 0.55)
	if o.get("light", true):
		light(k, Vector3(0, 1.9, 0), Color(1.0, 0.62, 0.30), o.get("e", 2.2), 7.0)
	k.col_cyl(Vector3.ZERO, 0.38, 1.1)


## 鑄鐵爐與煙管（E 國）
static func stove(k: TownKit, o: Dictionary) -> void:
	var iron := Color(0.62, 0.62, 0.68)
	k.box(L.REDBRICK, Vector3(-0.9, 0, 0), Vector3(0.9, 0.22, 1.5), Color(0.86, 0.80, 0.78), -1, "-y")
	k.cyl(L.METAL, Vector3(0, 0.3, 0.75), 0.55, 0.62, 0.5, 10, iron)
	k.cyl(L.METAL, Vector3(0, 0.8, 0.75), 0.62, 0.46, 0.55, 10, iron)
	k.cyl(L.METAL, Vector3(0, 1.35, 0.75), 0.17, 0.17, o.get("top", 4.0) - 1.35, 8, iron * 0.9, false)
	for i in 3:
		var a := TAU * i / 3.0
		k.beam(Vector3(sin(a) * 0.5, 0.2, 0.75 + cos(a) * 0.5), Vector3(sin(a) * 0.4, 0.4, 0.75 + cos(a) * 0.4), 0.08, 0.08, TownKit.IRON, L.ROCK)
	k.box(L.HAY, Vector3(-0.2, 0.62, 1.3), Vector3(0.2, 0.88, 1.38), Color(1.0, 0.42, 0.12, 0.0))
	for x: float in [-0.08, 0.06]:
		k.box(L.ROCK, Vector3(x, 0.6, 1.37), Vector3(x + 0.03, 0.9, 1.40), TownKit.IRON)
	light(k, Vector3(0, 1.0, 2.0), Color(1.0, 0.52, 0.22), o.get("e", 3.4), 8.0, true)
	k.col_cyl(Vector3(0, 0, 0.75), 0.7, 1.6)


## 吊燈（掛在 y）：kind ring 木輪、iron 鐵圈、antler 鹿角；r 半徑
static func chandelier(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 0.95)
	var y: float = o["y"]
	var kind: String = o.get("kind", "ring")
	var up: float = o.get("top", y + 2.0)
	k.beam(Vector3(0, y + 0.7, 0), Vector3(0, up, 0), 0.04, 0.04, TownKit.IRON, L.ROCK)
	var n: int = o.get("n", 8)
	for i in n:
		var a := TAU * i / n
		var b := TAU * (i + 1) / n
		var p := Vector3(sin(a) * r, y, cos(a) * r)
		if kind != "antler":
			k.beam(p, Vector3(sin(b) * r, y, cos(b) * r), 0.1, 0.1, _wood(o) * 0.72 if kind == "ring" else TownKit.IRON, L.WOOD if kind == "ring" else L.ROCK)
		else:
			k.beam(Vector3(0, y - 0.05, 0), p + Vector3(0, 0.18, 0), 0.06, 0.07, Color(1.5, 1.32, 1.05))
			k.beam(p * Vector3(0.6, 1, 0.6) + Vector3(0, 0.1, 0), p * Vector3(0.75, 1, 0.75) + Vector3(0, 0.5, 0), 0.045, 0.045, Color(1.5, 1.32, 1.05))
		if i % 2 == 0:
			k.beam(p, Vector3(0, y + 0.72, 0), 0.025, 0.025, TownKit.IRON, L.ROCK)
		_candle(k, p + Vector3(0, 0.05 if kind != "antler" else 0.2, 0), 0.14)
	light(k, Vector3(0, y - 0.5, 0), Color(1.0, 0.76, 0.46), o.get("e", 2.4), o.get("range", 9.0))


## 紅燈籠（B 國）：掛在 y；light = 有沒有真的打光（很多盞時只有幾盞打光）
static func lantern(k: TownKit, o: Dictionary) -> void:
	var y: float = o["y"]
	var r: float = o.get("r", 0.3)
	var c: Color = o.get("c", Color(0.95, 0.36, 0.16, 0.0))
	k.beam(Vector3(0, y + r * 1.5, 0), Vector3(0, o.get("top", y + 1.4), 0), 0.03, 0.03, TownKit.DARK)
	k.cyl(L.CLOTH, Vector3(0, y - r, 0), r * 0.62, r, r, 9, c, false)
	k.cyl(L.CLOTH, Vector3(0, y, 0), r, r * 0.62, r, 9, c, false)
	for s: float in [-1.0, 1.0]:
		k.cyl(L.GOLD, Vector3(0, y + s * r - 0.04, 0), r * 0.66, r * 0.66, 0.09, 9, Color.WHITE)
	k.box(L.CLOTH, Vector3(-0.03, y - r - 0.42, -0.03), Vector3(0.03, y - r, 0.03), Color(0.62, 0.12, 0.08))
	if o.get("light", false):
		light(k, Vector3(0, y - 0.6, 0), Color(1.0, 0.62, 0.34), o.get("e", 2.0), o.get("range", 7.5))


## 落地燭台
static func candles(k: TownKit, o: Dictionary) -> void:
	k.cyl(L.ROCK, Vector3.ZERO, 0.22, 0.05, 0.12, 7, TownKit.IRON)
	k.cyl(L.ROCK, Vector3.ZERO, 0.035, 0.035, 1.45, 6, TownKit.IRON, false)
	for x: float in [-0.28, 0.0, 0.28]:
		k.beam(Vector3(0, 1.25, 0), Vector3(x, 1.45, 0), 0.04, 0.04, TownKit.IRON, L.ROCK)
		_candle(k, Vector3(x, 1.45, 0), 0.2)
	if o.get("light", false):
		light(k, Vector3(0, 1.9, 0.2), Color(1.0, 0.74, 0.42), 1.6, 5.5)
	k.col_cyl(Vector3.ZERO, 0.2, 1.4)


# ---------------------------------------------------------------------------
# 布、皮、牆上的東西
# ---------------------------------------------------------------------------
## 長地毯：w × d（沿 z），兩條鑲邊；y = 鋪在哪個高度
static func rug(k: TownKit, o: Dictionary) -> void:
	var w: float = o["w"] * 0.5
	var d: float = o["d"] * 0.5
	var p := pal(o)
	var y := 0.018
	for e: Array in [[1.0, o.get("c", p["cloth"]), 0.0], [0.90, p["trim"], 0.006], [0.80, o.get("c", p["cloth"]), 0.012]]:
		var a: float = w * e[0]
		var b: float = d - (w - a)
		k.quad(L.CLOTH, [Vector3(-a, y + e[2], -b), Vector3(a, y + e[2], -b), Vector3(a, y + e[2], b), Vector3(-a, y + e[2], b)], Vector3.UP, [Vector2(-a, -b), Vector2(a, -b), Vector2(a, b), Vector2(-a, b)], e[1])
	if o.get("motif", "") != "":
		var n := maxi(int(d * 2.0 / 2.2), 1)
		for i in n:
			k.decor(o["motif"], Vector3(0, y, (i + 0.5 - n * 0.5) * d * 2.0 / n), Vector3.RIGHT, w * 1.1, p["ink"], Vector3.FORWARD)


## 地上的獸皮、織紋毛毯
static func furrug(k: TownKit, o: Dictionary) -> void:
	k.decor(o.get("id", "hide"), Vector3(0, -0.012, 0), Vector3.RIGHT, o.get("s", 2.4), o.get("c", Color(0.62, 0.60, 0.62)), Vector3.FORWARD)


## 掛旗（靠牆；free = 掛在樑上，兩面都看得到）：w 寬、ln 長、y 上緣高
static func banner(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 1.3) * 0.5
	var ln: float = o.get("ln", 3.2)
	var y: float = o["y"]
	var p := pal(o)
	var c: Color = o.get("c", p["cloth"])
	var free: bool = o.get("free", false)
	var z0 := 0.12 if not free else 0.0
	k.beam(Vector3(-w - 0.15, y, z0), Vector3(w + 0.15, y, z0), 0.07, 0.07, p["wood"] * 0.7)
	for s: float in ([-1.0, 1.0] if free else [1.0]):
		var z := z0 + s * 0.03
		var n := Vector3(0, 0, s)
		k.quad(L.CLOTH, [Vector3(-w, y, z), Vector3(w, y, z), Vector3(w, y - ln, z), Vector3(-w, y - ln, z)], n, [Vector2(0, 0), Vector2(w * 2, 0), Vector2(w * 2, ln), Vector2(0, ln)], c)
		k.tri(L.CLOTH, Vector3(-w, y - ln, z), Vector3(w, y - ln, z), Vector3(0, y - ln - w * 0.9, z), n, Vector2(0, 0), Vector2(w * 2, 0), Vector2(w, w), c)
		for e: Array in [[-w, -w + 0.09], [w - 0.09, w]]:
			k.quad(L.CLOTH, [Vector3(e[0], y, z + s * 0.01), Vector3(e[1], y, z + s * 0.01), Vector3(e[1], y - ln, z + s * 0.01), Vector3(e[0], y - ln, z + s * 0.01)], n, [Vector2(0, 0), Vector2(0.1, 0), Vector2(0.1, ln), Vector2(0, ln)], p["trim"])
		k.decor("crest_" + str(o["nat"]), Vector3(0, y - ln * 0.42, z), Vector3.RIGHT * s, w * 2.3, o.get("ink", p["ink"]))


## 牆上的一張圖：id 是 TownKit.DECOR 的名稱，y 中心高，s 大小，c 顏色
static func hang(k: TownKit, o: Dictionary) -> void:
	k.decor(o["id"], Vector3(0, o["y"], o.get("z", 0.06)), Vector3.RIGHT, o.get("s", 1.3), o.get("c", Color.WHITE))


## 一排圓盾（D 國）：n 面、間隔 gap
static func shieldrow(k: TownKit, o: Dictionary) -> void:
	var n: int = o.get("n", 6)
	for i in n:
		k.decor("shield%d" % (1 + (i * 2 + int(o.get("k", 0))) % 3), Vector3((i + 0.5 - n * 0.5) * o.get("gap", 1.05), o["y"], 0.10 + 0.02 * (i % 2)), Vector3.RIGHT, o.get("s", 1.25))


## 匾額（B 國）
static func plaque(k: TownKit, o: Dictionary) -> void:
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.16), Vector3(0, o["y"], 0.3)))
	k.box(L.WOOD, Vector3(-1.5, -0.45, -0.08), Vector3(1.5, 0.45, 0.0), Color(0.34, 0.30, 0.34), 0)
	k.decor("plaque", Vector3(0, 0, 0.0), Vector3.RIGHT, 2.3)
	k.pop()


# ---------------------------------------------------------------------------
# 架子、櫃檯、貨
# ---------------------------------------------------------------------------
## 靠牆的架子：id books 書、jars 酒罈、cups 杯盤
static func shelf(k: TownKit, o: Dictionary) -> void:
	var id: String = o.get("id", "books")
	var s: float = o.get("s", 1.6)
	var sz: Vector2 = (TownKit.DECOR[id][1] as Rect2).size / 32.0 * s
	var y: float = o.get("y", 0.0)
	var c := _wood(o) * 0.76
	k.box(L.WOOD, Vector3(-sz.x * 0.5, y, 0), Vector3(sz.x * 0.5, y + sz.y, 0.42), c, 1, "-y-z+z")
	k.decor(id, Vector3(0, y + sz.y * 0.5, 0.385), Vector3.RIGHT, s, _wood(o) * 0.4 + Color(0.62, 0.62, 0.62, 0.6))
	if y < 0.5:
		k.col_box(Vector3(-sz.x * 0.5, 0, 0), Vector3(sz.x * 0.5, sz.y, 0.45))


## 櫃檯：ln 長；客人在 +Z 那一側
static func counter(k: TownKit, o: Dictionary) -> void:
	var ln: float = o.get("ln", 4.0) * 0.5
	var c := _wood(o)
	k.box(L.PLANK, Vector3(-ln, 0, -0.32), Vector3(ln, 1.0, 0.32), c * 0.82, -1, "-y")
	k.box(L.WOOD, Vector3(-ln - 0.1, 1.0, -0.42), Vector3(ln + 0.1, 1.09, 0.44), c, 0)
	k.box(L.WOOD, Vector3(-ln, 0.0, 0.32), Vector3(ln, 0.12, 0.38), c * 0.66, 0)
	for i in maxi(roundi(ln * 2.0), 2) + 1:
		var x := -ln + ln * 2.0 * i / maxi(roundi(ln * 2.0), 2)
		k.box(L.WOOD, Vector3(x - 0.05, 0.1, 0.3), Vector3(x + 0.05, 1.0, 0.37), c * 0.7, 1)
	for i in int(ln * 2.0 / 0.55):
		var x := -ln + 0.3 + i * 0.55
		if k.rng.randf() < 0.6:
			_mug(k, Vector3(x, 1.09, k.rng.randf_range(-0.2, 0.25)))
	_candle(k, Vector3(-ln + 0.15, 1.09, -0.15), 0.22)
	k.decor("ledger", Vector3(ln - 0.7, 1.07, 0.05), Vector3.RIGHT, 0.8, Color.WHITE, Vector3.FORWARD)
	k.col_box(Vector3(-ln, 0, -0.35), Vector3(ln, 1.1, 0.38))


## 橫躺在架上的酒桶：n 個、rows 層
static func kegs(k: TownKit, o: Dictionary) -> void:
	var n: int = o.get("n", 3)
	var c := Color(1.0, 0.84, 0.66)
	for r in int(o.get("rows", 1)):
		for i in n - r:
			var x := (i + 0.5 - (n - r) * 0.5) * 0.92
			var y := 0.62 + r * 0.80
			k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, y, 0.1)))
			k.cyl(L.PLANK, Vector3.ZERO, 0.36, 0.43, 0.5, 10, c, false)
			k.cyl(L.PLANK, Vector3(0, 0.5, 0), 0.43, 0.36, 0.5, 10, c)
			for q: float in [0.12, 0.44, 0.8]:
				k.cyl(L.ROCK, Vector3(0, q, 0), 0.425, 0.425, 0.06, 10, TownKit.IRON, false)
			k.cyl(L.WOOD, Vector3(0, 1.0, 0.2), 0.04, 0.03, 0.12, 5, Color(0.8, 0.6, 0.4))
			k.pop()
	for z: float in [0.3, 0.85]:
		k.box(L.WOOD, Vector3(-n * 0.46, 0, z - 0.07), Vector3(n * 0.46, 0.26, z + 0.07), _wood(o) * 0.66, 0, "-y")
	k.col_box(Vector3(-n * 0.46, 0, 0.05), Vector3(n * 0.46, 1.1, 1.15))


## 一堆酒罈（B 國）
static func jars(k: TownKit, o: Dictionary) -> void:
	for i in int(o.get("n", 6)):
		var p := Vector3((i % 3 - 1) * 0.56, 0, 0.3 + (i / 3) * 0.5) if i < 6 else Vector3((i % 3 - 1) * 0.5, 0.68, 0.5)
		var c := Color(0.62, 0.42, 0.32) * k.rng.randf_range(0.8, 1.1)
		k.cyl(L.ADOBE, p, 0.16, 0.27, 0.3, 9, c, false)
		k.cyl(L.ADOBE, p + Vector3(0, 0.3, 0), 0.27, 0.13, 0.28, 9, c, false)
		k.cyl(L.CLOTH, p + Vector3(0, 0.56, 0), 0.16, 0.13, 0.12, 8, Color(0.62, 0.14, 0.10))
	k.col_box(Vector3(-0.85, 0, 0.02), Vector3(0.85, 0.7, 1.1))


static func sacks(k: TownKit, o: Dictionary) -> void:
	for i in int(o.get("n", 5)):
		var p := Vector3((i % 3 - 1) * 0.5, 0.26, 0.35) if i < 3 else Vector3((i - 3.5) * 0.52, 0.66, 0.35)
		k.blob(L.CLOTH, p, Vector3(0.30, 0.27, 0.26), Color(0.66, 0.54, 0.38) * k.rng.randf_range(0.85, 1.05), 8, 5)
		k.blob(L.CLOTH, p + Vector3(0, 0.27, 0), Vector3(0.09, 0.08, 0.09), Color(0.56, 0.44, 0.30), 5, 3)
	k.col_box(Vector3(-0.8, 0, 0.05), Vector3(0.8, 0.8, 0.65))


static func chest(k: TownKit, o: Dictionary) -> void:
	var c := _wood(o) * 0.8
	k.box(L.PLANK, Vector3(-0.55, 0, 0.05), Vector3(0.55, 0.42, 0.65), c, -1, "-y")
	k.box(L.WOOD, Vector3(-0.58, 0.42, 0.02), Vector3(0.58, 0.60, 0.68), c * 1.1, 0)
	for x: float in [-0.4, 0.0, 0.4]:
		k.box(L.METAL, Vector3(x - 0.04, 0, 0.0), Vector3(x + 0.04, 0.62, 0.70), Color(0.8, 0.75, 0.6), -1, "-y")
	k.col_box(Vector3(-0.58, 0, 0), Vector3(0.58, 0.62, 0.7))


# ---------------------------------------------------------------------------
# 展示與國家專屬
# ---------------------------------------------------------------------------
## 盔甲架：木人、胸甲、頭盔、劍
static func armor(k: TownKit, o: Dictionary) -> void:
	var c: Color = {"a": STEEL, "b": Color(0.86, 0.66, 0.40), "c": Color(0.70, 0.70, 0.72), "d": Color(0.66, 0.60, 0.52), "e": Color(0.52, 0.54, 0.60)}[o["nat"]] * 1.4
	var cl: Color = pal(o)["cloth"] * 1.25
	k.box(L.ASHLAR, Vector3(-0.42, 0, -0.36), Vector3(0.42, 0.18, 0.36), pal(o)["stone"] * 0.8, -1, "-y")
	k.cyl(L.WOOD, Vector3(0, 0.18, 0), 0.06, 0.06, 0.8, 6, TownKit.DARK, false)
	k.cyl(L.CLOTH, Vector3(0, 0.55, 0), 0.36, 0.24, 0.42, 9, cl, false)
	k.cyl(L.METAL, Vector3(0, 0.95, 0), 0.24, 0.30, 0.40, 9, c)
	for s: float in [-1.0, 1.0]:
		k.blob(L.METAL, Vector3(s * 0.33, 1.34, 0), Vector3(0.16, 0.13, 0.17), c * 1.08, 7, 4)
		k.beam(Vector3(s * 0.36, 1.3, 0), Vector3(s * 0.40, 0.85, 0.08), 0.13, 0.13, c, L.METAL)
	k.blob(L.METAL, Vector3(0, 1.62, 0), Vector3(0.17, 0.20, 0.18), c * 1.12, 8, 5)
	k.box(L.ROCK, Vector3(-0.12, 1.60, 0.13), Vector3(0.12, 1.64, 0.2), Color(0.12, 0.12, 0.14))
	k.beam(Vector3(0.46, 0.2, 0.22), Vector3(0.46, 1.25, 0.22), 0.07, 0.025, STEEL, L.ROCK)
	k.beam(Vector3(0.34, 1.25, 0.22), Vector3(0.58, 1.25, 0.22), 0.06, 0.06, Color(0.9, 0.7, 0.35), L.ROCK)
	k.beam(Vector3(0.46, 1.25, 0.22), Vector3(0.46, 1.5, 0.22), 0.05, 0.05, TownKit.DARK)
	k.col_cyl(Vector3.ZERO, 0.45, 1.7)


## 先祖石像（E 國共同祖先）：拄著戰錘的披風人像
static func statue(k: TownKit, o: Dictionary) -> void:
	var c: Color = pal(o)["stone"] * 0.92
	k.box(L.SLAB, Vector3(-1.1, 0, -0.9), Vector3(1.1, 1.1, 0.9), c * 1.2, -1, "-y")
	k.box(L.ASHLAR, Vector3(-1.2, 1.1, -1.0), Vector3(1.2, 1.28, 1.0), c * 0.8)
	k.decor("crest_e", Vector3(0, 0.6, 0.9), Vector3.RIGHT, 1.1, pal(o)["ink"])
	k.push_at(Vector3(0, 1.28, 0))
	k.cyl(L.ASHLAR, Vector3(0, 0, -0.05), 0.62, 0.40, 1.5, 9, c, false)
	k.cyl(L.ASHLAR, Vector3(0, 1.5, -0.05), 0.40, 0.46, 0.55, 9, c * 1.05)
	for s: float in [-1.0, 1.0]:
		k.blob(L.ASHLAR, Vector3(s * 0.46, 2.0, -0.03), Vector3(0.23, 0.18, 0.24), c * 1.1, 7, 4)
		k.beam(Vector3(s * 0.48, 1.95, 0), Vector3(s * 0.16, 1.45, 0.46), 0.2, 0.2, c * 1.04, L.ASHLAR)
		k.box(L.ASHLAR, Vector3(s * 0.2 - 0.14, 0, 0.2), Vector3(s * 0.2 + 0.14, 0.9, 0.5), c * 1.06)
	k.cyl(L.ASHLAR, Vector3(0, 2.05, 0), 0.14, 0.14, 0.18, 7, c, false)
	k.blob(L.ASHLAR, Vector3(0, 2.42, 0), Vector3(0.21, 0.26, 0.23), c * 1.12, 8, 6)
	k.blob(L.ASHLAR, Vector3(0, 2.24, 0.13), Vector3(0.15, 0.2, 0.12), c * 0.95, 6, 4)
	k.cyl(L.METAL, Vector3(0, 2.5, 0), 0.24, 0.23, 0.1, 8, Color(0.9, 0.9, 0.95))
	k.box(L.METAL, Vector3(-0.05, 0.3, 0.46), Vector3(0.05, 1.6, 0.56), Color(0.7, 0.7, 0.76))
	k.box(L.METAL, Vector3(-0.32, 0.0, 0.32), Vector3(0.32, 0.36, 0.7), Color(0.8, 0.8, 0.86))
	k.pop()
	k.col_box(Vector3(-1.2, 0, -1.0), Vector3(1.2, 3.0, 1.0))


static func anvil(k: TownKit, o: Dictionary) -> void:
	var c := Color(0.75, 0.75, 0.82)
	k.cyl(L.WOOD, Vector3.ZERO, 0.38, 0.36, 0.5, 9, _wood(o) * 0.9)
	k.box(L.METAL, Vector3(-0.2, 0.5, -0.14), Vector3(0.2, 0.68, 0.14), c)
	k.box(L.METAL, Vector3(-0.42, 0.68, -0.17), Vector3(0.36, 0.88, 0.17), c * 1.1)
	k.frustum(L.METAL, Vector2(0.36, -0.1), Vector2(0.4, 0.1), 0.72, Vector2(0.36, -0.1), Vector2(0.75, 0.1), 0.88, c * 1.1, false)
	k.beam(Vector3(-0.1, 0.92, 0.1), Vector3(0.35, 0.92, -0.05), 0.05, 0.05, _wood(o))
	k.box(L.METAL, Vector3(-0.22, 0.86, 0.02), Vector3(-0.06, 1.0, 0.2), c * 0.9)
	k.col_cyl(Vector3.ZERO, 0.42, 0.9)


## 木造小礦車裝著礦石
static func minecart(k: TownKit, o: Dictionary) -> void:
	var c := _wood(o)
	k.frustum(L.PLANK, Vector2(-0.6, -0.36), Vector2(0.6, 0.36), 0.3, Vector2(-0.75, -0.46), Vector2(0.75, 0.46), 0.95, c * 1.1, false)
	for x: float in [-0.42, 0.42]:
		for z: float in [-0.44, 0.40]:
			k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, 0.2, z)))
			k.cyl(L.WOOD, Vector3(0, -0.04, 0), 0.2, 0.2, 0.09, 9, c * 0.8)
			k.pop()
	for i in 9:
		k.blob(L.CRAG, Vector3(k.rng.randf_range(-0.52, 0.52), 0.98, k.rng.randf_range(-0.28, 0.28)), Vector3(0.2, 0.17, 0.18), Color(0.62, 0.56, 0.54) if i % 3 else Color(0.80, 0.50, 0.36), 6, 4)
	k.col_box(Vector3(-0.75, 0, -0.46), Vector3(0.75, 1.0, 0.46))


## 船首（D 國）：從地面翹起、頂端捲起來的木雕；兩側幾道船板
static func prow(k: TownKit, o: Dictionary) -> void:
	var c := _wood(o)
	var h: float = o.get("h", 5.2)
	var f := func(t: float) -> Vector3: return Vector3(0, 0.3 + h * t, 0.2 + 1.9 * pow(t, 2.2))
	const N := 9
	for i in N:
		k.beam(f.call(float(i) / N), f.call(float(i + 1) / N), lerpf(0.42, 0.22, float(i) / N), lerpf(0.5, 0.3, float(i) / N), c * 0.86)
	# 捲頭
	var e: Vector3 = f.call(1.0)
	var prev := e
	for i in range(1, 12):
		var a := i * 0.62
		var r := 0.62 * (1.0 - i / 14.0)
		var q := e + Vector3(0, 0.36 + sin(a) * r * 0.9 + 0.1, 0.1 + cos(a - 1.2) * r)
		k.beam(prev, q, 0.2 * (1.0 - i / 18.0), 0.24 * (1.0 - i / 18.0), c)
		prev = q
	# 船板：從船首往後（−Z、兩側）張開
	for j in 5:
		var t0 := 0.02 + j * 0.115
		for s: float in [-1.0, 1.0]:
			var a: Vector3 = f.call(t0)
			var b: Vector3 = f.call(t0 + 0.115)
			var back := Vector3(s * (0.9 + j * 0.34), 0.05 + j * 0.42, -1.6)
			var back2 := Vector3(s * (0.9 + (j + 1) * 0.34), 0.05 + (j + 1) * 0.42, -1.6)
			for q: float in [-1.0, 1.0]:
				k.quad(L.WOOD, [a, back, back2, b], Vector3(s * q, -0.3 * q, 0.6 * q), [Vector2(0, 0), Vector2(2.4, 0), Vector2(2.4, 0.5), Vector2(0, 0.5)], c * (0.70 + 0.07 * (j % 2)))
			k.beam(b, back2, 0.07, 0.07, c * 0.95)
	k.col_box(Vector3(-1.3, 0, -1.7), Vector3(1.3, 3.0, 0.9))


## 半艘船改成的吧台（D 國旅店）：客人在 +Z 那一側
static func hull(k: TownKit, o: Dictionary) -> void:
	var c := _wood(o)
	var ln: float = o.get("ln", 5.4) * 0.5
	const N := 10
	var rim := func(i: int, lv: float) -> Vector3:
		var t := float(i) / N * 2.0 - 1.0
		return Vector3(t * ln * (0.86 + 0.14 * lv), lv * (1.0 + 0.55 * pow(absf(t), 3.0)), (0.42 + 0.2 * lv) * (1.0 - pow(absf(t), 2.6)) + 0.02)
	for i in N:
		for j in 4:
			var a: Vector3 = rim.call(i, j / 4.0)
			var b: Vector3 = rim.call(i + 1, j / 4.0)
			var d: Vector3 = rim.call(i, (j + 1) / 4.0)
			var e: Vector3 = rim.call(i + 1, (j + 1) / 4.0)
			var u := Vector2(a.x, j * 0.27)
			k.quad(L.WOOD, [a, b, e, d], Vector3((a.x + b.x) * 0.12 / ln, -0.15, 1), [u, Vector2(b.x, j * 0.27), Vector2(b.x, (j + 1) * 0.27), Vector2(a.x, (j + 1) * 0.27)], c * (0.76 + 0.08 * (j % 2)))
			k.beam(d + Vector3(0, 0, 0.02), e + Vector3(0, 0, 0.02), 0.05, 0.05, c * 0.62)
		k.beam(rim.call(i, 1.0), rim.call(i + 1, 1.0), 0.12, 0.12, c)
	k.box(L.PLANK, Vector3(-ln * 0.86, 0.94, -0.45), Vector3(ln * 0.86, 1.02, 0.5), c)
	k.box(L.PLANK, Vector3(-ln * 0.86, 0, -0.45), Vector3(ln * 0.86, 0.94, -0.38), c * 0.7, -1, "-y")
	for i in int(ln * 2.0 / 0.6) - 1:
		if k.rng.randf() < 0.7:
			_mug(k, Vector3(-ln * 0.78 + i * 0.6, 1.02, k.rng.randf_range(-0.2, 0.3)))
	k.col_box(Vector3(-ln * 0.95, 0, -0.45), Vector3(ln * 0.95, 1.1, 0.62))


## 牆上交叉的兩支槳
static func oars(k: TownKit, o: Dictionary) -> void:
	var y: float = o["y"]
	for s: float in [-1.0, 1.0]:
		var a := Vector3(-s * 1.5, y - 0.75, 0.12 + 0.05 * s)
		var b := Vector3(s * 1.5, y + 0.75, 0.12 + 0.05 * s)
		k.beam(a, b, 0.08, 0.08, _wood(o))
		k.beam(b - (b - a).normalized() * 0.05, b + (b - a).normalized() * 0.75, 0.05, 0.26, _wood(o) * 0.9)


## 牆上的漁網與浮球
static func net(k: TownKit, o: Dictionary) -> void:
	var y: float = o["y"]
	var w: float = o.get("w", 2.6)
	var c := Color(0.62, 0.52, 0.38)
	var sag := func(x: float, v: float) -> Vector3: return Vector3(x, y - v * 1.3 - 0.35 * (1.0 - pow(x / w * 2.0, 2.0)) * (0.4 + v), 0.1)
	for i in 9:
		var x := (i / 8.0 - 0.5) * w
		k.beam(sag.call(x, 0.0), sag.call(x, 1.0), 0.025, 0.025, c, L.CLOTH)
	for j in 6:
		for i in 8:
			k.beam(sag.call((i / 8.0 - 0.5) * w, j / 5.0), sag.call(((i + 1) / 8.0 - 0.5) * w, j / 5.0), 0.025, 0.025, c, L.CLOTH)
	for i in 4:
		k.blob(L.WOOD, (sag.call((i / 3.0 - 0.5) * w * 0.9, 0.0) as Vector3) + Vector3(0, 0, 0.06), Vector3(0.12, 0.1, 0.1), Color(1.0, 0.66, 0.40), 6, 4)


## 折屏（B 國）：四扇，兩面都有畫
static func folding(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.35)
	for f: float in [0.0, 180.0]:
		k.push_at(Vector3(0, 0, 0), f)
		k.decor("folding", Vector3(0, 0.82 * s + 0.08, 0.0), Vector3.RIGHT, s)
		k.pop()
	k.box(L.WOOD, Vector3(-1.26 * s, 0, -0.03), Vector3(1.26 * s, 0.1, 0.03), Color(0.5, 0.26, 0.2), 0, "-y")
	k.box(L.WOOD, Vector3(-1.26 * s, 1.64 * s, -0.03), Vector3(1.26 * s, 1.64 * s + 0.08, 0.03), Color(0.5, 0.26, 0.2), 0)
	for x: float in [-1.26, 1.2]:
		k.box(L.WOOD, Vector3(x * s, 0, -0.18), Vector3(x * s + 0.08, 0.12, 0.18), Color(0.5, 0.26, 0.2), 2, "-y")
	k.col_box(Vector3(-1.26 * s, 0, -0.1), Vector3(1.26 * s, 1.6 * s, 0.1))


## 盆景松
static func pine(k: TownKit, o: Dictionary) -> void:
	k.box(L.WOOD, Vector3(-0.3, 0, -0.3), Vector3(0.3, 0.55, 0.3), _wood(o) * 0.7, 1, "-y")
	k.cyl(L.ADOBE, Vector3(0, 0.55, 0), 0.22, 0.3, 0.22, 8, Color(0.44, 0.52, 0.56))
	k.beam(Vector3(0, 0.75, 0), Vector3(0.14, 1.15, 0), 0.08, 0.08)
	k.beam(Vector3(0.14, 1.15, 0), Vector3(-0.12, 1.5, 0.04), 0.06, 0.06)
	for e: Array in [[0.32, 1.18, 0.26], [-0.26, 1.38, 0.28], [0.06, 1.62, 0.24]]:
		k.blob(L.THATCH, Vector3(e[0], e[1], 0.02), Vector3(e[2], 0.12, e[2]), Color(0.34, 0.46, 0.28), 8, 4)
	k.col_box(Vector3(-0.3, 0, -0.3), Vector3(0.3, 0.8, 0.3))


## 三足銅香爐，冒著煙
static func censer(k: TownKit, _o: Dictionary) -> void:
	var c := Color(0.74, 0.62, 0.46)
	for i in 3:
		var a := TAU * i / 3.0
		k.beam(Vector3(sin(a) * 0.36, 0, cos(a) * 0.36), Vector3(sin(a) * 0.26, 0.45, cos(a) * 0.26), 0.12, 0.12, c, L.GOLD)
	k.cyl(L.GOLD, Vector3(0, 0.4, 0), 0.36, 0.5, 0.42, 10, c, false)
	k.cyl(L.GOLD, Vector3(0, 0.82, 0), 0.55, 0.55, 0.08, 10, c * 1.15)
	for s: float in [-1.0, 1.0]:
		k.box(L.GOLD, Vector3(s * 0.46 - 0.05, 0.88, -0.14), Vector3(s * 0.46 + 0.05, 1.16, 0.14), c)
	k.cyl(L.HAY, Vector3(0, 0.9, 0), 0.4, 0.38, 0.02, 8, Color(0.6, 0.5, 0.44))
	var s := TownFx.smoke(0.22, Color(0.8, 0.78, 0.74, 0.6))
	s.position = k.xf * Vector3(0, 0.95, 0)
	k.extra.append(s)
	k.col_cyl(Vector3.ZERO, 0.55, 1.0)


## 軍事沙盤：木框、起伏的地形、插旗
static func sandtable(k: TownKit, o: Dictionary) -> void:
	var c := _wood(o) * 0.85
	k.box(L.PLANK, Vector3(-1.5, 0.45, -1.0), Vector3(1.5, 0.8, 1.0), c)
	for i in 4:
		var p := Vector3(-1.3 if i % 2 else 1.3, 0, -0.8 if i < 2 else 0.8)
		k.box(L.WOOD, p + Vector3(-0.1, 0, -0.1), p + Vector3(0.1, 0.5, 0.1), c * 0.8, 1, "-y")
	k.box(L.PLASTER, Vector3(-1.4, 0.8, -0.9), Vector3(1.4, 0.82, 0.9), Color(0.64, 0.54, 0.37))
	for e: Array in [[-0.9, -0.5, 0.34, 0.26], [-0.55, -0.62, 0.3, 0.18], [0.8, 0.45, 0.42, 0.2], [0.1, 0.1, 0.3, 0.1]]:
		k.blob(L.CRAG if e[3] > 0.17 else L.THATCH, Vector3(e[0], 0.8, e[1]), Vector3(e[2], e[3], e[2]), Color(0.62, 0.66, 0.46), 8, 4, true)
	k.box(L.CLOTH, Vector3(-0.15, 0.82, -0.9), Vector3(0.05, 0.835, 0.9), Color(0.26, 0.40, 0.52))
	for i in 7:
		var p := Vector3(-0.9 + i * 0.32, 0.82, 0.5 - 0.35 * (i % 3))
		k.beam(p, p + Vector3(0, 0.3, 0), 0.02, 0.02)
		k.box(L.CLOTH, p + Vector3(0, 0.2, -0.01), p + Vector3(0.14, 0.3, 0.01), pal(o)["cloth"] * 1.8 if i < 4 else Color(0.75, 0.2, 0.14))
	k.col_box(Vector3(-1.5, 0, -1.0), Vector3(1.5, 0.9, 1.0))


## 雪橇（C 國），靠牆立著
static func sled(k: TownKit, o: Dictionary) -> void:
	var c := _wood(o) * 0.9
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.16), Vector3(0, 0, 0.55)))
	for x: float in [-0.4, 0.4]:
		k.beam(Vector3(x, 0, 0), Vector3(x, 1.9, 0), 0.07, 0.09, c * 0.8)
		k.beam(Vector3(x, 1.9, 0), Vector3(x * 0.8, 2.2, 0.28), 0.07, 0.09, c * 0.8)
	for i in 6:
		k.box(L.WOOD, Vector3(-0.42, 0.2 + i * 0.29, 0.05), Vector3(0.42, 0.36 + i * 0.29, 0.1), c, 0)
	k.pop()
	k.col_box(Vector3(-0.5, 0, 0), Vector3(0.5, 2.0, 0.6))


# ---------------------------------------------------------------------------
# 建築內部構件
# ---------------------------------------------------------------------------
## 矮木台（靠牆坐臥用）：w × d × h，鋪皮毛
static func platform(k: TownKit, o: Dictionary) -> void:
	var w: float = o["w"] * 0.5
	var d: float = o["d"]
	var h: float = o.get("h", 0.42)
	k.box(L.PLANK, Vector3(-w, h - 0.08, 0), Vector3(w, h, d), _wood(o) * 0.9, -1, "-z")
	k.box(L.WOOD, Vector3(-w, 0, d - 0.12), Vector3(w, h - 0.06, d - 0.04), _wood(o) * 0.68, 0, "-y")
	for i in int(w * 2.0 / 2.6):
		if o.get("fur", true):
			k.decor(["hide", "blanket"][i % 2], Vector3(-w + 1.3 + i * 2.6, h - 0.02, d * 0.5), Vector3.RIGHT, [1.1, 0.8][i % 2], Color(0.95, 0.92, 0.9), Vector3.FORWARD)
	k.col_box(Vector3(-w, 0, 0), Vector3(w, h, d))


## 樓座：靠牆一條，w 長、d 深、y 樓板高；下面有柱子、上面有欄杆。看得到、走不上去
static func gallery(k: TownKit, o: Dictionary) -> void:
	var w: float = o["w"] * 0.5
	var d: float = o["d"]
	var y: float = o["y"]
	var c := _wood(o)
	k.box(L.PLANK, Vector3(-w, y - 0.12, 0), Vector3(w, y, d), c * 0.86, -1, "-z")
	k.box(L.WOOD, Vector3(-w, y - 0.36, d - 0.24), Vector3(w, y - 0.1, d), c * 0.72, 0)
	var n := maxi(roundi(w * 2.0 / 3.0), 1)
	for i in n + 1:
		var x := -w + 0.12 + (w * 2.0 - 0.24) * i / n
		k.box(L.WOOD, Vector3(x - 0.12, 0, d - 0.26), Vector3(x + 0.12, o.get("post_h", y + 1.0), d - 0.02), c * 0.76, 1, "-y")
		k.col_box(Vector3(x - 0.14, 0, d - 0.28), Vector3(x + 0.14, y, d))
	for yy: float in [0.12, 0.52, 0.92]:
		k.box(L.WOOD, Vector3(-w, y + yy, d - 0.17), Vector3(w, y + yy + 0.08, d - 0.09), c * 0.8, 0)
	var m := int(w * 2.0 / (0.32 if o["nat"] == "b" else 0.5))
	for i in m:
		var x := (i + 0.5) * w * 2.0 / m - w
		k.box(L.WOOD, Vector3(x - 0.03, y, d - 0.16), Vector3(x + 0.03, y + 0.92, d - 0.10), c * 0.8, 1)


## 直梯：沿 +x 往上，w 寬、h 高、run 長；目前不能走（擋住）
static func stair(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 1.3)
	var h: float = o["h"]
	var run: float = o["run"]
	var c := _wood(o)
	var n := roundi(h / 0.25)
	for i in n:
		var x := run * i / n
		var y := h * (i + 1) / n
		k.box(L.PLANK, Vector3(x, y - 0.07, 0.05), Vector3(x + run / n + 0.05, y, w), c * 0.92)
	for z: float in [0.04, w]:
		k.beam(Vector3(0, 0.0, z), Vector3(run, h - 0.05, z), 0.09, 0.3, c * 0.72)
	k.beam(Vector3(0, 1.0, w), Vector3(run, h + 0.95, w), 0.08, 0.08, c * 0.8)
	for i in 5:
		var x := run * i / 4.0
		k.beam(Vector3(x, h * i / 4.0, w), Vector3(x, h * i / 4.0 + 1.0, w), 0.06, 0.06, c * 0.8)
	k.col_box(Vector3(-0.05, 0, 0), Vector3(run, h, w + 0.05))


## 隔間矮牆：ln 長、h 高（沿 x）
static func partition(k: TownKit, o: Dictionary) -> void:
	var ln: float = o["ln"] * 0.5
	var h: float = o.get("h", 1.5)
	var c := _wood(o)
	k.box(L.PLANK, Vector3(-ln, 0, -0.06), Vector3(ln, h, 0.06), c * 0.9, -1, "-y")
	k.box(L.WOOD, Vector3(-ln, h, -0.1), Vector3(ln, h + 0.1, 0.1), c * 0.76, 0)
	for x: float in [-ln, ln]:
		k.box(L.WOOD, Vector3(x - 0.1, 0, -0.1), Vector3(x + 0.1, h + 0.35, 0.1), c * 0.76, 1, "-y")
	if o["nat"] == "e":
		k.box(L.METAL, Vector3(-ln, h * 0.5, -0.08), Vector3(ln, h * 0.5 + 0.08, 0.08), Color(0.62, 0.62, 0.66))
	k.col_box(Vector3(-ln, 0, -0.1), Vector3(ln, h, 0.1))
