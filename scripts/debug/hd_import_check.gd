extends Node
## 人物圖集（art/hd/<一套>/）匯入後是不是跟原圖一樣，順便報大小與解圖時間：
##   godot --headless --path . res://scenes/hd_import_check.tscn [-- 外型資料夾的萬用字元，例如 look_l_*]
## 比的是著色器真的會用到的部分：顏色圖透明度 0.5 以上的像素，法線比 RGB565。走遊戲讀圖的同一條路（BakedSpriteSet.decode_hd）。

var _jobs: Array = []                 # [BakedSpriteSet, 圖層, 是不是法線]
var _out: Array = []                  # 每張：[錯誤訊息, 解圖毫秒, 匯入後大小, PNG 大小]


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var only := args[0] if not args.is_empty() else "*"
	for d in DirAccess.get_directories_at(BakedSpriteSet.HD_ROOT):
		if d.match(only) and FileAccess.file_exists(BakedSpriteSet.HD_ROOT + d + "/sprites.json"):
			for f in DirAccess.get_files_at(BakedSpriteSet.HD_ROOT + d):
				if f.ends_with(".png") and not f.ends_with("_n.png"):
					for n in [false, true]:
						_jobs.append([BakedSpriteSet.get_set(d, true), f.trim_suffix(".png"), n])
	_out.resize(_jobs.size())
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(_one, _jobs.size(), -1, true))
	var bad := 0
	var sum := [0.0, 0.0, 0.0]
	for r: Array in _out:
		if r[0] != "":
			bad += 1
			print("  不同：", r[0])
		for k in 3:
			sum[k] += r[k + 1]
	print("%d 張，匯入後 %.1f MB（原圖 PNG %.1f MB），解圖合計 %.1f 秒（單核心）" % [_jobs.size(), sum[1] / 1e6, sum[2] / 1e6, sum[0] / 1000.0])
	print("PASS" if bad == 0 and not _jobs.is_empty() else "FAIL（%d 張）" % bad)
	get_tree().quit(0 if bad == 0 and not _jobs.is_empty() else 1)


func _one(i: int) -> void:
	var bs: BakedSpriteSet = _jobs[i][0]
	var normal: bool = _jobs[i][2]
	var png := bs.dir.path_join(_jobs[i][1] + ("_n.png" if normal else ".png"))
	_out[i] = [png, 0.0, 0.0, 0.0]
	var cfg := ConfigFile.new()
	if cfg.load(png + ".import") != OK or cfg.get_value("remap", "importer", "") != "hd_unit_art":
		_out[i][0] += " 沒有用人物圖匯入器（.import 的 importer 要是 hd_unit_art）"
		return
	var t := Time.get_ticks_usec()
	var got := bs.decode_hd(_jobs[i][1], normal)
	_out[i][1] = (Time.get_ticks_usec() - t) / 1000.0
	if got == null:
		_out[i][0] += " 解不開"
		return
	_out[i][2] = FileAccess.get_file_as_bytes(cfg.get_value("remap", "path")).size()
	var raw := FileAccess.get_file_as_bytes(png)
	_out[i][3] = raw.size()
	var src := Image.new()
	src.load_png_from_buffer(raw)
	src.convert(got.get_format())
	var mask := src
	if normal:
		mask = Image.new()
		mask.load_png_from_buffer(FileAccess.get_file_as_bytes(bs.dir.path_join(_jobs[i][1] + ".png")))
		mask.convert(Image.FORMAT_RGBA8)
	elif _seen(mask, got).get_data() != got.get_data():
		_out[i][0] += " 透明處多了東西"
		return
	if _seen(mask, src).get_data() == _seen(mask, got).get_data():
		_out[i][0] = ""


## 顏色圖上看得到的像素（烘出來的透明度只有 0、191、255）
func _seen(mask: Image, img: Image) -> Image:
	var out := Image.create_empty(img.get_width(), img.get_height(), false, img.get_format())
	out.blit_rect_mask(img, mask, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
	return out
