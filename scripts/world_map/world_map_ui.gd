class_name WorldMapUi
extends CanvasLayer
## 大地圖的介面：上方狀態列、右下時間按鈕、滑鼠提示、據點面板、Esc 選單。只讀 view.world，操作都呼叫 view。

const UNITS := ["步兵", "弓兵", "騎兵"]

var view: Node3D                           # world_map_view.gd
var _top: Label
var _tip: PanelContainer
var _tip_text: Label
var _wait_btn: Button
var _speed_btns: Array[Button] = []
var _toast: Label
var _toast_t := 0.0
var _town: PanelContainer
var _town_title: Label
var _town_grid: GridContainer
var _town_note: Label
var _town_wait: Button
var _town_id := ""
var _town_key := ""                        # 名冊有變才重畫
var _menu: Control = null
var _confirm_new := false
var _locked := false                       # 開著的視窗一定要選一個，不能按 Esc 關掉
var _news: Label
var _news_lines: Array[String] = []


func _ready() -> void:
	var top := _panel(Control.PRESET_TOP_LEFT, Vector2(16, 12))
	_top = _label(top, 18)
	var bar := _panel(Control.PRESET_BOTTOM_RIGHT, Vector2(-16, -16))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	bar.add_child(row)
	_wait_btn = _button(row, "等待", func(): view.toggle_wait(), 150)
	for k in view.SPEEDS.size():
		_speed_btns.append(_button(row, "×%d" % view.SPEEDS[k], func(): view.speed_i = k, 52))
	_button(row, "選單", toggle_menu, 80)
	var hint := _label(self, 14)
	hint.text = "左鍵：移動／進城／追軍隊　空白鍵：等待或停下　1 2 3：速度　WASD：看別處　F：回到自己　滾輪：遠近"
	hint.modulate = Color(1, 1, 1, 0.7)
	hint.add_theme_constant_override("outline_size", 5)
	hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 16)
	_news = _label(self, 15)
	_news.add_theme_constant_override("outline_size", 6)
	_news.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	_news.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 16)
	_news.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_news.offset_bottom = -48
	_toast = _label(self, 22)
	_toast.add_theme_constant_override("outline_size", 8)
	_toast.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_toast.offset_top = 96
	_build_town()
	_tip = _panel(Control.PRESET_TOP_LEFT, Vector2.ZERO)
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip_text = _label(_tip, 16)


func _panel(preset: int, off: Vector2) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.10, 0.13, 0.90)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(12)
	pc.add_theme_stylebox_override("panel", sb)
	add_child(pc)
	pc.set_anchors_and_offsets_preset(preset)
	pc.position += off
	if preset == Control.PRESET_BOTTOM_RIGHT:
		pc.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		pc.grow_vertical = Control.GROW_DIRECTION_BEGIN
	return pc


func _label(parent: Node, size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


## 按鈕不搶鍵盤焦點：不然點過之後按空白鍵會變成再按一次按鈕
func _button(parent: Node, text: String, cb: Callable, w := 0.0) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(w, 40)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func toast(text: String, sec := 2.5) -> void:
	_toast.text = text
	_toast_t = sec


## 左下角的消息（領主之間的戰況），留最近 5 則
func add_news(text: String) -> void:
	_news_lines.append(text)
	_news_lines = _news_lines.slice(-5)
	_news.text = "\n".join(_news_lines)


# ---------------------------------------------------------------------------
# 每幀更新
# ---------------------------------------------------------------------------
func refresh() -> void:
	var w: WorldState = view.world
	var me := w.player()
	var wounded := WorldState.count(me, "w")
	_top.text = "%s　%s　｜　兵力 %d／%d%s　｜　%s　速度 %.1f" % [w.date_text(),
		"" if view.running() else "（暫停）", WorldState.count(me, "n"), WorldState.count(me, "cap"),
		"（傷兵 %d）" % wounded if wounded > 0 else "",
		BattleTerrain.TYPE_NAMES[WorldDefs.terrain_at(me["pos"])], WorldState.speed(me)]
	_wait_btn.text = "停下（空白鍵）" if view.moving() else ("停止等待" if view.waiting else "等待（空白鍵）")
	for k in _speed_btns.size():
		_speed_btns[k].modulate = Color(1.0, 0.85, 0.4) if k == view.speed_i else Color.WHITE
	_toast_t -= get_process_delta_time()
	_toast.visible = _toast_t > 0.0
	_refresh_tip()
	if _town_id != "":
		_refresh_town()


func _refresh_tip() -> void:
	var at := get_viewport().get_mouse_position()
	var hit: Dictionary = {}
	if _menu == null and get_viewport().gui_get_hovered_control() == null:
		hit = view.pick(at)
	_tip.visible = not hit.is_empty()
	if hit.is_empty():
		return
	if hit["kind"] == "town":
		var s := WorldDefs.settlement(hit["id"])
		var inside: Array[String] = []
		for p in view.world.parties:
			if p["inside"] == s["id"]:
				inside.append(p["name"])
		_tip_text.text = "%s（%s・%s）%s" % [s["name"], _nation(s["nation"]), "城" if s["kind"] == "city" else "堡",
			"\n駐留：" + "、".join(inside) if not inside.is_empty() else ""]
	else:
		var p: Dictionary = view.world.party(hit["id"])
		var by := WorldState.by_unit(p)
		var parts: Array[String] = []
		for u in 3:
			parts.append("%s %d" % [UNITS[u], by[u]])
		var wd := WorldState.count(p, "w")
		_tip_text.text = "%s（%s）\n%d 人%s：%s\n速度 %.1f%s" % [p["name"], _nation(p["nation"]), WorldState.count(p, "n"),
			"＋傷兵 %d" % wd if wd > 0 else "", "、".join(parts), WorldState.speed(p),
			"　交戰中" if p["fight"] != "" else ("　" + WorldLords.PLAN_NAMES[p["plan"]] if p["plan"] != "" else "")]
	_tip.reset_size()
	var lim := get_viewport().get_visible_rect().size - _tip.size
	_tip.position = (at + Vector2(18, 18)).clamp(Vector2.ZERO, lim)


func _nation(id: String) -> String:
	return TroopTree.faction(id)["name"]


# ---------------------------------------------------------------------------
# 據點面板
# ---------------------------------------------------------------------------
func _build_town() -> void:
	_town = _panel(Control.PRESET_TOP_LEFT, Vector2(16, 72))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	_town.add_child(box)
	_town_title = _label(box, 24)
	_town_grid = GridContainer.new()
	_town_grid.columns = 4
	_town_grid.add_theme_constant_override("h_separation", 24)
	box.add_child(_town_grid)
	_town_note = _label(box, 16)
	var row := HBoxContainer.new()
	box.add_child(row)
	_town_wait = _button(row, "", func(): view.toggle_wait(), 200)
	_button(row, "出城", func(): view.leave_town(), 100)
	_town.visible = false


## id = "" 關掉
func show_town(id: String) -> void:
	_town_id = id
	_town_key = ""
	_town.visible = id != ""


func _refresh_town() -> void:
	var me: Dictionary = view.world.player()
	var miss := WorldState.missing(me)
	_town_wait.text = "停止休整" if view.waiting else "休整補兵"
	_town_note.text = "還缺 %d 人，每小時補 %d 人；傷兵在這裡恢復較快" % [miss, int(WorldDefs.REFILL_PER_HOUR)] if miss > 0 \
		else ("兵額已滿，傷兵恢復中" if WorldState.count(me, "w") > 0 else "兵額已滿")
	var key := str(me["troops"])
	if key == _town_key:
		return
	_town_key = key
	var s := WorldDefs.settlement(_town_id)
	_town_title.text = "%s（%s）" % [s["name"], _nation(s["nation"])]
	for c in _town_grid.get_children():
		_town_grid.remove_child(c)
		c.queue_free()
	for h in ["兵種", "健康", "傷兵", "編成"]:
		_label(_town_grid, 16).text = h
		_town_grid.get_child(-1).add_theme_color_override("font_color", Color(1.0, 0.9, 0.6))
	for r in me["troops"]:
		var nm := str(UnitDefs.get_def(UnitDefs.index_of(r["loadout"]))["name"])
		for v in [nm.trim_prefix(_nation(me["nation"]) + " "), str(r["n"]), str(r["w"]), str(r["cap"])]:
			_label(_town_grid, 16).text = v
	_town.reset_size()


# ---------------------------------------------------------------------------
# Esc 選單
# ---------------------------------------------------------------------------
func menu_open() -> bool:
	return _menu != null


func close_menu() -> void:
	if _menu:
		_menu.queue_free()
		_menu = null
	_locked = false


## 蓋住畫面的視窗（選單、遭遇、戰報共用，開著時時間停住）。Esc 關掉
func _open_window(title: String) -> VBoxContainer:
	close_menu()
	_menu = ColorRect.new()
	(_menu as ColorRect).color = Color(0, 0, 0, 0.5)
	add_child(_menu)
	_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	_menu.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.10, 0.13, 0.96)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(24)
	pc.add_theme_stylebox_override("panel", sb)
	center.add_child(pc)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	pc.add_child(box)
	var t := _label(box, 30)
	t.text = title
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return box


## 遇上敵軍：開戰、自動結算、離開。caught = 對方追上你，要離開可能有代價
func show_encounter(enemy: String, caught := false) -> void:
	var w: WorldState = view.world
	var me := w.player()
	var foe := w.party(enemy)
	var box := _open_window(("%s 追上你了" if caught else "遭遇 %s") % foe["name"])
	_locked = caught
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 26)
	box.add_child(g)
	for h in ["", "合計", "步兵", "弓兵", "騎兵"]:
		_label(g, 18).text = h
	for p in [me, foe]:
		var by := WorldState.by_unit(p)
		for v in [p["name"], str(WorldState.count(p, "n")), str(by[0]), str(by[1]), str(by[2])]:
			_label(g, 18).text = v
	var k := WorldBattle.strength(WorldBattle.fresh_rows(me)) / maxf(WorldBattle.strength(WorldBattle.fresh_rows(foe)), 0.001)
	_label(box, 16).text = "地形：%s　兵力評估：%s" % [BattleTerrain.TYPE_NAMES[WorldDefs.terrain_at(me["pos"])], WorldBattle.odds_text(k)]
	if WorldState.count(me, "n") > 0:
		_button(box, "開戰", func(): view.fight(enemy), 420)
		_button(box, "自動結算（不進戰場，結果會比親自打稍差）", func():
			close_menu()
			view.auto_fight(enemy), 420)
	else:
		_label(box, 16).text = "沒有能上場的士兵"
	var leave := func():
		close_menu()
		view.withdraw(enemy, caught)
	if caught:
		var fast: bool = WorldState.speed(me) > WorldState.speed(foe)
		_button(box, "撤離（你比較快，不會有損失）" if fast else "撤離（對方比較快，會走散約一成的人）", leave, 420)
	else:
		_button(box, "離開", leave, 420)


## 戰報。lines 第一行是標題
func show_report(lines: Array[String]) -> void:
	var box := _open_window(lines[0])
	for l in lines.slice(1):
		_label(box, 18).text = l
	_button(box, "繼續（Esc）", close_menu, 420)


func toggle_menu() -> void:
	if _locked:
		return
	if _menu:
		close_menu()
		return
	_confirm_new = false
	var box := _open_window("大地圖（試作）")
	_button(box, "繼續（Esc）", toggle_menu, 340)
	_button(box, "存檔", func():
		toast("已存檔" if view.save() else "存檔失敗")
		toggle_menu(), 340)
	_button(box, "讀取存檔", func():
		toast("已讀取存檔" if view.load_save() else "沒有可以讀的存檔")
		toggle_menu(), 340)
	var nb := _button(box, "重新開局", func(): pass, 340)
	nb.pressed.connect(func():
		if not _confirm_new:
			_confirm_new = true
			nb.text = "確定重新開局？再按一次"
			return
		view.new_game()
		toggle_menu())
	_button(box, "測試：損失一半兵力", func():
		view.test_losses()
		toggle_menu(), 340)
	_button(box, "存檔並回到初始選單", func(): view.to_menu(), 340)
