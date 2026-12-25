class_name RoomShell
extends RefCounted
## 房間的外殼：地板、四面牆、屋頂，照國家風格（style）蓋。座標：房間中心 = 原點、北（主座）= −Z、門在南面正中。
## 牆只畫朝內的一面，而且鏡頭繞到牆外時那面牆（連同掛在上面的東西）會整面收起來，像打開一面的模型屋（見 RoomScene._cutaway）。
## 牆的座標（wall 與掛牆零件共用）：牆面 z = 0、朝 +Z 往房間裡，x 沿著牆。

const L := TownKit.L

## 各國配色：wood 木料、stone 石頭、cloth 布、trim 鑲邊、crest 徽的顏色
const PAL := {
	"a": {"wood": Color(0.98, 0.80, 0.62), "stone": Color(0.98, 0.95, 0.88), "cloth": Color(0.13, 0.20, 0.44), "trim": Color(0.72, 0.55, 0.24), "ink": Color(0.86, 0.72, 0.38)},
	"b": {"wood": Color(0.86, 0.42, 0.30), "stone": Color(0.86, 0.84, 0.80), "cloth": Color(0.44, 0.09, 0.07), "trim": Color(0.80, 0.60, 0.26), "ink": Color(0.90, 0.70, 0.32)},
	"c": {"wood": Color(0.92, 0.80, 0.70), "stone": Color(0.76, 0.77, 0.80), "cloth": Color(0.30, 0.29, 0.29), "trim": Color(0.52, 0.48, 0.42), "ink": Color(0.78, 0.77, 0.74)},
	"d": {"wood": Color(1.08, 0.80, 0.54), "stone": Color(0.80, 0.77, 0.72), "cloth": Color(0.52, 0.31, 0.12), "trim": Color(0.36, 0.08, 0.07), "ink": Color(0.24, 0.05, 0.05)},
	"e": {"wood": Color(0.62, 0.50, 0.44), "stone": Color(0.80, 0.82, 0.88), "cloth": Color(0.16, 0.17, 0.20), "trim": Color(0.42, 0.18, 0.11), "ink": Color(0.70, 0.73, 0.78)},
}
const GLASS := Color(1, 1, 1, 0.08)          # 透光的玻璃窗、紙窗、自己發光（town_build.gdshader 的 indoor）
const PAPER := Color(1, 1, 1, 0.16)
const GLOW := Color(1.0, 0.82, 0.46, 0.0)


static func floor_of(k: TownKit, r: Dictionary) -> void:
	var w: float = r["w"] * 0.5
	var d: float = r["d"] * 0.5
	var f: Array = r["floor"]
	k.quad(f[0], [Vector3(-w, 0, -d), Vector3(w, 0, -d), Vector3(w, 0, d), Vector3(-w, 0, d)], Vector3.UP, [Vector2(-w, -d), Vector2(w, -d), Vector2(w, d), Vector2(-w, d)], f[1])
	# 牆腳外緣：切開的牆的厚度
	for e: Array in [[-w - 0.5, w + 0.5, -d - 0.5, -d], [-w - 0.5, w + 0.5, d, d + 0.5], [-w - 0.5, -w, -d, d], [w, w + 0.5, -d, d]]:
		k.box(L.ASHLAR, Vector3(e[0], -0.6, e[2]), Vector3(e[1], 0.02, e[3]), Color(0.20, 0.19, 0.19), -1, "-y")
	k.col_box(Vector3(-w - 1, -1.0, -d - 1), Vector3(w + 1, 0.0, d + 1))
	for a: Array in r.get("dais", []):
		_dais(k, r, a)


static func _dais(k: TownKit, r: Dictionary, a: Array) -> void:
	var lay: int = r.get("dais_floor", r["floor"])[0]
	var tint: Color = r.get("dais_floor", r["floor"])[1]
	var h: float = a[4]
	var edge: Color = PAL[r["nation"]]["stone"] if lay != L.PLANK else PAL[r["nation"]]["wood"]
	k.box(lay, Vector3(a[0], 0, a[2]), Vector3(a[1], h, a[3]), tint, -1, "-y")
	k.box(L.ASHLAR if lay != L.PLANK else L.WOOD, Vector3(a[0] - 0.06, h - 0.16, a[3] - 0.2), Vector3(a[1] + 0.06, h + 0.015, a[3] + 0.06), edge * 1.08, 0)
	k.col_box(Vector3(a[0], 0, a[2]), Vector3(a[1], h, a[3]))
	var n := maxi(roundi(h / 0.2), 1)
	var run: float = a[7]
	for i in n:
		var top := h * (n - i) / (n + 1.0)
		k.box(lay, Vector3(a[5], 0, a[3]), Vector3(a[6], top, a[3] + run * (i + 1) / n), tint * (1.04 if i % 2 else 0.96), -1, "-y-z")
	k.col_hull(PackedVector3Array([Vector3(a[5], 0, a[3]), Vector3(a[6], 0, a[3]), Vector3(a[5], h, a[3]), Vector3(a[6], h, a[3]), Vector3(a[5], 0, a[3] + run), Vector3(a[6], 0, a[3] + run)]))


## 一面牆（只有朝內的面）：layer 從 y0 到 y1
static func _face(k: TownKit, layer: int, hl: float, y0: float, y1: float, tint: Color, z := 0.0) -> void:
	k.quad(layer, [Vector3(-hl, y0, z), Vector3(hl, y0, z), Vector3(hl, y1, z), Vector3(-hl, y1, z)], Vector3.BACK, [Vector2(-hl, -y0), Vector2(hl, -y0), Vector2(hl, -y1), Vector2(-hl, -y1)], tint)


## side：n／e／s／w；bays 分幾間
static func wall(k: TownKit, r: Dictionary, side: String) -> void:
	var ln: float = r["w"] if side in ["n", "s"] else r["d"]
	var hl := ln * 0.5
	var h: float = r["h"]
	var st: String = r["style"]
	var p: Dictionary = PAL[r["nation"]]
	var wood: Color = p["wood"]
	var stone: Color = p["stone"]
	var bays: int = r.get("bays", {}).get(side, maxi(roundi(ln / 4.6), 1))
	k.col_box(Vector3(-hl - 0.6, 0, -0.6), Vector3(hl + 0.6, maxf(h, 4.0), 0.0))
	match st:
		"ashlar":                                   # A 大廳：方石、束柱、腰線
			_face(k, L.ASHLAR, hl, 0, h, stone)
			k.box(L.ASHLAR, Vector3(-hl, 0, 0), Vector3(hl, 0.55, 0.16), stone * 0.92, -1, "-y-z")
			k.box(L.ASHLAR, Vector3(-hl, h * 0.40, 0), Vector3(hl, h * 0.40 + 0.2, 0.14), stone * 1.08, -1, "-z")
			for i in bays + 1:
				var x := -hl + ln * i / bays
				k.cyl(L.ASHLAR, Vector3(x, 0, 0), 0.34, 0.34, h, 8, stone * 1.02, false)
				k.box(L.ASHLAR, Vector3(x - 0.45, 0, 0), Vector3(x + 0.45, 0.7, 0.45), stone, -1, "-y-z")
				k.box(L.ASHLAR, Vector3(x - 0.45, h * 0.62, 0), Vector3(x + 0.45, h * 0.62 + 0.28, 0.45), stone * 1.08, -1, "-z")
		"tavern":                                   # A 旅店：石頭牆腳、白灰泥、木骨架
			_face(k, L.RUBBLE, hl, 0, 1.2, stone * 0.9)
			_face(k, L.PLASTER, hl, 1.2, h, Color(0.86, 0.80, 0.70))
			_posts(k, hl, bays, 0, h, wood * 0.72, 0.13)
			for y: float in [1.2, h - 0.16]:
				k.box(L.WOOD, Vector3(-hl, y - 0.1, 0), Vector3(hl, y + 0.1, 0.12), wood * 0.72, 0, "-z")
			for i in bays:
				if i % 2 == 0:
					var x := -hl + ln * (i + 0.5) / bays
					var bw := ln / bays * 0.5 - 0.2
					TownPartsA._brace(k, x - bw, 1.35, x - bw * 0.35, h - 0.3, 0.07)
		"palace":                                   # B 大廳：灰磚牆腳、朱牆、朱漆柱、額枋與斗栱
			_face(k, L.BRICK, hl, 0, 1.1, stone)
			_face(k, L.REDWALL, hl, 1.1, h, Color(0.92, 0.86, 0.80))
			k.box(L.ASHLAR, Vector3(-hl, 1.05, 0), Vector3(hl, 1.2, 0.1), stone * 1.1, -1, "-z")
			for i in bays + 1:
				var x := -hl + ln * i / bays
				_red_column(k, Vector3(x, 0, 0), h - 0.9, 0.26)
			_bracket_beam(k, hl, h, bays)
		"wine":                                     # B 旅店：木隔扇、灰白牆、上層格窗
			_face(k, L.PLANK, hl, 0, 1.0, wood * 0.9)
			_face(k, L.PLASTER, hl, 1.0, h, Color(0.78, 0.72, 0.62))
			_posts(k, hl, bays, 0, h, wood * 0.72, 0.12)
			for y: float in [1.0, 3.2, h - 0.15]:
				k.box(L.WOOD, Vector3(-hl, y - 0.1, 0), Vector3(hl, y + 0.1, 0.12), wood * 0.74, 0, "-z")
		"rough":                                    # C：粗石厚牆，往下加寬；上面一圈原木
			var top := h - 1.0
			_face(k, L.RUBBLE, hl, 0, h, stone)
			k.frustum(L.RUBBLE, Vector2(-hl, 0), Vector2(hl, 0.55), 0, Vector2(-hl, 0), Vector2(hl, 0.12), 1.5, stone * 0.92, false, "-z")
			for i in 3:
				k.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3(-hl, top + 0.17 + i * 0.33, 0.04)))
				TownPartsD._log_up(k, 0.18, ln, wood * (0.82 + 0.08 * (i % 2)))
				k.pop()
			for i in bays + 1:
				var x := -hl + ln * i / bays
				k.frustum(L.RUBBLE, Vector2(x - 0.65, 0), Vector2(x + 0.65, 0.9), 0, Vector2(x - 0.42, 0), Vector2(x + 0.42, 0.4), top, stone * 0.98, false, "-z")
		"stave":                                    # D：直木板牆、雕花帶、柱子；山牆一路到屋脊
			_face(k, L.RUBBLE, hl, 0, 0.5, stone)
			_face(k, L.PLANK, hl, 0.5, h, wood * 0.86)
			_posts(k, hl, bays, 0, h, wood * 0.72, 0.17)
			var rise: float = r["rise"]
			if side in ["n", "s"]:
				k.tri(L.PLANK, Vector3(-hl, h, 0), Vector3(hl, h, 0), Vector3(0, h + rise, 0), Vector3.BACK, Vector2(-hl, -h), Vector2(hl, -h), Vector2(0, -h - rise), wood * 0.78)
				for f: float in [0.0, 0.42]:
					var y := h + rise * f
					k.box(L.WOOD, Vector3(-hl * (1.0 - f), y - 0.14, 0), Vector3(hl * (1.0 - f), y + 0.14, 0.2), wood * 0.72, 0, "-z")
				k.box(L.WOOD, Vector3(-0.16, h, 0), Vector3(0.16, h + rise, 0.16), wood * 0.72, 1, "-z")
			var n := int(ln / 1.45)
			for i in n:
				k.decor("knot", Vector3((i + 0.5 - n * 0.5) * 1.44, h - 0.32, 0.19), Vector3.RIGHT, 1.0, wood)
		"iron":                                     # E 大廳：深灰石、鐵條壁柱、木護牆板、鐵飾帶
			_face(k, L.SLAB, hl, 0, h, stone * 1.25)
			_face(k, L.PLANK, hl, 0, 1.5, wood * 0.9, 0.05)
			k.box(L.WOOD, Vector3(-hl, 1.5, 0), Vector3(hl, 1.62, 0.12), wood * 0.9, 0, "-z")
			for i in bays + 1:
				var x := -hl + ln * i / bays
				k.box(L.ASHLAR, Vector3(x - 0.42, 0, 0), Vector3(x + 0.42, h, 0.34), stone * 0.66, -1, "-y-z")
				k.box(L.METAL, Vector3(x - 0.12, 0, 0.3), Vector3(x + 0.12, h, 0.40), Color(0.62, 0.62, 0.66), -1, "-y-z")
			var n := int(ln / 2.0)
			for i in n:
				k.decor("iron_band", Vector3((i + 0.5 - n * 0.5) * ln / n, h * 0.58, 0.02), Vector3.RIGHT, ln / n / 2.0, Color(0.9, 0.9, 0.95))
		"brick":                                    # E 旅店：深石牆腳、紅磚、黑木樑
			_face(k, L.SLAB, hl, 0, 1.1, stone * 1.2)
			_face(k, L.REDBRICK, hl, 1.1, h, Color(0.86, 0.80, 0.78))
			_posts(k, hl, bays, 0, h, wood * 0.8, 0.15)
			k.box(L.METAL, Vector3(-hl, 1.05, 0), Vector3(hl, 1.17, 0.1), Color(0.6, 0.6, 0.64), -1, "-z")
			k.box(L.WOOD, Vector3(-hl, h - 0.3, 0), Vector3(hl, h - 0.06, 0.16), wood * 0.8, 0, "-z")
	if side == "s":
		_door(k, r)
	for e: Array in r.get("windows", {}).get(side, []):
		# [圖, x, y, 大小]
		k.decor(e[0], Vector3(e[1], e[2], 0.04), Vector3.RIGHT, e[3] if e.size() > 3 else 1.0, PAPER if e[0] == "lattice" else GLASS)


static func _posts(k: TownKit, hl: float, bays: int, y0: float, y1: float, tint: Color, r: float) -> void:
	for i in bays + 1:
		var x := -hl + hl * 2.0 * i / bays
		k.box(L.WOOD, Vector3(x - r, y0, 0), Vector3(x + r, y1, r), tint, 1, "-y-z")


static func _red_column(k: TownKit, c: Vector3, h: float, r: float) -> void:
	k.cyl(L.ASHLAR, c, r * 1.7, r * 1.5, 0.18, 10, PAL["b"]["stone"])
	k.cyl(L.REDWALL, c + Vector3(0, 0.18, 0), r, r * 0.94, h - 0.18, 10, Color(0.90, 0.62, 0.52), false)
	k.cyl(L.GOLD, c + Vector3(0, h - 0.5, 0), r * 1.03, r * 1.03, 0.14, 10, Color.WHITE, false)


## 額枋：深綠底、金線，上面一排斗栱
static func _bracket_beam(k: TownKit, hl: float, h: float, bays: int) -> void:
	k.box(L.CLOTH, Vector3(-hl, h - 1.1, 0), Vector3(hl, h - 0.65, 0.2), Color(0.12, 0.24, 0.24), -1, "-z")
	for y: float in [h - 1.13, h - 0.68]:
		k.box(L.GOLD, Vector3(-hl, y, 0), Vector3(hl, y + 0.05, 0.22), Color.WHITE, -1, "-z")
	var n := bays * 3
	for i in n + 1:
		var x := -hl + hl * 2.0 * i / n
		for s in 3:
			k.box(L.WOOD, Vector3(x - 0.10 - s * 0.12, h - 0.62 + s * 0.18, 0), Vector3(x + 0.10 + s * 0.12, h - 0.47 + s * 0.18, 0.16 + s * 0.14), Color(0.86, 0.42, 0.30) if s % 2 == 0 else Color(0.34, 0.52, 0.48), 0, "-z")


static func _door(k: TownKit, r: Dictionary) -> void:
	var id: String = r.get("door", "arch_door")
	var sz: Vector2 = (TownKit.DECOR[id][1] as Rect2).size / 32.0
	var s: float = r.get("door_scale", 1.35)
	k.decor(id, Vector3(0, sz.y * 0.5 * s, 0.06), Vector3.RIGHT, s)


# ---------------------------------------------------------------------------
# 立柱與屋頂
# ---------------------------------------------------------------------------
static func column(k: TownKit, st: String, h: float, p: Dictionary) -> void:
	var stone: Color = p["stone"]
	var wood: Color = p["wood"]
	match st:
		"ashlar":
			k.box(L.ASHLAR, Vector3(-0.62, 0, -0.62), Vector3(0.62, 0.45, 0.62), stone * 0.94, -1, "-y")
			k.cyl(L.ASHLAR, Vector3(0, 0.45, 0), 0.56, 0.48, 0.2, 12, stone * 1.06)
			k.cyl(L.ASHLAR, Vector3(0, 0.6, 0), 0.42, 0.42, h - 1.3, 12, stone, false)
			for i in 4:
				var a := TAU * (i + 0.5) / 4.0
				k.cyl(L.ASHLAR, Vector3(sin(a) * 0.4, 0.6, cos(a) * 0.4), 0.13, 0.13, h - 1.3, 6, stone * 1.05, false)
			k.cyl(L.ASHLAR, Vector3(0, h - 0.75, 0), 0.46, 0.66, 0.45, 12, stone * 1.04)
			k.box(L.ASHLAR, Vector3(-0.64, h - 0.3, -0.64), Vector3(0.64, h, 0.64), stone * 1.08)
			k.col_cyl(Vector3.ZERO, 0.6, h)
		"palace":
			_red_column(k, Vector3.ZERO, h, 0.34)
			k.col_cyl(Vector3.ZERO, 0.42, h)
		"rough":
			k.cyl(L.RUBBLE, Vector3.ZERO, 0.62, 0.52, 0.8, 8, stone)
			k.push_at(Vector3(0, 0.7, 0))
			TownPartsD._log_up(k, 0.34, h - 0.9, wood * 0.84)
			k.pop()
			for i in 4:
				var a := TAU * (i + 0.5) / 4.0
				k.beam(Vector3(sin(a) * 0.3, h - 1.2, cos(a) * 0.3), Vector3(sin(a) * 1.1, h - 0.2, cos(a) * 1.1), 0.2, 0.2, wood * 0.8)
			k.col_cyl(Vector3.ZERO, 0.62, h)
		"stave":
			k.cyl(L.RUBBLE, Vector3.ZERO, 0.46, 0.40, 0.25, 8, stone)
			k.box(L.WOOD, Vector3(-0.24, 0.2, -0.24), Vector3(0.24, h, 0.24), wood * 0.82, 1)
			for i in 4:
				k.push_at(Vector3.ZERO, i * 90.0)
				for y: float in [1.5, 1.86, 2.9]:
					k.decor("knot", Vector3(0, y, 0.21), Vector3.RIGHT, 0.32, wood * 1.1)
				k.pop()
			for y: float in [1.24, 2.1]:
				k.box(L.WOOD, Vector3(-0.3, y, -0.3), Vector3(0.3, y + 0.12, 0.3), wood)
			k.col_box(Vector3(-0.3, 0, -0.3), Vector3(0.3, h, 0.3))
		"iron":
			k.box(L.ASHLAR, Vector3(-0.55, 0, -0.55), Vector3(0.55, 0.6, 0.55), stone * 0.62, -1, "-y")
			k.box(L.SLAB, Vector3(-0.40, 0.6, -0.40), Vector3(0.40, h - 0.5, 0.40), stone * 1.2, -1, "-y+y")
			for y: float in [0.6, h * 0.34, h * 0.67, h - 0.62]:
				k.box(L.METAL, Vector3(-0.46, y, -0.46), Vector3(0.46, y + 0.14, 0.46), Color(0.62, 0.62, 0.66))
			k.box(L.ASHLAR, Vector3(-0.6, h - 0.5, -0.6), Vector3(0.6, h, 0.6), stone * 0.66)
			k.col_box(Vector3(-0.5, 0, -0.5), Vector3(0.5, h, 0.5))
		"post":
			k.box(L.WOOD, Vector3(-0.16, 0, -0.16), Vector3(0.16, h, 0.16), wood * 0.76, 1)
			k.box(L.ASHLAR, Vector3(-0.24, 0, -0.24), Vector3(0.24, 0.2, 0.24), stone, -1, "-y")
			for s: float in [-1.0, 1.0]:
				k.beam(Vector3(0, h - 0.8, 0), Vector3(s * 0.7, h - 0.08, 0), 0.12, 0.14, wood * 0.72)
			k.col_box(Vector3(-0.2, 0, -0.2), Vector3(0.2, h, 0.2))


## 尖拱肋：從 a 拱到 b，頂高 apex
static func rib(k: TownKit, a: Vector3, b: Vector3, apex: float, t: float, layer: int, tint: Color) -> void:
	const SEG := 6
	var m := (a + b) * 0.5
	for e: Array in [[a, 1.0], [b, 1.0]]:
		var prev: Vector3 = e[0]
		for i in range(1, SEG + 1):
			var f := float(i) / SEG
			var q: Vector3 = (e[0] as Vector3).lerp(m, pow(f, 1.6))
			q.y = lerpf((e[0] as Vector3).y, apex, sin(f * PI * 0.5))
			k.beam(prev, q, t, t * 1.2, tint, layer)
			prev = q


## 屋頂：樑架與天花（只畫朝下的面）。放在自己的節點，鏡頭高過屋簷就收起來
static func roof(k: TownKit, r: Dictionary) -> void:
	var w: float = r["w"] * 0.5
	var d: float = r["d"] * 0.5
	var h: float = r["h"]
	var p: Dictionary = PAL[r["nation"]]
	var wood: Color = p["wood"]
	var cx: float = r.get("col_x", 0.0)
	var ceil_y := h
	match r["style"]:
		"ashlar":
			for z: float in r["col_z"]:
				rib(k, Vector3(-cx, h * 0.7, z), Vector3(cx, h * 0.7, z), h + 1.2, 0.34, L.ASHLAR, p["stone"])
				for s: float in [-1.0, 1.0]:
					rib(k, Vector3(s * cx, h * 0.7, z), Vector3(s * w, h * 0.62, z), h - 0.2, 0.28, L.ASHLAR, p["stone"])
			for s: float in [-1.0, 1.0]:
				for i in r["col_z"].size() - 1:
					rib(k, Vector3(s * cx, h * 0.7, r["col_z"][i]), Vector3(s * cx, h * 0.7, r["col_z"][i + 1]), h - 0.3, 0.3, L.ASHLAR, p["stone"])
			ceil_y = h + 1.3
		"palace":
			for z: float in r["col_z"]:
				k.beam(Vector3(-w, h - 0.7, z), Vector3(w, h - 0.7, z), 0.3, 0.45, Color(0.86, 0.42, 0.30))
			for x: float in r["col_xs"]:
				k.beam(Vector3(x, h - 0.35, -d), Vector3(x, h - 0.35, d), 0.26, 0.36, Color(0.34, 0.52, 0.48))
		"stave":
			var rise: float = r["rise"]
			for s: float in [-1.0, 1.0]:
				var a := [Vector3(s * w, h, -d), Vector3(s * w, h, d), Vector3(0, h + rise, d), Vector3(0, h + rise, -d)]
				var sl := Vector2(w, rise).length()
				k.quad(L.PLANK, a, Vector3(-s * rise, -w, 0), [Vector2(-d, sl), Vector2(d, sl), Vector2(d, 0), Vector2(-d, 0)], wood * 0.62)
			for z: float in r["col_z"]:
				for s: float in [-1.0, 1.0]:
					k.beam(Vector3(s * w, h, z), Vector3(0, h + rise - 0.1, z), 0.26, 0.34, wood * 0.72)
					k.beam(Vector3(s * cx, h - 0.2, z), Vector3(s * cx * 0.4, h + rise * 0.55, z), 0.2, 0.24, wood * 0.72)
				k.beam(Vector3(-w * 0.52, h + rise * 0.48, z), Vector3(w * 0.52, h + rise * 0.48, z), 0.22, 0.28, wood * 0.76)
			for s: float in [-1.0, 1.0]:
				k.beam(Vector3(s * cx, h + rise * (1.0 - cx / w), -d), Vector3(s * cx, h + rise * (1.0 - cx / w), d), 0.24, 0.28, wood * 0.72)
			return
		"iron":
			for z: float in r["col_z"]:
				k.beam(Vector3(-w, h - 0.25, z), Vector3(w, h - 0.25, z), 0.5, 0.5, p["stone"] * 0.66, L.ASHLAR)
				k.beam(Vector3(-w, h - 0.53, z), Vector3(w, h - 0.53, z), 0.24, 0.08, Color(0.62, 0.62, 0.66), L.METAL)
		_:
			var n := maxi(roundi(d * 2.0 / 2.6), 1)
			for i in n:
				var z := -d + d * 2.0 * (i + 0.5) / n
				k.beam(Vector3(-w, h - 0.2, z), Vector3(w, h - 0.2, z), 0.26, 0.32, wood * 0.7)
	k.quad(L.PLANK, [Vector3(-w, ceil_y, -d), Vector3(w, ceil_y, -d), Vector3(w, ceil_y, d), Vector3(-w, ceil_y, d)], Vector3.DOWN, [Vector2(-w, -d), Vector2(w, -d), Vector2(w, d), Vector2(-w, d)], wood * 0.5)
