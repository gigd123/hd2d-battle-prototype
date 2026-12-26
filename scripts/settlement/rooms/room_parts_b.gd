class_name RoomPartsB
extends RefCounted
## B 國室內專屬的零件；名稱寫進 OWN 就優先於 RoomParts 的同名零件。寫法同 RoomParts（可以直接用 RoomParts.light、flame、pal…）。
## 外殼也在這裡：style 是 WALLS 的一種時，牆、屋頂用這裡的，其他轉回 RoomShell。
## 參考 Leo 2026-12-25 的 B 國大廳、旅店概念圖（只當方向）：沉穩的朱紅木構、灰白牆、斗栱與格子窗、山水屏風。不用龍紋，也不用日式元素。

const L := TownKit.L
const OWN := ["frame", "screen", "floorlamp", "weapons", "rail", "basin", "swag", "up", "steps", "jarrack", "btable", "divider", "blind", "curtain",
	"channel", "crescent", "drum", "chimes", "ship", "furnace", "planter", "flags", "wallmap", "ingots", "abacus", "lamp", "seat", "crag", "divan", "vase", "loft", "firepot", "lordseat"]
const SHELL := ["wall", "roof"]

const RED := Color(0.80, 0.36, 0.29)           # 朱紅木料：貼 WOOD 再染色，看得到木紋，燈光下也不會整片大紅
const BROWN := Color(0.72, 0.52, 0.42)         # 旅店的深褐木料（貼 WOOD）
const STONE := Color(0.80, 0.80, 0.78)
const BRONZE := Color(0.60, 0.52, 0.40)
const STEEL := Color(0.86, 0.88, 0.92)
const PAPER := Color(1.0, 0.94, 0.82, 0.16)    # 紙窗：整片透光
const GLOW := Color(1.0, 0.72, 0.38, 0.0)
const LAMP := Color(1.0, 0.66, 0.36)

## 外殼：[牆腳材質, 牆腳色, 牆面材質, 牆面色, 木料材質, 木料色]
const WALLS := {
	"court": [L.BRICK, Color(0.70, 0.71, 0.72), L.PLASTER, Color(0.74, 0.69, 0.60), L.WOOD, RED],                    # 官署、大殿：灰白牆＋朱紅木構
	"fort": [L.ASHLAR, Color(0.56, 0.57, 0.60), L.BRICK, Color(0.66, 0.67, 0.70), L.WOOD, Color(0.50, 0.40, 0.36)],      # 軍鎮：灰磚＋黑褐木構
	"rock": [L.RUBBLE, Color(0.62, 0.62, 0.62), L.CRAG, Color(0.62, 0.60, 0.58), L.WOOD, Color(0.62, 0.44, 0.36)],       # 依山鑿的廳：石壁
	"earth": [L.SANDSTONE, Color(0.80, 0.70, 0.58), L.ADOBE, Color(0.86, 0.74, 0.58), L.WOOD, Color(0.74, 0.40, 0.30)], # 西域：夯土
	"tower": [L.PLANK, Color(0.60, 0.42, 0.34), L.PLASTER, Color(0.78, 0.71, 0.58), L.WOOD, BROWN],                      # 旅店：木護牆板＋灰泥
}


static func _tone(o: Dictionary) -> Array:
	var s: Array = WALLS[o.get("tone", "court")]
	return [s[4], s[5]]


# ---------------------------------------------------------------------------
# 外殼
# ---------------------------------------------------------------------------
static func wall(k: TownKit, r: Dictionary, side: String) -> void:
	if not WALLS.has(r["style"]):
		RoomShell.wall(k, r, side)
		return
	var s: Array = WALLS[r["style"]]
	var ln: float = r["w"] if side in ["n", "s"] else r["d"]
	var hl := ln * 0.5
	var h: float = r["h"]
	var wl: int = s[4]
	var wt: Color = s[5]
	var bays: int = r.get("bays", {}).get(side, maxi(roundi(ln / 4.2), 1))
	if side in ["n", "s"] and bays % 2 == 0:
		bays += 1                                  # 南北牆單數間，正中一間對著中軸
	var top := h - 1.25 if r["style"] != "tower" else h - 0.3
	k.col_box(Vector3(-hl - 0.6, 0, -0.6), Vector3(hl + 0.6, maxf(h, 4.0), 0.0))
	RoomShell._face(k, s[0], hl, 0, 1.0, s[1])
	RoomShell._face(k, s[2], hl, 1.0, h, s[3])
	k.box(wl, Vector3(-hl, 0.95, 0), Vector3(hl, 1.13, 0.14), wt * 0.92, 0, "-z")
	k.box(wl, Vector3(-hl, top, 0), Vector3(hl, top + 0.30, 0.22), wt, 0, "-z")
	var bw := ln / bays
	for i in bays + 1:
		var x := clampf(-hl + i * bw, -hl + 0.12, hl - 0.12)
		k.cyl(L.ASHLAR, Vector3(x, 0, 0.02), 0.40, 0.34, 0.2, 10, STONE * 0.86)
		_post(k, wl, Vector3(x, 0.2, 0.02), 0.23, 0.22, top - 0.2, wt * 1.04)
	if r["style"] != "tower":
		k.box(wl, Vector3(-hl, h - 0.24, 0), Vector3(hl, h, 0.42), wt * 0.86, 0, "-z")
		for i in bays * 2 + 1:
			_dougong(k, Vector3(clampf(-hl + i * bw * 0.5, -hl + 0.5, hl - 0.5), top + 0.30, 0.0), 0.65 / 0.72, wl, wt * (1.0 if i % 2 == 0 else 0.84), true)
	var blank: Array = r.get("blank", {}).get(side, [])      # 不開窗的間（從 0 數，面向牆由左到右）；[-1] = 整面都不開
	if side == "s":
		_gate(k, r, bw, top, wl, wt)
	for i in bays:
		if -1 in blank or i in blank or (side == "s" and i == bays / 2):
			continue
		_lattice_bay(k, -hl + (i + 0.5) * bw, bw, top, wl, wt, "tower" if r["kind"] == "inn" else r["style"])      # 旅店有樓座，窗分上下兩排


## 圓木柱：木紋直的（TownKit.cyl 的木紋是一圈一圈的）
static func _post(k: TownKit, layer: int, c: Vector3, r0: float, r1: float, h: float, tint: Color) -> void:
	const SEG := 12
	for i in SEG:
		var a := TAU * i / SEG
		var b := TAU * (i + 1) / SEG
		var p := Vector3(sin(a), 0, cos(a))
		var q := Vector3(sin(b), 0, cos(b))
		var up := Vector3(0, h, 0)
		k.quad(layer, [c + p * r0, c + q * r0, c + q * r1 + up, c + p * r1 + up], p + q, [Vector2(0, a * r0), Vector2(0, b * r0), Vector2(h, b * r0), Vector2(h, a * r0)], tint)


## 一間格子窗：下面一扇大的、上面一排小橫窗，四周木框
static func _lattice_bay(k: TownKit, x: float, bw: float, top: float, wl: int, wt: Color, style: String) -> void:
	var ws := minf(bw - 0.9, 2.9)
	var y0 := 1.45
	var y1 := minf(top - 1.15, y0 + ws * 0.86) if style != "tower" else minf(top - 0.2, 2.75)
	if style in ["rock", "fort", "earth"]:                 # 牆厚，只開一扇高的小窗
		ws *= 0.62
		y0 = 2.4
		y1 = y0 + ws * 0.8
	_window(k, x, y0, y1, ws, wl, wt)
	if style == "court" and top - y1 > 1.0:
		_window(k, x, y1 + 0.32, top - 0.22, ws, wl, wt)
	if style == "tower" and top > 4.9:
		_window(k, x, 4.2, minf(top - 0.3, 5.7), ws * 0.8, wl, wt)


## 一扇窗：透光的紙＋直櫺（自己排，不用貼圖，格子大小才固定）
static func _window(k: TownKit, x: float, y0: float, y1: float, w: float, wl: int, wt: Color) -> void:
	var hw := w * 0.5
	k.quad(L.CLOTH, [Vector3(x - hw, y0, 0.03), Vector3(x + hw, y0, 0.03), Vector3(x + hw, y1, 0.03), Vector3(x - hw, y1, 0.03)], Vector3.BACK, [Vector2(0, 0), Vector2(w, 0), Vector2(w, y0 - y1), Vector2(0, y0 - y1)], PAPER)
	for e: Array in [[x - hw - 0.1, x + hw + 0.1, y0 - 0.12, y0], [x - hw - 0.1, x + hw + 0.1, y1, y1 + 0.12], [x - hw - 0.1, x - hw, y0, y1], [x + hw, x + hw + 0.1, y0, y1], [x - 0.06, x + 0.06, y0, y1]]:
		k.box(wl, Vector3(e[0], e[2], 0), Vector3(e[1], e[3], 0.12), wt * 0.92, 0 if e[1] - e[0] > 0.5 else 1, "-z")
	var n := maxi(roundi(w / 0.24), 2)
	for i in range(1, n):
		var px := x - hw + w * i / n
		if absf(px - x) > 0.08:
			k.box(L.WOOD, Vector3(px - 0.018, y0, 0.03), Vector3(px + 0.018, y1, 0.07), Color(0.50, 0.30, 0.24), 1, "-z-y+y")
	var m := maxi(roundi((y1 - y0) / 0.42), 2)
	for i in range(1, m):
		var py := lerpf(y0, y1, float(i) / m)
		k.box(L.WOOD, Vector3(x - hw, py - 0.018, 0.03), Vector3(x + hw, py + 0.018, 0.07), Color(0.50, 0.30, 0.24), 0, "-z-x+x")


## 正門：門框、朱紅雙扇門
static func _gate(k: TownKit, r: Dictionary, bw: float, top: float, wl: int, wt: Color) -> void:
	var s := minf(float(r.get("door_scale", 1.35)), (bw - 0.6) / 2.0)
	k.decor("red_door", Vector3(0, 1.1875 * s, 0.07), Vector3.RIGHT, s)
	var hw := s + 0.02
	for sg: float in [-1.0, 1.0]:
		k.box(wl, Vector3(minf(sg * hw, sg * (hw + 0.24)), 0, 0), Vector3(maxf(sg * hw, sg * (hw + 0.24)), 2.4 * s + 0.2, 0.2), wt, 1, "-z-y")
	k.box(wl, Vector3(-hw - 0.4, 2.4 * s, 0), Vector3(hw + 0.4, 2.4 * s + 0.26, 0.24), wt, 0, "-z")
	if top - 2.4 * s > 1.3:
		k.decor("plaque", Vector3(0, 2.4 * s + 0.82, 0.12), Vector3.RIGHT, 1.7)


## 斗栱：下面一塊坐斗，往上三層橫栱越來越寬；half = 貼牆，只往前伸。高 0.72 × s
static func _dougong(k: TownKit, p: Vector3, s: float, wl: int, wt: Color, half := false) -> void:
	k.push(Transform3D(Basis().scaled(Vector3.ONE * s), p))
	k.box(wl, Vector3(-0.17, 0, -0.17), Vector3(0.17, 0.15, 0.17), wt * 0.86)
	for i in 3:
		var y := 0.15 + i * 0.19
		var a := 0.30 + i * 0.20
		k.box(wl, Vector3(-a, y, -0.075), Vector3(a, y + 0.13, 0.075), wt * (0.92 + 0.08 * i), 0)
		k.box(wl, Vector3(-0.075, y, 0.0 if half else -a), Vector3(0.075, y + 0.13, a), wt * (0.92 + 0.08 * i), 2)
		for sg: float in [-1.0, 1.0]:
			k.box(wl, Vector3(sg * a - 0.09, y + 0.13, -0.09), Vector3(sg * a + 0.09, y + 0.19, 0.09), wt * 0.8)
			if not half or sg > 0.0:
				k.box(wl, Vector3(-0.09, y + 0.13, sg * a - 0.09), Vector3(0.09, y + 0.19, sg * a + 0.09), wt * 0.8)
	k.pop()


static func roof(k: TownKit, r: Dictionary) -> void:
	if not WALLS.has(r["style"]):
		RoomShell.roof(k, r)
		return
	var w: float = r["w"] * 0.5
	var d: float = r["d"] * 0.5
	var h: float = r["h"]
	var s: Array = WALLS[r["style"]]
	var n := maxi(roundi(d * 2.0 / 4.2), 1)
	for i in n:
		var z := -d + d * 2.0 * (i + 0.5) / n
		k.beam(Vector3(-w, h - 0.22, z), Vector3(w, h - 0.22, z), 0.34, 0.44, s[5], s[4])
	var m := maxi(roundi(w * 2.0 / 1.5), 1)
	for i in m + 1:
		var x := -w + w * 2.0 * i / m
		k.beam(Vector3(x, h + 0.08, -d), Vector3(x, h + 0.08, d), 0.12, 0.16, (s[5] as Color) * 0.8, s[4])
	k.quad(L.PLANK, [Vector3(-w, h + 0.16, -d), Vector3(w, h + 0.16, -d), Vector3(w, h + 0.16, d), Vector3(-w, h + 0.16, d)], Vector3.DOWN, [Vector2(-w, -d), Vector2(w, -d), Vector2(w, d), Vector2(-w, d)], Color(0.44, 0.32, 0.27))


## 殿內木構架（中軸左右對稱）：x 柱列離中軸多遠（可以好幾列）、z 每一排柱的位置、w／d 房間半寬半深、h 柱頂高。
## 柱列上一道縱樑、柱頭斗栱、往外牆拉的橫樑。鏡頭高過屋簷時屋頂會收掉，這些留著，看起來才像木構殿堂
static func frame(k: TownKit, o: Dictionary) -> void:
	var t := _tone(o)
	var h: float = o["h"]
	var w: float = o["w"]
	var d: float = o["d"]
	var c: Color = t[1]
	for x: float in o["x"]:
		for s: float in [-1.0, 1.0]:
			var px := x * s
			for z: float in o["z"]:
				k.cyl(L.ASHLAR, Vector3(px, 0, z), 0.62, 0.52, 0.12, 12, STONE * 0.8)
				k.cyl(L.ASHLAR, Vector3(px, 0.12, z), 0.50, 0.36, 0.16, 12, STONE * 0.94)
				_post(k, t[0], Vector3(px, 0.26, z), 0.34, 0.31, h - 1.0 - 0.26, c * 1.06)
				_dougong(k, Vector3(px, h - 1.0, z), 0.95, t[0], c)
				k.col_cyl(Vector3(px, 0, z), 0.42, h)
			k.beam(Vector3(px, h - 1.32, minf(o["z"].min(), d)), Vector3(px, h - 1.32, o["z"].max()), 0.16, 0.26, c * 0.9, t[0])
			k.beam(Vector3(px, h - 0.16, -d), Vector3(px, h - 0.16, d), 0.26, 0.32, c * 0.96, t[0])
	var xm: float = (o["x"] as Array).max()
	for s: float in [-1.0, 1.0]:
		for z: float in o["z"]:
			k.beam(Vector3(s * (xm - 0.7), h - 0.44, z), Vector3(s * w, h - 0.44, z), 0.20, 0.26, c, t[0])


# ---------------------------------------------------------------------------
# 屏風：用一條條山稜拼出來的畫，每座城一個主題
# ---------------------------------------------------------------------------
## 主題 → [紙色, [由遠到近的色塊], 高低起伏的樣子]
const SCENES := {
	"mountain": [Color(0.86, 0.78, 0.60), [Color(0.62, 0.66, 0.56), Color(0.42, 0.52, 0.46), Color(0.24, 0.36, 0.34)], "peak"],
	"river": [Color(0.86, 0.80, 0.66), [Color(0.60, 0.68, 0.64), Color(0.36, 0.50, 0.54), Color(0.30, 0.40, 0.30)], "bank"],
	"pass": [Color(0.80, 0.70, 0.54), [Color(0.60, 0.56, 0.48), Color(0.44, 0.42, 0.38), Color(0.28, 0.28, 0.27)], "peak"],
	"terrace": [Color(0.86, 0.82, 0.64), [Color(0.62, 0.70, 0.46), Color(0.46, 0.58, 0.32), Color(0.30, 0.44, 0.26)], "step"],
	"forge": [Color(0.80, 0.62, 0.42), [Color(0.56, 0.38, 0.30), Color(0.40, 0.27, 0.24), Color(0.24, 0.19, 0.19)], "peak"],
	"desert": [Color(0.88, 0.74, 0.50), [Color(0.84, 0.62, 0.36), Color(0.72, 0.48, 0.27), Color(0.54, 0.35, 0.21)], "dune"],
	"sea": [Color(0.80, 0.80, 0.70), [Color(0.52, 0.64, 0.66), Color(0.32, 0.48, 0.54), Color(0.18, 0.32, 0.40)], "wave"],
	"pine": [Color(0.82, 0.78, 0.64), [Color(0.66, 0.68, 0.58), Color(0.34, 0.46, 0.32), Color(0.20, 0.32, 0.22)], "bank"],
}


static func _ridge_y(kind: String, j: int, u: float) -> float:
	var p := j * 2.37
	match kind:
		"peak":
			return 0.66 - j * 0.19 + 0.13 * sin(u * 5.1 + p) + 0.08 * absf(sin(u * 11.3 + p * 1.7)) - 0.05 * absf(sin(u * 23.0 + p))
		"step":
			return snappedf(0.68 - j * 0.20 + 0.13 * sin(u * 4.0 + p), 0.055)
		"dune":
			return 0.52 - j * 0.15 + 0.10 * absf(sin(u * 3.3 + p))
		"wave":
			return 0.50 - j * 0.15 + 0.045 * absf(sin(u * 17.0 + p))
	return 0.60 - j * 0.20 + 0.11 * sin(u * 3.7 + p) + 0.03 * sin(u * 13.0 + p)


## 立地大屏風：n 扇、每扇寬 pw、畫心高 ph；兩端往前彎。theme 見 SCENES；正面朝 +Z
static func screen(k: TownKit, o: Dictionary) -> void:
	var n: int = o.get("n", 6)
	var pw: float = o.get("pw", 0.95)
	var ph: float = o.get("ph", 2.5)
	var sc: Array = SCENES[o.get("theme", "mountain")]
	var wood := Color(0.42, 0.27, 0.22)
	var y0 := 0.45
	var bend: float = o.get("bend", 9.0)
	# 每扇的角度：中間平、兩邊往前收
	var at := Vector3.ZERO
	var spots: Array = []
	for i in n:
		var a := -(i + 0.5 - n * 0.5) * bend
		var dir := Vector3(cos(deg_to_rad(a)), 0, -sin(deg_to_rad(a)))
		spots.append([at + dir * pw * 0.5, a])
		at += dir * pw
	var mid := at * 0.5
	for i in n:
		k.push_at((spots[i][0] as Vector3) - Vector3(mid.x, 0, minf(mid.z, 0.0) + 0.0), spots[i][1])
		var hw := pw * 0.5
		var tall := ph + 0.10 * (1.0 - absf(i + 0.5 - n * 0.5) / (n * 0.5)) * 3.0
		k.box(L.WOOD, Vector3(-hw, 0.0, -0.05), Vector3(hw, y0, 0.05), wood, 0, "-y")
		k.box(L.WOOD, Vector3(-hw + 0.1, 0.12, 0.05), Vector3(hw - 0.1, y0 - 0.1, 0.07), wood * 1.35, 0, "-z")
		k.box(L.WOOD, Vector3(-hw, y0 + tall, -0.06), Vector3(hw, y0 + tall + 0.13, 0.06), wood, 0)
		k.box(L.GOLD, Vector3(-hw * 0.7, y0 + tall + 0.13, -0.04), Vector3(hw * 0.7, y0 + tall + 0.19, 0.04), Color(0.8, 0.7, 0.6), 0, "-y")
		k.quad(L.WOOD, [Vector3(-hw, y0, -0.05), Vector3(hw, y0, -0.05), Vector3(hw, y0 + tall, -0.05), Vector3(-hw, y0 + tall, -0.05)], Vector3.FORWARD, [Vector2(0, 0), Vector2(0, pw), Vector2(tall, pw), Vector2(tall, 0)], wood * 1.2)
		for s: float in [-1.0, 1.0]:
			k.box(L.WOOD, Vector3(minf(s * hw, s * (hw - 0.05)), 0, -0.07), Vector3(maxf(s * hw, s * (hw - 0.05)), y0 + tall + 0.1, 0.07), wood * 0.9, 1, "-y")
		_strip(k, -hw + 0.05, hw - 0.05, y0, func(_u: float) -> float: return y0 + tall, 0.0, 0.02, sc[0], 1)
		for j in 3:
			var f := func(x: float) -> float: return y0 + tall * _ridge_y(sc[2], j, (i + 0.5 + x / pw) * 6.0 / n)
			_strip(k, -hw + 0.05, hw - 0.05, y0, f, 0.0, 0.028 + j * 0.008, sc[1][j], 9)
		_vignette(k, o.get("theme", "mountain"), i, n, pw, y0, tall)
		k.pop()
	k.col_box(Vector3(-n * pw * 0.5, 0, -0.2), Vector3(n * pw * 0.5, ph + 0.5, 0.35))


## 沿 x 切成 seg 條的色塊，上緣高度由 f 決定
static func _strip(k: TownKit, x0: float, x1: float, y0: float, f: Callable, _y: float, z: float, c: Color, seg: int) -> void:
	for i in seg:
		var a := lerpf(x0, x1, float(i) / seg)
		var b := lerpf(x0, x1, float(i + 1) / seg)
		var ya: float = f.call(a)
		var yb: float = f.call(b)
		k.quad(L.CLOTH, [Vector3(a, y0, z), Vector3(b, y0, z), Vector3(b, yb, z), Vector3(a, ya, z)], Vector3.BACK, [Vector2(a, -y0), Vector2(b, -y0), Vector2(b, -yb), Vector2(a, -ya)], c)


## 畫裡的小東西：關樓、小船、松樹、月牙湖
static func _vignette(k: TownKit, theme: String, i: int, n: int, pw: float, y0: float, tall: float) -> void:
	var z := 0.062
	var dot := func(x: float, y: float, w: float, h: float, c: Color) -> void:
		k.quad(L.CLOTH, [Vector3(x - w, y, z), Vector3(x + w, y, z), Vector3(x + w, y + h, z), Vector3(x - w, y + h, z)], Vector3.BACK, [Vector2(0, 0), Vector2(w * 2, 0), Vector2(w * 2, -h), Vector2(0, -h)], c)
	var peak := func(x: float, y: float, w: float, h: float, c: Color) -> void:
		k.tri(L.CLOTH, Vector3(x - w, y, z), Vector3(x + w, y, z), Vector3(x, y + h, z), Vector3.BACK, Vector2(0, 0), Vector2(w * 2, 0), Vector2(w, -h), c)
	match theme:
		"pass":
			if i % 2 == 0:
				var y: float = y0 + tall * _ridge_y("peak", 1, (i + 0.5) * 6.0 / n) - 0.04
				dot.call(0.0, y, pw * 0.13, 0.26, Color(0.66, 0.60, 0.50))
				peak.call(0.0, y + 0.26, pw * 0.2, 0.14, Color(0.34, 0.16, 0.13))
		"river", "sea":
			if i % 2 == 1:
				var y := y0 + tall * (0.30 if i % 4 == 1 else 0.40)
				dot.call(0.05, y, pw * 0.2, 0.05, Color(0.26, 0.18, 0.15))
				peak.call(0.0, y + 0.06, pw * 0.13, 0.34, Color(0.88, 0.82, 0.70))
		"mountain", "pine", "terrace":
			if i % 2 == 0:
				var x := pw * 0.2 * (1 if i % 4 == 0 else -1)
				var y := y0 + tall * 0.12
				dot.call(x, y, 0.02, 0.5, Color(0.26, 0.20, 0.17))
				for q in 3:
					peak.call(x, y + 0.22 + q * 0.15, 0.20 - q * 0.045, 0.18, Color(0.16, 0.27, 0.20))
		"desert":
			if i == n / 2:
				k.cyl(L.CLOTH, Vector3(0, y0 + tall * 0.74, z - 0.03), 0.0, 0.0, 0.01, 6)
				dot.call(0.0, y0 + tall * 0.20, pw * 0.36, 0.09, Color(0.40, 0.58, 0.60))
				dot.call(pw * 0.1, y0 + tall * 0.20 + 0.09, pw * 0.2, 0.04, Color(0.40, 0.58, 0.60))
		"forge":
			if i % 2 == 1:
				dot.call(0.0, y0 + tall * 0.22, pw * 0.12, 0.30, Color(0.36, 0.24, 0.21))
				dot.call(0.0, y0 + tall * 0.22, pw * 0.05, 0.12, Color(1.0, 0.56, 0.22))


# ---------------------------------------------------------------------------
# 燈火、布幔、欄杆
# ---------------------------------------------------------------------------
## 落地宮燈：木桿、四角小頂、發光的燈身
static func floorlamp(k: TownKit, o: Dictionary) -> void:
	var c := Color(0.42, 0.28, 0.24)
	var h: float = o.get("h", 1.75)
	for a: float in [0.0, 90.0]:
		k.push_at(Vector3.ZERO, a)
		k.box(L.WOOD, Vector3(-0.28, 0, -0.05), Vector3(0.28, 0.1, 0.05), c, 0, "-y")
		k.pop()
	k.box(L.WOOD, Vector3(-0.04, 0.1, -0.04), Vector3(0.04, h - 0.25, 0.04), c, 1)
	k.frustum(L.CLOTH, Vector2(-0.13, -0.13), Vector2(0.13, 0.13), h - 0.25, Vector2(-0.19, -0.19), Vector2(0.19, 0.19), h + 0.2, GLOW, false)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.beam(Vector3(sx * 0.14, h - 0.27, sz * 0.14), Vector3(sx * 0.2, h + 0.2, sz * 0.2), 0.035, 0.035, c)
	k.frustum(L.WOOD, Vector2(-0.30, -0.30), Vector2(0.30, 0.30), h + 0.2, Vector2(-0.07, -0.07), Vector2(0.07, 0.07), h + 0.38, c, false)
	k.box(L.WOOD, Vector3(-0.17, h - 0.31, -0.17), Vector3(0.17, h - 0.25, 0.17), c)
	if o.get("light", false):
		RoomParts.light(k, Vector3(0, h + 0.5, 0), LAMP, o.get("e", 1.5), o.get("range", 6.0))
	k.col_cyl(Vector3.ZERO, 0.22, h)


## 掛著的暖白紙燈籠（旅店）：y 燈的中心、top 掛在哪個高度
static func lamp(k: TownKit, o: Dictionary) -> void:
	var y: float = o["y"]
	var r: float = o.get("r", 0.21)
	k.beam(Vector3(0, y + r * 1.6, 0), Vector3(0, o.get("top", y + 0.7), 0), 0.03, 0.03, TownKit.DARK)
	k.cyl(L.CLOTH, Vector3(0, y - r * 1.4, 0), r * 0.7, r, r * 0.5, 8, GLOW, false)
	k.cyl(L.CLOTH, Vector3(0, y - r * 0.9, 0), r, r, r * 1.8, 8, GLOW, false)
	k.cyl(L.CLOTH, Vector3(0, y + r * 0.9, 0), r, r * 0.7, r * 0.5, 8, GLOW, false)
	for s: float in [-1.45, 1.38]:
		k.cyl(L.WOOD, Vector3(0, y + s * r, 0), r * 0.76, r * 0.76, 0.05, 8, Color(0.36, 0.24, 0.20))
	k.box(L.CLOTH, Vector3(-0.025, y - r * 1.45 - 0.3, -0.025), Vector3(0.025, y - r * 1.45, 0.025), Color(0.52, 0.14, 0.10))
	if o.get("light", false):
		RoomParts.light(k, Vector3(0, y - 0.5, 0), LAMP, o.get("e", 1.6), o.get("range", 6.5))


## 銅火盆：三足大盆，裡面是炭（不冒明火）
static func basin(k: TownKit, o: Dictionary) -> void:
	for i in 3:
		var a := TAU * i / 3.0
		k.beam(Vector3(sin(a) * 0.44, 0, cos(a) * 0.44), Vector3(sin(a) * 0.34, 0.4, cos(a) * 0.34), 0.11, 0.11, BRONZE, L.METAL)
	k.cyl(L.METAL, Vector3(0, 0.32, 0), 0.38, 0.62, 0.34, 14, BRONZE, false)
	k.cyl(L.METAL, Vector3(0, 0.66, 0), 0.68, 0.68, 0.08, 14, BRONZE * 1.2)
	k.cyl(L.SOIL, Vector3(0, 0.73, 0), 0.58, 0.54, 0.025, 12, Color(0.40, 0.38, 0.38))
	for i in 7:
		var a := i * 2.4
		k.blob(L.HAY, Vector3(sin(a) * 0.07 * i, 0.76, cos(a) * 0.07 * i), Vector3(0.09, 0.05, 0.08), Color(1.0, 0.30, 0.09, 0.0) if i % 2 else Color(0.24, 0.20, 0.20), 6, 3)
	if o.get("light", false):
		RoomParts.light(k, Vector3(0, 1.3, 0), Color(1.0, 0.54, 0.26), o.get("e", 1.4), 5.0)
	k.col_cyl(Vector3.ZERO, 0.66, 0.9)


## 火鍋爐：旅店門口煮茶湯的銅爐，冒著熱氣
static func firepot(k: TownKit, o: Dictionary) -> void:
	basin(k, {"nat": o["nat"], "light": true})
	k.cyl(L.METAL, Vector3(0, 0.74, 0), 0.34, 0.42, 0.34, 12, BRONZE * 0.9, false)
	k.cyl(L.METAL, Vector3(0, 1.08, 0), 0.45, 0.1, 0.16, 12, BRONZE * 1.1)
	var s := TownFx.smoke(0.2, Color(0.9, 0.9, 0.9, 0.5))
	s.position = k.xf * Vector3(0, 1.2, 0)
	k.extra.append(s)


## 靠牆的紅布幔：w 寬、y 上緣，一段段垂下來，兩側收成直幔
static func swag(k: TownKit, o: Dictionary) -> void:
	var w: float = o["w"]
	var y: float = o["y"]
	var z: float = o.get("z", 0.5)
	var c: Color = o.get("c", Color(0.42, 0.11, 0.09))
	var n: int = o.get("n", 5)
	k.beam(Vector3(-w * 0.5 - 0.2, y, z), Vector3(w * 0.5 + 0.2, y, z), 0.12, 0.14, RED, L.WOOD)
	const SEG := 8
	for i in n:
		var x0 := -w * 0.5 + w * i / n
		for j in SEG:
			var a := float(j) / SEG
			var b := float(j + 1) / SEG
			var da := 0.28 + 0.55 * sin(a * PI)
			var db := 0.28 + 0.55 * sin(b * PI)
			var xa := x0 + w / n * a
			var xb := x0 + w / n * b
			k.quad(L.CLOTH, [Vector3(xa, y - da, z + 0.05), Vector3(xb, y - db, z + 0.05), Vector3(xb, y, z + 0.02), Vector3(xa, y, z + 0.02)], Vector3.BACK, [Vector2(xa, da), Vector2(xb, db), Vector2(xb, 0), Vector2(xa, 0)], c * (0.82 + 0.3 * absf(sin(a * PI))))
			k.beam(Vector3(xa, y - da, z + 0.06), Vector3(xb, y - db, z + 0.06), 0.03, 0.06, Color(0.76, 0.58, 0.28), L.CLOTH)
	for s: float in [-1.0, 1.0]:
		k.push_at(Vector3(s * (w * 0.5 + 0.1), 0, z))
		curtain(k, {"nat": "b", "w": 0.8, "y": y, "ln": o.get("ln", 3.4), "c": c})
		k.pop()


## 直幔：w 寬、y 上緣、ln 長；中間束起來
static func curtain(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 0.8)
	var y: float = o["y"]
	var ln: float = o.get("ln", 2.0)
	var c: Color = o.get("c", Color(0.74, 0.66, 0.50))
	var n := 5
	for i in n:
		for e: Array in [[1.0, 0.62, 0.0, 0.62], [0.62, 0.85, 0.62, 1.0]]:
			var xa := (float(i) / n - 0.5) * w
			var xb := (float(i + 1) / n - 0.5) * w
			var z0 := 0.05 if i % 2 else 0.0
			var z1 := 0.0 if i % 2 else 0.05
			for f: float in [1.0, -1.0]:
				k.quad(L.CLOTH, [Vector3(xa * e[0], y - ln * e[2], z0), Vector3(xb * e[0], y - ln * e[2], z1), Vector3(xb * e[1], y - ln * e[3], z1), Vector3(xa * e[1], y - ln * e[3], z0)], Vector3(0, 0, f), [Vector2(xa, ln * e[2]), Vector2(xb, ln * e[2]), Vector2(xb, ln * e[3]), Vector2(xa, ln * e[3])], c * (0.84 if i % 2 else 1.0))
	k.box(L.GOLD, Vector3(-w * 0.33, y - ln * 0.65, -0.03), Vector3(w * 0.33, y - ln * 0.61, 0.09), Color(0.9, 0.8, 0.7))


## 竹簾：半捲著，w 寬、y 上緣、ln 放下多長
static func blind(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 1.8) * 0.5
	var y: float = o["y"]
	var ln: float = o.get("ln", 0.7)
	var c := Color(0.86, 0.72, 0.48)
	for s: float in [1.0, -1.0]:
		k.quad(L.THATCH, [Vector3(-w, y - ln, 0), Vector3(w, y - ln, 0), Vector3(w, y, 0), Vector3(-w, y, 0)], Vector3(0, 0, s), [Vector2(ln, -w), Vector2(ln, w), Vector2(0, w), Vector2(0, -w)], c)
	k.beam(Vector3(-w - 0.05, y - ln, 0), Vector3(w + 0.05, y - ln, 0), 0.14, 0.14, c * 0.9, L.THATCH)
	k.beam(Vector3(-w - 0.05, y, 0), Vector3(w + 0.05, y, 0), 0.06, 0.08, BROWN * 0.8)


## 木欄杆：ln 長（沿 x），朱紅；tone 換木料
static func rail(k: TownKit, o: Dictionary) -> void:
	var t := _tone(o)
	var ln: float = o["ln"]
	var hl := ln * 0.5
	var c: Color = t[1]
	for y: Array in [[0.10, 0.18], [0.52, 0.58], [0.84, 0.95]]:
		k.box(t[0], Vector3(-hl, y[0], -0.05), Vector3(hl, y[1], 0.05), c, 0)
	var n := maxi(roundi(ln / 1.3), 1)
	for i in n + 1:
		var x := -hl + ln * i / n
		k.box(t[0], Vector3(x - 0.07, 0, -0.07), Vector3(x + 0.07, 1.08, 0.07), c * 1.06, 1, "-y")
		k.box(L.GOLD, Vector3(x - 0.08, 1.08, -0.08), Vector3(x + 0.08, 1.13, 0.08), BRONZE * 1.3)
	for i in n * 4:
		var x := -hl + ln * (i + 0.5) / (n * 4)
		k.box(t[0], Vector3(x - 0.02, 0.18, -0.02), Vector3(x + 0.02, 0.52, 0.02), c * 0.86, 1, "-y+y")
	k.col_box(Vector3(-hl, 0, -0.09), Vector3(hl, 1.1, 0.09))


# ---------------------------------------------------------------------------
# 大廳擺設
# ---------------------------------------------------------------------------
## 兵器架：ln 長，n 支長兵器直立（槍、戟、長柄刀輪流）
static func weapons(k: TownKit, o: Dictionary) -> void:
	var ln: float = o.get("ln", 2.2)
	var hl := ln * 0.5
	var c := Color(0.44, 0.27, 0.22)
	for y: float in [0.42, 1.18]:
		k.box(L.WOOD, Vector3(-hl, y, -0.06), Vector3(hl, y + 0.09, 0.06), c, 0)
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * hl - 0.05, 0, -0.05), Vector3(s * hl + 0.05, 1.4, 0.05), c, 1, "-y")
		k.box(L.WOOD, Vector3(s * hl - 0.06, 0, -0.34), Vector3(s * hl + 0.06, 0.1, 0.34), c * 0.9, 2, "-y")
	var n: int = o.get("n", 6)
	for i in n:
		var x := -hl + ln * (i + 0.5) / n
		var h := 2.2 + 0.12 * (i % 3)
		k.beam(Vector3(x, 0.08, 0.08), Vector3(x, h, 0.08), 0.045, 0.045, Color(0.62, 0.36, 0.28))
		k.frustum(L.METAL, Vector2(x - 0.07, 0.065), Vector2(x + 0.07, 0.095), h, Vector2(x - 0.008, 0.075), Vector2(x + 0.008, 0.085), h + 0.42, STEEL * 1.3, false)
		k.cyl(L.CLOTH, Vector3(x, h - 0.14, 0.08), 0.09, 0.04, 0.16, 6, Color(0.52, 0.12, 0.09))
		if i % 3 == 1:                         # 戟的月牙
			k.box(L.METAL, Vector3(x + 0.05, h + 0.02, 0.065), Vector3(x + 0.17, h + 0.07, 0.095), STEEL)
			k.box(L.METAL, Vector3(x + 0.15, h - 0.08, 0.065), Vector3(x + 0.21, h + 0.2, 0.095), STEEL * 1.2)
		elif i % 3 == 2:                       # 長柄刀
			k.frustum(L.METAL, Vector2(x - 0.03, 0.06), Vector2(x + 0.15, 0.1), h - 0.02, Vector2(x + 0.02, 0.07), Vector2(x + 0.07, 0.09), h + 0.55, STEEL * 1.2, false)
	k.col_box(Vector3(-hl - 0.05, 0, -0.3), Vector3(hl + 0.05, 1.5, 0.3))


## 領主主座：深木寬椅、弧形靠背、暗紅坐墊。金邊的寬榻（RoomParts.throne）只有皇帝用
static func lordseat(k: TownKit, _o: Dictionary) -> void:
	var c := Color(0.46, 0.27, 0.21)
	k.box(L.WOOD, Vector3(-0.85, 0, -0.6), Vector3(0.85, 0.14, 0.75), c * 0.8, 0, "-y")
	k.box(L.WOOD, Vector3(-0.72, 0.14, -0.42), Vector3(0.72, 0.52, 0.42), c, 0, "-y")
	k.box(L.WOOD, Vector3(-0.62, 0.2, 0.42), Vector3(0.62, 0.44, 0.45), c * 1.4, 0, "-z")
	k.box(L.CLOTH, Vector3(-0.62, 0.52, -0.36), Vector3(0.62, 0.61, 0.40), Color(0.36, 0.10, 0.08))
	for i in 5:                                    # 弧形靠背：中間高、往兩側降成扶手
		var x := (i - 2) * 0.32
		var y := 1.72 - 0.10 * absf(i - 2)
		k.box(L.WOOD, Vector3(x - 0.15, 0.52, -0.50), Vector3(x + 0.15, y, -0.42), c * (1.0 if i % 2 else 1.18), 1, "-y")
		k.box(L.WOOD, Vector3(x - 0.17, y, -0.54), Vector3(x + 0.17, y + 0.1, -0.38), c * 0.8, 0)
	k.decor("crest_b", Vector3(0, 1.32, -0.42), Vector3.RIGHT, 0.7, RoomShell.PAL["b"]["ink"])
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * 0.76, 1.42, -0.44), Vector3(s * 0.76, 1.0, 0.40), 0.10, 0.12, c * 0.9)
		k.box(L.WOOD, Vector3(s * 0.76 - 0.05, 0.14, 0.32), Vector3(s * 0.76 + 0.05, 1.0, 0.42), c * 0.9, 1, "-y")
		k.blob(L.GOLD, Vector3(s * 0.76, 1.03, 0.42), Vector3(0.08, 0.08, 0.08), BRONZE * 1.5, 6, 4)
	k.col_box(Vector3(-0.85, 0, -0.6), Vector3(0.85, 1.5, 0.45))


## 官員座席：矮案＋椅子，椅子在 −Z、面向 +Z；set 案上的東西
static func seat(k: TownKit, o: Dictionary) -> void:
	k.push_at(Vector3(0, 0, 0.55))
	RoomParts.table(k, {"nat": "b", "ln": o.get("ln", 1.3), "w": 0.62, "h": 0.62, "bench": false, "set": o.get("set", "tea")})
	k.pop()
	k.push_at(Vector3(0, 0, -0.35))
	RoomParts.chair(k, {"nat": "b", "back": 1.12})
	k.pop()


## 戰鼓：立在木架上
static func drum(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0)
	k.push(Transform3D(Basis().scaled(Vector3.ONE * s), Vector3.ZERO))
	for sg: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(sg * 0.86 - 0.07, 0, -0.07), Vector3(sg * 0.86 + 0.07, 1.75, 0.07), Color(0.44, 0.27, 0.22), 1, "-y")
		k.box(L.WOOD, Vector3(sg * 0.86 - 0.08, 0, -0.5), Vector3(sg * 0.86 + 0.08, 0.12, 0.5), Color(0.40, 0.25, 0.20), 2, "-y")
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 1.15, -0.38)))
	k.cyl(L.REDWALL, Vector3.ZERO, 0.60, 0.72, 0.38, 14, RED * 1.1, false)
	k.cyl(L.REDWALL, Vector3(0, 0.38, 0), 0.72, 0.60, 0.38, 14, RED * 1.1, false)
	k.cyl(L.GOLD, Vector3(0, 0.70, 0), 0.63, 0.63, 0.06, 14, BRONZE * 1.4, false)
	k.cyl(L.CLOTH, Vector3(0, 0.75, 0), 0.60, 0.60, 0.015, 14, Color(0.80, 0.70, 0.54))
	k.pop()
	k.pop()
	k.col_box(Vector3(-0.95, 0, -0.45) * s, Vector3(0.95, 1.8, 0.45) * s)


## 編鐘：兩層木架掛一排銅鐘
static func chimes(k: TownKit, o: Dictionary) -> void:
	var hl: float = o.get("ln", 3.2) * 0.5
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * hl - 0.08, 0, -0.08), Vector3(s * hl + 0.08, 2.35, 0.08), RED, 1, "-y")
		k.box(L.ASHLAR, Vector3(s * hl - 0.2, 0, -0.4), Vector3(s * hl + 0.2, 0.2, 0.4), STONE * 0.8, -1, "-y")
	for e: Array in [[2.25, 8, 0.16], [1.35, 6, 0.24]]:
		k.box(L.WOOD, Vector3(-hl - 0.2, e[0], -0.09), Vector3(hl + 0.2, e[0] + 0.14, 0.09), RED * 1.06, 0)
		for i in int(e[1]):
			var x: float = -hl + hl * 2.0 * (i + 0.5) / e[1]
			var b: float = e[2] * (0.8 + 0.4 * i / float(e[1]))
			k.cyl(L.METAL, Vector3(x, e[0] - b * 2.4, 0), b, b * 0.68, b * 2.0, 8, BRONZE * 1.1)
			k.beam(Vector3(x, e[0] - b * 0.4, 0), Vector3(x, e[0], 0), 0.04, 0.04, BRONZE, L.METAL)
	k.col_box(Vector3(-hl - 0.2, 0, -0.4), Vector3(hl + 0.2, 2.3, 0.4))


## 旗架：三面三角小旗
static func flags(k: TownKit, o: Dictionary) -> void:
	k.box(L.WOOD, Vector3(-0.55, 0, -0.2), Vector3(0.55, 0.35, 0.2), Color(0.40, 0.26, 0.21), 0, "-y")
	for i in 3:
		var x := (i - 1) * 0.38
		var tip := Vector3(x * 1.5, 2.9 - 0.2 * absf(i - 1), 0)
		k.beam(Vector3(x, 0.3, 0), tip, 0.045, 0.045, Color(0.62, 0.40, 0.30))
		for s: float in [-1.0, 1.0]:
			k.tri(L.CLOTH, tip - Vector3(0, 0.1, 0), tip - Vector3(0.02, 1.0, 0), tip + Vector3(0.82, -0.62, 0.06), Vector3(0, 0, s), Vector2(0, 0), Vector2(0, 1), Vector2(0.9, 0.5), o.get("c", Color(0.42, 0.11, 0.09)) if i != 1 else Color(0.70, 0.52, 0.24))
	k.col_box(Vector3(-0.55, 0, -0.2), Vector3(0.55, 1.6, 0.2))


## 牆上的大輿圖：木框＋地圖
static func wallmap(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 3.0)
	var y: float = o.get("y", 2.7)
	k.box(L.WOOD, Vector3(-s * 0.5 - 0.1, y - s * 0.41 - 0.1, 0.02), Vector3(s * 0.5 + 0.1, y + s * 0.41 + 0.1, 0.09), Color(0.42, 0.27, 0.22), 0, "-z")
	k.decor("map", Vector3(0, y, 0.08), Vector3.RIGHT, s)


## 船模：擺在木座上。s 大小
static func ship(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0)
	k.push(Transform3D(Basis().scaled(Vector3.ONE * s), Vector3.ZERO))
	k.box(L.WOOD, Vector3(-1.0, 0, -0.35), Vector3(1.0, 0.7, 0.35), Color(0.44, 0.28, 0.23), 0, "-y")
	k.frustum(L.WOOD, Vector2(-0.8, -0.16), Vector2(0.75, 0.16), 0.78, Vector2(-1.1, -0.30), Vector2(1.05, 0.30), 1.12, Color(0.78, 0.56, 0.42), false)
	k.box(L.WOOD, Vector3(-1.05, 1.12, -0.28), Vector3(-0.45, 1.36, 0.28), Color(0.70, 0.46, 0.36), 0, "-y")
	for e: Array in [[-0.1, 1.5], [0.55, 1.15]]:
		k.beam(Vector3(e[0], 1.1, 0), Vector3(e[0], 1.1 + e[1], 0), 0.045, 0.045, Color(0.60, 0.42, 0.32))
		for f: float in [-1.0, 1.0]:
			k.quad(L.CLOTH, [Vector3(e[0] - 0.36, 1.25, 0.03 * f), Vector3(e[0] + 0.3, 1.25, 0.03 * f), Vector3(e[0] + 0.2, 1.0 + e[1], 0.03 * f), Vector3(e[0] - 0.24, 1.0 + e[1], 0.03 * f)], Vector3(0, 0, f), [Vector2(0, 0), Vector2(0.6, 0), Vector2(0.5, -1), Vector2(0.1, -1)], Color(0.82, 0.70, 0.52))
		for q in 4:
			var y: float = 1.3 + q * (e[1] - 0.3) / 4.0
			k.beam(Vector3(e[0] - 0.34, y, 0.0), Vector3(e[0] + 0.28, y, 0.0), 0.03, 0.09, Color(0.52, 0.34, 0.26))
	k.pop()
	k.col_box(Vector3(-1.05, 0, -0.35) * s, Vector3(1.05, 1.3, 0.35) * s)


## 銅錠、刀坯、礦石：鍛山城的貢品架
static func ingots(k: TownKit, o: Dictionary) -> void:
	k.box(L.PLANK, Vector3(-0.95, 0, -0.42), Vector3(0.95, 0.72, 0.42), Color(0.50, 0.33, 0.27), -1, "-y")
	k.box(L.CLOTH, Vector3(-0.98, 0.72, -0.45), Vector3(0.98, 0.75, 0.45), Color(0.40, 0.12, 0.10))
	var kind: String = o.get("kind", "bars")
	if kind == "bars":
		for r in 3:
			for i in 4 - r:
				var x := (i - (3 - r) * 0.5) * 0.36
				k.frustum(L.METAL, Vector2(x - 0.16, -0.26), Vector2(x + 0.16, 0.26), 0.75 + r * 0.15, Vector2(x - 0.11, -0.22), Vector2(x + 0.11, 0.22), 0.89 + r * 0.15, Color(1.1, 0.74, 0.46) if i % 2 == r % 2 else Color(0.8, 0.82, 0.9), false)
	elif kind == "ore":
		for i in 9:
			k.blob(L.CRAG, Vector3(k.rng.randf_range(-0.6, 0.6), 0.82 + 0.05 * (i % 3), k.rng.randf_range(-0.22, 0.22)), Vector3(0.18, 0.15, 0.16), [Color(0.80, 0.48, 0.34), Color(0.46, 0.60, 0.52), Color(0.60, 0.58, 0.60)][i % 3], 6, 4)
	else:                                      # 刀架
		for i in 3:
			var y := 0.95 + i * 0.22
			k.beam(Vector3(-0.72, y, 0), Vector3(0.30, y + 0.03, 0), 0.03, 0.08, STEEL * 1.2, L.METAL)
			k.beam(Vector3(0.30, y + 0.03, 0), Vector3(0.62, y, 0), 0.05, 0.06, Color(0.34, 0.16, 0.14))
			k.box(L.GOLD, Vector3(0.28, y - 0.05, -0.05), Vector3(0.33, y + 0.11, 0.05), BRONZE * 1.4)
		for x: float in [-0.5, 0.45]:
			k.box(L.WOOD, Vector3(x - 0.04, 0.75, -0.1), Vector3(x + 0.04, 1.55, -0.03), Color(0.40, 0.26, 0.21), 1)
	k.col_box(Vector3(-0.98, 0, -0.45), Vector3(0.98, 1.0, 0.45))


## 鑄爐：磚砌圓爐，爐口發亮（鍛山城的大廳兩側）
static func furnace(k: TownKit, o: Dictionary) -> void:
	var c := Color(0.62, 0.58, 0.56)
	k.cyl(L.BRICK, Vector3.ZERO, 1.05, 0.98, 0.9, 12, c, false)
	k.cyl(L.BRICK, Vector3(0, 0.9, 0), 0.98, 0.46, 1.1, 12, c)
	k.cyl(L.BRICK, Vector3(0, 2.0, 0), 0.42, 0.36, o.get("top", 5.5) - 2.0, 10, c * 0.86, false)
	k.cyl(L.METAL, Vector3(0, 0.86, 0), 1.03, 1.03, 0.09, 12, Color(0.6, 0.6, 0.64), false)
	k.box(L.HAY, Vector3(-0.34, 0.22, 0.92), Vector3(0.34, 0.78, 1.0), Color(1.0, 0.40, 0.12, 0.0))
	for e: Array in [[-0.46, -0.34, 0.1, 0.9], [0.34, 0.46, 0.1, 0.9], [-0.46, 0.46, 0.78, 0.95]]:
		k.box(L.ASHLAR, Vector3(e[0], e[2], 0.8), Vector3(e[1], e[3], 1.1), STONE * 0.7)
	RoomParts.light(k, Vector3(0, 0.9, 1.6), Color(1.0, 0.46, 0.18), o.get("e", 2.6), 7.0)
	k.col_cyl(Vector3.ZERO, 1.08, 3.0)


## 岩壁：從牆裡凸出來的山石（靠牆，w 寬、h 高）
static func crag(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 4.0)
	var h: float = o.get("h", 4.5)
	var n := maxi(roundi(w / 0.9), 2)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * w / n
		var hh := h * k.rng.randf_range(0.62, 1.0)
		var dz := k.rng.randf_range(0.6, 1.15)
		k.frustum(L.CRAG, Vector2(x - 0.7, 0), Vector2(x + 0.7, dz), 0.0, Vector2(x - 0.4, 0), Vector2(x + 0.35, dz * 0.4), hh, Color(0.62, 0.60, 0.58) * k.rng.randf_range(0.86, 1.1), false, "-z")
	k.col_box(Vector3(-w * 0.5 - 0.2, 0, 0), Vector3(w * 0.5 + 0.2, h, 0.9))


## 長花槽：石槽裡一排排稻苗／茶樹
static func planter(k: TownKit, o: Dictionary) -> void:
	var hl: float = o["ln"] * 0.5
	var hw: float = o.get("w", 0.9) * 0.5
	var kind: String = o.get("kind", "tea")
	k.box(L.ASHLAR, Vector3(-hl, 0, -hw), Vector3(hl, 0.42, hw), STONE * 0.82, -1, "-y")
	k.box(L.SOIL, Vector3(-hl + 0.1, 0.42, -hw + 0.1), Vector3(hl - 0.1, 0.44, hw - 0.1), Color(0.6, 0.5, 0.42), -1, "-y")
	var n := int(hl * 2.0 / (0.55 if kind == "tea" else 0.3))
	for i in n:
		var x := -hl + (i + 0.5) * hl * 2.0 / n
		for z: float in ([0.0] if hw < 0.5 else [-hw * 0.45, hw * 0.45]):
			if kind == "tea":
				k.blob(L.THATCH, Vector3(x, 0.62, z), Vector3(0.30, 0.24, 0.26) * k.rng.randf_range(0.85, 1.1), Color(0.34, 0.50, 0.26) * k.rng.randf_range(0.85, 1.1), 8, 4)
			else:
				for q in 5:
					k.beam(Vector3(x, 0.42, z), Vector3(x + k.rng.randf_range(-0.16, 0.16), k.rng.randf_range(0.8, 1.05), z + k.rng.randf_range(-0.16, 0.16)), 0.025, 0.025, Color(0.72, 0.80, 0.34) * k.rng.randf_range(0.8, 1.1), L.HAY)
	k.col_box(Vector3(-hl, 0, -hw), Vector3(hl, 0.9, hw))


## 大花瓶：插著枝條
static func vase(k: TownKit, o: Dictionary) -> void:
	var c: Color = o.get("c", Color(0.62, 0.76, 0.72))
	k.box(L.WOOD, Vector3(-0.24, 0, -0.24), Vector3(0.24, 0.62, 0.24), Color(0.42, 0.27, 0.22), 1, "-y")
	k.cyl(L.CLOTH, Vector3(0, 0.62, 0), 0.12, 0.2, 0.22, 10, c, false)
	k.cyl(L.CLOTH, Vector3(0, 0.84, 0), 0.2, 0.07, 0.26, 10, c, false)
	k.cyl(L.CLOTH, Vector3(0, 1.10, 0), 0.07, 0.11, 0.1, 10, c)
	for i in 5:
		var e := Vector3(k.rng.randf_range(-0.34, 0.34), k.rng.randf_range(1.6, 2.0), k.rng.randf_range(-0.14, 0.14))
		k.beam(Vector3(0, 1.15, 0), e, 0.025, 0.025, Color(0.40, 0.28, 0.22))
		k.blob(L.CLOTH, e, Vector3(0.06, 0.06, 0.06), Color(0.86, 0.46, 0.42), 5, 3)
		k.blob(L.CLOTH, e * Vector3(0.6, 0.9, 0.6), Vector3(0.05, 0.05, 0.05), Color(0.90, 0.62, 0.56), 5, 3)
	k.col_box(Vector3(-0.24, 0, -0.24), Vector3(0.24, 1.2, 0.24))


# ---------------------------------------------------------------------------
# 水
# ---------------------------------------------------------------------------
static func _kerb_box(k: TownKit, lo: Vector3, hi: Vector3) -> void:
	k.box(L.ASHLAR, lo, hi, STONE * 0.92, -1, "-y")


## 穿過大廳的水渠：ln 長（沿 x）、w 寬；兩岸石緣，水面略低於石緣，走不進去
static func channel(k: TownKit, o: Dictionary) -> void:
	var hl: float = o["ln"] * 0.5
	var hw: float = o.get("w", 1.8) * 0.5
	k.quad(L.WATER, [Vector3(-hl, 0.10, -hw), Vector3(hl, 0.10, -hw), Vector3(hl, 0.10, hw), Vector3(-hl, 0.10, hw)], Vector3.UP, [Vector2(-hl, -hw), Vector2(hl, -hw), Vector2(hl, hw), Vector2(-hl, hw)], Color(0.70, 0.92, 0.94))
	for s: float in [-1.0, 1.0]:
		_kerb_box(k, Vector3(-hl, 0, s * hw - 0.14), Vector3(hl, 0.26, s * hw + 0.14))
		if o.get("ends", true):
			_kerb_box(k, Vector3(s * hl - 0.12, 0, -hw), Vector3(s * hl + 0.12, 0.26, hw))
	if o.get("lotus", true):
		for i in int(hl * 2.0 / 1.1):
			var p := Vector3(k.rng.randf_range(-hl + 0.4, hl - 0.4), 0.12, k.rng.randf_range(-hw + 0.3, hw - 0.3))
			k.cyl(L.THATCH, p, 0.22, 0.24, 0.015, 8, Color(0.34, 0.52, 0.30))
			if i % 3 == 0:
				k.blob(L.CLOTH, p + Vector3(0, 0.08, 0), Vector3(0.1, 0.08, 0.1), Color(0.92, 0.62, 0.62), 6, 3)
	k.col_box(Vector3(-hl, 0, -hw - 0.14), Vector3(hl, 1.0, hw + 0.14))


## 月牙池：r 外半徑，缺口朝 +Z
static func crescent(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 2.6)
	const SEG := 18
	var out := func(i: int) -> Vector3:
		var a := PI + (float(i) / SEG - 0.5) * PI * 1.24
		return Vector3(sin(a) * r, 0, cos(a) * r)
	var inn := func(i: int) -> Vector3:
		var t := float(i) / SEG
		var a := PI + (t - 0.5) * PI * 1.24
		return Vector3(sin(a) * r, 0, cos(a) * r) + Vector3(0, 0, r * 0.62 * sin(t * PI))
	var up := Vector3(0, 0.10, 0)
	for i in SEG:
		var q := [out.call(i), out.call(i + 1), inn.call(i + 1), inn.call(i)]
		k.quad(L.WATER, q.map(func(v: Vector3) -> Vector3: return v + up), Vector3.UP, q.map(func(v: Vector3) -> Vector2: return Vector2(v.x, v.z)), Color(0.62, 0.92, 0.94))
		for f: Callable in [out, inn]:
			var a: Vector3 = f.call(i)
			var b: Vector3 = f.call(i + 1)
			k.beam(a + Vector3(0, 0.13, 0), b + Vector3(0, 0.13, 0), 0.26, 0.26, Color(0.92, 0.80, 0.62), L.SANDSTONE)
		k.col_hull(PackedVector3Array((q + q.map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0.9, 0)))))


## 木矮榻：鋪毯子、靠枕、小几（沙月城）：w 寬、d 深，靠牆
static func divan(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 3.0) * 0.5
	var d: float = o.get("d", 1.5)
	k.box(L.PLANK, Vector3(-w, 0, 0.05), Vector3(w, 0.38, d), Color(0.52, 0.34, 0.27), -1, "-y-z")
	k.decor("rug", Vector3(0, 0.36, d * 0.52), Vector3.RIGHT, minf(w * 1.05, d * 1.1), Color(1.0, 0.86, 0.74), Vector3.FORWARD)
	for i in 4:
		var x := (i - 1.5) * w * 0.48
		k.blob(L.CLOTH, Vector3(x, 0.58, 0.26), Vector3(w * 0.21, 0.20, 0.15), [Color(0.52, 0.16, 0.11), Color(0.22, 0.40, 0.42), Color(0.72, 0.50, 0.22)][i % 3], 8, 5)
	k.push_at(Vector3(0, 0.38, d * 0.62))
	RoomParts.rtable(k, {"nat": "b", "square": true, "r": 0.34, "h": 0.28, "n": 0, "set": "tea"})
	k.pop()
	k.col_box(Vector3(-w, 0, 0), Vector3(w, 0.6, d))


# ---------------------------------------------------------------------------
# 旅店
# ---------------------------------------------------------------------------
## 把任一個零件放到 y 高的樓座上：id 零件、y 樓板高，其他選項照傳
static func up(k: TownKit, o: Dictionary) -> void:
	var p := o.duplicate()
	p.erase("y")
	if o.has("py"):
		p["y"] = o["py"]
	k.push_at(Vector3(0, o["y"], 0))
	RoomParts.build(o["id"], k, p)
	k.pop()


## 樓上雅座一間：桌、凳、隔屏
static func loft(k: TownKit, o: Dictionary) -> void:
	k.push_at(Vector3(0, o["y"], 0))
	RoomParts.rtable(k, {"nat": "b", "square": true, "r": 0.5, "n": 4, "set": "tea"})
	if o.get("side", true):
		k.push_at(Vector3(1.55, 0, 0), 90.0)
		divider(k, {"nat": "b", "ln": 1.7, "h": 1.9})
		k.pop()
	k.pop()


## 大木梯：沿 +x 往上，兩側扶手；w 寬、h 高、run 長。現在還不能上去：底下拉一條繩、整座擋住
static func steps(k: TownKit, o: Dictionary) -> void:
	var hw: float = o.get("w", 2.0) * 0.5
	var h: float = o["h"]
	var run: float = o["run"]
	var c := BROWN
	var n := roundi(h / 0.22)
	for i in n:
		var x := run * i / n
		var y := h * (i + 1) / n
		k.box(L.PLANK, Vector3(x, y - 0.06, -hw), Vector3(x + run / n + 0.05, y, hw), c * 1.1)
		k.box(L.WOOD, Vector3(x + run / n, y - 0.02, -hw), Vector3(x + run / n + 0.03, y + h / n - 0.05, hw), c * 0.66, 2, "-y+y")
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(0, 0.05, s * hw), Vector3(run, h - 0.02, s * hw), 0.12, 0.38, c * 0.86)
		k.beam(Vector3(0, 0.98, s * hw), Vector3(run, h + 0.95, s * hw), 0.10, 0.10, c)
		k.beam(Vector3(0, 0.56, s * hw), Vector3(run, h + 0.53, s * hw), 0.06, 0.07, c * 0.9)
		for i in 7:
			var x := run * i / 6.0
			var big := i == 0 or i == 6
			var t := 0.09 if big else 0.04
			k.box(L.WOOD, Vector3(x - t, h * i / 6.0 - 0.05, s * hw - t), Vector3(x + t, h * i / 6.0 + (1.15 if big else 0.96), s * hw + t), c, 1)
	# 樓梯口的小平台，靠 −Z 那側接樓座
	k.box(L.PLANK, Vector3(run, h - 0.12, -hw), Vector3(run + 1.5, h, hw), c * 1.1)
	for x: float in [run + 0.1, run + 1.4]:
		k.box(L.WOOD, Vector3(x - 0.1, 0, hw - 0.2), Vector3(x + 0.1, h + 1.1, hw), c, 1, "-y")
	k.beam(Vector3(run, h + 0.95, hw - 0.1), Vector3(run + 1.5, h + 0.95, hw - 0.1), 0.10, 0.10, c)
	k.beam(Vector3(run, h + 0.5, hw - 0.1), Vector3(run + 1.5, h + 0.5, hw - 0.1), 0.06, 0.07, c)
	k.beam(Vector3(run + 1.42, h + 0.95, -hw), Vector3(run + 1.42, h + 0.95, hw - 0.1), 0.10, 0.10, c)
	k.col_box(Vector3(run + 1.3, 0, hw - 0.2), Vector3(run + 1.5, h, hw))
	k.beam(Vector3(-0.06, 0.78, -hw), Vector3(-0.06, 0.62, 0), 0.05, 0.05, Color(0.52, 0.14, 0.10), L.CLOTH)
	k.beam(Vector3(-0.06, 0.62, 0), Vector3(-0.06, 0.78, hw), 0.05, 0.05, Color(0.52, 0.14, 0.10), L.CLOTH)
	k.col_box(Vector3(-0.12, 0, -hw - 0.05), Vector3(run, h, hw + 0.05))


## 酒罈架：靠牆，rows 層、每層 n 個，紅布封口
static func jarrack(k: TownKit, o: Dictionary) -> void:
	var n: int = o.get("n", 5)
	var rows: int = o.get("rows", 3)
	var hw := n * 0.27 + 0.1
	var c := BROWN * 0.86
	for r in rows + 1:
		k.box(L.PLANK, Vector3(-hw, 0.08 + r * 0.74, 0.02), Vector3(hw, 0.14 + r * 0.74, 0.62), c, 0, "-z")
	for s: float in [-1.0, 0.0, 1.0]:
		for z: float in [0.06, 0.56]:
			k.box(L.WOOD, Vector3(s * hw - 0.05, 0, z - 0.04), Vector3(s * hw + 0.05, 0.14 + rows * 0.74, z + 0.04), c * 0.9, 1, "-y")
	for r in rows:
		for i in n:
			if k.rng.randf() < 0.1:
				continue
			var p := Vector3((i + 0.5 - n * 0.5) * 0.54, 0.14 + r * 0.74, 0.32)
			if absf(p.x) < 0.06:
				p.x += 0.12
			_jar(k, p, 0.78)
	k.col_box(Vector3(-hw, 0, 0), Vector3(hw, 2.2, 0.66))


static func _jar(k: TownKit, p: Vector3, s: float) -> void:
	var c := Color(0.58, 0.36, 0.27) * k.rng.randf_range(0.82, 1.12)
	k.cyl(L.ADOBE, p, 0.15 * s, 0.27 * s, 0.30 * s, 9, c, false)
	k.cyl(L.ADOBE, p + Vector3(0, 0.30 * s, 0), 0.27 * s, 0.13 * s, 0.28 * s, 9, c, false)
	k.cyl(L.CLOTH, p + Vector3(0, 0.54 * s, 0), 0.18 * s, 0.13 * s, 0.15 * s, 8, Color(0.58, 0.14, 0.10))


## 八仙桌：方桌＋四條長凳
static func btable(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 0.68)
	RoomParts.rtable(k, {"nat": "b", "square": true, "r": r, "n": 0, "set": o.get("set", "tea")})
	k.box(L.WOOD, Vector3(-r + 0.04, 0.56, -r + 0.04), Vector3(r - 0.04, 0.68, r - 0.04), BROWN * 0.7, 0, "-y+y")
	for i in 4:
		if i in (o.get("skip", []) as Array):
			continue
		k.push_at(Vector3.ZERO, i * 90.0)
		k.push_at(Vector3(0, 0, r + 0.42))
		RoomParts.bench(k, {"nat": "b", "ln": r * 1.7})
		k.pop()
		k.pop()


## 木格隔屏：ln 長、h 高，上半鏤空、下半木板
static func divider(k: TownKit, o: Dictionary) -> void:
	var hl: float = o["ln"] * 0.5
	var h: float = o.get("h", 2.0)
	var c := BROWN * 0.92
	k.box(L.PLANK, Vector3(-hl, 0.06, -0.03), Vector3(hl, h * 0.42, 0.03), c)
	for y: float in [0.0, h * 0.42, h * 0.78, h]:
		k.box(L.WOOD, Vector3(-hl, y, -0.05), Vector3(hl, y + 0.07, 0.05), c * 0.86, 0)
	var n := maxi(roundi(hl * 2.0 / 0.22), 2)
	for i in n + 1:
		var x := -hl + hl * 2.0 * i / n
		var big := i == 0 or i == n
		var t := 0.05 if big else 0.018
		k.box(L.WOOD, Vector3(x - t, 0.0 if big else h * 0.42, -t), Vector3(x + t, h + (0.12 if big else 0.0), t), c * (0.86 if big else 1.0), 1)
	k.col_box(Vector3(-hl, 0, -0.08), Vector3(hl, h, 0.08))


## 帳房用的算盤、帳冊，放在櫃檯上（y = 檯面高）
static func abacus(k: TownKit, o: Dictionary) -> void:
	var y: float = o.get("y", 1.09)
	k.box(L.WOOD, Vector3(-0.3, y, -0.14), Vector3(0.3, y + 0.035, 0.14), Color(0.36, 0.22, 0.18))
	for i in 7:
		for z: float in [-0.08, -0.01, 0.05]:
			k.blob(L.WOOD, Vector3(-0.24 + i * 0.08, y + 0.05, z), Vector3(0.03, 0.022, 0.03), Color(0.24, 0.14, 0.12), 5, 3)
	k.push_at(Vector3(0.62, 0, 0))
	k.box(L.CLOTH, Vector3(-0.15, y, -0.12), Vector3(0.15, y + 0.12, 0.12), Color(0.24, 0.30, 0.38))
	k.pop()
