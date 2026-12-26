extends Node
## 全域音效設定（Autoload 名稱：SoundSettings）：音量匯流排、存檔、介面按鍵聲。
##
## 匯流排：Master ← SFX（戰鬥音效，尾端有限幅器，大混戰不會破音）、UI（介面）。

const PATH := "user://audio.cfg"
const BUSES: Array[StringName] = [&"Master", &"SFX", &"UI"]
const BUS_LABELS := {&"Master": "主音量", &"SFX": "戰鬥音效", &"UI": "介面音效"}
const DEFAULTS := {&"Master": 0.8, &"SFX": 1.0, &"UI": 0.7}

var _volume: Dictionary = DEFAULTS.duplicate()     # 匯流排 → 0..1
var _ui: Array[AudioStreamPlayer] = []
var _ui_i := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS            # 暫停選單裡也要有按鍵聲
	for b in BUSES:
		if AudioServer.get_bus_index(b) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, &"Master")
	AudioServer.add_bus_effect(AudioServer.get_bus_index(&"SFX"), AudioEffectHardLimiter.new())
	var f := ConfigFile.new()
	if f.load(PATH) == OK:
		for b in BUSES:
			_volume[b] = clampf(float(f.get_value("volume", b, DEFAULTS[b])), 0.0, 1.0)
	for b in BUSES:
		_apply(b)
	for i in 4:
		var p := AudioStreamPlayer.new()
		p.bus = &"UI"
		add_child(p)
		_ui.append(p)
	get_tree().node_added.connect(_on_node_added)


func volume(bus: StringName) -> float:
	return _volume[bus]


func set_volume(bus: StringName, v: float) -> void:
	_volume[bus] = clampf(v, 0.0, 1.0)
	_apply(bus)


func save() -> void:
	var f := ConfigFile.new()
	for b in BUSES:
		f.set_value("volume", b, _volume[b])
	f.save(PATH)


func _apply(bus: StringName) -> void:
	var i := AudioServer.get_bus_index(bus)
	var v: float = _volume[bus]
	AudioServer.set_bus_mute(i, v <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v * v, 0.0001)))   # 平方：滑桿拉一半聽起來就差不多小一半


## 調整音量時放一聲試聽，讓人知道現在多大
func preview(bus: StringName) -> void:
	_play_on(bus, &"ui_click" if bus == &"UI" else &"clang")


func play_ui(name: StringName) -> void:
	_play_on(&"UI", name)


func _play_on(bus: StringName, name: StringName) -> void:
	var s := SoundBank.pick(name)
	if s == null:
		return
	var p := _ui[_ui_i]
	_ui_i = (_ui_i + 1) % _ui.size()
	p.bus = bus
	p.stream = s
	SoundBank.start(p)


## 所有按鈕自動接上按鍵聲，各個選單不用各自處理
func _on_node_added(n: Node) -> void:
	if not n is BaseButton or n.has_meta(&"ui_sound"):
		return
	n.set_meta(&"ui_sound", true)               # 同一顆按鈕移出又放回場景樹時不重複接
	var b := n as BaseButton
	b.pressed.connect(play_ui.bind(&"ui_toggle" if (b is CheckBox or b is CheckButton) else &"ui_click"))
	b.mouse_entered.connect(func() -> void:
		if not b.disabled:
			play_ui(&"ui_hover"))
