class_name HdAtlas
extends RefCounted
## 新美術的圖集：顏色＋法線兩張圖，加一張「每格在圖上的位置」表（格式見 shaders/hd_unit.gdshaderinc）。
## 每格只存有圖的部分，所以圖比整格排列小很多，畫的面積也小。

const WIDTH := 2048
const NORMAL_FORMAT := Image.FORMAT_RGB565      # 法線只分幾階用，不需要 8 位元
const MAX_LAYERS := 5            # 零件疊圖：一格最多疊幾個零件（馬、身體、盾、武器、馬頭）
const MAX_SLOTS := 6             # 零件疊圖：一種兵最多用幾組圖集（shaders/hd_unit.gdshaderinc 的 atlas0～5）

var color: Texture2D
var normal: Texture2D
var rects: Texture2D
var layers: Array[HdAtlas] = []  # 零件疊圖用到的各圖層圖集（有的話 color、normal 不用）
var pixel_size := 0.03125
var mount := false               # 圖裡有坐騎：著色器依鏡頭俯角修正馬身前後的高低差（hd_unit.gdshaderinc 的 mount_lean）
var set_name := ""              # 坐騎是哪一套圖（看要不要用 PULL）
## 體型特別大的坐騎：整張圖往鏡頭多拉近幾公尺（著色器的 depth_pull，一般 0.6），前腳才不會插進地面
const PULL := {"elephant_o": 2.2}


## 還沒讀圖的圖層圖集：[HdAtlas, BakedSpriteSet, 圖層]。第一次要用貼圖時（material）一次讀完，
## 解壓縮交給所有 CPU 核心同時做（一張一張解，五國 70 種兵要十幾秒，2026-12-23）
static var _pending: Array = []
const LOAD_BATCH := 24                      # 一批幾個圖層：解開的圖很佔記憶體，傳到顯示卡就放掉


static func load_pending() -> void:
	while not _pending.is_empty():
		var batch := take_pending(LOAD_BATCH)
		var out: Array = []
		out.resize(batch.size() * 2)
		WorkerThreadPool.wait_for_group_task_completion(
			WorkerThreadPool.add_group_task(load_one.bind(batch, out), out.size(), -1, true, "讀士兵圖"))
		put_loaded(batch, out)


## 拿走最多 n 個還沒讀的圖層。大地圖的背景預讀（BattlePreload）也用這三個：拿走 → 工作執行緒 load_one → 主執行緒 put_loaded
static func take_pending(n: int) -> Array:
	var batch := _pending.slice(0, n)
	_pending = _pending.slice(n)
	return batch


## 工作執行緒：解開並傳到顯示卡。i 的偶數是顏色圖、奇數是法線圖；解不開留 null
static func load_one(i: int, batch: Array, out: Array) -> void:
	var b: Array = batch[i >> 1]
	var img := (b[1] as BakedSpriteSet).decode_hd(b[2], i & 1 == 1)
	if img != null:
		out[i] = ImageTexture.create_from_image(img)


static func put_loaded(batch: Array, out: Array) -> void:
	for i in batch.size():
		var a: HdAtlas = batch[i][0]
		var bs: BakedSpriteSet = batch[i][1]
		if out[i * 2] != null and out[i * 2 + 1] != null:
			a.color = out[i * 2]
			a.normal = out[i * 2 + 1]
		else:                                  # 解不開（匯入格式跟預期不同）就走引擎一般的讀法
			a._set_images(bs.hd_image(batch[i][2]), bs.hd_image(batch[i][2], true))
			bs.drop_hd_image(batch[i][2])


## 直接用某個圖層烘好的圖（玩家、坐騎：一個圖層一個節點）
static func from_layer(bs: BakedSpriteSet, layer: String) -> HdAtlas:
	var a := HdAtlas.new()
	a.pixel_size = bs.pixel_size
	a.mount = layer in ["horse", "front"]
	a.set_name = bs.set_name
	a._set_rects(bs.hd_cells(layer))
	_pending.append([a, bs, layer])
	return a


## 零件疊圖：不合成新圖，只記每格由哪些圖層疊起來，圖層的圖集大家共用（同一把劍、同一匹馬只存一份）。
## parts 格式同 compose。用到的圖集超過 MAX_SLOTS 種時回傳 null，呼叫端改用 compose
static func layered(parts: Array, pixel: float) -> HdAtlas:
	var a := HdAtlas.new()
	a.pixel_size = pixel
	var slots := {}
	var d := PackedFloat32Array()
	d.resize(parts.size() * (MAX_LAYERS + 1) * 4)
	for i in parts.size():
		var list: Array = []                # [第幾組, 圖集 x, y, 寬, 高, 位置 x, y]，由後往前
		var u := Rect2i()
		for e: Array in parts[i]:
			var bs: BakedSpriteSet = e[0]
			var c: Array = bs.hd_cells(e[1])[e[2]]
			if c.is_empty():
				continue
			var key := bs.dir + "|" + str(e[1])
			if not slots.has(key):
				if slots.size() == MAX_SLOTS:
					return null
				slots[key] = slots.size()
				a.layers.append(bs.hd_atlas(e[1]))
			var r := Rect2i(int(c[4]) + e[3].x, int(c[5]) + e[3].y, int(c[2]), int(c[3]))
			u = u.merge(r) if u.has_area() else r
			list.append([slots[key], int(c[0]), int(c[1]), r])
		var o := i * (MAX_LAYERS + 1) * 4
		d[o] = u.position.x
		d[o + 1] = u.position.y
		d[o + 2] = u.size.x
		d[o + 3] = u.size.y
		if list.size() > MAX_LAYERS or u.size.x > 511 or u.size.y > 511:
			return null
		list.reverse()                       # 著色器由前往後找，找到就停
		for k in list.size():
			var r: Rect2i = list[k][3]
			var at := r.position - u.position
			var q := o + (k + 1) * 4
			d[q] = list[k][1] - at.x
			d[q + 1] = list[k][2] - at.y
			d[q + 2] = at.x + r.size.x * 512 + list[k][0] * 262144
			d[q + 3] = at.y + r.size.y * 512
	a.rects = ImageTexture.create_from_image(Image.create_from_data(8 * (MAX_LAYERS + 1), parts.size() >> 3, false, Image.FORMAT_RGBAF, d.to_byte_array()))
	return a


## 把好幾個圖層壓成一張（士兵：身體＋盾＋武器，騎兵再加馬）。
## parts：每格一個陣列，由後往前排，每筆 = [圖集, 圖層, 該圖層的格編號, 位移]
static func compose(parts: Array, pixel: float) -> HdAtlas:
	var bounds: Array[Rect2i] = []
	for p: Array in parts:
		var u := Rect2i()
		for e: Array in p:
			var c: Array = (e[0] as BakedSpriteSet).hd_cells(e[1])[e[2]]
			if c.is_empty():
				continue
			var r := Rect2i(int(c[4]) + e[3].x, int(c[5]) + e[3].y, int(c[2]), int(c[3]))
			u = u.merge(r) if u.has_area() else r
		bounds.append(u)
	# 高的先放，一排一排排緊
	var order := range(parts.size()).filter(func(i): return bounds[i].has_area())
	order.sort_custom(func(p, q): return bounds[p].size.y > bounds[q].size.y)
	var cells: Array = []
	cells.resize(parts.size())
	cells.fill([])
	var x := 0
	var y := 0
	var row_h := 0
	for i: int in order:
		var s := bounds[i].size
		if x + s.x > WIDTH:
			x = 0
			y += row_h + 1
			row_h = 0
		row_h = maxi(row_h, s.y)
		cells[i] = [x, y, s.x, s.y, bounds[i].position.x, bounds[i].position.y]
		x += s.x + 1
	var col := Image.create_empty(WIDTH, maxi(1, y + row_h), false, Image.FORMAT_RGBA8)
	var nrm := Image.create_empty(WIDTH, maxi(1, y + row_h), false, Image.FORMAT_RGB8)
	for i: int in order:
		for e: Array in parts[i]:
			var bs: BakedSpriteSet = e[0]
			var c: Array = bs.hd_cells(e[1])[e[2]]
			if c.is_empty():
				continue
			var src := Rect2i(int(c[0]), int(c[1]), int(c[2]), int(c[3]))
			var dst: Vector2i = Vector2i(cells[i][0], cells[i][1]) + Vector2i(int(c[4]), int(c[5])) + e[3] - bounds[i].position
			# 透明度 191 = 陣營色，所以不能用混色，要整個像素照搬；法線用顏色圖的透明度當遮罩
			var img := bs.hd_image(e[1])
			col.blit_rect_mask(img, img, src, dst)
			nrm.blit_rect_mask(bs.hd_image(e[1], true), img, src, dst)
	var a := HdAtlas.new()
	a.pixel_size = pixel
	a._set_images(col, nrm)
	a._set_rects(cells)
	return a


func _set_images(col: Image, nrm: Image) -> void:
	color = ImageTexture.create_from_image(col)
	if nrm.get_format() != NORMAL_FORMAT:
		nrm = nrm.duplicate() as Image
		nrm.convert(NORMAL_FORMAT)
	normal = ImageTexture.create_from_image(nrm)


func _set_rects(cells: Array) -> void:
	var rows := cells.size() >> 3
	var d := PackedFloat32Array()
	d.resize(rows * 64)
	for i in cells.size():
		var c: Array = cells[i]
		for k in c.size():
			d[i * 8 + k] = c[k]
	rects = ImageTexture.create_from_image(Image.create_from_data(16, rows, false, Image.FORMAT_RGBAF, d.to_byte_array()))


## 還有圖層沒讀圖
static func has_pending() -> bool:
	return not _pending.is_empty()


func material(shader: String) -> ShaderMaterial:
	if color == null if layers.is_empty() else layers.any(func(a): return a.color == null):
		load_pending()
	var m := ShaderMaterial.new()
	if layers.is_empty():
		m.shader = load(shader)
		m.set_shader_parameter("atlas", color)
		m.set_shader_parameter("normals", normal)
	else:
		m.shader = load("res://shaders/soldier_layers.gdshader")
		for k in layers.size():
			m.set_shader_parameter("atlas%d" % k, layers[k].color)
			m.set_shader_parameter("normals%d" % k, layers[k].normal)
	m.set_shader_parameter("rects", rects)
	m.set_shader_parameter("pixel_size", pixel_size)
	m.set_shader_parameter("pitch_comp", GameConfig.pitch_compensation)
	m.set_shader_parameter("mount", mount)
	if PULL.has(set_name):
		m.set_shader_parameter("depth_pull", PULL[set_name])
	if GameConfig.siege_walls():
		m.set_shader_parameter("depth_pull", 0.25)      # 拉太近會畫到女兒牆、城垛前面
	return m


## 會投影的人物節點：影子開關跟著光影畫質（見 GameConfig.apply_light_quality）
static func register_caster(n: GeometryInstance3D) -> void:
	n.add_to_group("hd_caster")
	n.cast_shadow = GameConfig.hd_shadow_setting() as GeometryInstance3D.ShadowCastingSetting
