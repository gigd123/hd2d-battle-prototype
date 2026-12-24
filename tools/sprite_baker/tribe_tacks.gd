class_name TribeTacks
extends RefCounted
## 蠻族四個文化群的坐騎共用積木；毛色與馬具在 tribe_tacks_n／o／f／m.gd（體型同一般戰馬；其他積木沿用 MountRigs）。
## 陣營色只有馬鞍底下的鞍布、鞍後的毯子與頭頂的纓。改馬具的外形後，騎士的 look 也要重烘。

const M := preload("res://tools/sprite_baker/mount_rigs.gd")
const C := preload("res://tools/art_sample/sample_rigs.gd")

## 每個文化群一個檔：COATS = {馬的名稱: [毛色, 口鼻深色, 腳踝, 馬具函式]}；馬的名稱一律 horse_<群>_…
const FILES := {
	"n": "res://tools/sprite_baker/tribe_tacks_n.gd",
	"o": "res://tools/sprite_baker/tribe_tacks_o.gd",
	"f": "res://tools/sprite_baker/tribe_tacks_f.gd",
	"m": "res://tools/sprite_baker/tribe_tacks_m.gd",
}


static func _file(kind: String) -> GDScript:
	var path := str(FILES.get(kind.trim_prefix("horse_").get_slice("_", 0), ""))
	return load(path) if kind.begins_with("horse_") and path != "" else null


static func has(kind: String) -> bool:
	var f := _file(kind)
	return f != null and f.get_script_constant_map()["COATS"].has(kind)


static func dress(root: Node3D, kind: String) -> void:
	var f := _file(kind)
	var d: Array = f.get_script_constant_map()["COATS"][kind]
	M._horse_body(root, d[0], d[1], d[2])
	f.call(d[3], root)


# ---------------------------------------------------------------------------
# 積木
# ---------------------------------------------------------------------------
## 鞍墊：前後 z0～z1、下緣 low、滾邊
static func _pad(body: Node3D, c: Color, hem: Color, low: float, z0 := -0.36, z1 := 0.28) -> void:
	var pad := [[z0, 0.342, 0.40, low], [-0.05, 0.347, 0.385, low], [z1, 0.342, 0.395, low]]
	M.cloth(body, "SaddleCloth", pad, c)
	M.cloth(body, "SaddleHem", pad.map(func(r): return [r[0] * 1.01, r[1] + 0.008, r[2], r[3] - 0.03]), hem, 0.0, 0.16)


static func _blanket(body: Node3D) -> void:
	C.cyl(body, "TeamBlanketRoll", 0.085, 0.085, 0.56, Vector3(0, 0.46, -0.40), C.TEAM, Vector3(0, 0, 90))


## 前胸的甲：一排排甲片掛在胸前與肩膀，騎士的腿以後是空的。rows 排數、low 下緣
static func _peytral(body: Node3D, c1: Color, c2: Color, hem: Color, rows: int, low: float, pattern := 8) -> void:
	var pt := [[0.30, 0.350, 0.40, low + 0.10], [0.50, 0.335, 0.41, low], [0.70, 0.285, 0.37, low], [0.84, 0.170, 0.27, low + 0.04], [0.90, 0.04, 0.14, low + 0.14]]
	_rows(body, "Peytral", pt, c1, c2, hem, rows, pattern)


## 後臀的甲：蓋住馬臀，不蓋騎士的腿
static func _crupper(body: Node3D, c1: Color, c2: Color, hem: Color, rows: int, low: float, pattern := 8) -> void:
	var cr := [[-0.95, 0.06, 0.20, low + 0.16], [-0.90, 0.23, 0.33, low + 0.04], [-0.70, 0.345, 0.43, low], [-0.46, 0.350, 0.42, low], [-0.32, 0.350, 0.40, low + 0.08]]
	_rows(body, "Crupper", cr, c1, c2, hem, rows, pattern)


static func _rows(body: Node3D, n: String, rings: Array, c1: Color, c2: Color, hem: Color, rows: int, pattern: int) -> void:
	for i in rows:
		var out := 0.035 * (1.0 - float(i) / rows)
		var nm := "Metal%s%d" % [n, i]
		M.cloth(body, nm, rings.map(func(r): return [r[0], r[1] + out, r[2], r[3]]), c1 if i % 2 == 0 else c2, float(i) / rows, float(i + 1) / rows)
		body.get_node(nm).set_meta("pattern", pattern)
	M.cloth(body, n + "Hem", rings.map(func(r): return [r[0], r[1] + 0.045, r[2], r[3] - 0.03]), hem, 0.0, 0.11)


static func _chanfron(root: Node3D, c: Color, side: Color, wide := 0.14) -> Node3D:
	var head := M.j(root, "HeadJ")
	C.box(head, "MetalChanfron", Vector3(wide, 0.04, 0.40), Vector3(0, 0.130, 0.19), c, Vector3(12, 0, 0))
	for sx in [1.0, -1.0]:
		C.box(head, "MetalChanfronSide%d" % sx, Vector3(0.03, 0.13, 0.22), Vector3(0.098 * sx, 0.0, 0.25), side, Vector3(0, -8 * sx, 0))
	return head


static func _head_plume(root: Node3D, h := 0.22) -> void:
	C.ball(M.j(root, "HeadJ"), "TeamHeadPlume", Vector3(0.08, h, 0.13), Vector3(0, 0.25, -0.02), C.TEAM, Vector3(-35, 0, 0))


## 胸前垂的穗子
static func _tassels(root: Node3D, n: int, c: Color) -> void:
	var neck := M.j(root, "Neck")
	for k in n:
		var x := 0.10 * (k - (n - 1) * 0.5)
		C.ball(neck, "Tassel%d" % k, Vector3(0.075, 0.17, 0.075), Vector3(x, -0.05 + 0.10 * absf(x), 0.335 - 0.25 * x * x), c)
