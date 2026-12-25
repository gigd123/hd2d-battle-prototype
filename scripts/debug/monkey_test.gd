extends Node
## 開發用：亂按測試。照亂數種子隨機按遊戲按鍵、滑鼠與畫面上的按鈕，找當機與程式錯誤（看輸出有沒有 ERROR）。
## 用法（任何場景都可以，存檔會被改，請把 XDG_DATA_HOME 指到暫存資料夾）：
##   godot --headless --fixed-fps 60 --path . res://scenes/main_menu.tscn -- --monkey=種子,秒數
## 每次按按鈕、換場景印一行；結束印 MONKEY DONE（節點數、孤兒節點數）。

var rng := RandomNumberGenerator.new()
var _left := 120.0
var _held := {}                # 動作 → 還要按住幾步
var _scene := ""
var _n_buttons := 0

const SKIP := ["結束遊戲", "離開遊戲"]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--monkey="):
			var v := a.get_slice("=", 1).split(",")
			rng.seed = int(v[0])
			if v.size() > 1:
				_left = float(v[1])


func _physics_process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		print("MONKEY DONE nodes=%d orphans=%d buttons=%d" % [get_tree().get_node_count(), int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), _n_buttons])
		get_tree().quit()
		return
	var sc := get_tree().current_scene
	if sc == null:
		return
	if sc.scene_file_path != _scene:
		_scene = sc.scene_file_path
		print("MONKEY 場景 %s（剩 %.0f 秒）" % [_scene, _left])
	for id in _held.keys():
		_held[id] -= 1
		if _held[id] <= 0:
			_held.erase(id)
			_send(id, false)
	if rng.randf() < 0.12:
		_press_random()
	if rng.randf() < 0.2:
		var m := InputEventMouseMotion.new()
		m.relative = Vector2(rng.randfn(0, 60), rng.randfn(0, 25))
		m.position = _spot()
		Input.parse_input_event(m)
	if rng.randf() < (0.03 if get_tree().paused or _scene.contains("menu") or _scene.contains("world") else 0.01):
		_click_button()


func _spot() -> Vector2:
	return Vector2(rng.randf_range(0, 1600), rng.randf_range(0, 900))


func _press_random() -> void:
	var d: Dictionary
	if rng.randf() < 0.35:
		d = InputBindings.DEFAULTS[rng.randi_range(0, 3)]          # 多走動，才會遇到事情
	else:
		d = InputBindings.DEFAULTS[rng.randi_range(0, InputBindings.DEFAULTS.size() - 1)]
	var id: String = d["id"]
	if _held.has(id) or (id == "menu" and rng.randf() < 0.8):
		return
	_held[id] = rng.randi_range(1, 90 if id.begins_with("move") else 40)
	_send(id, true)


func _send(id: String, down: bool) -> void:
	for d: Dictionary in InputBindings.DEFAULTS:
		if d["id"] != id:
			continue
		if d.has("keys"):
			var k := InputEventKey.new()
			k.physical_keycode = d["keys"][0]
			k.keycode = d["keys"][0]
			k.pressed = down
			k.ctrl_pressed = rng.randf() < 0.1
			Input.parse_input_event(k)
		else:
			var b := InputEventMouseButton.new()
			b.button_index = d["mouse"][0]
			b.pressed = down
			b.position = _spot()
			Input.parse_input_event(b)


## 隨機操作一個看得到、按得到的介面元件
func _click_button() -> void:
	var all: Array[Control] = []
	_collect(get_tree().root, all)
	if all.is_empty():
		return
	var c := all[rng.randi_range(0, all.size() - 1)]
	_n_buttons += 1
	if c is OptionButton:
		var o := c as OptionButton
		if o.item_count > 0:
			var i := rng.randi_range(0, o.item_count - 1)
			if o.is_item_disabled(i) or o.is_item_separator(i):
				return
			print("MONKEY 選單「%s」" % o.get_item_text(i))
			o.select(i)
			o.item_selected.emit(i)
	elif c is Range:
		var r := c as Range
		print("MONKEY 數值 %s" % c.name)
		r.value = lerpf(r.min_value, r.max_value, rng.randf() if rng.randf() < 0.3 else rng.randf() * 0.15)
	else:
		var b := c as BaseButton
		print("MONKEY 按鈕「%s」" % (b.get("text") if b.get("text") != null else b.name))
		if b.toggle_mode:
			b.button_pressed = not b.button_pressed
		b.pressed.emit()


func _collect(n: Node, out: Array[Control]) -> void:
	if n is CanvasItem and not (n as CanvasItem).visible:
		return
	if n is CanvasLayer and not (n as CanvasLayer).visible:
		return
	if n is BaseButton and not (n as BaseButton).disabled and not SKIP.has(str(n.get("text")).strip_edges()):
		out.append(n)
	elif n is SpinBox or n is HSlider:
		out.append(n)
		return
	for c in n.get_children(true):
		_collect(c, out)
