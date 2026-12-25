class_name SiegeFront
extends RefCounted
## 攻城戰正面城牆的國家外觀：城牆、城垛、城門拱、兩側塔樓、樓梯、城內坡道，照守方國家的建材蓋（SiegeLayout.wall_style）。
## 只有畫面。碰撞、可站的地方、雲梯缺口全部以 SiegeMap 的方塊為準，這裡只是照同一組尺寸換一張皮：
##   城垛的位置（z 除以 2 餘 0.8～2.0）、梯口矮牆、塔頂、樓梯、坡道的上表面都要跟 SiegeMap 一樣，改那邊要一起改這邊。
## 斜牆往外凸出的部分（牆腳最多 0.7 公尺）沒有碰撞；雲梯比它更斜，不會碰到。
## 座標：攻城座標（城外在 −X），y 從地面基準算起。新的國家：在 S 加一筆。

const L := TownKit.L
const W := Color.WHITE

## wall 牆身材質、tint 顏色、trim 線腳顏色、foot 牆腳顏色、batter 牆腳往外斜多少、top 走道材質、top_tint 走道顏色、butt 扶壁間距（0 = 沒有）
## stone 石材整體色調、cut 塔樓外側兩個角削掉多少、snow 積雪、log 木造（尖樁牆、木塔、木坡道）
const S := {
	"a": {"wall": L.ASHLAR, "tint": Color(0.96, 0.94, 0.90), "trim": Color(1.0, 1.0, 0.98), "foot": Color(0.88, 0.86, 0.83), "top": L.PAVE, "butt": 7.0},
	"b": {"wall": L.BRICK, "tint": Color(0.52, 0.53, 0.57), "trim": Color(0.80, 0.78, 0.75), "foot": Color(0.70, 0.69, 0.67), "top": L.PAVE, "top_tint": Color(0.9, 0.9, 0.9), "batter": 0.7},
	"b_red": {"wall": L.REDWALL, "tint": Color(0.60, 0.48, 0.46), "trim": Color(0.80, 0.78, 0.75), "foot": Color(0.70, 0.69, 0.67), "top": L.PAVE, "top_tint": Color(0.9, 0.9, 0.9), "batter": 0.7},
	"b_earth": {"wall": L.ADOBE, "tint": Color(0.94, 0.84, 0.68), "trim": Color(0.92, 0.84, 0.72), "foot": Color(0.82, 0.74, 0.62), "top": L.PAVE, "top_tint": Color(0.95, 0.88, 0.76), "batter": 0.7},
	"c": {"wall": L.RUBBLE, "tint": W, "trim": W, "foot": Color(0.86, 0.86, 0.88), "top": L.PLANK, "top_tint": Color(0.80, 0.72, 0.66), "batter": 0.6, "stone": Color(0.66, 0.68, 0.73), "cut": 1.0, "snow": true},
	"d": {"wall": L.RUBBLE, "tint": Color(0.72, 0.71, 0.70), "trim": Color(0.72, 0.71, 0.70), "foot": Color(0.66, 0.65, 0.64), "top": L.PLANK, "top_tint": Color(0.86, 0.76, 0.66), "batter": 0.35, "stone": Color(0.80, 0.79, 0.78), "log": true},
	"c_wood": {"wall": L.RUBBLE, "tint": Color(0.92, 0.92, 0.94), "trim": Color(0.92, 0.92, 0.94), "foot": Color(0.84, 0.84, 0.87), "top": L.PLANK, "top_tint": Color(0.86, 0.76, 0.66), "batter": 0.35, "stone": Color(0.94, 0.94, 0.96), "log": true, "snow": true},
	"e": {"wall": L.ASHLAR, "tint": W, "trim": W, "foot": Color(0.86, 0.86, 0.86), "top": L.PAVE, "top_tint": Color(0.56, 0.56, 0.59), "stone": Color(0.47, 0.48, 0.51), "butt": 6.0, "iron": true},
}
## 城門板（SiegeMap 的木門）在各國的顏色
const DOOR := {"b": Color(0.92, 0.40, 0.34), "b_red": Color(0.92, 0.40, 0.34), "b_earth": Color(0.80, 0.60, 0.46), "c": Color(0.72, 0.64, 0.62), "c_wood": Color(0.72, 0.64, 0.62), "d": Color(1.05, 0.92, 0.80), "e": Color(0.46, 0.46, 0.52)}
const LOG := Color(0.80, 0.68, 0.56)
const SNOW := Color(0.96, 0.98, 1.0)

var k := TownKit.new()
var lay: SiegeLayout
var s: Dictionary
var h := 0.0            # 牆頂
var tt := 0.0           # 塔頂
var bat := 0.0


static func has(style: String) -> bool:
	return S.has(style)


static func build(p_lay: SiegeLayout) -> Node3D:
	var f := SiegeFront.new()
	f.lay = p_lay
	f.s = S[p_lay.wall_style]
	f.k.stone = f.s.get("stone", W)
	f.k.rng.seed = hash(p_lay.id)
	f.h = p_lay.wall_h
	f.tt = p_lay.wall_h + p_lay.tower_h
	f.bat = f.s.get("batter", 0.0)
	f._body()
	f._parapet()
	f._gate()
	for sd: float in [-1.0, 1.0]:
		f._tower(sd)
		f._stairs(sd)
	f._ramps()
	f.k._cols.clear()          # 只有畫面
	var node := f.k.commit("SiegeFront")
	# 自己一份材質：據點的牆擋在鏡頭與玩家之間會變網點透明，正面城牆跟原本的攻城戰一樣不變（站在牆上的士兵才不會像浮在空中）
	var mat := TownKit.material().duplicate() as ShaderMaterial
	mat.set_shader_parameter("occl_target", Vector3(0, -1000, 0))
	(node.get_child(0) as MeshInstance3D).material_override = mat
	return node


## 塔樓正面的旗子要往外挪多少（斜牆才不會把旗子吃掉）
static func banner_out(style: String) -> float:
	return 0.10 + float((S.get(style, {}) as Dictionary).get("batter", 0.0)) * 0.35


func _box(layer: int, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, tint := W, grain := -1, skip := "") -> void:
	k.box(layer, Vector3(x0, y0, minf(z0, z1)), Vector3(x1, y1, maxf(z0, z1)), tint, grain, skip)


func _isnow(x0: float, x1: float, y: float, z0: float, z1: float, t := 0.09) -> void:
	if s.get("snow", false):
		_box(L.SNOW, x0 - 0.04, x1 + 0.04, y, y + t, minf(z0, z1) - 0.04, maxf(z0, z1) + 0.04, SNOW, -1, "-y")


func _log() -> bool:
	return s.get("log", false)


# ---------------------------------------------------------------------------
# 牆身：左右兩段，不含城門
# ---------------------------------------------------------------------------
func _body() -> void:
	var x0 := lay.wall_x0
	var x1 := lay.wall_x1
	var g := lay.gate_z
	for span: Vector2 in [Vector2(lay.wall_ends.x, g - lay.bastion_z.x), Vector2(g + lay.bastion_z.x, lay.wall_ends.y)]:
		var a := span.x
		var b := span.y
		_box(s["wall"], x0 - bat - 0.16, x1 + 0.1, -2.5, 0.5, a, b, s["foot"], -1, "-y")
		if _log():
			_log_wall(a, b)
		else:
			k.frustum(s["wall"], Vector2(x0 - bat, a), Vector2(x1, b), 0.0, Vector2(x0, a), Vector2(x1, b), h, s["tint"], false)
			_box(L.ASHLAR, x0 - 0.16, x0, h - 0.30, h, a, b, s["trim"], -1, "+x")
			_box(L.ASHLAR, x1, x1 + 0.12, h - 0.26, h, a, b, s["trim"], -1, "-x")
		_box(s["top"], x0 + 0.02, x1 - 0.02, h - 0.02, h + 0.04, a, b, s.get("top_tint", W), 2 if s["top"] == L.PLANK else -1, "-y")
		_details(a, b)
	# 牆頂內側的欄杆不做：士兵從坡道口上下，畫了會穿過去


## 這一點附近有沒有雲梯、城門塔樓、（inside）坡道
func _free(z: float, r: float, inside := false) -> bool:
	if absf(z - lay.gate_z) < lay.bastion_z.y + r:
		return false
	for q: float in (lay.ramp_z if inside else lay.ladder_z):
		if absf(z - q) < (lay.ramp_half if inside else SiegeMap.LADDER_HALF) + 0.3 + r:
			return false
	return true


func _details(a: float, b: float) -> void:
	var x0 := lay.wall_x0
	var step: float = s.get("butt", 0.0)
	if step > 0.0:
		var n := maxi(roundi((b - a) / step), 1)
		for i in n:
			var z := a + (i + 0.5) * (b - a) / n
			if _free(z, 0.6):
				_box(s["wall"], x0 - 0.5, x0, -2.0, h * 0.68, z - 0.5, z + 0.5, Color(s["tint"]) * 0.95, -1, "-y+x")
				k.quad(s["wall"], [Vector3(x0 - 0.5, h * 0.68, z + 0.5), Vector3(x0 - 0.5, h * 0.68, z - 0.5), Vector3(x0, h * 0.78, z - 0.5), Vector3(x0, h * 0.78, z + 0.5)],
					Vector3(-0.3, 1, 0), [Vector2(0, 0), Vector2(1, 0), Vector2(1, 0.6), Vector2(0, 0.6)], Color(s["tint"]) * 1.05)
	if _log():
		return
	# 箭孔（牆面往上收，位置跟著斜面走）
	var z := a + 3.0
	while z < b - 2.0:
		if _free(z, 0.4):
			var y := h * 0.56
			k.decor("slit", Vector3(x0 - bat * (1.0 - y / h), y, z), Vector3.BACK, 1.0, Color(s["tint"]) if s["wall"] == L.BRICK else W, Vector3(bat, h, 0).normalized())
		z += 7.0
	if s.get("snow", false):          # 牆腳的雪堆
		z = a + 1.5
		while z < b - 1.5:
			var r := k.rng.randf_range(1.0, 1.9)
			if _free(z, r):
				k.blob(L.SNOW, Vector3(x0 - bat - 0.1, -0.1, z), Vector3(0.7, k.rng.randf_range(0.35, 0.7), r), SNOW, 8, 4, true)
			z += k.rng.randf_range(3.0, 6.0)


## D 國：石基、外側一排直立原木、內側木板與立柱
func _log_wall(a: float, b: float) -> void:
	var x0 := lay.wall_x0
	var x1 := lay.wall_x1
	var y := h * 0.42
	k.frustum(L.RUBBLE, Vector2(x0 - bat, a), Vector2(x1, b), 0.0, Vector2(x0 - 0.1, a), Vector2(x1, b), y, s["tint"], false)
	_box(L.PLANK, x0 + 0.35, x1 - 0.06, y, h - 0.02, a, b, Color(0.78, 0.69, 0.60), 1, "-y+y")
	for yy: float in [y + 0.35, h - 0.5]:
		_box(L.WOOD, x0 - 0.10, x0 + 0.06, yy, yy + 0.2, a, b, LOG * 0.78, 2)
	_box(L.WOOD, x1 - 0.04, x1 + 0.12, h - 0.28, h - 0.02, a, b, LOG * 0.82, 2)
	var z := a + 1.2
	while z < b - 0.4:
		_box(L.WOOD, x1 - 0.08, x1 + 0.16, 0.0, h - 0.26, z - 0.12, z + 0.12, LOG * 0.86, 1, "-y")
		z += 2.8


# ---------------------------------------------------------------------------
# 女兒牆與城垛（位置同 SiegeMap._build_walls）
# ---------------------------------------------------------------------------
func _parapet() -> void:
	var x0 := lay.wall_x0
	var xi := lay.walk_x0 - 0.1
	var cuts := lay.ladder_z.duplicate()
	cuts.sort()
	var half := SiegeMap.LADDER_HALF + 0.1
	var z0 := lay.wall_ends.x
	var edges: Array[Vector2] = []
	for lz: float in cuts:
		edges.append(Vector2(z0, lz - half))
		z0 = lz + half
		if GameConfig.crenel_block:
			if _log():
				_box(L.WOOD, x0, xi, h, h + SiegeMap.LADDER_SILL_H, lz - half, lz + half, LOG * 0.84, 2)
			else:
				_box(s["wall"], x0, xi, h, h + SiegeMap.LADDER_SILL_H, lz - half, lz + half, Color(s["tint"]) * 0.92, -1, "-y")
	edges.append(Vector2(z0, lay.wall_ends.y))
	for e in edges:
		if _log():
			_stakes(e)
			continue
		_box(s["wall"], x0, xi, h, h + 0.55, e.x, e.y, s["tint"], -1, "-y")
		var z := ceilf(e.x / 2.0) * 2.0 + 0.8
		while z + 1.2 <= e.y:
			_box(s["wall"], x0, xi, h + 0.5, h + SiegeMap.PARAPET_H - 0.1, z, z + 1.2, s["tint"], -1, "-y")
			_box(L.ASHLAR, x0 - 0.05, xi + 0.05, h + SiegeMap.PARAPET_H - 0.1, h + SiegeMap.PARAPET_H, z - 0.05, z + 1.25, s["trim"])
			_isnow(x0, xi, h + SiegeMap.PARAPET_H, z, z + 1.2)
			z += 2.0


## 直立的原木尖樁：城垛的位置高、垛口的位置矮，視線與箭路跟石牆一樣
func _stakes(e: Vector2) -> void:
	var x0 := lay.wall_x0
	var y := h * 0.42 - 0.15
	var z := e.x + 0.17
	while z < e.y:
		var m := fposmod(z, 2.0)
		var up: float = 0.88 if m >= 0.8 else 0.42      # 尖頭另外高 0.38
		k.push(Transform3D(Basis(Vector3.UP, k.rng.randf() * TAU), Vector3(x0 + 0.18, y, z)))
		TownPartsD._log_up(k, 0.18, h + up - y, LOG * k.rng.randf_range(0.74, 1.0))
		k.pop()
		z += 0.35
	_box(L.WOOD, x0 + 0.34, x0 + 0.48, h + 0.35, h + 0.5, e.x, e.y, LOG * 0.8, 2)


# ---------------------------------------------------------------------------
# 城門：兩座塔樓之間的拱門（或木橫樑），門板是 SiegeMap 的
# ---------------------------------------------------------------------------
func _gate() -> void:
	var g := lay.gate_z
	var x0 := lay.wall_x0
	var x1 := lay.wall_x1
	var w := lay.bastion_z.x
	var gh := lay.gate_half
	var th := lay.gate_tunnel_h
	_box(s["top"], x0 + 0.02, x1 - 0.02, h - 0.02, h + 0.04, g - w, g + w, s.get("top_tint", W), 2 if s["top"] == L.PLANK else -1, "-y")
	for sd: float in [-1.0, 1.0]:
		_box(s["wall"], x0 - 0.05, x1 + 0.1, -2.5, 0.4, g + sd * gh, g + sd * w, s["foot"], -1, "-y")
	if _log():
		for sd: float in [-1.0, 1.0]:
			_box(L.PLANK, x0, x1, 0.0, h, g + sd * gh, g + sd * w, Color(0.80, 0.70, 0.60), 1, "-y")
			_box(L.WOOD, x0 - 0.16, x0 + 0.2, -0.5, h - 0.1, g + sd * gh, g + sd * (gh + 0.4), LOG, 1, "-y")
		_box(L.PLANK, x0 + 0.05, x1 - 0.05, th, h, g - w, g + w, Color(0.80, 0.70, 0.60), 2)
		for x: float in [x0 - 0.2, x0 + 1.4, x1 - 0.3]:
			_box(L.WOOD, x, x + 0.36, th - 0.02, th + 0.42, g - w, g + w, LOG * 0.92, 2)
		_box(L.WOOD, x0 - 0.12, x0 + 0.1, h - 0.35, h, g - w, g + w, LOG * 0.86, 2)
		# 門樑上的盾牌
		for z: float in [-1.5, 0.0, 1.5]:
			k.decor("shield", Vector3(x0 - 0.02, (th + 0.42 + h - 0.35) * 0.5 + 0.05, g + z), Vector3.BACK, 1.0, Color(1.0, 0.46, 0.20))
		return
	# 拱門牆：TownKit 的拱門是朝 ±Z 開的，轉 90 度
	k.push_at(Vector3((x0 + x1) * 0.5, 0, g), -90.0)
	k.arch_wall(s["wall"], w * 2.0, h, x1 - x0, gh * 2.0, th - 1.3, th, s["tint"])
	k.pop()
	_box(L.ASHLAR, x0 - 0.16, x0, h - 0.30, h, g - w, g + w, s["trim"], -1, "+x")
	_box(L.ASHLAR, x1, x1 + 0.12, h - 0.26, h, g - w, g + w, s["trim"], -1, "-x")
	var mid := (th + h) * 0.5 - 0.02
	match lay.wall_style:
		"a":
			k.decor("crest", Vector3(x0, mid, g), Vector3.BACK, 1.2)
		"b", "b_red":
			k.decor("plaque", Vector3(x0, mid, g), Vector3.BACK, 1.9)
	if s.get("iron", false):          # 升起來的鐵柵下緣
		for i in 9:
			var z := g + (i - 4) * gh * 0.24
			_box(L.ROCK, x0 + 1.2, x0 + 1.32, th - 1.1, th, z - 0.06, z + 0.06, TownKit.IRON)
		_box(L.ROCK, x0 + 1.16, x0 + 1.36, th - 0.75, th - 0.62, g - gh * 0.9, g + gh * 0.9, TownKit.IRON)


# ---------------------------------------------------------------------------
# 城門兩側的塔樓：sd = −1 北、+1 南
# ---------------------------------------------------------------------------
func _tower(sd: float) -> void:
	var g := lay.gate_z
	var z0 := g + minf(sd * lay.bastion_z.x, sd * lay.bastion_z.y)
	var z1 := g + maxf(sd * lay.bastion_z.x, sd * lay.bastion_z.y)
	var x0 := lay.bastion_x.x
	var x1 := lay.tower_x1
	var cut: float = s.get("cut", 0.0)
	var b := bat * 0.65
	var body: int = s["wall"]
	var tint: Color = s["tint"]
	if _log():
		k.frustum(L.RUBBLE, Vector2(x0 - b, z0), Vector2(x1, z1), 0.0, Vector2(x0, z0), Vector2(x1, z1), 2.2, tint, false)
		_box(L.RUBBLE, x0 - b - 0.1, x1, -2.0, 0.4, z0, z1, s["foot"], -1, "-y")
		_box(L.PLANK, x0 + 0.08, x1 - 0.05, 2.2, tt - 0.05, z0 + 0.06, z1 - 0.06, Color(0.86, 0.76, 0.66), 1, "-y")
		for z: float in [z0, z1 - 0.32]:
			_box(L.WOOD, x0 - 0.04, x0 + 0.3, 2.0, tt + 0.95, z, z + 0.32, LOG, 1)
			_box(L.WOOD, x1 - 0.32, x1, h, tt, z, z + 0.32, LOG, 1)
		for y: float in [2.3, h * 0.72, tt - 0.4]:
			_box(L.WOOD, x0 - 0.02, x0 + 0.14, y, y + 0.24, z0, z1, LOG * 0.88, 2)
		k.beam(Vector3(x0 + 0.02, 2.6, z0 + 0.3), Vector3(x0 + 0.02, h * 0.7, z1 - 0.3), 0.12, 0.16, LOG * 0.84)
		k.beam(Vector3(x0 + 0.03, 2.6, z1 - 0.3), Vector3(x0 + 0.03, h * 0.7, z0 + 0.3), 0.12, 0.16, LOG * 0.84)
	else:
		_prism(body, x0, x1, z0, z1, 0.0, tt, b, cut, tint)
		_prism(body, x0 - b - 0.14, x1, z0 - 0.02, z1 + 0.02, -2.0, 0.6, 0.0, cut, s["foot"])
		_prism(L.ASHLAR, x0 - 0.14, x1, z0 - 0.06, z1 + 0.06, tt - 0.28, tt + 0.0, 0.0, cut, s["trim"])
		if b < 0.01:
			_box(L.ASHLAR, x0 - 0.08, x0, h * 0.68, h * 0.68 + 0.22, z0, z1, s["trim"], -1, "+x")
		var y := h * 0.42
		k.decor("slit", Vector3(x0 - b * (1.0 - y / tt), y, (z0 + z1) * 0.5), Vector3.BACK, 1.1, W, Vector3(b, tt, 0).normalized())
	_box(s["top"], lay.tower_x0 - 0.45, x1 - 0.02, tt - 0.02, tt + 0.04, z0 + 0.05, z1 - 0.05, s.get("top_tint", W), 2 if s["top"] == L.PLANK else -1, "-y")
	# 塔頂城垛：正面與靠城門那一側
	var mt: int = L.PLANK if _log() else body
	var mc: Color = Color(0.84, 0.74, 0.64) if _log() else tint
	var z := z0 + 0.1
	while z + 0.8 <= z1:
		_box(mt, x0, x0 + 0.5, tt, tt + 0.7, z, z + 0.8, mc, 1 if _log() else -1, "-y")
		_isnow(x0, x0 + 0.5, tt + 0.7, z, z + 0.8)
		z += 1.4
	var side := g + sd * lay.bastion_z.x
	var x := x0 + 0.7
	while x + 0.8 <= x1:
		_box(mt, x, x + 0.8, tt, tt + 0.7, side, side + sd * 0.3, mc, 1 if _log() else -1, "-y")
		_isnow(x, x + 0.8, tt + 0.7, side, side + sd * 0.3)
		x += 1.4


## 直立的方柱：往上只有正面（−X）往內收 b；cut = 正面兩個角削掉多少
func _prism(layer: int, x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, b: float, cut: float, tint: Color) -> void:
	var p := [Vector2(x1, z1), Vector2(x0 + cut, z1), Vector2(x0, z1 - cut), Vector2(x0, z0 + cut), Vector2(x0 + cut, z0), Vector2(x1, z0)]
	var mid := Vector2((x0 + x1) * 0.5, (z0 + z1) * 0.5)
	for i in 6:
		var a: Vector2 = p[i]
		var c: Vector2 = p[(i + 1) % 6]
		var ln := a.distance_to(c)
		if ln < 0.01:
			continue
		var d := (c - a) / ln
		var n := Vector2(-d.y, d.x)
		if n.dot((a + c) * 0.5 - mid) < 0.0:
			n = -n
		var la := a - Vector2(b if a.x < x0 + cut + 0.01 else 0.0, 0)
		var lc := c - Vector2(b if c.x < x0 + cut + 0.01 else 0.0, 0)
		var u := a.dot(d)
		k.quad(layer, [Vector3(la.x, y0, la.y), Vector3(lc.x, y0, lc.y), Vector3(c.x, y1, c.y), Vector3(a.x, y1, a.y)], Vector3(n.x, 0, n.y),
			[Vector2(u, -y0), Vector2(u + ln, -y0), Vector2(u + ln, -y1), Vector2(u, -y1)], tint)
	for i in range(1, 5):
		var a: Vector2 = p[0]
		var c: Vector2 = p[i]
		var e: Vector2 = p[i + 1]
		k.tri(layer, Vector3(a.x, y1, a.y), Vector3(c.x, y1, c.y), Vector3(e.x, y1, e.y), Vector3.UP, a, c, e, tint)


## 牆頂走道上到塔頂的樓梯（階數、位置同 SiegeMap）
func _stairs(sd: float) -> void:
	var n := 7
	for i in n:
		var za := lay.gate_z + sd * (lay.stair_z1 - lay.stair_run * float(i) / n)
		var zb := lay.gate_z + sd * (lay.stair_z1 - lay.stair_run * float(i + 1) / n)
		var y := h + lay.tower_h * float(i + 1) / n
		if _log():
			_box(L.PLANK, lay.walk_x0, lay.tower_x1, y - 0.12, y, za, zb, Color(0.82, 0.72, 0.62), 0)
			_box(L.PLANK, lay.walk_x0 + 0.1, lay.tower_x1 - 0.1, h, y - 0.12, za, zb, Color(0.66, 0.57, 0.50), 1, "-y+y")
		else:
			_box(L.PAVE if s["top"] == L.PLANK else s["top"], lay.walk_x0, lay.tower_x1, h, y, za, zb, Color(s.get("top_tint", W)) * (1.0 if i % 2 == 0 else 0.9), -1, "-y")


# ---------------------------------------------------------------------------
# 城內坡道：上表面同 SiegeMap 的斜板
# ---------------------------------------------------------------------------
func _ramps() -> void:
	var x0 := lay.wall_x1 - 0.05
	var x1 := lay.wall_x1 + lay.ramp_run
	for rz in lay.ramp_z:
		var za := rz - lay.ramp_half
		var zb := rz + lay.ramp_half
		var ln := Vector2(x1 - x0, h).length()
		var n := Vector3(h, x1 - x0, 0).normalized()
		if _log():
			k.slab(L.PLANK, Vector3(x1, 0, za), Vector3(x1, 0, zb), Vector3(x0, h, zb), Vector3(x0, h, za), 0.16, Color(0.84, 0.74, 0.64))
			for i in range(1, 16):          # 防滑橫條
				var t := i / 16.0
				_box(L.WOOD, lerpf(x0, x1, t) - 0.05, lerpf(x0, x1, t) + 0.05, h * (1.0 - t) - 0.05, h * (1.0 - t) + 0.05, za + 0.1, zb - 0.1, LOG * 0.8, 2)
			for t: float in [0.12, 0.36, 0.6]:
				for z: float in [za + 0.12, zb - 0.12]:
					_box(L.WOOD, lerpf(x0, x1, t) - 0.11, lerpf(x0, x1, t) + 0.11, -0.5, h * (1.0 - t) - 0.1, z - 0.11, z + 0.11, LOG * 0.86, 1, "-y")
				k.beam(Vector3(lerpf(x0, x1, t), 0.3, za + 0.12), Vector3(lerpf(x0, x1, t), h * (1.0 - t) - 0.4, zb - 0.12), 0.12, 0.14, LOG * 0.8)
			continue
		k.quad(L.PAVE, [Vector3(x0, h, za), Vector3(x0, h, zb), Vector3(x1, 0, zb), Vector3(x1, 0, za)], n,
			[Vector2(za, 0), Vector2(zb, 0), Vector2(zb, ln), Vector2(za, ln)], s.get("top_tint", W) if s["top"] == L.PAVE else Color(0.80, 0.82, 0.86))
		for sg: float in [-1.0, 1.0]:
			var z := rz + sg * lay.ramp_half
			k.quad(s["wall"], [Vector3(x0, -1.0, z), Vector3(x1, -1.0, z), Vector3(x1, 0, z), Vector3(x0, h, z)], Vector3(0, 0, sg),
				[Vector2(x0, 1.0), Vector2(x1, 1.0), Vector2(x1, 0), Vector2(x0, -h)], s["tint"])
			k.beam(Vector3(x0, h - 0.04, z), Vector3(x1, -0.04, z), 0.22, 0.2, s["trim"], L.ASHLAR)
