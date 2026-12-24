class_name TownPartsM
extends RefCounted
## 裂海山嶺諸部的零件：灰毛石城牆與扶壁、階梯山牆石屋、山城主堡、石橋與棧道。屋頂是灰褐色石板，不用藍色（Leo 2026-12-23）。
## 設計依據：海岸山地聚落共通的乾砌石牆、石板頂、階梯山牆與梯台，以及 Leo 2026-12-23 的據點概念圖；主堡的組合是原創，沒有照任何一座真實城堡。
## 寫法同 TownPartsA：函式 (k, o)、地面 y = 0、正面朝 +Z。民房沿用 A 國的骨架換材質；碼頭、船、曬魚架沿用 D 國。

const L := TownKit.L
const OWN := ["wall", "wall_stairs", "tower", "gate", "hall", "keep", "bridge", "fence", "net_rack", "crane"]
const FROM_D := ["dock", "boat", "fishrack", "reeds", "granary", "shed"]
const STONE := Color.WHITE
const TRIM := Color(1.12, 1.10, 1.06)
const LOG := TownPartsT.LOG


static func build(id: String, k: TownKit, o: Dictionary) -> void:
	k.stone = Color(0.80, 0.79, 0.77)
	k.remap = {L.SLATE: L.SLAB, L.TILE: L.SLAB, L.ASHLAR: L.RUBBLE, L.BRICK: L.RUBBLE}
	k.tints = {L.SLAB: Color(0.80, 0.73, 0.66), L.SHAKE: Color(0.84, 0.78, 0.72)}
	k.smoky = true
	if id in OWN:
		Callable(TownPartsM, id).call(k, o)
	elif id in FROM_D:
		TownPartsD.build(id, k, o)
	elif id in ["house", "stable", "barn", "well"]:
		if id == "house" and not o.has("wall"):
			o["wall"] = "stone"
		if id in ["stable", "barn"] and not o.has("roof"):
			o["roof"] = "shake"
		TownPartsA.build(id, k, o)
	else:
		TownPartsT.build(id, k, o)


## 石牆：下寬上窄、外側扶壁、城垛。hoard = 走道上有木造遮廊
static func wall(k: TownKit, o: Dictionary) -> void:
	var hl: float = o["ln"] * 0.5
	var h: float = o.get("h", 6.0)
	var deep: float = o.get("deep", 2.0)            # 牆腳往下埋多深（牆在崖邊時加深）
	k.frustum(L.RUBBLE, Vector2(-hl, -1.75), Vector2(hl, 1.1), -deep, Vector2(-hl, -1.15), Vector2(hl, 1.1), h, STONE)
	k.box(L.PAVE, Vector3(-hl, h - 0.05, -1.1), Vector3(hl, h + 0.01, 1.08), Color(0.8, 0.8, 0.8), -1, "-y-x+x-z+z")
	k.box(L.RUBBLE, Vector3(-hl, h - 0.45, -1.42), Vector3(hl, h - 0.05, -1.1), TRIM, -1, "+z")
	k.box(L.RUBBLE, Vector3(-hl, h - 0.28, 1.0), Vector3(hl, h + 0.02, 1.22), TRIM, -1, "-z")
	k.crenels(L.RUBBLE, -hl, hl, h, -1.12, 0.46, STONE)
	k.col_box(Vector3(-hl, h, -1.4), Vector3(hl, h + 2.2, -0.88))
	var n := maxi(int(hl * 2.0 / 5.0), 1)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * hl * 2.0 / n
		k.frustum(L.RUBBLE, Vector2(x - 0.65, -2.6), Vector2(x + 0.65, -1.2), -deep, Vector2(x - 0.5, -1.5), Vector2(x + 0.5, -1.1), h * 0.74, STONE * 0.94)
		if k.rng.randf() < 0.35:
			k.decor("ivy", Vector3(x + 2.0, 1.6, 1.14), Vector3.RIGHT, 1.5, Color(0.86, 0.9, 0.8))
	TownPartsT.walk_rail(k, o, h, 0.98)
	if o.get("hoard", false):
		TownPartsA._hoard(k, hl, h, 1.1)


static func wall_stairs(k: TownKit, o: Dictionary) -> void:
	TownPartsA.wall_stairs(k, o)


## 塔：shape "square"／"round"；top "crenel"／"cone"／"hip"；flag 掛部落旗
static func tower(k: TownKit, o: Dictionary) -> void:
	var fl: bool = o.get("flag", false)
	o["flag"] = false
	TownPartsA.tower(k, o)
	k.frustum(L.RUBBLE, Vector2(-1, -1) * (o.get("r", 3.2) * 1.05), Vector2(1, 1) * (o.get("r", 3.2) * 1.05), -float(o.get("deep", 2.0)), Vector2(-1, -1) * (o.get("r", 3.2) * 0.8), Vector2(1, 1) * (o.get("r", 3.2) * 0.8), 0.5, STONE * 0.9, false)
	if fl:
		var up: float = o.get("h", 11.0) + (0.4 if o.get("top", "crenel") == "crenel" else 2.0 + float(o.get("roof_h", float(o.get("r", 3.2)) * 2.3)))
		k.push_at(Vector3(0, up, 0))
		TownPartsT.flag(k, {"h": 4.0, "bare": true})
		k.pop()


## 城門：兩座方塔夾拱門，塔面垂部落長旗。城內 +Z、城外 −Z
static func gate(k: TownKit, o: Dictionary) -> void:
	var gap: float = o.get("gap", 7.0)
	var r: float = o.get("r", 2.6)
	var h: float = o.get("h", 10.0)
	var wh: float = o.get("wall_h", 6.0) + 1.4
	for s: float in [-1.0, 1.0]:
		k.push_at(Vector3(s * (gap * 0.5 + r), 0, 0))
		tower(k, {"r": r, "h": h, "top": "crenel", "deep": o.get("deep", 2.0)})
		for d: float in [0.0, 180.0]:
			k.push_at(Vector3.ZERO, d)
			k.beam(Vector3(-0.75, h * 0.86, r + 0.14), Vector3(0.75, h * 0.86, r + 0.14), 0.09, 0.09, LOG)
			TownPartsT.cloth(k, Vector3(-0.62, h * 0.86, r + 0.17), 1.24, 3.8, Vector3.RIGHT, 1)
			k.pop()
		k.pop()
	k.arch_wall(L.RUBBLE, gap + 0.4, wh, 3.9, 4.8, 3.0, 5.1, STONE)
	for d: float in [0.0, 180.0]:
		k.push_at(Vector3.ZERO, d)
		k.box(L.RUBBLE, Vector3(-gap * 0.5, wh - 0.3, 1.9), Vector3(gap * 0.5, wh, 2.15), TRIM)
		k.crenels(L.RUBBLE, -gap * 0.5, gap * 0.5, wh, 1.8, 0.42, STONE)
		k.pop()
	for i in 11:                                    # 收上去的鐵柵
		k.box(L.ROCK, Vector3(-2.3 + i * 0.46 - 0.05, 3.9, -0.05), Vector3(-2.3 + i * 0.46 + 0.05, 5.2, 0.05), TownKit.IRON, -1, "-y+y")
	k.box(L.ROCK, Vector3(-2.35, 4.4, -0.06), Vector3(2.35, 4.52, 0.06), TownKit.IRON)
	for s: float in [-1.0, 1.0]:
		k.box(L.PLANK, Vector3(minf(s * 2.4, s * 2.24), 0, 0.3), Vector3(maxf(s * 2.4, s * 2.24), 3.0, 2.8), Color(0.78, 0.72, 0.66))


## 階梯山牆：在 x 這個平面，跨距 span、從 y 起高 rise
static func _stepped(k: TownKit, x: float, span: float, y: float, rise: float) -> void:
	const N := 5
	for i in N:
		var hw := span * 0.5 * (1.0 - float(i) / N) + 0.28
		k.box(L.RUBBLE, Vector3(x - 0.3, y + rise * i / N - 0.02, -hw), Vector3(x + 0.3, y + rise * (i + 1) / N + 0.42, hw), STONE, -1, "-y")
		for s: float in [-1.0, 1.0]:
			var hn := span * 0.5 * (1.0 - float(i + 1) / N) + 0.28
			k.box(L.RUBBLE, Vector3(x - 0.36, y + rise * (i + 1) / N + 0.42, minf(s * hw, s * hn)), Vector3(x + 0.36, y + rise * (i + 1) / N + 0.52, maxf(s * hw, s * hn)), TRIM)


## 階梯山牆的石造大屋：長邊朝 +Z，左邊一座小翼、兩支煙囪
static func hall(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 14.0)
	var d: float = o.get("d", 8.4)
	var h: float = o.get("h", 6.0)
	var hw := w * 0.5
	var hd := d * 0.5
	k.box(L.RUBBLE, Vector3(-hw - 0.25, -1.4, -hd - 0.25), Vector3(hw + 0.25, 0.5, hd + 0.25), STONE * 0.86, -1, "-y")
	k.box(L.RUBBLE, Vector3(-hw, 0.0, -hd), Vector3(hw, h, hd), STONE, -1, "-y+y")
	k.col_box(Vector3(-hw - 0.2, -0.5, -hd - 0.2), Vector3(hw + 0.2, h, hd + 0.2))
	var rise := d * 0.66
	k.gable(L.SLATE, w - 0.4, d, h, rise, 0.35, 0.18)
	for s: float in [-1.0, 1.0]:
		_stepped(k, s * hw, d, h, rise)
		k.box(L.RUBBLE, Vector3(s * hw - 0.5, h + rise, -0.5), Vector3(s * hw + 0.5, h + rise + 1.5, 0.5), STONE * 0.94, -1, "-y")
		k.push_at(Vector3(s * hw, 0, 0), s * 90.0)
		k.decor("gothic", Vector3(0, h * 0.62, 0.32), Vector3.RIGHT, 1.2)
		k.decor("small", Vector3(0, h + rise * 0.42, 0.33))
		k.pop()
	k.smoke(Vector3(hw, h + rise + 1.6, 0))
	for z: float in [1.0, -1.0]:
		k.push_at(Vector3.ZERO, 0.0 if z > 0.0 else 180.0)
		for i in 4:
			var x: float = [-0.40, -0.23, 0.23, 0.40][i] * w
			k.decor("stone_window", Vector3(x, 1.8, hd + 0.02))
			k.decor("stone_window", Vector3(x, h * 0.74, hd + 0.02))
		k.pop()
	# 門口：石造小門廊
	k.box(L.RUBBLE, Vector3(-1.9, -0.6, hd), Vector3(1.9, 3.6, hd + 1.3), STONE * 1.05, -1, "-y-z")
	k.col_box(Vector3(-1.9, 0, hd), Vector3(1.9, 3.6, hd + 1.3))
	k.push_at(Vector3(0, 0, hd + 0.4), 90.0)
	k.gable(L.SLATE, 1.7, 3.8, 3.6, 1.7, 0.25, 0.14)
	k.pop()
	k.tri(L.RUBBLE, Vector3(-1.9, 3.6, hd + 1.28), Vector3(1.9, 3.6, hd + 1.28), Vector3(0, 5.3, hd + 1.28), Vector3.BACK, Vector2(-1.9, 0), Vector2(1.9, 0), Vector2(0, -1.7), STONE)
	k.decor("arch_door", Vector3(0, 1.5, hd + 1.31))
	for s: float in [-1.0, 1.0]:
		TownPartsT.cloth(k, Vector3(s * 2.75 - 0.42, h - 0.6, hd + 0.08), 0.84, 2.6, Vector3.RIGHT, 1)


## 主堡：高石樓、四角挑出的小圓塔、階梯山牆、木造挑樓；門在 +Z
static func keep(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 12.0)
	var d: float = o.get("d", 10.0)
	var h: float = o.get("h", 13.0)
	var hw := w * 0.5
	var hd := d * 0.5
	k.frustum(L.RUBBLE, Vector2(-hw - 0.7, -hd - 0.7), Vector2(hw + 0.7, hd + 0.7), -float(o.get("deep", 1.5)), Vector2(-hw, -hd), Vector2(hw, hd), 2.6, STONE * 0.94)
	k.box(L.RUBBLE, Vector3(-hw, 2.6, -hd), Vector3(hw, h, hd), STONE, -1, "-y")
	k.col_box(Vector3(-hw, 0, -hd), Vector3(hw, h, hd))
	k.box(L.RUBBLE, Vector3(-hw - 0.12, h * 0.5, -hd - 0.12), Vector3(hw + 0.12, h * 0.5 + 0.25, hd + 0.12), TRIM)
	k.box(L.RUBBLE, Vector3(-hw - 0.3, h - 0.3, -hd - 0.3), Vector3(hw + 0.3, h + 0.1, hd + 0.3), TRIM)
	for side in 4:
		var fw := hw if side % 2 == 0 else hd
		var fd := hd if side % 2 == 0 else hw
		k.push_at(Vector3.ZERO, side * 90.0)
		k.crenels(L.RUBBLE, -fw, fw, h + 0.1, fd, 0.4, STONE)
		for y: float in [h * 0.36, h * 0.62, h * 0.84]:
			for s: float in [-0.5, 0.5]:
				if y > h * 0.4 or side != 0:
					k.decor("stone_window" if y > h * 0.5 else "slit", Vector3(s * fw, y, fd + 0.03))
		k.pop()
	var rise := (d - 2.4) * 0.72
	k.box(L.RUBBLE, Vector3(-hw + 1.3, h, -hd + 1.2), Vector3(hw - 1.3, h + 1.5, hd - 1.2), STONE, -1, "-y")
	k.gable(L.SLATE, w - 2.9, d - 2.4, h + 1.5, rise, 0.3, 0.18)
	for s: float in [-1.0, 1.0]:
		_stepped(k, s * (hw - 1.3), d - 2.4, h + 1.5, rise)
		for z: float in [-1.0, 1.0]:
			k.push_at(Vector3(s * hw, 0, z * hd))
			k.cyl(L.RUBBLE, Vector3(0, h - 3.6, 0), 0.25, 1.15, 1.2, 10, STONE * 0.9, false)
			k.cyl(L.RUBBLE, Vector3(0, h - 2.4, 0), 1.15, 1.15, 4.6, 10, STONE, false)
			k.cyl(L.SLATE, Vector3(0, h + 2.1, 0), 1.45, 0.0, 2.5, 10)
			k.decor("slit", Vector3(0, h + 0.4, 1.12 * z), Vector3(z, 0, 0), 0.9)
			k.pop()
	k.box(L.RUBBLE, Vector3(hw - 2.1, h + 1.5, -0.7), Vector3(hw - 0.7, h + rise + 3.2, 0.7), STONE * 0.94, -1, "-y")
	k.smoke(Vector3(hw - 1.4, h + rise + 3.4, 0))
	# 木造挑樓（右側）
	k.push_at(Vector3(hw * 0.42, h * 0.40, hd))
	k.box(L.PLANK, Vector3(-1.7, 0, 0), Vector3(1.7, 2.5, 1.6), Color(0.86, 0.78, 0.70))
	for x: float in [-1.6, 0.0, 1.6]:
		k.beam(Vector3(x, -1.4, 0), Vector3(x, 0, 1.4), 0.16, 0.16, LOG)
		k.box(L.WOOD, Vector3(x - 0.1, 0, 1.5), Vector3(x + 0.1, 2.5, 1.68), LOG, 1)
	k.decor("small", Vector3(-0.8, 1.4, 1.62))
	k.decor("small", Vector3(0.8, 1.4, 1.62))
	k.slab(L.SHAKE, Vector3(-2.0, 2.35, 2.0), Vector3(2.0, 2.35, 2.0), Vector3(2.0, 3.6, 0), Vector3(-2.0, 3.6, 0), 0.14)
	k.pop()
	k.push_at(Vector3(-hw * 0.35, 0, hd + 0.35))
	k.box(L.RUBBLE, Vector3(-1.6, -0.6, -0.4), Vector3(1.6, 3.5, 0.6), TRIM, -1, "-y-z")
	k.decor("arch_door", Vector3(0, 1.5, 0.62))
	k.col_box(Vector3(-1.6, 0, -0.4), Vector3(1.6, 3.5, 0.6))
	TownPartsT.cloth(k, Vector3(-0.7, h * 0.5 - 0.25, -0.28), 1.4, 2.5, Vector3.RIGHT, 1)
	k.pop()
	k.push_at(Vector3(-hw + 2.0, h + rise + 1.5, 0))
	TownPartsT.flag(k, {"h": 4.2, "bare": true})
	k.pop()


## 橋：走起來跟 B 國的微拱木橋一樣（高度公式共用）；stone = 石拱橋：下面橋墩與拱、兩側石矮牆
static func bridge(k: TownKit, o: Dictionary) -> void:
	if not o.get("stone", false):
		TownPartsB.bridge(k, o)
		return
	var ln: float = o.get("ln", 9.0)
	var hw: float = float(o.get("w", 3.6)) * 0.5
	var deep: float = o.get("deep", 5.0)
	k.remap = k.remap.merged({L.PLANK: L.PAVE, L.WOOD: L.RUBBLE}, true)
	TownPartsB.bridge(k, o)
	const N := 10
	for i in N:
		var x0 := (float(i) / N - 0.5) * ln
		var x1 := (float(i + 1) / N - 0.5) * ln
		var a := 0.06 + 0.62 * sin(PI * i / N)
		var b := 0.06 + 0.62 * sin(PI * (i + 1) / N)
		# 拱腹：中間高、兩端插進岸裡
		var ua := -deep + (deep - 1.0) * sqrt(maxf(1.0 - pow((float(i) / N - 0.5) * 2.3, 2.0), 0.0))
		var ub := -deep + (deep - 1.0) * sqrt(maxf(1.0 - pow((float(i + 1) / N - 0.5) * 2.3, 2.0), 0.0))
		for s: float in [-1.0, 1.0]:
			var z := s * (hw + 0.42)
			k.quad(L.RUBBLE, [Vector3(x0, ua, z), Vector3(x1, ub, z), Vector3(x1, b + 1.0, z), Vector3(x0, a + 1.0, z)], Vector3(0, 0, s), [Vector2(x0, -ua), Vector2(x1, -ub), Vector2(x1, -b - 1.0), Vector2(x0, -a - 1.0)], STONE)
			k.quad(L.RUBBLE, [Vector3(x0, a, s * hw), Vector3(x1, b, s * hw), Vector3(x1, b + 1.0, s * hw), Vector3(x0, a + 1.0, s * hw)], Vector3(0, 0, -s), [Vector2(x0, 0), Vector2(x1, 0), Vector2(x1, -1.0), Vector2(x0, -1.0)], STONE)
			k.quad(L.RUBBLE, [Vector3(x0, a + 1.0, s * hw), Vector3(x1, b + 1.0, s * hw), Vector3(x1, b + 1.0, z), Vector3(x0, a + 1.0, z)], Vector3.UP, [Vector2(x0, 0), Vector2(x1, 0), Vector2(x1, 0.42), Vector2(x0, 0.42)], TRIM)
		k.quad(L.RUBBLE, [Vector3(x0, ua, -hw - 0.42), Vector3(x1, ub, -hw - 0.42), Vector3(x1, ub, hw + 0.42), Vector3(x0, ua, hw + 0.42)], Vector3.DOWN, [Vector2(x0, 0), Vector2(x1, 0), Vector2(x1, 4), Vector2(x0, 4)], STONE * 0.6)


static func fence(k: TownKit, o: Dictionary) -> void:
	TownPartsT.fence(k, o)


## 晾魚網的架子
static func net_rack(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 4.0)
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * w * 0.5, -0.2, 0), Vector3(s * w * 0.5, 2.2, 0), 0.12, 0.12, LOG)
	k.beam(Vector3(-w * 0.5 - 0.2, 2.1, 0), Vector3(w * 0.5 + 0.2, 2.1, 0), 0.10, 0.10, LOG)
	var c := Color(0.50, 0.44, 0.34)
	var n := roundi(w / 0.24)
	for i in n + 1:
		var x := (float(i) / n - 0.5) * w * 0.94
		for q: float in [-0.5, 0.5]:
			k.beam(Vector3(x, 2.1, 0), Vector3(x + q * 0.5, 0.55 + 0.35 * absf(x) / w, 0.12), 0.025, 0.025, c)
	for i in 5:
		k.beam(Vector3(-w * 0.47, 1.9 - i * 0.28, 0.03), Vector3(w * 0.47, 1.9 - i * 0.28, 0.03), 0.02, 0.02, c)
	k.col_box(Vector3(-w * 0.5, 0, -0.15), Vector3(w * 0.5, 1.8, 0.2))


## 吊貨的木架（碼頭、梯台邊）
static func crane(k: TownKit, _o: Dictionary) -> void:
	k.beam(Vector3(0, -0.3, 0), Vector3(0, 4.4, 0), 0.26, 0.26, LOG)
	k.beam(Vector3(0, 4.2, -0.8), Vector3(0, 4.6, 2.6), 0.18, 0.2, LOG)
	k.beam(Vector3(0, 2.6, 0), Vector3(0, 4.35, 1.5), 0.14, 0.14, LOG)
	k.beam(Vector3(0, 4.55, 2.45), Vector3(0, 1.3, 2.45), 0.03, 0.03, Color(0.8, 0.74, 0.6))
	k.box(L.PLANK, Vector3(-0.4, 0.6, 2.05), Vector3(0.4, 1.3, 2.85), LOG)
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * 0.9, -0.1, 0), Vector3(0, 1.5, 0), 0.13, 0.13, LOG)
	k.col_cyl(Vector3.ZERO, 0.35, 3.0)
	k.col_box(Vector3(-0.4, 0.4, 2.05), Vector3(0.4, 1.4, 2.85))
