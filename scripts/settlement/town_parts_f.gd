class_name TownPartsF
extends RefCounted
## 黑林鐵騎諸部的零件：石基木牆、方木塔、深灰石板頂、鐵匠棚與炭窯、兩層大屋頂的主堡。
## 顏色刻意壓得比 D 國暗（D 國是赭黃圓木與茅草，這裡是黑褐木板、黑灰石板、鐵件）。
## 設計依據：林地聚落共通的石基木造工法、塊煉爐與炭窯，以及 Leo 2026-12-23 的據點概念圖；獸角門飾是原創。
## 寫法同 TownPartsA：函式 (k, o)、地面 y = 0、正面朝 +Z。民房、馬廄沿用 A 國的骨架，換材質與屋頂。

const L := TownKit.L
const OWN := ["wall", "wall_stairs", "tower", "gate", "longhouse", "palace", "smithy", "bloomery", "kiln", "horn_post", "shed", "logs", "armor_rack"]
const STONE := Color.WHITE
const LOG := Color(0.92, 0.84, 0.76)
const PLANKS := Color(0.92, 0.86, 0.80)
const IRON := TownKit.IRON
const DARK := Color(0.13, 0.11, 0.10)


static func build(id: String, k: TownKit, o: Dictionary) -> void:
	k.stone = Color(0.66, 0.67, 0.72)
	k.remap = {L.SLATE: L.SLAB, L.TILE: L.SLAB, L.ASHLAR: L.RUBBLE, L.BRICK: L.RUBBLE, L.REDWALL: L.WOOD, L.THATCH: L.SHAKE}
	k.tints = {L.WOOD: Color(0.66, 0.57, 0.52), L.PLANK: Color(0.62, 0.53, 0.47), L.SLAB: Color(0.62, 0.65, 0.72), L.SHAKE: Color(0.66, 0.58, 0.52), L.PLASTER: Color(0.80, 0.76, 0.70)}
	k.smoky = true
	if id in OWN:
		Callable(TownPartsF, id).call(k, o)
	elif id in ["house", "stable", "barn", "well"]:
		if id == "house" and not o.has("ground"):
			o["ground"] = "stone" if k.rng.randf() < 0.6 else "wood"
		if id != "house" and not o.has("roof"):
			o["roof"] = "shake"
		TownPartsA.build(id, k, o)
	else:
		TownPartsT.build(id, k, o)


## 石基木牆：下面毛石、上面橫木板與立柱；外側木垛口，走道在頂上
## stakes = 沒有石基的尖木柵（營地）
static func wall(k: TownKit, o: Dictionary) -> void:
	if o.get("stakes", false):
		TownPartsT.stockade(k, o)
		return
	var hl: float = o["ln"] * 0.5
	var h: float = o.get("h", 5.6)
	k.frustum(L.RUBBLE, Vector2(-hl, -1.45), Vector2(hl, 1.2), -2.0, Vector2(-hl, -1.25), Vector2(hl, 1.12), 1.7, STONE, false)
	k.box(L.PLANK, Vector3(-hl, 1.7, -1.05), Vector3(hl, h, 0.95), PLANKS, -1, "-y+y")
	k.box(L.PLANK, Vector3(-hl, h - 0.1, -1.2), Vector3(hl, h, 1.12), PLANKS * 1.08, 2)
	for z: float in [-1.12, 1.0]:
		k.box(L.WOOD, Vector3(-hl, 1.62, z - 0.12), Vector3(hl, 1.86, z + 0.12), LOG, 0)
		k.box(L.WOOD, Vector3(-hl, h - 0.42, z - 0.10), Vector3(hl, h - 0.16, z + 0.12), LOG, 0)
	var n := maxi(roundi(hl * 2.0 / 2.5), 1)
	for i in n + 1:
		var x := clampf((i - n * 0.5) * hl * 2.0 / n, -hl + 0.13, hl - 0.13)
		for z: float in [-1.14, 1.02]:
			k.box(L.WOOD, Vector3(x - 0.13, 1.6, z - 0.10), Vector3(x + 0.13, h - 0.1, z + 0.10), LOG * 0.94, 1)
		k.box(L.WOOD, Vector3(x - 0.10, h, -1.24), Vector3(x + 0.10, h + 1.72, -1.06), LOG, 1)
		if i % 2 == 0:
			k.frustum(L.RUBBLE, Vector2(x - 0.5, -2.0), Vector2(x + 0.5, -1.2), -2.0, Vector2(x - 0.4, -1.4), Vector2(x + 0.4, -1.1), h * 0.62, STONE * 0.94, false)
	k.box(L.PLANK, Vector3(-hl, h, -1.20), Vector3(hl, h + 0.95, -1.08), PLANKS, -1, "-y")
	var m := maxi(roundi(hl * 2.0 / 1.8), 1)
	for i in m:
		var x := (i + 0.5 - m * 0.5) * hl * 2.0 / m
		k.box(L.PLANK, Vector3(x - 0.52, h + 0.9, -1.22), Vector3(x + 0.52, h + 1.65, -1.06), PLANKS * 0.94, 1, "-y")
		k.box(L.WOOD, Vector3(x - 0.58, h + 1.62, -1.26), Vector3(x + 0.58, h + 1.74, -1.02), LOG, 0)
	k.col_box(Vector3(-hl, -1.0, -1.25), Vector3(hl, h, 1.12))
	k.col_box(Vector3(-hl, h, -1.3), Vector3(hl, h + 2.2, -0.95))
	TownPartsT.walk_rail(k, o, h, 0.98)


## 靠牆的木樓梯（尺寸與碰撞同 A 國）
static func wall_stairs(k: TownKit, o: Dictionary) -> void:
	k.remap = k.remap.merged({L.PAVE: L.PLANK, L.ASHLAR: L.PLANK}, true)
	TownPartsA.wall_stairs(k, o)


## 方塔：石基、木身、頂上一圈出挑的瞭望間與四坡頂。stone = 石頭砌到頂
static func tower(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 2.3)
	var h: float = o.get("h", 8.0)
	var hs: float = h if o.get("stone", false) else h * 0.42
	k.frustum(L.RUBBLE, Vector2(-r - 0.45, -r - 0.45), Vector2(r + 0.45, r + 0.45), -2.0, Vector2(-r - 0.05, -r - 0.05), Vector2(r + 0.05, r + 0.05), hs, STONE, false)
	k.col_box(Vector3(-r - 0.2, -1.0, -r - 0.2), Vector3(r + 0.2, h, r + 0.2))
	if hs < h:
		k.box(L.PLANK, Vector3(-r, hs, -r), Vector3(r, h, r), PLANKS, -1, "-y")
	var e := r + 0.45
	k.box(L.WOOD, Vector3(-e, h - 0.1, -e), Vector3(e, h + 0.12, e), LOG, 0)
	for side in 4:
		k.push_at(Vector3.ZERO, side * 90.0)
		if hs < h:
			for x: float in [-r + 0.05, 0.0, r - 0.05]:
				k.box(L.WOOD, Vector3(x - 0.14, hs - 0.1, r - 0.08), Vector3(x + 0.14, h, r + 0.12), LOG, 1)
			k.box(L.WOOD, Vector3(-r, hs - 0.12, r - 0.05), Vector3(r, hs + 0.14, r + 0.16), LOG, 0)
		k.decor("slit", Vector3(r * 0.45, h * 0.70, r + 0.02))
		for x: float in [-r + 0.1, 0.0, r - 0.1]:
			k.beam(Vector3(x, h - 1.0, r), Vector3(x, h - 0.05, e - 0.05), 0.14, 0.14, LOG)
		k.box(L.PLANK, Vector3(-e, h + 0.1, e - 0.12), Vector3(e, h + 1.05, e), PLANKS, -1, "-y")
		k.box(L.WOOD, Vector3(-e, h + 1.02, e - 0.18), Vector3(e, h + 1.16, e + 0.05), LOG, 0)
		k.box(L.WOOD, Vector3(-e, h + 0.1, e - 0.24), Vector3(-e + 0.24, h + 2.45, e), LOG, 1)
		k.box(L.WOOD, Vector3(-0.09, h + 1.1, e - 0.2), Vector3(0.09, h + 2.4, e - 0.02), LOG, 1)
		k.pop()
	k.box(L.WOOD, Vector3(-e + 0.3, h + 0.12, -e + 0.3), Vector3(e - 0.3, h + 0.14, e - 0.3), DARK)
	k.hip(L.SHAKE if o.get("roof", "shake") == "shake" else L.SLATE, e * 2.0 + 1.0, e * 2.0 + 1.0, h + 2.45, e * 0.95)
	k.cyl(L.ROCK, Vector3(0, h + 2.4 + e * 0.95, 0), 0.07, 0.03, 0.9, 6, IRON)
	if o.get("flag", false):
		k.push_at(Vector3(0, h + 2.4 + e * 0.95, 0))
		TownPartsT.flag(k, {"h": 3.6, "s": 0.95, "bare": true})
		k.pop()


## 城門：兩座石墩夾拱門，門上是有石板頂的木造門樓，正面掛獸角與部落長旗。城內 +Z、城外 −Z。crenel = 門樓不蓋頂，石墩做城垛（山寨）
static func gate(k: TownKit, o: Dictionary) -> void:
	var gap: float = o.get("gap", 7.0)
	var r: float = o.get("r", 2.3)
	var h: float = o.get("h", 8.0)
	var wh: float = o.get("wall_h", 5.6)
	var stone: bool = o.get("crenel", false)
	for s: float in [-1.0, 1.0]:
		var x := s * (gap * 0.5 + r)
		k.push_at(Vector3(x, 0, 0))
		if stone:
			TownPartsA.tower(k, {"r": r, "h": h + 1.0})
		else:
			tower(k, {"r": r, "h": h, "stone": false})
		for d: float in [0.0, 180.0]:
			k.push_at(Vector3.ZERO, d)
			k.beam(Vector3(-0.7, h * 0.80, r + 0.34), Vector3(0.7, h * 0.80, r + 0.34), 0.09, 0.09, LOG)
			TownPartsT.cloth(k, Vector3(-0.58, h * 0.80, r + 0.36), 1.16, 3.0, Vector3.RIGHT, 2)
			k.pop()
		k.pop()
	k.arch_wall(L.RUBBLE, gap + 0.4, wh + 0.4, 3.4, 4.8, 3.0, 4.9, STONE)
	var y := wh + 0.4
	for d: float in [0.0, 180.0]:
		k.push_at(Vector3.ZERO, d)
		k.box(L.WOOD, Vector3(-gap * 0.5, y - 0.1, 1.5), Vector3(gap * 0.5, y + 0.15, 1.95), LOG, 0)
		if stone:
			k.crenels(L.RUBBLE, -gap * 0.5, gap * 0.5, y, 1.5, 0.4, STONE)
		else:
			k.box(L.PLANK, Vector3(-gap * 0.5, y, 1.6), Vector3(gap * 0.5, y + 2.2, 1.75), PLANKS, -1, "-y")
			for i in 5:
				var x := (i - 2) * gap * 0.24
				k.box(L.WOOD, Vector3(x - 0.10, y, 1.7), Vector3(x + 0.10, y + 2.2, 1.88), LOG, 1)
			for i in 4:
				k.decor("slit", Vector3((i - 1.5) * gap * 0.24, y + 1.2, 1.76))
		TownPartsT.horns(k, Vector3(0, y - 0.55, 1.95), 1.5)
		k.pop()
	if not stone:
		k.gable(L.SLATE, gap + 0.3, 3.7, y + 2.2, 1.7, 0.6, 0.16)
	for s: float in [-1.0, 1.0]:
		k.box(L.PLANK, Vector3(minf(s * 2.4, s * 2.22), 0, 0.2), Vector3(maxf(s * 2.4, s * 2.22), 3.1, 2.7), PLANKS)
		for yy: float in [0.5, 1.5, 2.6]:
			k.box(L.ROCK, Vector3(minf(s * 2.22, s * 2.17), yy, 0.2), Vector3(maxf(s * 2.22, s * 2.17), yy + 0.16, 2.7), IRON)


## 木板牆身：立柱、橫樑、小窗。front = 正面留門的寬度
static func _storey(k: TownKit, w: float, d: float, y: float, h: float, win := "small", front := 0.0) -> void:
	var hw := w * 0.5
	var hd := d * 0.5
	k.box(L.PLANK, Vector3(-hw, y, -hd), Vector3(hw, y + h, hd), PLANKS, -1, "-y+y")
	for side in 4:
		var fw := w if side % 2 == 0 else d
		k.push_at(Vector3.ZERO, side * 90.0)
		k.push_at(Vector3(0, y, hd if side % 2 == 0 else hw))
		var n := maxi(roundi(fw / 2.6), 2)
		for i in n + 1:
			var x := (i - n * 0.5) * fw / n
			if side == 0 and absf(x) < front * 0.5:
				continue
			k.box(L.WOOD, Vector3(x - 0.15, 0, -0.1), Vector3(x + 0.15, h, 0.14), LOG, 1)
		for yy: float in [0.0, h - 0.28]:
			k.box(L.WOOD, Vector3(-fw * 0.5 - 0.1, yy, -0.1), Vector3(fw * 0.5 + 0.1, yy + 0.28, 0.17), LOG, 0)
		for i in n:
			var x := (i + 0.5 - n * 0.5) * fw / n
			if side == 0 and absf(x) < front * 0.5 + 0.3:
				continue
			k.decor(win, Vector3(x, h * 0.56, 0.02), Vector3.RIGHT, minf(1.0, h / 2.4))
		k.pop()
		k.pop()


## 大長屋（城鎮）：石台、木板牆、陡屋頂，正面一座山牆門廊，屋脊兩端獸角
static func longhouse(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 18.0)
	var d: float = o.get("d", 9.0)
	const B := 0.9
	const H := 4.2
	var hd := d * 0.5
	k.box(L.RUBBLE, Vector3(-w * 0.5 - 0.5, -1.0, -hd - 0.5), Vector3(w * 0.5 + 0.5, B, hd + 0.5), STONE, -1, "-y")
	_storey(k, w, d, B, H, "small", 5.0)
	k.col_box(Vector3(-w * 0.5 - 0.5, -0.5, -hd - 0.5), Vector3(w * 0.5 + 0.5, B + H, hd + 0.5))
	var rise := d * 0.66
	k.gable(L.SHAKE, w + 1.6, d, B + H, rise, 1.0, 0.2)
	for s: float in [-1.0, 1.0]:
		k.tri(L.PLANK, Vector3(s * w * 0.5, B + H, -hd), Vector3(s * w * 0.5, B + H, hd), Vector3(s * w * 0.5, B + H + rise, 0), Vector3(s, 0, 0), Vector2(-hd, 0), Vector2(hd, 0), Vector2(0, -rise), PLANKS)
		k.beam(Vector3(s * (w * 0.5 + 0.1), B + H + rise * 0.45, -hd * 0.5), Vector3(s * (w * 0.5 + 0.1), B + H + rise * 0.45, hd * 0.5), 0.2, 0.22, LOG)
		k.push_at(Vector3(s * (w * 0.5 + 0.75), B + H + rise + 0.2, 0), 90.0)
		TownPartsT.horns(k, Vector3.ZERO, 0.8)
		k.pop()
	# 門廊
	k.push_at(Vector3(0, 0, hd))
	k.box(L.RUBBLE, Vector3(-3.0, -1.0, 0), Vector3(3.0, B, 3.0), STONE, -1, "-y-z")
	k.col_box(Vector3(-3.0, -0.5, 0), Vector3(3.0, B, 3.0))
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * 2.7 - 0.2, B, 2.5), Vector3(s * 2.7 + 0.2, B + 3.5, 2.9), LOG, 1)
		k.col_cyl(Vector3(s * 2.7, B, 2.7), 0.25, 3.4)
		k.beam(Vector3(s * 2.7, B + 2.5, 2.7), Vector3(s * 1.5, B + 3.5, 2.7), 0.18, 0.18, LOG)
		TownPartsT.cloth(k, Vector3(s * 3.9 - 0.45, B + 3.6, 0.24), 0.9, 2.5, Vector3.RIGHT, 2)
	k.box(L.WOOD, Vector3(-3.0, B + 3.4, 2.5), Vector3(3.0, B + 3.7, 2.9), LOG, 0)
	k.push_at(Vector3(0, 0, 0.4), 90.0)
	k.gable(L.SHAKE, 6.4, 6.0, B + 3.7, 2.8, 0.5, 0.16)
	k.pop()
	k.tri(L.PLANK, Vector3(-3.0, B + 3.7, 2.7), Vector3(3.0, B + 3.7, 2.7), Vector3(0, B + 6.4, 2.7), Vector3.BACK, Vector2(-3, 0), Vector2(3, 0), Vector2(0, -2.8), PLANKS)
	TownPartsT.horns(k, Vector3(0, B + 4.5, 2.85), 1.1)
	k.decor("arch_door", Vector3(0, B + 1.5, 0.16), Vector3.RIGHT, 1.0)
	k.push_at(Vector3(0, 0, 3.0))
	TownPartsA.steps(k, 4.0, B, 1.8, false)
	k.pop()
	k.pop()
	k.smoke(Vector3(w * 0.22, B + H + rise + 0.6, 0))


## 主堡（部族寨）：高石台、兩層木樓、兩層微翹的石板大屋頂、門廊與獸角
static func palace(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 16.0)
	var d: float = o.get("d", 11.0)
	const B := 1.6
	var hd := d * 0.5
	k.frustum(L.RUBBLE, Vector2(-w * 0.5 - 1.3, -hd - 1.3), Vector2(w * 0.5 + 1.3, hd + 1.3), -1.0, Vector2(-w * 0.5 - 0.9, -hd - 0.9), Vector2(w * 0.5 + 0.9, hd + 0.9), B, STONE)
	_storey(k, w, d, B, 3.9, "small", 4.0)
	k.col_box(Vector3(-w * 0.5, B, -hd), Vector3(w * 0.5, B + 8.0, hd))
	var w2 := w * 0.70
	var d2 := d * 0.66
	TownPartsB._skirt(k, w2 + 0.2, d2 + 0.2, B + 3.6, (w - w2) * 0.5 + 1.2, 2.2, 0.45)
	_storey(k, w2, d2, B + 5.5, 2.9, "small")
	TownPartsB._roof(k, w2, d2, B + 8.4, 3.9, 1.5, 0.52, 0.6)
	var top := B + 8.4 + 3.9
	for s: float in [-1.0, 1.0]:
		k.push_at(Vector3(s * w2 * 0.30, top - 0.3, 0), 90.0)
		TownPartsT.horns(k, Vector3.ZERO, 0.9)
		k.pop()
	# 門廊
	k.push_at(Vector3(0, 0, hd))
	k.box(L.RUBBLE, Vector3(-2.9, -1.0, 0.5), Vector3(2.9, B, 3.2), STONE, -1, "-y-z")
	k.col_box(Vector3(-2.9, -0.5, 0.5), Vector3(2.9, B, 3.2))
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * 2.4 - 0.2, B, 2.6), Vector3(s * 2.4 + 0.2, B + 3.3, 3.0), LOG, 1)
		k.col_cyl(Vector3(s * 2.4, B, 2.8), 0.25, 3.2)
		TownPartsT.cloth(k, Vector3(s * 4.3 - 0.5, B + 3.5, 0.26), 1.0, 2.7, Vector3.RIGHT, 2)
	k.box(L.WOOD, Vector3(-2.8, B + 3.2, 2.6), Vector3(2.8, B + 3.5, 3.0), LOG, 0)
	k.push_at(Vector3(0, 0, 0.9), 90.0)
	k.gable(L.SLATE, 5.4, 5.4, B + 3.5, 2.1, 0.5, 0.16)
	k.pop()
	k.tri(L.PLANK, Vector3(-2.7, B + 3.5, 2.8), Vector3(2.7, B + 3.5, 2.8), Vector3(0, B + 5.6, 2.8), Vector3.BACK, Vector2(-2.7, 0), Vector2(2.7, 0), Vector2(0, -2.1), PLANKS)
	TownPartsT.horns(k, Vector3(0, B + 4.0, 2.95), 1.2)
	k.decor("arch_door", Vector3(0, B + 1.5, 0.18), Vector3.RIGHT, 1.0)
	k.push_at(Vector3(0, 0, 3.2))
	TownPartsA.steps(k, 4.4, B, 3.0)
	k.pop()
	k.pop()
	k.smoke(Vector3(-w * 0.3, top - 2.0, -1.5))


## 鐵匠棚：後牆是石頭、粗煙囪、前面敞開，裡面爐火
static func smithy(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 6.4)
	var d: float = o.get("d", 5.0)
	var hw := w * 0.5
	var hd := d * 0.5
	k.box(L.PAVE, Vector3(-hw - 0.2, -0.4, -hd - 0.2), Vector3(hw + 0.2, 0.08, hd + 0.3), Color(0.6, 0.6, 0.62), -1, "-y")
	k.box(L.RUBBLE, Vector3(-hw, 0, -hd), Vector3(hw, 2.9, -hd + 0.4), STONE, -1, "-y")
	k.col_box(Vector3(-hw, 0, -hd), Vector3(hw, 2.9, -hd + 0.4))
	k.box(L.RUBBLE, Vector3(-hw, 0, -hd), Vector3(-hw + 0.4, 2.9, hd * 0.2), STONE, -1, "-y")
	k.col_box(Vector3(-hw, 0, -hd), Vector3(-hw + 0.4, 2.9, hd * 0.2))
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * (hw - 0.15) - 0.14, 0, hd - 0.3), Vector3(s * (hw - 0.15) + 0.14, 2.9, hd), LOG, 1)
		k.col_cyl(Vector3(s * (hw - 0.15), 0, hd - 0.15), 0.18, 2.8)
	k.box(L.WOOD, Vector3(-hw, 2.7, hd - 0.3), Vector3(hw, 2.95, hd), LOG, 0)
	k.gable(L.SLATE, w + 0.8, d, 2.9, d * 0.42, 0.6, 0.16)
	for s: float in [-1.0, 1.0]:
		k.tri(L.PLANK, Vector3(s * hw, 2.9, -hd), Vector3(s * hw, 2.9, hd), Vector3(s * hw, 2.9 + d * 0.42, 0), Vector3(s, 0, 0), Vector2(-hd, 0), Vector2(hd, 0), Vector2(0, -d * 0.42), PLANKS)
	k.box(L.RUBBLE, Vector3(-hw * 0.55 - 0.7, 0, -hd - 0.3), Vector3(-hw * 0.55 + 0.7, 6.4, -hd + 1.0), STONE * 0.92, -1, "-y")
	k.box(L.RUBBLE, Vector3(-hw * 0.55 - 0.82, 6.4, -hd - 0.42), Vector3(-hw * 0.55 + 0.82, 6.65, -hd + 1.12), STONE * 1.1)
	k.smoke(Vector3(-hw * 0.55, 6.8, -hd + 0.35))
	k.push_at(Vector3(-0.2, 0.08, -0.3))
	TownPartsA.forge(k, {})
	k.pop()
	k.box(L.RUBBLE, Vector3(-hw * 0.55 - 0.8, 0.08, -hd + 0.4), Vector3(-hw * 0.55 + 0.8, 1.0, -hd + 1.7), STONE * 0.8, -1, "-y")
	k.col_box(Vector3(-hw * 0.55 - 0.8, 0.0, -hd + 0.4), Vector3(-hw * 0.55 + 0.8, 1.2, -hd + 1.7))
	var f := TownFx.fire(0.6, true)
	f.position = k.xf * Vector3(-hw * 0.55, 1.05, -hd + 1.1)
	k.extra.append(f)


## 塊煉爐：黏土糊的矮胖豎爐，底下開口有火，旁邊礦石與炭
static func bloomery(k: TownKit, _o: Dictionary) -> void:
	k.cyl(L.PLASTER, Vector3(0, -0.2, 0), 1.05, 0.72, 1.5, 10, Color(0.62, 0.42, 0.30), false)
	k.cyl(L.PLASTER, Vector3(0, 1.3, 0), 0.72, 0.58, 0.9, 10, Color(0.56, 0.38, 0.28), false)
	k.cyl(L.ROCK, Vector3(0, 2.15, 0), 0.60, 0.60, 0.05, 10, Color(0.15, 0.10, 0.09))
	k.box(L.ROCK, Vector3(-0.34, 0, 0.6), Vector3(0.34, 0.55, 1.06), Color(0.12, 0.08, 0.07))
	k.col_cyl(Vector3.ZERO, 1.05, 2.0)
	for i in 14:
		k.blob(L.ROCK, Vector3(k.rng.randf_range(1.3, 2.3), 0.1 + k.rng.randf() * 0.25, k.rng.randf_range(-0.6, 0.6)), Vector3.ONE * k.rng.randf_range(0.14, 0.26), Color(0.62, 0.36, 0.26) if i % 2 == 0 else Color(0.16, 0.15, 0.16), 6, 4)
	k.smoke(Vector3(0, 2.3, 0))
	var f := TownFx.fire(0.35, true)
	f.position = k.xf * Vector3(0, 0.1, 1.05)
	k.extra.append(f)


## 炭窯：覆土的圓堆，頂上冒煙，旁邊堆著原木
static func kiln(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 2.3)
	k.blob(L.SOIL, Vector3(0, 0, 0), Vector3(r, r * 0.82, r), Color(0.52, 0.44, 0.38), 14, 7)
	for i in 12:
		var a := TAU * i / 12.0
		k.beam(Vector3(sin(a) * r * 1.02, 0.0, cos(a) * r * 1.02), Vector3(sin(a) * r * 0.62, r * 0.60, cos(a) * r * 0.62), 0.16, 0.16, LOG * 0.6)
	k.cyl(L.ROCK, Vector3(0, r * 0.76, 0), 0.32, 0.26, 0.22, 8, Color(0.2, 0.16, 0.14))
	k.smoke(Vector3(0, r * 0.95, 0))
	k.smoke(Vector3(r * 0.5, r * 0.6, 0.3))
	k.col_cyl(Vector3.ZERO, r, 1.6)


static func logs(k: TownKit, o: Dictionary) -> void:
	TownPartsC.logs(k, o)


static func shed(k: TownKit, o: Dictionary) -> void:
	TownPartsD.shed(k, o)


## 獸角柱：路口、門前的部落標記
static func horn_post(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 3.4)
	k.cyl(L.RUBBLE, Vector3(0, -0.2, 0), 0.55, 0.40, 0.5, 7, STONE)
	k.box(L.WOOD, Vector3(-0.17, 0, -0.17), Vector3(0.17, h, 0.17), LOG, 1)
	for y: float in [0.8, h - 0.7]:
		k.box(L.ROCK, Vector3(-0.2, y, -0.2), Vector3(0.2, y + 0.14, 0.2), IRON)
	TownPartsT.horns(k, Vector3(0, h - 0.1, 0), 1.0)
	TownPartsT.cloth(k, Vector3(-0.38, h - 0.65, 0.22), 0.76, 1.4, Vector3.RIGHT, 1)
	k.col_cyl(Vector3.ZERO, 0.3, 2.0)


## 掛盔甲的架子
static func armor_rack(k: TownKit, _o: Dictionary) -> void:
	for x: float in [-0.9, 0.0, 0.9]:
		k.box(L.WOOD, Vector3(x - 0.05, 0, -0.05), Vector3(x + 0.05, 1.7, 0.05), LOG, 1)
		k.box(L.WOOD, Vector3(x - 0.36, 1.30, -0.05), Vector3(x + 0.36, 1.40, 0.05), LOG, 0)
		k.frustum(L.METAL, Vector2(x - 0.24, -0.15), Vector2(x + 0.24, 0.17), 0.62, Vector2(x - 0.34, -0.17), Vector2(x + 0.34, 0.19), 1.38, Color(0.62, 0.62, 0.66), false)
		k.blob(L.METAL, Vector3(x, 1.72, 0), Vector3(0.17, 0.20, 0.19), Color(0.70, 0.70, 0.74), 8, 5)
		k.box(L.WOOD, Vector3(x - 0.3, 0, -0.25), Vector3(x + 0.3, 0.08, 0.25), LOG, 0)
	k.col_box(Vector3(-1.3, 0, -0.3), Vector3(1.3, 1.8, 0.3))
