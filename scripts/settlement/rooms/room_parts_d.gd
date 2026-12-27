class_name RoomPartsD
extends RefCounted
## D 國（斯卡德海姆王國）室內專屬的零件；名稱寫進 OWN 就優先於 RoomParts 的同名零件。寫法同 RoomParts：地面 y = 0、正面朝 +Z、靠牆零件的牆面是 z = 0。
## 又高又長的木造長屋：屋架像倒過來的船底、中央長火塘、盡頭高座，牆上圓盾、戰斧與船具。跟 C 國低矮的灰岩廳要一眼分得出來。
## 照 Leo 2026-12-25 的概念圖方向；圖案、獸首都是原創，不用牛角盔與盧恩文字。
## 外殼（SHELL）讀格局的這些欄位：frame "posts" 兩排內柱（預設）／"hull" 沒有內柱、肋材從地板彎上去；px 內柱離中線多遠（＝ col_x）；
##   col_z 屋架的位置；smoke 屋頂煙口的 z；ship 樑下吊的長船；logs 疊木牆；bones 屋架換成鯨骨

const L := TownKit.L
const OWN := ["post", "ribfoot", "beast", "longfire", "firering", "highseat", "shield", "shields", "axes", "spears", "oars", "net", "ropes", "prow", "prowgate", "hanging",
	"board", "bench", "counter", "kegs", "shelf", "sconce", "chest", "whale", "bunk", "screen", "fish", "loom", "anchor", "mapboard", "stone", "ore", "stump", "treasure", "peat", "hide", "furrug"]
const SHELL := ["roof", "wall"]
const LOG := Color(0.78, 0.68, 0.56)
const PLANKS := Color(0.78, 0.70, 0.60)
const TABLE := Color(1.24, 1.06, 0.82)         # 刷過的桌面，比地板亮才看得出來
const STONE := Color(0.76, 0.74, 0.72)
const BONE := Color(0.90, 0.86, 0.74)
const RED := Color(0.34, 0.09, 0.075)          # 暗紅
const STEEL := Color(0.44, 0.45, 0.49)        # 鐵灰
const ROPE := Color(0.76, 0.64, 0.44)
const OCHRE := Color(0.46, 0.31, 0.14)
const FUR := Color(0.66, 0.56, 0.45)
const DOOR_W := 2.7
const DOOR_H := 2.9


# ---------------------------------------------------------------------------
# 外殼：牆與屋頂
# ---------------------------------------------------------------------------
## 屋頂內側離中線 x 的高度：靠牆陡、往屋脊收，像倒過來的船底
static func roof_y(x: float, r: Dictionary) -> float:
	var t := clampf(absf(x) / (float(r["w"]) * 0.5), 0.0, 1.0)
	return float(r["h"]) + float(r["rise"]) * (1.0 - pow(t, 1.35))


static func wall(k: TownKit, r: Dictionary, side: String) -> void:
	var gable := side in ["n", "s"]
	var hl: float = float(r["w"] if gable else r["d"]) * 0.5
	var h: float = r["h"]
	var top := h + float(r["rise"])
	k.col_box(Vector3(-hl - 0.6, 0, -0.6), Vector3(hl + 0.6, maxf(h, 4.0), 0.0))
	if gable:
		const N := 16
		for i in N:
			var a := -hl + hl * 2.0 * i / N
			var b := -hl + hl * 2.0 * (i + 1) / N
			var ya := roof_y(a, r)
			var yb := roof_y(b, r)
			k.quad(L.PLANK, [Vector3(a, 0, 0), Vector3(b, 0, 0), Vector3(b, yb, 0), Vector3(a, ya, 0)], Vector3.BACK, [Vector2(a, 0), Vector2(b, 0), Vector2(b, -yb), Vector2(a, -ya)], PLANKS * 0.84)
		for x: float in [-0.7, -0.36, 0.36, 0.7]:
			k.box(L.WOOD, Vector3(x * hl - 0.17, 0, 0), Vector3(x * hl + 0.17, roof_y(x * hl, r), 0.16), LOG * 0.86, 1, "-z")
		k.box(L.WOOD, Vector3(-0.17, h, 0), Vector3(0.17, top, 0.14), LOG * 0.86, 1, "-z")
		for f: float in [0.0, 0.5]:
			var half := hl * pow(1.0 - f, 1.0 / 1.35)
			k.box(L.WOOD, Vector3(-half, h + (top - h) * f - 0.15, 0), Vector3(half, h + (top - h) * f + 0.15, 0.24), LOG * 0.94, 0, "-z")
	else:
		RoomShell._face(k, L.PLANK, hl, 0, h, PLANKS * 0.88)
		var n := maxi(roundi(hl * 2.0 / 3.4), 1)
		if r.get("logs", false):
			var m := roundi(h / 0.34)
			for i in m:
				k.beam(Vector3(-hl, (i + 0.5) * h / m, 0.02), Vector3(hl, (i + 0.5) * h / m, 0.02), 0.22, h / m - 0.05, LOG * k.rng.randf_range(0.70, 0.90))
		RoomShell._posts(k, hl, n, 0, h, LOG * 0.84, 0.17)
		k.box(L.WOOD, Vector3(-hl, h - 0.24, 0), Vector3(hl, h + 0.12, 0.3), LOG * 0.94, 0, "-z")
	k.box(L.RUBBLE, Vector3(-hl, 0, 0), Vector3(hl, 0.34, 0.14), STONE * 0.86, -1, "-y-z")
	if side == "s":
		_entrance(k)
	for e: Array in r.get("windows", {}).get(side, []):
		var s: float = e[3] if e.size() > 3 else 1.0
		var out := 0.13 if r.get("logs", false) and not gable else 0.0           # 疊木牆比較厚
		k.box(L.WOOD, Vector3(e[1] - 0.46 * s, e[2] - 0.5 * s, 0), Vector3(e[1] + 0.46 * s, e[2] + 0.5 * s, 0.08 + out), LOG * 0.6, 0, "-z")
		k.decor(e[0], Vector3(e[1], e[2], 0.09 + out), Vector3.RIGHT, s, RoomShell.GLASS)


## 大門：雕花門柱、鐵帶板門（關著，出入由場景的互動處理）
static func _entrance(k: TownKit) -> void:
	var g := DOOR_W * 0.5
	for q: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(q * (g + 0.24) - 0.24, 0, 0), Vector3(q * (g + 0.24) + 0.24, DOOR_H + 0.1, 0.34), LOG, 1, "-z")
		_knot(k, Vector3(q * (g + 0.24), 0.45, 0.35), 0.34, DOOR_H - 0.7)
		k.box(L.PLANK, Vector3(minf(0.02 * q, q * g), 0.02, 0.02), Vector3(maxf(0.02 * q, q * g), DOOR_H, 0.19), PLANKS * 0.66, -1, "-z")
		for y: float in [0.5, 1.45, 2.4]:
			k.box(L.METAL, Vector3(minf(q * 0.3, q * g), y, 0.19), Vector3(maxf(q * 0.3, q * g), y + 0.12, 0.23), STEEL, -1, "-z")
		k.box(L.METAL, Vector3(q * 0.2 - 0.05, 1.15, 0.19), Vector3(q * 0.2 + 0.05, 1.4, 0.27), STEEL * 1.4, -1, "-z")
	k.box(L.WOOD, Vector3(-g - 0.65, DOOR_H, 0), Vector3(g + 0.65, DOOR_H + 0.42, 0.42), LOG, 0, "-z")


## 屋頂內側的木板、桁條、屋架、煙口與漏下來的天光
static func roof(k: TownKit, r: Dictionary) -> void:
	var hw: float = float(r["w"]) * 0.5
	var hl: float = float(r["d"]) * 0.5
	var top := float(r["h"]) + float(r["rise"])
	var smoke: Array = r.get("smoke", [])
	const M := 7
	var nz := maxi(roundi(hl), 1)
	for s: float in [-1.0, 1.0]:
		for i in M:
			var xa := s * hw * (1.0 - float(i) / M)
			var xb := s * hw * (1.0 - float(i + 1) / M)
			var ya := roof_y(xa, r)
			var yb := roof_y(xb, r)
			var n := Vector3(-s * (yb - ya), -absf(xa - xb), 0).normalized()
			var e := Vector2(xa - xb, yb - ya).length()
			for j in nz:
				var za := -hl + hl * 2.0 * j / nz
				var zb := -hl + hl * 2.0 * (j + 1) / nz
				var hole := i == M - 1 and smoke.any(func(c: float) -> bool: return absf((za + zb) * 0.5 - c) < 1.05)
				k.quad(L.PLASTER if hole else L.PLANK, [Vector3(xa, ya, za), Vector3(xa, ya, zb), Vector3(xb, yb, zb), Vector3(xb, yb, za)], n,
					[Vector2(za, i * e), Vector2(zb, i * e), Vector2(zb, (i + 1) * e), Vector2(za, (i + 1) * e)], RoomShell.PAPER if hole else PLANKS * (0.60 + 0.06 * ((i + j) % 2)))
			if i == 2 or i == 4:
				k.beam(Vector3(xa, ya - 0.12, -hl), Vector3(xa, ya - 0.12, hl), 0.18, 0.22, LOG * 0.72)       # 桁條
	if r.has("ship"):                            # 吊在樑下的長船跟屋頂一起收，才不會擋住鏡頭
		var sh: Dictionary = r["ship"]
		k.push_at(Vector3(0, 0, sh["z"]), sh.get("turn", 0.0))
		hung_ship(k, sh)
		k.pop()
	k.beam(Vector3(0, top - 0.24, -hl), Vector3(0, top - 0.24, hl), 0.34, 0.44, LOG * 0.8)                    # 脊檁，像龍骨
	for z: float in smoke:
		var l := SpotLight3D.new()
		l.light_color = Color(0.80, 0.88, 1.0)
		l.light_energy = 5.0
		l.spot_range = top + 3.0
		l.spot_angle = 24.0
		l.spot_attenuation = 0.6
		l.transform = k.xf * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, top - 0.7, z))
		k.extra.append(l)
	var i := 0
	for z: float in r["col_z"]:
		k.push_at(Vector3(0, 0, z))
		_frame(k, r, BONE if r.get("bones", false) and i % 2 == 1 else LOG)
		k.pop()
		i += 1


static func _frame(k: TownKit, r: Dictionary, c: Color) -> void:
	var hw: float = float(r["w"]) * 0.5
	var h: float = r["h"]
	var top := h + float(r["rise"])
	var lay := L.PLASTER if c == BONE else L.WOOD
	if r.get("frame", "posts") == "hull":
		_rib(k, r, true, c)
		k.beam(Vector3(-hw * 0.5, roof_y(hw * 0.5, r) - 0.6, 0), Vector3(hw * 0.5, roof_y(hw * 0.5, r) - 0.6, 0), 0.24, 0.28, LOG * 0.82)
		return
	const N := 7
	for s: float in [-1.0, 1.0]:
		for i in N:
			var a := hw * (1.0 - float(i) / N)
			var b := hw * (1.0 - float(i + 1) / N)
			k.beam(Vector3(s * a, roof_y(a, r) - 0.18, 0), Vector3(s * b, roof_y(b, r) - 0.18, 0), 0.28, 0.34, LOG * 0.86)
	var px: float = r["col_x"]
	var py := post_h(r)
	var mid := h + (py - h) * 0.3
	for s: float in [-1.0, 1.0]:
		var pa := Vector3(s * px, mid, 0)
		for i in range(1, 7):
			var t := i / 6.0
			var q := Vector3(s * px * (1.0 - t), minf(lerpf(mid, top - 1.4, sin(t * PI * 0.5)), 99.0), 0)
			q.y = minf(q.y, roof_y(q.x, r) - 0.45)
			k.beam(pa, q, 0.26, 0.32, c * 0.96, lay)
			pa = q
		k.beam(Vector3(s * px, h + 0.1, 0), Vector3(s * hw, h + 0.1, 0), 0.24, 0.28, LOG * 0.86)
		var ca := Vector3(s * px, h - 1.0, 0)
		for i in range(1, 4):
			var t := i / 3.0
			var q := Vector3(s * lerpf(px, px + (hw - px) * 0.6, t), lerpf(h - 1.0, h, sin(t * PI * 0.5)), 0)
			k.beam(ca, q, 0.16, 0.2, LOG * 0.86)
			ca = q
	k.beam(Vector3(-px, py - 0.3, 0), Vector3(px, py - 0.3, 0), 0.26, 0.3, LOG * 0.82)
	k.beam(Vector3(0, py - 0.2, 0), Vector3(0, top - 0.3, 0), 0.22, 0.22, LOG * 0.82)
	for s: float in [-1.0, 1.0]:                 # 沿屋子長邊的彎撐，柱子之間像一排拱
		for q: float in [-1.0, 1.0]:
			k.beam(Vector3(s * px, py - 1.5, q * 0.1), Vector3(s * px, py - 0.25, q * 1.5), 0.16, 0.2, LOG * 0.8)


## 內柱的高度：頂到屋頂下面
static func post_h(r: Dictionary) -> float:
	return roof_y(r["col_x"], r) - 0.3


## 從地板彎到屋脊的大肋（frame "hull"）；upper = 牆頂以上那段（屬於屋頂），不然是以下那段
static func _rib(k: TownKit, r: Dictionary, upper: bool, c := LOG) -> void:
	var hw: float = float(r["w"]) * 0.5
	var h: float = r["h"]
	var lay := L.PLASTER if c == BONE else L.WOOD
	const N := 12
	for s: float in [-1.0, 1.0]:
		var prev := Vector3(s * (hw - 0.22), 0, 0)
		for i in range(1, N + 1):
			var t := float(i) / N
			var q := Vector3(s * (hw - 0.22) * cos(t * PI * 0.5) * (1.0 - 0.10 * sin(t * PI)), 0, 0)
			q.y = minf(lerpf(0.0, h + float(r["rise"]) - 0.5, pow(sin(t * PI * 0.5), 1.1)), roof_y(q.x, r) - 0.3)
			if ((prev.y + q.y) * 0.5 >= h) == upper:
				k.beam(prev, q, 0.32, 0.38, c * 0.94, lay)
			prev = q
		if not upper:
			k.col_box(Vector3(s * (hw - 0.4) - 0.3, 0, -0.2), Vector3(s * (hw - 0.4) + 0.3, 2.6, 0.2))


## frame "hull" 的肋材下半：放在每道屋架的 z；o 要帶整間的 w、h、rise
static func ribfoot(k: TownKit, o: Dictionary) -> void:
	_rib(k, o, false, BONE if o.get("bone", false) else LOG)


# ---------------------------------------------------------------------------
# 柱子與雕刻
# ---------------------------------------------------------------------------
## 粗圓柱：下段石墊、中段一圈圈交織雕紋；head = 柱上朝 +Z 伸出的獸首
static func post(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 6.0)
	var r: float = o.get("r", 0.3)
	k.cyl(L.RUBBLE, Vector3.ZERO, r + 0.2, r + 0.12, 0.24, 10, STONE)
	_round(k, r, h)
	k.col_cyl(Vector3.ZERO, r + 0.12, 5.0)
	if o.get("carve", true):
		for y: float in [0.72, 1.5, 2.28]:
			k.cyl(L.WOOD, Vector3(0, y - 0.05, 0), r + 0.06, r + 0.06, 0.09, 10, LOG * 0.62)
		k.cyl(L.WOOD, Vector3(0, 3.0, 0), r + 0.06, r + 0.06, 0.09, 10, LOG * 0.62)
		_wrap(k, 0.78, 1.44, r + 0.03)
		_wrap(k, 1.56, 2.22, r + 0.03)
		_wrap(k, 2.34, 2.98, r + 0.03)
	if o.get("head", false):
		k.push_at(Vector3(0, float(o.get("head_y", h * 0.6)), r * 0.7))
		beast(k, {"s": 0.8})
		k.pop()


## 直木紋的圓柱（TownKit.cyl 的木紋是橫的，柱子要直的）
static func _round(k: TownKit, r: float, h: float) -> void:
	const N := 10
	for i in N:
		var a := TAU * i / N
		var b := TAU * (i + 1) / N
		var p := Vector3(sin(a), 0, cos(a))
		var q := Vector3(sin(b), 0, cos(b))
		k.quad(L.WOOD, [p * r + Vector3(0, 0.2, 0), q * r + Vector3(0, 0.2, 0), q * r * 0.88 + Vector3(0, h, 0), p * r * 0.88 + Vector3(0, h, 0)], p + q,
			[Vector2(0.2, a * r), Vector2(0.2, b * r), Vector2(h, b * r), Vector2(h, a * r)], LOG * (0.92 + 0.05 * (i % 2)))


## 柱身上的斜格交織紋：兩組反向的斜條
static func _wrap(k: TownKit, y0: float, y1: float, r: float) -> void:
	const N := 10
	for i in N:
		for q: float in [-1.0, 1.0]:
			var a := TAU * i / N
			var b := a + q * TAU / N * 1.5
			var m := (a + b) * 0.5
			var p := Vector3(sin(a) * r, y0, cos(a) * r)
			var c := Vector3(sin(m) * (r + 0.02), (y0 + y1) * 0.5, cos(m) * (r + 0.02))
			var d := Vector3(sin(b) * r, y1, cos(b) * r)
			k.beam(p, c, 0.035, 0.05, LOG * (1.2 if q > 0 else 0.72))
			k.beam(c, d, 0.035, 0.05, LOG * (1.2 if q > 0 else 0.72))


## 平面上的交織帶（門框、高座柱），貼在 p、朝 +Z
static func _knot(k: TownKit, p: Vector3, w: float, h: float, tint := LOG) -> void:
	var n := maxi(roundi(h / 0.42), 1)
	var e := h / n
	for i in n:
		for q: float in [-1.0, 1.0]:
			k.beam(p + Vector3(-q * w * 0.4, i * e, 0), p + Vector3(q * w * 0.4, (i + 1) * e, 0.02 if q > 0 else 0.0), 0.03, 0.07, tint * (1.25 if q > 0 else 0.66))
	for s: float in [-1.0, 1.0]:
		k.beam(p + Vector3(s * w * 0.5, 0, 0), p + Vector3(s * w * 0.5, h, 0), 0.03, 0.05, tint * 0.66)


## 木雕海獸頭（原創：長頸、鈍吻、捲耳），朝 +Z
static func beast(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0)
	var c: Color = o.get("tint", LOG * 0.9)
	k.beam(Vector3(0, -0.45, -0.05) * s, Vector3(0, 0.05, 0.3) * s, 0.2 * s, 0.26 * s, c)
	k.beam(Vector3(0, 0.05, 0.2) * s, Vector3(0, 0.12, 0.62) * s, 0.24 * s, 0.26 * s, c * 1.06)
	k.beam(Vector3(0, 0.14, 0.55) * s, Vector3(0, 0.06, 0.94) * s, 0.17 * s, 0.13 * s, c * 1.1)
	k.beam(Vector3(0, -0.04, 0.5) * s, Vector3(0, -0.12, 0.84) * s, 0.14 * s, 0.07 * s, c * 0.9)
	for q: float in [-1.0, 1.0]:
		k.beam(Vector3(q * 0.09, 0.2, 0.3) * s, Vector3(q * 0.15, 0.42, 0.1) * s, 0.06 * s, 0.09 * s, c * 0.8)
		k.beam(Vector3(q * 0.15, 0.42, 0.1) * s, Vector3(q * 0.13, 0.46, 0.24) * s, 0.05 * s, 0.07 * s, c * 0.8)
		k.blob(L.METAL, Vector3(q * 0.115, 0.2, 0.5) * s, Vector3.ONE * 0.045 * s, Color(1.5, 1.2, 0.6), 5, 3)


# ---------------------------------------------------------------------------
# 火塘、高座
# ---------------------------------------------------------------------------
## 中央長火塘：沿 z 長 ln、寬 w 的石圈，幾堆火、鐵叉架與吊鍋。lights = 幾堆火帶燈
static func longfire(k: TownKit, o: Dictionary) -> void:
	var ln: float = o.get("ln", 9.0)
	var w: float = o.get("w", 1.9)
	var fires: int = o.get("fires", maxi(roundi(ln / 3.2), 1))
	var hw := w * 0.5
	var hl := ln * 0.5
	k.box(L.ADOBE, Vector3(-hw, 0, -hl), Vector3(hw, 0.16, hl), Color(0.24, 0.23, 0.23), -1, "-y")
	for s: float in [-1.0, 1.0]:
		var n := roundi(ln / 0.62)
		for i in n:
			var e := ln / n
			var h := k.rng.randf_range(0.34, 0.44)
			k.box(L.RUBBLE, Vector3(s * hw - 0.2, 0, -hl + i * e + 0.02), Vector3(s * hw + 0.2, h, -hl + (i + 1) * e - 0.02), STONE * k.rng.randf_range(0.78, 1.02), -1, "-y")
		var m := roundi(w / 0.6)
		for i in m:
			var e := w / m
			k.box(L.RUBBLE, Vector3(-hw + i * e + 0.02, 0, s * hl - 0.2), Vector3(-hw + (i + 1) * e - 0.02, k.rng.randf_range(0.34, 0.44), s * hl + 0.2), STONE * k.rng.randf_range(0.78, 1.02), -1, "-y")
	k.col_box(Vector3(-hw - 0.2, 0, -hl - 0.2), Vector3(hw + 0.2, 1.0, hl + 0.2))
	for i in fires:
		var z := (i + 0.5 - fires * 0.5) * ln / fires
		for j in 7:
			var a := TAU * j / 7.0 + k.rng.randf() * 0.4
			k.beam(Vector3(sin(a) * 0.55, 0.16, z + cos(a) * 0.55), Vector3(-sin(a) * 0.05, 0.62, z - cos(a) * 0.05), 0.1, 0.1, Color(0.34, 0.25, 0.20))
		k.cyl(L.ADOBE, Vector3(0, 0.16, z), 0.62, 0.4, 0.08, 9, Color(1.0, 0.34, 0.10, 0.0))
		RoomParts._fire(k, Vector3(0, 0.34, z), 0.85)
		if i % 2 == 0 and o.get("spit", true):
			_spit(k, z, hw, i == 0)
	var lights := mini(fires, 3)
	for i in lights:
		RoomParts.light(k, Vector3(0, 1.6, (i + 0.5 - lights * 0.5) * ln / lights), Color(1.0, 0.68, 0.40), float(o.get("e", 6.0)) / sqrt(lights), o.get("range", 13.0), i == lights / 2)
	_smoke(k, 1.8)


## 圓形大火塘：半徑 r 的石圈，中間一大堆火
static func firering(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 1.7)
	var n := roundi(TAU * r / 0.6)
	k.cyl(L.ADOBE, Vector3.ZERO, r, r, 0.14, 14, Color(0.24, 0.23, 0.23))
	for i in n:
		k.push_at(Vector3.ZERO, 360.0 * i / n)
		k.box(L.RUBBLE, Vector3(-0.28, 0, r - 0.2), Vector3(0.28, k.rng.randf_range(0.34, 0.46), r + 0.2), STONE * k.rng.randf_range(0.78, 1.02), -1, "-y")
		k.pop()
	for j in 9:
		var a := TAU * j / 9.0 + k.rng.randf() * 0.3
		k.beam(Vector3(sin(a) * r * 0.6, 0.14, cos(a) * r * 0.6), Vector3(-sin(a) * 0.08, 1.1, -cos(a) * 0.08), 0.15, 0.15, Color(0.36, 0.26, 0.20))
	k.cyl(L.ADOBE, Vector3(0, 0.14, 0), r * 0.55, r * 0.35, 0.1, 10, Color(1.0, 0.34, 0.10, 0.0))
	RoomParts._fire(k, Vector3(0, 0.4, 0), 1.5)
	RoomParts.light(k, Vector3(0, 2.2, 0), Color(1.0, 0.68, 0.40), o.get("e", 7.0), o.get("range", 15.0), true)
	_smoke(k, 2.2)
	k.col_cyl(Vector3.ZERO, r + 0.2, 1.0)


## 屋裡沒有風：淡淡的煙直直往煙口升
static func _smoke(k: TownKit, y: float) -> void:
	var sm := TownFx.smoke(0.8, Color(0.60, 0.56, 0.52, 0.15))
	var m := sm.process_material as ParticleProcessMaterial
	m.direction = Vector3.UP
	m.spread = 5.0
	m.gravity = Vector3(0, 0.08, 0)
	sm.position = k.xf * Vector3(0, y, 0)
	k.extra.append(sm)


static func _spit(k: TownKit, z: float, hw: float, pot: bool) -> void:
	for s: float in [-1.0, 1.0]:
		for q: float in [-1.0, 1.0]:
			k.beam(Vector3(s * hw + q * 0.0, 0.3, z + q * 0.32), Vector3(s * hw, 1.75, z - q * 0.06), 0.06, 0.06, LOG * 0.7)
	k.beam(Vector3(-hw - 0.15, 1.66, z), Vector3(hw + 0.15, 1.66, z), 0.05, 0.05, STEEL, L.METAL)
	if pot:
		k.beam(Vector3(0.32, 1.66, z), Vector3(0.32, 1.2, z), 0.025, 0.025, STEEL, L.METAL)
		k.cyl(L.METAL, Vector3(0.32, 0.82, z), 0.17, 0.3, 0.2, 10, STEEL * 0.7, false)
		k.cyl(L.METAL, Vector3(0.32, 1.02, z), 0.3, 0.26, 0.2, 10, STEEL * 0.8)
	else:
		k.blob(L.CLOTH, Vector3(0, 1.64, z), Vector3(0.42, 0.17, 0.17), Color(0.60, 0.33, 0.18), 7, 5)


## 高座：兩根雕花高柱（柱頂獸首）、寬椅、毛皮；king = 首都王座，較高、多一層踏台
static func highseat(k: TownKit, o: Dictionary) -> void:
	var king: bool = o.get("king", false)
	var s := 1.2 if king else 1.0
	var w := 0.62 * s
	k.box(L.WOOD, Vector3(-w - 0.35, 0, -0.55), Vector3(w + 0.35, 0.16, 0.75), LOG * 0.8, 0)
	k.box(L.PLANK, Vector3(-w, 0.16, -0.4), Vector3(w, 0.56, 0.35), PLANKS * 0.8)
	k.box(L.WOOD, Vector3(-w, 0.56, -0.44), Vector3(w, 1.95 * s, -0.30), LOG * 0.84, 1)
	_knot(k, Vector3(0, 1.15, -0.28), w * 1.3, 0.75 * s, LOG * 1.05)
	k.tri(L.WOOD, Vector3(-w, 1.95 * s, -0.34), Vector3(w, 1.95 * s, -0.34), Vector3(0, 2.35 * s, -0.34), Vector3.BACK, Vector2(0, 0), Vector2(1, 0), Vector2(0.5, 0.5), LOG * 0.95)
	for q: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(q * w - 0.08, 0.56, -0.4), Vector3(q * w + 0.08, 0.98, 0.34), LOG, 2)
		k.push_at(Vector3(q * w, 0.96, 0.28))
		beast(k, {"s": 0.36})
		k.pop()
		# 高座柱
		var h := 3.0 * s
		var x := q * (w + 0.55)
		k.box(L.WOOD, Vector3(x - 0.17, 0, -0.55), Vector3(x + 0.17, h, -0.21), LOG * 0.9, 1)
		_knot(k, Vector3(x, 0.4, -0.19), 0.26, h - 0.8)
		k.push_at(Vector3(x, h + 0.3, -0.42))
		beast(k, {"s": 0.85 if king else 0.65, "tint": LOG * 0.95})
		k.pop()
	var fur: Color = o.get("fur", FUR)
	k.blob(L.FELT, Vector3(0, 0.6, 0), Vector3(w * 0.92, 0.1, 0.42), fur, 9, 4)
	k.quad(L.FELT, [Vector3(-w * 0.62, 0.62, 0.38), Vector3(w * 0.62, 0.62, 0.38), Vector3(w * 0.44, 0.18, 0.44), Vector3(-w * 0.44, 0.18, 0.44)], Vector3(0, 0.2, 1), [Vector2(0, 0), Vector2(1, 0), Vector2(0.9, 0.5), Vector2(0.1, 0.5)], fur * 0.9)
	k.col_box(Vector3(-w - 0.7, 0, -0.55), Vector3(w + 0.7, 2.0, 0.4))


# ---------------------------------------------------------------------------
# 牆上的東西（原點在牆面，朝 +Z）
# ---------------------------------------------------------------------------
## 一面木圓盾。pat 0 鐵灰、1 暗紅、2 對分、3 四分、4 赭黃邊
static func shield(k: TownKit, o: Dictionary) -> void:
	var y: float = o.get("y", 2.2)
	var r: float = o.get("r", 0.46)
	var pat: int = o.get("pat", 0)
	var z := 0.22
	const N := 16
	var ca: Color = [STEEL, RED, RED, STEEL * 0.7, STEEL][pat]
	var cb: Color = [STEEL, RED, STEEL, RED, STEEL][pat]
	for i in N:
		var a0 := TAU * i / N
		var a1 := TAU * (i + 1) / N
		var p := Vector3(sin(a0) * r, y + cos(a0) * r, z)
		var q := Vector3(sin(a1) * r, y + cos(a1) * r, z)
		var c := ca if (i < N / 2 if pat == 2 else (i / 4) % 2 == 0) else cb
		k.tri(L.PLANK, Vector3(0, y, z + 0.05), p, q, Vector3.BACK, Vector2(0, 0), Vector2(p.x, p.y - y), Vector2(q.x, q.y - y), c * 1.25)
		var out := Vector3((p.x + q.x) * 0.5, (p.y + q.y) * 0.5 - y, 0)
		var b := Vector3(0, 0, -0.08)
		k.quad(L.WOOD, [p, q, q + b, p + b], out, [Vector2(0, 0), Vector2(0.2, 0), Vector2(0.2, 0.1), Vector2(0, 0.1)], LOG * 0.6)
		k.beam(p + Vector3(0, 0, 0.01), q + Vector3(0, 0, 0.01), 0.05, 0.05, OCHRE if pat == 4 else STEEL * 0.9, L.METAL)
	k.blob(L.METAL, Vector3(0, y, z + 0.05), Vector3(r * 0.26, r * 0.26, 0.1), STEEL * 1.5, 8, 6)


## 一排圓盾：n 面、間隔 gap
static func shields(k: TownKit, o: Dictionary) -> void:
	var n: int = o.get("n", 4)
	var gap: float = o.get("gap", 1.1)
	for i in n:
		k.push_at(Vector3((i + 0.5 - n * 0.5) * gap, 0, 0))
		shield(k, {"y": float(o.get("y", 2.2)) + (float(o.get("zig", 0.0)) if i % 2 else 0.0), "pat": k.rng.randi() % 5 if not o.has("pat") else (int(o["pat"]) + i) % 5, "r": o.get("r", 0.44)})
		k.pop()


static func _axe(k: TownKit, a: Vector3, dir: Vector3, ln: float) -> void:
	k.beam(a, a + dir * ln, 0.045, 0.055, LOG * 0.9)
	var side := dir.cross(Vector3.BACK).normalized()
	var top := a + dir * (ln - 0.12)
	var p := [top + dir * 0.09, top - dir * 0.09, top + side * 0.27 - dir * 0.24, top + side * 0.27 + dir * 0.17]
	for q: float in [-1.0, 1.0]:
		var e := Vector3(0, 0, q * 0.022)
		k.quad(L.METAL, [p[0] + e, p[1] + e, p[2] + e, p[3] + e], Vector3(0, 0, q), [Vector2(0, 0), Vector2(0, 0.2), Vector2(0.3, 0.4), Vector2(0.3, 0)], STEEL * 1.9)
	k.beam(p[2], p[3], 0.03, 0.03, STEEL * 2.4, L.METAL)


## 交叉的兩把長柄斧；single = 橫掛一把
static func axes(k: TownKit, o: Dictionary) -> void:
	var y: float = o.get("y", 2.4)
	var ln: float = o.get("ln", 1.5)
	if o.get("single", false):
		for s: float in [-0.35, 0.35]:
			k.beam(Vector3(s * ln, y - 0.05, 0), Vector3(s * ln, y - 0.05, 0.16), 0.05, 0.05, STEEL, L.METAL)
		_axe(k, Vector3(-ln * 0.5, y, 0.12), Vector3.RIGHT, ln)
		return
	for s: float in [-1.0, 1.0]:
		var d := Vector3(s * 0.62, 0.78, 0).normalized()
		_axe(k, Vector3(0, y, 0.10 + s * 0.03) - d * ln * 0.5, d, ln)


## 牆邊架上的一排長矛
static func spears(k: TownKit, o: Dictionary) -> void:
	var n: int = o.get("n", 5)
	var w := n * 0.28
	for y: float in [0.35, 1.45]:
		k.box(L.WOOD, Vector3(-w * 0.5 - 0.15, y, 0.02), Vector3(w * 0.5 + 0.15, y + 0.1, 0.3), LOG * 0.7, 0)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * 0.28
		k.beam(Vector3(x, 0.02, 0.24), Vector3(x, 2.35, 0.12), 0.04, 0.04, LOG)
		k.cyl(L.METAL, Vector3(x, 2.33, 0.12), 0.055, 0.0, 0.34, 4, STEEL * 1.8)
	k.col_box(Vector3(-w * 0.5, 0, 0), Vector3(w * 0.5, 1.8, 0.35))


static func _oar(k: TownKit, a: Vector3, b: Vector3) -> void:
	k.beam(a, b, 0.05, 0.05, LOG * 1.05)
	var d := (b - a).normalized()
	var side := d.cross(Vector3.BACK).normalized() * 0.11
	for q: float in [-1.0, 1.0]:
		var e := Vector3(0, 0, q * 0.025)
		k.quad(L.PLANK, [a - side * 0.5 + d * 0.78 + e, a + side * 0.5 + d * 0.78 + e, a + side + e, a - side + e], Vector3(0, 0, q), [Vector2(0, 0), Vector2(0.1, 0), Vector2(0.2, 0.8), Vector2(0, 0.8)], PLANKS * 1.05)


## 船槳：靠牆立著 n 支；cross = 牆高處交叉掛一對
static func oars(k: TownKit, o: Dictionary) -> void:
	if o.get("cross", false):
		var y: float = o.get("y", 2.8)
		for s: float in [-1.0, 1.0]:
			_oar(k, Vector3(s * 1.15, y - 0.5, 0.1 + s * 0.03), Vector3(-s * 1.15, y + 0.5, 0.1 + s * 0.03))
		return
	var n: int = o.get("n", 4)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * 0.3
		_oar(k, Vector3(x + k.rng.randf_range(-0.05, 0.05), 0.05, 0.62), Vector3(x + k.rng.randf_range(-0.12, 0.12), 2.75, 0.1))
	k.col_box(Vector3(-n * 0.16, 0, 0), Vector3(n * 0.16, 1.6, 0.6))


## 垂掛的漁網：兩端高、中間垂下，下緣掛浮木；w 寬、y 掛點高
static func net(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 3.4)
	var y: float = o.get("y", 3.0)
	var drop: float = o.get("drop", 1.2)
	const U := 12
	const V := 5
	var p := func(i: int, j: int) -> Vector3:
		var u := float(i) / U * 2.0 - 1.0
		var v := float(j) / V
		var sag := (1.0 - u * u)
		return Vector3(u * w * 0.5 * (1.0 - v * 0.12), y - sag * 0.4 - v * drop * (0.35 + 0.65 * sag), 0.12 + 0.16 * sag * v)
	var c := Color(0.60, 0.53, 0.40)
	for i in U:
		for j in V + 1:
			k.beam(p.call(i, j), p.call(i + 1, j), 0.022, 0.022, c if j > 0 else ROPE, L.HAY)
			if j < V and i > 0:
				k.beam(p.call(i, j), p.call(i, j + 1), 0.018, 0.018, c, L.HAY)
	for i in range(1, U, 2):
		k.blob(L.WOOD, p.call(i, V), Vector3(0.07, 0.06, 0.06), OCHRE * 1.5, 6, 4)


## 掛在木釘上的繩圈 n 個
static func ropes(k: TownKit, o: Dictionary) -> void:
	var n: int = o.get("n", 3)
	var y: float = o.get("y", 2.1)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * 0.62
		k.beam(Vector3(x, y, 0), Vector3(x, y + 0.03, 0.2), 0.05, 0.05, LOG * 0.6)
		for e in 2:
			for j in 12:
				var a := TAU * j / 12.0
				var b := TAU * (j + 1) / 12.0
				var rx := 0.17 + e * 0.05
				var ry := 0.36 + e * 0.05
				k.beam(Vector3(x + sin(a) * rx, y - 0.33 + cos(a) * ry, 0.1 + e * 0.03), Vector3(x + sin(b) * rx, y - 0.33 + cos(b) * ry, 0.1 + e * 0.03), 0.05, 0.05, ROPE * (0.9 + e * 0.15), L.HAY)


## 從牆上伸出來的長船船首：龍骨、兩側船板、獸首；s 大小
static func prow(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0)
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), Vector3(0, float(o.get("y", 1.0)), 0)))
	var keel := [Vector3(0, 0, 0), Vector3(0, 0.15, 0.7), Vector3(0, 0.6, 1.35), Vector3(0, 1.35, 1.75), Vector3(0, 2.3, 1.85)]
	for i in 4:
		k.beam(keel[i], keel[i + 1], 0.16, 0.24, LOG * 0.8)
	for q: float in [-1.0, 1.0]:
		for j in 4:
			var y0 := 0.05 + j * 0.34
			var a := Vector3(q * (0.55 + 0.16 * j), y0, 0)
			var b := Vector3(q * (0.60 + 0.16 * j), y0 + 0.38, 0)
			var t0 := 0.6 + 0.33 * j
			var c := _along(keel, t0 + 0.42)
			var d := _along(keel, t0)
			var n := Vector3(q, -0.3, 0.7)
			var uv := [Vector2(0, 0), Vector2(0, 0.38), Vector2(1.8, 0.38), Vector2(1.8, 0)]
			k.quad(L.PLANK, [a, b, c, d], n, uv, PLANKS * (0.74 + 0.08 * (j % 2)))
			k.quad(L.PLANK, [a, b, c, d], -n, uv, PLANKS * 0.5)
		k.beam(Vector3(q * 1.08, 1.45, 0), _along(keel, 3.0), 0.09, 0.12, LOG * 0.7)
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.0), Vector3(0, 2.55, 1.78)))
	beast(k, {"s": 0.95})
	k.pop()
	k.pop()


static func _along(p: Array, t: float) -> Vector3:
	var i := clampi(int(t), 0, p.size() - 2)
	return (p[i] as Vector3).lerp(p[i + 1], clampf(t - i, 0.0, 1.0))


## 一對巨大的長船船首柱，左右相對彎成拱門，柱頂海獸頭朝門裡（首都的標誌）。w 半寬、h 高、s 粗細
static func prowgate(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 3.0)
	var h: float = o.get("h", 6.0)
	var s: float = o.get("s", 1.0)
	var line := [Vector2(1.0, 0.0), Vector2(1.10, 0.18), Vector2(1.14, 0.38), Vector2(1.08, 0.58), Vector2(0.92, 0.76), Vector2(0.66, 0.90)]
	for q: float in [-1.0, 1.0]:
		var pts := line.map(func(e: Vector2) -> Vector3: return Vector3(q * w * e.x, h * e.y, 0))
		for i in pts.size() - 1:
			var r := (0.62 - 0.055 * i) * s
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[i + 1]
			var up := (b - a).normalized()
			k.beam(a - up * 0.05, b + up * 0.05, r, r * 0.8, RED * (2.3 if i % 2 else 2.0))
			k.beam(a, b, r * 0.8 + 0.08, r * 0.3, OCHRE * 2.2)
			k.beam(a, b, r * 0.3, r * 0.8 + 0.08, OCHRE * 2.2)                    # 漆成暗紅，四面各一道赭黃
			k.beam(b - up * 0.09, b + up * 0.09, r + 0.08, r * 0.8 + 0.12, Color(1.7, 1.25, 0.6), L.METAL)
		k.push(Transform3D(Basis(Vector3.UP, -q * deg_to_rad(62.0)), (pts[-1] as Vector3) + Vector3(0, 0.25 * s, 0)))
		beast(k, {"s": 1.9 * s, "tint": Color(1.25, 1.0, 0.66)})
		k.pop()
		k.box(L.RUBBLE, Vector3(q * w - 0.5 * s, 0, -0.45 * s), Vector3(q * w + 0.5 * s, 0.4, 0.45 * s), STONE * 0.9, -1, "-y")
		k.col_cyl(Vector3(q * w, 0, 0), 0.45 * s, 3.0)


## 直掛的羊毛掛旗：暗紅或赭黃，菱形紋（原創），底邊流蘇。h 長、y 頂端高
static func hanging(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 1.0)
	var h: float = o.get("h", 2.0)
	var y: float = o.get("y", 3.0)
	var c: Color = [RED, OCHRE, STEEL * 0.7][int(o.get("c", 0))]
	var c2: Color = [OCHRE * 1.3, RED, FUR][int(o.get("c", 0))]
	k.beam(Vector3(-w * 0.5 - 0.12, y, 0.23), Vector3(w * 0.5 + 0.12, y, 0.23), 0.06, 0.06, LOG * 0.7)
	k.quad(L.CLOTH, [Vector3(-w * 0.5, y - h, 0.24), Vector3(w * 0.5, y - h, 0.24), Vector3(w * 0.5, y, 0.24), Vector3(-w * 0.5, y, 0.24)], Vector3.BACK, [Vector2(0, h), Vector2(w, h), Vector2(w, 0), Vector2(0, 0)], c)
	for e: float in [0.12, h - 0.2]:
		k.quad(L.CLOTH, [Vector3(-w * 0.5, y - e - 0.09, 0.255), Vector3(w * 0.5, y - e - 0.09, 0.255), Vector3(w * 0.5, y - e, 0.255), Vector3(-w * 0.5, y - e, 0.255)], Vector3.BACK, [Vector2(0, 0.1), Vector2(w, 0.1), Vector2(w, 0), Vector2(0, 0)], c2)
	var n := maxi(roundi((h - 0.5) / (w * 0.8)), 1)
	for i in n:
		var m := y - 0.32 - (i + 0.5) * (h - 0.6) / n
		var r := w * 0.3
		k.quad(L.CLOTH, [Vector3(-r, m, 0.255), Vector3(0, m - r, 0.255), Vector3(r, m, 0.255), Vector3(0, m + r, 0.255)], Vector3.BACK, [Vector2(0, 0), Vector2(0.3, 0.3), Vector2(0.6, 0), Vector2(0.3, -0.3)], c2)
		r *= 0.5
		k.quad(L.CLOTH, [Vector3(-r, m, 0.265), Vector3(0, m - r, 0.265), Vector3(r, m, 0.265), Vector3(0, m + r, 0.265)], Vector3.BACK, [Vector2(0, 0), Vector2(0.3, 0.3), Vector2(0.6, 0), Vector2(0.3, -0.3)], c * 0.8)
	for i in 7:
		var x := (i + 0.5) / 7.0 * w - w * 0.5
		k.beam(Vector3(x, y - h, 0.245), Vector3(x, y - h - 0.14, 0.245), 0.05, 0.03, c2, L.CLOTH)


## 釘在牆上的整張獸皮
static func hide(k: TownKit, o: Dictionary) -> void:
	k.decor("hide", Vector3(0, float(o.get("y", 2.2)), 0.08), Vector3.RIGHT, float(o.get("s", 2.6)), Color(0.72, 0.64, 0.56))


## 地上的獸皮（深色毛皮，不用共用版的亮橘色）
static func furrug(k: TownKit, o: Dictionary) -> void:
	k.decor("hide", Vector3(0, -0.012, 0), Vector3.RIGHT, o.get("s", 2.4), o.get("c", Color(0.42, 0.42, 0.42)), Vector3.FORWARD)


## 牆上鐵架火把；light = 帶燈
static func sconce(k: TownKit, o: Dictionary) -> void:
	var y: float = o.get("y", 2.3)
	k.box(L.METAL, Vector3(-0.07, y - 0.35, 0), Vector3(0.07, y, 0.05), STEEL)
	k.beam(Vector3(0, y - 0.3, 0.03), Vector3(0, y - 0.1, 0.3), 0.05, 0.05, STEEL, L.METAL)
	k.beam(Vector3(0, y - 0.35, 0.24), Vector3(0, y + 0.18, 0.34), 0.08, 0.08, LOG * 0.6)
	RoomParts._fire(k, Vector3(0, y + 0.22, 0.35), 0.26)
	if o.get("light", true):
		RoomParts.light(k, Vector3(0, y + 0.3, 0.8), Color(1.0, 0.70, 0.42), o.get("e", 1.6), 6.0)


# ---------------------------------------------------------------------------
# 家具
# ---------------------------------------------------------------------------
## 長桌（沿 x 長 ln）＋兩側長凳；food = 桌上的盤子、麵包、酒杯；side：兩邊都有凳 0，只有 +Z 那邊 1
static func board(k: TownKit, o: Dictionary) -> void:
	var ln: float = o.get("ln", 3.6)
	var hl := ln * 0.5
	for i in 3:
		k.box(L.WOOD, Vector3(-hl, 0.76, -0.42 + i * 0.28), Vector3(hl, 0.84, -0.16 + i * 0.28), TABLE * k.rng.randf_range(0.92, 1.08), 0)
	for s: float in [-1.0, 1.0]:
		var x := s * (hl - 0.45)
		k.box(L.WOOD, Vector3(x - 0.06, 0.06, -0.24), Vector3(x + 0.06, 0.76, 0.24), LOG * 0.7, 1)
		k.box(L.WOOD, Vector3(x - 0.08, 0, -0.4), Vector3(x + 0.08, 0.1, 0.4), LOG * 0.62, 2)
		k.box(L.WOOD, Vector3(x - 0.08, 0.66, -0.4), Vector3(x + 0.08, 0.77, 0.4), LOG * 0.62, 2)
	k.box(L.WOOD, Vector3(-hl + 0.4, 0.32, -0.04), Vector3(hl - 0.4, 0.42, 0.04), LOG * 0.62, 0)
	k.col_box(Vector3(-hl, 0, -0.42), Vector3(hl, 1.0, 0.42))
	for s: float in ([1.0] if o.get("side", 0) == 1 else [-1.0, 1.0]):
		k.push_at(Vector3(0, 0, s * 0.82))
		bench(k, {"ln": ln - 0.3, "fur": k.rng.randf() < 0.45})
		k.pop()
	if o.get("food", true):
		var n := roundi(ln / 0.62)
		for i in n:
			var x := (i + 0.5 - n * 0.5) * 0.6
			for s: float in [-1.0, 1.0]:
				var q := k.rng.randf()
				var z := s * 0.24
				if q < 0.35:
					_mug(k, Vector3(x, 0.84, z))
				elif q < 0.62:
					k.cyl(L.WOOD, Vector3(x, 0.84, z), 0.15, 0.17, 0.03, 9, LOG * 1.15)
					k.blob(L.CLOTH, Vector3(x, 0.89, z), Vector3(0.09, 0.05, 0.07), [Color(0.62, 0.36, 0.2), Color(0.74, 0.56, 0.32), Color(0.5, 0.52, 0.56)][k.rng.randi() % 3], 6, 4)
				elif q < 0.72:
					k.cyl(L.WOOD, Vector3(x, 0.84, z), 0.09, 0.13, 0.1, 8, LOG * 0.9)


static func _mug(k: TownKit, p: Vector3) -> void:
	k.cyl(L.WOOD, p, 0.065, 0.055, 0.17, 7, LOG * 0.95)
	k.cyl(L.METAL, p + Vector3(0, 0.12, 0), 0.066, 0.064, 0.025, 7, STEEL * 1.3, false)


## 長凳，沿 x；fur = 鋪毛皮
static func bench(k: TownKit, o: Dictionary) -> void:
	var hl: float = float(o.get("ln", 2.4)) * 0.5
	k.box(L.WOOD, Vector3(-hl, 0.4, -0.17), Vector3(hl, 0.47, 0.17), LOG * 0.92, 0)
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * (hl - 0.28) - 0.05, 0, -0.15), Vector3(s * (hl - 0.28) + 0.05, 0.4, 0.15), LOG * 0.66, 1)
	if o.get("fur", false):
		var x := k.rng.randf_range(-0.4, 0.4) * hl
		var c: Color = [FUR, FUR * 1.25, Color(0.40, 0.32, 0.26), RED][k.rng.randi() % 4]
		k.box(L.FELT, Vector3(x - 0.42, 0.44, -0.2), Vector3(x + 0.42, 0.5, 0.2), c)
		for q: float in [-1.0, 1.0]:
			k.box(L.FELT, Vector3(x - 0.36, 0.2, q * 0.2 - 0.015), Vector3(x + 0.36, 0.5, q * 0.2 + 0.015), c * 0.9)
	k.col_box(Vector3(-hl, 0, -0.17), Vector3(hl, 0.6, 0.17))


## 旅店吧檯：沿 x 長 w，客人站 +Z；檯上酒桶與酒杯、前面高腳凳。ship = 檯面正面做成船舷、掛盾
static func counter(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 5.0)
	var hw := w * 0.5
	k.box(L.PLANK, Vector3(-hw, 0, -0.3), Vector3(hw, 1.02, 0.3), PLANKS * 0.74, -1, "-y")
	k.box(L.WOOD, Vector3(-hw - 0.12, 1.02, -0.42), Vector3(hw + 0.12, 1.12, 0.46), LOG * 1.02, 0)
	var n := maxi(roundi(w / 1.2), 2)
	for i in n + 1:
		var x := -hw + w * i / n
		k.box(L.WOOD, Vector3(x - 0.07, 0, 0.3), Vector3(x + 0.07, 1.02, 0.37), LOG * 0.7, 1)
	if o.get("ship", false):
		for y: float in [0.08, 0.38, 0.68]:
			k.beam(Vector3(-hw, y + 0.13, 0.34), Vector3(hw, y + 0.13, 0.34), 0.12, 0.26, LOG * 0.82)
		for i in n:
			k.push_at(Vector3(-hw + (i + 0.5) * w / n, 0, 0.32))
			shield(k, {"y": 0.6, "r": 0.34, "pat": i % 5})
			k.pop()
	else:
		for i in 4 if w > 4.0 else 2:
			k.push_at(Vector3((i + 0.5 - (2.0 if w > 4.0 else 1.0)) * 1.05, 0, 0.95))
			stump(k, {})
			k.pop()
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(hw - 0.6, 1.46, -0.3)))
	_keg(k, 0.3, 0.6)
	k.pop()
	for i in roundi(w * 1.4):
		_mug(k, Vector3(k.rng.randf_range(-hw + 0.2, hw - 1.2), 1.12, k.rng.randf_range(-0.2, 0.3)))
	k.col_box(Vector3(-hw - 0.1, 0, -0.4), Vector3(hw + 0.1, 1.5, 0.44))


## 躺著的酒桶：沿 +Y 長 h（呼叫前先轉向）
static func _keg(k: TownKit, r: float, h: float) -> void:
	k.cyl(L.PLANK, Vector3.ZERO, r * 0.84, r, h * 0.5, 10, Color(0.86, 0.68, 0.52), false)
	k.cyl(L.PLANK, Vector3(0, h * 0.5, 0), r, r * 0.84, h * 0.5, 10, Color(0.86, 0.68, 0.52))
	for y: float in [0.14, 0.8]:
		k.cyl(L.METAL, Vector3(0, y * h, 0), r * 0.97, r * 0.97, 0.06, 10, STEEL, false)


## 酒桶架：一排 n 桶、rows 層，靠牆、桶底朝 +Z
static func kegs(k: TownKit, o: Dictionary) -> void:
	var n: int = o.get("n", 3)
	var rows: int = o.get("rows", 2)
	var r := 0.42
	var w := n * 0.98
	for j in rows:
		var y := 0.25 + j * 1.05
		for z: float in [0.18, 0.86]:
			k.box(L.WOOD, Vector3(-w * 0.5 - 0.1, y - 0.12, z - 0.07), Vector3(w * 0.5 + 0.1, y, z + 0.07), LOG * 0.7, 0)
		for i in n:
			k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3((i + 0.5 - n * 0.5) * 0.98, y + r - 0.04, 0.05)))
			_keg(k, r, 1.0)
			k.pop()
			k.beam(Vector3((i + 0.5 - n * 0.5) * 0.98, y + 0.16, 1.02), Vector3((i + 0.5 - n * 0.5) * 0.98, y + 0.14, 1.18), 0.05, 0.05, LOG * 0.6)
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * (w * 0.5 + 0.12) - 0.07, 0, 0.1), Vector3(s * (w * 0.5 + 0.12) + 0.07, rows * 1.05 + 0.1, 0.95), LOG * 0.8, 1)
	k.col_box(Vector3(-w * 0.5 - 0.2, 0, 0), Vector3(w * 0.5 + 0.2, rows * 1.05, 1.1))


## 牆邊架子：陶罐、木碗、掛著的燻肉與乾魚
static func shelf(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 2.4)
	var hw := w * 0.5
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * hw - 0.06, 0, 0.02), Vector3(s * hw + 0.06, 2.3, 0.44), LOG * 0.74, 1)
	for y: float in [0.3, 0.95, 1.6, 2.24]:
		k.box(L.WOOD, Vector3(-hw, y, 0.02), Vector3(hw, y + 0.06, 0.44), LOG * 0.9, 0)
		if y > 2.0:
			continue
		var x := -hw + 0.22
		while x < hw - 0.15:
			var r := k.rng.randf_range(0.09, 0.15)
			var h := k.rng.randf_range(0.2, 0.42)
			var c: Color = [Color(0.62, 0.38, 0.24), Color(0.44, 0.36, 0.30), Color(0.68, 0.60, 0.46), Color(0.36, 0.40, 0.40)][k.rng.randi() % 4]
			k.cyl(L.PLASTER, Vector3(x, y + 0.06, 0.24), r * 0.7, r, h * 0.55, 8, c, false)
			k.cyl(L.PLASTER, Vector3(x, y + 0.06 + h * 0.55, 0.24), r, r * 0.5, h * 0.35, 8, c)
			x += r * 2.0 + k.rng.randf_range(0.04, 0.2)
	k.col_box(Vector3(-hw, 0, 0), Vector3(hw, 2.3, 0.46))


## 橫桿上掛著的乾魚；y 桿高
static func fish(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 2.4)
	var y: float = o.get("y", 2.7)
	k.beam(Vector3(-w * 0.5, y, 0.2), Vector3(w * 0.5, y, 0.2), 0.06, 0.06, LOG * 0.8)
	for i in roundi(w / 0.24):
		var x := -w * 0.5 + 0.14 + i * 0.24
		var h := k.rng.randf_range(0.36, 0.5)
		k.blob(L.CLOTH, Vector3(x, y - 0.1 - h * 0.5, 0.2), Vector3(0.05, h * 0.5, 0.08), Color(0.62, 0.60, 0.54) * k.rng.randf_range(0.8, 1.1), 5, 5)
		for q: float in [-1.0, 1.0]:
			k.tri(L.CLOTH, Vector3(x, y - 0.08 - h, 0.2), Vector3(x - 0.02, y - 0.2 - h, 0.12), Vector3(x + 0.02, y - 0.2 - h, 0.28), Vector3(q, 0, 0.2), Vector2(0, 0), Vector2(0.1, 0.1), Vector2(0.1, 0), Color(0.5, 0.48, 0.42))


## 鐵箍木箱；open = 開著、露出銀器與布
static func chest(k: TownKit, o: Dictionary) -> void:
	k.box(L.PLANK, Vector3(-0.62, 0, -0.34), Vector3(0.62, 0.5, 0.34), PLANKS * 0.72, -1, "-y")
	for x: float in [-0.45, 0.0, 0.45]:
		k.box(L.METAL, Vector3(x - 0.05, 0, -0.36), Vector3(x + 0.05, 0.52, 0.36), STEEL)
	if o.get("open", false):
		k.push(Transform3D(Basis(Vector3.RIGHT, -1.3), Vector3(0, 0.52, -0.34)))
		k.box(L.PLANK, Vector3(-0.62, 0, 0), Vector3(0.62, 0.14, 0.68), PLANKS * 0.78)
		k.pop()
		for i in 12:
			k.blob(L.METAL, Vector3(k.rng.randf_range(-0.5, 0.5), 0.52, k.rng.randf_range(-0.24, 0.24)), Vector3(0.09, 0.06, 0.09), [Color(1.8, 1.8, 1.7), Color(1.7, 1.2, 0.5)][k.rng.randi() % 2], 6, 3)
	else:
		k.box(L.PLANK, Vector3(-0.62, 0.5, -0.34), Vector3(0.62, 0.64, 0.34), PLANKS * 0.8)
	k.col_box(Vector3(-0.62, 0, -0.34), Vector3(0.62, 0.8, 0.34))


## 戰利品堆：開著的木箱、銀盤、酒壺、捲起的布
static func treasure(k: TownKit, _o: Dictionary) -> void:
	chest(k, {"open": true})
	k.push_at(Vector3(1.25, 0, 0.1), -20.0)
	chest(k, {})
	k.pop()
	for i in 3:
		k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(1.75, 0.76 + (i / 2) * 0.22, -0.12 + (i % 2) * 0.24)))
		k.cyl(L.CLOTH, Vector3.ZERO, 0.11, 0.11, 0.95, 8, [RED, OCHRE, Color(0.30, 0.38, 0.40)][i])
		k.pop()
	for i in 5:
		k.cyl(L.METAL, Vector3(-0.2 + i * 0.2, 0, 0.62 + (i % 2) * 0.14), 0.05, 0.15, 0.05, 9, Color(1.6, 1.6, 1.5) if i % 2 else Color(1.7, 1.2, 0.5))


## 樑下吊著的一艘長船（許願船），船頭朝 +Z；y 船底高、half 半長、top 吊點高
static func hung_ship(k: TownKit, o: Dictionary) -> void:
	var half: float = o.get("half", 3.0)
	var y: float = o.get("y", 4.6)
	var top: float = o.get("top", 7.0)
	k.push_at(Vector3(0, y, 0))
	TownPartsX._hull(k, half, half * 0.42, half * 0.15, half * 0.24, Color(0.66, 0.50, 0.38))
	for s: float in [-1.0, 1.0]:
		for i in 4:
			k.push_at(Vector3(s * half * 0.2, 0, (i - 1.5) * half * 0.3), 90.0 * s)
			shield(k, {"y": half * 0.14, "r": half * 0.1, "pat": i % 5})
			k.pop()
		for z: float in [-0.55, 0.55]:
			k.beam(Vector3(s * half * 0.16, half * 0.16, z * half), Vector3(0, top - y, z * half), 0.04, 0.04, ROPE, L.HAY)
	k.pop()


## 一對鯨魚顎骨立成拱門，寬 w、高 h
static func whale(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 4.6)
	var h: float = o.get("h", 5.0)
	var c := Color(0.90, 0.86, 0.74)
	for s: float in [-1.0, 1.0]:
		var prev := Vector3(s * w * 0.42, 0, 0)
		for i in range(1, 9):
			var t := i / 8.0
			var p := Vector3(s * w * 0.5 * (0.84 + 0.32 * sin(t * PI * 0.62)) * cos(t * t * 1.42), h * sin(t * PI * 0.5), 0)
			var r := lerpf(0.36, 0.16, t)
			k.beam(prev, p, r, r * 1.1, c * (0.86 + 0.02 * i), L.PLASTER)
			prev = p
		k.col_cyl(Vector3(s * w * 0.44, 0, 0), 0.3, 3.0)
		for i in 5:
			k.blob(L.ROCK, Vector3(s * w * 0.42 + sin(i * 1.3) * 0.35, 0.08, cos(i * 1.3) * 0.35), Vector3(0.2, 0.16, 0.2), STONE * 0.9, 6, 3)


## 靠牆的睡鋪（旅店住宿、寨子的戰士鋪）：n 格，每格一張鋪、毛毯、上面有布簾
static func bunk(k: TownKit, o: Dictionary) -> void:
	var n: int = o.get("n", 2)
	var e := 2.2
	var hw := n * e * 0.5
	k.box(L.PLANK, Vector3(-hw, 0, 0), Vector3(hw, 0.5, 1.3), PLANKS * 0.72, -1, "-y")
	k.box(L.WOOD, Vector3(-hw, 0.42, 1.26), Vector3(hw, 0.6, 1.38), LOG * 0.9, 0)
	for i in n + 1:
		var x := -hw + i * e
		k.box(L.WOOD, Vector3(x - 0.08, 0, 1.2), Vector3(x + 0.08, 2.35, 1.38), LOG * 0.86, 1)
		k.box(L.PLANK, Vector3(x - 0.03, 0.5, 0), Vector3(x + 0.03, 1.5, 1.2), PLANKS * 0.7)
	k.box(L.WOOD, Vector3(-hw - 0.1, 2.25, 1.18), Vector3(hw + 0.1, 2.42, 1.4), LOG * 0.9, 0)
	for i in n:
		var x := -hw + (i + 0.5) * e
		var c: Color = [RED, FUR, OCHRE, Color(0.30, 0.34, 0.36)][(i + int(o.get("c", 0))) % 4]
		k.box(L.HAY, Vector3(x - e * 0.44, 0.5, 0.05), Vector3(x + e * 0.44, 0.62, 1.18), Color(0.8, 0.74, 0.6))
		k.box(L.FELT, Vector3(x - e * 0.2, 0.6, 0.03), Vector3(x + e * 0.45, 0.72, 1.22), c)
		k.blob(L.FELT, Vector3(x - e * 0.34, 0.68, 0.6), Vector3(0.2, 0.1, 0.4), FUR * 1.2, 7, 4)
		var cw := 0.34
		k.box(L.CLOTH, Vector3(x - e * 0.5 + 0.08, 0.7, 1.26), Vector3(x - e * 0.5 + 0.08 + cw, 2.25, 1.32), c * 0.9)
	k.col_box(Vector3(-hw, 0, 0), Vector3(hw, 2.0, 1.38))


## 雕花木隔屏：沿 x 寬 w、高 h；中間可留門洞 gap
static func screen(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 4.0)
	var h: float = o.get("h", 2.6)
	var gap: float = o.get("gap", 0.0)
	for s: float in [-1.0, 1.0]:
		var a := s * gap * 0.5
		var b := s * w * 0.5
		var x0 := minf(a, b)
		var x1 := maxf(a, b)
		k.box(L.PLANK, Vector3(x0, 0, -0.06), Vector3(x1, h, 0.06), PLANKS * 0.76, -1, "-y")
		k.box(L.WOOD, Vector3(x0 - 0.05, h, -0.12), Vector3(x1 + 0.05, h + 0.16, 0.12), LOG * 0.9, 0)
		for x: float in [x0, x1]:
			k.box(L.WOOD, Vector3(x - 0.1, 0, -0.12), Vector3(x + 0.1, h + 0.3, 0.12), LOG * 0.9, 1)
		var n := maxi(int((x1 - x0) / 0.9), 1)
		for i in n:
			_knot(k, Vector3(x0 + (i + 0.5) * (x1 - x0) / n, 0.5, 0.07), 0.36, h - 0.9)
		k.col_box(Vector3(x0, 0, -0.15), Vector3(x1, h, 0.15))


## 立式織布機（靠牆），半匹織好的布與石墜
static func loom(k: TownKit, o: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * 0.85, 0, 0.5), Vector3(s * 0.85, 2.3, 0.12), 0.1, 0.12, LOG * 0.86)
	k.beam(Vector3(-1.0, 2.2, 0.16), Vector3(1.0, 2.2, 0.16), 0.12, 0.12, LOG)
	k.beam(Vector3(-0.9, 1.0, 0.36), Vector3(0.9, 1.0, 0.36), 0.06, 0.06, LOG * 0.8)
	var c: Color = [RED, OCHRE, STEEL][int(o.get("c", 0))]
	k.quad(L.CLOTH, [Vector3(-0.68, 1.3, 0.34), Vector3(0.68, 1.3, 0.34), Vector3(0.68, 2.14, 0.2), Vector3(-0.68, 2.14, 0.2)], Vector3(0, 0.2, 1), [Vector2(0, 1), Vector2(1.4, 1), Vector2(1.4, 0), Vector2(0, 0)], c)
	for i in 14:
		var x := -0.65 + i * 0.1
		k.beam(Vector3(x, 1.3, 0.34), Vector3(x, 0.42, 0.42), 0.015, 0.015, ROPE, L.CLOTH)
		if i % 2 == 0:
			k.cyl(L.ROCK, Vector3(x, 0.28, 0.42), 0.06, 0.05, 0.15, 6, STONE)
	k.col_box(Vector3(-0.95, 0, 0), Vector3(0.95, 2.0, 0.55))


## 靠牆的大鐵錨：木橫桿、兩爪
static func anchor(k: TownKit, _o: Dictionary) -> void:
	var c := STEEL * 0.9
	k.beam(Vector3(0, 0.15, 0.5), Vector3(0, 2.2, 0.12), 0.12, 0.12, c, L.METAL)
	k.beam(Vector3(-0.75, 1.95, 0.18), Vector3(0.75, 1.95, 0.18), 0.14, 0.14, LOG * 0.8)
	for s: float in [-1.0, 1.0]:
		var a := Vector3(0, 0.15, 0.5)
		for i in range(1, 5):
			var t := i / 4.0
			var b := Vector3(s * 0.85 * sin(t * PI * 0.5), 0.15 + 0.62 * t * t, 0.5 - 0.1 * t)
			k.beam(a, b, 0.1, 0.12, c, L.METAL)
			a = b
		k.beam(a + Vector3(-s * 0.2, 0.0, 0), a + Vector3(s * 0.06, 0.22, 0), 0.2, 0.06, c, L.METAL)
	k.col_box(Vector3(-0.85, 0, 0), Vector3(0.85, 1.8, 0.6))


## 海圖桌：矮木桌、鋪開的皮海圖、小木船與石子（之後軍議、任務用）
static func mapboard(k: TownKit, _o: Dictionary) -> void:
	k.box(L.WOOD, Vector3(-1.1, 0.7, -0.7), Vector3(1.1, 0.82, 0.7), LOG * 0.86, 0)
	for x: float in [-0.95, 0.95]:
		for z: float in [-0.55, 0.55]:
			k.box(L.WOOD, Vector3(x - 0.08, 0, z - 0.08), Vector3(x + 0.08, 0.7, z + 0.08), LOG * 0.66, 1)
	k.box(L.FELT, Vector3(-0.9, 0.82, -0.55), Vector3(0.9, 0.835, 0.55), Color(0.86, 0.74, 0.54))
	var coast := [Vector2(-0.8, -0.3), Vector2(-0.45, -0.1), Vector2(-0.5, 0.15), Vector2(-0.1, 0.05), Vector2(0.1, 0.35), Vector2(0.4, 0.2), Vector2(0.8, 0.42)]
	for i in coast.size() - 1:
		k.beam(Vector3(coast[i].x, 0.84, coast[i].y), Vector3(coast[i + 1].x, 0.84, coast[i + 1].y), 0.035, 0.012, Color(0.34, 0.22, 0.16), L.CLOTH)
	for p: Vector2 in [Vector2(0.3, -0.2), Vector2(-0.15, -0.3), Vector2(0.6, -0.05)]:
		k.push_at(Vector3(p.x, 0.86, p.y), 60.0)
		TownPartsX._hull(k, 0.16, 0.09, 0.05, 0.04, LOG)
		k.pop()
	k.col_box(Vector3(-1.1, 0, -0.7), Vector3(1.1, 1.0, 0.7))


## 刻螺旋紋的立石（祖墳寨、岬頭王寨）；沒有文字
static func stone(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 2.4)
	k.frustum(L.PLASTER, Vector2(-0.55, -0.24), Vector2(0.55, 0.24), 0.0, Vector2(-0.36, -0.16), Vector2(0.30, 0.16), h, Color(0.27, 0.27, 0.29))
	var prev := Vector3.ZERO
	for i in 26:
		var a := i * 0.62
		var r := 0.03 + i * 0.012
		var y := h * 0.56 + cos(a) * r
		var p := Vector3(sin(a) * r, y, lerpf(0.25, 0.17, y / h))
		if i > 0:
			k.beam(prev, p, 0.03, 0.035, RED * 1.2, L.CLOTH)
		prev = p


## 鐵砂礦石堆、鐵錠與大錘
static func ore(k: TownKit, _o: Dictionary) -> void:
	for i in 16:
		var a := k.rng.randf() * TAU
		var r := k.rng.randf() * 0.7
		k.blob(L.ROCK, Vector3(cos(a) * r, 0.12 + (0.7 - r) * 0.5, sin(a) * r), Vector3.ONE * k.rng.randf_range(0.14, 0.26), Color(0.62, 0.42, 0.34) * k.rng.randf_range(0.7, 1.0), 6, 4)
	for i in 6:
		k.box(L.METAL, Vector3(1.0 + (i % 3) * 0.2, (i / 3) * 0.12, -0.4), Vector3(1.16 + (i % 3) * 0.2, (i / 3) * 0.12 + 0.1, 0.4), STEEL * 1.4)
	k.col_box(Vector3(-0.7, 0, -0.7), Vector3(1.6, 0.8, 0.7))


## 樹樁凳
static func stump(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 0.2)
	k.cyl(L.WOOD, Vector3.ZERO, r * 1.1, r, 0.46, 8, LOG * 0.76)
	k.col_cyl(Vector3.ZERO, r, 0.6)


## 疊好的泥炭磚與柴（沼地、海島沒有樹的地方燒泥炭）
static func peat(k: TownKit, _o: Dictionary) -> void:
	for j in 5:
		for i in 6 - j / 2:
			var x := (i - 2.5 + (j % 2) * 0.5) * 0.36
			k.box(L.SOIL, Vector3(x, j * 0.2, 0.05), Vector3(x + 0.32, j * 0.2 + 0.18, 0.5), Color(0.42, 0.32, 0.25) * k.rng.randf_range(0.8, 1.1))
	k.col_box(Vector3(-1.0, 0, 0), Vector3(1.2, 1.0, 0.55))
