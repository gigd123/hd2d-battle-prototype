class_name BattleHUD
extends CanvasLayer
## 戰鬥畫面資訊。只讀資料，不改任何狀態。
## - 左上：部隊總覽（雙方兵力、我方各兵種作戰／士氣偏低／潰散小隊數、整體士氣）＋ 戰場事件欄
## - 右上：目前選取兵種的指揮狀態（Battlefield 每幀寫入 command_text）
## - 右下：玩家自己的武器、生命、戰馬
## - 畫面中央上方：重要戰況橫幅（BattleNews 整理後的「重要」事件）
## - 左下：效能與除錯文字，預設關（Esc →「戰場資訊」可查看或打開）
## 「士氣偏低」只是顯示用（士氣 < LOW_MORALE），跟暫停中的「動搖」戰鬥效果無關。

const LOW_MORALE := 50.0
const LOG_MAX := 5
const LOG_LIFE := [8.0, 10.0, 14.0]           # 一般／注意／重要 在事件欄停留秒數
const LOG_COLORS := [Color(0.85, 0.85, 0.85), Color(1.0, 0.85, 0.35), Color(1.0, 0.42, 0.35)]
const GOOD_MAJOR := Color(1.0, 0.82, 0.3)      # 敵方崩潰（對我方是好消息）
const BLUE := Color(0.35, 0.6, 1.0)
const RED := Color(1.0, 0.38, 0.32)
const TYPE_NAMES := ["步兵", "弓兵", "騎兵"]

var player: PlayerController
var battle: Node = null
var news: BattleNews = null
## 由戰場每幀寫入（空字串就不顯示）
var command_text := ""
## 展示影片用（scenario_runner）：只留中央提示，其他面板都藏起來
var showcase := false

var _help: Label
var _toast: Label
var _crosshair: Control               # 弓箭瞄準時的準心：四條短線圍出箭可能落點的圈，越小越準（拉滿變紅）
var _interact_lbl: Label              # 互動提示「按 F 上馬」（畫面中央偏下）
var _hitmark: Label                   # 箭射中時準心外圍閃一下的 ✕（擊殺是紅色、比較大）
var _hittext: Label                   # 準心下方的「命中 32」「擊殺！」
var _hit_t := 0.0
var _toast_time := 0.0
var _cmd: Label
var _cmd_panel: PanelContainer
var _debug: Label
# 部隊總覽
var _troop_panel: PanelContainer
var _time_lbl: Label
var _str_bars: Array[ProgressBar] = []
var _str_lbls: Array[Label] = []
var _str_names: Array[Label] = []
var _grid: GridContainer
var _grid_cells: Array = []           # 3 列 × [名稱, 隊, 作戰, 偏低, 潰散]
var _grid_head: Array[Label] = []
var _enemy_lbl: Label
var _morale_lbls: Array[Label] = []
var _troop_t := 0.0
# 戰場事件欄
var _log_panel: PanelContainer
var _log_box: VBoxContainer
var _log: Array = []                  # [Label, 剩餘秒數]
# 橫幅
var _banner: Label
var _banner_sub: Label
var _banner_t := 0.0
# 玩家
var _me_panel: PanelContainer
var _weapons_box: HBoxContainer
var _weapons_key := ""
var _state_lbl: Label
var _kills_lbl: Label
var _hp_bar: ProgressBar
var _hp_lbl: Label
var _horse_row: HBoxContainer
var _horse_bar: ProgressBar
var _horse_lbl: Label
var _shield_row: HBoxContainer       # 盾牌耐久（拿單手武器、有盾耐久時才顯示）
var _shield_bar: ProgressBar
var _shield_lbl: Label
var _hint_lbl: Label


func _ready() -> void:
	_build_troop_panel()
	_build_log_panel()
	_build_player_panel()
	_help = _make_label(Vector2(12, 0), 14)
	_help.anchor_top = 1.0
	_help.anchor_bottom = 1.0
	_help.offset_top = -30
	_help.modulate = Color(1, 1, 1, 0.75)
	# 完整按鍵說明在 Esc 選單裡（讀 InputMap，改鍵後也正確）；畫面上只留一行提示
	_help.text = Lang.t("{0} 選單：按鍵說明、戰場資訊、測試功能", [InputBindings.key_text("menu")])
	_debug = _make_label(Vector2.ZERO, 14)
	_debug.anchor_top = 1.0
	_debug.anchor_bottom = 1.0
	_debug.offset_left = 12
	_debug.offset_bottom = -34
	_debug.grow_vertical = Control.GROW_DIRECTION_BEGIN
	# 右上：指揮狀態（加底色）
	_cmd_panel = _make_panel(0.62)
	_cmd_panel.anchor_left = 1.0
	_cmd_panel.anchor_right = 1.0
	_cmd_panel.offset_right = -12
	_cmd_panel.offset_top = 10
	_cmd_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	add_child(_cmd_panel)
	_cmd = _plain_label(15)
	_cmd.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_cmd_panel.add_child(_cmd)
	_crosshair = Control.new()
	_crosshair.set_anchors_preset(Control.PRESET_CENTER)
	_crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crosshair.draw.connect(_draw_crosshair)
	add_child(_crosshair)
	_hitmark = _make_label(Vector2.ZERO, 44)
	_hitmark.text = "✕"
	_center(_hitmark, Vector2(80, 64), 0.0)
	_hitmark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hitmark.visible = false
	_hittext = _make_label(Vector2.ZERO, 20)
	_center(_hittext, Vector2(240, 30), 45.0)
	_hittext.visible = false
	_interact_lbl = _make_label(Vector2.ZERO, 22)
	_center(_interact_lbl, Vector2(420, 34), 90.0)
	_interact_lbl.add_theme_color_override("font_color", Color(1.0, 0.93, 0.6))
	_interact_lbl.visible = false
	_toast = _make_label(Vector2(0, 150), 22)
	_toast.anchor_left = 0.5
	_toast.anchor_right = 0.5
	_toast.offset_left = -360
	_toast.offset_right = 360
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner = _make_label(Vector2(0, 64), 28)
	_banner.anchor_left = 0.5
	_banner.anchor_right = 0.5
	_banner.offset_left = -400
	_banner.offset_right = 400
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.add_theme_constant_override("outline_size", 7)
	_banner.visible = false
	_banner_sub = _make_label(Vector2(0, 104), 17)
	_banner_sub.anchor_left = 0.5
	_banner_sub.anchor_right = 0.5
	_banner_sub.offset_left = -400
	_banner_sub.offset_right = 400
	_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_sub.visible = false


# ---------------------------------------------------------------------------
# 建立介面
# ---------------------------------------------------------------------------
func _make_label(pos: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 5)
	add_child(l)
	return l


## 放在有底色面板裡的文字：細描邊就夠
func _plain_label(font_size: int, color := Color(0.92, 0.92, 0.9)) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 2)
	return l


func _center(l: Label, size: Vector2, dy: float) -> void:
	l.anchor_left = 0.5
	l.anchor_right = 0.5
	l.anchor_top = 0.5
	l.anchor_bottom = 0.5
	l.offset_left = -size.x / 2
	l.offset_right = size.x / 2
	l.offset_top = -size.y / 2 + dy
	l.offset_bottom = size.y / 2 + dy
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _make_panel(alpha := 0.7, accent := Color(0, 0, 0, 0)) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.07, 0.09, alpha)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	if accent.a > 0.0:
		sb.border_width_left = 3
		sb.border_color = accent
	sb.shadow_color = Color(0, 0, 0, 0.25)
	sb.shadow_size = 3
	pc.add_theme_stylebox_override("panel", sb)
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pc


func _make_bar(fill: Color, w := 150.0, h := 12.0) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = Vector2(w, h)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.max_value = 1.0
	b.step = 0.0
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.0, 0.0, 0.0, 0.55)
	bg.set_corner_radius_all(3)
	bg.border_color = Color(1, 1, 1, 0.12)
	bg.set_border_width_all(1)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill
	fg.set_corner_radius_all(3)
	b.add_theme_stylebox_override("background", bg)
	b.add_theme_stylebox_override("fill", fg)
	return b


func _build_troop_panel() -> void:
	_troop_panel = _make_panel(0.68, Color(0.85, 0.7, 0.35, 0.9))
	_troop_panel.position = Vector2(12, 10)
	add_child(_troop_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	_troop_panel.add_child(box)
	var head := HBoxContainer.new()
	box.add_child(head)
	var title := _plain_label(17, Color(1.0, 0.86, 0.55))
	title.text = "戰場局勢"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	_time_lbl = _plain_label(15, Color(0.8, 0.8, 0.8))
	head.add_child(_time_lbl)
	for k in 2:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		box.add_child(row)
		var nm := _plain_label(15)
		nm.custom_minimum_size = Vector2(44, 0)
		row.add_child(nm)
		var bar := _make_bar(BLUE, 170.0, 12.0)
		row.add_child(bar)
		var lb := _plain_label(15)
		lb.custom_minimum_size = Vector2(78, 0)
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(lb)
		_str_names.append(nm)
		_str_bars.append(bar)
		_str_lbls.append(lb)
	var sep := HSeparator.new()
	sep.add_theme_constant_override("separation", 6)
	box.add_child(sep)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 1)
	box.add_child(grid)
	_grid = grid
	var heads := ["我方部隊", "隊數", "作戰", "偏低", "潰散"]
	var head_cols := [Color(0.75, 0.75, 0.75), Color(0.75, 0.75, 0.75), Color(0.55, 0.9, 0.55), Color(1.0, 0.82, 0.35), Color(1.0, 0.45, 0.4)]
	for i in 5:
		var l := _plain_label(13, head_cols[i])
		l.text = heads[i]
		if i > 0:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grid.add_child(l)
		_grid_head.append(l)
	for r in 3:
		var cells: Array[Label] = []
		for i in 5:
			var l := _plain_label(15, Color(0.92, 0.92, 0.9) if i < 2 else head_cols[i])
			if i == 0:
				l.text = TYPE_NAMES[r]
				l.custom_minimum_size = Vector2(64, 0)
			else:
				l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				l.custom_minimum_size = Vector2(34, 0)
			grid.add_child(l)
			cells.append(l)
		_grid_cells.append(cells)
	_enemy_lbl = _plain_label(14, Color(0.85, 0.85, 0.85))
	box.add_child(_enemy_lbl)
	var mrow := HBoxContainer.new()
	mrow.add_theme_constant_override("separation", 16)
	box.add_child(mrow)
	for k in 2:
		var l := _plain_label(14)
		mrow.add_child(l)
		_morale_lbls.append(l)


func _build_log_panel() -> void:
	_log_panel = _make_panel(0.6)
	_log_panel.position = Vector2(12, 250)
	_log_panel.visible = false
	add_child(_log_panel)
	_log_box = VBoxContainer.new()
	_log_box.add_theme_constant_override("separation", 2)
	_log_panel.add_child(_log_box)
	var t := _plain_label(13, Color(0.7, 0.7, 0.7))
	t.text = "戰場事件"
	_log_box.add_child(t)


func _build_player_panel() -> void:
	_me_panel = _make_panel(0.68, Color(0.85, 0.7, 0.35, 0.9))
	_me_panel.anchor_left = 1.0
	_me_panel.anchor_right = 1.0
	_me_panel.anchor_top = 1.0
	_me_panel.anchor_bottom = 1.0
	_me_panel.offset_right = -14
	_me_panel.offset_bottom = -14
	_me_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_me_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_me_panel.custom_minimum_size = Vector2(300, 0)
	add_child(_me_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	_me_panel.add_child(box)
	_hint_lbl = _plain_label(14, Color(1.0, 0.9, 0.55))
	_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(_hint_lbl)
	_weapons_box = HBoxContainer.new()
	_weapons_box.alignment = BoxContainer.ALIGNMENT_END
	_weapons_box.add_theme_constant_override("separation", 4)
	box.add_child(_weapons_box)
	var srow := HBoxContainer.new()
	box.add_child(srow)
	_state_lbl = _plain_label(14, Color(0.8, 0.85, 0.95))
	_state_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	srow.add_child(_state_lbl)
	_kills_lbl = _plain_label(14, Color(0.85, 0.85, 0.85))
	srow.add_child(_kills_lbl)
	var hrow := _stat_row(box, "生命", Color(0.82, 0.2, 0.18))
	_hp_bar = hrow[0]
	_hp_lbl = hrow[1]
	var srow2 := _stat_row(box, "盾牌", Color(0.55, 0.62, 0.72))
	_shield_bar = srow2[0]
	_shield_lbl = srow2[1]
	_shield_row = srow2[2]
	var mrow := _stat_row(box, "戰馬", Color(0.78, 0.55, 0.25))
	_horse_bar = mrow[0]
	_horse_lbl = mrow[1]
	_horse_row = mrow[2]


func _stat_row(parent: Control, name_text: String, col: Color) -> Array:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	var nm := _plain_label(15)
	nm.text = name_text
	row.add_child(nm)
	var bar := _make_bar(col, 170.0, 14.0)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(bar)
	var lb := _plain_label(15)
	lb.custom_minimum_size = Vector2(72, 0)
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(lb)
	return [bar, lb, row]


# ---------------------------------------------------------------------------
# 外部呼叫
# ---------------------------------------------------------------------------
## 玩家的箭射中：準心閃 ✕，下方顯示傷害或擊殺
func on_arrow_hit(_point: Vector3, damage: float, killed: bool, crit := false) -> void:
	_hit_t = 0.6 if killed else 0.4
	_hitmark.modulate = Color(1.0, 0.25, 0.2) if killed else Color(1, 1, 1)
	_hitmark.add_theme_font_size_override("font_size", 56 if killed else 40)
	_hittext.text = (Lang.t("爆擊 ") if crit else "") + Lang.t("擊殺！ {0}" if killed else "命中 {0}", [int(damage)])
	_hittext.modulate = Color(1.0, 0.35, 0.3) if killed else Color(1.0, 0.95, 0.6)


func toast(text: String, seconds := 1.5) -> void:
	_toast.text = text
	_toast_time = seconds


## 戰場開好後由 Battlefield 呼叫：接上士氣事件
func attach_news(view_team: int, spectator: bool) -> void:
	var bm := battle as BattleManager
	if bm == null:
		return
	news = BattleNews.new(bm, view_team, spectator)
	bm.squad_morale_event.connect(news.on_squad_event)
	bm.morale_event.connect(news.on_text_event)


## 準心：中央一點＋上下左右四條短線，短線內緣到中央的距離 ＝ 散布角度換算成的畫面距離
func _draw_crosshair() -> void:
	var cam := get_viewport().get_camera_3d()
	if player == null or cam == null:
		return
	var half_h := get_viewport().get_visible_rect().size.y * 0.5
	var r := half_h * tan(deg_to_rad(player.aim_spread())) / tan(deg_to_rad(cam.fov) * 0.5)
	r = maxf(r, 4.0)
	for pass_i in 2:      # 先畫黑底再畫白線，雪地也看得到
		var col := Color(0, 0, 0, 0.6) if pass_i == 0 else Color.WHITE
		var w := 5.0 if pass_i == 0 else 3.0
		_crosshair.draw_circle(Vector2.ZERO, w * 0.75, col)
		for d in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			_crosshair.draw_line(d * (r - (1.0 if pass_i == 0 else 0.0)), d * (r + (17.0 if pass_i == 0 else 16.0)), col, w)


## 效能與除錯文字（左下角開啟時顯示；Esc「戰場資訊」頁也用這個）
func debug_text() -> String:
	# i18n:off  開發用的效能資訊，不翻
	var lines: Array[String] = []
	var fps := Engine.get_frames_per_second()
	lines.append("FPS %d　幀時間 %.1f ms　Process %.2f ms　Physics %.2f ms" % [
		fps, 1000.0 / maxf(fps, 1.0),
		Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
	if battle != null:
		lines.append(battle.call("stats_text"))
	if battle != null and battle.get("terrain") != null:
		lines.append("場地：%s" % (battle.get("terrain") as BattleTerrain).type_name())
	lines.append("方向：%s　士兵畫面：%s　Billboard：%s　後製：%s" % [GameConfig.direction_mode_name(), GameConfig.backend_name(), "面向相機" if GameConfig.full_billboard else "Y 軸", "開" if GameConfig.postfx_enabled else "關"])
	if player:
		lines.append("玩家：%s　武器 %s　生命 %d/%d%s　速度 %.1f m/s　擊殺 %d" % [_player_state(), player.weapon_name(), player.hp, player.max_hp,
			("　馬 %d/%d" % [player.horse.hp, player.horse.max_hp]) if player.horse else "", player.move_velocity().length(), player.total_kills])
	# i18n:on
	return "\n".join(lines)


# ---------------------------------------------------------------------------
# 每幀
# ---------------------------------------------------------------------------
func _process(delta: float) -> void:
	_toast_time -= delta
	_toast.visible = _toast_time > 0.0
	_cmd.text = command_text
	_cmd_panel.visible = command_text != ""
	_hit_t = maxf(_hit_t - delta / maxf(Engine.time_scale, 0.001), 0.0)
	_hitmark.visible = _hit_t > 0.0
	_hittext.visible = _hit_t > 0.0
	if _hit_t > 0.0:
		var a := clampf(_hit_t / 0.25, 0.0, 1.0)
		_hitmark.modulate.a = a
		_hittext.modulate.a = a
	_crosshair.visible = player != null and player.aim_view_active()
	if _crosshair.visible:
		var pw := player.draw_power()
		_crosshair.modulate = Color(1.0, 1.0 - 0.7 * pw, 1.0 - 0.7 * pw)
		_crosshair.queue_redraw()
	_debug.visible = GameConfig.hud_debug
	if _debug.visible:
		_debug.text = debug_text()
	_troop_t -= delta
	if _troop_t <= 0.0:
		_troop_t = 0.25
		_update_troops()
	_update_news(delta)
	_update_player()
	if showcase:
		for c in [_troop_panel, _log_panel, _me_panel, _cmd_panel, _debug, _help, _banner, _banner_sub, _crosshair, _interact_lbl]:
			(c as CanvasItem).visible = false


func _view_team() -> int:
	return player.team if player != null else 0


func _side(t: int) -> String:
	if player == null:
		return BattleSetup.SIDE_NAMES[t]
	return "我方" if t == player.team else "敵方"


## 各陣營、各兵種（步／弓／騎）的 [隊數, 作戰, 偏低, 潰散]，以及沒潰散小隊的士氣總和與隊數
func squad_counts() -> Dictionary:
	var bm := battle as BattleManager
	var c := []
	for t in 2:
		c.append([[0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]])
	var msum := [0.0, 0.0]
	var mn := [0, 0]
	var mo: BattleMorale = bm.morale
	for s in bm.squad_count:
		if bm.squad_alive[s] <= 0:
			continue
		var t := bm.squad_team[s]
		var g := BattleNews.type_group(bm.command_type(s))
		var row: Array = c[t][g]
		row[0] += 1
		if bm.squad_order[s] == BattleManager.Order.ROUT:
			row[3] += 1
		elif mo != null and s < mo.morale.size() and mo.morale[s] < LOW_MORALE:
			row[2] += 1
		else:
			row[1] += 1
		if mo != null and s < mo.morale.size() and bm.squad_order[s] != BattleManager.Order.ROUT:
			msum[t] += mo.morale[s]
			mn[t] += 1
	return {"c": c, "msum": msum, "mn": mn}


## 整體士氣文字與顏色
func morale_state(c_team: Array, msum: float, mn: int) -> Array:
	var alive := 0
	var low := 0
	var rout := 0
	for g in 3:
		alive += c_team[g][0]
		low += c_team[g][2]
		rout += c_team[g][3]
	if alive == 0:
		return ["全軍覆沒", Color(0.6, 0.6, 0.6)]
	var r := float(rout) / alive
	var lr := float(low) / alive
	if r >= 0.5:
		return ["全線崩潰", Color(1.0, 0.35, 0.3)]
	if r >= 0.25 or r + lr >= 0.5:
		return ["局勢不穩", Color(1.0, 0.6, 0.3)]
	if rout > 0 or low > 0:
		return ["大致穩定", Color(1.0, 0.88, 0.45)]
	if mn > 0 and msum / mn >= 80.0:
		return ["士氣高昂", Color(0.5, 0.95, 0.55)]
	return ["穩定", Color(0.6, 0.9, 0.6)]


func _update_troops() -> void:
	var bm := battle as BattleManager
	_troop_panel.visible = bm != null and bm.parade == null and not bm.duel
	if not _troop_panel.visible:
		return
	var vt := _view_team()
	var tm := "%d:%02d" % [int(bm.battle_time) / 60, int(bm.battle_time) % 60]
	if bm.time_limit > 0.0:
		tm += "／%d:%02d" % [int(bm.time_limit) / 60, int(bm.time_limit) % 60]
	_time_lbl.text = tm
	for k in 2:
		var t := vt if k == 0 else 1 - vt
		var total := 0
		for ut in 4:
			total += bm.stat_start[t * 4 + ut] if bm.stat_start.size() > t * 4 + ut else 0
		var alive := bm.alive_count[t]
		total = maxi(total, alive)
		_str_names[k].text = _side(t)
		_str_names[k].add_theme_color_override("font_color", BLUE if t == 0 else RED)
		_str_bars[k].value = float(alive) / maxf(total, 1)
		(_str_bars[k].get_theme_stylebox("fill") as StyleBoxFlat).bg_color = BLUE if t == 0 else RED
		var out := bm.waves.waiting(t) if bm.waves != null else 0
		_str_lbls[k].text = "%d / %d" % [alive, total] if out == 0 else Lang.t("{0}（場外 {1}）/ {2}", [alive, out, total])
	var sc := squad_counts()
	var mine: Array = sc["c"][vt]
	var has_morale := bm.morale != null and bm.morale.on
	# 沒有士氣：只列隊數（作戰、偏低、潰散三欄收起來；格子排版會跳過看不見的欄）
	_grid.columns = 5 if has_morale else 2
	for i in range(2, 5):
		_grid_head[i].visible = has_morale
	_grid_head[0].text = Lang.t("{0}部隊", [_side(vt)])
	for g in 3:
		var row: Array = mine[g]
		var cells: Array = _grid_cells[g]
		var show: bool = row[0] > 0
		for i in 5:
			(cells[i] as Label).visible = show and (i < 2 or has_morale)
		if not show:
			continue
		cells[1].text = str(row[0])
		cells[2].text = str(row[1])
		cells[3].text = str(row[2])
		cells[4].text = str(row[3])
		# 0 的格子淡一點，有數字的才顯眼
		for i in [3, 4]:
			(cells[i] as Label).modulate.a = 1.0 if row[i - 1] > 0 else 0.35
	var en: Array = sc["c"][1 - vt]
	var e := [0, 0, 0, 0]
	for g in 3:
		for i in 4:
			e[i] += en[g][i]
	_enemy_lbl.text = Lang.t("{0} {1} 隊：作戰 {2}・偏低 {3}・潰散 {4}", [_side(1 - vt), e[0], e[1], e[2], e[3]]) if has_morale \
		else Lang.t("{0} {1} 隊", [_side(1 - vt), e[0]])
	for k in 2:
		var t := vt if k == 0 else 1 - vt
		_morale_lbls[k].visible = has_morale
		if has_morale:
			var ms := morale_state(sc["c"][t], sc["msum"][t], sc["mn"][t])
			_morale_lbls[k].text = Lang.t("{0}士氣：{1}", [_side(t), ms[0]])
			_morale_lbls[k].add_theme_color_override("font_color", ms[1])
	# 事件欄接在總覽下面
	_log_panel.position.y = _troop_panel.position.y + _troop_panel.size.y + 6


func _update_news(delta: float) -> void:
	if news != null:
		news.update(delta)
		for ev in news.out:
			_push_event(ev)
		news.out.clear()
	_banner_t -= delta
	_banner.visible = _banner_t > 0.0
	_banner_sub.visible = _banner.visible and _banner_sub.text != ""
	if _banner.visible:
		var a := clampf(_banner_t / 0.6, 0.0, 1.0)
		_banner.modulate.a = a
		_banner_sub.modulate.a = a
	var i := 0
	while i < _log.size():
		_log[i][1] -= delta
		var left: float = _log[i][1]
		(_log[i][0] as Label).modulate.a = clampf(left / 1.5, 0.0, 1.0)
		if left <= 0.0:
			(_log[i][0] as Label).queue_free()
			_log.remove_at(i)
		else:
			i += 1
	_log_panel.visible = not _log.is_empty()


## ev = [文字, 細節, Tier, 是否我方]
func _push_event(ev: Array) -> void:
	var tier: int = ev[2]
	var mine: bool = ev[3]
	var col: Color = LOG_COLORS[tier]
	if tier == BattleNews.Tier.MAJOR and not mine and player != null:
		col = GOOD_MAJOR
	var l := _plain_label(14, col)
	l.text = ("！ " if tier == BattleNews.Tier.MAJOR else "・") + String(ev[0]) + ("　" + String(ev[1]) if String(ev[1]) != "" else "")
	_log_box.add_child(l)
	_log.append([l, LOG_LIFE[tier]])
	while _log.size() > LOG_MAX:
		(_log[0][0] as Label).queue_free()
		_log.remove_at(0)
	if tier == BattleNews.Tier.MAJOR:
		_banner.text = String(ev[0])
		_banner.add_theme_color_override("font_color", col)
		_banner_sub.text = String(ev[1])
		_banner_t = 3.5


func _player_state() -> String:
	if player.dead:
		return ("倒地（數秒後重生）" if player.respawn_enabled else "倒地")
	if player.down_t > 0.0:
		return "落馬倒地"
	var state := Lang.t("騎馬") if player.mounted else Lang.t("步行")
	if player.blocking:
		state += Lang.t("・舉盾") if player.guard_kind() == "shield" else Lang.t("・格擋")
	if player.couched:
		state += Lang.t("・平舉騎槍")
	if player.is_aiming():
		state += Lang.t("・拉弓 {0}%", [int(player.draw_power() * 100.0)])
	return state


func _update_player() -> void:
	_me_panel.visible = player != null
	_interact_lbl.visible = false
	if player == null:
		return
	# 武器欄：目前武器亮起來（Q 循環）
	var ids: Array = [] if player.hero else player.weapon_set
	var key := "%s|%d|%s|%s" % [str(ids), player.weapon, player.hero, player.hero_bow]
	if key != _weapons_key:
		_weapons_key = key
		_rebuild_weapons(ids)
	_state_lbl.text = _player_state()
	_kills_lbl.text = Lang.t("擊殺 {0}", [player.total_kills])
	_hp_bar.value = player.hp / maxf(player.max_hp, 1.0)
	_hp_lbl.text = "%d / %d" % [maxi(int(ceil(player.hp)), 0), int(player.max_hp)]
	_shield_row.visible = player.shield_counts() and player.wdef["block"] == "shield"
	if _shield_row.visible:
		if player.shield_hp <= 0.0:
			_shield_bar.value = 0.0
			_shield_lbl.text = "已破"
			_shield_row.modulate.a = 0.6
		else:
			_shield_bar.value = player.shield_hp / maxf(player.shield_max, 1.0)
			_shield_lbl.text = "%d / %d" % [int(ceil(player.shield_hp)), int(player.shield_max)]
			_shield_row.modulate.a = 1.0
	var h := player.horse
	_horse_row.visible = h != null
	if h != null:
		if h.dead:
			_horse_bar.value = 0.0
			_horse_lbl.text = "倒下"
			_horse_row.modulate.a = 0.6
		else:
			_horse_bar.value = h.hp / maxf(h.max_hp, 1.0)
			_horse_lbl.text = "%d / %d" % [maxi(int(ceil(h.hp)), 0), int(h.max_hp)]
			_horse_row.modulate.a = 1.0 if player.mounted else 0.55
	# 互動提示（上馬／下馬，之後 NPC 對話也走這裡）：畫面中央偏下，和按下互動鍵執行的是同一個選項（Interaction.best）
	var ip := Interaction.prompt(player)
	_interact_lbl.text = ip
	_interact_lbl.visible = ip != "" and not showcase
	var hint := ""
	if h != null and h.dead and not player.mounted:
		hint = "戰馬倒下（重生後復活，或騎附近的空馬）"
	_hint_lbl.text = hint
	_hint_lbl.visible = hint != ""


func _rebuild_weapons(ids: Array) -> void:
	for c in _weapons_box.get_children():
		c.queue_free()
	var names: Array[String] = []
	var cur := -1
	if player.hero:
		names = [String(HeroDefs.weapon()["name"]), String(HeroDefs.bow()["name"])]
		cur = 1 if player.hero_bow else 0
	elif ids.is_empty():
		names.append(player.weapon_name())
		cur = 0
	else:
		for k in ids.size():
			names.append(String(WeaponDefs.get_def(ids[k])["name"]))
			if ids[k] == player.weapon:
				cur = k
	for k in names.size():
		var on := k == cur
		var pc := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.85, 0.68, 0.3, 0.9) if on else Color(1, 1, 1, 0.08)
		sb.set_corner_radius_all(4)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		pc.add_theme_stylebox_override("panel", sb)
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var l := _plain_label(15 if on else 13, Color(0.1, 0.08, 0.05) if on else Color(0.8, 0.8, 0.8))
		if on:
			l.add_theme_constant_override("outline_size", 0)
		l.text = names[k]
		pc.add_child(l)
		_weapons_box.add_child(pc)
