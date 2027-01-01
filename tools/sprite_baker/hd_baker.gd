extends Node
## 新美術的烘焙器：把 3D 模型烘成「細像素＋法線」的圖集，遊戲裡的燈光可以真的照到人物身上。
##
## 用法（需要顯示卡或軟體繪圖，不能 --headless）：
##   godot --path . res://tools/sprite_baker/hd_baker.tscn -- --config=res://tools/sprite_baker/configs/hd_knight.json
##       圖層寫 "holdout_only": true = 只當遮擋物、不輸出（換穿用的假人，wear_rigs.gd）
##       可用逗號分隔多份設定；--layers=sword,spear 只烘其中幾個圖層（可開好幾個程式分頭烘）
## 烘完跑一次 godot --headless --path . --import，產生的 .import 檔要一起提交；再跑 res://scenes/hd_import_check.tscn 確認。
##
## 跟 sprite_baker.gd 的差別：
##   一次把 8 個方向 × 3 種資料（顏色、法線＋深度、遮罩）畫在同一張大圖，再用著色器縮成像素圖（hd_reduce.gdshader），
##   所以快很多；每格只存有圖的部分（裁掉空白後排緊），圖檔與記憶體都小很多。
## 輸出 res://art/hd/<name>/：
##   <layer>.png    顏色；透明度 191 = 要乘陣營色
##   <layer>_n.png  RG = 法線、B = 金屬
##   <layer>.json   cells：每格 [圖上 x, y, 寬, 高, 左上角相對原點的 x, y]，順序 = 列 × 8 + 方向
##   sprites.json   幀大小、每像素公尺、原點、動作表、錨點

const SRC := 3                    # 原稿每個輸出像素取 3×3 個點
const SHEET_W := 2048
const IMPORTER := "hd_unit_art"
const METALS := ["C_STEEL", "C_STEEL_DARK", "C_GOLD", "C_MODAO_BLADE"]

var _vp: SubViewport
var _cam: Camera3D
var _stage: Node3D
var _out_vp: SubViewport
var _rect: ColorRect
var _only: PackedStringArray = []
var _mats: Dictionary = {}
var _shader: Shader = preload("res://tools/sprite_baker/hd_capture.gdshader")


func _ready() -> void:
	get_window().size = Vector2i(256, 160)
	var configs: PackedStringArray = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--config="):
			configs = a.get_slice("=", 1).split(",", false)
		elif a.begins_with("--layers="):
			_only = a.get_slice("=", 1).split(",", false)
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.transparent_bg = true
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_vp)
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.keep_aspect = Camera3D.KEEP_WIDTH
	_cam.environment = env
	_vp.add_child(_cam)
	_stage = Node3D.new()
	_vp.add_child(_stage)
	_out_vp = SubViewport.new()
	_out_vp.transparent_bg = true
	_out_vp.disable_3d = true
	_out_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_out_vp)
	_rect = ColorRect.new()
	var rm := ShaderMaterial.new()
	rm.shader = preload("res://tools/sprite_baker/hd_reduce.gdshader")
	_rect.material = rm
	_out_vp.add_child(_rect)
	for c in configs:
		await _bake(c)
	get_tree().quit()


static func _matches(n: String, patterns: Array) -> bool:
	for p in patterns:
		if n.matchn(str(p)):
			return true
	return false


func _load(src: String) -> Node3D:
	return HdRigs.build(src.get_slice(":", 1)) if src.begins_with("hd:") else ProceduralRigs.build(src.get_slice(":", 1))


func _player(rig: Node3D) -> AnimationPlayer:
	var ap := rig.get_node("AnimationPlayer") as AnimationPlayer
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	return ap


## mode：0 顏色、1 法線＋深度、2 遮罩
func _material(c: Color, mode: int, team: bool, metal: bool, hold := false, pattern := 0) -> ShaderMaterial:
	var key := "%s_%d_%s_%s_%s_%d" % [c.to_html(), mode, team, metal, hold, pattern]
	if not _mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = _shader
		m.set_shader_parameter("albedo", c)
		m.set_shader_parameter("mode", mode)
		m.set_shader_parameter("mask", Vector3(1.0 if team else 0.0, 1.0 if metal else 0.0, 1.0 if hold else 0.0))
		m.set_shader_parameter("pattern", pattern)
		_mats[key] = m
	return _mats[key]


func _bake(path: String) -> void:
	var cfg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	if cfg.has("extends"):           # 沿用另一份設定（動作表、格子大小要跟 knight 一樣，遊戲才能混著合成），只換這份有寫的欄位
		var base: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path.get_base_dir().path_join(cfg["extends"])))
		cfg.merge(base)
	var set_name: String = cfg["name"]
	var fw := int(cfg["frame_size"][0])
	var fh := int(cfg["frame_size"][1])
	var ps := float(cfg["pixel_size"])
	var pitch := deg_to_rad(float(cfg.get("pitch_deg", 30.0)))
	var origin := Vector2(fw * 0.5, fh - int(cfg["bottom_margin"]))
	var layers: Array = cfg["layers"]
	var dir := ProjectSettings.globalize_path("res://art/hd/" + set_name)
	DirAccess.make_dir_recursive_absolute(dir)

	_vp.size = Vector2i(fw * 8, fh * 3) * SRC
	_out_vp.size = Vector2i(fw * 8, fh * 2)
	_rect.size = _out_vp.size
	var rm := _rect.material as ShaderMaterial
	rm.set_shader_parameter("src", _vp.get_texture())
	rm.set_shader_parameter("frame", Vector2i(fw, fh))
	var cb := Basis(Vector3.RIGHT, -pitch)
	_cam.size = fw * 8 * ps
	_cam.far = 100.0
	_cam.transform = Transform3D(cb, cb.z * 40.0)
	# 沿畫面上方向拉長 1 ÷ cos(俯角)：1 公尺高的柱子在圖上也是 1 公尺，像素保持正方形
	var up := cb.y
	var s := 1.0 / cos(pitch) - 1.0
	var stretch := Basis(Vector3.RIGHT + up * (s * up.x), Vector3.UP + up * (s * up.y), Vector3.BACK + up * (s * up.z))

	var metals := []
	for k in METALS:
		metals.append((ProceduralRigs as Script).get_script_constant_map()[k].to_html())
	# 24 份模型（8 方向 × 3 種資料）排成一張大圖
	var rigs: Array = []             # [模型, 動畫播放器, 轉盤, 遮擋物陣列]
	var by_layer: Array = []         # 圖層 → 這層的零件（24 份模型的都在裡面）：[零件, 原本的材質, 當遮擋物時的材質]
	for i in layers.size():
		by_layer.append([])
	for k in 24:
		var d := k % 8
		var mode := k / 8
		var holder := Node3D.new()
		var cx := (d + 0.5 - 4.0) * fw * ps
		var cy := (1.5 * fh - mode * fh - origin.y) * ps
		holder.transform = Transform3D(stretch, cb.x * cx + cb.y * cy)
		_stage.add_child(holder)
		var tt := Node3D.new()
		tt.rotation.y = deg_to_rad(d * 45.0)
		holder.add_child(tt)
		var rig := _load(cfg["source"])
		rig.scale *= float(cfg.get("scale", 1.0))
		tt.add_child(rig)
		for mi: MeshInstance3D in rig.find_children("*", "MeshInstance3D", true, false):
			var c := (mi.mesh.surface_get_material(0) as BaseMaterial3D).albedo_color
			var li := -1
			for i in layers.size():
				if _matches(mi.name, layers[i].get("include", [])) and not _matches(mi.name, layers[i].get("exclude", [])):
					li = i
					break
			mi.visible = false
			if li < 0:
				continue
			var metal := String(mi.name).contains("Metal") or metals.has(c.to_html())
			mi.material_override = _material(c, mode, _matches(mi.name, layers[li].get("team", [])), metal, false, int(mi.get_meta("pattern", 0)))
			by_layer[li].append([mi, mi.material_override, _material(Color.MAGENTA, mode, layers[li].get("holdout_only", false), false, true)])
			for i in layers.size():        # copy：這些零件除了自己那層，另外再單獨烘一份
				if _matches(mi.name, layers[i].get("copy", [])):
					by_layer[i].append(by_layer[li].back())
		var holds: Array = []
		for h in cfg.get("holdouts", []):
			var hr := _load(h["source"])
			tt.add_child(hr)
			for mi: MeshInstance3D in hr.find_children("*", "MeshInstance3D", true, false):
				mi.material_override = _material(Color.MAGENTA, mode, false, false, true)
			var hap := _player(hr)
			hap.play(h["anim"])
			hap.seek(float(h.get("time", 0.0)), true)
			holds.append({"rig": hr, "actions": h["actions"], "a": rig.find_child(h["align"][0], true, false), "b": hr.find_child(h["align"][1], true, false)})
		rigs.append([rig, _player(rig), tt, holds])

	var ap0: AnimationPlayer = rigs[0][1]
	var actions: Array = []
	var rows := 0
	for a in cfg["actions"]:
		var an: String = a.get("anim", a["name"])
		if not ap0.has_animation(an):
			push_warning("[hd_baker] 動畫不存在，略過：" + an)
			continue
		actions.append({"name": a["name"], "anim": an, "frames": int(a["frames"]), "fps": float(a["fps"]), "loop": bool(a["loop"]), "row": rows})
		rows += int(a["frames"])

	var anchor_cfg: Dictionary = cfg.get("anchors", {})
	var anchors := {}
	for an in anchor_cfg:
		var arr := []
		arr.resize(rows * 16)
		anchors[an] = arr

	var first := true
	for li in layers.size():
		var ln: String = layers[li]["name"]
		if layers[li].get("holdout_only", false) or (not _only.is_empty() and not _only.has(ln)):
			continue
		var t0 := Time.get_ticks_msec()
		for j in layers.size():
			if j != li and layers[j].has("copy"):
				continue
			var occ: bool = j != li and layers[li].get("occluded_by", []).has(layers[j]["name"])
			for e in by_layer[j]:
				var mi: MeshInstance3D = e[0]
				mi.visible = j == li or occ
				mi.material_override = e[2] if occ else e[1]
		rm.set_shader_parameter("hold_gap", float(layers[li].get("hold_gap", -0.02)))
		var cells: Array = []         # [顏色圖, 法線圖, 左上角]；沒圖 = null
		cells.resize(rows * 8)
		for act in actions:
			var skip := _matches(act["name"], layers[li].get("skip_actions", []))
			if skip and not first:
				continue
			var length := ap0.get_animation(act["anim"]).length
			for f in int(act["frames"]):
				var t: float = length * f / act["frames"] if act["loop"] else length * f / maxi(1, act["frames"] - 1)
				var row: int = act["row"] + f
				for r in rigs:
					(r[1] as AnimationPlayer).play(act["anim"])
					(r[1] as AnimationPlayer).seek(t, true)
					for h in r[3]:
						var hr: Node3D = h["rig"]
						hr.visible = _matches(act["name"], h["actions"])
						if hr.visible:
							var tt: Node3D = r[2]
							hr.position = Vector3.ZERO
							hr.position = tt.to_local((h["a"] as Node3D).global_position) - tt.to_local((h["b"] as Node3D).global_position)
				if first:
					for an in anchor_cfg:
						for d in 8:
							var tt: Node3D = rigs[d][2]
							var p := tt.basis * tt.to_local(((rigs[d][0] as Node3D).find_child(anchor_cfg[an], true, false) as Node3D).global_position)
							anchors[an][(row * 8 + d) * 2] = snappedf(origin.x + p.x / ps, 0.1)
							anchors[an][(row * 8 + d) * 2 + 1] = snappedf(origin.y - p.dot(cb.y) / cos(pitch) / ps, 0.1)
				if skip:
					continue
				_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
				await RenderingServer.frame_post_draw
				_out_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
				await RenderingServer.frame_post_draw
				var img := _out_vp.get_texture().get_image()
				img.convert(Image.FORMAT_RGBA8)
				for d in 8:
					if layers[li].has("columns") and not layers[li]["columns"].has(float(d)):
						continue
					var col := img.get_region(Rect2i(d * fw, 0, fw, fh))
					var u := col.get_used_rect()
					if u.size.x > 0:
						if u.position.x == 0 or u.position.y == 0 or u.end.x == fw or u.end.y == fh:
							push_warning("[hd_baker] %s %s 碰到格子邊緣，格子要加大" % [ln, act["name"]])
						cells[row * 8 + d] = [col.get_region(u), img.get_region(Rect2i(Vector2i(d * fw, fh) + u.position, u.size)), u.position - Vector2i(origin)]
		_save_layer(dir, ln, cells)
		print("[hd_baker] %s/%s %.1f 秒" % [set_name, ln, (Time.get_ticks_msec() - t0) / 1000.0])
		if first:
			first = false
			var am := {}
			for a in actions:
				am[a["name"]] = {"row": a["row"], "frames": a["frames"], "fps": a["fps"], "loop": a["loop"]}
			var meta := {"format": "hd2d-hd-sprites", "name": set_name, "frame_size": [fw, fh], "pixel_size": ps, "origin": [origin.x, origin.y],
				"rows": rows, "layers": layers.filter(func(l): return not l.get("holdout_only", false)).map(func(l): return {"name": l["name"]}), "actions": am, "anchors": anchors}
			_store(dir.path_join("sprites.json"), JSON.stringify(meta))
	for c in _stage.get_children():
		_stage.remove_child(c)
		c.queue_free()


func _store(path: String, text: String) -> void:
	var fa := FileAccess.open(path, FileAccess.WRITE)
	fa.store_string(text + "\n")
	fa.close()


## 新圖先寫好 .import，指定用人物圖的匯入器（addons/hd_unit_import，不改畫面、檔案較小）；其餘欄位 --import 時 Godot 會補上
func _use_importer(png: String) -> void:
	var cfg := ConfigFile.new()
	cfg.load(png + ".import")             # 重烘舊圖：留著原本的 uid
	if cfg.get_value("remap", "importer", "") == IMPORTER:
		return
	var uid := str(cfg.get_value("remap", "uid", ""))
	_store(png + ".import", "[remap]\n\nimporter=\"%s\"%s" % [IMPORTER, "\nuid=\"%s\"" % uid if uid != "" else ""])


## 高的先放，一排一排排緊（每格之間留 1 像素）
func _save_layer(dir: String, ln: String, cells: Array) -> void:
	var order := range(cells.size()).filter(func(i): return cells[i] != null)
	order.sort_custom(func(a, b): return cells[a][0].get_height() > cells[b][0].get_height())
	var out := []
	out.resize(cells.size())
	out.fill([])
	var x := 0
	var y := 0
	var row_h := 0
	for i in order:
		var s: Vector2i = cells[i][0].get_size()
		if x + s.x > SHEET_W:
			x = 0
			y += row_h + 1
			row_h = 0
		row_h = maxi(row_h, s.y)
		out[i] = [x, y, s.x, s.y, cells[i][2].x, cells[i][2].y]
		x += s.x + 1
	var size := Vector2i(SHEET_W, maxi(1, y + row_h))
	var col := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var nrm := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for i in order:
		var at := Vector2i(out[i][0], out[i][1])
		col.blit_rect(cells[i][0], Rect2i(Vector2i.ZERO, cells[i][0].get_size()), at)
		nrm.blit_rect(cells[i][1], Rect2i(Vector2i.ZERO, cells[i][1].get_size()), at)
	nrm.convert(Image.FORMAT_RGB8)
	col.save_png(dir.path_join(ln + ".png"))
	nrm.save_png(dir.path_join(ln + "_n.png"))
	_use_importer(dir.path_join(ln + ".png"))
	_use_importer(dir.path_join(ln + "_n.png"))
	_store(dir.path_join(ln + ".json"), JSON.stringify({"cells": out}))
