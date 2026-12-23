class_name HdAtlas
extends RefCounted
## 新美術的圖集：顏色＋法線兩張圖，加一張「每格在圖上的位置」表（格式見 shaders/hd_unit.gdshaderinc）。
## 每格只存有圖的部分，所以圖比整格排列小很多，畫的面積也小。

const WIDTH := 2048

var color: Texture2D
var normal: Texture2D
var rects: Texture2D
var pixel_size := 0.03125
var mount := false               # 圖裡有坐騎：著色器依鏡頭俯角修正馬身前後的高低差（hd_unit.gdshaderinc 的 mount_lean）


## 直接用某個圖層烘好的圖（玩家、坐騎：一個圖層一個節點）
static func from_layer(bs: BakedSpriteSet, layer: String) -> HdAtlas:
	var a := HdAtlas.new()
	a.pixel_size = bs.pixel_size
	a.mount = layer in ["horse", "front"]
	a._finish(bs.hd_image(layer), bs.hd_image(layer, true), bs.hd_cells(layer))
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
	a._finish(col, nrm, cells)
	return a


func _finish(col: Image, nrm: Image, cells: Array) -> void:
	color = ImageTexture.create_from_image(col)
	var small := nrm.duplicate() as Image
	small.convert(Image.FORMAT_RGB565)          # 法線只分幾階用，不需要 8 位元
	normal = ImageTexture.create_from_image(small)
	var rows := cells.size() >> 3
	var d := PackedFloat32Array()
	d.resize(rows * 64)
	for i in cells.size():
		var c: Array = cells[i]
		for k in c.size():
			d[i * 8 + k] = c[k]
	rects = ImageTexture.create_from_image(Image.create_from_data(16, rows, false, Image.FORMAT_RGBAF, d.to_byte_array()))


func material(shader: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(shader)
	m.set_shader_parameter("atlas", color)
	m.set_shader_parameter("normals", normal)
	m.set_shader_parameter("rects", rects)
	m.set_shader_parameter("pixel_size", pixel_size)
	m.set_shader_parameter("pitch_comp", GameConfig.pitch_compensation)
	m.set_shader_parameter("mount", mount)
	if GameConfig.siege_mode:
		m.set_shader_parameter("depth_pull", 0.25)      # 拉太近會畫到女兒牆、城垛前面
	return m


## 會投影的人物節點：影子開關跟著光影畫質（見 GameConfig.apply_light_quality）
static func register_caster(n: GeometryInstance3D) -> void:
	n.add_to_group("hd_caster")
	n.cast_shadow = GameConfig.hd_shadow_setting() as GeometryInstance3D.ShadowCastingSetting
