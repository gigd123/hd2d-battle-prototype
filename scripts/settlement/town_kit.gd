class_name TownKit
extends RefCounted
## 蓋房子的積木：方塊、斜樑、斜屋頂、圓柱、圓錐、拱門、牆上的小圖，外加碰撞。
## 一個 TownKit 蓋一棟（或一組道具），最後 commit() 成一個節點：一個網格＋一個 StaticBody3D。
## 全部材質共用一個貼圖陣列（shaders/town_build.gdshader），所以一棟只要畫一次。
## 各國零件（TownPartsA…）只呼叫這裡的函式，不直接碰頂點。座標：建築自己的座標，地面 y = 0，正面朝 +Z。

## 材質編號 = 這個清單的順序。名稱是 art/hd/ 底下的貼圖；ROOFS 是會長苔的屋頂；WEATHER 是會發潮、有雨痕的牆
const LAYERS := ["town/ashlar", "town/rubble", "town/plaster", "town/timber", "town/plank", "town/slate", "town/shake", "town/thatch", "town/tile",
	"town/pave", "town/hay", "town/cloth", "town/soil", "plains/rock", "town/decor_window", "town/decor_door", "town/decor_sign", "town/decor_crop",
	"town/brick", "town/redwall", "town/water", "town/decor_east",
	"field/snow", "town/ice", "town/metal", "town/redbrick",
	"town/felt", "town/adobe", "town/sandstone", "town/gold", "town/slab", "town/decor_tribe", "town/decor_oasis", "town/crag",
	"town/decor_room", "town/decor_room2"]
enum L { ASHLAR, RUBBLE, PLASTER, WOOD, PLANK, SLATE, SHAKE, THATCH, TILE, PAVE, HAY, CLOTH, SOIL, ROCK, WINDOW, DOOR, SIGN, CROP, BRICK, REDWALL, WATER, EAST, SNOW, ICE, METAL, REDBRICK, FELT, ADOBE, SANDSTONE, GOLD, SLAB, TRIBE, OASIS, CRAG, ROOM, ROOM2 }
const WEATHER := [L.ASHLAR, L.RUBBLE, L.PLASTER, L.BRICK, L.REDWALL, L.REDBRICK]
## 牆上小圖在貼圖裡的位置（像素，32 像素 = 1 公尺）；跟 tools/sprite_baker/town_textures.py 對應
const DECOR := {
	"window": [L.WINDOW, Rect2(0, 0, 30, 38)], "shutters": [L.WINDOW, Rect2(32, 0, 62, 38)], "small": [L.WINDOW, Rect2(96, 0, 22, 24)],
	"gothic": [L.WINDOW, Rect2(0, 42, 40, 58)], "slit": [L.WINDOW, Rect2(44, 42, 14, 40)], "stone_window": [L.WINDOW, Rect2(60, 42, 26, 34)],
	"ivy": [L.WINDOW, Rect2(88, 42, 38, 62)],
	"door": [L.DOOR, Rect2(0, 0, 40, 68)], "arch_door": [L.DOOR, Rect2(44, 0, 78, 96)],
	"sword": [L.SIGN, Rect2(0, 0, 28, 28)], "shield": [L.SIGN, Rect2(32, 0, 28, 28)], "mug": [L.SIGN, Rect2(64, 0, 28, 28)],
	"horseshoe": [L.SIGN, Rect2(96, 0, 28, 28)], "wheat": [L.SIGN, Rect2(0, 32, 28, 28)], "target": [L.SIGN, Rect2(32, 32, 32, 32)],
	"clock": [L.SIGN, Rect2(66, 32, 40, 40)], "crest": [L.SIGN, Rect2(0, 76, 30, 36)], "goods": [L.SIGN, Rect2(34, 76, 64, 24)],
	"lattice": [L.EAST, Rect2(0, 0, 44, 34)], "bars": [L.EAST, Rect2(48, 0, 36, 30)], "plaque": [L.EAST, Rect2(88, 0, 38, 20)],
	"red_door": [L.EAST, Rect2(0, 38, 64, 76)], "farm_door": [L.EAST, Rect2(68, 38, 40, 66)],
	# 蠻族：氈門、織帶、地毯、獸皮、圓盾；綠洲的木格窗、拱門、花磚帶、棕櫚葉
	"felt_door": [L.TRIBE, Rect2(0, 64, 30, 54)], "band": [L.TRIBE, Rect2(32, 64, 64, 11)], "band2": [L.TRIBE, Rect2(32, 77, 64, 10)],
	"rug": [L.TRIBE, Rect2(32, 90, 58, 37)], "hide": [L.TRIBE, Rect2(98, 64, 28, 36)], "round_shield": [L.TRIBE, Rect2(98, 102, 25, 25)],
	"screen": [L.OASIS, Rect2(0, 0, 34, 46)], "sand_window": [L.OASIS, Rect2(36, 0, 18, 28)], "sand_door": [L.OASIS, Rect2(56, 0, 44, 70)],
	"niche": [L.OASIS, Rect2(102, 0, 25, 44)], "frieze": [L.OASIS, Rect2(56, 72, 64, 14)], "frond": [L.OASIS, Rect2(0, 96, 112, 32)],
	# 室內（大廳、旅店）
	"tapestry": [L.ROOM, Rect2(0, 0, 28, 46)], "portrait1": [L.ROOM, Rect2(30, 0, 20, 26)], "portrait2": [L.ROOM, Rect2(52, 0, 20, 26)], "portrait3": [L.ROOM, Rect2(74, 0, 20, 26)],
	"map": [L.ROOM, Rect2(96, 0, 32, 26)], "swords": [L.ROOM, Rect2(30, 28, 28, 28)], "axes": [L.ROOM, Rect2(57, 28, 34, 28)], "antlers": [L.ROOM, Rect2(91, 28, 37, 25)],
	"scroll1": [L.ROOM, Rect2(0, 50, 14, 46)], "scroll2": [L.ROOM, Rect2(16, 50, 14, 46)], "scroll3": [L.ROOM, Rect2(32, 50, 14, 46)], "folding": [L.ROOM, Rect2(48, 56, 80, 52)],
	"knot": [L.ROOM, Rect2(0, 100, 46, 12)], "iron_band": [L.ROOM, Rect2(0, 114, 64, 12)], "ledger": [L.ROOM, Rect2(70, 112, 28, 14)],
	"crest_a": [L.ROOM2, Rect2(0, 0, 21, 21)], "crest_b": [L.ROOM2, Rect2(21, 0, 21, 21)], "crest_c": [L.ROOM2, Rect2(42, 0, 21, 21)], "crest_d": [L.ROOM2, Rect2(63, 0, 21, 21)], "crest_e": [L.ROOM2, Rect2(84, 0, 21, 21)],
	"books": [L.ROOM2, Rect2(0, 24, 40, 44)], "jars": [L.ROOM2, Rect2(42, 24, 44, 44)], "cups": [L.ROOM2, Rect2(88, 24, 40, 30)], "tools": [L.ROOM2, Rect2(86, 56, 42, 24)],
	"shield1": [L.ROOM2, Rect2(0, 72, 25, 25)], "shield2": [L.ROOM2, Rect2(27, 72, 25, 25)], "shield3": [L.ROOM2, Rect2(54, 72, 25, 25)],
	"tall_window": [L.ROOM2, Rect2(84, 78, 24, 50)], "blanket": [L.ROOM2, Rect2(0, 100, 60, 28)], "notices": [L.ROOM2, Rect2(110, 106, 18, 22)], "fish": [L.ROOM2, Rect2(110, 80, 16, 24)],
}
const DARK := Color(0.80, 0.76, 0.74)        # 深色木樑
const IRON := Color(0.42, 0.42, 0.47)

static var _material: ShaderMaterial = null

var xf := Transform3D.IDENTITY
var _stack: Array[Transform3D] = []
var _v := PackedVector3Array()
var _n := PackedVector3Array()
var _c := PackedColorArray()
var _uv := PackedVector2Array()
var _uv2 := PackedVector2Array()
var _cols: Array = []                        # [形狀, 位置, 碰撞層]
var rng := RandomNumberGenerator.new()
var extra: Array[Node3D] = []                # 會動的附件（水車輪子、煙、火），commit 時掛上去
# 整棟換材質：伊斯卡爾王國沿用 A 國零件時用（TownPartsC）
var stone := Color.WHITE                     # 石牆（ASHLAR、RUBBLE）再乘這個色調
var remap := {}                              # 材質編號 → 換成哪一種
var tints := {}                              # 材質編號（換過之後）→ 整棟再乘的色調
var tribe := {}                              # 蠻族據點：這個部落的旗色與圖騰（TribeFlags.TRIBES 的一筆）
var snowy := false                           # 屋頂鋪一層雪、屋簷掛冰柱
var indoor := false                          # 室內：牆不發潮、沒有雨痕
var smoky := false                           # 煙囪、屋頂煙口冒煙


static func material() -> ShaderMaterial:
	if _material == null:
		var imgs: Array[Image] = []
		for n: String in LAYERS:
			var img: Image = (load(HdField.TEX + n + ".png") as Texture2D).get_image()
			img.convert(Image.FORMAT_RGBA8)
			img.generate_mipmaps()
			imgs.append(img)
		var arr := Texture2DArray.new()
		arr.create_from_images(imgs)
		_material = ShaderMaterial.new()
		_material.shader = load("res://shaders/town_build.gdshader")
		_material.set_shader_parameter("tex", arr)
		_material.set_shader_parameter("snow_layer", L.SNOW)
		_material.set_shader_parameter("roof_from", L.SLATE)
		_material.set_shader_parameter("roof_to", L.TILE + 1)
		_material.set_shader_parameter("occl_radius", 3.0)
		_material.set_shader_parameter("occl_strength", 1.0)
	return _material


func push(t: Transform3D) -> void:
	_stack.append(xf)
	xf = xf * t


## 移到 at、水平轉 deg 度
func push_at(at: Vector3, deg := 0.0) -> void:
	push(Transform3D(Basis(Vector3.UP, deg_to_rad(deg)), at))


func pop() -> void:
	xf = _stack.pop_back()


func is_empty() -> bool:
	return _v.is_empty()


# ---------------------------------------------------------------------------
# 面
# ---------------------------------------------------------------------------
## 三角形；n = 朝外的法線（頂點順序自動轉成正面朝外）
func tri(layer: int, a: Vector3, b: Vector3, c: Vector3, n: Vector3, ua: Vector2, ub: Vector2, uc: Vector2, tint := Color.WHITE) -> void:
	layer = remap.get(layer, layer)
	if layer == L.ASHLAR or layer == L.RUBBLE:
		tint *= stone
	elif layer == L.METAL:
		tint *= Color(0.62, 0.64, 0.68)
	if tints.has(layer):
		tint *= tints[layer]
	if (b - a).cross(c - a).dot(n) > 0.0:
		var t := b
		b = c
		c = t
		var u := ub
		ub = uc
		uc = u
	var nn := (xf.basis * n).normalized()
	var w := layer in WEATHER and not indoor
	for i in 3:
		var p: Vector3 = xf * (a if i == 0 else (b if i == 1 else c))
		_v.append(p)
		_n.append(nn)
		_c.append(tint)
		_uv.append(ua if i == 0 else (ub if i == 1 else uc))
		_uv2.append(Vector2(layer, maxf(p.y, 0.0) if w else -1.0))


func quad(layer: int, p: Array, n: Vector3, uv: Array, tint := Color.WHITE) -> void:
	tri(layer, p[0], p[1], p[2], n, uv[0], uv[1], uv[2], tint)
	tri(layer, p[0], p[2], p[3], n, uv[0], uv[2], uv[3], tint)


## 方塊。grain ≥ 0：木紋沿那一軸；skip：不畫的面（"-y" 之類，貼地或靠牆看不到的面可以省）
func box(layer: int, lo: Vector3, hi: Vector3, tint := Color.WHITE, grain := -1, skip := "") -> void:
	const NAMES := ["x", "y", "z"]
	for ax in 3:
		for s: int in [-1, 1]:
			if skip != "" and skip.contains(("-" if s < 0 else "+") + NAMES[ax]):
				continue
			var n := Vector3.ZERO
			n[ax] = s
			var a := (ax + 1) % 3
			var b := (ax + 2) % 3
			var p: Array = []
			var uv: Array = []
			for k: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var v := Vector3.ZERO
				v[ax] = hi[ax] if s > 0 else lo[ax]
				v[a] = hi[a] if k.x else lo[a]
				v[b] = hi[b] if k.y else lo[b]
				p.append(v)
				uv.append(_box_uv(v, ax, grain))
			quad(layer, p, n, uv, tint)


static func _box_uv(v: Vector3, ax: int, grain: int) -> Vector2:
	if grain >= 0:
		if ax == grain:
			return Vector2(v[(ax + 1) % 3], v[(ax + 2) % 3])
		return Vector2(v[grain], v[3 - ax - grain])
	return Vector2(v.x, v.z) if ax == 1 else (Vector2(v.z, -v.y) if ax == 0 else Vector2(v.x, -v.y))


## 兩點之間的木樑：w 寬、h 厚
func beam(a: Vector3, b: Vector3, w: float, h: float, tint := DARK, layer: int = L.WOOD) -> void:
	var d := b - a
	var x := d.normalized()
	var z := x.cross(Vector3.UP)
	z = Vector3.BACK if z.length_squared() < 0.001 else z.normalized()
	push(Transform3D(Basis(x, z.cross(x), z), a))
	box(layer, Vector3(0, -h * 0.5, -w * 0.5), Vector3(d.length(), h * 0.5, w * 0.5), tint, 0)
	pop()


## 立著的圓柱／圓台／圓錐（r1 = 0）；seg 個邊。c = 底面中心
func cyl(layer: int, c: Vector3, r0: float, r1: float, h: float, seg := 12, tint := Color.WHITE, cap := true, vflip := false) -> void:
	var slope := (r0 - r1) / maxf(h, 0.01)
	var ln := Vector2(r0 - r1, h).length()
	for i in seg:
		var a0 := TAU * i / seg
		var a1 := TAU * (i + 1) / seg
		var d0 := Vector3(sin(a0), 0, cos(a0))
		var d1 := Vector3(sin(a1), 0, cos(a1))
		var n := (d0 + d1).normalized() + Vector3(0, slope, 0)
		var u0 := a0 * r0
		var u1 := a1 * r0
		var um := (u0 + u1) * 0.5
		var k := r1 / maxf(r0, 0.001)
		var up := Vector3(0, h, 0)
		var y := c.y if not vflip else 0.0
		var ua := Vector2(u0, -y)
		var ub := Vector2(u1, -y)
		var uc := Vector2(lerpf(um, u1, k), -y - ln)
		var ud := Vector2(lerpf(um, u0, k), -y - ln)
		if r1 < 0.001:
			tri(layer, c + d0 * r0, c + d1 * r0, c + up, n, ua, ub, uc, tint)
		else:
			quad(layer, [c + d0 * r0, c + d1 * r0, c + d1 * r1 + up, c + d0 * r1 + up], n, [ua, ub, uc, ud], tint)
			if cap:
				var p0 := d0 * r1
				var p1 := d1 * r1
				tri(layer, c + up, c + up + p0, c + up + p1, Vector3.UP, Vector2.ZERO, Vector2(p0.x, p0.z), Vector2(p1.x, p1.z), tint)


## 橢圓球（草堆、葉叢、動物身體）
func blob(layer: int, c: Vector3, r: Vector3, tint := Color.WHITE, seg := 8, rings := 5, half := false) -> void:
	for i in rings:
		for k in seg:
			var p: Array = []
			var uv: Array = []
			for e: Vector2i in [Vector2i(i, k), Vector2i(i, k + 1), Vector2i(i + 1, k + 1), Vector2i(i + 1, k)]:
				var b := (PI * 0.5 if half else PI) * e.x / rings
				var a := TAU * e.y / seg
				p.append(c + Vector3(sin(b) * sin(a), cos(b), sin(b) * cos(a)) * r)
				uv.append(Vector2(a * maxf(r.x, r.z), b * r.y))
			var n: Vector3 = ((p[0] + p[1] + p[2] + p[3]) * 0.25 - c) / r / r
			if i == 0:
				tri(layer, p[0], p[2], p[3], n, uv[0], uv[2], uv[3], tint)
			elif i == rings - 1 and not half:
				tri(layer, p[0], p[1], p[2], n, uv[0], uv[1], uv[2], tint)
			else:
				quad(layer, p, n, uv, tint)


## 有厚度的斜板（屋頂的一面）：a→b 是屋簷、d→c 是屋脊那一邊
func slab(layer: int, a: Vector3, b: Vector3, c: Vector3, d: Vector3, thick: float, tint := Color.WHITE, under: int = L.WOOD) -> void:
	var u := (b - a).normalized()
	var n := u.cross(d - a).normalized()
	if n.y < 0.0:
		n = -n
	var down := n * -thick
	# 貼圖往下坡方向走：v = 離屋脊多遠
	var f := func(p: Vector3) -> Vector2:
		var r := p - d
		return Vector2(r.dot(u), (r - u * r.dot(u)).length())
	quad(layer, [a, b, c, d], n, [f.call(a), f.call(b), f.call(c), f.call(d)], tint)
	quad(under, [a + down, b + down, c + down, d + down], -n, [f.call(a), f.call(b), f.call(c), f.call(d)], DARK)
	for e: Array in [[a, b], [b, c], [c, d], [d, a]]:
		var p: Vector3 = e[0]
		var q: Vector3 = e[1]
		var out := (q - p).cross(n)
		if out.dot((p + q) * 0.5 - (a + b + c + d) * 0.25) < 0.0:
			out = -out
		var ln := (q - p).length()
		quad(layer, [p, q, q + down, p + down], out, [Vector2(0, 0), Vector2(ln, 0), Vector2(ln, thick), Vector2(0, thick)], tint * 0.82)
	if snowy and layer in [L.SHAKE, L.SLATE, L.THATCH]:
		_snow_slab(a, b, c, d, n)


## 屋頂上的一層雪與屋簷的冰柱
func _snow_slab(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	var up := n * 0.17
	var p := [a, b, c, d]
	quad(L.SNOW, [a + up, b + up, c + up, d + up], n, p.map(func(v: Vector3) -> Vector2: return Vector2(v.x, v.z)))
	for i in 4:
		var q: Vector3 = p[i]
		var r: Vector3 = p[(i + 1) % 4]
		var out := (r - q).cross(n)
		if out.dot((q + r) * 0.5 - (a + b + c + d) * 0.25) < 0.0:
			out = -out
		quad(L.SNOW, [q, r, r + up, q + up], out, [Vector2(0, 0), Vector2((r - q).length(), 0), Vector2((r - q).length(), 0.17), Vector2(0, 0.17)], Color(0.86, 0.90, 0.97))
	var ln := a.distance_to(b)
	var x := 0.2
	var side := (b - a).normalized().cross(Vector3.UP)
	while x < ln - 0.2:
		var e := a.lerp(b, x / ln)
		var h := rng.randf_range(0.12, 0.5)
		for s: float in [-1.0, 1.0]:
			tri(L.SNOW, e - (b - a) / ln * 0.05, e + (b - a) / ln * 0.05, e + Vector3(0, -h, 0), side * s, Vector2(0, 0), Vector2(0.1, 0), Vector2(0.05, h), Color(0.74, 0.86, 0.98))
		x += rng.randf_range(0.16, 0.9)


## 煙囪口冒煙（smoky 才有）
func smoke(p: Vector3) -> void:
	if smoky:
		var s := TownFx.smoke()
		s.position = xf * p
		extra.append(s)

## 人字屋頂：屋脊沿 x。ln 屋脊長（含出簷）、span 屋簷到屋簷的寬（不含出簷）、y 屋簷高、rise 屋脊高出多少、over 出簷
func gable(layer: int, ln: float, span: float, y: float, rise: float, over: float, thick: float, tint := Color.WHITE) -> void:
	var s := span * 0.5
	var k := rise / s
	var h := ln * 0.5
	for sg: float in [-1.0, 1.0]:
		var ze := sg * (s + over)
		var ye := y - over * k
		slab(layer, Vector3(-h, ye, ze), Vector3(h, ye, ze), Vector3(h, y + rise, 0), Vector3(-h, y + rise, 0), thick, tint)
	# 屋脊瓦
	box(layer, Vector3(-h - 0.02, y + rise - 0.10, -0.16), Vector3(h + 0.02, y + rise + 0.09, 0.16), tint * 0.78, -1, "-y")


## 四坡屋頂（w × d，屋脊沿長邊；r = 屋脊長，0 = 金字塔）
func hip(layer: int, w: float, d: float, y: float, rise: float, r := 0.0, tint := Color.WHITE) -> void:
	var a := [Vector3(-w * 0.5, y, d * 0.5), Vector3(w * 0.5, y, d * 0.5), Vector3(w * 0.5, y, -d * 0.5), Vector3(-w * 0.5, y, -d * 0.5)]
	var p := Vector3(-r * 0.5, y + rise, 0)
	var q := Vector3(r * 0.5, y + rise, 0)
	var lz := Vector2(d * 0.5, rise).length()
	var lx := Vector2((w - r) * 0.5, rise).length()
	for s: int in [0, 2]:
		var sg := 1.0 if s == 0 else -1.0
		var e: Array = [a[0], a[1], q, p] if s == 0 else [a[3], a[2], q, p]
		quad(layer, e, Vector3(0, d * 0.5, sg * rise), [Vector2(e[0].x, lz), Vector2(e[1].x, lz), Vector2(q.x, 0), Vector2(p.x, 0)], tint)
		var f: Array = [a[1], a[2], q] if s == 0 else [a[3], a[0], p]
		tri(layer, f[0], f[1], f[2], Vector3(sg * rise, (w - r) * 0.5, 0), Vector2(f[0].z, lx), Vector2(f[1].z, lx), Vector2(0, 0), tint)
	if layer == L.SNOW:
		return
	box(L.WOOD, Vector3(-w * 0.5, y - 0.18, -d * 0.5), Vector3(w * 0.5, y, d * 0.5), DARK, 0, "+y")
	if snowy:
		box(L.SNOW, Vector3(-w * 0.5, y - 0.02, -d * 0.5), Vector3(w * 0.5, y + 0.17, d * 0.5), Color(0.86, 0.90, 0.97), -1, "-y+y")
		hip(L.SNOW, w, d, y + 0.17, rise, r)


## 牆上的小圖：p = 中心、right = 圖的右邊方向；凸出牆面一點點
func decor(id: String, p: Vector3, right := Vector3.RIGHT, scale := 1.0, tint := Color.WHITE, up := Vector3.UP) -> void:
	var r: Rect2 = DECOR[id][1]
	var n := right.cross(up).normalized()
	var x := right * r.size.x / 64.0 * scale
	var y := up * r.size.y / 64.0 * scale
	var o := p + n * 0.035
	var u0 := r.position / 32.0
	var u1 := r.end / 32.0
	quad(DECOR[id][0], [o - x - y, o + x - y, o + x + y, o - x + y], n, [Vector2(u0.x, u1.y), u1, Vector2(u1.x, u0.y), u0], tint)


## 部落圖騰（白色圖案，染成旗的 ink 色）：21 × 21 像素，scale 1 = 0.66 公尺
func emblem(p: Vector3, right := Vector3.RIGHT, scale := 1.0, tint := Color.WHITE, up := Vector3.UP) -> void:
	var i: int = tribe.get("totem", 0)
	var u0 := Vector2(i % 6, i / 6) * 21.0 / 32.0
	var u1 := u0 + Vector2.ONE * 21.0 / 32.0
	var x := right * 0.328 * scale
	var y := up * 0.328 * scale
	var n := right.cross(up).normalized()
	quad(L.TRIBE, [p - x - y, p + x - y, p + x + y, p - x + y], n, [Vector2(u0.x, u1.y), u1, Vector2(u1.x, u0.y), u0], tint)


## 一排作物的一段，從 a 到 b：row 0 菜、1 麥、2 豆架；off = 貼圖從哪裡開始（相鄰的段要接得起來）
func crop_row(row: int, a: Vector3, b: Vector3, off: float, tint := Color.WHITE) -> void:
	var top: float = [0.0, 24.0, 72.0][row] / 32.0
	var bot: float = [20.0, 64.0, 120.0][row] / 32.0
	var h := bot - top
	var ln := b.x - a.x
	for lean: float in [-0.16, 0.16]:
		for s: float in [-1.0, 1.0]:      # 背面不畫，所以正反各一張
			quad(L.CROP, [a + Vector3(0, 0, -lean), b + Vector3(0, 0, -lean), b + Vector3(0, h, lean), a + Vector3(0, h, lean)], Vector3(0, 0.6, s),
				[Vector2(off, bot - 0.01), Vector2(off + ln, bot - 0.01), Vector2(off + ln, top + 0.01), Vector2(off, top + 0.01)], tint)


## 上窄下寬的方塊（斜牆、墩台）：底面 lo0～hi0（x, z）在 y0，頂面 lo1～hi1 在 y1；solid = 加碰撞
func frustum(layer: int, lo0: Vector2, hi0: Vector2, y0: float, lo1: Vector2, hi1: Vector2, y1: float, tint := Color.WHITE, solid := true, skip := "") -> void:
	var a := [Vector3(lo0.x, y0, hi0.y), Vector3(hi0.x, y0, hi0.y), Vector3(hi0.x, y0, lo0.y), Vector3(lo0.x, y0, lo0.y)]
	var b := [Vector3(lo1.x, y1, hi1.y), Vector3(hi1.x, y1, hi1.y), Vector3(hi1.x, y1, lo1.y), Vector3(lo1.x, y1, lo1.y)]
	const NAMES := ["+z", "+x", "-z", "-x"]
	for i in 4:
		if skip.contains(NAMES[i]):
			continue
		var j := (i + 1) % 4
		var out: Vector3 = [Vector3.BACK, Vector3.RIGHT, Vector3.FORWARD, Vector3.LEFT][i]
		var n := (a[j] - a[i] as Vector3).cross(b[i] - a[i] as Vector3).normalized()
		if n.dot(out) < 0.0:
			n = -n
		var ax := 0 if i % 2 == 0 else 2
		quad(layer, [a[i], a[j], b[j], b[i]], n, [Vector2(a[i][ax], -y0), Vector2(a[j][ax], -y0), Vector2(b[j][ax], -y1), Vector2(b[i][ax], -y1)], tint)
	quad(layer, b, Vector3.UP, [Vector2(b[0].x, b[0].z), Vector2(b[1].x, b[1].z), Vector2(b[2].x, b[2].z), Vector2(b[3].x, b[3].z)], tint)
	if solid:
		col_hull(PackedVector3Array(a + b))


## 開了尖拱門洞的牆塊（batter = 前後兩面往上收進多少，d 是底部厚度）：寬 w、高 h、厚 d（z 從 −d/2 到 d/2），門洞寬 ow、直牆高 spring、拱頂高 apex
func arch_wall(layer: int, w: float, h: float, d: float, ow: float, spring: float, apex: float, tint := Color.WHITE, batter := 0.0) -> void:
	var hw := w * 0.5
	var ho := ow * 0.5
	var hd := d * 0.5
	var zy := func(y: float) -> float: return hd - batter * y / h
	for s: float in [-1.0, 1.0]:
		frustum(layer, Vector2(minf(s * ho, s * hw), -hd), Vector2(maxf(s * ho, s * hw), hd), 0.0, Vector2(minf(s * ho, s * hw), -hd + batter), Vector2(maxf(s * ho, s * hw), hd - batter), h, tint)
		const SEG := 7
		var prev := Vector2(ho, spring)
		for i in range(1, SEG + 1):
			var t := float(i) / SEG
			var cur := Vector2(ho * (1.0 - pow(t, 1.7)), spring + (apex - spring) * sin(t * PI * 0.5))
			for z: float in [-1.0, 1.0]:
				var za: float = z * zy.call(prev.y)
				var zb: float = z * zy.call(cur.y)
				var zt: float = z * zy.call(h)
				quad(layer, [Vector3(s * prev.x, prev.y, za), Vector3(s * cur.x, cur.y, zb), Vector3(s * cur.x, h, zt), Vector3(s * prev.x, h, zt)], Vector3(0, batter / h, z),
					[Vector2(s * prev.x, -prev.y), Vector2(s * cur.x, -cur.y), Vector2(s * cur.x, -h), Vector2(s * prev.x, -h)], tint)
				# 拱圈石
				var o := Vector3(0, 0, signf(z) * 0.07)
				var e := Vector2(cur.y - prev.y, prev.x - cur.x).normalized() * 0.42
				quad(L.ASHLAR, [Vector3(s * prev.x, prev.y, za) + o, Vector3(s * cur.x, cur.y, zb) + o, Vector3(s * (cur.x + e.x), cur.y + e.y, zb) + o, Vector3(s * (prev.x + e.x), prev.y + e.y, za) + o],
					Vector3(0, 0, signf(z)), [Vector2(i, 0), Vector2(i + 1, 0), Vector2(i + 1, 0.42), Vector2(i, 0.42)], Color(1.12, 1.10, 1.06))
			var n := Vector3(-s * (cur.y - prev.y), -(prev.x - cur.x), 0)
			quad(layer, [Vector3(s * prev.x, prev.y, -zy.call(prev.y)), Vector3(s * cur.x, cur.y, -zy.call(cur.y)), Vector3(s * cur.x, cur.y, zy.call(cur.y)), Vector3(s * prev.x, prev.y, zy.call(prev.y))], n,
				[Vector2(-hd, prev.y), Vector2(-hd, cur.y), Vector2(hd, cur.y), Vector2(hd, prev.y)], tint * 0.8)
			prev = cur
	box(layer, Vector3(-ho, h - 0.02, -hd + batter), Vector3(ho, h, hd - batter), tint, -1, "-y-x+x-z+z")
	col_box(Vector3(-ho, apex, -hd), Vector3(ho, h, hd))


## 城垛：沿 x 從 x0 到 x1 的一排（厚 t，靠在 z）；底下一圈矮胸牆
func crenels(layer: int, x0: float, x1: float, y: float, z: float, t := 0.45, tint := Color.WHITE) -> void:
	box(layer, Vector3(x0, y, z - t * 0.5), Vector3(x1, y + 0.55, z + t * 0.5), tint, -1, "-y")
	var n := maxi(roundi((x1 - x0) / 1.7), 1)
	var step := (x1 - x0) / n
	for i in n:
		var c := x0 + (i + 0.5) * step
		box(layer, Vector3(c - step * 0.29, y + 0.5, z - t * 0.5), Vector3(c + step * 0.29, y + 1.25, z + t * 0.5), tint, -1, "-y")
		box(layer, Vector3(c - step * 0.33, y + 1.25, z - t * 0.62), Vector3(c + step * 0.33, y + 1.36, z + t * 0.62), tint * 1.08, -1, "-y")


# ---------------------------------------------------------------------------
# 碰撞
# ---------------------------------------------------------------------------
## horse_only：只擋馬（樓梯口用），人走得過去
func col_box(lo: Vector3, hi: Vector3, horse_only := false) -> void:
	var s := BoxShape3D.new()
	s.size = (hi - lo).max(Vector3.ONE * 0.05)
	_cols.append([s, xf * Transform3D(Basis.IDENTITY, (lo + hi) * 0.5), horse_only])


func col_cyl(c: Vector3, r: float, h: float) -> void:
	var s := CylinderShape3D.new()
	s.radius = r
	s.height = h
	_cols.append([s, xf * Transform3D(Basis.IDENTITY, c + Vector3(0, h * 0.5, 0)), false])


## 斜坡（樓梯）：沿 +x 從地面升到 h
func col_ramp(lo: Vector3, hi: Vector3) -> void:
	var s := ConvexPolygonShape3D.new()
	s.points = PackedVector3Array([Vector3(lo.x, lo.y, lo.z), Vector3(lo.x, lo.y, hi.z), Vector3(hi.x, lo.y, lo.z), Vector3(hi.x, lo.y, hi.z), Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, hi.y, hi.z)])
	_cols.append([s, xf, false])


## 任意凸多面體
func col_hull(pts: PackedVector3Array) -> void:
	var s := ConvexPolygonShape3D.new()
	s.points = pts
	_cols.append([s, xf, false])


const HORSE_LAYER := 1 << 4                 # 只有馬會撞的碰撞層


## 做成節點。occl = false：腳邊的小東西不用挖洞也不會擋到（目前全部共用同一種材質）
func commit(name := "Part") -> Node3D:
	var root := Node3D.new()
	root.name = name
	if not _v.is_empty():
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = _v
		arr[Mesh.ARRAY_NORMAL] = _n
		arr[Mesh.ARRAY_COLOR] = _c
		arr[Mesh.ARRAY_TEX_UV] = _uv
		arr[Mesh.ARRAY_TEX_UV2] = _uv2
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		mesh.surface_set_material(0, material())
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		root.add_child(mi)
	var bodies := {}
	for c: Array in _cols:
		if not bodies.has(c[2]):
			var b := StaticBody3D.new()
			if c[2]:
				b.collision_layer = HORSE_LAYER
			bodies[c[2]] = b
			root.add_child(b)
		var cs := CollisionShape3D.new()
		cs.shape = c[0]
		cs.transform = c[1]
		bodies[c[2]].add_child(cs)
	for e in extra:
		root.add_child(e)
	return root
