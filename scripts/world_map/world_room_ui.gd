class_name WorldRoomUi
extends WorldMapUi
## 從大地圖走進街道、室內時的介面：視窗沿用大地圖的（領主、任務、旅店、部隊、裝備），少了地圖上的按鈕。
## 視窗開著時整個場景停住、放出滑鼠；view 是收起來的那張大地圖。

var visit: WorldVisit
var _was_open := false
var _gear := ""                             # 身上的裝備，換了就讓場景裡的玩家也換


func _init(v: WorldVisit) -> void:
	visit = v
	view = v.map
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_toast = _label(self, 22)
	_toast.add_theme_constant_override("outline_size", 8)
	_toast.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_toast.offset_top = 96


func _process(delta: float) -> void:
	_toast_t -= delta
	_toast.visible = _toast_t > 0.0
	# 換視窗時會先關再開，所以一幀只看一次結果，滑鼠才不會跳回畫面中間
	if menu_open() != _was_open:
		_was_open = menu_open()
		get_tree().paused = _was_open
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if _was_open else Input.MOUSE_MODE_CAPTURED
		var now := str(view.world.eco.get("gear", {}))
		if not _was_open and now != _gear:
			visit.dress((get_parent() as TownScene).player)
		_gear = now


func _input(event: InputEvent) -> void:
	if menu_open() and event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		if not _locked:
			close_menu()


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused or not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_J: show_quests()
		KEY_U: show_troops()
		KEY_I: show_gear()
		KEY_P: show_mates()


## 任務清單的「看在哪裡」：回大地圖，鏡頭移過去
func look(at: Vector2) -> void:
	super(at)
	visit.to_map()


## 直接關視窗也存檔（大地圖不在場景樹裡，收不到這個通知）
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and TownScene.visit == visit:
		visit.map.save()
