class_name FieldLayout
extends RefCounted
## 野戰地形的版型（Leo 2027-01-02「版型＋隨機」）：丘陵、平原各 4 種，版型決定大格局，位置、高低、方向、樹林、岩石每場隨機。
## 中央與兩軍佈陣的地方一定留空（OPEN），高地、樹林放在兩側或陣地上，讓雙方有東西可搶、也排得開陣型。
##
## 地利（ground）：EVEN 公平、BLUE／RED 對那一方有利。每個版型能有哪幾種地利寫在 ALL 的 "ground"：
## 兩種都行的一半公平、兩邊各四分之一；每種場地有一個只有公平的、一個一定偏一方的，所以整體也是一半公平。
##
## 座標：以 160 公尺的地圖為準（±80），放大時跟著地圖等比放大（k）。數字裡有利的一方都寫在東邊（+x），west = true 時左右對調。
## 森林、河谷、雪地還沒有版型，照舊（BattleTerrain._height_at）。設定檔 layout = "classic" 也是照舊，量測要跟以前比較時用。

enum { EVEN = -1, BLUE = 0, RED = 1 }
const AUTO := "auto"
const CLASSIC := "classic"
const GROUNDS := ["auto", "even", "blue", "red"]
const GROUND_NAMES := ["隨機", "公平", "藍軍有利", "紅軍有利"]
## 中央空地的半寬：佔地圖一半邊長的幾成，最多幾公尺（兩翼騎兵排到約 85 公尺）
const OPEN := 0.55
const OPEN_MAX := 90.0
## 高地的高度跟地圖邊長一起長，但長得慢一點
const HEIGHT_POW := 0.35
const HEIGHT := 0.75              # 160 公尺地圖的高度倍率：坡太陡步兵走不動、也排不了陣型

## even／favour：開場與遭遇畫面的說明；{0} = 有利的一方，{1} = 另一方
const ALL := {
	BattleTerrain.Type.PLAINS: [
		{"id": "open", "name": "開闊平原", "ground": "even", "even": "四面開闊、沒有遮蔽，騎兵最好發揮"},
		{"id": "mound", "name": "側翼土丘", "ground": "both", "even": "戰場一側有座土丘，誰先搶到誰居高臨下", "favour": "側翼的土丘就在{0}陣前，{0}比較容易搶到"},
		{"id": "copse", "name": "兩側樹林", "ground": "both", "even": "兩側有樹林，騎兵不好繞", "favour": "{0}兩翼有樹林掩護，{1}騎兵不好繞"},
		{"id": "slope", "name": "緩坡", "ground": "favour", "favour": "整片緩坡，{0}在高處，{1}要一路往上打"},
	],
	BattleTerrain.Type.HILLS: [
		{"id": "ridge", "name": "單側山脊", "ground": "favour", "favour": "{0}佔據山脊，居高臨下；{1}上坡會變慢"},
		{"id": "knoll", "name": "中央小丘", "ground": "both", "even": "兩軍中間有座小丘，誰先搶到誰居高臨下", "favour": "中間的小丘離{0}比較近，{0}比較容易搶到"},
		{"id": "valley", "name": "兩丘夾谷", "ground": "both", "even": "南北各有一座山丘，中間是開闊的谷地", "favour": "谷地兩側的山丘靠近{0}，{0}比較容易佔住高處"},
		{"id": "dale", "name": "對峙山嶺", "ground": "even", "even": "兩軍各佔一道山嶺，先下谷地的一方要仰攻"},
	],
}

var id := ""
var ground := EVEN
var def: Dictionary
var ground_seed := 0
var k := 1.0                      # 地圖邊長 / 160
var open := 44.0                  # 中央空地的半寬（公尺）
var front := 31.0                 # 陣線離中線多遠（公尺）
## 土路：z = -(x × road.x) + road.y
var road := Vector2(0.15, 0.0)
var woods: Array[Vector3] = []    # 樹林：x、z、半徑（公尺）
var _hills: Array = []            # 山丘：{"x", "z", "rx", "rz", "h", "top"}，160 公尺座標
var _west := false
var _flip := 1.0
var _p := {}
var _hs := 1.0
var _rough := Vector2.ZERO        # 起伏幅度：中央、外圍


static func options(type: int) -> Array:
	return ALL.get(type, [])


static func find(type: int, layout: String) -> Dictionary:
	for d in options(type):
		if d["id"] == layout:
			return d
	return {}


## 抽版型與地利。layout、want = "auto" 就用 seed 抽；指定的地利跟版型合不來時照版型的。沒有版型的場地回傳 {}
static func pick(type: int, layout: String, want: String, seed_value: int) -> Dictionary:
	if layout == CLASSIC or options(type).is_empty():
		return {}
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, "field"])
	var roll := [rng.randf(), rng.randf()]
	var def_ := find(type, layout)
	if def_.is_empty():
		var can: Array = options(type).filter(func(d): return want == AUTO or d["ground"] == "both" or (d["ground"] == "even") == (want == "even"))
		def_ = can[mini(int(roll[0] * can.size()), can.size() - 1)]
	var g := EVEN
	if def_["ground"] != "even":
		var fair := 0.5 if def_["ground"] == "both" else 0.0
		if def_["ground"] == "both" and want == "even":
			fair = 1.0
		elif want == "blue" or want == "red":
			fair = 0.0
		if roll[1] >= fair:
			g = {"blue": BLUE, "red": RED}.get(want, BLUE if (roll[1] - fair) < (1.0 - fair) * 0.5 else RED)
	return {"id": def_["id"], "ground": g}


## 說明句。mine = 玩家是哪一方，-1 = 觀戰
static func hint(type: int, layout: String, g: int, mine: int) -> String:
	var d := find(type, layout)
	if d.is_empty():
		return ""
	if g == EVEN:
		return Lang.t(d["even"])
	var who: Array = ["藍軍", "紅軍"] if mine < 0 else (["我方", "敵軍"] if mine == 0 else ["敵軍", "我方"])
	return Lang.t(d["favour"], [who[g], who[1 - g]])


## 照戰鬥設定做出這一場的版型；不用版型時是 null
static func create(type: int, st: BattleSetup) -> FieldLayout:
	var shape := st.ground_seed if st.ground_seed >= 0 else st.seed_value
	var got := pick(type, st.layout, st.ground, st.seed_value)
	if got.is_empty():
		return null
	var f := FieldLayout.new()
	f._setup(type, got["id"], got["ground"], shape, st.resolved_map_size())
	return f


func _setup(type: int, layout: String, g: int, shape: int, size: int) -> void:
	id = layout
	ground = g
	ground_seed = shape
	def = find(type, layout)
	k = size / 160.0
	open = minf(size * 0.5 * OPEN, OPEN_MAX)
	front = BattleSetup.start_gap(size) * 0.5
	_hs = HEIGHT * pow(k, HEIGHT_POW)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([shape, layout])
	_west = ground == BLUE or (ground == EVEN and rng.randf() < 0.5)
	_flip = -1.0 if rng.randf() < 0.5 else 1.0
	road = Vector2(rng.randf_range(-0.28, 0.28), rng.randf_range(-16.0, 16.0) * k)
	var even := ground == EVEN
	_rough = Vector2(1.4, 5.0) if type == BattleTerrain.Type.HILLS else Vector2(1.0, 2.5)
	match layout:
		"open":
			for i in rng.randi_range(2, 4):       # 外圍幾個小起伏
				_hill(rng.randf_range(-60, 60), rng.randf_range(40, 62) * (1 if i % 2 else -1), rng.randf_range(16, 26), rng.randf_range(14, 20), rng.randf_range(1.0, 2.0), 0.0)
		"mound":
			_hill(rng.randf_range(-3, 3) if even else rng.randf_range(15, 21), rng.randf_range(32, 40), rng.randf_range(18, 24), rng.randf_range(16, 22), rng.randf_range(4.0, 5.5), 0.15)
		"copse":
			for s in [-1.0, 1.0]:
				var r := rng.randf_range(10, 14)
				var at := Vector2(rng.randf_range(-5, 5) if even else rng.randf_range(20, 28), s * (open / k + r + rng.randf_range(0, 5)))
				woods.append(Vector3((-at.x if _west else at.x) * k, at.y * k, r * k))
		"slope":
			_p = {"h": rng.randf_range(4.0, 6.0), "tilt": rng.randf_range(-0.25, 0.25)}
		"ridge":
			_p = {"h": rng.randf_range(8.0, 11.0), "x0": rng.randf_range(4, 9), "w": rng.randf_range(24, 32), "tilt": rng.randf_range(-0.2, 0.2),
				"zw": rng.randf_range(28, 42), "z": rng.randf_range(-8, 8)}
			_hill(rng.randf_range(-52, -36), rng.randf_range(38, 52), rng.randf_range(14, 20), rng.randf_range(12, 17), rng.randf_range(4.0, 7.0), 0.0)
		"knoll":
			_hill(rng.randf_range(-2, 2) if even else rng.randf_range(9, 13), rng.randf_range(-10, 10), rng.randf_range(20, 26), rng.randf_range(26, 36), rng.randf_range(4.5, 6.5), 0.3)
		"valley":
			for s in [-1.0, 1.0]:
				_hill(rng.randf_range(-4, 4) if even else rng.randf_range(13, 19), s * rng.randf_range(46, 54), rng.randf_range(26, 36), rng.randf_range(24, 31), rng.randf_range(7.0, 10.0), 0.15)
		"dale":
			_p = {"h": rng.randf_range(5.0, 7.0), "x0": rng.randf_range(4, 8), "w": rng.randf_range(22, 28), "tilt": rng.randf_range(-0.12, 0.12)}


func _hill(x: float, z: float, rx: float, rz: float, h: float, top: float) -> void:
	_hills.append({"x": x, "z": z, "rx": rx, "rz": rz, "h": h, "top": top})


## 地面高度（不含地圖邊緣的山）；x、z 公尺，n = 起伏雜訊（-1..1），r = 離中心多遠（1 = 地圖邊）
func height(x: float, z: float, n: float, r: float) -> float:
	var xs := (-x if _west else x) / k
	var zs := z * _flip / k
	var h := 0.0
	for e: Dictionary in _hills:
		var dx: float = (xs - e["x"]) / e["rx"]
		var dz: float = (zs - e["z"]) / e["rz"]
		var d := dx * dx + dz * dz
		if d < 1.0:
			h += e["h"] * (1.0 - smoothstep(e["top"], 1.0, sqrt(d)))
	match id:
		"slope":
			h += _p["h"] * smoothstep(-48.0, 48.0, xs + zs * _p["tilt"])
		"ridge":
			h += _p["h"] * smoothstep(_p["x0"], _p["x0"] + _p["w"], xs + zs * _p["tilt"]) * (1.0 - smoothstep(_p["zw"], _p["zw"] + 22.0, absf(zs - _p["z"])))
		"dale":
			h += _p["h"] * smoothstep(_p["x0"], _p["x0"] + _p["w"], absf(xs + zs * _p["tilt"]))
	return h * _hs + n * lerpf(_rough.x, _rough.y, smoothstep(0.25, 0.8, r))


## 可以搶的山丘在哪裡（x、z，公尺）；山脊後方、平原外圍的小起伏不算
func hill_tops() -> Array:
	if not id in ["mound", "knoll", "valley"]:
		return []
	return _hills.map(func(e): return Vector2(-e["x"] if _west else e["x"], e["z"] * _flip) * k)


## 這裡要留空嗎（中央與兩軍佈陣的地方）：不放岩石、不長樹
func keep_clear(x: float, z: float) -> bool:
	return absf(z) < open and absf(x) < front + 60.0


## 岩石放哪裡
func rock_spots(rng: RandomNumberGenerator) -> Array:
	var out := []
	var want := rng.randi_range(4, 8)
	for i in 80:
		if out.size() >= want:
			break
		var p := Vector2(rng.randf_range(-62, 62), rng.randf_range(-62, 62)) * k
		if not keep_clear(p.x, p.y):
			out.append(p)
	return out


## 樹林裡的樹（擋路、擋馬）：位置
func wood_trees(rng: RandomNumberGenerator, density: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for w in woods:
		var n := int(minf(PI * w.z * w.z / 22.0, 150.0) * density)
		var at: Array[Vector2] = []
		for i in n * 12:
			if at.size() >= n:
				break
			var p := Vector2(w.x, w.y) + Vector2.from_angle(rng.randf() * TAU) * w.z * sqrt(rng.randf())
			if not keep_clear(p.x, p.y) and absf(p.y + p.x * road.x - road.y) > 3.0 and at.all(func(q): return q.distance_squared_to(p) > 10.0):
				at.append(p)
		out.append_array(at)
	return out
