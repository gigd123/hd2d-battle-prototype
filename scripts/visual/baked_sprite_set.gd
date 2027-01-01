class_name BakedSpriteSet
extends RefCounted
## 讀取烘焙器（tools/sprite_baker）輸出的分層像素圖集。
##
## 一組 = 一個 sprites.json ＋ 每個圖層一張 PNG（＋可選的陣營色遮罩）。
## 圖集排法與佔位圖相同：8 欄方向 × N 列動作幀，所以 LayeredActorVisual 不用知道圖是怎麼來的。
## 也可以把烘焙結果拿去修圖後放回同一個位置，只要尺寸與排法不變，程式完全不用改。

const ART_ROOT := "res://art/baked/"
## 新美術（tools/sprite_baker/hd_baker 烘的）：每個圖層是裁掉空白後排緊的顏色圖＋法線圖＋每格位置表
const HD_ROOT := "res://art/hd/"
## 這樣開頭的名字是換裝的外觀，由 WearSet 現場合成（子類別，這裡不能直接寫它的名字）
const WEAR := "look_wear~"

var set_name := ""
var hd := false
var dir := ""
var frame_size := Vector2i(64, 64)
var pixel_size := 0.045
var origin := Vector2(32, 64)
var rows := 1
## 動作名 → {row, frames, fps, loop}
var actions: Dictionary = {}
## 圖層名 → {image, team_mask, default_visible}
var layers: Dictionary = {}
var layer_order: Array[String] = []
var anchors: AnchorSet

## 顯示卡單張貼圖的高度上限（大多數顯示卡是 16384）。圖集比這高時，給 Sprite3D 的貼圖改成「分頁」排法：
## 第 0～page_rows-1 列放在最左邊 8 欄，下一段放在右邊 8 欄……（PNG 檔本身仍是 8 欄 × rows 列，合成士兵圖集照舊讀）
const MAX_TEX_SIZE := 16384
var page_rows := 1
var hframes := 8                  # Sprite3D 用的欄數（8 × 頁數）
var vframes := 1                  # Sprite3D 用的列數（＝ page_rows）

static var _cache: Dictionary = {}
var _tex_cache: Dictionary = {}
var _img_cache: Dictionary = {}
var _cells: Dictionary = {}


## 依名稱載入（res://art/baked/<name>/sprites.json）；不存在回傳 null，呼叫端改用佔位圖。
## p_hd = 新美術那一套
static func get_set(name: String, p_hd := false) -> BakedSpriteSet:
	var key := ("hd/" if p_hd else "") + name
	if _cache.has(key):
		return _cache[key]
	if p_hd and name.begins_with(WEAR):      # 換裝：現場把臉、盔甲、頭盔疊成一套
		_cache[key] = (load("res://scripts/visual/wear_set.gd") as GDScript).call("make", name)
		return _cache[key]
	var s := BakedSpriteSet.new()
	s.hd = p_hd
	if not s._load((HD_ROOT if p_hd else ART_ROOT) + name):
		s = null
	_cache[key] = s
	return s


func _load(p_dir: String) -> bool:
	var path := p_dir.path_join("sprites.json")
	if not FileAccess.file_exists(path):
		return false
	var meta = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(meta) != TYPE_DICTIONARY:
		push_warning("BakedSpriteSet：sprites.json 格式錯誤 " + path)
		return false
	dir = p_dir
	set_name = meta.get("name", p_dir.get_file())
	frame_size = Vector2i(int(meta["frame_size"][0]), int(meta["frame_size"][1]))
	pixel_size = float(meta["pixel_size"])
	origin = Vector2(float(meta["origin"][0]), float(meta["origin"][1]))
	rows = int(meta["rows"])
	actions = meta["actions"]
	for L in meta["layers"]:
		layers[L["name"]] = L
		layer_order.append(L["name"])
	page_rows = rows if hd or rows * frame_size.y <= MAX_TEX_SIZE else maxi(1, MAX_TEX_SIZE / frame_size.y)
	var pages := ceili(float(rows) / page_rows)
	hframes = 8 * pages
	vframes = page_rows
	anchors = AnchorSet.new()
	anchors.frame_size = frame_size
	anchors.columns = 8
	anchors.rows = rows
	anchors.pixel_size = pixel_size
	anchors.origin = origin
	var am: Dictionary = meta.get("anchors", {})
	for an in am:
		var flat: Array = am[an]
		var arr := PackedVector2Array()
		arr.resize(flat.size() / 2)
		for i in arr.size():
			arr[i] = Vector2(flat[i * 2], flat[i * 2 + 1])
		anchors.points[an] = arr
	return true


func has_action(action: String) -> bool:
	return actions.has(action)


func has_layer(layer: String) -> bool:
	return layers.has(layer)


## 依「動作開始後經過的秒數」取列號（循環動作會繞回，非循環停在最後一幀）
func row_at_time(action: String, t: float) -> int:
	var a: Dictionary = actions.get(action, {})
	if a.is_empty():
		return 0
	var frames := int(a["frames"])
	var f := int(floor(t * float(a["fps"])))
	f = posmod(f, frames) if a["loop"] else clampi(f, 0, frames - 1)
	return int(a["row"]) + f


## 依「進度 0..1」取列號（揮擊這種跟遊戲計時對齊的動作用）
func row_at_progress(action: String, p: float) -> int:
	var a: Dictionary = actions.get(action, {})
	if a.is_empty():
		return 0
	var frames := int(a["frames"])
	var f := clampi(int(floor(p * frames)), 0, frames - 1)
	if a["loop"]:
		f = posmod(int(floor(p * frames)), frames)
	return int(a["row"]) + f


## Sprite3D 的幀編號（考慮分頁）：row = 動作列、col = 方向欄
func frame_of(row: int, col: int) -> int:
	return (row % page_rows) * hframes + (row / page_rows) * 8 + col


## 圖層貼圖；tint 不是透明色時，陣營色遮罩內的像素乘上 tint（保留原本的明暗）
func texture(layer: String, tint := Color(0, 0, 0, 0)) -> Texture2D:
	var key := layer + "|" + (tint.to_html() if tint.a > 0.0 else "-")
	if _tex_cache.has(key):
		return _tex_cache[key]
	var img := _image(layers[layer]["image"])
	if img == null:
		return null
	if tint.a > 0.0 and layers[layer].has("team_mask"):
		var mask := _image(layers[layer]["team_mask"])
		img = img.duplicate()
		var data := img.get_data()
		var md := mask.get_data()
		var w := img.get_width()
		var mw := mask.get_width()
		for y in img.get_height():
			for x in w:
				if md[y * mw + x] > 127:
					var i := (y * w + x) * 4
					data[i] = int(data[i] * tint.r)
					data[i + 1] = int(data[i + 1] * tint.g)
					data[i + 2] = int(data[i + 2] * tint.b)
		img = Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, data)
	if hframes > 8:
		img = _paged(img)
	var tex := ImageTexture.create_from_image(img)
	_tex_cache[key] = tex
	return tex


## 新美術：某圖層的顏色圖（或法線圖）
func hd_image(layer: String, normal := false) -> Image:
	return _image(layer + ("_n.png" if normal else ".png"))


## 新美術：某圖層每格的位置，索引 = 列 × 8 + 方向；沒有圖的格是空陣列
func hd_cells(layer: String) -> Array:
	if not _cells.has(layer):
		_cells[layer] = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(layer + ".json")))["cells"]
	return _cells[layer]


## 新美術：這個圖層有沒有烘某個動作（各種身體只烘用得到的動作）
func hd_has(layer: String, action: String) -> bool:
	return has_layer(layer) and has_action(action) and not (hd_cells(layer)[int(actions[action]["row"]) * 8] as Array).is_empty()


## 新美術：玩家、坐騎用的單一圖層圖集
func hd_atlas(layer: String) -> HdAtlas:
	if not _tex_cache.has(layer + "|hd"):
		_tex_cache[layer + "|hd"] = HdAtlas.from_layer(self, layer)
	return _tex_cache[layer + "|hd"]


## 已經傳到顯示卡，記憶體不用再留一份
func drop_hd_image(layer: String) -> void:
	_img_cache.erase(layer + ".png")
	_img_cache.erase(layer + "_n.png")


## 在工作執行緒解開一個圖層的圖：直接讀匯入後的 .ctex（檔頭 GST2，裡面是無損 WebP），不經過顯示卡。
## 內容跟 hd_image() 相同（法線直接轉成 HdAtlas.NORMAL_FORMAT）。格式不認得就回傳 null
func decode_hd(layer: String, normal: bool) -> Image:
	var cfg := ConfigFile.new()
	if cfg.load(dir.path_join(layer + ("_n.png" if normal else ".png")) + ".import") != OK:
		return null
	var path := str(cfg.get_value("remap", "path", ""))
	if path.ends_with(".image"):                          # 玩家、通用騎士、坐騎用「Image」匯入，不是貼圖
		var im := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as Image
		if im == null:
			return null
		im.convert(HdAtlas.NORMAL_FORMAT if normal else Image.FORMAT_RGBA8)
		return im
	var b := FileAccess.get_file_as_bytes(path)
	const HEAD := 56                                      # 檔頭 36＋格式、寬高、縮圖層數、像素格式、資料長度 20
	if b.size() < HEAD or b.slice(0, 4).get_string_from_ascii() != "GST2" or b.decode_u32(36) != 2:      # 2 = WebP
		return null
	var img := Image.new()
	if img.load_webp_from_buffer(b.slice(HEAD, HEAD + b.decode_u32(52))) != OK:
		return null
	img.convert(HdAtlas.NORMAL_FORMAT if normal else Image.FORMAT_RGBA8)
	return img


## 8 欄 × rows 列 → 分頁排法（見 MAX_TEX_SIZE）
func _paged(src: Image) -> Image:
	var w := frame_size.x * 8
	var out := Image.create_empty(w * (hframes / 8), frame_size.y * page_rows, false, src.get_format())
	for pg in hframes / 8:
		var r0 := pg * page_rows
		var n := mini(page_rows, rows - r0)
		out.blit_rect(src, Rect2i(0, r0 * frame_size.y, w, n * frame_size.y), Vector2i(pg * w, 0))
	return out


## 新美術：把沒有人在用的圖層圖集與原圖放掉（每場戰鬥準備好圖之後呼叫）。
## 正在畫面上的不會被放掉：材質還拿著它的貼圖，參照數會多 1
static func release_unused() -> void:
	for s: BakedSpriteSet in _cache.values():
		if s == null or not s.hd:
			continue
		s._img_cache.clear()
		for k in s._tex_cache.keys():
			var a: HdAtlas = s._tex_cache[k]
			if a.get_reference_count() <= 2 and a.color.get_reference_count() <= 2:      # 2 = 平常就有的（快取＋區域變數；圖集＋取用時的暫時參照）
				s._tex_cache.erase(k)


## 釋放某個圖層的貼圖與影像快取（換武器時把用不到的武器圖層丟掉）
func release_layer(layer: String) -> void:
	for k in _tex_cache.keys():
		if (k as String).begins_with(layer + "|"):
			_tex_cache.erase(k)
	if layers.has(layer) and not hd:
		_img_cache.erase(layers[layer]["image"])


## 優先用編輯器匯入的資源（匯出遊戲時也有效），沒有匯入過就直接讀 PNG 檔（開發時方便）
func _image(file: String) -> Image:
	if _img_cache.has(file):
		return _img_cache[file]
	var path := dir.path_join(file)
	var img: Image = null
	if ResourceLoader.exists(path):
		# 高度超過貼圖上限的圖集用「Image」匯入（不建立顯示卡貼圖），其他是一般貼圖匯入
		var res = load(path)
		if res is Image:
			img = (res as Image).duplicate()
		elif res is Texture2D:
			img = (res as Texture2D).get_image()
	if img == null:
		img = Image.load_from_file(ProjectSettings.globalize_path(path))
	if img:
		if img.is_compressed():
			img.decompress()
		if file.ends_with("_team.png"):
			img.convert(Image.FORMAT_L8)
		elif file.ends_with("_n.png"):
			img.convert(Image.FORMAT_RGB8)
		else:
			img.convert(Image.FORMAT_RGBA8)
	_img_cache[file] = img
	return img
