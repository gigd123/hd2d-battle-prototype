@tool
extends EditorImportPlugin
## art/hd/<一套>/ 的人物圖集（顏色 X.png＋法線 X_n.png）專用的匯入器。原圖 PNG 不動，只有匯入後的檔案（玩家下載的部分）變小。
##
## 畫面逐像素相同，因為丟掉的都是遊戲本來就看不到的資料：
##   透明處的顏色：著色器用 texelFetch 取單一像素，透明度小於 0.5 就丟棄，不會混到旁邊的透明像素
##   法線的低位元：HdAtlas 傳到顯示卡前一律轉成 RGB565
## 每張匯入完都解開比對一次，不同就算匯入失敗。輸出仍是一般的 .ctex（無損 WebP），BakedSpriteSet.decode_hd 直接讀得懂。
## 檢查全部：godot --headless --path . res://scenes/hd_import_check.tscn

const NORMAL_FORMAT := Image.FORMAT_RGB565      # 要跟 HdAtlas.NORMAL_FORMAT 相同（匯入時不能依賴遊戲的程式）


func _get_importer_name() -> String:
	return "hd_unit_art"


func _get_visible_name() -> String:
	return "人物圖集（無損、較小）"


func _get_recognized_extensions() -> PackedStringArray:
	return ["png"]


func _get_priority() -> float:
	return 0.1                       # 其他 PNG 照常用引擎的貼圖匯入；人物圖由 .import 指定（hd_baker 會寫）


func _get_save_extension() -> String:
	return "ctex"


func _get_resource_type() -> String:
	return "CompressedTexture2D"


func _get_format_version() -> int:
	return 1


func _get_preset_count() -> int:
	return 0


func _get_import_order() -> int:
	return 0


func _get_import_options(_path: String, _preset: int) -> Array[Dictionary]:
	return []


func _get_option_visibility(_path: String, _option: StringName, _options: Dictionary) -> bool:
	return true


func _can_import_threaded() -> bool:
	return true


func _import(source: String, save_path: String, _options: Dictionary, _variants: Array[String], _gen: Array[String]) -> Error:
	var normal := source.ends_with("_n.png")
	var color := Image.load_from_file(ProjectSettings.globalize_path(source.trim_suffix("_n.png") + ".png" if normal else source))
	if color == null:
		return ERR_FILE_CANT_READ
	color.convert(Image.FORMAT_RGBA8)
	var img := color
	var want := color                    # 遊戲最後真正用到的內容
	if normal:
		img = Image.load_from_file(ProjectSettings.globalize_path(source))
		if img == null or img.get_size() != color.get_size():
			return ERR_FILE_CORRUPT
		img.convert(NORMAL_FORMAT)
		want = img
		img = round_565(img)
	var out := clear_hidden(img, color)
	var webp := out.save_webp_to_buffer(false)
	var back := Image.new()
	if back.load_webp_from_buffer(webp) != OK:
		return ERR_FILE_CORRUPT
	back.convert(want.get_format())
	if clear_hidden(back, color).get_data() != clear_hidden(want, color).get_data():
		push_error("人物圖壓縮後跟原圖不同：" + source)
		return ERR_INVALID_DATA
	return _save_ctex(save_path + ".ctex", out.get_size(), Image.FORMAT_RGB8 if normal else Image.FORMAT_RGBA8, webp)


## 只留顏色圖上有東西的像素，其他清成 0
static func clear_hidden(img: Image, color: Image) -> Image:
	var out := Image.create_empty(img.get_width(), img.get_height(), false, img.get_format())
	out.blit_rect_mask(img, color, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
	return out


## RGB565 → 轉回 565 時不變的 RGB8。
## Image.convert 轉 565 是無條件捨去，直接還原再轉會少 1 階，所以改存每一階的「8k＋7／4k＋3」：
## 轉回來剛好是原本那一階，而且低位元固定，壓得更小
static func round_565(img565: Image) -> Image:
	var img := img565.duplicate() as Image
	img.convert(Image.FORMAT_RGB8)
	var low := PackedByteArray()                    # 低位元全開的樣子；一次處理 8 個位元組，RGB 三個 int64 一循環
	for i in 8:
		low.append_array([7, 3, 7])
	var m := low.to_int64_array()
	var b := img.get_data()
	var size := b.size()
	b.resize(ceili(size / 24.0) * 24)
	var q := b.to_int64_array()
	for i in range(0, q.size(), 3):
		q[i] |= m[0]
		q[i + 1] |= m[1]
		q[i + 2] |= m[2]
	b = q.to_byte_array()
	b.resize(size)
	return Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGB8, b)


## 引擎 CompressedTexture2D 的檔案格式（GST2），內容是一張無損 WebP
static func _save_ctex(path: String, size: Vector2i, format: Image.Format, webp: PackedByteArray) -> Error:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_buffer("GST2".to_ascii_buffer())
	for v: int in [1, size.x, size.y, 0, 0xffffffff, 0, 0, 0]:      # 版本、寬、高、旗標、縮圖上限（-1）、保留 3 個
		f.store_32(v)
	f.store_32(2)                                                  # 資料種類：WebP
	f.store_16(size.x)
	f.store_16(size.y)
	f.store_32(0)                                                  # 沒有縮圖層
	f.store_32(format)
	f.store_32(webp.size())
	f.store_buffer(webp)
	return f.get_error()
